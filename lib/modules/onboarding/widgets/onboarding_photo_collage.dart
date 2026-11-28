import 'package:flutter/material.dart';

import '../../../core/constants/app_assets.dart';
import '../../../core/constants/app_colors.dart';

class OnboardingPhotoCollage extends StatelessWidget {
  const OnboardingPhotoCollage({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 180,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(
            left: 0,
            top: 0,
            child: Transform.rotate(
              angle: -0.12,
              child: _photo(AppAssets.onboardingPhotoLeft, 112, 145),
            ),
          ),
          Positioned(
            right: 0,
            top: 0,
            child: Transform.rotate(
              angle: 0.12,
              child: _photo(AppAssets.onboardingPhotoRight, 112, 145),
            ),
          ),
          _photo(AppAssets.onboardingPhotoMain, 136, 168),
        ],
      ),
    );
  }

  Widget _photo(String asset, double width, double height) {
    return Container(
      width: width,
      height: height,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: AppColors.white, width: 2),
        boxShadow: const [
          BoxShadow(
            color: Color(0x22000000),
            blurRadius: 8,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Image.asset(asset, fit: BoxFit.cover),
    );
  }
}
