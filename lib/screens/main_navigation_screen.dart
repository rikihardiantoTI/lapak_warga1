import 'package:flutter/material.dart';

import '../models/lapak_model.dart';
import '../services/lapak_service.dart';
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
  int _selectedIndex = 0;
  bool _isSavingListing = false;
  late Future<List<LapakItem>> _lapakFuture;

  @override
  void initState() {
    super.initState();
    _lapakFuture = widget.service.loadLapak();
  }

  void _retryLoading() {
    setState(() => _lapakFuture = widget.service.loadLapak());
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

    setState(() => _isSavingListing = true);
    try {
      final items = await widget.service.addLapak(item);
      if (!mounted) return;
      setState(() {
        _lapakFuture = Future.value(items);
        _selectedIndex = 0;
      });
      _showMessage('Lapak berhasil ditambahkan di perangkat ini.');
    } on Exception catch (error) {
      if (mounted) _showMessage('Lapak gagal ditambahkan: $error');
    } finally {
      if (mounted) setState(() => _isSavingListing = false);
    }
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
        child: IndexedStack(index: _selectedIndex, children: pages),
      ),
      floatingActionButton: _selectedIndex < 2
          ? FloatingActionButton.extended(
              onPressed: _isSavingListing ? null : _openCreateListing,
              icon: _isSavingListing
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.add_rounded),
              label: Text(_isSavingListing ? 'Menyimpan...' : 'Buka lapak'),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) =>
            setState(() => _selectedIndex = index),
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
    return FutureBuilder<List<LapakItem>>(
      future: _lapakFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return _buildLoading();
        }
        if (snapshot.hasError) return _buildError(snapshot.error!);

        final items = snapshot.data;
        if (items == null) {
          return _buildError(
            StateError('Service selesai tanpa mengembalikan data lapak.'),
          );
        }
        return _buildNavigation(items);
      },
    );
  }
}
