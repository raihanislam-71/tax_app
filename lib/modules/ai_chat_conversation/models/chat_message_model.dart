class TaxBracketSummary {
  const TaxBracketSummary({
    required this.title,
    required this.totalGross,
    required this.taxableIncome,
    required this.deductionLabel,
    required this.deductionAmount,
  });

  final String title;
  final String totalGross;
  final String taxableIncome;
  final String deductionLabel;
  final String deductionAmount;
}

class ChatMessageModel {
  const ChatMessageModel({
    this.id = '',
    required this.text,
    required this.isUser,
    this.time = 'Now',
    this.status = 'completed',
    this.feedback,
    this.bracketSummary,
  });

  final String id;
  final String text;
  final bool isUser;
  final String time;
  final String status;
  final String? feedback;
  final TaxBracketSummary? bracketSummary;

  ChatMessageModel copyWith({String? text, String? feedback, bool clearFeedback = false}) {
    return ChatMessageModel(
      id: id,
      text: text ?? this.text,
      isUser: isUser,
      time: time,
      status: status,
      feedback: clearFeedback ? null : (feedback ?? this.feedback),
      bracketSummary: bracketSummary,
    );
  }

  factory ChatMessageModel.fromJson(Map<String, dynamic> json) {
    final role = (json['role'] as String? ?? 'assistant').toLowerCase();
    return ChatMessageModel(
      id: json['id'] as String? ?? '',
      text: json['content'] as String? ?? json['text'] as String? ?? '',
      isUser: role == 'user',
      status: json['status'] as String? ?? 'completed',
      time: _formatTime(json['createdAt'] as String? ?? ''),
    );
  }

  static String _formatTime(String iso) {
    final dt = DateTime.tryParse(iso)?.toLocal();
    if (dt == null) return 'Now';
    final h = dt.hour > 12 ? dt.hour - 12 : (dt.hour == 0 ? 12 : dt.hour);
    final m = dt.minute.toString().padLeft(2, '0');
    final amPm = dt.hour >= 12 ? 'PM' : 'AM';
    return '$h:$m $amPm';
  }
}
