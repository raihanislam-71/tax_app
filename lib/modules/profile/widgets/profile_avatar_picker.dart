import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_assets.dart';
import '../../../core/constants/app_colors.dart';

class ProfileAvatarPicker extends StatelessWidget {
  const ProfileAvatarPicker({
    super.key,
    this.pickedBytes,
    this.avatarUrl,
    required this.onPick,
  });

  final Uint8List? pickedBytes;
  final String? avatarUrl;
  final ValueChanged<bool> onPick;

  void _openOptions() {
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
        decoration: const BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library_outlined, color: AppColors.ink),
              title: const Text('Choose from Device', style: TextStyle(fontWeight: FontWeight.w600)),
              onTap: () {
                Get.back();
                onPick(false);
              },
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt_outlined, color: AppColors.cyan),
              title: const Text('Take Photo', style: TextStyle(fontWeight: FontWeight.w600)),
              onTap: () {
                Get.back();
                onPick(true);
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    Widget imageWidget;
    if (pickedBytes != null) {
      imageWidget = Image.memory(pickedBytes!, width: 76, height: 76, fit: BoxFit.cover);
    } else if (avatarUrl != null && avatarUrl!.isNotEmpty) {
      imageWidget = Image.network(
        avatarUrl!,
        width: 76,
        height: 76,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => Image.asset(AppAssets.avatar, width: 76, height: 76, fit: BoxFit.cover),
      );
    } else {
      imageWidget = Image.asset(AppAssets.avatar, width: 76, height: 76, fit: BoxFit.cover);
    }

    return InkWell(
      onTap: _openOptions,
      borderRadius: BorderRadius.circular(999),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          ClipOval(child: imageWidget),
          Positioned(
            right: -2,
            bottom: -2,
            child: Container(
              width: 26,
              height: 26,
              decoration: BoxDecoration(
                color: AppColors.white,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.border),
              ),
              child: const Icon(Icons.camera_alt_outlined, size: 14, color: AppColors.cyan),
            ),
          ),
        ],
      ),
    );
  }
}
