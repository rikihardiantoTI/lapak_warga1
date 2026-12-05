# Lapak Warga

**Belanja dekat, kenal tetangga.**

Lapak Warga adalah aplikasi Flutter yang membantu warga menjelajahi produk dan
jasa di lingkungan sekitar serta mengelola aktivitas lapak. Proyek ini dibuat
sebagai prototipe akademik dengan fokus pada antarmuka mobile, pemisahan
tanggung jawab kode, dan penyimpanan data lokal.

> **Status proyek:** prototipe. Lapak, profil, preferensi, tugas, dan permintaan
> pesanan menggunakan penyimpanan lokal. Aplikasi belum terhubung ke backend.

## Daftar Isi

- [Gambaran Aplikasi](#gambaran-aplikasi)
- [Fitur](#fitur)
- [Tampilan Aplikasi](#tampilan-aplikasi)
- [Teknologi dan Desain](#teknologi-dan-desain)
- [Arsitektur dan Struktur Folder](#arsitektur-dan-struktur-folder)
- [Model Data](#model-data)
- [Persyaratan dan Instalasi](#persyaratan-dan-instalasi)
- [Pengujian](#pengujian)
- [Batasan Prototipe](#batasan-prototipe)
- [Pengembang](#pengembang)

## Gambaran Aplikasi

Lapak Warga menggabungkan katalog usaha warga dengan alat sederhana untuk
mendukung kegiatan penjual. Navigasi utama terdiri dari **Beranda**, **Lapak**,
**Pesan**, **Tugas**, dan **Profil**.

Tema pasar lokal dipilih agar warga dapat menemukan penjual dan jasa dengan
lebih mudah, sementara pemilik lapak dapat mengatur informasi usahanya dari
aplikasi yang sama. Kategori, pencarian, status buka, dan informasi harga
membantu pengguna mempersempit pilihan tanpa membuat tampilan utama terasa
padat.

## Fitur

### Beranda dan pencarian lapak

- Menampilkan pilihan lapak dan kategori produk atau jasa.
- Mencari lapak berdasarkan nama, pemilik, deskripsi, harga, alamat, atau jarak.
- Menjelajahi kategori **Jual Beli** dan **Jasa Tukang**.
- Menyaring hasil agar hanya menampilkan lapak yang sedang buka.
- Menyimpan lapak favorit untuk dilihat kembali.

### Kelola lapak

- Membuat lapak dengan informasi produk atau jasa, kontak, dan alamat.
- Menambahkan kategori sendiri dan beberapa pilihan harga.
- Mengubah informasi lapak yang sudah dibuat.
- Mengatur status buka/tutup serta menghapus lapak.

### Permintaan dan riwayat pesanan

- Membuat permintaan dari halaman detail lapak yang sedang buka.
- Mengisi pilihan produk atau layanan, nama, nomor kontak, dan alamat.
- Melihat permintaan yang tersimpan dan membatalkan permintaan yang masih
  menunggu.

Permintaan pesanan hanya dicatat pada perangkat. Penjual belum menerima
pemberitahuan atau konfirmasi melalui aplikasi dan pembayaran tidak diproses.

### Pesan dan tugas

- **Pesan:** percakapan simulasi dengan penjual. Pesan tidak dikirim ke pengguna
  lain atau server.
- **Tugas:** membuat, menghapus, dan menandai tugas selesai/belum selesai.
  Progres dan kategori tugas diperbarui berdasarkan daftar tugas.

### Profil dan pengaturan

- Mengubah nama, nomor telepon, dan alamat rumah.
- Menyimpan preferensi kategori pemberitahuan di perangkat.
- Mengelola lapak, melihat favorit, membuka riwayat pesanan, dan mengakses
  panduan aplikasi.

Preferensi notifikasi belum menghasilkan notifikasi push karena layanan server
belum tersedia.

## Tampilan Aplikasi

Screenshot berikut menunjukkan alur utama aplikasi. Semua gambar dibaca dari
folder `docs/screenshots/`.

### Beranda

Beranda memperkenalkan Lapak Warga, menyediakan pencarian cepat, dan menampilkan
kategori serta pilihan lapak untuk mulai dijelajahi.

![Tampilan Beranda Lapak Warga](docs/screenshots/beranda.png)

### Lapak dan pencarian

Halaman ini menggabungkan pencarian, filter kategori, pilihan lapak yang sedang
buka, dan daftar hasil. Pengguna dapat memilih kartu untuk membuka detail lapak.

![Pencarian dan filter lapak](docs/screenshots/lapak-pencarian.png)

### Detail lapak

Detail menampilkan informasi usaha, kategori, harga, pemilik, dan lokasi. Dari
halaman ini pengguna dapat menghubungi penjual atau membuat permintaan pesanan.

![Detail lapak](docs/screenshots/detail-lapak.png)

### Membuat lapak

Form ini digunakan untuk mengisi identitas usaha, kategori, deskripsi, kontak,
dan daftar harga. Area foto menjelaskan bahwa unggah foto belum tersedia pada
prototipe.

![Form pembuatan lapak](docs/screenshots/buat-lapak.png)

### Mengelola lapak

Pemilik dapat melihat ringkasan lapak, mengubah status buka/tutup, mengatur
informasi dan harga, atau menghapus lapak.

![Halaman kelola lapak](docs/screenshots/kelola-lapak.png)

### Pesan

Daftar percakapan membantu pengguna menemukan penjual yang ingin dihubungi.
Percakapan pada prototipe merupakan simulasi lokal dan tidak dikirim ke penjual.

![Daftar percakapan](docs/screenshots/daftar-percakapan.png)

![Percakapan dengan penjual](docs/screenshots/percakapan-orang.png)

### Tugas

Halaman Tugas menampilkan jumlah tugas aktif, progres penyelesaian, kategori,
dan daftar pekerjaan yang perlu dilakukan untuk lapak.

![Halaman tugas lapak](docs/screenshots/tugas-lapak.png)

### Profil

Profil merangkum lapak milik pengguna dan menyediakan pintasan ke pengelolaan
lapak, favorit, serta riwayat pesanan.

![Halaman profil](docs/screenshots/halaman-profil.png)

### Edit profil

Nama, nomor telepon, dan alamat rumah dapat diperbarui melalui formulir ini.

![Form edit profil](docs/screenshots/edit-profil.png)

### Pengaturan notifikasi

Pengguna dapat memilih kategori pemberitahuan yang diinginkan. Preferensi
disimpan di perangkat; notifikasi push belum tersedia.

![Pengaturan notifikasi](docs/screenshots/pengaturan%20notifikasi.png)

### Riwayat pesanan

Riwayat memperlihatkan permintaan yang dibuat, pilihan lapak, status permintaan,
dan aksi pembatalan. Pada prototipe, data pesanan hanya tersimpan di perangkat
dan belum dikonfirmasi oleh penjual.

![Riwayat permintaan pesanan](docs/screenshots/riwayat-pesanan.png)

> **Privasi:** sebelum README dipublikasikan, samarkan nomor kontak atau alamat
> pribadi yang mungkin terlihat pada screenshot riwayat pesanan.

## Teknologi dan Desain

| Teknologi | Penggunaan |
| --- | --- |
| Flutter 3.47.8 stable | Versi Flutter yang digunakan untuk validasi proyek. |
| Dart 3.13.7 | Versi Dart yang memenuhi batas SDK proyek. |
| Provider | Dependency injection dan state management. |
| Shared Preferences | Penyimpanan data lokal melalui repository. |
| Google Fonts | Tipografi antarmuka, termasuk Space Grotesk. |
| Lucide Icons dan Material Icons | Ikon navigasi dan fitur aplikasi. |
| `url_launcher` | Membuka tautan seperti telepon atau peta. |
| `image_picker`, `geolocator`, `record`, `audioplayers` | Dukungan media, lokasi, dan audio pada fitur terkait. |

Tampilan menggunakan komponen Material dengan palet biru dan permukaan biru
muda, kartu berjarak konsisten, serta komponen yang menyesuaikan lebar layar.

## Arsitektur dan Struktur Folder

Pada fitur yang memakai lapisan data, alur umumnya adalah:

```text
Screen / Widget
      |
      v
ViewModel
      |
      v
Service
      |
      v
Repository
      |
      v
Penyimpanan lokal
```

`LapakWargaApp` menyiapkan dependency aplikasi. `AppDependencies` mendaftarkan
repository, service, dan ViewModel melalui `MultiProvider`. Repository bisa
diganti dengan implementasi in-memory saat pengujian. Sebagian halaman
pendukung tetap berada di `screens/`, sementara fitur utama yang lebih
terstruktur berada di `ui/`.

```text
lib/
├── app.dart                         Root MaterialApp
├── main.dart                        Entry point
├── app/
│   └── theme/                       Tema aplikasi
├── config/
│   └── dependencies.dart            Ekspor composition root
├── di/
│   └── app_dependencies.dart        MultiProvider dan dependency injection
├── domain/
│   └── models/                      Model domain lapak, tugas, profil, pesanan
├── data/
│   ├── repositories/                 Repository informasi, tugas, dan lapak
│   ├── services/                     Service alur data aplikasi
│   ├── lapak_seed_data.dart          Data awal demonstrasi
│   ├── lapak_store.dart              Abstraksi penyimpanan key-value
│   ├── order_history_repository.dart Riwayat permintaan pesanan lokal
│   └── profile_repository.dart       Profil dan preferensi lokal
├── services/                         Service lapak
├── viewmodels/                       State presentasi dan navigasi
├── ui/
│   ├── shell/                        Navigasi utama
│   ├── home/                         Beranda dan HomeViewModel
│   ├── listings/                     Kategori, pencarian, dan filter lapak
│   ├── tasks/                        Tugas dan TasksViewModel
│   └── community_info/               Informasi komunitas pendukung
├── screens/                          Detail, profil, pesan, dan form
├── models/                           Model pendukung, termasuk pesan
└── widgets/                          Komponen UI yang digunakan kembali

test/
├── unit/                             Model, repository, service, ViewModel
├── widget/                           Tampilan dan alur interaksi
└── support/                          Utilitas pengujian

docs/
└── screenshots/                      Tempat menyimpan screenshot aplikasi
```

### Ringkasan model data

| Model | Lokasi | Tanggung jawab |
| --- | --- | --- |
| `LapakItem` dan `LapakPriceItem` | `lib/domain/models/lapak_item.dart` | Informasi lapak dan pilihan harganya. |
| `CommunityTask` | `lib/domain/models/community_task.dart` | Tugas lapak dan status selesai. |
| `CommunityInfo` | `lib/domain/models/community_info.dart` | Informasi komunitas pendukung. |
| `CommunityRequest` | `lib/domain/models/community_request.dart` | Permintaan kebutuhan warga. |
| `ChatMessage` | `lib/models/chat_message.dart` | Isi pesan simulasi, termasuk payload media. |
| `ResidentProfile` | `lib/domain/models/resident_profile.dart` | Nama, nomor telepon, dan alamat rumah. |
| `NotificationPreferences` | `lib/domain/models/resident_profile.dart` | Pilihan kategori pemberitahuan lokal. |
| `OrderRequest` | `lib/domain/models/order_request.dart` | Permintaan pesanan lokal dan statusnya. |

## Persyaratan dan Instalasi

### Prasyarat

- Flutter SDK **3.47.8 stable** atau versi stabil yang kompatibel.
- Dart SDK yang memenuhi batas di `pubspec.yaml`, yaitu `^3.13.7`.
- Android Studio atau VS Code dengan Flutter SDK.
- Emulator/perangkat Android, atau Chrome untuk menjalankan aplikasi web.

Periksa instalasi Flutter dan perangkat yang tersedia:

```shell
flutter doctor -v
flutter devices
```

### Menjalankan aplikasi

Jalankan dari folder proyek:

```shell
flutter pub get
flutter run
```

Untuk menjalankan versi web di Chrome:

```shell
flutter run -d chrome
```

Untuk membuat build web:

```shell
flutter build web
```

Tidak diperlukan file `.env`, kredensial, atau server untuk mencoba prototipe.

## Pengujian

Jalankan analisis statis dan seluruh pengujian:

```shell
flutter analyze
flutter test
```

### Unit test

| File | Jumlah | Cakupan utama |
| --- | ---: | --- |
| `test/unit/chat_message_test.dart` | 4 | Serialisasi pesan, payload gambar/audio, `copyWith`, dan validasi tipe media. |
| `test/unit/community_info_test.dart` | 4 | Model informasi, penyimpanan lokal, data rusak, dan integrasi ViewModel. |
| `test/unit/community_task_repository_test.dart` | 2 | Seed tugas, operasi bersamaan, dan persistensi perubahan tugas. |
| `test/unit/favorite_listings_repository_test.dart` | 2 | Persistensi favorit dan penanganan data tersimpan yang tidak valid. |
| `test/unit/lapak_model_test.dart` | 5 | JSON lapak/harga, `copyWith`, perlindungan koleksi, dan validasi data. |
| `test/unit/lapak_repository_test.dart` | 4 | Lookup, CRUD, seed/persistensi, dan JSON tersimpan yang rusak. |
| `test/unit/lapak_service_test.dart` | 3 | Memuat, menambah, mencari, mengubah, dan menghapus lapak. |
| `test/unit/main_navigation_view_model_test.dart` | 3 | State loading, error, navigasi, dan penambahan lapak. |
| `test/unit/order_history_repository_test.dart` | 2 | Persistensi permintaan pesanan dan validasi riwayat rusak. |
| `test/unit/profile_repository_test.dart` | 2 | Persistensi profil/preferensi dan validasi data profil rusak. |
| **Total unit test** | **31** | |

### Widget test

| File | Jumlah | Cakupan utama |
| --- | ---: | --- |
| `test/widget/app_navigation_test.dart` | 14 | Navigasi, profil, alamat, notifikasi, pesanan, chat, favorit, dan tugas. |
| `test/widget/chat_screen_test.dart` | 1 | Pesan emoji dan konfirmasi sebelum berbagi lokasi. |
| `test/widget/lapak_form_test.dart` | 4 | Validasi form, layar sempit, kategori/harga, dan edit lapak. |
| `test/widget/listing_categories_test.dart` | 5 | Kategori, pencarian, filter lapak buka, dan layout layar sempit. |
| `test/widget/service_loading_test.dart` | 2 | State loading, error, dan tindakan coba lagi. |
| **Total widget test** | **26** | |

### Hasil pengujian terakhir

```text
Total tests: 57
Passed:      57
Failed:       0
```

Pemeriksaan terakhir juga menunjukkan `flutter analyze` tanpa masalah.

## Batasan Prototipe

- Lapak, favorit, tugas, profil, preferensi notifikasi, dan permintaan pesanan
  disimpan di perangkat yang sama.
- Tidak ada autentikasi, akun pengguna, API, backend, atau sinkronisasi
  antarperangkat.
- Percakapan tidak terkirim ke penjual sungguhan.
- Permintaan pesanan belum dikirim atau dikonfirmasi penjual; pembayaran tidak
  dilakukan melalui aplikasi.
- Preferensi notifikasi hanya disimpan. Notifikasi push belum diimplementasikan.
- Data awal lapak, jarak, rating, dan ulasan merupakan data demonstrasi, bukan
  data langsung dari warga.
- Unggah foto lapak belum tersedia pada form pembuatan/edit lapak.

## Pengembang

| Informasi | Detail |
| --- | --- |
| Nama | Riki Hardianto |
| Kelas | TI24G |
| NIM | 20240040015 |

---

Proyek ini dibuat untuk keperluan pembelajaran dan demonstrasi pengembangan
aplikasi Flutter.
