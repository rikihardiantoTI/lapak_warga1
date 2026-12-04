import 'package:flutter_test/flutter_test.dart';
import 'package:lapak_warga/data/favorite_listings_repository.dart';
import 'package:lapak_warga/data/lapak_store.dart';

void main() {
  test('local favorites survive repository recreation', () async {
    final store = _MemoryLapakStore();
    final repository = LocalFavoriteListingsRepository(store: store);

    expect(await repository.load(), isEmpty);
    await repository.save({'listing-a', 'listing-b'});

    final restartedRepository = LocalFavoriteListingsRepository(store: store);
    expect(await restartedRepository.load(), {'listing-a', 'listing-b'});
  });

  test('invalid stored favorites are reported', () async {
    final store = _MemoryLapakStore()
      ..values['favorite_listing_ids_v1'] = '{"not":"a list"}';
    final repository = LocalFavoriteListingsRepository(store: store);

    await expectLater(repository.load(), throwsFormatException);
    expect(store.values['favorite_listing_ids_v1'], '{"not":"a list"}');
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
