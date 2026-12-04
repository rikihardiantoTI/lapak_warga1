class CommunityRequest {
  const CommunityRequest({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.ownerName,
    required this.createdAt,
    this.isFulfilled = false,
  });

  final String id;
  final String title;
  final String description;
  final String category;
  final String ownerName;
  final DateTime createdAt;
  final bool isFulfilled;

  factory CommunityRequest.fromJson(Map<String, dynamic> json) {
    return CommunityRequest(
      id: _requiredString(json, 'id'),
      title: _requiredString(json, 'title'),
      description: _requiredString(json, 'description'),
      category: _requiredString(json, 'category'),
      ownerName: _requiredString(json, 'ownerName'),
      createdAt: DateTime.parse(_requiredString(json, 'createdAt')),
      isFulfilled: _optionalBool(json, 'isFulfilled') ?? false,
    );
  }

  Map<String, Object?> toJson() => {
    'id': id,
    'title': title,
    'description': description,
    'category': category,
    'ownerName': ownerName,
    'createdAt': createdAt.toIso8601String(),
    'isFulfilled': isFulfilled,
  };

  CommunityRequest copyWith({
    String? id,
    String? title,
    String? description,
    String? category,
    String? ownerName,
    DateTime? createdAt,
    bool? isFulfilled,
  }) {
    return CommunityRequest(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      ownerName: ownerName ?? this.ownerName,
      createdAt: createdAt ?? this.createdAt,
      isFulfilled: isFulfilled ?? this.isFulfilled,
    );
  }
}

String _requiredString(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value is String) return value;
  throw FormatException('$key must be a string.');
}

bool? _optionalBool(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value == null) return null;
  if (value is bool) return value;
  throw FormatException('$key must be a boolean.');
}
