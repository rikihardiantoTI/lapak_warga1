import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:lapak_warga/models/chat_message.dart';

void main() {
  group('ChatMessage', () {
    test('round-trips JSON fields for a voice message', () {
      final original = ChatMessage(
        id: 'voice-1',
        isMine: true,
        createdAt: DateTime.utc(2026, 12, 4, 12, 30),
        type: ChatMessageType.voice,
        audioPath: '/tmp/voice.m4a',
        audioDuration: const Duration(seconds: 12, milliseconds: 500),
      );

      final encoded = jsonEncode(original.toJson());
      final json = jsonDecode(encoded) as Map<String, dynamic>;
      final restored = ChatMessage.fromJson(json);

      expect(restored.id, original.id);
      expect(restored.isMine, isTrue);
      expect(restored.createdAt, original.createdAt);
      expect(restored.type, ChatMessageType.voice);
      expect(restored.audioPath, original.audioPath);
      expect(restored.audioDuration, original.audioDuration);
    });

    test('serializes image bytes and keeps the model data protected', () {
      final sourceBytes = Uint8List.fromList([0, 127, 255]);
      final message = ChatMessage(
        id: 'image-1',
        isMine: true,
        createdAt: DateTime.utc(2026),
        type: ChatMessageType.image,
        imageBytes: sourceBytes,
      );

      sourceBytes[0] = 9;
      final exposedBytes = message.imageBytes!;
      exposedBytes[1] = 8;

      expect(message.imageBytes, [0, 127, 255]);
      expect(ChatMessage.fromJson(message.toJson()).imageBytes, [0, 127, 255]);
    });

    test('copyWith updates fields and can clear nullable payloads', () {
      final original = ChatMessage(
        id: 'message-1',
        isMine: true,
        createdAt: DateTime.utc(2026),
        type: ChatMessageType.text,
        text: 'Halo',
      );

      final updated = original.copyWith(
        text: null,
        type: ChatMessageType.image,
      );

      expect(updated.text, isNull);
      expect(updated.type, ChatMessageType.image);
      expect(updated.id, original.id);
      expect(original.text, 'Halo');
    });

    test('rejects unsupported types and invalid image bytes', () {
      final baseJson = {
        'id': 'message-1',
        'isMine': true,
        'createdAt': '2026-12-04T12:30:00.000Z',
        'type': 'video',
      };

      expect(() => ChatMessage.fromJson(baseJson), throwsFormatException);
      expect(
        () => ChatMessage.fromJson({
          ...baseJson,
          'type': 'image',
          'imageBytes': [256],
        }),
        throwsFormatException,
      );
    });
  });
}
