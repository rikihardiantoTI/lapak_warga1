# Lapak Warga

Aplikasi Flutter untuk membantu warga menemukan lapak, layanan, checklist
kegiatan, dan informasi lingkungan. Empat tab utama aplikasi adalah **Beranda**,
**Kategori**, **Checklist**, dan **Info warga**.

Data contoh dan data baru disimpan lokal di perangkat. Aplikasi belum memiliki
backend, autentikasi, sinkronisasi antarperangkat, maupun publikasi informasi
ke warga lain.

## Persyaratan dan menjalankan aplikasi

- Flutter 3.47.8 stable atau lebih baru.
- Dart 3.13.7 atau lebih baru (batas SDK dicantumkan di `pubspec.yaml`).
- Android Studio atau perangkat/emulator yang sudah dikonfigurasi untuk
  Flutter. Periksa konfigurasi dengan `flutter doctor -v`.

Jalankan dari direktori proyek:

```shell
flutter pub get
flutter analyze
flutter test
flutter run
```

Pilih perangkat dengan `flutter devices`, kemudian jalankan
`flutter run -d <device-id>`. Tidak diperlukan `.env`, kredensial, atau server
untuk mencoba aplikasi. Izin kamera, lokasi, dan mikrofon hanya diperlukan oleh
fitur terkait pada halaman lain.

## Tema dan alasan pemilihan

Tema aplikasi adalah **layanan dan informasi berbasis komunitas warga**.
Lapak lokal membantu warga menemukan produk maupun jasa dari tetangga, sedangkan
checklist dan papan informasi mendukung kegiatan lingkungan. Tema ini dipilih
agar satu aplikasi memiliki data yang dapat ditampilkan, aksi yang dapat
dilakukan, dan informasi yang dapat dibaca—sesuai pemisahan jenis data pada
arsitektur tugas. Seluruh alur saat ini bersifat lokal/demo, bukan layanan
publikasi sungguhan.

## Struktur dan tanggung jawab

```text
lib/
  app.dart                         Root MaterialApp dan parameter dependency injection
  config/dependencies.dart         MultiProvider dan composition root
  domain/models/                   Model data utama, aksi, dan informasi
  data/
    repositories/                  Kontrak serta implementasi penyimpanan
    services/                      Service untuk data utama, aksi, dan informasi
    lapak_seed_data.dart           Data awal untuk demonstrasi
    lapak_store.dart               Abstraksi key-value storage
  services/lapak_service.dart      Service CRUD untuk fitur lapak yang sudah ada
  ui/
    shell/                         Empat tab utama dan navigasi
    home/                          Beranda dan HomeViewModel
    listings/                      Kategori dan ListingCategoriesViewModel
    checklist/                     Checklist dan ChecklistViewModel
    community_info/                Informasi warga dan CommunityInfoViewModel
  screens/                         Halaman fitur pendukung yang sudah ada
  widgets/                         Komponen tampilan yang digunakan ulang
  main.dart                        Entry point
test/
  unit/                            Model, repository, dan ViewModel
  widget/                          Tab dan alur interaksi aplikasi
```

`LapakWargaApp` merakit `AppDependencies`. Composition root mendaftarkan
repository, service, dan ViewModel dengan `MultiProvider`. `LapakWargaService`
mengatur alur data utama, checklist, dan informasi; `LapakService` tetap
digunakan oleh alur CRUD lapak yang telah ada. UI mendapatkan
ViewModel melalui Provider dan mendengarkan perubahan menggunakan
`ListenableBuilder` atau `Consumer`. Repository dapat diganti melalui
parameter aplikasi untuk pengujian.

### Tiga jenis data pada tema aplikasi

| Jenis pada tugas | Model | Sumber dan pemakaian |
| --- | --- | --- |
| Data utama | `LapakItem` | Repository lapak; ditampilkan pada Beranda dan kategori Jual Beli, Jasa Tukang, serta Info Warga. |
| Data aksi | `CommunityTask` | `CommunityTaskRepository`; warga menandai checklist selesai atau belum selesai. Perubahan memperbarui badge dan Beranda. |
| Data informasi | `CommunityInfo` | Repository informasi; kabar lingkungan dapat dibaca dan difilter menurut kategori. |

Setiap jenis disediakan dengan setidaknya lima data contoh. Model memiliki field
immutable serta serialisasi JSON. Repository mengatur baca/tulis data, sedangkan
`LapakWargaService` menyediakan operasi async. Jeda `Future.delayed` pada service
mensimulasikan waktu respons dan bukan koneksi backend.

## Empat tab dan bukti screenshot

Untuk mengumpulkan bukti visual, jalankan aplikasi pada emulator/perangkat dan
simpan screenshot nyata dari masing-masing kondisi berikut. README ini tidak
mengklaim screenshot yang belum diambil.

| Bukti | Kondisi yang ditampilkan |
| --- | --- |
| Beranda | Daftar lapak serta ringkasan checklist warga yang belum selesai. |
| Kategori | Segmen Jual Beli, Jasa Tukang, dan Info Warga; pilih Info Warga untuk melihat data contoh. |
| Checklist sebelum | Bagian Belum selesai, jumlah tugas, dan badge pada tab Checklist. |
| Checklist sesudah | Centang salah satu tugas; pastikan tugas berpindah ke Selesai dan jumlah/badge berkurang. |
| Info warga | Daftar kabar, filter kategori, dan formulir tambah informasi. |

## Pengujian

Jalankan `flutter test` untuk menguji model dan serialisasi JSON, persistensi
repository, pemuatan serta penambahan informasi lewat ViewModel/service,
deduplikasi pemuatan checklist, perubahan status, dan alur widget empat tab.

**Hasil pemeriksaan terbaru:** `flutter analyze` bersih; `flutter test`
meluluskan 38 test; `flutter build web` berhasil.

## Batasan prototipe

Data lapak, checklist, favorit, dan informasi disimpan di perangkat yang sama.
Informasi yang dibuat tidak terlihat oleh perangkat warga lain. Belum tersedia
akun, transaksi, notifikasi jarak jauh, sinkronisasi, atau API. Penyimpanan
lokal dapat diganti atau dilengkapi repository berbasis database/API saat
backend tersedia.
