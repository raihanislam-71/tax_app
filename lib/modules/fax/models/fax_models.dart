enum FaxStatus { failed, sending, delivered }

class FaxHistoryItem {
  const FaxHistoryItem({
    required this.id,
    required this.title,
    required this.recipient,
    required this.timeAgo,
    required this.status,
    required this.faxNumber,
    required this.pages,
    required this.confirmationId,
  });

  final String id;
  final String title;
  final String recipient;
  final String timeAgo;
  final FaxStatus status;
  final String faxNumber;
  final int pages;
  final String confirmationId;

  factory FaxHistoryItem.fromJson(Map<String, dynamic> json) {
    final statusStr = (json['status'] as String? ?? 'sending').toLowerCase();
    final status = switch (statusStr) {
      'delivered' => FaxStatus.delivered,
      'failed' => FaxStatus.failed,
      _ => FaxStatus.sending,
    };
    final doc = json['document'] as Map<String, dynamic>?;
    return FaxHistoryItem(
      id: json['id'] as String? ?? '',
      title: doc?['name'] as String? ?? json['title'] as String? ?? 'Document',
      recipient: json['recipientName'] as String? ?? '',
      timeAgo: json['createdAt'] as String? ?? '',
      status: status,
      faxNumber: json['faxNumber'] as String? ?? '',
      pages: json['pages'] as int? ?? 1,
      confirmationId: json['confirmationId'] as String? ?? json['id'] as String? ?? '',
    );
  }
}
