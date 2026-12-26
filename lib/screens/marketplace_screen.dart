import 'package:flutter/material.dart';

import '../models/lapak_model.dart';
import '../widgets/animated_entrance.dart';
import '../widgets/lapak_card.dart';
import '../widgets/lapak_sort.dart';
import '../widgets/pressable_scale.dart';
import '../widgets/marketplace/community_sections.dart';
import '../widgets/marketplace/featured_listings_section.dart';

class MarketplaceScreen extends StatefulWidget {
  final List<LapakItem> items;
  final String title;
  final String? initialCategory;
  final bool showWelcome;
  final ValueChanged<LapakItem> onOpenDetail;
  final VoidCallback? onOpenNotifications;
  final VoidCallback? onOpenSearch;
  final VoidCallback? onOpenFavorites;
  final VoidCallback? onOpenCommunityRequests;

  const MarketplaceScreen({
    super.key,
    required this.items,
    required this.title,
    required this.onOpenDetail,
    this.onOpenNotifications,
    this.onOpenSearch,
    this.onOpenFavorites,
    this.onOpenCommunityRequests,
    this.initialCategory,
    this.showWelcome = false,
  });

  @override
  State<MarketplaceScreen> createState() => _MarketplaceScreenState();
}

class _MarketplaceScreenState extends State<MarketplaceScreen> {
  final GlobalKey _listingKey = GlobalKey();
  final TextEditingController _searchController = TextEditingController();
  late String _selectedCategory;
  String _query = '';
  LapakSort _sort = LapakSort.rekomendasi;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<String> get _categories => [
    'Semua',
    'Jual Beli',
    'Jasa Tukang',
    ...widget.items
        .map((item) => item.kategori)
        .where(
          (category) =>
              category != 'Semua' &&
              category != 'Jual Beli' &&
              category != 'Jasa Tukang',
        )
        .toSet(),
  ];

  @override
  void initState() {
    super.initState();
    _selectedCategory = widget.initialCategory ?? 'Semua';
  }

  @override
  Widget build(BuildContext context) {
    final filteredItems = widget.items.where((item) {
      final matchesCategory =
          _selectedCategory == 'Semua' || item.kategori == _selectedCategory;
      final normalizedQuery = _query.trim().toLowerCase();
      final matchesQuery =
          normalizedQuery.isEmpty ||
          item.judul.toLowerCase().contains(normalizedQuery) ||
          item.deskripsi.toLowerCase().contains(normalizedQuery) ||
          item.pemilik.toLowerCase().contains(normalizedQuery);
      return matchesCategory && matchesQuery;
    }).toList();
    final sortedItems = sortLapak(filteredItems, _sort);

    return RefreshIndicator(
      onRefresh: () async {
        await Future<void>.delayed(const Duration(milliseconds: 600));
        if (mounted) setState(() {});
      },
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        slivers: [
          SliverToBoxAdapter(child: _constrainContent(_buildHeader(context))),
          if (widget.showWelcome) ...[
            SliverToBoxAdapter(
              child: _constrainContent(
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                  child: MarketplaceCommunityBanner(
                    onExplore: () => _selectCategory('Semua'),
                  ),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: _constrainContent(
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
                  child: MarketplaceQuickCategories(
                    selectedCategory: _selectedCategory,
                    onSelectCategory: _selectCategory,
                    onOpenNotifications: widget.onOpenNotifications,
                  ),
                ),
              ),
            ),
            if (sortedItems.isNotEmpty)
              SliverToBoxAdapter(
                child: _constrainContent(
                  Padding(
                    padding: const EdgeInsets.only(top: 25),
                    child: FeaturedListingsSection(
                      items: sortedItems.take(4).toList(),
                      onOpenDetail: widget.onOpenDetail,
                    ),
                  ),
                ),
              ),
          ],
          SliverToBoxAdapter(
            child: _constrainContent(
              KeyedSubtree(
                key: _listingKey,
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                    20,
                    widget.showWelcome ? 26 : 20,
                    20,
                    0,
                  ),
                  child: _buildListingHeader(context, sortedItems.length),
                ),
              ),
            ),
          ),
          if (sortedItems.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: _emptyState(context),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
              sliver: SliverList.builder(
                itemCount: sortedItems.length,
                itemBuilder: (context, index) => _constrainContent(
                  AnimatedEntrance(
                    index: index,
                    child: PressableScale(
                      child: LapakCard(
                        item: sortedItems[index],
                        onTap: () => widget.onOpenDetail(sortedItems[index]),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _constrainContent(Widget child) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720),
        child: child,
      ),
    );
  }

  void _selectCategory(String category) {
    setState(() => _selectedCategory = category);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final target = _listingKey.currentContext;
      if (target != null) {
        Scrollable.ensureVisible(
          target,
          duration: const Duration(milliseconds: 350),
          curve: Curves.easeOutCubic,
        );
      }
    });
  }

  Widget _buildHeader(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (widget.showWelcome) ...[
            Row(
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: const Color(0xFF0F766E),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Icon(
                    Icons.storefront_rounded,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Lapak Warga',
                        style: textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.5,
                        ),
                      ),
                      Text(
                        'Produk & jasa warga sekitar',
                        style: TextStyle(
                          color: Colors.blueGrey.shade600,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton.filledTonal(
                  tooltip: 'Notifikasi',
                  onPressed: widget.onOpenNotifications,
                  style: IconButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: const Color(0xFF263B38),
                  ),
                  icon: const Icon(Icons.notifications_none_rounded),
                ),
                IconButton(
                  tooltip: 'Cari lapak',
                  onPressed: widget.onOpenSearch,
                  icon: const Icon(Icons.search_rounded),
                ),
                IconButton(
                  tooltip: 'Lapak tersimpan',
                  onPressed: widget.onOpenFavorites,
                  icon: const Icon(Icons.favorite_border_rounded),
                ),
                IconButton(
                  tooltip: 'Papan kebutuhan warga',
                  onPressed: widget.onOpenCommunityRequests,
                  icon: const Icon(Icons.campaign_outlined),
                ),
              ],
            ),
            const SizedBox(height: 22),
            Text(
              'Belanja dekat, dukung usaha lokal.',
              style: textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w800,
                height: 1.12,
                letterSpacing: -0.8,
              ),
            ),
            const SizedBox(height: 7),
            Text(
              'Temukan kebutuhan harian dan jasa dari warga sekitar.',
              style: TextStyle(color: Colors.blueGrey.shade600, height: 1.45),
            ),
          ] else ...[
            Text(
              widget.title,
              style: textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w800,
                letterSpacing: -0.5,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              'Temukan warga yang siap membantu di sekitar Anda.',
              style: TextStyle(color: Colors.blueGrey.shade600, fontSize: 13),
            ),
          ],
          const SizedBox(height: 17),
          TextField(
            controller: _searchController,
            onChanged: (value) => setState(() => _query = value),
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              hintText: 'Cari lapak, makanan, atau jasa...',
              prefixIcon: const Icon(Icons.search_rounded),
              suffixIcon: IconButton(
                tooltip: 'Filter kategori',
                onPressed: _showFilterSheet,
                icon: const Icon(Icons.tune_rounded),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildListingHeader(BuildContext context, int itemCount) {
    return Column(
      children: [
        Row(
          children: [
            const Expanded(
              child: Text(
                'Lapak di sekitar',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
              ),
            ),
            Text(
              '$itemCount ditemukan',
              style: TextStyle(color: Colors.blueGrey.shade600, fontSize: 12),
            ),
          ],
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 38,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: _categories.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final category = _categories[index];
              final selected = category == _selectedCategory;
              return ChoiceChip(
                label: Text(
                  category == 'Jual Beli' ? 'Kuliner & Barang' : category,
                ),
                selected: selected,
                showCheckmark: false,
                onSelected: (_) => setState(() => _selectedCategory = category),
                selectedColor: const Color(0xFF0F766E),
                backgroundColor: Colors.white,
                labelStyle: TextStyle(
                  color: selected ? Colors.white : const Color(0xFF50615F),
                  fontWeight: FontWeight.w600,
                  fontSize: 12,
                ),
                side: BorderSide(
                  color: selected
                      ? const Color(0xFF0F766E)
                      : const Color(0xFFE5ECEA),
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 38,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: LapakSort.values.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final sort = LapakSort.values[index];
              final selected = sort == _sort;
              return PressableScale(
                child: ChoiceChip(
                  key: ValueKey('marketplace-sort-${sort.name}'),
                  label: Text(sort.label),
                  selected: selected,
                  showCheckmark: false,
                  onSelected: (_) => setState(() => _sort = sort),
                  selectedColor: const Color(0xFF005FA3),
                  backgroundColor: Colors.white,
                  labelStyle: TextStyle(
                    color: selected ? Colors.white : const Color(0xFF50615F),
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                  side: BorderSide(
                    color: selected
                        ? const Color(0xFF005FA3)
                        : const Color(0xFFE5ECEA),
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  void _showFilterSheet() {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Filter kategori',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 8),
              for (final category in _categories)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    category == 'Jual Beli' ? 'Kuliner & Barang' : category,
                  ),
                  trailing: _selectedCategory == category
                      ? const Icon(
                          Icons.check_circle_rounded,
                          color: Color(0xFF0F766E),
                        )
                      : null,
                  onTap: () {
                    setState(() => _selectedCategory = category);
                    Navigator.of(sheetContext).pop();
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _emptyState(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 40),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.search_off_rounded,
            size: 72,
            color: Color(0xFF8A9B98),
          ),
          const SizedBox(height: 12),
          const Text(
            'Belum ada lapak yang cocok',
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 5),
          Text(
            'Coba kata kunci lain atau ubah kategori pilihan Anda.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.blueGrey.shade600, fontSize: 13),
          ),
          if (_selectedCategory != 'Semua' ||
              _query.isNotEmpty ||
              _sort != LapakSort.rekomendasi) ...[
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: () {
                _searchController.clear();
                setState(() {
                  _selectedCategory = 'Semua';
                  _query = '';
                  _sort = LapakSort.rekomendasi;
                });
              },
              icon: const Icon(Icons.filter_alt_off_rounded, size: 18),
              label: const Text('Reset filter'),
            ),
          ],
        ],
      ),
    );
  }
}
