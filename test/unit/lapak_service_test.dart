import 'package:flutter_test/flutter_test.dart';
import 'package:lapak_warga/data/lapak_repository.dart';
import 'package:lapak_warga/data/lapak_seed_data.dart';
import 'package:lapak_warga/services/lapak_service.dart';

void main() {
  group('LapakService', () {
    test('loads repository data asynchronously', () async {
      final service = LapakService(
        repository: InMemoryLapakRepository(),
        responseDelay: const Duration(milliseconds: 20),
      );
      var completed = false;
      final request = service.loadLapak().then((items) {
        completed = true;
        return items;
      });

      expect(completed, isFalse);
      expect(await request, hasLength(sampleLapakItems.length));
      expect(completed, isTrue);
    });

    test('adds a listing and returns the updated collection', () async {
      final repository = InMemoryLapakRepository();
      final service = LapakService(
        repository: repository,
        responseDelay: Duration.zero,
      );
      final newListing = sampleLapakItems.first.copyWith(id: 'service-test');

      final items = await service.addLapak(newListing);

      expect(items.first.id, 'service-test');
      expect((await repository.getAll()).first, same(newListing));
    });

    test('exposes lookup, update, and delete operations', () async {
      final repository = InMemoryLapakRepository();
      final service = LapakService(
        repository: repository,
        responseDelay: Duration.zero,
      );
      final listing = sampleLapakItems.first;

      expect((await service.getLapakById(listing.id))?.id, listing.id);

      final updatedItems = await service.updateLapak(
        listing.copyWith(judul: 'Nama diperbarui'),
      );
      expect(
        updatedItems.firstWhere((item) => item.id == listing.id).judul,
        'Nama diperbarui',
      );

      final deletedItems = await service.deleteLapak(listing.id);
      expect(deletedItems.any((item) => item.id == listing.id), isFalse);
    });
  });
}
