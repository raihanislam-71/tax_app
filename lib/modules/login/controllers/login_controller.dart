import 'package:get/get.dart';

import '../../../routes/app_routes.dart';

class LoginController extends GetxController {
  bool isPasswordVisible = false;

  void togglePasswordVisibility() {
    isPasswordVisible = !isPasswordVisible;
    update();
  }

  void openForgotPassword() => Get.toNamed(AppRoutes.verificationCode);

  void openCreateAccount() => Get.toNamed(AppRoutes.createAccount);

  void submitLogin({required String email, required String password}) {
    if (email.trim().isEmpty || password.isEmpty) {
      Get.snackbar('Login', 'Enter your email and password.');
      return;
    }
    Get.snackbar('Login', 'Connect your authentication service to continue.');
  }

}
