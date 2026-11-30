class DocumentItemModel {
  const DocumentItemModel({
    required this.id,
    required this.title,
    required this.timestamp,
    required this.isIrsForm,
    this.category = 'other',
  });

  final String id;
  final String title;
  final String timestamp;
  final bool isIrsForm;
  final String category;

  factory DocumentItemModel.fromDocumentJson(Map<String, dynamic> json) {
    return DocumentItemModel(
      id: json['id'] as String? ?? '',
      title: json['name'] as String? ?? json['originalName'] as String? ?? 'Document',
      timestamp: _formatDate(json['updatedAt'] as String? ?? json['createdAt'] as String? ?? ''),
      isIrsForm: false,
      category: json['category'] as String? ?? 'other',
    );
  }

  factory DocumentItemModel.fromFormJson(Map<String, dynamic> json) {
    final code = json['code'] as String? ?? '';
    final title = json['title'] as String? ?? '';
    return DocumentItemModel(
      id: json['id'] as String? ?? '',
      title: code.isNotEmpty ? '$code — $title' : title,
      timestamp: json['revision'] != null ? 'Rev. ${json['revision']}' : 'IRS Form',
      isIrsForm: true,
    );
  }

  static String _formatDate(String iso) {
    final dt = DateTime.tryParse(iso)?.toLocal();
    if (dt == null) return '';
    return '${dt.month}/${dt.day}/${dt.year}';
  }
}
