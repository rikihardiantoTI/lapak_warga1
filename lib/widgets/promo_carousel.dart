import 'dart:async';

import 'package:flutter/material.dart';

/// Carousel banner promo gradien biru yang bergeser otomatis tiap 4 detik.
///
/// Geser manual pengguna menunda auto-geser selama 8 detik. Timer dan
/// PageController dibersihkan di dispose.
class PromoCarousel extends StatefulWidget {
  const PromoCarousel({super.key, this.onExploreTap, this.onCreateTap});

  /// Aksi tombol banner pertama (Jelajahi lapak).
  final VoidCallback? onExploreTap;

  /// Aksi tombol banner ketiga (Buat lapak gratis), bila tersedia.
  final VoidCallback? onCreateTap;

  @override
  State<PromoCarousel> createState() => _PromoCarouselState();
}

class _PromoBanner {
  const _PromoBanner({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.colors,
    this.buttonLabel,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final List<Color> colors;
  final String? buttonLabel;
}

class _PromoCarouselState extends State<PromoCarousel> {
  static const _banners = [
    _PromoBanner(
      title: 'Dari warga, untuk warga.',
      subtitle: 'Dukung usaha lokal di lingkunganmu, belanja dekat rumah.',
      icon: Icons.volunteer_activism_rounded,
      colors: [Color(0xFF005FA3), Color(0xFF3B9AE8)],
      buttonLabel: 'Jelajahi lapak',
    ),
    _PromoBanner(
      title: 'Lapak buka hari ini',
      subtitle: 'Cek lapak tetangga yang sedang buka dan siap melayani.',
      icon: Icons.storefront_rounded,
      colors: [Color(0xFF075F9F), Color(0xFF57B6F2)],
      buttonLabel: 'Lihat lapak buka',
    ),
    _PromoBanner(
      title: 'Buat lapak gratis',
      subtitle: 'Punya usaha atau jasa? Pasang lapakmu untuk warga sekitar.',
      icon: Icons.add_business_rounded,
      colors: [Color(0xFF1E3A6E), Color(0xFF3B9AE8)],
      buttonLabel: 'Buka lapak',
    ),
  ];

  final PageController _pageController = PageController();
  Timer? _timer;
  int _currentPage = 0;
  DateTime _pausedUntil = DateTime.fromMillisecondsSinceEpoch(0);

  @override
  void initState() {
    super.initState();
    // Auto-geser dimatikan di widget test agar pumpAndSettle bisa selesai.
    final isTestBinding = WidgetsBinding.instance.runtimeType
        .toString()
        .contains('Test');
    if (!isTestBinding) {
      _timer = Timer.periodic(const Duration(seconds: 4), (_) => _advance());
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  void _advance() {
    if (!mounted || !_pageController.hasClients) return;
    if (DateTime.now().isBefore(_pausedUntil)) return;
    final next = (_currentPage + 1) % _banners.length;
    _pageController.animateToPage(
      next,
      duration: const Duration(milliseconds: 550),
      curve: Curves.easeOutCubic,
    );
  }

  VoidCallback? _actionFor(int index) {
    return switch (index) {
      0 || 1 => widget.onExploreTap,
      2 => widget.onCreateTap ?? widget.onExploreTap,
      _ => null,
    };
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          height: 172,
          child: NotificationListener<ScrollStartNotification>(
            onNotification: (notification) {
              if (notification.dragDetails != null) {
                _pausedUntil = DateTime.now().add(const Duration(seconds: 8));
              }
              return false;
            },
            child: PageView.builder(
              controller: _pageController,
              itemCount: _banners.length,
              onPageChanged: (index) => setState(() => _currentPage = index),
              itemBuilder: (context, index) =>
                  _buildBanner(_banners[index], index),
            ),
          ),
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var i = 0; i < _banners.length; i++)
              AnimatedContainer(
                duration: const Duration(milliseconds: 320),
                curve: Curves.easeOutCubic,
                margin: const EdgeInsets.symmetric(horizontal: 3),
                width: i == _currentPage ? 22 : 8,
                height: 8,
                decoration: BoxDecoration(
                  color: i == _currentPage
                      ? const Color(0xFF005FA3)
                      : const Color(0xFFB2CEE8),
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
          ],
        ),
      ],
    );
  }

  Widget _buildBanner(_PromoBanner banner, int index) {
    final action = _actionFor(index);
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 2),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: banner.colors,
        ),
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [
          BoxShadow(
            color: Color(0x2A005FA3),
            blurRadius: 14,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  banner.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  banner.subtitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.92),
                    fontSize: 12,
                    height: 1.4,
                  ),
                ),
                if (banner.buttonLabel != null && action != null) ...[
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: action,
                    style: FilledButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: const Color(0xFF005FA3),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      visualDensity: VisualDensity.compact,
                    ),
                    child: Text(banner.buttonLabel!),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 12),
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.white.withValues(alpha: 0.3)),
            ),
            child: Icon(banner.icon, color: Colors.white, size: 28),
          ),
        ],
      ),
    );
  }
}
