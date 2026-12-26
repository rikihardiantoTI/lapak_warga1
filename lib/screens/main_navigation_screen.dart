import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/order_history_repository.dart';
import '../data/profile_repository.dart';
import '../models/lapak_model.dart';
import '../viewmodels/main_navigation_view_model.dart';
import 'about_app_screen.dart';
import 'chat_list_screen.dart';
import 'community_requests_screen.dart';
import 'community_guidelines_screen.dart';
import 'detail_lapak_screen.dart';
import 'edit_listing_screen.dart';
import 'favorite_listings_screen.dart';
import 'help_center_screen.dart';
import 'lapak_form_screen.dart';
import 'marketplace_screen.dart';
import 'my_listings_screen.dart';
import 'notifications_screen.dart';
import 'order_history_screen.dart';
import 'profile_screen.dart';
import 'search_listings_screen.dart';

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  late final MainNavigationViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = context.read<MainNavigationViewModel>();
  }

  void _retryLoading() {
    unawaited(_viewModel.loadLapak());
  }

  void _openDetail(LapakItem item) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => DetailLapakScreen(item: item)),
    );
  }

  void _openNotifications(List<LapakItem> items) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) =>
            NotificationsScreen(items: items, onOpenDetail: _openDetail),
      ),
    );
  }

  void _openSearch(List<LapakItem> items) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) =>
            SearchListingsScreen(items: items, onOpenDetail: _openDetail),
      ),
    );
  }

  void _openFavorites(List<LapakItem> items) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) =>
            FavoriteListingsScreen(items: items, onOpenDetail: _openDetail),
      ),
    );
  }

  void _openCommunityRequests() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const CommunityRequestsScreen()),
    );
  }

  void _openMyListings(List<LapakItem> items) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => MyListingsScreen(
          onCreate: _openCreateListing,
          onEdit: _editListing,
          onDelete: _deleteListing,
          onOpenDetail: _openDetail,
          onToggleStatus: _setManagedListingAvailability,
        ),
      ),
    );
  }

  void _openInformationPage(Widget page) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));
  }

  Future<void> _editListing(LapakItem item) async {
    final updatedItem = await Navigator.of(context).push<LapakItem>(
      MaterialPageRoute(builder: (_) => EditListingScreen(item: item)),
    );
    if (updatedItem == null || !mounted) return;

    await _viewModel.updateLapak(updatedItem);
    if (!mounted) return;
    _showMessage(
      _viewModel.saveError == null
          ? 'Perubahan lapak berhasil disimpan.'
          : 'Perubahan lapak gagal disimpan: ${_viewModel.saveError}',
    );
  }

  Future<void> _deleteListing(LapakItem item) async {
    await _viewModel.deleteLapak(item.id);
    if (!mounted) return;
    _showMessage(
      _viewModel.saveError == null
          ? 'Lapak berhasil dihapus dari perangkat ini.'
          : 'Lapak gagal dihapus: ${_viewModel.saveError}',
    );
  }

  Future<bool> _setManagedListingAvailability(
    LapakItem listing,
    bool isOpen,
  ) async {
    await _viewModel.updateLapak(listing.copyWith(isBuka: isOpen));
    if (!mounted) return _viewModel.saveError == null;
    final error = _viewModel.saveError;
    _showMessage(
      error == null
          ? isOpen
                ? 'Lapak "${listing.judul}" sekarang buka.'
                : 'Lapak "${listing.judul}" sekarang tutup.'
          : 'Status lapak gagal diperbarui: $error',
    );
    return error == null;
  }

  Future<void> _openCreateListing() async {
    final item = await Navigator.of(context).push<LapakItem>(
      MaterialPageRoute(builder: (_) => const LapakFormScreen()),
    );
    if (item == null || !mounted) return;

    await _viewModel.addLapak(item);
    if (!mounted) return;

    final error = _viewModel.saveError;
    _showMessage(
      error == null
          ? 'Lapak berhasil ditambahkan di perangkat ini.'
          : 'Lapak gagal ditambahkan: $error',
    );
  }

  Future<bool> _setLapakAvailability(bool isOpen) async {
    final ownedListings = _viewModel.items
        .where((item) => item.pemilik == MyListingsScreen.currentOwner)
        .toList();
    if (ownedListings.isEmpty) return false;

    for (final listing in ownedListings) {
      await _viewModel.updateLapak(listing.copyWith(isBuka: isOpen));
      if (_viewModel.saveError != null) {
        if (mounted) {
          _showMessage(
            'Status lapak gagal diperbarui: ${_viewModel.saveError}',
          );
        }
        return false;
      }
    }

    if (mounted) {
      _showMessage(
        isOpen
            ? 'Semua lapak Anda sekarang buka.'
            : 'Semua lapak Anda sekarang tutup.',
      );
    }
    return true;
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Widget _buildLoading() {
    return const Scaffold(
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 16),
              Text('Memuat lapak warga...'),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildError(Object error) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.cloud_off_rounded, size: 44),
                const SizedBox(height: 12),
                const Text(
                  'Lapak gagal dimuat',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                Text(error.toString(), textAlign: TextAlign.center),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: _retryLoading,
                  icon: const Icon(Icons.refresh_rounded),
                  label: const Text('Coba lagi'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavigation(List<LapakItem> items) {
    final pages = [
      MarketplaceScreen(
        items: items,
        title: 'Beranda',
        showWelcome: true,
        onOpenDetail: _openDetail,
        onOpenNotifications: () => _openNotifications(items),
        onOpenSearch: () => _openSearch(items),
        onOpenFavorites: () => _openFavorites(items),
        onOpenCommunityRequests: _openCommunityRequests,
      ),
      MarketplaceScreen(
        items: items.where((item) => item.kategori == 'Jasa Tukang').toList(),
        title: 'Layanan warga',
        initialCategory: 'Semua',
        onOpenDetail: _openDetail,
      ),
      ChatListScreen(items: items, onOpenLapak: _openDetail),
      ProfileScreen(
        listingCount: items
            .where((item) => item.pemilik == MyListingsScreen.currentOwner)
            .length,
        openListingCount: items
            .where(
              (item) =>
                  item.pemilik == MyListingsScreen.currentOwner && item.isBuka,
            )
            .length,
        onCreateListing: _openCreateListing,
        onOpenMyListings: () => _openMyListings(items),
        onOpenFavorites: () => _openFavorites(items),
        onOpenNotifications: () => _openNotifications(items),
        onOpenOrderHistory: () => _openInformationPage(
          OrderHistoryScreen(
            repository: context.read<OrderHistoryRepository>(),
          ),
        ),
        onAvailabilityChanged: _setLapakAvailability,
        profileRepository: context.read<ProfileRepository>(),
        onOpenHelp: () => _openInformationPage(const HelpCenterScreen()),
        onOpenGuidelines: () =>
            _openInformationPage(const CommunityGuidelinesScreen()),
        onOpenAbout: () => _openInformationPage(const AboutAppScreen()),
      ),
    ];

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: IndexedStack(
          index: _viewModel.selectedIndex,
          children: [
            for (var i = 0; i < pages.length; i++)
              AnimatedOpacity(
                opacity: i == _viewModel.selectedIndex ? 1 : 0,
                duration: const Duration(milliseconds: 320),
                curve: Curves.easeOutCubic,
                child: AnimatedSlide(
                  offset: i == _viewModel.selectedIndex
                      ? Offset.zero
                      : const Offset(0.03, 0.015),
                  duration: const Duration(milliseconds: 320),
                  curve: Curves.easeOutCubic,
                  child: pages[i],
                ),
              ),
          ],
        ),
      ),
      floatingActionButton: _viewModel.selectedIndex < 2
          ? FloatingActionButton.extended(
              onPressed: _viewModel.isSavingListing ? null : _openCreateListing,
              icon: _viewModel.isSavingListing
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.add_rounded),
              label: Text(
                _viewModel.isSavingListing ? 'Menyimpan...' : 'Buka lapak',
              ),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _viewModel.selectedIndex,
        onDestinationSelected: _viewModel.selectTab,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.storefront_outlined),
            selectedIcon: Icon(Icons.storefront_rounded),
            label: 'Beranda',
          ),
          NavigationDestination(
            icon: Icon(Icons.grid_view_outlined),
            selectedIcon: Icon(Icons.grid_view_rounded),
            label: 'Layanan',
          ),
          NavigationDestination(
            icon: Icon(Icons.chat_bubble_outline_rounded),
            selectedIcon: Icon(Icons.chat_bubble_rounded),
            label: 'Pesan',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(Icons.person_rounded),
            label: 'Profil',
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _viewModel,
      builder: (context, _) {
        if (_viewModel.isLoading) return _buildLoading();
        final error = _viewModel.loadError;
        if (error != null) return _buildError(error);
        return _buildNavigation(_viewModel.items);
      },
    );
  }
}
