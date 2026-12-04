import 'package:flutter/material.dart';

class CommunityGuidelinesScreen extends StatelessWidget {
  const CommunityGuidelinesScreen({super.key});

  static const _guidelines = [
    (
      Icons.verified_user_outlined,
      'Gunakan identitas dan informasi yang benar',
      'Cantumkan nama, alamat, harga, serta ketersediaan yang dapat '
          'dipertanggungjawabkan.',
    ),
    (
      Icons.handshake_outlined,
      'Jaga komunikasi yang saling menghormati',
      'Tanggapi pertanyaan dengan sopan dan sepakati detail transaksi '
          'secara jelas sebelum bertemu.',
    ),
    (
      Icons.security_outlined,
      'Utamakan keselamatan',
      'Pilih tempat bertemu yang aman, jangan membagikan kata sandi atau '
          'kode verifikasi, dan periksa barang atau jasa sebelum membayar.',
    ),
    (
      Icons.report_gmailerrorred_outlined,
      'Jangan memasang konten yang merugikan',
      'Hindari barang terlarang, informasi palsu, diskriminasi, spam, dan '
          'konten yang melanggar hukum.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Panduan komunitas')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: const Color(0xFFE8F4F0),
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Text(
              'Lapak Warga dibangun untuk saling membantu dan mendukung '
              'usaha di lingkungan sekitar. Mari jaga ruang ini tetap aman '
              'dan tepercaya.',
              style: TextStyle(height: 1.5, fontWeight: FontWeight.w600),
            ),
          ),
          const SizedBox(height: 14),
          for (final guideline in _guidelines)
            Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(guideline.$1, color: const Color(0xFF0F766E)),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            guideline.$2,
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            guideline.$3,
                            style: TextStyle(
                              color: Colors.blueGrey.shade700,
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
