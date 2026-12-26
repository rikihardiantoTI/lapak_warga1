import '../domain/models/lapak_item.dart';

/// Pilihan sortir daftar lapak yang dipakai bersama oleh layar marketplace
/// dan layar kategori lapak.
enum LapakSort {
  rekomendasi('Rekomendasi'),
  ratingTertinggi('Rating tertinggi'),
  terdekat('Terdekat'),
  bukaDulu('Buka dulu');

  const LapakSort(this.label);

  final String label;
}

/// Mengubah string jarak seperti "350 m", "1,2 km", atau "2 km" menjadi
/// meter. Format yang tidak dikenali dianggap paling jauh agar aman.
double parseJarakMeter(String jarak) {
  final normalized = jarak.trim().toLowerCase().replaceAll(',', '.');
  final match = RegExp(r'([0-9]*\.?[0-9]+)').firstMatch(normalized);
  if (match == null) return double.infinity;
  final value = double.tryParse(match.group(1)!);
  if (value == null) return double.infinity;
  return normalized.contains('km') ? value * 1000 : value;
}

/// Mengembalikan salinan [items] yang sudah disortir sesuai [sort].
/// Sumber data asli tidak diubah.
List<LapakItem> sortLapak(List<LapakItem> items, LapakSort sort) {
  final result = List<LapakItem>.of(items);
  switch (sort) {
    case LapakSort.rekomendasi:
      break;
    case LapakSort.ratingTertinggi:
      result.sort((a, b) {
        final byRating = b.rating.compareTo(a.rating);
        return byRating != 0
            ? byRating
            : b.jumlahUlasan.compareTo(a.jumlahUlasan);
      });
    case LapakSort.terdekat:
      result.sort(
        (a, b) => parseJarakMeter(a.jarak).compareTo(parseJarakMeter(b.jarak)),
      );
    case LapakSort.bukaDulu:
      result.sort((a, b) {
        if (a.isBuka != b.isBuka) return a.isBuka ? -1 : 1;
        return b.rating.compareTo(a.rating);
      });
  }
  return result;
}
