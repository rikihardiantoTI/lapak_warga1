import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../models/lapak_model.dart';

const _formInk = Color(0xFF07142B);
const _formPrimary = Color(0xFF005FA3);
const _formSecondary = Color(0xFF3B9AE8);
const _formSurface = Color(0xFFEDF5FC);
const _formOutline = Color(0xFFB2CEE8);
const _formMuted = Color(0xFF2C4263);

class LapakFormScreen extends StatefulWidget {
  const LapakFormScreen({super.key, this.initialItem});

  final LapakItem? initialItem;

  @override
  State<LapakFormScreen> createState() => _LapakFormScreenState();
}

class _LapakFormScreenState extends State<LapakFormScreen> {
  static const _customCategory = 'Lainnya';

  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _ownerController = TextEditingController(text: 'Budi Santoso');
  final _descriptionController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();
  final _customCategoryController = TextEditingController();
  final List<_PriceItemControllers> _priceItems = [];
  String _category = 'Jual Beli';
  bool _isOpen = true;

  @override
  void initState() {
    super.initState();
    final item = widget.initialItem;
    if (item == null) {
      _priceItems.add(_PriceItemControllers());
      return;
    }

    _titleController.text = item.judul;
    _ownerController.text = item.pemilik;
    _descriptionController.text = item.deskripsi;
    _phoneController.text = item.noHp;
    _addressController.text = item.alamat;
    _isOpen = item.isBuka;
    if (const {'Jual Beli', 'Jasa Tukang'}.contains(item.kategori)) {
      _category = item.kategori;
    } else {
      _category = _customCategory;
      _customCategoryController.text = item.kategori;
    }

    final prices = item.daftarHarga.isEmpty
        ? [LapakPriceItem(nama: item.judul, harga: item.estimasiHarga)]
        : item.daftarHarga;
    _priceItems.addAll(
      prices.map(
        (price) => _PriceItemControllers(name: price.nama, price: price.harga),
      ),
    );
  }

  @override
  void dispose() {
    _titleController.dispose();
    _ownerController.dispose();
    _descriptionController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _customCategoryController.dispose();
    for (final item in _priceItems) {
      item.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 70,
        titleSpacing: 0,
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        flexibleSpace: const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: [Colors.white, Color(0xFFDFEEFA), Color(0xFFA8D5FA)],
            ),
          ),
        ),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(2),
          child: Divider(height: 2, thickness: 2, color: _formPrimary),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              widget.initialItem == null ? 'Buat lapak baru' : 'Edit lapak',
              style: GoogleFonts.spaceGrotesk(
                color: _formInk,
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 2),
            const Text(
              'Tampilkan usaha Anda kepada warga sekitar',
              style: TextStyle(
                color: _formMuted,
                fontSize: 11,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [_formSurface, Color(0xFFDFEEFA), Color(0xFFCFE5F7)],
            stops: [0, 0.55, 1],
          ),
        ),
        child: Form(
          key: _formKey,
          child: ListView(
            key: const Key('listing-form-list'),
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
            children: [
              _buildIntroCard(),
              const SizedBox(height: 14),
              _buildPhotoNotice(),
              const SizedBox(height: 14),
              _buildSectionCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const _FormSectionTitle(
                      title: 'Identitas lapak',
                      icon: Icons.badge_rounded,
                      step: '01',
                    ),
                    const SizedBox(height: 14),
                    DropdownButtonFormField<String>(
                      key: const Key('listing-category'),
                      isExpanded: true,
                      initialValue: _category,
                      decoration: const InputDecoration(
                        labelText: 'Kategori utama',
                        prefixIcon: Icon(Icons.category_outlined),
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: 'Jual Beli',
                          child: Text('Kuliner & barang'),
                        ),
                        DropdownMenuItem(
                          value: 'Jasa Tukang',
                          child: Text('Jasa & tukang'),
                        ),
                        DropdownMenuItem(
                          value: _customCategory,
                          child: Text(
                            'Buat kategori sendiri',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                      onChanged: (value) {
                        if (value != null) setState(() => _category = value);
                      },
                    ),
                    if (_category == _customCategory) ...[
                      const SizedBox(height: 12),
                      TextFormField(
                        key: const Key('listing-custom-category'),
                        controller: _customCategoryController,
                        textCapitalization: TextCapitalization.words,
                        decoration: const InputDecoration(
                          labelText: 'Nama kategori',
                          hintText:
                              'Contoh: Bengkel motor, Laundry, Les privat',
                          prefixIcon: Icon(Icons.edit_note_rounded),
                        ),
                        validator: (value) {
                          if (_category == _customCategory &&
                              (value == null || value.trim().isEmpty)) {
                            return 'Tulis nama kategori lapak Anda.';
                          }
                          return null;
                        },
                      ),
                    ],
                    const SizedBox(height: 12),
                    TextFormField(
                      key: const Key('listing-title'),
                      controller: _titleController,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: const InputDecoration(
                        labelText: 'Nama lapak',
                        hintText: 'Contoh: Soto Seger Bu Joko',
                        prefixIcon: Icon(Icons.storefront_outlined),
                      ),
                      validator: _requiredValidator,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _ownerController,
                      textCapitalization: TextCapitalization.words,
                      decoration: const InputDecoration(
                        labelText: 'Nama pemilik',
                        prefixIcon: Icon(Icons.person_outline_rounded),
                      ),
                      validator: _requiredValidator,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      key: const Key('listing-description'),
                      controller: _descriptionController,
                      textCapitalization: TextCapitalization.sentences,
                      minLines: 3,
                      maxLines: 5,
                      decoration: const InputDecoration(
                        labelText: 'Deskripsi singkat',
                        hintText: 'Ceritakan produk, keunggulan, atau cara pemesanan...',
                        alignLabelWithHint: true,
                      ),
                      validator: _requiredValidator,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              _buildSectionCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const _FormSectionTitle(
                      title: 'Daftar harga & kontak',
                      icon: Icons.sell_rounded,
                      step: '02',
                    ),
                    const SizedBox(height: 5),
                    const Text(
                      'Tambahkan produk atau jasa beserta harganya.',
                      style: TextStyle(color: _formMuted, fontSize: 12),
                    ),
                    const SizedBox(height: 12),
                    ..._priceItems.asMap().entries.map((entry) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: _buildPriceItem(entry.key, entry.value),
                      );
                    }),
                    OutlinedButton.icon(
                      key: const Key('add-price-item-button'),
                      onPressed: _addPriceItem,
                      icon: const Icon(Icons.add_rounded),
                      label: const Text('Tambah item / jasa'),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(46),
                        foregroundColor: _formPrimary,
                        side: const BorderSide(color: _formPrimary),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      key: const Key('listing-phone'),
                      controller: _phoneController,
                      keyboardType: TextInputType.phone,
                      decoration: const InputDecoration(
                        labelText: 'Nomor WhatsApp / telepon',
                        hintText: '08xxxxxxxxxx',
                        prefixIcon: Icon(Icons.phone_outlined),
                      ),
                      validator: (value) {
                        final phone = value?.trim() ?? '';
                        if (phone.length < 8) {
                          return 'Masukkan nomor telepon yang valid.';
                        }
                        return null;
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              _buildSectionCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const _FormSectionTitle(
                      title: 'Lokasi & ketersediaan',
                      icon: Icons.location_on_rounded,
                      step: '03',
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      key: const Key('listing-address'),
                      controller: _addressController,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: const InputDecoration(
                        labelText: 'Alamat / patokan',
                        hintText: 'Contoh: Jalan Melati, dekat pos ronda',
                        prefixIcon: Icon(Icons.location_on_outlined),
                      ),
                      validator: _requiredValidator,
                    ),
                    const SizedBox(height: 8),
                    Container(
                      decoration: BoxDecoration(
                        color: _formSurface,
                        border: Border.all(color: _formOutline),
                        borderRadius: BorderRadius.circular(9),
                      ),
                      child: Material(
                        color: Colors.transparent,
                        borderRadius: BorderRadius.circular(9),
                        child: SwitchListTile(
                          key: const Key('listing-open-status'),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12,
                          ),
                          title: const Text(
                            'Lapak sedang buka',
                            style: TextStyle(
                              color: _formInk,
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          subtitle: const Text(
                            'Status dapat diubah kapan saja dari halaman profil.',
                            style: TextStyle(
                              color: _formMuted,
                              fontSize: 11,
                            ),
                          ),
                          value: _isOpen,
                          onChanged: (value) =>
                              setState(() => _isOpen = value),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                key: const Key('publish-listing-button'),
                onPressed: _publish,
                icon: const Icon(Icons.rocket_launch_rounded, size: 19),
                label: Text(
                  widget.initialItem == null
                      ? 'Terbitkan lapak'
                      : 'Simpan perubahan',
                ),
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(52),
                  backgroundColor: _formInk,
                  foregroundColor: Colors.white,
                  textStyle: GoogleFonts.spaceGrotesk(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(9),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Lapak disimpan di perangkat ini dan belum dipublikasikan ke server.',
                textAlign: TextAlign.center,
                style: TextStyle(color: _formMuted, fontSize: 11, height: 1.4),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionCard({required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: _formOutline),
        borderRadius: BorderRadius.circular(11),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0C07142B),
            blurRadius: 7,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _buildPhotoNotice() {
    return Container(
      key: const Key('listing-photo-placeholder'),
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: _formPrimary, width: 1.5),
        borderRadius: BorderRadius.circular(10),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0C07142B),
            blurRadius: 7,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: _formPrimary,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(
              Icons.add_a_photo_rounded,
              color: Colors.white,
              size: 21,
            ),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Foto produk atau jasa',
                  style: TextStyle(
                    color: _formInk,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 3),
                Text(
                  'Unggah foto belum tersedia di versi demo ini.',
                  style: TextStyle(
                    color: _formMuted,
                    fontSize: 11,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
          const Icon(Icons.lock_outline_rounded, color: _formMuted, size: 18),
        ],
      ),
    );
  }

  Widget _buildIntroCard() {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Colors.white, Color(0xFFDFEEFA), _formSecondary],
        ),
        border: Border.all(color: _formInk, width: 1.5),
        borderRadius: BorderRadius.circular(13),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1207142B),
            blurRadius: 9,
            offset: Offset(0, 4),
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
                  'Usaha lokal, makin dikenal',
                  style: GoogleFonts.spaceGrotesk(
                    color: _formInk,
                    fontSize: 18,
                    height: 1.2,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 5),
                const Text(
                  'Lengkapi profil dan daftar harga agar warga mudah menemukan layanan Anda.',
                  style: TextStyle(
                    color: _formMuted,
                    fontSize: 12,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: _formInk,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(
              Icons.storefront_rounded,
              color: Color(0xFFA8D5FA),
              size: 23,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPriceItem(int index, _PriceItemControllers item) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 10),
      decoration: BoxDecoration(
        color: _formSurface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: _formOutline),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0807142B),
            blurRadius: 5,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 28,
                height: 28,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: _formPrimary,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  '${index + 1}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(width: 9),
              const Expanded(
                child: Text(
                  'Item / layanan',
                  style: TextStyle(
                    color: _formPrimary,
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                  ),
                ),
              ),
              if (_priceItems.length > 1)
                IconButton(
                  tooltip: 'Hapus item',
                  visualDensity: VisualDensity.compact,
                  onPressed: () => _removePriceItem(item),
                  icon: const Icon(Icons.close_rounded, size: 19),
                ),
            ],
          ),
          const SizedBox(height: 8),
          TextFormField(
            key: Key('listing-price-name-$index'),
            controller: item.nameController,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(
              labelText: 'Nama produk atau jasa',
              hintText: 'Contoh: Jasa ganti oli',
              prefixIcon: Icon(Icons.build_outlined),
            ),
            validator: _requiredValidator,
          ),
          const SizedBox(height: 10),
          TextFormField(
            key: Key('listing-price-value-$index'),
            controller: item.priceController,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(
              labelText: 'Harga',
              hintText: 'Contoh: Rp 25.000',
              prefixIcon: Icon(Icons.payments_outlined),
            ),
            validator: _requiredValidator,
          ),
        ],
      ),
    );
  }

  String? _requiredValidator(String? value) {
    if (value == null || value.trim().isEmpty) return 'Bagian ini wajib diisi.';
    return null;
  }

  void _addPriceItem() {
    setState(() => _priceItems.add(_PriceItemControllers()));
  }

  void _removePriceItem(_PriceItemControllers item) {
    setState(() => _priceItems.remove(item));
    item.dispose();
  }

  void _publish() {
    if (!_formKey.currentState!.validate()) return;
    final category = _category == _customCategory
        ? _customCategoryController.text.trim()
        : _category;
    final prices = _priceItems
        .map(
          (item) => LapakPriceItem(
            nama: item.nameController.text.trim(),
            harga: item.priceController.text.trim(),
          ),
        )
        .toList();
    final initialItem = widget.initialItem;
    final item = initialItem == null
        ? LapakItem(
            id: DateTime.now().microsecondsSinceEpoch.toString(),
            judul: _titleController.text.trim(),
            pemilik: _ownerController.text.trim(),
            kategori: category,
            deskripsi: _descriptionController.text.trim(),
            estimasiHarga: prices.first.harga,
            daftarHarga: prices,
            noHp: _phoneController.text.trim(),
            alamat: _addressController.text.trim(),
            latitude: -6.9215,
            longitude: 106.9261,
            jarak: 'Dekat Anda',
            isBuka: _isOpen,
            fotoUrls: const [],
          )
        : initialItem.copyWith(
            judul: _titleController.text.trim(),
            pemilik: _ownerController.text.trim(),
            kategori: category,
            deskripsi: _descriptionController.text.trim(),
            estimasiHarga: prices.first.harga,
            daftarHarga: prices,
            noHp: _phoneController.text.trim(),
            alamat: _addressController.text.trim(),
            isBuka: _isOpen,
          );
    Navigator.of(context).pop(item);
  }
}

class _FormSectionTitle extends StatelessWidget {
  final String title;
  final IconData icon;
  final String step;

  const _FormSectionTitle({
    required this.title,
    required this.icon,
    required this.step,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: const Color(0xFFDFEEFA),
            borderRadius: BorderRadius.circular(7),
          ),
          child: Icon(icon, size: 18, color: _formPrimary),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            title,
            style: GoogleFonts.spaceGrotesk(
              color: _formInk,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        Text(
          step,
          style: const TextStyle(
            color: Color(0xFF5C7699),
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class _PriceItemControllers {
  _PriceItemControllers({String? name, String? price})
    : nameController = TextEditingController(text: name),
      priceController = TextEditingController(text: price);

  final TextEditingController nameController;
  final TextEditingController priceController;

  void dispose() {
    nameController.dispose();
    priceController.dispose();
  }
}
