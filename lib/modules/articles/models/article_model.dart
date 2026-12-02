class ArticleModel {
  const ArticleModel({
    required this.id,
    required this.category,
    required this.title,
    required this.tag,
    required this.readTime,
    required this.imageAsset,
    this.isSaved = false,
    this.content = '',
    this.description = '',
    this.locked = false,
  });

  final String id;
  final String category;
  final String title;
  final String tag;
  final String readTime;
  final String imageAsset;
  final bool isSaved;
  final String content;
  final String description;
  final bool locked;

  factory ArticleModel.fromJson(
    Map<String, dynamic> json, {
    required String fallbackAsset,
  }) {
    final catMap = json['category'];
    final catName = catMap is Map<String, dynamic>
        ? (catMap['name'] as String? ?? 'General')
        : (catMap?.toString() ?? 'General');
    final mins = json['readTime'] ?? 5;
    return ArticleModel(
      id: json['id'] as String? ?? '',
      category: catName,
      title: json['title'] as String? ?? '',
      tag: catName,
      readTime: '$mins min read',
      imageAsset: fallbackAsset,
      isSaved: json['isSaved'] as bool? ?? false,
      content: json['content'] as String? ?? '',
      description: json['description'] as String? ?? '',
      locked: json['locked'] as bool? ?? false,
    );
  }

  ArticleModel copyWith({bool? isSaved, String? content}) {
    return ArticleModel(
      id: id,
      category: category,
      title: title,
      tag: tag,
      readTime: readTime,
      imageAsset: imageAsset,
      isSaved: isSaved ?? this.isSaved,
      content: content ?? this.content,
      description: description,
      locked: locked,
    );
  }
}
