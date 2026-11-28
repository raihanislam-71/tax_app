// ignore_for_file: file_names

import 'package:get/get.dart';

import 'core/controllers/app_controller.dart';
import 'modules/create_account/controllers/create_account_controller.dart';
import 'modules/login/controllers/login_controller.dart';
import 'modules/onboarding/controllers/onboarding_controller.dart';
import 'modules/splash/controllers/splash_controller.dart';

class AppBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<AppController>(() => AppController(), fenix: true);
    Get.lazyPut<SplashController>(() => SplashController(), fenix: true);
    Get.lazyPut<OnboardingController>(() => OnboardingController(), fenix: true);
    Get.lazyPut<CreateAccountController>(
      () => CreateAccountController(),
      fenix: true,
    );
    Get.lazyPut<LoginController>(() => LoginController(), fenix: true);
  }
}
