import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_assets.dart';
import '../controllers/home_controller.dart';
import '../widgets/ask_question_section.dart';
import '../widgets/home_bottom_nav_bar.dart';
import '../widgets/home_header.dart';
import '../widgets/recent_activities_section.dart';
import '../widgets/tax_resources_section.dart';
import '../widgets/trial_banner_card.dart';

class HomeView extends StatelessWidget {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<HomeController>(
      init: HomeController(),
      builder: (controller) {
        return Scaffold(
          extendBody: true,
          bottomNavigationBar: HomeBottomNavBar(
            currentIndex: controller.currentNavIndex,
            onTap: controller.changeNavIndex,
          ),
          body: Stack(
            children: [
              Positioned.fill(
                child: Image.asset(
                  AppAssets.homepageBg,
                  fit: BoxFit.cover,
                ),
              ),
              SafeArea(
                bottom: false,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 110),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      HomeHeader(
                        userName: controller.userName,
                        notificationCount: controller.notificationCount,
                      ),
                      const SizedBox(height: 18),
                      TrialBannerCard(
                        timeRemaining: controller.trialRemaining,
                      ),
                      const SizedBox(height: 24),
                      AskQuestionSection(
                        textController: controller.questionController,
                        suggestions: controller.suggestionChips,
                        onSuggestionTap: controller.selectSuggestion,
                        onSubmit: controller.submitQuestion,
                      ),
                      const SizedBox(height: 24),
                      RecentActivitiesSection(
                        activities: controller.recentActivities,
                      ),
                      const SizedBox(height: 24),
                      TaxResourcesSection(
                        categories: controller.resourceCategories,
                        selectedCategoryIndex: controller.selectedCategoryIndex,
                        onSelectCategory: controller.selectCategory,
                        resources: controller.filteredResources,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
