import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_assets.dart';
import '../../../routes/app_routes.dart';
import '../../new_chat/widgets/new_chat_body.dart';
import '../controllers/home_controller.dart';
import '../widgets/home_bottom_nav_bar.dart';
import '../widgets/home_tab_body.dart';
import '../widgets/nav_tab_content.dart';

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
              IndexedStack(
                index: controller.currentNavIndex,
                children: [
                  HomeTabBody(controller: controller),
                  const NavTabContent(
                    icon: Icons.receipt_long_outlined,
                    title: 'Tax Services',
                    subtitle:
                        'Explore tax planning, deductions, and filing resources.',
                  ),
                  const NavTabContent(
                    icon: Icons.description_outlined,
                    title: 'Documents',
                    subtitle:
                        'Manage and review your uploaded tax documents.',
                  ),
                  NavTabContent(
                    icon: Icons.person_outline_rounded,
                    title: 'Account',
                    subtitle:
                        'Manage your profile, preferences, and subscription.',
                    actions: [
                      NavTabAction(
                        icon: Icons.workspace_premium_outlined,
                        label: 'My Subscription',
                        onTap: () => Get.toNamed(AppRoutes.mySubscription),
                      ),
                      NavTabAction(
                        icon: Icons.hourglass_bottom_outlined,
                        label: 'Free Trial Status',
                        onTap: () => Get.toNamed(AppRoutes.trialEnded),
                      ),
                      NavTabAction(
                        icon: Icons.star_outline_rounded,
                        label: 'Upgrade Plan',
                        onTap: () => Get.toNamed(AppRoutes.upgrade),
                      ),
                    ],
                  ),
                  const NewChatBody(),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
