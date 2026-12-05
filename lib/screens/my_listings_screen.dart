import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../models/lapak_model.dart';
import '../viewmodels/main_navigation_view_model.dart';

const _managementInk = Color(0xFF07142B);
const _managementPrimary = Color(0xFF005FA3);
const _managementSurface = Color(0xFFEDF5FC);
const _managementOutline = Color(0xFFB2CEE8);
const _managementMuted = Color(0xFF2C4263);

class MyListingsScreen extends StatelessWidget {
  const MyListingsScreen({
    super.key,
    required this.onCreate,
    required this.onEdit,
    required this.onDelete,
    required this.onOpenDetail,
    required this.onToggleStatus,
  });

  static const currentOwner = 'Budi Santoso';

  final VoidCallback onCreate;
  final ValueChanged<LapakItem> onEdit;
  final ValueChanged<LapakItem> onDelete;
  final ValueChanged<LapakItem> onOpenDetail;
  final Future<bool> Function(LapakItem, bool) onToggleStatus;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Kelola lapak',
              style: GoogleFonts.spaceGrotesk(
                fontSize: 17,
                fontWeight: FontWeight.w700,
              ),
            ),
            const Text(
              'Pengaturan usaha dan layanan Anda',
              style: TextStyle(fontSize: 11, fontWeight: FontWeight.w500),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('managed-add-listing'),
        onPressed: onCreate,
        backgroundColor: const Color(0xFFDFEEFA),
        foregroundColor: _managementPrimary,
        icon: const Icon(Icons.add_business_rounded),
        label: const Text('Tambah lapak'),
      ),
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [_managementSurface, Color(0xFFDFEEFA), Color(0xFFCFE5F7)],
            stops: [0, 0.55, 1],
          ),
        ),
        child: Consumer<MainNavigationViewModel>(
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
                      Container(
                        width: 58,
                        height: 58,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          border: Border.all(color: _managementOutline),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.storefront_rounded,
                          size: 30,
                          color: _managementPrimary,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        'Anda belum memiliki lapak',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.spaceGrotesk(
                          color: _managementInk,
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Buat lapak untuk mulai mengatur informasi, harga, dan status usaha.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: _managementMuted,
                          fontSize: 12,
                          height: 1.4,
                        ),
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

            final openCount = myItems.where((item) => item.isBuka).length;
            return ListView(
              key: const Key('managed-listings-list'),
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 100),
              children: [
                _ManagementOverview(
                  listingCount: myItems.length,
                  openCount: openCount,
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Pengaturan per lapak',
                        style: GoogleFonts.spaceGrotesk(
                          color: _managementInk,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    Text(
                      '${myItems.length} lapak',
                      style: const TextStyle(
                        color: _managementMuted,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                for (final item in myItems)
                  _ManagedListingCard(
                    key: ValueKey('managed-listing-${item.id}'),
                    item: item,
                    onOpen: () => onOpenDetail(item),
                    onEdit: () => onEdit(item),
                    onDelete: () => _confirmDelete(context, item),
                    onToggleStatus: (isOpen) => onToggleStatus(item, isOpen),
                  ),
              ],
            );
          },
        ),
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

class _ManagementOverview extends StatelessWidget {
  const _ManagementOverview({
    required this.listingCount,
    required this.openCount,
  });

  final int listingCount;
  final int openCount;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Colors.white, Color(0xFFDFEEFA), Color(0xFFA8D5FA)],
        ),
        border: Border.all(color: _managementInk, width: 1.5),
        borderRadius: BorderRadius.circular(13),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1207142B),
            blurRadius: 9,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Atur usaha Anda',
            style: GoogleFonts.spaceGrotesk(
              color: _managementInk,
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Ubah status, informasi, kontak, dan daftar harga dari satu tempat.',
            style: TextStyle(
              color: _managementMuted,
              fontSize: 12,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 13),
          Row(
            children: [
              Expanded(
                child: _ManagementStat(
                  label: 'Total lapak',
                  value: listingCount,
                  icon: Icons.storefront_rounded,
                  color: _managementPrimary,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _ManagementStat(
                  label: 'Sedang buka',
                  value: openCount,
                  icon: Icons.check_circle_rounded,
                  color: const Color(0xFF047857),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _ManagementStat(
                  label: 'Sedang tutup',
                  value: listingCount - openCount,
                  icon: Icons.pause_circle_rounded,
                  color: _managementMuted,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ManagementStat extends StatelessWidget {
  const _ManagementStat({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  final String label;
  final int value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.9),
        border: Border.all(color: _managementOutline),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 17),
          const SizedBox(height: 3),
          Text(
            '$value',
            style: GoogleFonts.spaceGrotesk(
              color: color,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: const TextStyle(color: _managementMuted, fontSize: 9),
          ),
        ],
      ),
    );
  }
}

class _ManagedListingCard extends StatefulWidget {
  const _ManagedListingCard({
    super.key,
    required this.item,
    required this.onOpen,
    required this.onEdit,
    required this.onDelete,
    required this.onToggleStatus,
  });

  final LapakItem item;
  final VoidCallback onOpen;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final Future<bool> Function(bool) onToggleStatus;

  @override
  State<_ManagedListingCard> createState() => _ManagedListingCardState();
}

class _ManagedListingCardState extends State<_ManagedListingCard> {
  bool _isUpdatingStatus = false;

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    return Container(
      key: ValueKey('listing-settings-card-${item.id}'),
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: _managementOutline),
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0C07142B),
            blurRadius: 7,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: [
          InkWell(
            onTap: widget.onOpen,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(13, 13, 8, 12),
              child: Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: _managementSurface,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      Icons.storefront_rounded,
                      color: _managementPrimary,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 11),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.judul,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.spaceGrotesk(
                            color: _managementInk,
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          item.kategori,
                          style: const TextStyle(
                            color: _managementMuted,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.chevron_right_rounded,
                    color: _managementMuted,
                  ),
                ],
              ),
            ),
          ),
          const Divider(height: 1, color: _managementOutline),
          Padding(
            padding: const EdgeInsets.fromLTRB(13, 9, 8, 9),
            child: Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: item.isBuka
                        ? const Color(0xFFE5F5EF)
                        : _managementSurface,
                    borderRadius: BorderRadius.circular(7),
                  ),
                  child: Icon(
                    item.isBuka
                        ? Icons.storefront_rounded
                        : Icons.storefront_outlined,
                    color: item.isBuka
                        ? const Color(0xFF047857)
                        : _managementMuted,
                    size: 18,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _isUpdatingStatus
                            ? 'Memperbarui status...'
                            : 'Status lapak',
                        style: const TextStyle(
                          color: _managementInk,
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        item.isBuka
                            ? 'Lapak tampil buka dan menerima pelanggan'
                            : 'Lapak ditandai tutup sementara',
                        style: const TextStyle(
                          color: _managementMuted,
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                ),
                Switch(
                  key: ValueKey('listing-status-${item.id}'),
                  value: item.isBuka,
                  onChanged: _isUpdatingStatus ? null : _updateStatus,
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: _managementOutline),
          Padding(
            padding: const EdgeInsets.fromLTRB(10, 8, 8, 8),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    key: ValueKey('configure-listing-${item.id}'),
                    onPressed: widget.onEdit,
                    icon: const Icon(Icons.tune_rounded, size: 17),
                    label: const Text('Atur informasi & harga'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: _managementPrimary,
                      side: const BorderSide(color: _managementOutline),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 10,
                      ),
                      textStyle: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(7),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 3),
                IconButton(
                  tooltip: 'Hapus lapak',
                  onPressed: widget.onDelete,
                  icon: const Icon(Icons.delete_outline_rounded),
                  style: IconButton.styleFrom(
                    foregroundColor: const Color(0xFFB42318),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _updateStatus(bool isOpen) async {
    setState(() => _isUpdatingStatus = true);
    try {
      await widget.onToggleStatus(isOpen);
    } finally {
      if (mounted) setState(() => _isUpdatingStatus = false);
    }
  }
}
