import 'package:get/get.dart';

import '../../../core/constants/api_endpoints.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/models/network_models.dart';
import '../../../core/network/token_storage.dart';
import '../../../core/utils/app_snackbar.dart';
import '../../../core/utils/app_validators.dart';
import '../../../routes/app_routes.dart';
import '../../home/controllers/home_controller.dart';
import '../../profile/controllers/profile_controller.dart';

class LoginController extends GetxController {
  bool isPasswordVisible = false;
  bool isLoading = false;

  void togglePasswordVisibility() {
    isPasswordVisible = !isPasswordVisible;
    update();
  }

  void openForgotPassword() => Get.toNamed(AppRoutes.verificationCode);

  void openCreateAccount() => Get.toNamed(AppRoutes.createAccount);

  Future<void> submitLogin({
    required String email,
    required String password,
  }) async {
    final error = AppValidators.validateEmail(email) ??
        AppValidators.validatePassword(password);
    if (error != null) {
      AppSnackbar.showError(title: 'Login', message: error);
      return;
    }

    isLoading = true;
    update();

    final request = LoginRequest(
      email: email.trim(),
      password: password,
    );

    final response = await ApiClient.post(
      ApiEndpoints.login,
      body: request.toJson(),
      withAuth: false,
    );

    isLoading = false;
    update();

    if (response.success && response.data != null) {
      final authData = AuthResponseModel.fromJson(
        response.data as Map<String, dynamic>,
      );
      await TokenStorage.saveTokens(
        accessToken: authData.accessToken,
        refreshToken: authData.refreshToken,
      );
      if (Get.isRegistered<HomeController>()) {
        Get.find<HomeController>().fetchHome();
      }
      if (Get.isRegistered<ProfileController>()) {
        Get.find<ProfileController>().fetchProfile();
      }
      AppSnackbar.showSuccess(
        title: 'Login',
        message: 'Login successful.',
      );
      Get.offAllNamed(AppRoutes.home);
    } else {
      AppSnackbar.showError(
        title: 'Login',
        message: response.message.isNotEmpty
            ? response.message
            : 'Login failed. Please try again.',
      );
    }
  }
}
