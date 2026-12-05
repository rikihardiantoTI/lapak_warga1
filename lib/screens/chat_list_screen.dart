import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../models/lapak_model.dart';
import 'chat_screen.dart';

class ChatListScreen extends StatefulWidget {
  final List<LapakItem> items;
  final ValueChanged<LapakItem> onOpenLapak;

  const ChatListScreen({
    super.key,
    required this.items,
    required this.onOpenLapak,
  });

  @override
  State<ChatListScreen> createState() => _ChatListScreenState();
}

class _ChatListScreenState extends State<ChatListScreen> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  String _query = '';
  String _selectedFilter = 'Semua';

  static const _filters = ['Semua', 'Kuliner & stok', 'Jasa Tukang'];

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final normalizedQuery = _query.trim().toLowerCase();
    final filteredItems = widget.items.where((item) {
      final matchesQuery =
          normalizedQuery.isEmpty ||
          item.pemilik.toLowerCase().contains(normalizedQuery) ||
          item.judul.toLowerCase().contains(normalizedQuery) ||
          item.kategori.toLowerCase().contains(normalizedQuery);
      final matchesFilter =
          _selectedFilter == 'Semua' ||
          (_selectedFilter == 'Kuliner & stok'
              ? item.kategori == 'Jual Beli'
              : item.kategori == 'Jasa Tukang');
      return matchesQuery && matchesFilter;
    }).toList();

    return ColoredBox(
      color: const Color(0xFFEDF5FC),
      child: CustomScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        slivers: [
          SliverToBoxAdapter(child: _buildHeader()),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 28),
            sliver: SliverMainAxisGroup(
              slivers: [
                SliverToBoxAdapter(child: _summaryCard(widget.items.length)),
                const SliverToBoxAdapter(child: SizedBox(height: 18)),
                SliverToBoxAdapter(child: _buildSearch()),
                const SliverToBoxAdapter(child: SizedBox(height: 12)),
                SliverToBoxAdapter(child: _buildFilters()),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(2, 24, 2, 12),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Warga untuk dihubungi',
                            style: GoogleFonts.spaceGrotesk(
                              color: const Color(0xFF07142B),
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        Text(
                          '${filteredItems.length} lapak',
                          style: const TextStyle(
                            color: Color(0xFF2C4263),
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                if (filteredItems.isEmpty)
                  SliverToBoxAdapter(child: _emptyState())
                else
                  SliverList.builder(
                    itemCount: filteredItems.length,
                    itemBuilder: (context, index) =>
                        _conversationCard(filteredItems[index]),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 18),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [Colors.white, Color(0xFFDFEEFA), Color(0xFFA8D5FA)],
        ),
        border: Border(bottom: BorderSide(color: Color(0xFF005FA3), width: 2)),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(18)),
        boxShadow: [
          BoxShadow(
            color: Color(0x1007142B),
            blurRadius: 8,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 448),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF005FA3), Color(0xFF3B9AE8)],
                  ),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.storefront_rounded,
                  color: Colors.white,
                  size: 23,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Lapak Warga',
                      style: GoogleFonts.spaceGrotesk(
                        color: const Color(0xFF07142B),
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    const Row(
                      children: [
                        Icon(
                          Icons.chat_bubble_outline_rounded,
                          color: Color(0xFF005FA3),
                          size: 14,
                        ),
                        SizedBox(width: 3),
                        Flexible(
                          child: Text(
                            'Obrolan penjual',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: Color(0xFF2C4263),
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              _headerAction(
                tooltip: 'Cari percakapan',
                icon: Icons.search_rounded,
                onPressed: _searchFocusNode.requestFocus,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _headerAction({
    required String tooltip,
    required IconData icon,
    required VoidCallback onPressed,
  }) {
    return IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      style: IconButton.styleFrom(
        foregroundColor: const Color(0xFF07142B),
        backgroundColor: Colors.white.withValues(alpha: 0.9),
        side: const BorderSide(color: Color(0xFFB2CEE8)),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
      icon: Icon(icon, size: 20),
    );
  }

  Widget _summaryCard(int contactCount) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [Colors.white, Color(0xFFDFEEFA), Color(0xFFA8D5FA)],
        ),
        border: Border.all(color: const Color(0xFF07142B), width: 1.5),
        borderRadius: BorderRadius.circular(14),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1207142B),
            blurRadius: 8,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Obrolan Warga',
                  style: GoogleFonts.spaceGrotesk(
                    color: const Color(0xFF07142B),
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Obrolan hangat dimulai dari sini. Tanya stok, pesan antar, atau janjian servis langsung dengan tetangga.',
                  style: TextStyle(
                    color: Color(0xFF2C4263),
                    fontSize: 12,
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _summaryTag(
                      icon: Icons.chat_bubble_outline_rounded,
                      label: 'Pesan langsung',
                      filled: true,
                    ),
                    _summaryTag(
                      icon: Icons.storefront_outlined,
                      label: '$contactCount lapak sekitar',
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: const Color(0xFF07142B),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.forum_rounded,
              color: Color(0xFFA8D5FA),
              size: 24,
            ),
          ),
        ],
      ),
    );
  }

  Widget _summaryTag({
    required IconData icon,
    required String label,
    bool filled = false,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
      decoration: BoxDecoration(
        color: filled ? const Color(0xFF005FA3) : Colors.white,
        borderRadius: BorderRadius.circular(7),
        border: filled ? null : Border.all(color: const Color(0xFFB2CEE8)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 14,
            color: filled ? Colors.white : const Color(0xFF005FA3),
          ),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(
              color: filled ? Colors.white : const Color(0xFF07142B),
              fontSize: 10,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearch() {
    return TextField(
      key: const Key('conversation-search'),
      controller: _searchController,
      focusNode: _searchFocusNode,
      onChanged: (value) => setState(() => _query = value),
      textInputAction: TextInputAction.search,
      decoration: InputDecoration(
        hintText: 'Cari nama warga atau lapak...',
        hintStyle: const TextStyle(color: Color(0xFF5C7699), fontSize: 13),
        prefixIcon: const Icon(Icons.search_rounded, color: Color(0xFF005FA3)),
        suffixIcon: _query.isEmpty
            ? null
            : IconButton(
                tooltip: 'Hapus pencarian',
                onPressed: () => setState(() => _query = ''),
                icon: const Icon(Icons.close_rounded),
              ),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFF07142B), width: 1.5),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFF07142B), width: 1.5),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFF005FA3), width: 2),
        ),
      ),
    );
  }

  Widget _buildFilters() {
    return SizedBox(
      height: 38,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: _filters.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final filter = _filters[index];
          final selected = filter == _selectedFilter;
          final count = filter == 'Semua'
              ? widget.items.length
              : widget.items.where((item) {
                  return filter == 'Kuliner & stok'
                      ? item.kategori == 'Jual Beli'
                      : item.kategori == 'Jasa Tukang';
                }).length;
          return ChoiceChip(
            key: ValueKey('chat-filter-$filter'),
            label: Text(filter == 'Semua' ? '$filter ($count)' : filter),
            selected: selected,
            showCheckmark: false,
            onSelected: (_) => setState(() => _selectedFilter = filter),
            labelStyle: TextStyle(
              color: selected ? Colors.white : const Color(0xFF07142B),
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
            backgroundColor: Colors.white,
            selectedColor: const Color(0xFF07142B),
            side: BorderSide(
              color: selected
                  ? const Color(0xFF07142B)
                  : const Color(0xFFB2CEE8),
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 4),
          );
        },
      ),
    );
  }

  Widget _conversationCard(LapakItem item) {
    return Container(
      key: ValueKey('conversation-${item.id}'),
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFB2CEE8)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0C07142B),
            blurRadius: 8,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () => _openConversation(item),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _ConversationAvatar(name: item.pemilik, isOpen: item.isBuka),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.pemilik,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.spaceGrotesk(
                          color: const Color(0xFF07142B),
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        item.judul,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Color(0xFF005FA3),
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Mulai percakapan tentang lapak ini.',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Color(0xFF2C4263),
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 9),
                      Wrap(
                        spacing: 7,
                        runSpacing: 6,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          _ConversationTag(
                            label: _categoryLabel(item.kategori),
                          ),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.near_me_rounded,
                                size: 14,
                                color: Color(0xFF2C4263),
                              ),
                              const SizedBox(width: 3),
                              Text(
                                item.jarak,
                                style: const TextStyle(
                                  color: Color(0xFF2C4263),
                                  fontSize: 11,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 5),
                IconButton(
                  tooltip: 'Balas ${item.pemilik}',
                  onPressed: () => _openConversation(item),
                  style: IconButton.styleFrom(
                    foregroundColor: Colors.white,
                    backgroundColor: const Color(0xFF07142B),
                    minimumSize: const Size(36, 36),
                    padding: EdgeInsets.zero,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  icon: const Icon(Icons.reply_rounded, size: 19),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _openConversation(LapakItem item) {
    Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => ChatScreen(lapak: item)));
  }

  String _categoryLabel(String category) {
    return category == 'Jual Beli' ? 'Kuliner & stok' : category;
  }

  Widget _emptyState() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 40),
      child: Column(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: const Color(0xFFDFEEFA),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(
              Icons.forum_outlined,
              color: Color(0xFF005FA3),
              size: 30,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Lapak tidak ditemukan',
            style: GoogleFonts.spaceGrotesk(
              color: const Color(0xFF07142B),
              fontWeight: FontWeight.w700,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Coba kategori atau kata kunci lain.',
            style: TextStyle(color: Color(0xFF2C4263), fontSize: 12),
          ),
        ],
      ),
    );
  }
}

class _ConversationAvatar extends StatelessWidget {
  const _ConversationAvatar({required this.name, required this.isOpen});

  final String name;
  final bool isOpen;

  @override
  Widget build(BuildContext context) {
    final initial = name.trim().isEmpty ? '?' : name.trim()[0].toUpperCase();
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: 54,
          height: 54,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF07142B), Color(0xFF1E3A6E)],
            ),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: const Color(0xFFB2CEE8)),
          ),
          child: Text(
            initial,
            style: GoogleFonts.spaceGrotesk(
              color: const Color(0xFFA8D5FA),
              fontSize: 22,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        Positioned(
          right: -3,
          bottom: -3,
          child: Container(
            key: ValueKey('conversation-presence-${name.toLowerCase()}'),
            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
            decoration: BoxDecoration(
              color: isOpen ? const Color(0xFF047857) : const Color(0xFF5C7699),
              borderRadius: BorderRadius.circular(4),
              border: Border.all(color: Colors.white, width: 1.5),
            ),
            child: Text(
              isOpen ? 'Online' : 'Offline',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 8,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _ConversationTag extends StatelessWidget {
  const _ConversationTag({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFFDFEEFA),
        borderRadius: BorderRadius.circular(5),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: Color(0xFF005FA3),
          fontSize: 10,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
