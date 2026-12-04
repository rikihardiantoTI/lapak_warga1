import 'package:flutter/material.dart';

import '../models/lapak_model.dart';
import '../widgets/lapak_card.dart';

class SearchListingsScreen extends StatefulWidget {
  const SearchListingsScreen({
    super.key,
    required this.items,
    required this.onOpenDetail,
  });

  final List<LapakItem> items;
  final ValueChanged<LapakItem> onOpenDetail;

  @override
  State<SearchListingsScreen> createState() => _SearchListingsScreenState();
}

class _SearchListingsScreenState extends State<SearchListingsScreen> {
  final _queryController = TextEditingController();
  String _category = 'Semua';
  bool _openOnly = false;

  List<String> get _categories => [
    'Semua',
    ...widget.items.map((item) => item.kategori).toSet(),
  ];

  @override
  void dispose() {
    _queryController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final query = _queryController.text.trim().toLowerCase();
    final results = widget.items.where((item) {
      final matchesQuery =
          query.isEmpty ||
          item.judul.toLowerCase().contains(query) ||
          item.pemilik.toLowerCase().contains(query) ||
          item.deskripsi.toLowerCase().contains(query) ||
          item.alamat.toLowerCase().contains(query);
      return matchesQuery &&
          (_category == 'Semua' || item.kategori == _category) &&
          (!_openOnly || item.isBuka);
    }).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Cari lapak warga')),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
            child: TextField(
              autofocus: true,
              controller: _queryController,
              onChanged: (_) => setState(() {}),
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: 'Nama lapak, produk, jasa, atau alamat',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _queryController.text.isEmpty
                    ? null
                    : IconButton(
                        tooltip: 'Hapus pencarian',
                        onPressed: () {
                          _queryController.clear();
                          setState(() {});
                        },
                        icon: const Icon(Icons.close_rounded),
                      ),
              ),
            ),
          ),
          SizedBox(
            height: 48,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
              scrollDirection: Axis.horizontal,
              itemCount: _categories.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final category = _categories[index];
                return ChoiceChip(
                  label: Text(category),
                  selected: _category == category,
                  onSelected: (_) => setState(() => _category = category),
                );
              },
            ),
          ),
          SwitchListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 20),
            title: const Text('Tampilkan lapak yang sedang buka'),
            value: _openOnly,
            onChanged: (value) => setState(() => _openOnly = value),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 10),
            child: Text(
              '${results.length} lapak ditemukan',
              style: TextStyle(
                color: Colors.blueGrey.shade600,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Expanded(
            child: results.isEmpty
                ? const Center(
                    child: Padding(
                      padding: EdgeInsets.all(28),
                      child: Text(
                        'Belum ada lapak yang cocok. Coba kata kunci atau kategori lain.',
                        textAlign: TextAlign.center,
                      ),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                    itemCount: results.length,
                    itemBuilder: (context, index) => LapakCard(
                      item: results[index],
                      onTap: () => widget.onOpenDetail(results[index]),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
