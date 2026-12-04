class CommunityInfo {
  const CommunityInfo({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.publisher,
    required this.publishedAt,
  });

  final String id;
  final String title;
  final String description;
  final String category;
  final String publisher;
  final DateTime publishedAt;

  factory CommunityInfo.fromJson(Map<String, dynamic> json) {
    return CommunityInfo(
      id: _requiredString(json, 'id'),
      title: _requiredString(json, 'title'),
      description: _requiredString(json, 'description'),
      category: _requiredString(json, 'category'),
      publisher: _requiredString(json, 'publisher'),
      publishedAt: DateTime.parse(_requiredString(json, 'publishedAt')),
    );
  }

  Map<String, Object?> toJson() => {
    'id': id,
    'title': title,
    'description': description,
    'category': category,
    'publisher': publisher,
    'publishedAt': publishedAt.toIso8601String(),
  };
}

String _requiredString(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value is String) return value;
  throw FormatException('$key must be a string.');
}
