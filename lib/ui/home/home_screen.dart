import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../domain/models/lapak_item.dart';
import 'home_view_model.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.onOpenCategories,
    required this.onOpenDetail,
    required this.onOpenSearch,
    required this.onOpenFavorites,
    required this.onOpenNotifications,
    required this.onCreateListing,
  });

  final VoidCallback onOpenCategories;
  final ValueChanged<LapakItem> onOpenDetail;
  final VoidCallback onOpenSearch;
  final VoidCallback onOpenFavorites;
  final VoidCallback onOpenNotifications;
  final VoidCallback onCreateListing;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const _allCategory = 'Semua';
  String _selectedCategory = _allCategory;

  @override
  Widget build(BuildContext context) {
    final viewModel = context.read<HomeViewModel>();
    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, _) {
        if (viewModel.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }
        if (viewModel.error != null && viewModel.listings.isEmpty) {
          return _HomeError(
            message: viewModel.error.toString(),
            onRetry: viewModel.load,
          );
        }

        final listings = viewModel.listings;
        final visibleListings = _selectedCategory == _allCategory
            ? listings
            : listings
                  .where((item) => item.kategori == _selectedCategory)
                  .toList();

        return LayoutBuilder(
          builder: (context, constraints) {
            final contentInset = constraints.maxWidth <= 448
                ? 16.0
                : (constraints.maxWidth - 448) / 2 + 16;
            return DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0xFFEDF5FC),
                    Color(0xFFDFEEFA),
                    Color(0xFFCFE5F7),
                  ],
                  stops: [0, 0.55, 1],
                ),
              ),
              child: CustomScrollView(
                slivers: [
                  _buildHeader(context, contentInset),
                  SliverPadding(
                    padding: EdgeInsets.fromLTRB(
                      contentInset,
                      24,
                      contentInset,
                      24,
                    ),
                    sliver: SliverMainAxisGroup(
                      slivers: [
                        SliverToBoxAdapter(child: _greeting(context)),
                        const SliverToBoxAdapter(child: SizedBox(height: 20)),
                        SliverToBoxAdapter(child: _promoCard()),
                        const SliverToBoxAdapter(child: SizedBox(height: 24)),
                        SliverToBoxAdapter(
                          child: _sectionHeader(
                            title: 'Pilih kebutuhanmu',
                            action: TextButton(
                              onPressed: widget.onOpenCategories,
                              child: const Text('Lihat semua'),
                            ),
                          ),
                        ),
                        const SliverToBoxAdapter(child: SizedBox(height: 10)),
                        SliverToBoxAdapter(child: _categoryCards(listings)),
                        const SliverToBoxAdapter(child: SizedBox(height: 24)),
                        SliverToBoxAdapter(
                          child: _sectionHeader(
                            title: 'Pilihan tetangga',
                            action: TextButton(
                              onPressed: widget.onOpenCategories,
                              child: const Text('Lihat semua'),
                            ),
                          ),
                        ),
                        const SliverToBoxAdapter(child: SizedBox(height: 10)),
                        if (visibleListings.isEmpty)
                          const SliverToBoxAdapter(
                            child: Padding(
                              padding: EdgeInsets.symmetric(vertical: 24),
                              child: Text(
                                'Belum ada lapak di kategori ini.',
                                textAlign: TextAlign.center,
                              ),
                            ),
                          )
                        else
                          SliverGrid(
                            delegate: SliverChildBuilderDelegate((
                              context,
                              index,
                            ) {
                              final item = visibleListings[index];
                              return _HomeListingCard(
                                item: item,
                                onTap: () => widget.onOpenDetail(item),
                              );
                            }, childCount: visibleListings.length),
                            gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 2,
                                  crossAxisSpacing: 12,
                                  mainAxisSpacing: 12,
                                  childAspectRatio: 0.7,
                                ),
                          ),
                        const SliverToBoxAdapter(child: SizedBox(height: 28)),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  SliverAppBar _buildHeader(BuildContext context, double contentInset) {
    return SliverAppBar(
      pinned: true,
      toolbarHeight: 76,
      automaticallyImplyLeading: false,
      titleSpacing: 0,
      backgroundColor: const Color(0xFFA8D5FA),
      foregroundColor: const Color(0xFF07142B),
      surfaceTintColor: Colors.transparent,
      scrolledUnderElevation: 0,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(18)),
      ),
      flexibleSpace: const DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: [Colors.white, Color(0xFFDFEEFA), Color(0xFFA8D5FA)],
          ),
        ),
      ),
      title: Padding(
        padding: EdgeInsets.only(left: contentInset, top: 8, bottom: 8),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF005FA3), Color(0xFF3B9AE8)],
                ),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.storefront_rounded,
                color: Color(0xFFFFFFFF),
                size: 22,
              ),
            ),
            const SizedBox(width: 11),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Lapak Warga',
                    style: TextStyle(
                      color: Color(0xFF07142B),
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.3,
                    ),
                  ),
                  SizedBox(height: 2),
                  Row(
                    children: [
                      Icon(
                        Icons.location_on_rounded,
                        size: 14,
                        color: Color(0xFF005FA3),
                      ),
                      SizedBox(width: 3),
                      Flexible(
                        child: Text(
                          'RW 05 · Sekitar Anda',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Color(0xFF2C4263),
                            fontSize: 11,
                          ),
                        ),
                      ),
                      Icon(
                        Icons.keyboard_arrow_down_rounded,
                        size: 15,
                        color: Color(0xFF2C4263),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      actions: [
        _HeaderAction(
          tooltip: 'Lapak tersimpan',
          icon: Icons.favorite_border_rounded,
          onPressed: widget.onOpenFavorites,
        ),
        _HeaderAction(
          tooltip: 'Notifikasi',
          icon: Icons.notifications_none_rounded,
          onPressed: widget.onOpenNotifications,
        ),
        SizedBox(width: contentInset - 8),
      ],
      bottom: const PreferredSize(
        preferredSize: Size.fromHeight(2),
        child: Divider(height: 2, color: Color(0xFF005FA3)),
      ),
    );
  }

  Widget _greeting(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text.rich(
          TextSpan(
            children: [
              const TextSpan(text: 'Belanja dekat, '),
              TextSpan(
                text: 'kenal tetangga.',
                style: const TextStyle(color: Color(0xFF005FA3)),
              ),
            ],
          ),
          style: GoogleFonts.spaceGrotesk(
            color: const Color(0xFF07142B),
            fontSize: 28,
            height: 1.18,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.5,
          ),
        ),
        const SizedBox(height: 7),
        Text(
          'Temukan kebutuhan harian dan jasa terpercaya dari warga sekitar.',
          style: TextStyle(
            color: const Color(0xFF2C4263),
            fontSize: 14,
            height: 1.45,
          ),
        ),
        const SizedBox(height: 16),
        Tooltip(
          message: 'Cari lapak',
          child: Material(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            child: InkWell(
              key: const Key('home-search'),
              borderRadius: BorderRadius.circular(14),
              onTap: widget.onOpenSearch,
              child: Container(
                height: 50,
                padding: const EdgeInsets.symmetric(horizontal: 15),
                decoration: BoxDecoration(
                  border: Border.all(
                    color: const Color(0xFF07142B),
                    width: 1.5,
                  ),
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x0C1B1C1A),
                      blurRadius: 8,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.search_rounded,
                      color: Color(0xFF005FA3),
                      size: 21,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Cari lapak, makanan, atau jasa...',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: const Color(0xFF2C4263),
                          fontSize: 12,
                        ),
                      ),
                    ),
                    Container(
                      width: 32,
                      height: 32,
                      decoration: const BoxDecoration(
                        color: Color(0xFF07142B),
                        borderRadius: BorderRadius.all(Radius.circular(10)),
                      ),
                      child: const Icon(
                        Icons.tune_rounded,
                        color: Color(0xFF3B9AE8),
                        size: 17,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _promoCard() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF3B9AE8), Color(0xFFA8D5FA), Color(0xFFCFE5F7)],
        ),
        border: Border.all(color: const Color(0xFF07142B), width: 1.5),
        borderRadius: BorderRadius.circular(14),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1F07142B),
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Dari warga, untuk warga.',
                  style: TextStyle(
                    color: Color(0xFF07142B),
                    fontSize: 19,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 5),
                const Text(
                  'Dukung usaha lokal di sekitar RW 05.',
                  style: TextStyle(
                    color: Color(0xFF07142B),
                    fontSize: 12,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 13),
                FilledButton(
                  onPressed: widget.onOpenCategories,
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFF07142B),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 9,
                    ),
                  ),
                  child: const Text('Jelajahi lapak'),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Container(
            width: 54,
            height: 54,
            decoration: BoxDecoration(
              color: const Color(0xFF1E3A6E),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(
              Icons.volunteer_activism_rounded,
              color: Color(0xFF3B9AE8),
              size: 27,
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionHeader({required String title, required Widget action}) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: GoogleFonts.spaceGrotesk(
              color: const Color(0xFF07142B),
              fontSize: 17,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        action,
      ],
    );
  }

  Widget _categoryCards(List<LapakItem> listings) {
    final categories = [
      _HomeCategory(
        title: 'Semua lapak',
        category: _allCategory,
        subtitle: '${listings.length} lapak',
        icon: Icons.storefront_rounded,
        color: const Color(0xFF07142B),
      ),
      _HomeCategory(
        title: 'Kuliner & stok',
        category: 'Jual Beli',
        subtitle:
            '${listings.where((item) => item.kategori == 'Jual Beli').length} lapak',
        icon: Icons.restaurant_rounded,
        color: const Color(0xFF005FA3),
      ),
      _HomeCategory(
        title: 'Jasa & servis',
        category: 'Jasa Tukang',
        subtitle:
            '${listings.where((item) => item.kategori == 'Jasa Tukang').length} lapak',
        icon: Icons.handyman_rounded,
        color: const Color(0xFF1E3A6E),
      ),
      const _HomeCategory(
        title: 'Buat lapak',
        subtitle: 'Pasang usaha',
        icon: Icons.add_business_rounded,
        color: Color(0xFF3B9AE8),
      ),
    ];

    return GridView.count(
      crossAxisCount: 2,
      crossAxisSpacing: 10,
      mainAxisSpacing: 10,
      childAspectRatio: 2.2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      children: [
        for (final category in categories)
          _CategoryCard(
            category: category,
            selected:
                category.category != null &&
                _selectedCategory == category.category,
            onTap: () {
              final value = category.category;
              if (value == null) {
                widget.onCreateListing();
              } else {
                setState(() => _selectedCategory = value);
              }
            },
          ),
      ],
    );
  }
}

class _HomeCategory {
  const _HomeCategory({
    required this.title,
    this.category,
    required this.subtitle,
    required this.icon,
    required this.color,
  });

  final String title;
  final String? category;
  final String subtitle;
  final IconData icon;
  final Color color;
}

class _CategoryCard extends StatelessWidget {
  const _CategoryCard({
    required this.category,
    required this.selected,
    required this.onTap,
  });

  final _HomeCategory category;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final borderColor = selected
        ? const Color(0xFF005FA3)
        : const Color(0xFFB2CEE8);
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        key: ValueKey(
          category.category == null
              ? 'home-category-create-listing'
              : 'home-category-${category.category}',
        ),
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            border: Border.all(color: borderColor, width: selected ? 2 : 1),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: category.color,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(category.icon, color: Colors.white, size: 23),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      category.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.spaceGrotesk(
                        color: const Color(0xFF07142B),
                        fontSize: 12,
                        height: 1.2,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      category.subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: category.category == null
                            ? const Color(0xFF005FA3)
                            : const Color(0xFF2C4263),
                        fontSize: 10,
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
}

class _HomeListingCard extends StatelessWidget {
  const _HomeListingCard({required this.item, required this.onTap});

  final LapakItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Card(
      clipBehavior: Clip.antiAlias,
      margin: EdgeInsets.zero,
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: Color(0xFFB2CEE8)),
      ),
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 5,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  item.fotoUrls.isEmpty
                      ? _imageFallback(colors)
                      : Image.network(
                          item.fotoUrls.first,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => _imageFallback(colors),
                        ),
                  Positioned(
                    top: 8,
                    left: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF07142B),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 6,
                            height: 6,
                            decoration: BoxDecoration(
                              color: item.isBuka
                                  ? const Color(0xFF3B9AE8)
                                  : const Color(0xFF5C7699),
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 5),
                          Text(
                            item.isBuka ? 'Buka' : 'Tutup',
                            style: TextStyle(
                              color: item.isBuka
                                  ? const Color(0xFF3B9AE8)
                                  : const Color(0xFF2C4263),
                              fontSize: 9,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              flex: 4,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(10, 8, 10, 9),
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
                              fontSize: 9,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const Icon(
                          Icons.star_rounded,
                          size: 14,
                          color: Color(0xFFB45309),
                        ),
                        const SizedBox(width: 2),
                        Text(
                          item.rating.toStringAsFixed(1),
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      item.judul,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.spaceGrotesk(
                        color: const Color(0xFF07142B),
                        fontSize: 12,
                        height: 1.2,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const Spacer(),
                    const Divider(height: 12),
                    Text(
                      item.estimasiHarga,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: colors.primary,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        Icon(
                          Icons.near_me_rounded,
                          size: 12,
                          color: Colors.blueGrey.shade500,
                        ),
                        const SizedBox(width: 3),
                        Expanded(
                          child: Text(
                            item.jarak,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: Colors.blueGrey.shade600,
                              fontSize: 9,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _imageFallback(ColorScheme colors) {
    return ColoredBox(
      color: const Color(0xFFCFE5F7),
      child: Center(
        child: Icon(Icons.storefront_rounded, color: colors.primary, size: 34),
      ),
    );
  }
}

class _HeaderAction extends StatelessWidget {
  const _HeaderAction({
    required this.tooltip,
    required this.icon,
    required this.onPressed,
  });

  final String tooltip;
  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: tooltip,
      visualDensity: VisualDensity.compact,
      onPressed: onPressed,
      style: IconButton.styleFrom(
        foregroundColor: const Color(0xFF07142B),
        backgroundColor: const Color(0xE6FFFFFF),
        side: const BorderSide(color: Color(0xFFB2CEE8)),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        elevation: 1,
      ),
      icon: Icon(icon),
    );
  }
}

class _HomeError extends StatelessWidget {
  const _HomeError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Beranda gagal dimuat:\n$message',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            FilledButton(onPressed: onRetry, child: const Text('Coba lagi')),
          ],
        ),
      ),
    );
  }
}
