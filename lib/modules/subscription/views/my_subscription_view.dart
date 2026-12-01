import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_assets.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/app_background_scaffold.dart';
import '../controllers/subscription_controller.dart';
import '../widgets/my_subscription_cards.dart';

class MySubscriptionView extends StatelessWidget {
  const MySubscriptionView({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<SubscriptionController>(
      builder: (controller) {
        return AppBackgroundScaffold(
          backgroundAsset: AppAssets.homepageBg,
          body: SafeArea(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
                  child: Column(
                    children: [
                      _buildHeader(),
                      const SizedBox(height: 18),
                      ActivePlanCard(
                        planTitle: controller.activePlanTitle,
                        price: controller.activePrice,
                        period: controller.activePeriod,
                        isActive: controller.isPremium,
                        renewsAt: controller.renewsAt,
                      ),
                      const SizedBox(height: 16),
                      BillingDetailsCard(
                        startedAt: controller.startedAt,
                        nextBilling: controller.isPremium ? controller.renewsAt : '—',
                        autoRenew: controller.isPremium,
                      ),
                      const SizedBox(height: 18),
                      _pillButton(
                        label: controller.isPremium ? 'Change Plan' : 'Upgrade to Premium',
                        textColor: AppColors.ink,
                        onTap: controller.openChooseSubscription,
                      ),
                      if (controller.isPremium) ...[
                        const SizedBox(height: 12),
                        _pillButton(
                          label: controller.isLoading ? 'Cancelling...' : 'Cancel Subscription',
                          textColor: AppColors.error,
                          borderColor: const Color(0xFFF3BABA),
                          onTap: controller.isLoading ? () {} : controller.cancelSubscription,
                        ),
                      ],
                      const SizedBox(height: 16),
                      const Text(
                        'Subscriptions are managed by the App Store. Cancelling opens your App Store subscription settings. You keep Premium until the end of the paid period.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 11.5,
                          height: 1.45,
                          color: AppColors.grey,
                        ),
                      ),
                      const SizedBox(height: 18),
                      GestureDetector(
                        onTap: controller.restorePurchases,
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.refresh, size: 16, color: AppColors.cyan),
                            SizedBox(width: 6),
                            Text(
                              'Restore Purchases',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: AppColors.cyan,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
        );
      },
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        InkWell(
          onTap: () => Get.back(),
          borderRadius: BorderRadius.circular(999),
          child: Container(
            width: 38,
            height: 38,
            decoration: const BoxDecoration(
              color: AppColors.white,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.arrow_back, size: 18, color: AppColors.ink),
          ),
        ),
        const SizedBox(width: 14),
        const Text(
          'My Subscription',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppColors.ink,
          ),
        ),
      ],
    );
  }

  Widget _pillButton({
    required String label,
    required Color textColor,
    required VoidCallback onTap,
    Color borderColor = AppColors.border,
  }) {
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: OutlinedButton(
        onPressed: onTap,
        style: OutlinedButton.styleFrom(
          backgroundColor: AppColors.white,
          side: BorderSide(color: borderColor),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(999),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: textColor,
          ),
        ),
      ),
    );
  }
}
