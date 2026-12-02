import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_assets.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/app_background_scaffold.dart';
import '../../../core/widgets/app_logo.dart';
import '../controllers/splash_controller.dart';

class SplashView extends StatelessWidget {
  const SplashView({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<SplashController>(
      builder: (_) => const AppBackgroundScaffold(
        backgroundAsset: AppAssets.splashBackground,
        backgroundColor: AppColors.paleCyan,
        body: Center(
          child: AppLogo(assetPath: AppAssets.splashLogo, width: 272),
        ),
      ),
    );
  }
}
