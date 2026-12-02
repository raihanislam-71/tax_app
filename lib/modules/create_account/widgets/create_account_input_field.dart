import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../core/utils/password_text_editing_controller.dart';

class CreateAccountInputField extends StatelessWidget {
  const CreateAccountInputField({
    super.key,
    required this.label,
    required this.hint,
    required this.controller,
    this.obscureText = false,
    this.onVisibilityPressed,
    this.validator,
    this.keyboardType,
  });

  final String label;
  final String hint;
  final TextEditingController controller;
  final bool obscureText;
  final VoidCallback? onVisibilityPressed;
  final String? Function(String?)? validator;
  final TextInputType? keyboardType;

  @override
  Widget build(BuildContext context) {
    final passwordController = controller is PasswordTextEditingController
        ? controller as PasswordTextEditingController
        : null;
    if (passwordController != null) {
      passwordController.obscureText = obscureText;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTextStyles.label.copyWith(fontSize: 12.5)),
        const SizedBox(height: 6),
        TextFormField(
          controller: controller,
          obscureText: passwordController == null && obscureText,
          autocorrect: passwordController == null && !obscureText,
          enableSuggestions: passwordController == null && !obscureText,
          enableInteractiveSelection: !obscureText,
          keyboardType: passwordController != null && obscureText
              ? TextInputType.visiblePassword
              : keyboardType,
          validator: validator,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          style: const TextStyle(fontSize: 14.5, color: AppColors.primary),
          decoration: InputDecoration(
            isDense: true,
            hintText: hint,
            hintStyle: AppTextStyles.body.copyWith(
              fontSize: 14,
              color: AppColors.lightGrey,
            ),
            filled: true,
            fillColor: AppColors.white,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 18,
              vertical: 15,
            ),
            suffixIconConstraints: const BoxConstraints(
              minWidth: 44,
              minHeight: 44,
            ),
            suffixIcon: onVisibilityPressed == null
                ? null
                : IconButton(
                    onPressed: onVisibilityPressed,
                    padding: EdgeInsets.zero,
                    icon: Icon(
                      obscureText
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                      size: 18,
                      color: AppColors.lightGrey,
                    ),
                  ),
            enabledBorder: _border(),
            focusedBorder: _border(AppColors.cyan),
            errorBorder: _border(AppColors.error),
            focusedErrorBorder: _border(AppColors.error),
          ),
        ),
      ],
    );
  }

  OutlineInputBorder _border([Color color = AppColors.border]) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(24),
      borderSide: BorderSide(color: color),
    );
  }
}
