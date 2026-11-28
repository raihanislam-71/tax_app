import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';

class CreateAccountInputField extends StatelessWidget {
  const CreateAccountInputField({
    super.key,
    required this.label,
    required this.hint,
    required this.controller,
    this.obscureText = false,
    this.onVisibilityPressed,
  });

  final String label;
  final String hint;
  final TextEditingController controller;
  final bool obscureText;
  final VoidCallback? onVisibilityPressed;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTextStyles.label.copyWith(fontSize: 11)),
        const SizedBox(height: 3),
        SizedBox(
          height: 44,
          child: TextField(
            controller: controller,
            obscureText: obscureText,
            style: const TextStyle(fontSize: 14, color: AppColors.primary),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: AppTextStyles.body.copyWith(fontSize: 13),
              filled: true,
              fillColor: AppColors.white,
              contentPadding: const EdgeInsets.symmetric(horizontal: 14),
              suffixIcon: onVisibilityPressed == null
                  ? null
                  : IconButton(
                      onPressed: onVisibilityPressed,
                      padding: EdgeInsets.zero,
                      icon: Icon(
                        obscureText ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                        size: 17,
                        color: AppColors.lightGrey,
                      ),
                    ),
              enabledBorder: _border(),
              focusedBorder: _border(AppColors.cyan),
            ),
          ),
        ),
      ],
    );
  }

  OutlineInputBorder _border([Color color = AppColors.border]) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(22),
      borderSide: BorderSide(color: color),
    );
  }
}
