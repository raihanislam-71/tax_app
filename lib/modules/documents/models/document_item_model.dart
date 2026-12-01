class DocumentItemModel {
  const DocumentItemModel({
    required this.id,
    required this.title,
    required this.timestamp,
    required this.isIrsForm,
    this.category = 'other',
    this.description = '',
    this.fileUrl = '',
    this.revision = '',
    this.pages = '',
    this.size = '',
  });

  final String id;
  final String title;
  final String timestamp;
  final bool isIrsForm;
  final String category;
  final String description;
  final String fileUrl;
  final String revision;
  final String pages;
  final String size;

  factory DocumentItemModel.fromDocumentJson(Map<String, dynamic> json) {
    return DocumentItemModel(
      id: (json['id'] ?? '').toString(),
      title: (json['name'] ?? json['originalName'] ?? 'Document').toString(),
      timestamp: _formatDate((json['updatedAt'] ?? json['createdAt'] ?? '').toString()),
      isIrsForm: false,
      category: (json['category'] ?? 'other').toString(),
      fileUrl: (json['fileUrl'] ?? json['url'] ?? '').toString(),
    );
  }

  factory DocumentItemModel.fromFormJson(Map<String, dynamic> json) {
    final code = (json['code'] ?? '').toString().trim();
    final title = (json['title'] ?? json['name'] ?? '').toString().trim();
    final rev = (json['revision'] ?? '').toString().trim();
    return DocumentItemModel(
      id: (json['id'] ?? '').toString(),
      title: code.isNotEmpty && title.isNotEmpty
          ? '$code — $title'
          : (code.isNotEmpty ? code : title),
      timestamp: rev.isNotEmpty ? 'Rev. $rev' : 'IRS Form',
      isIrsForm: true,
      category: (json['category'] ?? 'popular').toString(),
      description: (json['description'] ?? '').toString(),
      fileUrl: (json['pdfUrl'] ??
              json['fileUrl'] ??
              json['downloadUrl'] ??
              json['url'] ??
              '')
          .toString(),
      revision: rev,
      pages: (json['pages'] ?? '').toString(),
      size: (json['size'] ?? '').toString(),
    );
  }

  static String _formatDate(String iso) {
    final dt = DateTime.tryParse(iso)?.toLocal();
    if (dt == null) return '';
    return '${dt.month}/${dt.day}/${dt.year}';
  }
}

class DocumentCategoryModel {
  const DocumentCategoryModel({
    required this.key,
    required this.name,
    required this.description,
    required this.count,
  });

  final String key;
  final String name;
  final String description;
  final int count;

  factory DocumentCategoryModel.fromJson(Map<String, dynamic> json) {
    final rawKey = (json['key'] ??
            json['category'] ??
            json['slug'] ??
            json['id'] ??
            json['type'] ??
            'other')
        .toString()
        .trim();
    final rawName = (json['name'] ??
            json['label'] ??
            json['title'] ??
            json['categoryName'] ??
            json['displayName'] ??
            '')
        .toString()
        .trim();
    final rawDesc =
        (json['description'] ?? json['subtitle'] ?? '').toString().trim();

    return DocumentCategoryModel(
      key: rawKey.isNotEmpty ? rawKey : 'other',
      name: rawName.isNotEmpty ? rawName : _defaultNameForKey(rawKey),
      description: rawDesc.isNotEmpty ? rawDesc : _defaultDescForKey(rawKey),
      count: (json['count'] as num?)?.toInt() ??
          (json['documentCount'] as num?)?.toInt() ??
          0,
    );
  }

  static String _defaultNameForKey(String key) {
    switch (key.toLowerCase()) {
      case 'income':
        return 'Income Documents';
      case 'tax_returns':
      case 'tax-returns':
      case 'taxreturns':
        return 'Tax Returns';
      case 'receipts':
        return 'Receipts';
      case 'business':
      case 'business_expenses':
        return 'Business Expenses';
      case 'other':
        return 'Other Documents';
      default:
        return key
            .replaceAll('_', ' ')
            .replaceAll('-', ' ')
            .split(' ')
            .where((w) => w.isNotEmpty)
            .map((w) => '${w[0].toUpperCase()}${w.substring(1)}')
            .join(' ');
    }
  }

  static String _defaultDescForKey(String key) {
    switch (key.toLowerCase()) {
      case 'income':
        return 'Salary slips, income statements';
      case 'tax_returns':
      case 'tax-returns':
      case 'taxreturns':
        return 'Previous tax returns and filings';
      case 'receipts':
        return 'Payments and purchase receipts';
      case 'business':
      case 'business_expenses':
        return 'Invoices and business costs';
      case 'other':
        return 'Other tax-related files';
      default:
        return '';
    }
  }
}
