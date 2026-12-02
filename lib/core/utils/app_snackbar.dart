import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../constants/app_colors.dart';

class AppSnackbar {
  AppSnackbar._();

  static void showSuccess({
    required String title,
    required String message,
  }) {
    _show(
      title: title,
      message: message,
      backgroundColor: AppColors.success,
      icon: Icons.check_circle_outline,
    );
  }

  static void showError({
    required String title,
    required String message,
  }) {
    _show(
      title: title,
      message: message,
      backgroundColor: AppColors.error,
      icon: Icons.error_outline,
    );
  }

  static void showDelete({
    required String title,
    required String message,
  }) {
    _show(
      title: title,
      message: message,
      backgroundColor: AppColors.error,
      icon: Icons.delete_outline,
    );
  }

  static void showInfo({
    required String title,
    required String message,
  }) {
    _show(
      title: title,
      message: message,
      backgroundColor: AppColors.cyan,
      icon: Icons.info_outline,
    );
  }

  static void showWarning({
    required String title,
    required String message,
  }) {
    _show(
      title: title,
      message: message,
      backgroundColor: AppColors.gold,
      icon: Icons.warning_amber_rounded,
    );
  }

  static void _show({
    required String title,
    required String message,
    required Color backgroundColor,
    required IconData icon,
  }) {
    if (Get.isSnackbarOpen) {
      Get.closeCurrentSnackbar();
    }
    Get.snackbar(
      title,
      message,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: backgroundColor,
      colorText: AppColors.white,
      icon: Icon(icon, color: AppColors.white, size: 22),
      margin: const EdgeInsets.all(16),
      borderRadius: 14,
      duration: const Duration(seconds: 3),
    );
  }
}
