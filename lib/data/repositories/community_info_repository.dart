import 'dart:convert';

import '../../domain/models/community_info.dart';
import '../lapak_store.dart';

abstract interface class CommunityInfoRepository {
  Future<List<CommunityInfo>> getAll();

  Future<void> saveAll(List<CommunityInfo> items);
}

class LocalCommunityInfoRepository implements CommunityInfoRepository {
  LocalCommunityInfoRepository({required this.store});

  static const _storageKey = 'community_info_v1';
  final LapakStore store;

  @override
  Future<List<CommunityInfo>> getAll() async {
    final storedJson = await store.read(_storageKey);
    if (storedJson == null) return const [];
    final Object? decoded = jsonDecode(storedJson);
    if (decoded is! List<Object?>) {
      throw const FormatException('Stored community info must be a list.');
    }
    return List.unmodifiable(
      decoded.map((entry) {
        if (entry is! Map<String, dynamic>) {
          throw const FormatException(
            'Each community info item must be a JSON object.',
          );
        }
        return CommunityInfo.fromJson(entry);
      }),
    );
  }

  @override
  Future<void> saveAll(List<CommunityInfo> items) => store.write(
    _storageKey,
    jsonEncode(items.map((item) => item.toJson()).toList()),
  );
}

class InMemoryCommunityInfoRepository implements CommunityInfoRepository {
  InMemoryCommunityInfoRepository({List<CommunityInfo> initialItems = const []})
    : _items = List.of(initialItems);

  final List<CommunityInfo> _items;

  @override
  Future<List<CommunityInfo>> getAll() async => List.unmodifiable(_items);

  @override
  Future<void> saveAll(List<CommunityInfo> items) async {
    _items
      ..clear()
      ..addAll(items);
  }
}
