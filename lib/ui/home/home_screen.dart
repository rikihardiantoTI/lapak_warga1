import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../domain/models/community_task.dart';
import '../../domain/models/lapak_item.dart';
import '../../widgets/lapak_card.dart';
import 'home_view_model.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.onOpenCategories,
    required this.onOpenChecklist,
    required this.onOpenInformation,
    required this.onOpenDetail,
    required this.onOpenSearch,
    required this.onOpenFavorites,
    required this.onOpenNotifications,
    required this.onCreateListing,
    required this.onOpenMyListings,
  });

  final VoidCallback onOpenCategories;
  final VoidCallback onOpenChecklist;
  final VoidCallback onOpenInformation;
  final ValueChanged<LapakItem> onOpenDetail;
  final VoidCallback onOpenSearch;
  final VoidCallback onOpenFavorites;
  final VoidCallback onOpenNotifications;
  final VoidCallback onCreateListing;
  final VoidCallback onOpenMyListings;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: context.read<HomeViewModel>(),
      builder: (context, _) {
        final viewModel = context.read<HomeViewModel>();
        if (viewModel.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }
        if (viewModel.error != null && viewModel.listings.isEmpty) {
          return _HomeError(
            message: viewModel.error.toString(),
            onRetry: viewModel.load,
          );
        }

        return CustomScrollView(
          slivers: [
            SliverToBoxAdapter(child: _header(context)),
            SliverToBoxAdapter(
              child: _sectionHeader(
                title: 'Lapak warga di sekitar',
                action: 'Lihat kategori',
                onAction: onOpenCategories,
              ),
            ),
            if (viewModel.listings.isEmpty)
              const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: Text('Belum ada lapak untuk ditampilkan.'),
                ),
              )
            else
              SliverList.builder(
                itemCount: viewModel.listings.take(3).length,
                itemBuilder: (context, index) {
                  final item = viewModel.listings[index];
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: LapakCard(
                      item: item,
                      onTap: () => onOpenDetail(item),
                    ),
                  );
                },
              ),
            SliverToBoxAdapter(
              child: _sectionHeader(
                title: 'Checklist hari ini',
                action: 'Lihat semua',
                onAction: onOpenChecklist,
              ),
            ),
            SliverToBoxAdapter(
              child: Consumer<HomeViewModel>(
                builder: (context, homeViewModel, _) {
                  final tasks = homeViewModel.incompleteTasks.take(3).toList();
                  if (tasks.isEmpty) {
                    return const Padding(
                      padding: EdgeInsets.fromLTRB(20, 0, 20, 24),
                      child: Text('Semua checklist sudah selesai.'),
                    );
                  }
                  return Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                    child: _TaskPreviewList(
                      tasks: tasks,
                      onChanged: homeViewModel.setTaskCompleted,
                    ),
                  );
                },
              ),
            ),
            SliverToBoxAdapter(child: _communityInfoCard(context)),
            const SliverToBoxAdapter(child: SizedBox(height: 28)),
          ],
        );
      },
    );
  }

  Widget _header(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Lapak Warga',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text('Belanja dekat, kenal tetangga.'),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Cari lapak',
                onPressed: onOpenSearch,
                icon: const Icon(Icons.search_rounded),
              ),
              IconButton(
                tooltip: 'Lapak tersimpan',
                onPressed: onOpenFavorites,
                icon: const Icon(Icons.favorite_border_rounded),
              ),
              IconButton(
                tooltip: 'Notifikasi',
                onPressed: onOpenNotifications,
                icon: const Icon(Icons.notifications_none_rounded),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFE8F4F0),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Row(
              children: [
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Punya usaha di lingkungan?',
                        style: TextStyle(fontWeight: FontWeight.w800),
                      ),
                      SizedBox(height: 4),
                      Text('Kenalkan produk atau jasamu ke tetangga.'),
                    ],
                  ),
                ),
                IconButton.filled(
                  tooltip: 'Buka lapak',
                  onPressed: onCreateListing,
                  icon: const Icon(Icons.add_business_outlined),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: onOpenMyListings,
              icon: const Icon(Icons.storefront_outlined),
              label: const Text('Lapak saya'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionHeader({
    required String title,
    required String action,
    required VoidCallback onAction,
  }) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 12, 8),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
            ),
          ),
          TextButton(onPressed: onAction, child: Text(action)),
        ],
      ),
    );
  }

  Widget _communityInfoCard(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
      child: Card(
        color: const Color(0xFF0F766E),
        child: ListTile(
          leading: const Icon(
            Icons.campaign_outlined,
            color: Colors.white,
            size: 28,
          ),
          title: const Text(
            'Info warga',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
          ),
          subtitle: const Text(
            'Lihat kabar lingkungan dan layanan warga.',
            style: TextStyle(color: Colors.white70),
          ),
          trailing: const Icon(Icons.chevron_right, color: Colors.white),
          onTap: onOpenInformation,
        ),
      ),
    );
  }
}

class _TaskPreviewList extends StatelessWidget {
  const _TaskPreviewList({required this.tasks, required this.onChanged});

  final List<CommunityTask> tasks;
  final Future<void> Function(CommunityTask, bool) onChanged;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Column(
        children: [
          for (var index = 0; index < tasks.length; index++) ...[
            CheckboxListTile(
              value: tasks[index].isCompleted,
              title: Text(tasks[index].title),
              subtitle: Text(tasks[index].description),
              controlAffinity: ListTileControlAffinity.leading,
              onChanged: (value) {
                if (value != null) onChanged(tasks[index], value);
              },
            ),
            if (index != tasks.length - 1) const Divider(height: 1),
          ],
        ],
      ),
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
