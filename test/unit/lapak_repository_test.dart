import 'package:flutter_test/flutter_test.dart';
import 'package:lapak_warga/data/lapak_repository.dart';
import 'package:lapak_warga/data/lapak_seed_data.dart';
import 'package:lapak_warga/data/lapak_store.dart';

void main() {
  group('InMemoryLapakRepository', () {
    test('supports lookup and returns an immutable collection', () async {
      final repository = InMemoryLapakRepository();
      final items = await repository.getAll();

      expect(items, hasLength(sampleLapakItems.length));
      expect(await repository.getById(items.first.id), items.first);
      expect(await repository.getById('missing'), isNull);
      expect(() => items.clear(), throwsUnsupportedError);
    });

    test('creates, updates, and deletes listings by ID', () async {
      final repository = InMemoryLapakRepository();
      final newListing = sampleLapakItems.first.copyWith(id: 'new');

      await repository.add(newListing);
      expect((await repository.getAll()).first, same(newListing));
      await expectLater(
        repository.add(newListing),
        throwsA(isA<DuplicateLapakException>()),
      );

      final updatedListing = newListing.copyWith(judul: 'Nama diperbarui');
      await repository.update(updatedListing);
      expect((await repository.getById('new'))?.judul, 'Nama diperbarui');

      await repository.delete('new');
      expect(await repository.getById('new'), isNull);
      await expectLater(
        repository.delete('missing'),
        throwsA(isA<LapakNotFoundException>()),
      );
    });
  });

  group('SharedPreferencesLapakRepository', () {
    test('seeds once and persists CRUD operations across instances', () async {
      final store = _MemoryLapakStore();
      final repository = SharedPreferencesLapakRepository(store: store);

      final seededItems = await repository.getAll();
      expect(seededItems, hasLength(sampleLapakItems.length));

      final newListing = seededItems.first.copyWith(id: 'persisted');
      await repository.add(newListing);
      final restartedRepository = SharedPreferencesLapakRepository(
        store: store,
      );
      expect(
        (await restartedRepository.getById('persisted'))?.judul,
        newListing.judul,
      );

      await restartedRepository.update(
        newListing.copyWith(judul: 'Tetap tersimpan'),
      );
      expect((await repository.getById('persisted'))?.judul, 'Tetap tersimpan');

      await repository.delete('persisted');
      expect(await restartedRepository.getById('persisted'), isNull);
      expect(
        await restartedRepository.getAll(),
        hasLength(sampleLapakItems.length),
      );
    });

    test('reports corrupted stored JSON instead of replacing it', () async {
      final store = _MemoryLapakStore()
        ..values['lapak_items_v1'] = 'not valid json';
      final repository = SharedPreferencesLapakRepository(store: store);

      await expectLater(repository.getAll(), throwsFormatException);
      expect(store.values['lapak_items_v1'], 'not valid json');
    });
  });
}

class _MemoryLapakStore implements LapakStore {
  final Map<String, String> values = {};

  @override
  Future<String?> read(String key) async => values[key];

  @override
  Future<void> write(String key, String value) async {
    values[key] = value;
  }
}
