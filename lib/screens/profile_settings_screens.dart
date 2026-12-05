import 'package:flutter/material.dart';

import '../domain/models/resident_profile.dart';
import '../data/profile_repository.dart';

class ProfileEditScreen extends StatefulWidget {
  const ProfileEditScreen({
    super.key,
    required this.profile,
    required this.repository,
    this.addressOnly = false,
  });

  final ResidentProfile profile;
  final ProfileRepository repository;
  final bool addressOnly;

  @override
  State<ProfileEditScreen> createState() => _ProfileEditScreenState();
}

class _ProfileEditScreenState extends State<ProfileEditScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;
  late final TextEditingController _addressController;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.profile.name);
    _phoneController = TextEditingController(text: widget.profile.phone);
    _addressController = TextEditingController(text: widget.profile.address);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_isSaving || !(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _isSaving = true);
    final updated = widget.profile.copyWith(
      name: widget.addressOnly ? null : _nameController.text.trim(),
      phone: widget.addressOnly ? null : _phoneController.text.trim(),
      address: _addressController.text.trim(),
    );
    try {
      await widget.repository.saveProfile(updated);
      if (mounted) Navigator.of(context).pop(updated);
    } catch (error) {
      if (mounted) {
        setState(() => _isSaving = false);
        _showError('Profil gagal disimpan: $error');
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
    final addressOnly = widget.addressOnly;
    return Scaffold(
      appBar: AppBar(title: Text(addressOnly ? 'Alamat rumah' : 'Edit profil')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(
              addressOnly
                  ? 'Atur alamat untuk membantu proses pemesanan.'
                  : 'Perbarui informasi yang digunakan pada profil Anda.',
              style: TextStyle(color: Colors.blueGrey.shade700, height: 1.45),
            ),
            const SizedBox(height: 22),
            if (!addressOnly) ...[
              TextFormField(
                key: const Key('profile-name-input'),
                controller: _nameController,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Nama lengkap',
                  prefixIcon: Icon(Icons.person_outline_rounded),
                  border: OutlineInputBorder(),
                ),
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'Nama lengkap wajib diisi.'
                    : null,
              ),
              const SizedBox(height: 14),
              TextFormField(
                key: const Key('profile-phone-input'),
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'Nomor telepon',
                  hintText: 'Contoh: 081234567890',
                  prefixIcon: Icon(Icons.phone_outlined),
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  final phone = value?.trim() ?? '';
                  if (phone.isEmpty) return null;
                  final digits = phone.replaceAll(RegExp(r'\D'), '');
                  if (digits.length < 8 || digits.length > 15) {
                    return 'Masukkan nomor telepon yang valid.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 14),
            ],
            TextFormField(
              key: const Key('profile-address-input'),
              controller: _addressController,
              textCapitalization: TextCapitalization.sentences,
              minLines: 2,
              maxLines: 4,
              decoration: const InputDecoration(
                labelText: 'Alamat rumah',
                hintText: 'Nama jalan, nomor rumah, RT/RW, dan patokan',
                prefixIcon: Icon(Icons.home_outlined),
                alignLabelWithHint: true,
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 22),
            FilledButton.icon(
              key: const Key('save-profile-button'),
              onPressed: _isSaving ? null : _save,
              icon: _isSaving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.save_outlined),
              label: Text(_isSaving ? 'Menyimpan...' : 'Simpan perubahan'),
            ),
          ],
        ),
      ),
    );
  }
}

class NotificationSettingsScreen extends StatefulWidget {
  const NotificationSettingsScreen({super.key, required this.repository});

  final ProfileRepository repository;

  @override
  State<NotificationSettingsScreen> createState() =>
      _NotificationSettingsScreenState();
}

class _NotificationSettingsScreenState
    extends State<NotificationSettingsScreen> {
  NotificationPreferences? _preferences;
  Object? _loadError;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final preferences = await widget.repository.loadNotificationPreferences();
      if (!mounted) return;
      setState(() {
        _preferences = preferences;
        _loadError = null;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() => _loadError = error);
    }
  }

  Future<void> _update(NotificationPreferences updated) async {
    final previous = _preferences;
    if (previous == null || _isSaving) return;
    setState(() {
      _preferences = updated;
      _isSaving = true;
    });
    try {
      await widget.repository.saveNotificationPreferences(updated);
      if (mounted) setState(() => _isSaving = false);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _preferences = previous;
        _isSaving = false;
      });
      _showError('Pengaturan notifikasi gagal disimpan: $error');
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final preferences = _preferences;
    return Scaffold(
      appBar: AppBar(title: const Text('Pengaturan notifikasi')),
      body: _loadError != null
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('Pengaturan notifikasi gagal dimuat.'),
                    const SizedBox(height: 12),
                    FilledButton(
                      onPressed: _load,
                      child: const Text('Coba lagi'),
                    ),
                  ],
                ),
              ),
            )
          : preferences == null
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(20),
              children: [
                _preferenceTile(
                  title: 'Pembaruan pesanan',
                  subtitle: 'Status dan aktivitas permintaan pesanan',
                  value: preferences.orderUpdates,
                  onChanged: (value) =>
                      _update(preferences.copyWith(orderUpdates: value)),
                ),
                _preferenceTile(
                  title: 'Pesan dari penjual',
                  subtitle: 'Pengingat saat membuka percakapan',
                  value: preferences.messages,
                  onChanged: (value) =>
                      _update(preferences.copyWith(messages: value)),
                ),
                _preferenceTile(
                  title: 'Pengingat tugas',
                  subtitle: 'Pengingat untuk tugas lapak Anda',
                  value: preferences.taskReminders,
                  onChanged: (value) =>
                      _update(preferences.copyWith(taskReminders: value)),
                ),
                _preferenceTile(
                  title: 'Informasi komunitas',
                  subtitle: 'Kabar dan pengumuman lingkungan',
                  value: preferences.communityUpdates,
                  onChanged: (value) =>
                      _update(preferences.copyWith(communityUpdates: value)),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEAF3FB),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Text(
                    'Pilihan ini tersimpan di perangkat. Notifikasi push belum '
                    'tersedia karena aplikasi belum terhubung ke server.',
                    style: TextStyle(fontSize: 12, height: 1.45),
                  ),
                ),
                if (_isSaving)
                  const Padding(
                    padding: EdgeInsets.only(top: 14),
                    child: LinearProgressIndicator(),
                  ),
              ],
            ),
    );
  }

  Widget _preferenceTile({
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: SwitchListTile(
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
        subtitle: Text(subtitle),
        value: value,
        onChanged: _isSaving ? null : onChanged,
      ),
    );
  }
}
