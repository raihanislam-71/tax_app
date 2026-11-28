import 'package:flutter/material.dart';

import '../constants/app_colors.dart';

class CircularBackButton extends StatelessWidget {
  const CircularBackButton({
    super.key,
    required this.onPressed,
    this.size = 40,
  });

  final VoidCallback onPressed;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.white,
      shape: const CircleBorder(),
      elevation: 1.5,
      shadowColor: Colors.black12,
      child: InkWell(
        onTap: onPressed,
        customBorder: const CircleBorder(),
        child: SizedBox(
          width: size,
          height: size,
          child: const Icon(
            Icons.arrow_back,
            size: 18,
            color: AppColors.primary,
          ),
        ),
      ),
    );
  }
}
