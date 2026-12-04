import 'dart:convert';

import 'lapak_store.dart';

abstract interface class FavoriteListingsRepository {
  Future<Set<String>> load();

  Future<void> save(Set<String> ids);
}

class LocalFavoriteListingsRepository implements FavoriteListingsRepository {
  LocalFavoriteListingsRepository({required this.store});

  static const _storageKey = 'favorite_listing_ids_v1';

  final LapakStore store;

  @override
  Future<Set<String>> load() async {
    final storedJson = await store.read(_storageKey);
    if (storedJson == null) return const {};

    final Object? decoded = jsonDecode(storedJson);
    if (decoded is! List<Object?> || decoded.any((id) => id is! String)) {
      throw const FormatException(
        'Stored favorite IDs must be a JSON string list.',
      );
    }

    return Set.unmodifiable(decoded.cast<String>());
  }

  @override
  Future<void> save(Set<String> ids) =>
      store.write(_storageKey, jsonEncode(ids.toList()));
}

class InMemoryFavoriteListingsRepository implements FavoriteListingsRepository {
  InMemoryFavoriteListingsRepository({Set<String> initialIds = const {}})
    : _ids = Set.of(initialIds);

  final Set<String> _ids;

  @override
  Future<Set<String>> load() async => Set.unmodifiable(_ids);

  @override
  Future<void> save(Set<String> ids) async {
    _ids
      ..clear()
      ..addAll(ids);
  }
}
