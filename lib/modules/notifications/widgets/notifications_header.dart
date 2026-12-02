import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_colors.dart';

class NotificationsHeader extends StatelessWidget {
  const NotificationsHeader({
    super.key,
    required this.onMarkAllRead,
    required this.onSearchTap,
    this.isSearchVisible = false,
    this.searchHint = 'Search notifications...',
    this.onSearchChanged,
  });

  final VoidCallback onMarkAllRead;
  final VoidCallback onSearchTap;
  final bool isSearchVisible;
  final String searchHint;
  final ValueChanged<String>? onSearchChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _circleButton(
          icon: Icons.arrow_back,
          onTap: () => Get.back(),
        ),
        const SizedBox(width: 12),
        if (isSearchVisible) ...[
          Expanded(
            child: SizedBox(
              height: 38,
              child: TextField(
                autofocus: true,
                onChanged: onSearchChanged,
                style: const TextStyle(fontSize: 13.5, color: AppColors.ink),
                decoration: InputDecoration(
                  isDense: true,
                  hintText: searchHint,
                  hintStyle: const TextStyle(fontSize: 13, color: AppColors.grey),
                  prefixIcon: const Icon(Icons.search, size: 17, color: AppColors.grey),
                  filled: true,
                  fillColor: AppColors.white,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(999),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          _circleButton(
            icon: Icons.close,
            onTap: onSearchTap,
          ),
        ] else ...[
          const Text(
            'Notifications',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: AppColors.ink,
            ),
          ),
          const Spacer(),
          GestureDetector(
            onTap: onMarkAllRead,
            child: const Text(
              'Mark all read',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.ink,
              ),
            ),
          ),
          const SizedBox(width: 10),
          _circleButton(
            icon: Icons.search,
            onTap: onSearchTap,
          ),
        ],
      ],
    );
  }

  Widget _circleButton({
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: Container(
        width: 38,
        height: 38,
        decoration: const BoxDecoration(
          color: AppColors.white,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Color(0x120A2540),
              blurRadius: 8,
              offset: Offset(0, 3),
            ),
          ],
        ),
        child: Icon(icon, size: 18, color: AppColors.ink),
      ),
    );
  }
}
