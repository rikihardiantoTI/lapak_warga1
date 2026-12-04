import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/repositories/community_task_repository.dart';
import '../../domain/models/lapak_item.dart';
import '../../screens/about_app_screen.dart';
import '../../screens/community_guidelines_screen.dart';
import '../../screens/detail_lapak_screen.dart';
import '../../screens/edit_listing_screen.dart';
import '../../screens/favorite_listings_screen.dart';
import '../../screens/help_center_screen.dart';
import '../../screens/lapak_form_screen.dart';
import '../../screens/my_listings_screen.dart';
import '../../screens/notifications_screen.dart';
import '../../screens/profile_screen.dart';
import '../../screens/search_listings_screen.dart';
import '../../viewmodels/main_navigation_view_model.dart';
import '../checklist/checklist_screen.dart';
import '../community_info/community_info_screen.dart';
import '../home/home_screen.dart';
import '../home/home_view_model.dart';
import '../listings/listing_categories_screen.dart';
import '../listings/listing_categories_view_model.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _selectedIndex = 0;

  void _openDetail(LapakItem item) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => DetailLapakScreen(item: item)),
    );
  }

  Future<void> _openNewListing() async {
    final navigator = Navigator.of(context);
    final dataViewModel = context.read<MainNavigationViewModel>();
    final homeViewModel = context.read<HomeViewModel>();
    final categoriesViewModel = context.read<ListingCategoriesViewModel>();
    final item = await navigator.push<LapakItem>(
      MaterialPageRoute(builder: (_) => const LapakFormScreen()),
    );
    if (item == null || !mounted) return;
    await dataViewModel.addLapak(item);
    if (!mounted) return;
    if (dataViewModel.saveError == null) {
      await homeViewModel.load();
      await categoriesViewModel.load();
    }
    if (!mounted) return;
    _showMessage(
      dataViewModel.saveError == null
          ? 'Lapak berhasil ditambahkan di perangkat ini.'
          : 'Lapak gagal ditambahkan: ${dataViewModel.saveError}',
    );
  }

  Future<void> _editListing(LapakItem item) async {
    final navigator = Navigator.of(context);
    final dataViewModel = context.read<MainNavigationViewModel>();
    final homeViewModel = context.read<HomeViewModel>();
    final categoriesViewModel = context.read<ListingCategoriesViewModel>();
    final updated = await navigator.push<LapakItem>(
      MaterialPageRoute(builder: (_) => EditListingScreen(item: item)),
    );
    if (updated == null || !mounted) return;
    await dataViewModel.updateLapak(updated);
    if (dataViewModel.saveError == null) {
      await homeViewModel.load();
      await categoriesViewModel.load();
    }
    if (!mounted) return;
    _showMessage(
      dataViewModel.saveError == null
          ? 'Lapak berhasil diperbarui.'
          : 'Lapak gagal diperbarui: ${dataViewModel.saveError}',
    );
  }

  Future<void> _deleteListing(LapakItem item) async {
    final dataViewModel = context.read<MainNavigationViewModel>();
    final homeViewModel = context.read<HomeViewModel>();
    final categoriesViewModel = context.read<ListingCategoriesViewModel>();
    await dataViewModel.deleteLapak(item.id);
    if (dataViewModel.saveError == null) {
      await homeViewModel.load();
      await categoriesViewModel.load();
    }
    if (!mounted) return;
    _showMessage(
      dataViewModel.saveError == null
          ? 'Lapak berhasil dihapus dari perangkat ini.'
          : 'Lapak gagal dihapus: ${dataViewModel.saveError}',
    );
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  void _openSearch() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => SearchListingsScreen(
          items: context.read<HomeViewModel>().listings,
          onOpenDetail: _openDetail,
        ),
      ),
    );
  }

  void _openFavorites() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => FavoriteListingsScreen(
          items: context.read<HomeViewModel>().listings,
          onOpenDetail: _openDetail,
        ),
      ),
    );
  }

  void _openNotifications() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => NotificationsScreen(
          items: context.read<HomeViewModel>().listings,
          onOpenDetail: _openDetail,
        ),
      ),
    );
  }

  void _openMyListings() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => MyListingsScreen(
          onCreate: _openNewListing,
          onEdit: _editListing,
          onDelete: _deleteListing,
          onOpenDetail: _openDetail,
        ),
      ),
    );
  }

  void _openProfile() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => Scaffold(
          appBar: AppBar(title: const Text('Profil')),
          body: ProfileScreen(
            onCreateListing: _openNewListing,
            onOpenMyListings: _openMyListings,
            onOpenFavorites: _openFavorites,
            onOpenHelp: () => _openPage(const HelpCenterScreen()),
            onOpenGuidelines: () =>
                _openPage(const CommunityGuidelinesScreen()),
            onOpenAbout: () => _openPage(const AboutAppScreen()),
          ),
        ),
      ),
    );
  }

  void _openPage(Widget page) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomeScreen(
        onOpenCategories: () => setState(() => _selectedIndex = 1),
        onOpenChecklist: () => setState(() => _selectedIndex = 2),
        onOpenInformation: () => setState(() => _selectedIndex = 3),
        onOpenDetail: _openDetail,
        onOpenSearch: _openSearch,
        onOpenFavorites: _openFavorites,
        onOpenNotifications: _openNotifications,
        onCreateListing: _openNewListing,
        onOpenMyListings: _openMyListings,
      ),
      ListingCategoriesScreen(onOpenDetail: _openDetail),
      const ChecklistScreen(),
      const CommunityInfoScreen(),
    ];

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: IndexedStack(index: _selectedIndex, children: pages),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) =>
            setState(() => _selectedIndex = index),
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Beranda',
          ),
          const NavigationDestination(
            icon: Icon(Icons.storefront_outlined),
            selectedIcon: Icon(Icons.storefront_rounded),
            label: 'Kategori',
          ),
          NavigationDestination(
            icon: Consumer<CommunityTaskRepository>(
              builder: (context, repository, _) => Badge(
                isLabelVisible: repository.incompleteCount > 0,
                label: Text('${repository.incompleteCount}'),
                child: const Icon(Icons.checklist_outlined),
              ),
            ),
            selectedIcon: Consumer<CommunityTaskRepository>(
              builder: (context, repository, _) => Badge(
                isLabelVisible: repository.incompleteCount > 0,
                label: Text('${repository.incompleteCount}'),
                child: const Icon(Icons.checklist_rounded),
              ),
            ),
            label: 'Checklist',
          ),
          const NavigationDestination(
            icon: Icon(Icons.campaign_outlined),
            selectedIcon: Icon(Icons.campaign_rounded),
            label: 'Info warga',
          ),
        ],
      ),
      floatingActionButton: _selectedIndex == 2
          ? null
          : FloatingActionButton(
              heroTag: 'app-shell-profile-button',
              tooltip: 'Profil',
              onPressed: _openProfile,
              child: const Icon(Icons.person_outline_rounded),
            ),
    );
  }
}
