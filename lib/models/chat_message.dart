import 'dart:typed_data';

enum ChatMessageType { text, location, image, voice }

const Object _notProvided = Object();

class ChatMessage {
  final String id;
  final bool isMine;
  final DateTime createdAt;
  final ChatMessageType type;
  final String? text;
  final double? latitude;
  final double? longitude;
  final List<int>? _imageBytes;
  final String? audioPath;
  final Duration? audioDuration;

  ChatMessage({
    required this.id,
    required this.isMine,
    required this.createdAt,
    required this.type,
    this.text,
    this.latitude,
    this.longitude,
    Uint8List? imageBytes,
    this.audioPath,
    this.audioDuration,
  }) : _imageBytes = imageBytes == null
           ? null
           : List<int>.unmodifiable(imageBytes);

  Uint8List? get imageBytes {
    final bytes = _imageBytes;
    return bytes == null ? null : Uint8List.fromList(bytes);
  }

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    final rawImageBytes = json['imageBytes'];
    if (rawImageBytes != null && rawImageBytes is! List<Object?>) {
      throw const FormatException('imageBytes must be a JSON list of bytes.');
    }

    return ChatMessage(
      id: _requiredString(json, 'id'),
      isMine: _requiredBool(json, 'isMine'),
      createdAt: _requiredDateTime(json, 'createdAt'),
      type: _requiredMessageType(json, 'type'),
      text: _optionalString(json, 'text'),
      latitude: _optionalDouble(json, 'latitude'),
      longitude: _optionalDouble(json, 'longitude'),
      imageBytes: rawImageBytes == null
          ? null
          : Uint8List.fromList(rawImageBytes.map<int>(_requiredByte).toList()),
      audioPath: _optionalString(json, 'audioPath'),
      audioDuration: _optionalDuration(json, 'audioDurationMicros'),
    );
  }

  Map<String, Object?> toJson() => {
    'id': id,
    'isMine': isMine,
    'createdAt': createdAt.toIso8601String(),
    'type': type.name,
    'text': text,
    'latitude': latitude,
    'longitude': longitude,
    'imageBytes': _imageBytes,
    'audioPath': audioPath,
    'audioDurationMicros': audioDuration?.inMicroseconds,
  };

  ChatMessage copyWith({
    String? id,
    bool? isMine,
    DateTime? createdAt,
    ChatMessageType? type,
    Object? text = _notProvided,
    Object? latitude = _notProvided,
    Object? longitude = _notProvided,
    Object? imageBytes = _notProvided,
    Object? audioPath = _notProvided,
    Object? audioDuration = _notProvided,
  }) {
    return ChatMessage(
      id: id ?? this.id,
      isMine: isMine ?? this.isMine,
      createdAt: createdAt ?? this.createdAt,
      type: type ?? this.type,
      text: _copyNullable<String>(text, this.text),
      latitude: _copyNullable<double>(latitude, this.latitude),
      longitude: _copyNullable<double>(longitude, this.longitude),
      imageBytes: _copyNullable<Uint8List>(imageBytes, this.imageBytes),
      audioPath: _copyNullable<String>(audioPath, this.audioPath),
      audioDuration: _copyNullable<Duration>(audioDuration, this.audioDuration),
    );
  }
}

T? _copyNullable<T>(Object? value, T? current) {
  if (identical(value, _notProvided)) return current;
  if (value == null || value is T) return value as T?;
  throw ArgumentError.value(value, 'value', 'Must be a $T or null.');
}

String _requiredString(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value is String) return value;
  throw FormatException('$key must be a string.');
}

String? _optionalString(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value == null) return null;
  if (value is String) return value;
  throw FormatException('$key must be a string.');
}

bool _requiredBool(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value is bool) return value;
  throw FormatException('$key must be a boolean.');
}

double? _optionalDouble(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value == null) return null;
  if (value is num) return value.toDouble();
  throw FormatException('$key must be a number.');
}

Duration? _optionalDuration(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value == null) return null;
  if (value is int) return Duration(microseconds: value);
  throw FormatException('$key must be an integer number of microseconds.');
}

DateTime _requiredDateTime(Map<String, dynamic> json, String key) {
  final value = _requiredString(json, key);
  try {
    return DateTime.parse(value);
  } on FormatException {
    throw FormatException('$key must be a valid ISO-8601 date-time.');
  }
}

ChatMessageType _requiredMessageType(Map<String, dynamic> json, String key) {
  final value = _requiredString(json, key);
  for (final type in ChatMessageType.values) {
    if (type.name == value) return type;
  }
  throw FormatException('$key is not a supported chat message type.');
}

int _requiredByte(Object? value) {
  if (value is int && value >= 0 && value <= 255) return value;
  throw const FormatException(
    'Each imageBytes entry must be between 0 and 255.',
  );
}
