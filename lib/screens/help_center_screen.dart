import 'package:flutter/material.dart';

class HelpCenterScreen extends StatelessWidget {
  const HelpCenterScreen({super.key});

  static const _questions = [
    (
      'Bagaimana cara menghubungi pemilik lapak?',
      'Buka detail lapak lalu pilih tombol pesan atau telepon. Pastikan Anda '
          'mengonfirmasi harga dan ketersediaan langsung kepada pemilik.',
    ),
    (
      'Bagaimana cara membuat lapak?',
      'Buka ikon Profil, pilih Buka lapak baru, lengkapi informasi, lalu '
          'terbitkan. Data disimpan pada perangkat ini.',
    ),
    (
      'Apakah transaksi dan pembayaran dilakukan di aplikasi?',
      'Belum. Aplikasi ini belum memiliki backend, checkout, atau pembayaran. '
          'Atur transaksi secara langsung dengan pemilik lapak.',
    ),
    (
      'Bagaimana cara mengatur lapak saya?',
      'Buka Profil, pilih Lapak saya. Ubah status buka atau tutup langsung '
          'dari sakelar, lalu pilih Atur informasi & harga untuk memperbarui '
          'kategori, deskripsi, kontak, alamat, atau daftar harga. Tombol hapus '
          'tersedia di kartu lapak.',
    ),
    (
      'Apakah data saya tersinkron ke perangkat lain?',
      'Belum. Data disimpan secara lokal pada perangkat dan tidak '
          'disinkronkan ke server.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pusat bantuan')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        children: [
          const Text(
            'Pertanyaan yang sering diajukan',
            style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          Text(
            'Informasi berikut menjelaskan batasan versi lokal Lapak Warga.',
            style: TextStyle(color: Colors.blueGrey.shade600),
          ),
          const SizedBox(height: 16),
          for (final question in _questions)
            Card(
              margin: const EdgeInsets.only(bottom: 9),
              child: ExpansionTile(
                title: Text(
                  question.$1,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                children: [
                  Text(
                    question.$2,
                    style: TextStyle(
                      color: Colors.blueGrey.shade700,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
