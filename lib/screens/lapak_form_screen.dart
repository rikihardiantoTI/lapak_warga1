import 'package:flutter/material.dart';

import '../models/lapak_model.dart';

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
  final _addressController = TextEditingController(text: 'RT 02 / RW 05');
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
    if (const {
      'Jual Beli',
      'Jasa Tukang',
      'Info Warga',
    }.contains(item.kategori)) {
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
        title: Text(
          widget.initialItem == null ? 'Buka lapak' : 'Edit lapak',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
          children: [
            _buildIntroCard(),
            const SizedBox(height: 22),
            const _FormSectionTitle(
              title: 'Identitas lapak',
              icon: Icons.storefront_rounded,
              step: '01',
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              key: const Key('listing-category'),
              initialValue: _category,
              decoration: const InputDecoration(
                labelText: 'Pilih kategori',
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
                  value: 'Info Warga',
                  child: Text('Info warga'),
                ),
                DropdownMenuItem(
                  value: _customCategory,
                  child: Text('Lainnya — buat kategori sendiri'),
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
                  hintText: 'Contoh: Bengkel motor, Laundry, Les privat',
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
                labelText: 'Deskripsi',
                hintText: 'Ceritakan produk atau layanan Anda...',
                alignLabelWithHint: true,
              ),
              validator: _requiredValidator,
            ),
            const SizedBox(height: 24),
            const _FormSectionTitle(
              title: 'Daftar harga & kontak',
              icon: Icons.sell_rounded,
              step: '02',
            ),
            const SizedBox(height: 5),
            Text(
              'Tambahkan produk atau jasa beserta harganya.',
              style: TextStyle(color: Colors.blueGrey.shade600, fontSize: 12),
            ),
            const SizedBox(height: 12),
            ..._priceItems.asMap().entries.map((entry) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _buildPriceItem(entry.key, entry.value),
              );
            }),
            OutlinedButton.icon(
              onPressed: _addPriceItem,
              icon: const Icon(Icons.add_rounded),
              label: const Text('Tambah item / jasa'),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(46),
                foregroundColor: const Color(0xFF0F766E),
                side: const BorderSide(color: Color(0xFFB7D8D1)),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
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
            const SizedBox(height: 24),
            const _FormSectionTitle(
              title: 'Lokasi & ketersediaan',
              icon: Icons.location_on_rounded,
              step: '03',
            ),
            const SizedBox(height: 12),
            TextFormField(
              key: const Key('listing-address'),
              controller: _addressController,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Alamat / patokan',
                prefixIcon: Icon(Icons.location_on_outlined),
              ),
              validator: _requiredValidator,
            ),
            const SizedBox(height: 8),
            SwitchListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 4),
              title: const Text(
                'Lapak sedang buka',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              subtitle: const Text(
                'Ubah status kapan saja dari halaman profil.',
              ),
              value: _isOpen,
              onChanged: (value) => setState(() => _isOpen = value),
            ),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: _publish,
              icon: const Icon(Icons.publish_rounded),
              label: Text(
                widget.initialItem == null
                    ? 'Terbitkan lapak'
                    : 'Simpan perubahan',
              ),
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(54),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Lapak ini disimpan sementara di perangkat dan belum dipublikasikan ke server.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.blueGrey.shade600, fontSize: 11),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildIntroCard() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(22),
      child: Stack(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF0F766E), Color(0xFF124E4A)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.auto_awesome_rounded, color: Color(0xFFBCE9D9)),
                SizedBox(height: 12),
                Text(
                  'Usaha lokal, makin dikenal',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(height: 5),
                Text(
                  'Lengkapi profil dan daftar harga agar tetangga mudah menemukan layanan Anda.',
                  style: TextStyle(color: Color(0xFFE1F3EE), height: 1.45),
                ),
              ],
            ),
          ),
          Positioned(
            right: -24,
            top: -34,
            child: Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.08),
              ),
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
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE2EBE8)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x080F766E),
            blurRadius: 14,
            offset: Offset(0, 5),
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
                  color: const Color(0xFFE8F4F0),
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Text(
                  '${index + 1}',
                  style: const TextStyle(
                    color: Color(0xFF0F766E),
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(width: 9),
              const Expanded(
                child: Text(
                  'Item / layanan',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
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
            color: const Color(0xFFE5F2EF),
            borderRadius: BorderRadius.circular(11),
          ),
          child: Icon(icon, size: 18, color: const Color(0xFF0F766E)),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            title,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
          ),
        ),
        Text(
          step,
          style: const TextStyle(
            color: Color(0xFF91A29F),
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
