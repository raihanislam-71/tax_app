import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';

class NotificationModel {
  const NotificationModel({
    this.id = '',
    required this.title,
    required this.description,
    required this.timeAgo,
    required this.category,
    required this.icon,
    required this.iconColor,
    required this.iconBgColor,
    this.isUnread = false,
  });

  final String id;
  final String title;
  final String description;
  final String timeAgo;
  final String category;
  final IconData icon;
  final Color iconColor;
  final Color iconBgColor;
  final bool isUnread;

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    final type = (json['type'] as String? ?? 'updates').toLowerCase();
    final (cat, icon, color, bg) = switch (type) {
      'subscription' => (
          'Subscription',
          Icons.workspace_premium_outlined,
          const Color(0xFF8E44AD),
          const Color(0xFFF3EEFD),
        ),
      'fax' => (
          'Fax',
          Icons.print_outlined,
          const Color(0xFF2E9E6B),
          const Color(0xFFEAF8F0),
        ),
      _ => (
          'Updates',
          Icons.notifications_none_rounded,
          AppColors.ink,
          const Color(0xFFF2F4F7),
        ),
    };

    return NotificationModel(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      description: json['message'] as String? ?? json['body'] as String? ?? '',
      timeAgo: _formatDate(json['createdAt'] as String? ?? ''),
      category: cat,
      icon: icon,
      iconColor: color,
      iconBgColor: bg,
      isUnread: !(json['isRead'] as bool? ?? json['read'] as bool? ?? true),
    );
  }

  static String _formatDate(String iso) {
    final dt = DateTime.tryParse(iso);
    if (dt == null) return '';
    final diff = DateTime.now().toUtc().difference(dt.toUtc());
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }

  NotificationModel copyWith({bool? isUnread}) {
    return NotificationModel(
      id: id,
      title: title,
      description: description,
      timeAgo: timeAgo,
      category: category,
      icon: icon,
      iconColor: iconColor,
      iconBgColor: iconBgColor,
      isUnread: isUnread ?? this.isUnread,
    );
  }
}
