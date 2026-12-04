import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/lapak_model.dart';
import '../viewmodels/favorite_listings_view_model.dart';
import '../widgets/lapak_card.dart';

class FavoriteListingsScreen extends StatelessWidget {
  const FavoriteListingsScreen({
    super.key,
    required this.items,
    required this.onOpenDetail,
  });

  final List<LapakItem> items;
  final ValueChanged<LapakItem> onOpenDetail;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Lapak tersimpan')),
      body: Consumer<FavoriteListingsViewModel>(
        builder: (context, viewModel, _) {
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
                    const Icon(Icons.error_outline_rounded, size: 40),
                    const SizedBox(height: 12),
                    const Text(
                      'Favorit gagal dimuat dari penyimpanan perangkat.',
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

          final favorites = items
              .where((item) => viewModel.contains(item.id))
              .toList();
          if (favorites.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(28),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.favorite_border_rounded,
                      size: 48,
                      color: Color(0xFF0F766E),
                    ),
                    SizedBox(height: 12),
                    Text(
                      'Belum ada lapak tersimpan',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                    SizedBox(height: 6),
                    Text(
                      'Tekan ikon hati pada detail lapak untuk menyimpannya.',
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
            itemCount: favorites.length,
            itemBuilder: (context, index) => LapakCard(
              item: favorites[index],
              onTap: () => onOpenDetail(favorites[index]),
            ),
          );
        },
      ),
    );
  }
}
