import 'package:flutter/material.dart';

import '../../domain/models/community_info.dart';

class CommunityInfoFormScreen extends StatefulWidget {
  const CommunityInfoFormScreen({super.key});

  @override
  State<CommunityInfoFormScreen> createState() =>
      _CommunityInfoFormScreenState();
}

class _CommunityInfoFormScreenState extends State<CommunityInfoFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _publisherController = TextEditingController(text: 'Budi Santoso');
  String _category = 'Info RW';

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _publisherController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tambah info warga')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
          children: [
            DropdownButtonFormField<String>(
              key: const Key('community-info-category'),
              initialValue: _category,
              decoration: const InputDecoration(labelText: 'Kategori info'),
              items: const [
                DropdownMenuItem(value: 'Info RW', child: Text('Info RW')),
                DropdownMenuItem(
                  value: 'Lapak warga',
                  child: Text('Lapak warga'),
                ),
                DropdownMenuItem(value: 'Layanan', child: Text('Layanan')),
              ],
              onChanged: (value) {
                if (value != null) setState(() => _category = value);
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              key: const Key('community-info-title'),
              controller: _titleController,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Judul informasi',
                hintText: 'Contoh: Jadwal kerja bakti hari Minggu',
              ),
              validator: _requiredValidator,
            ),
            const SizedBox(height: 12),
            TextFormField(
              key: const Key('community-info-description'),
              controller: _descriptionController,
              textCapitalization: TextCapitalization.sentences,
              minLines: 3,
              maxLines: 5,
              decoration: const InputDecoration(
                labelText: 'Isi informasi',
                alignLabelWithHint: true,
              ),
              validator: _requiredValidator,
            ),
            const SizedBox(height: 12),
            TextFormField(
              key: const Key('community-info-publisher'),
              controller: _publisherController,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(labelText: 'Nama penerbit'),
              validator: _requiredValidator,
            ),
            const SizedBox(height: 18),
            FilledButton.icon(
              key: const Key('submit-community-info'),
              onPressed: _submit,
              icon: const Icon(Icons.publish_outlined),
              label: const Text('Simpan informasi'),
            ),
            const SizedBox(height: 8),
            Text(
              'Informasi disimpan lokal dan tidak dipublikasikan ke server.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.blueGrey.shade600, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  String? _requiredValidator(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Bagian ini wajib diisi.';
    }
    return null;
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.of(context).pop(
      CommunityInfo(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        category: _category,
        publisher: _publisherController.text.trim(),
        publishedAt: DateTime.now(),
      ),
    );
  }
}
