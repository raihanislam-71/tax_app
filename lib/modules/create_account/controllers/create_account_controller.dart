import 'package:get/get.dart';

import '../../../routes/app_routes.dart';

class CreateAccountController extends GetxController {
  String countryCode = '+27';
  bool isPasswordVisible = false;
  bool isConfirmPasswordVisible = false;

  void updateCountryCode(String value) {
    countryCode = value;
    update();
  }

  void togglePasswordVisibility() {
    isPasswordVisible = !isPasswordVisible;
    update();
  }

  void toggleConfirmPasswordVisibility() {
    isConfirmPasswordVisible = !isConfirmPasswordVisible;
    update();
  }

  void createAccount({
    required String fullName,
    required String email,
    required String phoneNumber,
    required String password,
    required String confirmPassword,
  }) {
    final fields = [fullName, email, phoneNumber, password, confirmPassword];
    if (fields.any((field) => field.trim().isEmpty)) {
      Get.snackbar('Create account', 'Please complete all fields.');
      return;
    }
    if (password != confirmPassword) {
      Get.snackbar('Create account', 'Passwords do not match.');
      return;
    }
    Get.toNamed(AppRoutes.verifyEmail, arguments: email.trim());
  }

  void openLogin() => Get.offNamed(AppRoutes.login);

}
