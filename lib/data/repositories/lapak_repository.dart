import 'dart:convert';

import '../../domain/models/lapak_item.dart';
import '../lapak_seed_data.dart';
import '../lapak_store.dart';

abstract interface class LapakRepository {
  Future<List<LapakItem>> getAll();

  Future<LapakItem?> getById(String id);

  Future<void> add(LapakItem item);

  Future<void> update(LapakItem item);

  Future<void> delete(String id);
}

class SharedPreferencesLapakRepository implements LapakRepository {
  static const _storageKey = 'lapak_items_v1';

  SharedPreferencesLapakRepository({LapakStore? store})
    : _store = store ?? SharedPreferencesLapakStore();

  final LapakStore _store;

  @override
  Future<List<LapakItem>> getAll() async {
    final items = await _readAll();
    return List.unmodifiable(items);
  }

  @override
  Future<LapakItem?> getById(String id) async {
    for (final item in await _readAll()) {
      if (item.id == id) return item;
    }
    return null;
  }

  @override
  Future<void> add(LapakItem item) async {
    final items = await _readAll();
    if (items.any((existing) => existing.id == item.id)) {
      throw DuplicateLapakException(item.id);
    }
    items.insert(0, item);
    await _writeAll(items);
  }

  @override
  Future<void> update(LapakItem item) async {
    final items = await _readAll();
    final index = items.indexWhere((existing) => existing.id == item.id);
    if (index == -1) throw LapakNotFoundException(item.id);
    items[index] = item;
    await _writeAll(items);
  }

  @override
  Future<void> delete(String id) async {
    final items = await _readAll();
    final index = items.indexWhere((item) => item.id == id);
    if (index == -1) throw LapakNotFoundException(id);
    items.removeAt(index);
    await _writeAll(items);
  }

  Future<List<LapakItem>> _readAll() async {
    final storedJson = await _store.read(_storageKey);
    if (storedJson == null) {
      final seedItems = List<LapakItem>.of(sampleLapakItems);
      await _writeAll(seedItems);
      return seedItems;
    }

    final Object? decoded = jsonDecode(storedJson);
    if (decoded is! List<Object?>) {
      throw const FormatException('Stored lapak data must be a JSON list.');
    }

    return decoded.map((entry) {
      if (entry is! Map<String, dynamic>) {
        throw const FormatException('Each stored lapak must be a JSON object.');
      }
      return LapakItem.fromJson(entry);
    }).toList();
  }

  Future<void> _writeAll(List<LapakItem> items) {
    final encoded = jsonEncode(items.map((item) => item.toJson()).toList());
    return _store.write(_storageKey, encoded);
  }
}

class InMemoryLapakRepository implements LapakRepository {
  InMemoryLapakRepository({List<LapakItem>? initialItems})
    : _items = List.of(initialItems ?? sampleLapakItems);

  final List<LapakItem> _items;

  @override
  Future<List<LapakItem>> getAll() async => List.unmodifiable(_items);

  @override
  Future<LapakItem?> getById(String id) async {
    for (final item in _items) {
      if (item.id == id) return item;
    }
    return null;
  }

  @override
  Future<void> add(LapakItem item) async {
    if (_items.any((existing) => existing.id == item.id)) {
      throw DuplicateLapakException(item.id);
    }
    _items.insert(0, item);
  }

  @override
  Future<void> update(LapakItem item) async {
    final index = _items.indexWhere((existing) => existing.id == item.id);
    if (index == -1) throw LapakNotFoundException(item.id);
    _items[index] = item;
  }

  @override
  Future<void> delete(String id) async {
    final index = _items.indexWhere((item) => item.id == id);
    if (index == -1) throw LapakNotFoundException(id);
    _items.removeAt(index);
  }
}

class DuplicateLapakException implements Exception {
  final String id;

  const DuplicateLapakException(this.id);

  @override
  String toString() => 'Lapak dengan ID "$id" sudah terdaftar.';
}

class LapakNotFoundException implements Exception {
  final String id;

  const LapakNotFoundException(this.id);

  @override
  String toString() => 'Lapak dengan ID "$id" tidak ditemukan.';
}
