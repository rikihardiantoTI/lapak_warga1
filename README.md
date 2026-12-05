# Lapak Warga

Aplikasi Flutter untuk membantu warga menemukan dan mempromosikan produk serta
jasa di lingkungan sekitar. Navigasi utama berfokus pada **Beranda**,
**Lapak**, **Pesan**, **Tugas**, dan **Profil**.

Data contoh, lapak, favorit, tugas, profil, preferensi notifikasi, dan
permintaan pesanan disimpan lokal di perangkat. Aplikasi belum memiliki
backend, autentikasi, atau sinkronisasi antarperangkat. Fitur Pesan merupakan
simulasi lokal; pesan tidak dikirim atau diterima oleh penjual.

Pengguna dapat mengubah nama, nomor telepon, dan alamat rumah. Permintaan
pesanan dibuat dari detail lapak dan tampil di Riwayat pesanan, termasuk pilihan
untuk membatalkan permintaan. Permintaan hanya tersimpan di perangkat; penjual
belum menerima pemberitahuan dan pembayaran tidak diproses melalui aplikasi.
Preferensi notifikasi juga tersimpan lokal, tetapi notifikasi push belum
tersedia.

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
fitur terkait pada halaman pendukung.

## Tema dan alasan pemilihan

Tema aplikasi adalah **pasar lokal warga**. Beranda menampilkan lapak di sekitar
dan memberi jalan cepat untuk mencari, menyimpan, serta mempromosikan usaha.
Tab Lapak menyediakan pencarian nama lapak, produk, atau jasa, filter kategori,
serta pilihan untuk menampilkan lapak yang sedang buka. Pesan membuka percakapan
simulasi, dan Tugas membantu penjual mengatur pekerjaan untuk lapaknya.
Informasi lingkungan umum tidak ditampilkan karena berada di luar fokus
aplikasi.

## Struktur dan tanggung jawab

```text
lib/
  app.dart                         Root MaterialApp dan parameter dependency injection
  config/dependencies.dart         MultiProvider dan composition root
  domain/models/                   Model lapak, tugas, dan fitur pendukung
  data/
    repositories/                  Kontrak serta implementasi penyimpanan
    services/                      Alur async dan simulasi waktu respons
    lapak_seed_data.dart           Data awal untuk demonstrasi
    lapak_store.dart               Abstraksi key-value storage
  services/lapak_service.dart      Service CRUD untuk fitur lapak
  ui/
    shell/                         Navigasi lima halaman utama
    home/                          Beranda dan HomeViewModel
    listings/                      Kategori dan ListingCategoriesViewModel
    tasks/                         Daftar tugas, tambah, hapus, dan TasksViewModel
  screens/                         Chat, detail, dan halaman fitur pendukung
  widgets/                         Komponen tampilan yang digunakan ulang
  main.dart                        Entry point
test/
  unit/                            Model, repository, dan ViewModel
  widget/                          Tab dan alur interaksi aplikasi
docs/screenshots/                  Screenshot halaman utama aplikasi
```

`LapakWargaApp` merakit `AppDependencies`. Composition root mendaftarkan
repository, service, dan ViewModel dengan `MultiProvider`. UI mendapatkan
ViewModel melalui Provider dan mendengarkan perubahan menggunakan
`ListenableBuilder` atau `Consumer`. Repository dapat diganti melalui parameter
aplikasi untuk pengujian. `Future.delayed` pada service hanya mensimulasikan
waktu respons, bukan koneksi backend.

### Data aplikasi

| Peran | Model | Pemakaian |
| --- | --- | --- |
| Data utama | `LapakItem` | Daftar lapak di Beranda dan Kategori. |
| Tugas lapak | `CommunityTask` | Tugas buatan pengguna yang dapat ditandai selesai atau dihapus. |
| Percakapan | `ChatMessage` | Pesan, foto, lokasi, dan voice note pada simulasi chat lokal. |
| Profil dan preferensi | `ResidentProfile`, `NotificationPreferences` | Data profil, alamat rumah, dan pilihan kategori pemberitahuan. |
| Permintaan pesanan | `OrderRequest` | Permintaan lokal dari detail lapak yang bisa dilihat atau dibatalkan. |

Repository mengatur baca/tulis data, service mengatur operasi asinkron, dan
ViewModel menyimpan state untuk masing-masing halaman. Tugas lapak dapat dibuat
dengan judul, catatan opsional, serta kategori seperti Produk, Pesanan, atau
Promosi; perubahan disimpan lokal pada perangkat.

## Screenshot UI yang perlu ditambahkan

Ambil screenshot langsung dari emulator/perangkat setelah menjalankan aplikasi.
Simpan manual sebagai PNG di `docs/screenshots/` dengan nama dan kondisi ini:

| Nama file | Foto yang perlu diambil |
| --- | --- |
| `beranda.png` | Beranda menampilkan sapaan, banner hijau, kategori, dan grid pilihan lapak. |
| `kategori-jual-beli.png` | Tab Lapak saat filter Jual Beli dipilih dan daftar produk terlihat. |
| `kategori-jasa.png` | Tab Lapak saat filter Jasa Tukang dipilih dan daftar jasa terlihat. |
| `pesan.png` | Tab Pesan menampilkan daftar lapak yang bisa dihubungi. |
| `chat-penjual.png` | Percakapan dengan penjual, termasuk pesan sambutan dan kolom pesan. |
| `tugas.png` | Tab Tugas menampilkan tugas lapak yang belum selesai dan sudah selesai. |
| `tambah-tugas.png` | Form tambah tugas dengan nama, catatan, dan kategori. |
| `detail-lapak.png` | Halaman detail salah satu lapak, termasuk foto, harga, dan informasi penjual. |
| `pasang-lapak.png` | Formulir Buka lapak dengan kategori dan beberapa field terlihat. |
| `lapak-saya.png` | Halaman Lapak saya yang menampilkan lapak milik pengguna. |

Pastikan screenshot tidak menampilkan data pribadi atau notifikasi perangkat.

## Pengujian

Jalankan `flutter test` untuk menguji model dan serialisasi JSON, persistensi
repository, perubahan status tugas, pengaturan profil, preferensi notifikasi,
alur pembuatan dan pembatalan permintaan pesanan, serta pencarian dan filter
lapak.

**Hasil pemeriksaan terbaru:** `flutter analyze` bersih; `flutter test`
meluluskan 57 test; `flutter build web` berhasil.

## Batasan prototipe

Lapak, favorit, tugas, profil, preferensi notifikasi, dan permintaan pesanan
disimpan pada perangkat yang sama. Pesan hanya disimulasikan di layar percakapan
dan tidak terkirim ke penjual. Permintaan pesanan belum dikonfirmasi penjual;
belum ada checkout atau pemrosesan pembayaran. Belum tersedia akun, notifikasi
jarak jauh, sinkronisasi, atau API. Penyimpanan lokal dapat diganti atau
dilengkapi repository berbasis database/API saat backend tersedia.
