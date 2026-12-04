import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/lapak_model.dart';
import '../viewmodels/main_navigation_view_model.dart';
import '../widgets/lapak_card.dart';

class MyListingsScreen extends StatelessWidget {
  const MyListingsScreen({
    super.key,
    required this.onCreate,
    required this.onEdit,
    required this.onDelete,
    required this.onOpenDetail,
  });

  static const currentOwner = 'Budi Santoso';

  final VoidCallback onCreate;
  final ValueChanged<LapakItem> onEdit;
  final ValueChanged<LapakItem> onDelete;
  final ValueChanged<LapakItem> onOpenDetail;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Lapak saya')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: onCreate,
        icon: const Icon(Icons.add_business_outlined),
        label: const Text('Tambah lapak'),
      ),
      body: Consumer<MainNavigationViewModel>(
        builder: (context, viewModel, _) {
          final myItems = viewModel.items
              .where((item) => item.pemilik == currentOwner)
              .toList();
          if (myItems.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.storefront_outlined,
                      size: 48,
                      color: Color(0xFF0F766E),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Anda belum memiliki lapak',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Buat lapak untuk memperkenalkan usaha kepada warga sekitar.',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    FilledButton.icon(
                      onPressed: onCreate,
                      icon: const Icon(Icons.add_rounded),
                      label: const Text('Buat lapak'),
                    ),
                  ],
                ),
              ),
            );
          }

          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 96),
            children: [
              Text(
                '${myItems.length} lapak milik $currentOwner',
                style: TextStyle(
                  color: Colors.blueGrey.shade600,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 12),
              for (final item in myItems)
                _ManagedListingCard(
                  item: item,
                  onOpen: () => onOpenDetail(item),
                  onEdit: () => onEdit(item),
                  onDelete: () => _confirmDelete(context, item),
                ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, LapakItem item) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus lapak?'),
        content: Text('“${item.judul}” akan dihapus dari perangkat ini.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (confirmed == true) onDelete(item);
  }
}

class _ManagedListingCard extends StatelessWidget {
  const _ManagedListingCard({
    required this.item,
    required this.onOpen,
    required this.onEdit,
    required this.onDelete,
  });

  final LapakItem item;
  final VoidCallback onOpen;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          LapakCard(item: item, onTap: onOpen),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 4, 12, 4),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    item.isBuka ? 'Sedang menerima pelanggan' : 'Sedang tutup',
                    style: TextStyle(
                      color: item.isBuka
                          ? const Color(0xFF0F766E)
                          : Colors.blueGrey,
                      fontSize: 12,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Edit lapak',
                  onPressed: onEdit,
                  icon: const Icon(Icons.edit_outlined),
                ),
                IconButton(
                  tooltip: 'Hapus lapak',
                  onPressed: onDelete,
                  icon: const Icon(Icons.delete_outline_rounded),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
