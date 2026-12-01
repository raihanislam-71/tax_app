import 'dart:async';

import 'package:get/get.dart';

import '../../../core/constants/api_endpoints.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/models/network_models.dart';
import '../../../core/network/token_storage.dart';
import '../../../core/utils/app_snackbar.dart';
import '../../../routes/app_routes.dart';
import '../../home/controllers/home_controller.dart';
import '../../profile/controllers/profile_controller.dart';
import '../models/verify_email_model.dart';

class VerifyEmailController extends GetxController {
  static const int _initialResendSeconds = 34;
  static const String _defaultEmail = 'keira@example.com';

  VerifyEmailModel state = const VerifyEmailModel(email: _defaultEmail);
  String _nextRoute = AppRoutes.home;
  bool isLoading = false;
  Timer? _resendTimer;

  @override
  void onInit() {
    super.onInit();
    state = state.copyWith(email: _resolveEmailArgument());
    _nextRoute = _resolveNextRoute();
    _startResendTimer();
  }

  String _resolveNextRoute() {
    final args = Get.arguments;
    if (args is Map && args['nextRoute'] is String) {
      return args['nextRoute'] as String;
    }
    return AppRoutes.home;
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

  void _startResendTimer() {
    _resendTimer?.cancel();
    state = state.copyWith(remainingSeconds: _initialResendSeconds);
    update();

    _resendTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (state.remainingSeconds <= 1) {
        timer.cancel();
        state = state.copyWith(remainingSeconds: 0);
      } else {
        state = state.copyWith(
          remainingSeconds: state.remainingSeconds - 1,
        );
      }
      update();
    });
  }

  void updateOtpCode(String code) {
    state = state.copyWith(otpCode: code);
    update();
  }

  Future<void> resendCode() async {
    if (!state.canResend) return;

    final purpose =
        _nextRoute == AppRoutes.resetPassword ? 'reset' : 'verify';
    final response = await ApiClient.post(
      ApiEndpoints.resendOtp,
      body: {'email': state.email, 'purpose': purpose},
      withAuth: false,
    );

    if (response.success) {
      _startResendTimer();
      AppSnackbar.showSuccess(
        title: 'Code Sent',
        message: 'A new verification code was sent to ${state.email}.',
      );
    } else {
      AppSnackbar.showError(
        title: 'Resend Code',
        message: response.message.isNotEmpty
            ? response.message
            : 'Could not resend code. Please try again.',
      );
    }
  }

  Future<void> verifyEmail() async {
    if (!state.isCodeComplete) {
      AppSnackbar.showError(
        title: 'Verify Email',
        message: 'Please enter the complete 6-digit verification code.',
      );
      return;
    }

    isLoading = true;
    update();

    if (_nextRoute == AppRoutes.resetPassword) {
      await _verifyResetOtp();
    } else {
      await _verifyEmailOtp();
    }

    isLoading = false;
    update();
  }

  Future<void> _verifyEmailOtp() async {
    final response = await ApiClient.post(
      ApiEndpoints.verifyEmail,
      body: {'email': state.email, 'otp': state.otpCode},
      withAuth: false,
    );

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
      Get.offAllNamed(AppRoutes.home);
    } else {
      AppSnackbar.showError(
        title: 'Verification Failed',
        message: response.message.isNotEmpty
            ? response.message
            : 'Invalid code. Please try again.',
      );
    }
  }

  Future<void> _verifyResetOtp() async {
    final response = await ApiClient.post(
      ApiEndpoints.verifyResetOtp,
      body: {'email': state.email, 'otp': state.otpCode},
      withAuth: false,
    );

    if (response.success && response.data != null) {
      final data = response.data as Map<String, dynamic>;
      final resetToken = data['resetToken'] as String? ?? '';
      Get.offNamed(
        AppRoutes.resetPassword,
        arguments: {'resetToken': resetToken},
      );
    } else {
      AppSnackbar.showError(
        title: 'Verification Failed',
        message: response.message.isNotEmpty
            ? response.message
            : 'Invalid code. Please try again.',
      );
    }
  }

  void changeEmail() {
    Get.back();
  }

  @override
  void onClose() {
    _resendTimer?.cancel();
    super.onClose();
  }
}
