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
  di/
    app_dependencies.dart  Wiring repository, service, dan ViewModel
  data/
    lapak_repository.dart  Kontrak CRUD dan implementasi repository
    lapak_store.dart       Penyimpanan key-value lokal lintas platform
    lapak_seed_data.dart   Data contoh untuk demonstrasi
  services/
    lapak_service.dart     Alur async pemuatan dan perubahan lapak
  viewmodels/
    main_navigation_view_model.dart State navigasi dan data untuk UI
  models/                  Model domain
  screens/                 Halaman dan alur navigasi
  widgets/                 Komponen UI yang digunakan ulang
  main.dart                Entry point aplikasi
test/
  unit/                    Pengujian unit untuk logika/data
  widget/                  Pengujian UI dan alur pengguna
```

## Data dan batasan prototipe

`SharedPreferencesLapakRepository` menyimpan data lapak sebagai JSON di
penyimpanan lokal perangkat. Saat pertama kali dibuka, repository memuat data
contoh; perubahan berikutnya tetap tersimpan setelah aplikasi ditutup.
`InMemoryLapakRepository` disediakan untuk pengujian. Data lokal ini tidak
tersinkron ke perangkat lain. Percakapan, akun, unggah foto ke server,
notifikasi jarak jauh, pembayaran, dan pemrosesan pesanan belum memakai backend.
Untuk data besar atau banyak pengguna, penyimpanan lokal sebaiknya diganti atau
dilengkapi dengan database/API.

`LapakRepository` menyediakan operasi asinkron untuk membaca semua lapak,
mencari berdasarkan ID, menambah, memperbarui, dan menghapus. `LapakService`
mengatur alur aplikasi di atas repository. `AppDependencies` menggunakan
Provider untuk menyuntikkan repository, service, dan `MainNavigationViewModel`
ke widget aplikasi. ViewModel mengelola state loading, error, penyimpanan,
daftar lapak, dan tab; UI berlangganan perubahannya melalui `ListenableBuilder`.
Repository/service dapat dioverride ketika membuat `LapakWargaApp`, misalnya
untuk pengujian. Jeda `Future.delayed` pada service hanya simulasi waktu
respons, bukan koneksi internet atau backend sungguhan.

## Model dan JSON

`LapakItem`, `LapakPriceItem`, dan `ChatMessage` memakai field `final`,
menyediakan `copyWith`, serta memiliki pasangan `fromJson`/`toJson`.
`fromJson` memvalidasi tipe field dan melempar `FormatException` untuk data yang
tidak sesuai, bukan mengganti nilai yang salah secara diam-diam. List harga,
foto, dan byte foto pesan disalin agar perubahan pada list sumber tidak
mengubah model.

Nama key JSON mengikuti nama field model. `ChatMessage.createdAt` memakai
ISO-8601, `type` memakai nama enum (`text`, `location`, `image`, `voice`), dan
durasi suara disimpan sebagai `audioDurationMicros`. `imageBytes` diserialisasi
sebagai array byte dan `audioPath` adalah path lokal; format ini membantu
pertukaran data, tetapi belum menjadi penyimpanan media lintas perangkat.
