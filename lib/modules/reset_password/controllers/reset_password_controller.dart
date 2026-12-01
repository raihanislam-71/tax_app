import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/api_endpoints.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/token_storage.dart';
import '../../../core/utils/app_snackbar.dart';
import '../../../core/utils/app_validators.dart';
import '../../../routes/app_routes.dart';
import '../models/reset_password_model.dart';
import '../widgets/password_changed_dialog.dart';

class ResetPasswordController extends GetxController {
  ResetPasswordModel state = const ResetPasswordModel();
  bool isLoading = false;
  String? _resetToken;

  bool get isResetFlow => _resetToken != null && _resetToken!.isNotEmpty;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments;
    if (args is Map && args['resetToken'] is String) {
      _resetToken = args['resetToken'] as String;
    }
  }

  void toggleCurrentPasswordVisibility() {
    state = state.copyWith(
      isCurrentPasswordVisible: !state.isCurrentPasswordVisible,
    );
    update();
  }

  void toggleNewPasswordVisibility() {
    state = state.copyWith(
      isNewPasswordVisible: !state.isNewPasswordVisible,
    );
    update();
  }

  void toggleConfirmPasswordVisibility() {
    state = state.copyWith(
      isConfirmPasswordVisible: !state.isConfirmPasswordVisible,
    );
    update();
  }

  Future<void> saveChanges({
    required String currentPassword,
    required String newPassword,
    required String confirmPassword,
  }) async {
    final error = AppValidators.validatePassword(newPassword) ??
        AppValidators.validateConfirmPassword(
          confirmPassword,
          newPassword,
        );
    if (error != null) {
      AppSnackbar.showError(title: 'Reset Password', message: error);
      return;
    }

    isLoading = true;
    update();

    final ApiResponse response;

    if (_resetToken != null && _resetToken!.isNotEmpty) {
      // Forgot password flow → reset-password API
      response = await ApiClient.post(
        ApiEndpoints.resetPassword,
        body: {
          'resetToken': _resetToken,
          'password': newPassword,
        },
        withAuth: false,
      );
    } else {
      // Logged-in user → change-password API
      response = await ApiClient.post(
        ApiEndpoints.changePassword,
        body: {
          'currentPassword': currentPassword,
          'newPassword': newPassword,
        },
      );
    }

    isLoading = false;
    update();

    if (response.success) {
      // Save new tokens if returned (change-password)
      if (response.data != null &&
          response.data is Map<String, dynamic>) {
        final data = response.data as Map<String, dynamic>;
        if (data['accessToken'] != null) {
          await TokenStorage.saveTokens(
            accessToken: data['accessToken'] as String,
            refreshToken: data['refreshToken'] as String? ??
                TokenStorage.getRefreshToken() ??
                '',
          );
        }
      }

      Get.dialog(
        PasswordChangedDialog(onGoToHomepage: goToHomepage),
        barrierDismissible: false,
        barrierColor: Colors.black.withValues(alpha: 0.42),
      );
    } else {
      AppSnackbar.showError(
        title: 'Reset Password',
        message: response.message.isNotEmpty
            ? response.message
            : 'Failed to reset password.',
      );
    }
  }

  void goToHomepage() {
    if (Get.isDialogOpen ?? false) {
      Get.back();
    }
    final hasToken = (TokenStorage.getAccessToken() ?? '').isNotEmpty;
    Get.offAllNamed(hasToken ? AppRoutes.home : AppRoutes.login);
  }

  void goBack() => Get.back();
}
