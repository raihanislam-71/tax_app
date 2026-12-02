import 'package:get/get.dart';

import '../../../core/constants/api_endpoints.dart';
import '../../../core/network/api_client.dart';
import '../../../core/utils/app_snackbar.dart';
import '../../../routes/app_routes.dart';
import '../models/verification_code_model.dart';

class VerificationCodeController extends GetxController {
  static const String _defaultEmail = 'tan@gmail.com';

  VerificationCodeModel state =
      const VerificationCodeModel(email: _defaultEmail);
  bool isLoading = false;

  @override
  void onInit() {
    super.onInit();
    state = state.copyWith(email: _resolveEmailArgument());
  }

  String _resolveEmailArgument() {
    final args = Get.arguments;
    if (args is String && args.trim().isNotEmpty) {
      return args.trim();
    }
    if (args is Map && args['email'] is String) {
      final email = (args['email'] as String).trim();
      if (email.isNotEmpty) return email;
    }
    return _defaultEmail;
  }

  Future<void> sendCode(String inputEmail) async {
    final trimmed = inputEmail.trim();
    final updated = state.copyWith(email: trimmed);

    if (trimmed.isEmpty || !updated.isValidEmail) {
      AppSnackbar.showError(
        title: 'Account Recovery',
        message: 'Please enter a valid email address.',
      );
      return;
    }

    isLoading = true;
    state = updated;
    update();

    final response = await ApiClient.post(
      ApiEndpoints.forgotPassword,
      body: {'email': trimmed},
      withAuth: false,
    );

    isLoading = false;
    update();

    if (response.success) {
      Get.toNamed(
        AppRoutes.verifyEmail,
        arguments: {
          'email': trimmed,
          'nextRoute': AppRoutes.resetPassword,
        },
      );
    } else {
      AppSnackbar.showError(
        title: 'Account Recovery',
        message: response.message.isNotEmpty
            ? response.message
            : 'Failed to send verification code. Please try again.',
      );
    }
  }

  void goBack() => Get.back();
}
