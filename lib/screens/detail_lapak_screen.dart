import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data/order_history_repository.dart';
import '../data/profile_repository.dart';
import '../models/lapak_model.dart';
import '../viewmodels/favorite_listings_view_model.dart';
import 'order_history_screen.dart';
import 'chat_screen.dart';

class DetailLapakScreen extends StatefulWidget {
  final LapakItem item;

  const DetailLapakScreen({super.key, required this.item});

  @override
  State<DetailLapakScreen> createState() => _DetailLapakScreenState();
}

class _DetailLapakScreenState extends State<DetailLapakScreen> {
  final PageController _photoController = PageController();
  int _photoIndex = 0;

  LapakItem get item => widget.item;

  @override
  void dispose() {
    _photoController.dispose();
    super.dispose();
  }

  Future<void> _toggleFavorite() async {
    final viewModel = context.read<FavoriteListingsViewModel>();
    final saved = await viewModel.toggle(item.id);
    if (!mounted) return;
    final message = saved
        ? viewModel.contains(item.id)
              ? 'Lapak disimpan ke favorit.'
              : 'Lapak dihapus dari favorit.'
        : 'Favorit gagal disimpan: ${viewModel.error}';
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _openExternalLink(Uri uri, String failureMessage) async {
    final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!opened && mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(failureMessage)));
    }
  }

  Future<void> _openMaps() => _openExternalLink(
    Uri.https('www.google.com', '/maps/search/', {
      'api': '1',
      'query': '${item.latitude},${item.longitude}',
    }),
    'Tidak dapat membuka aplikasi peta.',
  );

  Future<void> _callOwner() async {
    final phone = item.noHp.replaceAll(RegExp(r'[^0-9+]'), '');
    await _openExternalLink(
      Uri(scheme: 'tel', path: phone),
      'Tidak dapat membuka aplikasi telepon.',
    );
  }

  void _copyPhone() {
    Clipboard.setData(ClipboardData(text: item.noHp));
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Nomor telepon disalin.')));
  }

  Future<void> _createOrder() async {
    final created = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => CreateOrderScreen(
          item: item,
          profileRepository: context.read<ProfileRepository>(),
          orderRepository: context.read<OrderHistoryRepository>(),
        ),
      ),
    );
    if (created == true && mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text(
              'Permintaan tersimpan di Riwayat pesanan. Penjual belum menerima pemberitahuan.',
            ),
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final isFavorite = context.watch<FavoriteListingsViewModel>().contains(
      item.id,
    );
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 270,
            pinned: true,
            leading: IconButton(
              tooltip: 'Kembali',
              onPressed: () => Navigator.of(context).maybePop(),
              icon: const CircleAvatar(
                backgroundColor: Color(0xB3000000),
                child: Icon(
                  Icons.arrow_back_rounded,
                  color: Colors.white,
                  size: 20,
                ),
              ),
            ),
            actions: [
              IconButton(
                tooltip: isFavorite
                    ? 'Hapus dari favorit'
                    : 'Simpan ke favorit',
                onPressed: _toggleFavorite,
                icon: CircleAvatar(
                  backgroundColor: const Color(0xB3000000),
                  child: AnimatedScale(
                    scale: isFavorite ? 1.2 : 1,
                    duration: const Duration(milliseconds: 220),
                    curve: Curves.easeOutBack,
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 200),
                      transitionBuilder: (child, animation) =>
                          ScaleTransition(scale: animation, child: child),
                      child: Icon(
                        isFavorite
                            ? Icons.favorite_rounded
                            : Icons.favorite_border_rounded,
                        key: ValueKey(isFavorite),
                        color: isFavorite
                            ? const Color(0xFFFF8B80)
                            : Colors.white,
                        size: 20,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
            ],
            flexibleSpace: FlexibleSpaceBar(background: _heroImage()),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(18, 8, 18, 22),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: _cardDecoration(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          _label(
                            item.kategori,
                            colors.primary,
                            const Color(0xFFE8F4F0),
                          ),
                          const Spacer(),
                          Icon(
                            LucideIcons.mapPin,
                            size: 14,
                            color: Colors.blueGrey.shade500,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            item.jarak,
                            style: TextStyle(
                              color: Colors.blueGrey.shade600,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        item.judul,
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(
                              fontWeight: FontWeight.w800,
                              height: 1.2,
                            ),
                      ),
                      const SizedBox(height: 9),
                      Row(
                        children: [
                          const Icon(
                            Icons.star_rounded,
                            color: Color(0xFFE8A323),
                            size: 18,
                          ),
                          const SizedBox(width: 3),
                          Text(
                            item.rating.toStringAsFixed(1),
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(width: 5),
                          Text(
                            '(${item.jumlahUlasan} ulasan warga)',
                            style: TextStyle(
                              color: Colors.blueGrey.shade600,
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(width: 8),
                          _label(
                            item.isBuka ? 'Buka' : 'Tutup',
                            item.isBuka
                                ? const Color(0xFF17815F)
                                : Colors.blueGrey.shade600,
                            item.isBuka
                                ? const Color(0xFFE9F6F0)
                                : const Color(0xFFF0F2F1),
                          ),
                        ],
                      ),
                      const Divider(height: 26),
                      if (item.daftarHarga.isEmpty)
                        Text(
                          item.estimasiHarga,
                          style: TextStyle(
                            color: colors.primary,
                            fontSize: 21,
                            fontWeight: FontWeight.w800,
                          ),
                        )
                      else ...[
                        const Text(
                          'Daftar harga',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 8),
                        for (final priceItem in item.daftarHarga)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 6),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    priceItem.nama,
                                    style: TextStyle(
                                      color: Colors.blueGrey.shade700,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Text(
                                  priceItem.harga,
                                  style: TextStyle(
                                    color: colors.primary,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: _cardDecoration(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Pemilik lapak',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          CircleAvatar(
                            backgroundColor: const Color(0xFFE8F4F0),
                            child: Text(
                              item.pemilik.isEmpty
                                  ? '?'
                                  : item.pemilik[0].toUpperCase(),
                              style: TextStyle(
                                color: colors.primary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Flexible(
                                      child: Text(
                                        item.pemilik,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                    if (item.terverifikasi) ...[
                                      const SizedBox(width: 4),
                                      Icon(
                                        Icons.verified_rounded,
                                        size: 16,
                                        color: colors.primary,
                                      ),
                                    ],
                                  ],
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  item.noHp,
                                  style: TextStyle(
                                    color: Colors.blueGrey.shade600,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          TextButton.icon(
                            onPressed: _copyPhone,
                            icon: const Icon(Icons.copy_rounded, size: 15),
                            label: const Text('Salin'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: _cardDecoration(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Lokasi lapak',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(
                            Icons.location_on_outlined,
                            color: Color(0xFFDA665D),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              item.alamat,
                              style: TextStyle(
                                color: Colors.blueGrey.shade700,
                                height: 1.4,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      OutlinedButton.icon(
                        onPressed: _openMaps,
                        icon: const Icon(Icons.map_outlined, size: 18),
                        label: const Text('Buka titik di Google Maps'),
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size.fromHeight(46),
                          foregroundColor: colors.primary,
                          side: BorderSide(
                            color: colors.primary.withValues(alpha: 0.35),
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(13),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: _cardDecoration(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Tentang lapak',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        item.deskripsi,
                        style: TextStyle(
                          color: Colors.blueGrey.shade700,
                          height: 1.55,
                        ),
                      ),
                    ],
                  ),
                ),
              ]),
            ),
          ),
        ],
      ),
      bottomNavigationBar: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: const Duration(milliseconds: 480),
        curve: Curves.easeOutCubic,
        builder: (context, value, child) => Transform.translate(
          offset: Offset(0, 64 * (1 - value)),
          child: Opacity(opacity: value, child: child),
        ),
        child: SafeArea(
          child: Container(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(top: BorderSide(color: Color(0xFFE9EFED))),
            ),
            child: Row(
              children: [
                SizedBox(
                  height: 50,
                  width: 52,
                  child: OutlinedButton(
                    onPressed: _callOwner,
                    style: OutlinedButton.styleFrom(
                      padding: EdgeInsets.zero,
                      foregroundColor: colors.primary,
                      side: const BorderSide(color: Color(0xFFDCE7E4)),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: const Icon(Icons.call_outlined),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => ChatScreen(lapak: item),
                      ),
                    ),
                    icon: const Icon(
                      Icons.chat_bubble_outline_rounded,
                      size: 19,
                    ),
                    label: const Text('Chat penjual'),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(50),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    key: const Key('create-order-button'),
                    onPressed: item.isBuka ? _createOrder : null,
                    icon: const Icon(Icons.receipt_long_outlined, size: 18),
                    label: const Text('Buat pesanan'),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(50),
                      foregroundColor: colors.primary,
                      side: BorderSide(
                        color: colors.primary.withValues(alpha: 0.4),
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _heroImage() {
    if (item.fotoUrls.isEmpty) {
      return Hero(tag: 'lapak-photo-${item.id}', child: _imageFallback());
    }
    if (item.fotoUrls.length == 1) {
      return Hero(
        tag: 'lapak-photo-${item.id}',
        child: Image.network(
          item.fotoUrls.first,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => _imageFallback(),
        ),
      );
    }
    return Stack(
      fit: StackFit.expand,
      children: [
        PageView.builder(
          controller: _photoController,
          itemCount: item.fotoUrls.length,
          onPageChanged: (index) => setState(() => _photoIndex = index),
          itemBuilder: (context, index) {
            final image = Image.network(
              item.fotoUrls[index],
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => _imageFallback(),
            );
            return index == 0
                ? Hero(tag: 'lapak-photo-${item.id}', child: image)
                : image;
          },
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 14,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var i = 0; i < item.fotoUrls.length; i++)
                AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeOutCubic,
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  width: i == _photoIndex ? 20 : 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: i == _photoIndex
                        ? Colors.white
                        : Colors.white.withValues(alpha: 0.55),
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _imageFallback() {
    return Container(
      color: const Color(0xFFE8F4F0),
      alignment: Alignment.center,
      child: const Icon(
        Icons.storefront_rounded,
        color: Color(0xFF0F766E),
        size: 54,
      ),
    );
  }

  Widget _label(String text, Color foreground, Color background) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: foreground,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  BoxDecoration _cardDecoration() {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: const Color(0xFFE9EFED)),
    );
  }
}
