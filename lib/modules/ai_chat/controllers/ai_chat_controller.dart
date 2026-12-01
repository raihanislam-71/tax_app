import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/api_endpoints.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/network/api_client.dart';
import '../../../core/utils/app_snackbar.dart';
import '../../../routes/app_routes.dart';
import '../../profile/controllers/profile_controller.dart';

class AiChatController extends GetxController {
  bool isAgreed = false;
  bool isLoading = false;

  static void openChat({dynamic arguments}) {
    final accepted = Get.isRegistered<ProfileController>() &&
        Get.find<ProfileController>().aiDisclaimerAccepted;
    if (accepted) {
      Get.toNamed(AppRoutes.aiChatConversation, arguments: arguments);
    } else {
      Get.toNamed(AppRoutes.aiChat, arguments: arguments);
    }
  }

  void toggleAgreement() {
    isAgreed = !isAgreed;
    update();
  }

  Future<void> openFullDisclaimer() async {
    String content =
        'TaxRelief gpt. provides general tax information for educational purposes only. '
        'It does not constitute legal, financial, or certified tax advice. Always verify '
        'important tax filings with a licensed CPA, enrolled agent, or the IRS. Do not '
        'share sensitive personal identifiers such as your SSN, bank account, or card numbers.';

    final res = await ApiClient.get(ApiEndpoints.contentAiDisclaimer, withAuth: false);
    if (res.success && res.data is Map<String, dynamic>) {
      final apiText = (res.data as Map<String, dynamic>)['content'] as String? ??
          (res.data as Map<String, dynamic>)['body'] as String?;
      if (apiText != null && apiText.trim().isNotEmpty) {
        content = apiText.trim();
      }
    }

    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
        decoration: const BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Full AI Disclaimer',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.ink),
                  ),
                  IconButton(
                    onPressed: () => Get.back(),
                    icon: const Icon(Icons.close, color: AppColors.ink),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                content,
                style: const TextStyle(fontSize: 13.5, height: 1.55, color: AppColors.grey),
              ),
            ],
          ),
        ),
      ),
      isScrollControlled: true,
    );
  }

  Future<void> startChatting() async {
    if (!isAgreed) {
      AppSnackbar.showError(
        title: 'AI Disclaimer',
        message: 'Please agree to the AI Disclaimer to continue.',
      );
      return;
    }

    isLoading = true;
    update();
    await ApiClient.post(ApiEndpoints.acceptAiDisclaimer);
    if (Get.isRegistered<ProfileController>()) {
      Get.find<ProfileController>().aiDisclaimerAccepted = true;
    }
    isLoading = false;
    update();

    Get.offNamed(AppRoutes.aiChatConversation, arguments: Get.arguments);
  }
}
