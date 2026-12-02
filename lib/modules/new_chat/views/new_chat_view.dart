import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_assets.dart';
import '../../../core/widgets/app_background_scaffold.dart';
import '../../../routes/app_routes.dart';
import '../../home/controllers/home_controller.dart';
import '../../home/widgets/home_bottom_nav_bar.dart';
import '../widgets/new_chat_body.dart';

class NewChatView extends StatelessWidget {
  const NewChatView({super.key});

  @override
  Widget build(BuildContext context) {
    return AppBackgroundScaffold(
      backgroundAsset: AppAssets.homepageBg,
      extendBody: true,
      bottomNavigationBar: HomeBottomNavBar(
        currentIndex: 4,
        onTap: (index) {
          Get.find<HomeController>().changeNavIndex(index);
          Get.until((route) => route.settings.name == AppRoutes.home);
        },
      ),
      body: const NewChatBody(),
    );
  }
}
