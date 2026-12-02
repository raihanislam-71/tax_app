class PlanBannerModel {
  const PlanBannerModel({
    this.title = 'Free Trial Active',
    this.subtitle = 'Enjoy Premium features',
    this.timeRemaining = 'Free Plan',
    this.buttonLabel = 'Upgrade Plan',
    this.isPremium = false,
    this.isExpired = false,
  });

  final String title;
  final String subtitle;
  final String timeRemaining;
  final String buttonLabel;
  final bool isPremium;
  final bool isExpired;

  factory PlanBannerModel.fromJson(
    Map<String, dynamic> banner, {
    Map<String, dynamic>? subscription,
  }) {
    final subStatus = subscription?['status']?.toString().toLowerCase() ?? '';
    final subTier = (subscription?['tier'] ?? subscription?['planKey'] ?? '').toString().toLowerCase();
    final bannerTier = (banner['tier'] ?? 'free').toString().toLowerCase();
    final status = (subStatus.isNotEmpty ? subStatus : (banner['status'] ?? '').toString().toLowerCase());

    final tier = subTier.isNotEmpty ? subTier : bannerTier;
    final isCancelled = status == 'cancelled' || status == 'canceled' || status == 'inactive';
    final isPremium = !isCancelled && (tier == 'premium' || tier == 'monthly' || tier == 'annual');
    final isExpired = status == 'expired' || status == 'trial_expired';

    if (!isPremium && banner['title']?.toString().toLowerCase().contains('premium') == true) {
      return PlanBannerModel(isPremium: false, isExpired: isExpired);
    }

    final title = banner['title']?.toString().trim();
    final subtitle = banner['subtitle']?.toString().trim();
    final remaining = (banner['timeRemaining'] ??
            banner['remaining'] ??
            banner['expiresIn'] ??
            banner['badge'] ??
            subscription?['remainingText'])
        ?.toString()
        .trim();
    final cta = (banner['ctaLabel'] ?? banner['buttonText'])?.toString().trim();

    return PlanBannerModel(
      title: (title != null && title.isNotEmpty)
          ? title
          : (isPremium ? 'Premium Plan Active' : 'Free Trial Active'),
      subtitle: (subtitle != null && subtitle.isNotEmpty)
          ? subtitle
          : 'Enjoy Premium features',
      timeRemaining: (remaining != null && remaining.isNotEmpty)
          ? remaining
          : (isPremium ? 'Active Subscription' : 'Free Plan'),
      buttonLabel: (cta != null && cta.isNotEmpty)
          ? cta
          : (isPremium ? 'Manage Plan' : 'Upgrade Plan'),
      isPremium: isPremium,
      isExpired: isExpired,
    );
  }
}

class RecentActivityModel {
  const RecentActivityModel({
    this.id = '',
    required this.title,
    required this.subtitle,
    required this.timeAgo,
  });

  final String id;
  final String title;
  final String subtitle;
  final String timeAgo;

  factory RecentActivityModel.fromJson(Map<String, dynamic> json) {
    final updatedAt = json['updatedAt'] as String? ?? '';
    return RecentActivityModel(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? 'New chat',
      subtitle: (json['preview'] as String?)?.isNotEmpty == true
          ? json['preview'] as String
          : 'Tap to continue conversation',
      timeAgo: _formatTimeAgo(updatedAt),
    );
  }

  static String _formatTimeAgo(String iso) {
    if (iso.isEmpty) return '';
    final dt = DateTime.tryParse(iso);
    if (dt == null) return '';
    final diff = DateTime.now().toUtc().difference(dt.toUtc());
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }
}

class TaxResourceModel {
  const TaxResourceModel({
    this.id = '',
    required this.category,
    required this.title,
    required this.tag,
    required this.readTime,
    required this.imageAsset,
    this.coverUrl,
    this.locked = false,
  });

  final String id;
  final String category;
  final String title;
  final String tag;
  final String readTime;
  final String imageAsset;
  final String? coverUrl;
  final bool locked;

  factory TaxResourceModel.fromJson(
    Map<String, dynamic> json, {
    required String fallbackAsset,
  }) {
    final catMap = json['category'];
    final catName = catMap is Map<String, dynamic>
        ? (catMap['name'] as String? ?? 'General')
        : (catMap?.toString() ?? 'General');
    final mins = json['readTime'] ?? 5;
    return TaxResourceModel(
      id: json['id'] as String? ?? '',
      category: catName,
      title: json['title'] as String? ?? '',
      tag: catName,
      readTime: '$mins min read',
      imageAsset: fallbackAsset,
      coverUrl: json['coverUrl'] as String?,
      locked: json['locked'] as bool? ?? false,
    );
  }
}
