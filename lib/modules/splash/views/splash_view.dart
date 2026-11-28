import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_assets.dart';
import '../controllers/splash_controller.dart';

class SplashView extends StatelessWidget {
  const SplashView({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<SplashController>(
      init: SplashController(),
      builder: (_) {
        return Scaffold(
          body: SizedBox.expand(
            child: Image.asset(
              AppAssets.splashBackground,
              fit: BoxFit.cover,
            ),
          ),
        );
      },
    );
  }
}
