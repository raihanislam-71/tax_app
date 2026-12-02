import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_assets.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/app_background_scaffold.dart';
import '../controllers/terms_conditions_controller.dart';
import '../widgets/terms_conditions_header.dart';

class TermsConditionsView extends StatelessWidget {
  const TermsConditionsView({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<TermsConditionsController>(
      builder: (controller) => AppBackgroundScaffold(
        backgroundAsset: AppAssets.legalPageBg,
        body: SafeArea(
              child: RefreshIndicator(
                onRefresh: controller.fetchTerms,
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const TermsConditionsHeader(),
                      const SizedBox(height: 28),
                      Text(
                        controller.section.title,
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w700,
                          color: AppColors.ink,
                          letterSpacing: -0.3,
                        ),
                      ),
                      const SizedBox(height: 16),
                      if (controller.isLoading && controller.paragraphs.isEmpty)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 40),
                          child: Center(child: CircularProgressIndicator()),
                        )
                      else
                        ...controller.paragraphs.map(
                          (paragraph) => Padding(
                            padding: const EdgeInsets.only(bottom: 18),
                            child: Text(
                              paragraph,
                              style: TextStyle(
                                fontSize: 14.5,
                                height: 1.6,
                                fontWeight: FontWeight.w400,
                                color: AppColors.ink.withValues(alpha: 0.78),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
      ),
    );
  }
}
