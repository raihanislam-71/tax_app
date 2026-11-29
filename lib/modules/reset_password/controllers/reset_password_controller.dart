import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/utils/app_snackbar.dart';
import '../../../core/utils/app_validators.dart';
import '../../../routes/app_routes.dart';
import '../models/reset_password_model.dart';
import '../widgets/password_changed_dialog.dart';

class ResetPasswordController extends GetxController {
  ResetPasswordModel state = const ResetPasswordModel();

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

  void saveChanges({
    required String currentPassword,
    required String newPassword,
    required String confirmPassword,
  }) {
    final error = AppValidators.validatePassword(currentPassword) ??
        AppValidators.validatePassword(newPassword) ??
        AppValidators.validateConfirmPassword(confirmPassword, newPassword);
    if (error != null) {
      AppSnackbar.showError(title: 'Reset Password', message: error);
      return;
    }

    Get.dialog(
      PasswordChangedDialog(onGoToHomepage: goToHomepage),
      barrierDismissible: false,
      barrierColor: Colors.black.withValues(alpha: 0.42),
    );
  }

  void goToHomepage() {
    if (Get.isDialogOpen ?? false) {
      Get.back();
    }
    Get.offAllNamed(AppRoutes.home);
  }

  void goBack() => Get.back();
}
