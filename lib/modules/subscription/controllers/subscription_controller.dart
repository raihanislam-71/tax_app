import 'package:get/get.dart';

import '../../../core/constants/api_endpoints.dart';
import '../../../core/network/api_client.dart';
import '../../../core/utils/app_snackbar.dart';
import '../../../routes/app_routes.dart';
import '../../ai_chat_conversation/controllers/ai_chat_conversation_controller.dart';
import '../../home/controllers/home_controller.dart';
import '../../home/models/home_models.dart';
import '../../new_chat/controllers/new_chat_controller.dart';
import '../../profile/controllers/profile_controller.dart';

class SubscriptionController extends GetxController {
  bool isAnnual = false;
  int selectedPlanIndex = 1; // 0 = Free, 1 = Premium
  bool isLoading = false;
  String currentTier = 'free';
  String planKey = 'free';
  String status = 'inactive';
  String startedAt = '';
  String renewsAt = '';
  List<Map<String, dynamic>> plans = [];

  bool get isPremium {
    final t = currentTier.toLowerCase();
    final p = planKey.toLowerCase();
    return (t == 'premium' || p == 'monthly' || p == 'annual') && status != 'cancelled';
  }

  String get activePlanTitle {
    if (!isPremium) return 'Free Plan';
    return planKey.toLowerCase() == 'annual' ? 'Premium Annual' : 'Premium Monthly';
  }

  String get activePrice => !isPremium ? '\$0.00' : (planKey.toLowerCase() == 'annual' ? '\$119.99' : '\$14.99');
  String get activePeriod => !isPremium ? '/month' : (planKey.toLowerCase() == 'annual' ? '/year' : '/month');

  String get freeChatFeatureLabel {
    for (final p in plans) {
      final key = (p['key'] ?? p['planKey'] ?? p['id'] ?? '').toString().toLowerCase();
      if (key == 'free') {
        final limit = p['chatLimit'] ?? p['credits'] ?? p['freeMessages'];
        if (limit is int && limit > 0) return '$limit Free AI Chat Messages';
      }
    }
    return 'Limited Free AI Chat';
  }

  @override
  void onInit() {
    super.onInit();
    fetchPlansAndSubscription();
  }

  Future<void> fetchPlansAndSubscription() async {
    isLoading = true;
    update();

    final results = await Future.wait([
      ApiClient.get(ApiEndpoints.plans, withAuth: false),
      ApiClient.get(ApiEndpoints.subscription),
    ]);

    if (results[0].success && results[0].data is List) {
      plans = (results[0].data as List).whereType<Map<String, dynamic>>().toList();
    }
    if (results[1].success && results[1].data is Map<String, dynamic>) {
      _applySubscriptionData(results[1].data as Map<String, dynamic>);
    }

    isLoading = false;
    update();
    _syncAcrossApp();
  }

  void _applySubscriptionData(Map<String, dynamic> sub) {
    currentTier = sub['tier']?.toString() ?? sub['planKey']?.toString() ?? 'free';
    planKey = sub['planKey']?.toString() ?? 'free';
    status = sub['status']?.toString().toLowerCase() ?? (isPremium ? 'active' : 'inactive');
    isAnnual = planKey.toLowerCase() == 'annual';
    startedAt = _formatDate(sub['startedAt']?.toString() ?? sub['createdAt']?.toString() ?? '');
    renewsAt = _formatDate(sub['renewsAt']?.toString() ?? sub['currentPeriodEnd']?.toString() ?? '');
  }

  String _formatDate(String iso) {
    final dt = DateTime.tryParse(iso)?.toLocal();
    if (dt == null) return '—';
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return '${months[dt.month - 1]} ${dt.day}, ${dt.year}';
  }

  void _syncAcrossApp() {
    if (Get.isRegistered<HomeController>()) {
      final home = Get.find<HomeController>();
      home.planBanner = isPremium
          ? const PlanBannerModel(
              title: 'Premium member',
              subtitle: 'Thanks for supporting TaxRelief gpt.',
              timeRemaining: 'Active Subscription',
              buttonLabel: 'Manage Plan',
              isPremium: true,
            )
          : const PlanBannerModel();
      home.update();
      home.refreshNotificationCount();
    }
    if (Get.isRegistered<ProfileController>()) {
      final p = Get.find<ProfileController>();
      p.isPremium = isPremium;
      p.update();
    }
    if (Get.isRegistered<AiChatConversationController>()) {
      final chat = Get.find<AiChatConversationController>();
      chat.isPremium = isPremium;
      chat.loadCreditsAndSuggestions();
    }
    if (Get.isRegistered<NewChatController>()) {
      Get.find<NewChatController>().fetchRecent();
    }
  }

  String get premiumPrice => isAnnual ? '\$119.99' : '\$14.99';
  String get periodLabel => isAnnual ? 'Annual' : 'Monthly';

  void setBillingCycle(bool annual) {
    if (isAnnual == annual) return;
    isAnnual = annual;
    update();
  }

  void selectPlan(int index) {
    if (selectedPlanIndex == index) return;
    selectedPlanIndex = index;
    update();
  }

  void openChooseSubscription() => Get.toNamed(AppRoutes.chooseSubscription);

  void _returnToHome() {
    Get.until((route) => route.settings.name == AppRoutes.home || route.isFirst);
  }

  Future<void> subscribeNow() async {
    if (selectedPlanIndex == 0) {
      isLoading = true;
      update();
      final res = await ApiClient.post(
        ApiEndpoints.subscriptionDevActivate,
        body: {'planKey': 'free'},
      );
      isLoading = false;
      if (res.success) {
        currentTier = 'free';
        planKey = 'free';
        status = 'active';
        if (res.data is Map<String, dynamic>) {
          _applySubscriptionData(res.data as Map<String, dynamic>);
        }
        update();
        _syncAcrossApp();
        AppSnackbar.showSuccess(
          title: 'Subscription',
          message: 'Free plan activated!',
        );
      } else if (isPremium) {
        await cancelSubscription();
      } else {
        update();
        _syncAcrossApp();
        AppSnackbar.showSuccess(
          title: 'Subscription',
          message: 'Free plan is active.',
        );
      }
      _returnToHome();
      return;
    }

    isLoading = true;
    update();

    final targetKey = isAnnual ? 'annual' : 'monthly';
    final res = await ApiClient.post(
      ApiEndpoints.subscriptionDevActivate,
      body: {'planKey': targetKey},
    );

    if (res.success) {
      currentTier = 'premium';
      planKey = targetKey;
      status = 'active';
      if (res.data is Map<String, dynamic>) {
        _applySubscriptionData(res.data as Map<String, dynamic>);
      }
      isLoading = false;
      update();
      _syncAcrossApp();
      AppSnackbar.showSuccess(
        title: 'Subscription',
        message: 'Premium $periodLabel activated successfully!',
      );
      _returnToHome();
    } else {
      isLoading = false;
      update();
      AppSnackbar.showError(
        title: 'Subscription',
        message: res.message.isNotEmpty ? res.message : 'Activation failed.',
      );
    }
  }

  Future<void> cancelSubscription() async {
    isLoading = true;
    update();
    final res = await ApiClient.post(ApiEndpoints.subscriptionDevCancel);
    isLoading = false;
    if (res.success) {
      currentTier = 'free';
      planKey = 'free';
      status = 'cancelled';
      update();
      _syncAcrossApp();
      AppSnackbar.showSuccess(
        title: 'Subscription',
        message: 'Subscription cancelled.',
      );
    } else {
      update();
      AppSnackbar.showError(
        title: 'Subscription',
        message: res.message.isNotEmpty ? res.message : 'Cancellation failed.',
      );
    }
  }

  Future<void> restorePurchases() async {
    final res = await ApiClient.post(ApiEndpoints.subscriptionRestore);
    if (res.success) {
      await fetchPlansAndSubscription();
      AppSnackbar.showSuccess(
        title: 'Restore Purchases',
        message: 'Your purchases have been restored.',
      );
    } else {
      AppSnackbar.showError(
        title: 'Restore Purchases',
        message: res.message.isNotEmpty
            ? res.message
            : 'Store billing is not configured yet.',
      );
    }
  }
}
