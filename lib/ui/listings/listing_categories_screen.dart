import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../domain/models/lapak_item.dart';
import '../../viewmodels/favorite_listings_view_model.dart';
import '../../widgets/animated_entrance.dart';
import '../../widgets/lapak_card.dart';
import '../../widgets/lapak_sort.dart';
import '../../widgets/pressable_scale.dart';
import 'listing_categories_view_model.dart';

const _listingsInk = Color(0xFF102641);
const _listingsBlue = Color(0xFF075F9F);
const _listingsMuted = Color(0xFF56718A);
const _listingsBackground = Color(0xFFEDF5FC);

class ListingCategoriesScreen extends StatefulWidget {
  const ListingCategoriesScreen({super.key, required this.onOpenDetail});

  final ValueChanged<LapakItem> onOpenDetail;

  @override
  State<ListingCategoriesScreen> createState() =>
      _ListingCategoriesScreenState();
}

class _ListingCategoriesScreenState extends State<ListingCategoriesScreen> {
  late final TextEditingController _searchController;
  LapakSort _sort = LapakSort.rekomendasi;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(
      text: context.read<ListingCategoriesViewModel>().searchQuery,
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.read<ListingCategoriesViewModel>();
    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, _) {
        if (viewModel.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }
        if (viewModel.error != null) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.cloud_off_rounded,
                    color: _listingsBlue,
                    size: 40,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Data lapak gagal dimuat: ${viewModel.error}',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: viewModel.load,
                    child: const Text('Coba lagi'),
                  ),
                ],
              ),
            ),
          );
        }

        final visibleListings = sortLapak(viewModel.listings, _sort);
        final visibleOpenCount = visibleListings
            .where((item) => item.isBuka)
            .length;
        return DecoratedBox(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [_listingsBackground, Color(0xFFE2EFFA)],
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(viewModel),
              _buildSearchField(viewModel),
              _buildCategoryFilters(viewModel),
              _buildAvailabilityFilters(viewModel),
              _buildSortChips(),
              Expanded(
                child: visibleListings.isEmpty
                    ? _buildEmptyState(viewModel)
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.fromLTRB(20, 0, 20, 5),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    '${visibleListings.length} lapak ditemukan',
                                    style: const TextStyle(
                                      color: _listingsInk,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                                if (visibleOpenCount > 0)
                                  Row(
                                    children: [
                                      const Icon(
                                        Icons.circle,
                                        color: Color(0xFF17A477),
                                        size: 8,
                                      ),
                                      const SizedBox(width: 5),
                                      Text(
                                        '$visibleOpenCount buka',
                                        style: const TextStyle(
                                          color: _listingsMuted,
                                          fontSize: 11,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                              ],
                            ),
                          ),
                          Expanded(
                            child: RefreshIndicator(
                              onRefresh: viewModel.load,
                              child: SingleChildScrollView(
                                key: const Key('listing-results'),
                                physics: const AlwaysScrollableScrollPhysics(),
                                padding: const EdgeInsets.fromLTRB(
                                  16,
                                  2,
                                  16,
                                  24,
                                ),
                                child: Column(
                                  children: [
                                    for (
                                      var index = 0;
                                      index < visibleListings.length;
                                      index++
                                    )
                                      Builder(
                                        builder: (context) {
                                          final item = visibleListings[index];
                                          final favorites = context
                                              .watch<
                                                FavoriteListingsViewModel
                                              >();
                                          return AnimatedEntrance(
                                            index: index,
                                            child: PressableScale(
                                              child: LapakCard(
                                                item: item,
                                                isFavorite: favorites.contains(
                                                  item.id,
                                                ),
                                                onFavoriteTap: () =>
                                                    favorites.toggle(item.id),
                                                onTap: () =>
                                                    widget.onOpenDetail(item),
                                              ),
                                            ),
                                          );
                                        },
                                      ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildHeader(ListingCategoriesViewModel viewModel) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 4),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF075F9F), Color(0xFF3B9AE8)],
          ),
          borderRadius: BorderRadius.circular(18),
          boxShadow: const [
            BoxShadow(
              color: Color(0x22075F9F),
              blurRadius: 14,
              offset: Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.18),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.white.withValues(alpha: 0.28)),
              ),
              child: const Icon(
                Icons.storefront_rounded,
                color: Colors.white,
                size: 25,
              ),
            ),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Kategori lapak',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 19,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${viewModel.allListings.length} lapak warga di sekitar Anda',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.9),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.near_me_rounded, color: Colors.white, size: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchField(ListingCategoriesViewModel viewModel) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFFD4E3F0)),
          boxShadow: const [
            BoxShadow(
              color: Color(0x0B102641),
              blurRadius: 8,
              offset: Offset(0, 3),
            ),
          ],
        ),
        child: TextField(
          key: const Key('listing-search-field'),
          controller: _searchController,
          textInputAction: TextInputAction.search,
          onChanged: viewModel.setSearchQuery,
          decoration: InputDecoration(
            hintText: 'Cari lapak, produk, atau jasa',
            hintStyle: const TextStyle(color: Color(0xFF8296A9), fontSize: 13),
            prefixIcon: const Icon(
              Icons.search_rounded,
              color: _listingsBlue,
              size: 22,
            ),
            suffixIcon: viewModel.searchQuery.isEmpty
                ? null
                : IconButton(
                    key: const Key('listing-search-clear'),
                    tooltip: 'Hapus pencarian',
                    onPressed: () {
                      _searchController.clear();
                      viewModel.setSearchQuery('');
                    },
                    icon: const Icon(Icons.close_rounded, size: 19),
                  ),
            border: InputBorder.none,
            contentPadding: const EdgeInsets.symmetric(vertical: 11),
          ),
        ),
      ),
    );
  }

  Widget _buildCategoryFilters(ListingCategoriesViewModel viewModel) {
    return SizedBox(
      height: 34,
      child: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        scrollDirection: Axis.horizontal,
        children: [
          for (
            var index = 0;
            index < ListingCategoriesViewModel.categories.length;
            index++
          )
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                key: ValueKey(
                  'listing-category-${ListingCategoriesViewModel.categories[index]}',
                ),
                label: Text(ListingCategoriesViewModel.categories[index]),
                selected: viewModel.selectedCategory == index,
                showCheckmark: false,
                onSelected: (_) => viewModel.selectCategory(index),
                selectedColor: const Color(0xFFD4E7F9),
                backgroundColor: Colors.white.withValues(alpha: 0.75),
                side: BorderSide(
                  color: viewModel.selectedCategory == index
                      ? const Color(0xFF9BC6EB)
                      : const Color(0xFFD3E1EE),
                ),
                labelStyle: TextStyle(
                  color: viewModel.selectedCategory == index
                      ? _listingsBlue
                      : _listingsMuted,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildAvailabilityFilters(ListingCategoriesViewModel viewModel) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 4),
      child: Row(
        children: [
          FilterChip(
            visualDensity: VisualDensity.compact,
            key: const Key('listing-open-only-filter'),
            selected: viewModel.openOnly,
            onSelected: viewModel.setOpenOnly,
            showCheckmark: false,
            avatar: Icon(
              Icons.circle,
              size: 9,
              color: viewModel.openOnly
                  ? Colors.white
                  : const Color(0xFF17A477),
            ),
            label: const Text('Sedang buka'),
            selectedColor: _listingsBlue,
            backgroundColor: Colors.white.withValues(alpha: 0.75),
            side: BorderSide(
              color: viewModel.openOnly
                  ? _listingsBlue
                  : const Color(0xFFD3E1EE),
            ),
            labelStyle: TextStyle(
              color: viewModel.openOnly ? Colors.white : _listingsMuted,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(11),
            ),
          ),
          const Spacer(),
          if (viewModel.hasActiveFilters)
            TextButton.icon(
              key: const Key('listing-clear-filters'),
              onPressed: () {
                _searchController.clear();
                viewModel.clearFilters();
              },
              icon: const Icon(Icons.filter_alt_off_rounded, size: 16),
              label: const Text('Reset'),
              style: TextButton.styleFrom(
                foregroundColor: _listingsBlue,
                visualDensity: VisualDensity.compact,
                textStyle: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildSortChips() {
    return SizedBox(
      height: 32,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        scrollDirection: Axis.horizontal,
        itemCount: LapakSort.values.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final sort = LapakSort.values[index];
          final selected = sort == _sort;
          return PressableScale(
            child: ChoiceChip(
              key: ValueKey('listing-sort-${sort.name}'),
              label: Text(sort.label),
              selected: selected,
              showCheckmark: false,
              onSelected: (_) => setState(() => _sort = sort),
              selectedColor: _listingsBlue,
              backgroundColor: Colors.white.withValues(alpha: 0.75),
              side: BorderSide(
                color: selected ? _listingsBlue : const Color(0xFFD3E1EE),
              ),
              labelStyle: TextStyle(
                color: selected ? Colors.white : _listingsMuted,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildEmptyState(ListingCategoriesViewModel viewModel) {
    final hasSearch = viewModel.searchQuery.isNotEmpty;
    final title = hasSearch ? 'Lapak tidak ditemukan' : 'Belum ada lapak';
    final description = hasSearch
        ? 'Coba kata kunci lain atau ubah filter yang dipilih.'
        : viewModel.openOnly
        ? 'Tidak ada lapak yang sedang buka pada pilihan ini.'
        : viewModel.selectedCategory == 0
        ? 'Lapak warga akan muncul di sini saat tersedia.'
        : 'Belum ada lapak kategori '
              '${ListingCategoriesViewModel.categories[viewModel.selectedCategory]}.';

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 76,
              height: 76,
              decoration: const BoxDecoration(
                color: Color(0xFFDCEBFA),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.search_off_rounded,
                color: _listingsBlue,
                size: 40,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: const TextStyle(
                color: _listingsInk,
                fontSize: 16,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              description,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: _listingsMuted,
                fontSize: 12,
                height: 1.4,
              ),
            ),
            if (viewModel.hasActiveFilters ||
                _sort != LapakSort.rekomendasi) ...[
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: () {
                  _searchController.clear();
                  viewModel.clearFilters();
                  setState(() => _sort = LapakSort.rekomendasi);
                },
                icon: const Icon(Icons.filter_alt_off_rounded, size: 18),
                label: const Text('Reset filter'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
