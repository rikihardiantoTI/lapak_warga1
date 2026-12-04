class LapakItem {
  final String id;
  final String judul;
  final String pemilik;
  final String kategori; // 'Jasa Tukang', 'Jual Beli', 'Info Warga'
  final String deskripsi;
  final String estimasiHarga;
  final List<LapakPriceItem> daftarHarga;
  final String noHp;
  final String alamat;
  final double latitude;
  final double longitude;
  final String jarak;
  final bool isBuka;
  final List<String> fotoUrls;
  final double rating;
  final int jumlahUlasan;
  final bool terverifikasi;

  const LapakItem({
    required this.id,
    required this.judul,
    required this.pemilik,
    required this.kategori,
    required this.deskripsi,
    required this.estimasiHarga,
    this.daftarHarga = const [],
    required this.noHp,
    required this.alamat,
    required this.latitude,
    required this.longitude,
    required this.jarak,
    required this.isBuka,
    required this.fotoUrls,
    this.rating = 4.9,
    this.jumlahUlasan = 24,
    this.terverifikasi = true,
  });
}

class LapakPriceItem {
  final String nama;
  final String harga;

  const LapakPriceItem({required this.nama, required this.harga});
}
