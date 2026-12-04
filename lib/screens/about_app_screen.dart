import 'package:flutter/material.dart';

class AboutAppScreen extends StatelessWidget {
  const AboutAppScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tentang aplikasi')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(24, 28, 24, 32),
        children: [
          Center(
            child: Container(
              width: 76,
              height: 76,
              decoration: BoxDecoration(
                color: const Color(0xFF0F766E),
                borderRadius: BorderRadius.circular(24),
              ),
              child: const Icon(
                Icons.storefront_rounded,
                color: Colors.white,
                size: 40,
              ),
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Lapak Warga',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 6),
          Text(
            'Temukan kebutuhan dan dukung usaha warga sekitar.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.blueGrey.shade600, height: 1.4),
          ),
          const SizedBox(height: 24),
          const _AboutCard(
            icon: Icons.people_alt_outlined,
            title: 'Tujuan',
            description:
                'Memudahkan warga menemukan produk, jasa, dan informasi '
                'lokal dalam satu aplikasi.',
          ),
          const _AboutCard(
            icon: Icons.phone_android_outlined,
            title: 'Penyimpanan data',
            description:
                'Daftar lapak dan favorit disimpan secara lokal di perangkat. '
                'Aplikasi ini belum menggunakan akun atau server.',
          ),
          const _AboutCard(
            icon: Icons.info_outline_rounded,
            title: 'Status versi',
            description:
                'Prototipe pembelajaran. Pemesanan, pembayaran, dan '
                'sinkronisasi antarperangkat belum tersedia.',
          ),
          const SizedBox(height: 12),
          Text(
            'Lapak Warga · Versi prototipe',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.blueGrey.shade500, fontSize: 12),
          ),
        ],
      ),
    );
  }
}

class _AboutCard extends StatelessWidget {
  const _AboutCard({
    required this.icon,
    required this.title,
    required this.description,
  });

  final IconData icon;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: Icon(icon, color: const Color(0xFF0F766E)),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 5),
          child: Text(description),
        ),
        isThreeLine: true,
      ),
    );
  }
}
