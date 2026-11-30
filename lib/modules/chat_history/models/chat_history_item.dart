class ChatHistoryItem {
  const ChatHistoryItem({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.timeAgo,
    required this.period,
  });

  final String id;
  final String title;
  final String subtitle;
  final String timeAgo;
  final String period;

  factory ChatHistoryItem.fromJson(Map<String, dynamic> json) {
    final iso = json['updatedAt'] as String? ?? json['createdAt'] as String? ?? '';
    return ChatHistoryItem(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? 'New chat',
      subtitle: (json['preview'] as String?)?.isNotEmpty == true
          ? json['preview'] as String
          : 'Tap to open chat',
      timeAgo: _timeAgo(iso),
      period: _period(iso),
    );
  }

  static String _timeAgo(String iso) {
    final dt = DateTime.tryParse(iso)?.toUtc();
    if (dt == null) return '';
    final diff = DateTime.now().toUtc().difference(dt);
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }

  static String _period(String iso) {
    final dt = DateTime.tryParse(iso)?.toUtc();
    if (dt == null) return 'This Month';
    final diff = DateTime.now().toUtc().difference(dt);
    if (diff.inDays < 1) return 'Today';
    if (diff.inDays < 7) return 'This Week';
    return 'This Month';
  }
}
