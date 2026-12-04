import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../domain/models/lapak_item.dart';
import '../../widgets/lapak_card.dart';
import 'listing_categories_view_model.dart';

class ListingCategoriesScreen extends StatelessWidget {
  const ListingCategoriesScreen({super.key, required this.onOpenDetail});

  final ValueChanged<LapakItem> onOpenDetail;

  @override
  Widget build(BuildContext context) {
    final viewModel = context.read<ListingCategoriesViewModel>();
    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, _) {
        if (viewModel.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }
        if (viewModel.error != null) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Data lapak gagal dimuat: ${viewModel.error}'),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: viewModel.load,
                  child: const Text('Coba lagi'),
                ),
              ],
            ),
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 20, 20, 4),
              child: Text(
                'Lapak berdasarkan kategori',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
              child: Text(
                'Pilih kategori untuk melihat lapak warga.',
                style: TextStyle(color: Colors.blueGrey.shade600),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: SegmentedButton<String>(
                segments: [
                  for (final category in ListingCategoriesViewModel.categories)
                    ButtonSegment<String>(
                      value: category,
                      label: Text(category),
                    ),
                ],
                selected: {
                  ListingCategoriesViewModel.categories[viewModel
                      .selectedCategory],
                },
                onSelectionChanged: (selected) {
                  viewModel.selectCategory(
                    ListingCategoriesViewModel.categories.indexOf(
                      selected.first,
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: viewModel.listings.isEmpty
                  ? Center(
                      child: Text(
                        'Belum ada lapak kategori '
                        '${ListingCategoriesViewModel.categories[viewModel.selectedCategory]}.',
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                      itemCount: viewModel.listings.length,
                      itemBuilder: (context, index) {
                        final item = viewModel.listings[index];
                        return LapakCard(
                          item: item,
                          onTap: () => onOpenDetail(item),
                        );
                      },
                    ),
            ),
          ],
        );
      },
    );
  }
}
