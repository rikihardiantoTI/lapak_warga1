import 'package:flutter/material.dart';

class MarketplaceCommunityBanner extends StatelessWidget {
  final VoidCallback onExplore;

  const MarketplaceCommunityBanner({super.key, required this.onExplore});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 158,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF0F766E), Color(0xFF084F4A)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned(
            right: -34,
            top: -64,
            child: _CircleDecoration(size: 180, opacity: 0.08),
          ),
          Positioned(
            right: 24,
            bottom: -78,
            child: _CircleDecoration(size: 142, opacity: 0.06),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 18, 18),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text(
                        'Dari warga,\nuntuk warga.',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          height: 1.15,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.4,
                        ),
                      ),
                      const SizedBox(height: 7),
                      Text(
                        'Dukung usaha lokal di lingkunganmu.',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.82),
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextButton.icon(
                        onPressed: onExplore,
                        style: TextButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: const Color(0xFF0F766E),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        icon: const Icon(Icons.explore_rounded, size: 16),
                        label: const Text(
                          'Jelajahi lapak',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  width: 76,
                  height: 76,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.18),
                    ),
                  ),
                  child: const Icon(
                    Icons.volunteer_activism_rounded,
                    color: Colors.white,
                    size: 38,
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

class MarketplaceQuickCategories extends StatelessWidget {
  final String selectedCategory;
  final ValueChanged<String> onSelectCategory;
  final VoidCallback? onOpenNotifications;

  const MarketplaceQuickCategories({
    super.key,
    required this.selectedCategory,
    required this.onSelectCategory,
    this.onOpenNotifications,
  });

  static const _actions = [
    _QuickAction(
      id: 'nearby',
      label: 'Semua lapak',
      icon: Icons.storefront_rounded,
      background: Color(0xFFE6F4F1),
      foreground: Color(0xFF0F766E),
      category: 'Semua',
    ),
    _QuickAction(
      id: 'products',
      label: 'Kuliner & barang',
      icon: Icons.ramen_dining_rounded,
      background: Color(0xFFFFF1DF),
      foreground: Color(0xFFB96818),
      category: 'Jual Beli',
    ),
    _QuickAction(
      id: 'services',
      label: 'Jasa & servis',
      icon: Icons.handyman_rounded,
      background: Color(0xFFEAF0FF),
      foreground: Color(0xFF4968B1),
      category: 'Jasa Tukang',
    ),
    _QuickAction(
      id: 'news',
      label: 'Info RW',
      icon: Icons.campaign_rounded,
      background: Color(0xFFF2EAFE),
      foreground: Color(0xFF8056A8),
      opensNotifications: true,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Expanded(
              child: Text(
                'Pilih kebutuhanmu',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
              ),
            ),
            TextButton(
              onPressed: () => onSelectCategory('Semua'),
              child: const Text('Lihat semua'),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: _actions.map(_buildAction).toList(),
        ),
      ],
    );
  }

  Widget _buildAction(_QuickAction action) {
    final selected = action.category == selectedCategory;

    return Expanded(
      child: Semantics(
        button: true,
        label: action.label,
        child: InkWell(
          key: Key('quick-category-${action.id}'),
          borderRadius: BorderRadius.circular(18),
          onTap: () {
            if (action.opensNotifications) {
              onOpenNotifications?.call();
            } else if (action.category != null) {
              onSelectCategory(action.category!);
            }
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 4),
            child: Column(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: action.background,
                    borderRadius: BorderRadius.circular(19),
                    border: selected
                        ? Border.all(color: action.foreground, width: 1.5)
                        : null,
                  ),
                  child: Icon(action.icon, color: action.foreground, size: 25),
                ),
                const SizedBox(height: 8),
                Text(
                  action.label,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11,
                    height: 1.25,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CircleDecoration extends StatelessWidget {
  final double size;
  final double opacity;

  const _CircleDecoration({required this.size, required this.opacity});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white.withValues(alpha: opacity),
      ),
    );
  }
}

class _QuickAction {
  final String id;
  final String label;
  final IconData icon;
  final Color background;
  final Color foreground;
  final String? category;
  final bool opensNotifications;

  const _QuickAction({
    required this.id,
    required this.label,
    required this.icon,
    required this.background,
    required this.foreground,
    this.category,
    this.opensNotifications = false,
  });
}
