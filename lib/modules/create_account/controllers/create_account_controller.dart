import 'package:get/get.dart';

import '../../../core/constants/api_endpoints.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/models/network_models.dart';
import '../../../core/utils/app_snackbar.dart';
import '../../../core/utils/app_validators.dart';
import '../../../routes/app_routes.dart';

class CreateAccountController extends GetxController {
  String countryCode = '+27';
  bool isPasswordVisible = false;
  bool isConfirmPasswordVisible = false;
  bool isLoading = false;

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

  Future<void> createAccount({
    required String fullName,
    required String email,
    required String phoneNumber,
    required String password,
    required String confirmPassword,
  }) async {
    final error = AppValidators.validateRequired(fullName, 'full name') ??
        AppValidators.validateEmail(email) ??
        AppValidators.validatePhone(phoneNumber) ??
        AppValidators.validatePassword(password) ??
        AppValidators.validateConfirmPassword(confirmPassword, password);
    if (error != null) {
      AppSnackbar.showError(title: 'Create account', message: error);
      return;
    }

    isLoading = true;
    update();

    final request = RegisterRequest(
      fullName: fullName.trim(),
      email: email.trim(),
      phoneCode: countryCode,
      phone: phoneNumber.trim(),
      password: password,
    );

    final response = await ApiClient.post(
      ApiEndpoints.register,
      body: request.toJson(),
      withAuth: false,
    );

    isLoading = false;
    update();

    if (response.success) {
      AppSnackbar.showSuccess(
        title: 'Create account',
        message: 'Account created! Please verify your email.',
      );
      Get.toNamed(AppRoutes.verifyEmail, arguments: email.trim());
    } else {
      AppSnackbar.showError(
        title: 'Create account',
        message: response.message.isNotEmpty
            ? response.message
            : 'Registration failed. Please try again.',
      );
    }
  }

  void openLogin() => Get.offNamed(AppRoutes.login);
}
