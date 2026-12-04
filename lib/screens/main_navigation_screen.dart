import 'dart:async';

import 'package:flutter/material.dart';

import '../models/lapak_model.dart';
import '../services/lapak_service.dart';
import '../viewmodels/main_navigation_view_model.dart';
import 'chat_list_screen.dart';
import 'detail_lapak_screen.dart';
import 'lapak_form_screen.dart';
import 'marketplace_screen.dart';
import 'notifications_screen.dart';
import 'profile_screen.dart';

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key, required this.service});

  final LapakService service;

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  late final MainNavigationViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = MainNavigationViewModel(service: widget.service);
    unawaited(_viewModel.loadLapak());
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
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
      ),
      MarketplaceScreen(
        items: items.where((item) => item.kategori == 'Jasa Tukang').toList(),
        title: 'Layanan warga',
        initialCategory: 'Semua',
        onOpenDetail: _openDetail,
      ),
      ChatListScreen(items: items, onOpenLapak: _openDetail),
      ProfileScreen(onCreateListing: _openCreateListing),
    ];

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: IndexedStack(index: _viewModel.selectedIndex, children: pages),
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
