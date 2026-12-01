import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_assets.dart';
import '../../../core/utils/app_snackbar.dart';
import '../../../core/utils/app_validators.dart';
import '../../../core/utils/password_text_editing_controller.dart';
import '../../../core/widgets/account_recovery_heading.dart';
import '../../../core/widgets/app_background_scaffold.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/circular_back_button.dart';
import '../../../core/widgets/primary_button.dart';
import '../controllers/reset_password_controller.dart';

class ResetPasswordView extends StatefulWidget {
  const ResetPasswordView({super.key});

  @override
  State<ResetPasswordView> createState() => _ResetPasswordViewState();
}

class _ResetPasswordViewState extends State<ResetPasswordView> {
  final _formKey = GlobalKey<FormState>();
  final _currentPasswordController = PasswordTextEditingController();
  final _newPasswordController = PasswordTextEditingController();
  final _confirmPasswordController = PasswordTextEditingController();
  late final ResetPasswordController _controller;

  @override
  void initState() {
    super.initState();
    _controller = Get.find<ResetPasswordController>();
  }

  @override
  void dispose() {
    _currentPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) {
      AppSnackbar.showError(
        title: 'Reset Password',
        message: 'Please fix the errors in the form.',
      );
      return;
    }
    _controller.saveChanges(
      currentPassword: _currentPasswordController.text,
      newPassword: _newPasswordController.text,
      confirmPassword: _confirmPasswordController.text,
    );
  }

  @override
  Widget build(BuildContext context) {
    return AppBackgroundScaffold(
      backgroundAsset: AppAssets.loginBackground,
      body: SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minHeight: constraints.maxHeight),
                    child: GetBuilder<ResetPasswordController>(
                      builder: (controller) {
                        final model = controller.state;
                        return Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: Form(
                            key: _formKey,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const SizedBox(height: 14),
                                CircularBackButton(onPressed: controller.goBack),
                                SizedBox(height: constraints.maxHeight * 0.04),
                                const AccountRecoveryHeading(
                                  eyebrow: 'ACCOUNT RECOVERY',
                                  title: 'Reset Password',
                                  subtitle:
                                      'Enter your new password and make sure you remember it',
                                ),
                                const SizedBox(height: 26),
                                if (!controller.isResetFlow) ...[
                                  AppTextField(
                                    label: 'Current Password',
                                    hint: 'Enter current password',
                                    controller: _currentPasswordController,
                                    obscureText: !model.isCurrentPasswordVisible,
                                    onVisibilityPressed: controller
                                        .toggleCurrentPasswordVisibility,
                                    textInputAction: TextInputAction.next,
                                    validator: (v) =>
                                        AppValidators.validatePassword(v ?? ''),
                                  ),
                                  const SizedBox(height: 16),
                                ],
                                AppTextField(
                                  label: 'New Password',
                                  hint: 'Enter new password',
                                  controller: _newPasswordController,
                                  obscureText: !model.isNewPasswordVisible,
                                  onVisibilityPressed:
                                      controller.toggleNewPasswordVisibility,
                                  textInputAction: TextInputAction.next,
                                  validator: (v) =>
                                      AppValidators.validatePassword(v ?? ''),
                                ),
                                const SizedBox(height: 16),
                                AppTextField(
                                  label: 'Confirm Password',
                                  hint: 'Confirm new password',
                                  controller: _confirmPasswordController,
                                  obscureText: !model.isConfirmPasswordVisible,
                                  onVisibilityPressed:
                                      controller.toggleConfirmPasswordVisibility,
                                  textInputAction: TextInputAction.done,
                                  validator: (v) =>
                                      AppValidators.validateConfirmPassword(
                                    v ?? '',
                                    _newPasswordController.text,
                                  ),
                                ),
                                const SizedBox(height: 26),
                                PrimaryButton(
                                  label: 'Save Changes',
                                  height: 56,
                                  isLoading: controller.isLoading,
                                  onPressed: _submit,
                                ),
                                const SizedBox(height: 20),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                );
              },
            ),
      ),
    );
  }
}
