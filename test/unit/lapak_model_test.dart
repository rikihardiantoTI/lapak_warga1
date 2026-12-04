import 'package:flutter_test/flutter_test.dart';
import 'package:lapak_warga/data/lapak_seed_data.dart';
import 'package:lapak_warga/models/lapak_model.dart';

void main() {
  group('LapakItem', () {
    test('round-trips JSON including nested price items', () {
      final original = sampleLapakItems.first.copyWith(
        daftarHarga: const [
          LapakPriceItem(nama: 'Servis ringan', harga: 'Rp 25.000'),
          LapakPriceItem(nama: 'Ganti oli', harga: 'Rp 40.000'),
        ],
      );

      final restored = LapakItem.fromJson(original.toJson());

      expect(restored.id, original.id);
      expect(restored.judul, original.judul);
      expect(restored.latitude, original.latitude);
      expect(restored.rating, original.rating);
      expect(restored.fotoUrls, original.fotoUrls);
      expect(restored.daftarHarga, hasLength(2));
      expect(restored.daftarHarga.first.nama, 'Servis ringan');
      expect(restored.daftarHarga.last.harga, 'Rp 40.000');
    });

    test('copyWith changes selected fields without mutating the original', () {
      final original = sampleLapakItems.first;
      final updated = original.copyWith(isBuka: false, rating: 4.5);

      expect(updated.isBuka, isFalse);
      expect(updated.rating, 4.5);
      expect(original.isBuka, isTrue);
      expect(original.rating, isNot(4.5));
      expect(updated.id, original.id);
    });

    test('copies and protects collection fields', () {
      final photos = ['https://example.test/photo.jpg'];
      final prices = <LapakPriceItem>[
        const LapakPriceItem(nama: 'Paket A', harga: 'Rp 10.000'),
      ];
      final item = sampleLapakItems.first.copyWith(
        fotoUrls: photos,
        daftarHarga: prices,
      );

      photos.add('https://example.test/other.jpg');
      prices.clear();

      expect(item.fotoUrls, ['https://example.test/photo.jpg']);
      expect(item.daftarHarga, hasLength(1));
      expect(() => item.fotoUrls.add('another'), throwsUnsupportedError);
      expect(() => item.daftarHarga.clear(), throwsUnsupportedError);
    });

    test('rejects malformed required JSON fields', () {
      final json = sampleLapakItems.first.toJson()..['latitude'] = 'invalid';

      expect(() => LapakItem.fromJson(json), throwsFormatException);
    });
  });

  test('LapakPriceItem supports JSON conversion and copyWith', () {
    const original = LapakPriceItem(nama: 'Paket A', harga: 'Rp 10.000');
    final restored = LapakPriceItem.fromJson(original.toJson());
    final updated = restored.copyWith(harga: 'Rp 12.000');

    expect(restored.harga, 'Rp 10.000');
    expect(updated.nama, 'Paket A');
    expect(updated.harga, 'Rp 12.000');
  });
}
