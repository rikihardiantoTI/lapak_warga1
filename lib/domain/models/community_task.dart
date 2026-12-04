class CommunityTask {
  const CommunityTask({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    this.isCompleted = false,
  });

  final String id;
  final String title;
  final String description;
  final String category;
  final bool isCompleted;

  factory CommunityTask.fromJson(Map<String, dynamic> json) {
    return CommunityTask(
      id: _requiredString(json, 'id'),
      title: _requiredString(json, 'title'),
      description: _requiredString(json, 'description'),
      category: _requiredString(json, 'category'),
      isCompleted: _requiredBool(json, 'isCompleted'),
    );
  }

  Map<String, Object?> toJson() => {
    'id': id,
    'title': title,
    'description': description,
    'category': category,
    'isCompleted': isCompleted,
  };

  CommunityTask copyWith({
    String? id,
    String? title,
    String? description,
    String? category,
    bool? isCompleted,
  }) {
    return CommunityTask(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }
}

String _requiredString(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value is String) return value;
  throw FormatException('$key must be a string.');
}

bool _requiredBool(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value is bool) return value;
  throw FormatException('$key must be a boolean.');
}
