import 'package:flutter_test/flutter_test.dart';
import 'package:lapak_warga/data/lapak_repository.dart';
import 'package:lapak_warga/data/lapak_seed_data.dart';
import 'package:lapak_warga/models/lapak_model.dart';

void main() {
  group('InMemoryLapakRepository', () {
    test('returns an immutable view of its items', () {
      final repository = InMemoryLapakRepository();

      expect(repository.getAll(), hasLength(sampleLapakItems.length));
      expect(() => repository.getAll().clear(), throwsUnsupportedError);
    });

    test('adds new listings first without changing the seed data', () {
      final repository = InMemoryLapakRepository();
      const newListing = LapakItem(
        id: 'new',
        judul: 'Lapak Baru',
        pemilik: 'Pemilik Baru',
        kategori: 'Jual Beli',
        deskripsi: 'Deskripsi lapak baru.',
        estimasiHarga: 'Rp 10.000',
        noHp: '081234567890',
        alamat: 'Alamat baru',
        latitude: 0,
        longitude: 0,
        jarak: '100 m',
        isBuka: true,
        fotoUrls: [],
      );

      repository.add(newListing);

      expect(repository.getAll().first, same(newListing));
      expect(repository.getAll(), hasLength(sampleLapakItems.length + 1));
      expect(sampleLapakItems, hasLength(6));
    });
  });
}
