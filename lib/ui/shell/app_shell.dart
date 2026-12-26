import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/repositories/community_task_repository.dart';
import '../../data/order_history_repository.dart';
import '../../data/profile_repository.dart';
import '../../domain/models/lapak_item.dart';
import '../../screens/about_app_screen.dart';
import '../../screens/chat_list_screen.dart';
import '../../screens/community_guidelines_screen.dart';
import '../../screens/detail_lapak_screen.dart';
import '../../screens/edit_listing_screen.dart';
import '../../screens/favorite_listings_screen.dart';
import '../../screens/help_center_screen.dart';
import '../../screens/lapak_form_screen.dart';
import '../../screens/my_listings_screen.dart';
import '../../screens/notifications_screen.dart';
import '../../screens/order_history_screen.dart';
import '../../screens/profile_screen.dart';
import '../../screens/search_listings_screen.dart';
import '../../viewmodels/main_navigation_view_model.dart';
import '../../widgets/pulse_scale.dart';
import '../home/home_screen.dart';
import '../home/home_view_model.dart';
import '../listings/listing_categories_screen.dart';
import '../listings/listing_categories_view_model.dart';
import '../tasks/tasks_screen.dart';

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

  void _openOrderHistory() {
    _openPage(
      OrderHistoryScreen(repository: context.read<OrderHistoryRepository>()),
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
          onToggleStatus: _setManagedListingAvailability,
        ),
      ),
    );
  }

  Future<bool> _setManagedListingAvailability(
    LapakItem listing,
    bool isOpen,
  ) async {
    final dataViewModel = context.read<MainNavigationViewModel>();
    final homeViewModel = context.read<HomeViewModel>();
    final categoriesViewModel = context.read<ListingCategoriesViewModel>();

    await homeViewModel.updateLapak(listing.copyWith(isBuka: isOpen));
    if (homeViewModel.error != null) {
      final updateError = homeViewModel.error;
      await homeViewModel.load();
      await categoriesViewModel.load();
      await dataViewModel.loadLapak();
      if (mounted) {
        _showMessage('Status lapak gagal diperbarui: $updateError');
      }
      return false;
    }

    await dataViewModel.loadLapak();
    await categoriesViewModel.load();
    if (mounted) {
      _showMessage(
        isOpen
            ? 'Lapak "${listing.judul}" sekarang buka.'
            : 'Lapak "${listing.judul}" sekarang tutup.',
      );
    }
    return true;
  }

  Future<bool> _setLapakAvailability(bool isOpen) async {
    final dataViewModel = context.read<MainNavigationViewModel>();
    final homeViewModel = context.read<HomeViewModel>();
    final categoriesViewModel = context.read<ListingCategoriesViewModel>();
    final ownedListings = homeViewModel.listings
        .where((item) => item.pemilik == MyListingsScreen.currentOwner)
        .toList();
    if (ownedListings.isEmpty) {
      if (mounted) _showMessage('Anda belum memiliki lapak untuk diperbarui.');
      return false;
    }

    for (final listing in ownedListings) {
      await homeViewModel.updateLapak(listing.copyWith(isBuka: isOpen));
      if (homeViewModel.error != null) {
        final updateError = homeViewModel.error;
        await homeViewModel.load();
        await categoriesViewModel.load();
        await dataViewModel.loadLapak();
        if (mounted) {
          _showMessage('Status lapak gagal diperbarui: $updateError');
        }
        return false;
      }
    }

    await dataViewModel.loadLapak();
    await categoriesViewModel.load();
    if (mounted) {
      _showMessage(
        isOpen
            ? 'Semua lapak Anda sekarang buka.'
            : 'Semua lapak Anda sekarang tutup.',
      );
    }
    return true;
  }

  void _openPage(Widget page) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomeScreen(
        onOpenCategories: () => setState(() => _selectedIndex = 1),
        onOpenDetail: _openDetail,
        onOpenSearch: _openSearch,
        onOpenFavorites: _openFavorites,
        onOpenNotifications: _openNotifications,
        onCreateListing: _openNewListing,
      ),
      ListingCategoriesScreen(onOpenDetail: _openDetail),
      Consumer<HomeViewModel>(
        builder: (context, homeViewModel, _) => ChatListScreen(
          items: homeViewModel.listings,
          onOpenLapak: _openDetail,
        ),
      ),
      const TasksScreen(),
      Consumer<HomeViewModel>(
        builder: (context, homeViewModel, _) {
          final ownedListings = homeViewModel.listings
              .where((item) => item.pemilik == MyListingsScreen.currentOwner)
              .toList();
          return ProfileScreen(
            listingCount: ownedListings.length,
            openListingCount: ownedListings.where((item) => item.isBuka).length,
            onCreateListing: _openNewListing,
            onOpenMyListings: _openMyListings,
            onOpenFavorites: _openFavorites,
            onOpenNotifications: _openNotifications,
            onOpenOrderHistory: _openOrderHistory,
            onAvailabilityChanged: _setLapakAvailability,
            profileRepository: context.read<ProfileRepository>(),
            onOpenHelp: () => _openPage(const HelpCenterScreen()),
            onOpenGuidelines: () =>
                _openPage(const CommunityGuidelinesScreen()),
            onOpenAbout: () => _openPage(const AboutAppScreen()),
          );
        },
      ),
    ];

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: SizedBox.expand(
          child: IndexedStack(
            index: _selectedIndex,
            children: [
              for (var i = 0; i < pages.length; i++)
                _AnimatedTabPage(
                  isActive: i == _selectedIndex,
                  child: i == 0
                      ? pages[i]
                      : Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 448),
                            child: SizedBox.expand(child: pages[i]),
                          ),
                        ),
                ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: DecoratedBox(
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: Color(0xFFB2CEE8))),
        ),
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: 80,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 448),
                child: NavigationBarTheme(
                  data: NavigationBarThemeData(
                    backgroundColor: Colors.white,
                    indicatorColor: Color(0xFFDFEEFA),
                    iconTheme: WidgetStateProperty.resolveWith(
                      (states) => IconThemeData(
                        color: states.contains(WidgetState.selected)
                            ? const Color(0xFF005FA3)
                            : const Color(0xFF2C4263),
                      ),
                    ),
                    labelTextStyle: WidgetStateProperty.resolveWith(
                      (states) => TextStyle(
                        color: states.contains(WidgetState.selected)
                            ? const Color(0xFF005FA3)
                            : const Color(0xFF2C4263),
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    elevation: 0,
                    surfaceTintColor: Colors.white,
                  ),
                  child: NavigationBar(
                    selectedIndex: _selectedIndex,
                    onDestinationSelected: (index) =>
                        setState(() => _selectedIndex = index),
                    destinations: [
                      const NavigationDestination(
                        key: ValueKey('navigation-home'),
                        icon: Icon(Icons.home_outlined),
                        selectedIcon: Icon(Icons.home_rounded),
                        label: 'Beranda',
                      ),
                      const NavigationDestination(
                        key: ValueKey('navigation-listings'),
                        icon: Icon(Icons.storefront_outlined),
                        selectedIcon: Icon(Icons.storefront_rounded),
                        label: 'Lapak',
                      ),
                      const NavigationDestination(
                        key: ValueKey('navigation-messages'),
                        icon: Icon(Icons.chat_bubble_outline_rounded),
                        selectedIcon: Icon(Icons.chat_bubble_rounded),
                        label: 'Pesan',
                      ),
                      NavigationDestination(
                        key: const ValueKey('navigation-tasks'),
                        icon: Consumer<CommunityTaskRepository>(
                          builder: (context, repository, _) => PulseScale(
                            child: Badge(
                              isLabelVisible: repository.incompleteCount > 0,
                              label: Text('${repository.incompleteCount}'),
                              child: const Icon(Icons.checklist_outlined),
                            ),
                          ),
                        ),
                        selectedIcon: Consumer<CommunityTaskRepository>(
                          builder: (context, repository, _) => PulseScale(
                            child: Badge(
                              isLabelVisible: repository.incompleteCount > 0,
                              label: Text('${repository.incompleteCount}'),
                              child: const Icon(Icons.checklist_rounded),
                            ),
                          ),
                        ),
                        label: 'Tugas',
                      ),
                      const NavigationDestination(
                        key: ValueKey('navigation-profile'),
                        icon: Icon(Icons.person_outline_rounded),
                        selectedIcon: Icon(Icons.person_rounded),
                        label: 'Profil',
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Membungkus halaman tab di IndexedStack dengan fade + slide halus saat
/// menjadi aktif, tanpa membuang state halaman.
class _AnimatedTabPage extends StatelessWidget {
  const _AnimatedTabPage({required this.isActive, required this.child});

  final bool isActive;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AnimatedOpacity(
      opacity: isActive ? 1 : 0,
      duration: const Duration(milliseconds: 320),
      curve: Curves.easeOutCubic,
      child: AnimatedSlide(
        offset: isActive ? Offset.zero : const Offset(0.03, 0.015),
        duration: const Duration(milliseconds: 320),
        curve: Curves.easeOutCubic,
        child: child,
      ),
    );
  }
}
