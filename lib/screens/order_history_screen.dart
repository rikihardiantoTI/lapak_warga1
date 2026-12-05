import 'package:flutter/material.dart';

import '../data/order_history_repository.dart';
import '../data/profile_repository.dart';
import '../domain/models/lapak_item.dart';
import '../domain/models/order_request.dart';

class CreateOrderScreen extends StatefulWidget {
  const CreateOrderScreen({
    super.key,
    required this.item,
    required this.profileRepository,
    required this.orderRepository,
  });

  final LapakItem item;
  final ProfileRepository profileRepository;
  final OrderHistoryRepository orderRepository;

  @override
  State<CreateOrderScreen> createState() => _CreateOrderScreenState();
}

class _CreateOrderScreenState extends State<CreateOrderScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;
  late final TextEditingController _addressController;
  int _selectedPriceIndex = 0;
  bool _isLoadingProfile = true;
  bool _isSaving = false;
  Object? _loadError;

  List<String> get _priceOptions => widget.item.daftarHarga.isEmpty
      ? [widget.item.estimasiHarga]
      : widget.item.daftarHarga
            .map((price) => '${price.nama} — ${price.harga}')
            .toList();

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
    _phoneController = TextEditingController();
    _addressController = TextEditingController();
    _loadProfile();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  Future<void> _loadProfile() async {
    try {
      final profile = await widget.profileRepository.loadProfile();
      if (!mounted) return;
      setState(() {
        _nameController.text = profile.name;
        _phoneController.text = profile.phone;
        _addressController.text = profile.address;
        _isLoadingProfile = false;
        _loadError = null;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _isLoadingProfile = false;
        _loadError = error;
      });
    }
  }

  Future<void> _submit() async {
    if (_isSaving || !(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _isSaving = true);
    final order = OrderRequest(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      listingId: widget.item.id,
      listingTitle: widget.item.judul,
      sellerName: widget.item.pemilik,
      buyerName: _nameController.text.trim(),
      buyerPhone: _phoneController.text.trim(),
      deliveryAddress: _addressController.text.trim(),
      price: _priceOptions[_selectedPriceIndex],
      createdAt: DateTime.now(),
    );
    try {
      final orders = await widget.orderRepository.load();
      await widget.orderRepository.save([order, ...orders]);
      if (mounted) Navigator.of(context).pop(true);
    } catch (error) {
      if (!mounted) return;
      setState(() => _isSaving = false);
      _showError('Permintaan pesanan gagal disimpan: $error');
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    if (_loadError != null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Buat pesanan')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Informasi profil gagal dimuat.'),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: () {
                    setState(() {
                      _isLoadingProfile = true;
                      _loadError = null;
                    });
                    _loadProfile();
                  },
                  child: const Text('Coba lagi'),
                ),
              ],
            ),
          ),
        ),
      );
    }
    if (_isLoadingProfile) {
      return Scaffold(
        appBar: AppBar(title: const Text('Buat pesanan')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Buat pesanan')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(
              widget.item.judul,
              style: Theme.of(context).textTheme.titleLarge
                  ?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 4),
            Text('Penjual: ${widget.item.pemilik}'),
            const SizedBox(height: 18),
            if (widget.item.daftarHarga.isEmpty)
              InputDecorator(
                decoration: const InputDecoration(
                  labelText: 'Harga',
                  border: OutlineInputBorder(),
                ),
                child: Text(_priceOptions.first),
              )
            else
              DropdownButtonFormField<int>(
                key: const Key('order-price-input'),
                initialValue: _selectedPriceIndex,
                decoration: const InputDecoration(
                  labelText: 'Pilih produk atau layanan',
                  border: OutlineInputBorder(),
                ),
                items: [
                  for (
                    var index = 0;
                    index < widget.item.daftarHarga.length;
                    index++
                  )
                    DropdownMenuItem(
                      value: index,
                      child: Text(
                        _priceOptions[index],
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                ],
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _selectedPriceIndex = value);
                  }
                },
              ),
            const SizedBox(height: 14),
            TextFormField(
              key: const Key('order-buyer-name'),
              controller: _nameController,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Nama pemesan',
                border: OutlineInputBorder(),
              ),
              validator: _requiredField,
            ),
            const SizedBox(height: 14),
            TextFormField(
              key: const Key('order-buyer-phone'),
              controller: _phoneController,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: 'Nomor yang bisa dihubungi',
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                final digits = (value ?? '').replaceAll(RegExp(r'\D'), '');
                if (digits.length < 8 || digits.length > 15) {
                  return 'Masukkan nomor telepon yang valid.';
                }
                return null;
              },
            ),
            const SizedBox(height: 14),
            TextFormField(
              key: const Key('order-address'),
              controller: _addressController,
              minLines: 2,
              maxLines: 4,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Alamat pengantaran atau lokasi layanan',
                border: OutlineInputBorder(),
                alignLabelWithHint: true,
              ),
              validator: _requiredField,
            ),
            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFEAF3FB),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Text(
                'Permintaan ini hanya tersimpan di perangkat dan belum '
                'dikirim atau dikonfirmasi oleh penjual. Tidak ada pembayaran '
                'yang diproses melalui aplikasi.',
                style: TextStyle(fontSize: 12, height: 1.45),
              ),
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              key: const Key('submit-order-button'),
              onPressed: _isSaving ? null : _submit,
              icon: _isSaving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.receipt_long_rounded),
              label: Text(
                _isSaving ? 'Menyimpan...' : 'Simpan permintaan pesanan',
              ),
            ),
          ],
        ),
      ),
    );
  }

  String? _requiredField(String? value) =>
      value == null || value.trim().isEmpty ? 'Bagian ini wajib diisi.' : null;
}

class OrderHistoryScreen extends StatefulWidget {
  const OrderHistoryScreen({super.key, required this.repository});

  final OrderHistoryRepository repository;

  @override
  State<OrderHistoryScreen> createState() => _OrderHistoryScreenState();
}

class _OrderHistoryScreenState extends State<OrderHistoryScreen> {
  List<OrderRequest> _orders = const [];
  bool _isLoading = true;
  Object? _loadError;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _isLoading = true;
      _loadError = null;
    });
    try {
      final orders = (await widget.repository.load()).toList();
      if (!mounted) return;
      orders.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      setState(() {
        _orders = orders;
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _loadError = error;
        _isLoading = false;
      });
    }
  }

  Future<void> _cancel(OrderRequest order) async {
    final shouldCancel = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Batalkan permintaan?'),
        content: const Text(
          'Status permintaan ini akan diubah menjadi dibatalkan.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Kembali'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Batalkan'),
          ),
        ],
      ),
    );
    if (shouldCancel != true) return;

    final updatedOrders = [
      for (final existing in _orders)
        if (existing.id == order.id)
          existing.copyWith(status: OrderRequestStatus.cancelled)
        else
          existing,
    ];
    try {
      await widget.repository.save(updatedOrders);
      if (mounted) setState(() => _orders = updatedOrders);
    } catch (error) {
      if (mounted) {
        _showError('Permintaan gagal dibatalkan: $error');
      }
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Riwayat pesanan'),
        actions: [
          IconButton(
            tooltip: 'Muat ulang',
            onPressed: _isLoading ? null : _load,
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _loadError != null
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('Riwayat pesanan gagal dimuat.'),
                    const SizedBox(height: 12),
                    FilledButton(
                      onPressed: _load,
                      child: const Text('Coba lagi'),
                    ),
                  ],
                ),
              ),
            )
          : _orders.isEmpty
          ? const Center(
              child: Padding(
                padding: EdgeInsets.all(28),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.receipt_long_outlined,
                      size: 52,
                      color: Color(0xFF005FA3),
                    ),
                    SizedBox(height: 14),
                    Text(
                      'Belum ada riwayat pesanan',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                    SizedBox(height: 6),
                    Text(
                      'Permintaan yang Anda buat dari detail lapak akan tampil di sini.',
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
              itemCount: _orders.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, index) => _orderCard(_orders[index]),
            ),
    );
  }

  Widget _orderCard(OrderRequest order) {
    final cancelled = order.status == OrderRequestStatus.cancelled;
    final date = order.createdAt;
    final dateLabel =
        '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/${date.year} '
        '${date.hour.toString().padLeft(2, '0')}:'
        '${date.minute.toString().padLeft(2, '0')}';
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    order.listingTitle,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Chip(
                  label: Text(
                    cancelled ? 'Dibatalkan' : 'Menunggu konfirmasi',
                    style: const TextStyle(fontSize: 11),
                  ),
                  visualDensity: VisualDensity.compact,
                  backgroundColor: cancelled
                      ? const Color(0xFFF0F2F1)
                      : const Color(0xFFEAF3FB),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text('Penjual: ${order.sellerName}'),
            const SizedBox(height: 4),
            Text('Pilihan: ${order.price}'),
            const SizedBox(height: 4),
            Text('Pemesan: ${order.buyerName} · ${order.buyerPhone}'),
            const SizedBox(height: 4),
            Text('Alamat: ${order.deliveryAddress}'),
            const SizedBox(height: 10),
            Text(
              'Dibuat $dateLabel · Tersimpan di perangkat',
              style: TextStyle(color: Colors.blueGrey.shade600, fontSize: 12),
            ),
            if (!cancelled) ...[
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  key: ValueKey('cancel-order-${order.id}'),
                  onPressed: () => _cancel(order),
                  icon: const Icon(Icons.cancel_outlined, size: 17),
                  label: const Text('Batalkan permintaan'),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
