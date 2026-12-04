import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../domain/models/community_info.dart';
import 'community_info_form_screen.dart';
import 'community_info_view_model.dart';

class CommunityInfoScreen extends StatefulWidget {
  const CommunityInfoScreen({super.key});

  @override
  State<CommunityInfoScreen> createState() => _CommunityInfoScreenState();
}

class _CommunityInfoScreenState extends State<CommunityInfoScreen> {
  String _category = 'Semua';

  @override
  Widget build(BuildContext context) {
    final viewModel = context.read<CommunityInfoViewModel>();
    return Scaffold(
      appBar: AppBar(title: const Text('Info warga')),
      floatingActionButton: ListenableBuilder(
        listenable: viewModel,
        builder: (context, _) => FloatingActionButton.extended(
          heroTag: 'community-info-add-button',
          onPressed: viewModel.isSaving || viewModel.isLoading
              ? null
              : _addInformation,
          icon: const Icon(Icons.add_rounded),
          label: const Text('Tambah info'),
        ),
      ),
      body: ListenableBuilder(
        listenable: viewModel,
        builder: (context, _) {
          if (viewModel.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (viewModel.error != null && viewModel.items.isEmpty) {
            return _InfoError(
              message: viewModel.error.toString(),
              onRetry: viewModel.load,
            );
          }

          final categories = [
            'Semua',
            ...viewModel.items.map((item) => item.category).toSet(),
          ];
          if (!categories.contains(_category)) _category = 'Semua';
          final visibleItems = viewModel.items
              .where(
                (item) => _category == 'Semua' || item.category == _category,
              )
              .toList();

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 4),
                child: Text(
                  'Kabar lingkungan, layanan, dan informasi lapak warga.',
                  style: TextStyle(color: Colors.blueGrey.shade700),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Text(
                  'Informasi disimpan di perangkat ini; belum dibagikan '
                  'melalui server.',
                  style: TextStyle(
                    color: Colors.blueGrey.shade600,
                    fontSize: 12,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                height: 48,
                child: ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  scrollDirection: Axis.horizontal,
                  children: [
                    for (final category in categories)
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(category),
                          selected: _category == category,
                          onSelected: (_) =>
                              setState(() => _category = category),
                        ),
                      ),
                  ],
                ),
              ),
              Expanded(
                child: visibleItems.isEmpty
                    ? const Center(
                        child: Text('Belum ada informasi pada kategori ini.'),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(20, 8, 20, 96),
                        itemCount: visibleItems.length,
                        itemBuilder: (context, index) =>
                            _InfoCard(item: visibleItems[index]),
                      ),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _addInformation() async {
    final item = await Navigator.of(context).push<CommunityInfo>(
      MaterialPageRoute(builder: (_) => const CommunityInfoFormScreen()),
    );
    if (item == null || !mounted) return;
    final viewModel = context.read<CommunityInfoViewModel>();
    final saved = await viewModel.add(item);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          saved
              ? 'Informasi berhasil disimpan di perangkat ini.'
              : 'Informasi gagal disimpan: ${viewModel.error}',
        ),
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.item});

  final CommunityInfo item;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    item.title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                Chip(
                  label: Text(item.category),
                  visualDensity: VisualDensity.compact,
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(item.description),
            const SizedBox(height: 10),
            Text(
              'Dari ${item.publisher} · ${_formatDate(item.publishedAt)}',
              style: TextStyle(color: Colors.blueGrey.shade600, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime date) =>
      '${date.day.toString().padLeft(2, '0')}/'
      '${date.month.toString().padLeft(2, '0')}/${date.year}';
}

class _InfoError extends StatelessWidget {
  const _InfoError({required this.message, required this.onRetry});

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
            const Icon(Icons.error_outline_rounded, size: 42),
            const SizedBox(height: 12),
            const Text(
              'Info warga gagal dimuat',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 6),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            FilledButton(onPressed: onRetry, child: const Text('Coba lagi')),
          ],
        ),
      ),
    );
  }
}
