class LapakItem {
  final String id;
  final String judul;
  final String pemilik;
  final String kategori;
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

  LapakItem({
    required this.id,
    required this.judul,
    required this.pemilik,
    required this.kategori,
    required this.deskripsi,
    required this.estimasiHarga,
    List<LapakPriceItem> daftarHarga = const [],
    required this.noHp,
    required this.alamat,
    required this.latitude,
    required this.longitude,
    required this.jarak,
    required this.isBuka,
    required List<String> fotoUrls,
    this.rating = 4.9,
    this.jumlahUlasan = 24,
    this.terverifikasi = true,
  }) : daftarHarga = List.unmodifiable(daftarHarga),
       fotoUrls = List.unmodifiable(fotoUrls);

  factory LapakItem.fromJson(Map<String, dynamic> json) {
    final rawPrices = json['daftarHarga'];
    final rawPhotos = json['fotoUrls'];
    if (rawPrices != null && rawPrices is! List<Object?>) {
      throw const FormatException('daftarHarga must be a JSON list.');
    }
    if (rawPhotos is! List<Object?>) {
      throw const FormatException('fotoUrls must be a JSON list.');
    }

    return LapakItem(
      id: _requiredString(json, 'id'),
      judul: _requiredString(json, 'judul'),
      pemilik: _requiredString(json, 'pemilik'),
      kategori: _requiredString(json, 'kategori'),
      deskripsi: _requiredString(json, 'deskripsi'),
      estimasiHarga: _requiredString(json, 'estimasiHarga'),
      daftarHarga: rawPrices == null
          ? const []
          : rawPrices
                .map<LapakPriceItem>(
                  (entry) => LapakPriceItem.fromJson(
                    _requiredJsonMap(entry, 'daftarHarga entry'),
                  ),
                )
                .toList(),
      noHp: _requiredString(json, 'noHp'),
      alamat: _requiredString(json, 'alamat'),
      latitude: _requiredDouble(json, 'latitude'),
      longitude: _requiredDouble(json, 'longitude'),
      jarak: _requiredString(json, 'jarak'),
      isBuka: _requiredBool(json, 'isBuka'),
      fotoUrls: rawPhotos.map((photo) {
        if (photo is! String) {
          throw const FormatException('Each fotoUrls entry must be a string.');
        }
        return photo;
      }).toList(),
      rating: _optionalDouble(json, 'rating') ?? 4.9,
      jumlahUlasan: _optionalInt(json, 'jumlahUlasan') ?? 24,
      terverifikasi: _optionalBool(json, 'terverifikasi') ?? true,
    );
  }

  Map<String, Object?> toJson() => {
    'id': id,
    'judul': judul,
    'pemilik': pemilik,
    'kategori': kategori,
    'deskripsi': deskripsi,
    'estimasiHarga': estimasiHarga,
    'daftarHarga': daftarHarga.map((item) => item.toJson()).toList(),
    'noHp': noHp,
    'alamat': alamat,
    'latitude': latitude,
    'longitude': longitude,
    'jarak': jarak,
    'isBuka': isBuka,
    'fotoUrls': fotoUrls,
    'rating': rating,
    'jumlahUlasan': jumlahUlasan,
    'terverifikasi': terverifikasi,
  };

  LapakItem copyWith({
    String? id,
    String? judul,
    String? pemilik,
    String? kategori,
    String? deskripsi,
    String? estimasiHarga,
    List<LapakPriceItem>? daftarHarga,
    String? noHp,
    String? alamat,
    double? latitude,
    double? longitude,
    String? jarak,
    bool? isBuka,
    List<String>? fotoUrls,
    double? rating,
    int? jumlahUlasan,
    bool? terverifikasi,
  }) {
    return LapakItem(
      id: id ?? this.id,
      judul: judul ?? this.judul,
      pemilik: pemilik ?? this.pemilik,
      kategori: kategori ?? this.kategori,
      deskripsi: deskripsi ?? this.deskripsi,
      estimasiHarga: estimasiHarga ?? this.estimasiHarga,
      daftarHarga: daftarHarga ?? this.daftarHarga,
      noHp: noHp ?? this.noHp,
      alamat: alamat ?? this.alamat,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      jarak: jarak ?? this.jarak,
      isBuka: isBuka ?? this.isBuka,
      fotoUrls: fotoUrls ?? this.fotoUrls,
      rating: rating ?? this.rating,
      jumlahUlasan: jumlahUlasan ?? this.jumlahUlasan,
      terverifikasi: terverifikasi ?? this.terverifikasi,
    );
  }
}

class LapakPriceItem {
  final String nama;
  final String harga;

  const LapakPriceItem({required this.nama, required this.harga});

  factory LapakPriceItem.fromJson(Map<String, dynamic> json) {
    return LapakPriceItem(
      nama: _requiredString(json, 'nama'),
      harga: _requiredString(json, 'harga'),
    );
  }

  Map<String, Object?> toJson() => {'nama': nama, 'harga': harga};

  LapakPriceItem copyWith({String? nama, String? harga}) {
    return LapakPriceItem(nama: nama ?? this.nama, harga: harga ?? this.harga);
  }
}

String _requiredString(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value is String) return value;
  throw FormatException('$key must be a string.');
}

double _requiredDouble(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value is num) return value.toDouble();
  throw FormatException('$key must be a number.');
}

double? _optionalDouble(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value == null) return null;
  if (value is num) return value.toDouble();
  throw FormatException('$key must be a number.');
}

int? _optionalInt(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value == null) return null;
  if (value is int) return value;
  throw FormatException('$key must be an integer.');
}

bool _requiredBool(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value is bool) return value;
  throw FormatException('$key must be a boolean.');
}

bool? _optionalBool(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value == null) return null;
  if (value is bool) return value;
  throw FormatException('$key must be a boolean.');
}

Map<String, dynamic> _requiredJsonMap(Object? value, String field) {
  if (value is Map<String, dynamic>) return value;
  throw FormatException('$field must be a JSON object.');
}
