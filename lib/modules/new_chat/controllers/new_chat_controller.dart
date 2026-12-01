import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/api_endpoints.dart';
import '../../../core/network/api_client.dart';
import '../../../routes/app_routes.dart';
import '../../ai_chat/controllers/ai_chat_controller.dart';
import '../../ai_chat_conversation/widgets/out_of_credits_dialog.dart';
import '../../home/models/home_models.dart';
import '../../subscription/controllers/subscription_controller.dart';

class NewChatController extends GetxController {
  int credits = 0;
  bool isPremium = false;
  bool isLoading = false;
  List<RecentActivityModel> recentActivities = [];

  String get creditsLabel => isPremium ? '∞' : '$credits';

  @override
  void onInit() {
    super.onInit();
    if (Get.isRegistered<SubscriptionController>()) {
      isPremium = Get.find<SubscriptionController>().isPremium;
    }
    fetchRecent();
  }

  Future<void> fetchRecent() async {
    isLoading = true;
    update();

    final results = await Future.wait([
      ApiClient.get(ApiEndpoints.home),
      ApiClient.get(ApiEndpoints.subscription),
      ApiClient.get(ApiEndpoints.chats, query: {'range': 'all', 'page': 1, 'limit': 5}),
    ]);

    isLoading = false;
    final homeRes = results[0];
    final subRes = results[1];
    final chatsRes = results[2];

    if (homeRes.success && homeRes.data is Map<String, dynamic>) {
      final data = homeRes.data as Map<String, dynamic>;
      final usage = data['usage'] as Map<String, dynamic>?;
      final left = usage?['chatsLeft'] ?? data['chatsLeft'] ?? data['remainingCredits'];
      if (left is int) credits = left;

      final chatsRaw = data['recentChats'] as List<dynamic>?;
      if (chatsRaw != null && chatsRaw.isNotEmpty) {
        recentActivities = chatsRaw
            .whereType<Map<String, dynamic>>()
            .map(RecentActivityModel.fromJson)
            .take(3)
            .toList();
      }
    }

    if (subRes.success && subRes.data is Map<String, dynamic>) {
      final sub = subRes.data as Map<String, dynamic>;
      final status = sub['status']?.toString().toLowerCase() ?? '';
      final tier = (sub['tier'] ?? sub['planKey'] ?? '').toString().toLowerCase();
      final cancelled = status == 'cancelled' || status == 'canceled' || status == 'inactive';
      isPremium = !cancelled && (tier == 'premium' || tier == 'monthly' || tier == 'annual');
      final subLeft = sub['chatsLeft'] ?? sub['remainingCredits'];
      if (subLeft is int) credits = subLeft;
    }

    if (recentActivities.isEmpty && chatsRes.success && chatsRes.data is List) {
      recentActivities = (chatsRes.data as List)
          .whereType<Map<String, dynamic>>()
          .map(RecentActivityModel.fromJson)
          .take(3)
          .toList();
    }

    update();
  }

  void onCreditsTap() {
    if (isPremium) {
      Get.toNamed(AppRoutes.mySubscription);
      return;
    }
    if (credits <= 0) {
      Get.dialog(
        OutOfCreditsDialog(
          onUpgrade: () {
            Get.back();
            Get.toNamed(AppRoutes.upgrade);
          },
        ),
        barrierColor: Colors.black.withValues(alpha: 0.2),
      );
      return;
    }
    Get.toNamed(AppRoutes.upgrade);
  }

  void startNewChat() => AiChatController.openChat();

  void seeAllActivities() => Get.toNamed(AppRoutes.chatHistory);
}
