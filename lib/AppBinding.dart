import 'package:get/get.dart';
import 'package:tax_app/core/controllers/app_controller.dart';
import 'package:tax_app/modules/ai_chat/controllers/ai_chat_controller.dart';
import 'package:tax_app/modules/create_account/controllers/create_account_controller.dart';
import 'package:tax_app/modules/home/controllers/home_controller.dart';
import 'package:tax_app/modules/login/controllers/login_controller.dart';
import 'package:tax_app/modules/new_chat/controllers/new_chat_controller.dart';
import 'package:tax_app/modules/notifications/controllers/notifications_controller.dart';
import 'package:tax_app/modules/onboarding/controllers/onboarding_controller.dart';
import 'package:tax_app/modules/splash/controllers/splash_controller.dart';

class AppBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<AppController>(() => AppController(), fenix: true);
    Get.lazyPut<SplashController>(() => SplashController(), fenix: true);
    Get.lazyPut<HomeController>(() => HomeController(), fenix: true);
    Get.lazyPut<OnboardingController>(() => OnboardingController(), fenix: true);
    Get.lazyPut<CreateAccountController>(
      () => CreateAccountController(),
      fenix: true,
    );
    Get.lazyPut<NotificationsController>(() => NotificationsController(), fenix: true,);
    Get.lazyPut<AiChatController>(() => AiChatController(), fenix: true);
    Get.lazyPut<NewChatController>(() => NewChatController(), fenix: true);
    Get.lazyPut<LoginController>(() => LoginController(), fenix: true);
  }
}
