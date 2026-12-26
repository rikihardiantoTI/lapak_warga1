import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../models/lapak_model.dart';

class LapakCard extends StatelessWidget {
  final LapakItem item;
  final VoidCallback onTap;
  final bool? isFavorite;
  final VoidCallback? onFavoriteTap;

  /// Akhiran tag Hero agar unik bila lapak yang sama tampil di dua tab
  /// sekaligus (IndexedStack). Kosong = tag standar yang cocok dengan
  /// halaman detail.
  final String heroTagSuffix;

  const LapakCard({
    super.key,
    required this.item,
    required this.onTap,
    this.isFavorite,
    this.onFavoriteTap,
    this.heroTagSuffix = '',
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      color: Colors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: Color(0xFFE9EFED)),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Stack(
                children: [
                  Hero(
                    tag: 'lapak-photo-${item.id}$heroTagSuffix',
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(13),
                      child: SizedBox(
                        width: 104,
                        height: 112,
                        child: item.fotoUrls.isEmpty
                            ? _imageFallback()
                            : Image.network(
                                item.fotoUrls.first,
                                fit: BoxFit.cover,
                                errorBuilder: (_, _, _) => _imageFallback(),
                              ),
                      ),
                    ),
                  ),
                  if (isFavorite != null && onFavoriteTap != null)
                    Positioned(
                      top: 6,
                      right: 6,
                      child: _FavoriteButton(
                        isFavorite: isFavorite!,
                        onTap: onFavoriteTap!,
                      ),
                    ),
                ],
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            item.kategori,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: colors.primary,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        Icon(
                          LucideIcons.star,
                          size: 13,
                          color: Colors.amber.shade700,
                        ),
                        const SizedBox(width: 3),
                        Text(
                          '${item.rating.toStringAsFixed(1)} (${item.jumlahUlasan})',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 5),
                    Text(
                      item.judul,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 15,
                        height: 1.25,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      item.deskripsi,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.blueGrey.shade600,
                        fontSize: 12,
                        height: 1.35,
                      ),
                    ),
                    const SizedBox(height: 9),
                    Row(
                      children: [
                        Icon(
                          LucideIcons.mapPin,
                          size: 13,
                          color: Colors.blueGrey.shade500,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          item.jarak,
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.blueGrey.shade600,
                          ),
                        ),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: item.isBuka
                                ? const Color(0xFFE3F5EC)
                                : const Color(0xFFEFF2F4),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 7,
                                height: 7,
                                decoration: BoxDecoration(
                                  color: item.isBuka
                                      ? const Color(0xFF1A9A71)
                                      : Colors.grey,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 5),
                              Text(
                                item.isBuka ? 'Buka' : 'Tutup',
                                style: TextStyle(
                                  color: item.isBuka
                                      ? const Color(0xFF17815F)
                                      : Colors.grey.shade700,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 7),
                    Text(
                      item.estimasiHarga,
                      style: TextStyle(
                        color: colors.primary,
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _imageFallback() {
    return Container(
      color: const Color(0xFFE8F2EF),
      alignment: Alignment.center,
      child: const Icon(LucideIcons.store, size: 28, color: Color(0xFF0F766E)),
    );
  }
}

/// Tombol favorit dengan animasi pop saat status berubah.
class _FavoriteButton extends StatelessWidget {
  const _FavoriteButton({required this.isFavorite, required this.onTap});

  final bool isFavorite;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withValues(alpha: 0.92),
      shape: const CircleBorder(),
      elevation: 1,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(6),
          child: AnimatedScale(
            scale: isFavorite ? 1.18 : 1,
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutBack,
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              transitionBuilder: (child, animation) =>
                  ScaleTransition(scale: animation, child: child),
              child: Icon(
                isFavorite
                    ? Icons.favorite_rounded
                    : Icons.favorite_border_rounded,
                key: ValueKey(isFavorite),
                size: 17,
                color: isFavorite
                    ? const Color(0xFFE0455A)
                    : const Color(0xFF50615F),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
