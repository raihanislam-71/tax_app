import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_assets.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/primary_button.dart';
import '../controllers/onboarding_controller.dart';
import '../widgets/onboarding_photo_collage.dart';

class OnboardingView extends GetView<OnboardingController> {
  const OnboardingView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SizedBox.expand(
        child: DecoratedBox(
          decoration: const BoxDecoration(
            image: DecorationImage(
              image: AssetImage(AppAssets.createAccountBackground),
              fit: BoxFit.cover,
            ),
          ),
          child: SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    children: [
                      const SizedBox(height: 30),
                      _brand(),
                      SizedBox(height: constraints.maxHeight * 0.12),
                      const OnboardingPhotoCollage(),
                      const SizedBox(height: 28),
                      _headline(),
                      const SizedBox(height: 12),
                      const Text(
                        'TaxRelief AI guides your filing, discovers hidden\ndeductions, and keeps every document\norganized and stress-free.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Color(0xFF526078),
                          fontSize: 13,
                          height: 1.55,
                        ),
                      ),
                      const SizedBox(height: 26),
                      PrimaryButton(
                        label: 'Get Started',
                        onPressed: controller.getStarted,
                      ),
                      SizedBox(height: 5,),
                      TextButton(
                        onPressed: controller.openLogin,
                        child: const Text(
                          'I already have an account',
                          style: TextStyle(color: Color(0xFF8293B0), fontSize: 11),
                        ),
                      ),
                      const SizedBox(height: 6),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _brand() => RichText(
        text: const TextSpan(
          style: TextStyle(fontSize: 23, fontWeight: FontWeight.w700),
          children: [
            TextSpan(
              text: 'TaxRelief',
              style: TextStyle(
                color: AppColors.cyan,
                fontStyle: FontStyle.italic,
                fontWeight: FontWeight.w400,
              ),
            ),
            TextSpan(text: 'gpt.', style: TextStyle(color: AppColors.primary)),
          ],
        ),
      );

  Widget _headline() => const Column(
        children: [
          Text(
            'Take a breath.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.primary,
              fontFamily: 'Georgia',
              fontSize: 29,
              fontWeight: FontWeight.bold,
              height: 1,
            ),
          ),
          Text(
            "You're in a safe space.",
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.primary,
              fontFamily: 'Georgia',
              fontSize: 27,
              fontStyle: FontStyle.italic,
              fontWeight: FontWeight.bold,
              height: 1,
            ),
          ),
        ],
      );
}
