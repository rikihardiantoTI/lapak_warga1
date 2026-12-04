# Lapak Warga

Aplikasi Flutter untuk menemukan lapak, kuliner, jasa, dan informasi warga di
lingkungan sekitar. Versi saat ini adalah prototipe UI dengan data contoh yang
disimpan sementara di memori aplikasi.

## Persyaratan

- Flutter 3.47.8 stable atau lebih baru.
- Dart 3.13.7 atau lebih baru; batas SDK proyek tercantum di `pubspec.yaml`.
- Android Studio atau perangkat/emulator Android yang sudah dikonfigurasi untuk
  Flutter. Jalankan `flutter doctor -v` untuk memeriksa toolchain.

Versi di atas adalah baseline yang digunakan untuk menjalankan pemeriksaan
proyek. Versi dependensi aplikasi dikunci dalam `pubspec.lock`.

## Menyiapkan dan menjalankan

Dari direktori root proyek:

```shell
flutter pub get
flutter analyze
flutter test
flutter run
```

Pilih perangkat tertentu dengan `flutter devices`, lalu jalankan
`flutter run -d <device-id>`. Tidak ada file `.env`, kredensial, atau layanan
backend yang perlu dikonfigurasi untuk menjalankan prototipe ini. Fitur kamera,
lokasi, dan perekaman suara memerlukan perangkat serta izin yang sesuai.

## Struktur proyek

```text
lib/
  app/
    theme/                 Tema aplikasi
    lapak_warga_app.dart   Komposisi MaterialApp dan dependensi aplikasi
  data/
    lapak_repository.dart  Kontrak dan implementasi repository lokal
    lapak_seed_data.dart   Data contoh untuk demonstrasi
  models/                  Model domain
  screens/                 Halaman dan alur navigasi
  widgets/                 Komponen UI yang digunakan ulang
  main.dart                Entry point aplikasi
test/
  unit/                    Pengujian unit untuk logika/data
  widget/                  Pengujian UI dan alur pengguna
```

## Data dan batasan prototipe

`InMemoryLapakRepository` memisahkan akses data dari tampilan dan menyediakan
data contoh. Lapak yang ditambahkan hanya tersedia selama aplikasi berjalan;
data akan kembali ke contoh awal setelah aplikasi ditutup. Percakapan, akun,
unggah foto ke server, notifikasi jarak jauh, pembayaran, dan pemrosesan pesanan
belum memakai backend. Sebelum digunakan sebagai layanan produksi, implementasi
repository perlu diganti atau dilengkapi dengan penyimpanan persisten dan API
yang sesuai.
