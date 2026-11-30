import 'package:get/get.dart';

import '../../../core/constants/api_endpoints.dart';
import '../../../core/network/api_client.dart';
import '../../../core/utils/app_snackbar.dart';
import '../../../routes/app_routes.dart';

class SubscriptionController extends GetxController {
  bool isAnnual = false;
  int selectedPlanIndex = 1; // 0 = Free, 1 = Premium
  bool isLoading = false;
  String currentTier = 'free';
  List<Map<String, dynamic>> plans = [];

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
      final sub = results[1].data as Map<String, dynamic>;
      currentTier = sub['tier'] as String? ?? sub['planKey'] as String? ?? 'free';
      isAnnual = sub['planKey'] == 'annual';
    }

    isLoading = false;
    update();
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

  Future<void> subscribeNow() async {
    if (selectedPlanIndex == 0) {
      Get.back();
      return;
    }

    isLoading = true;
    update();

    final planKey = isAnnual ? 'annual' : 'monthly';
    final res = await ApiClient.post(
      ApiEndpoints.subscriptionDevActivate,
      body: {'planKey': planKey},
    );

    isLoading = false;
    update();

    if (res.success) {
      currentTier = 'premium';
      AppSnackbar.showSuccess(
        title: 'Subscription',
        message: 'Premium $periodLabel activated successfully!',
      );
      Get.back();
    } else {
      AppSnackbar.showError(
        title: 'Subscription',
        message: res.message.isNotEmpty ? res.message : 'Activation failed.',
      );
    }
  }

  Future<void> cancelSubscription() async {
    final res = await ApiClient.post(ApiEndpoints.subscriptionDevCancel);
    if (res.success) {
      currentTier = 'free';
      update();
      AppSnackbar.showSuccess(
        title: 'Subscription',
        message: 'Subscription cancelled.',
      );
    } else {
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
