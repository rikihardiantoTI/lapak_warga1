import 'package:flutter/material.dart';

import '../../domain/models/community_request.dart';

class CommunityRequestFormScreen extends StatefulWidget {
  const CommunityRequestFormScreen({super.key});

  @override
  State<CommunityRequestFormScreen> createState() =>
      _CommunityRequestFormScreenState();
}

class _CommunityRequestFormScreenState
    extends State<CommunityRequestFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _ownerController = TextEditingController(text: 'Budi Santoso');
  String _category = 'Barang';

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _ownerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pasang kebutuhan warga')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFE8F4F0),
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Text(
                'Jelaskan kebutuhan dengan jelas agar tetangga tahu cara '
                'membantu. Hindari membagikan informasi pribadi sensitif.',
                style: TextStyle(height: 1.45),
              ),
            ),
            const SizedBox(height: 18),
            DropdownButtonFormField<String>(
              key: const Key('request-category'),
              initialValue: _category,
              decoration: const InputDecoration(
                labelText: 'Jenis kebutuhan',
                prefixIcon: Icon(Icons.category_outlined),
              ),
              items: const [
                DropdownMenuItem(value: 'Barang', child: Text('Barang')),
                DropdownMenuItem(value: 'Jasa', child: Text('Jasa')),
                DropdownMenuItem(
                  value: 'Bantuan warga',
                  child: Text('Bantuan warga'),
                ),
              ],
              onChanged: (value) {
                if (value != null) setState(() => _category = value);
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              key: const Key('request-title'),
              controller: _titleController,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Apa yang dibutuhkan?',
                hintText: 'Contoh: Pinjam tangga untuk hari Minggu',
                prefixIcon: Icon(Icons.edit_note_rounded),
              ),
              validator: _requiredValidator,
            ),
            const SizedBox(height: 12),
            TextFormField(
              key: const Key('request-description'),
              controller: _descriptionController,
              textCapitalization: TextCapitalization.sentences,
              minLines: 3,
              maxLines: 5,
              decoration: const InputDecoration(
                labelText: 'Detail kebutuhan',
                hintText: 'Jumlah, waktu, lokasi umum, atau keterangan lain',
                alignLabelWithHint: true,
              ),
              validator: _requiredValidator,
            ),
            const SizedBox(height: 12),
            TextFormField(
              key: const Key('request-owner'),
              controller: _ownerController,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Nama warga',
                prefixIcon: Icon(Icons.person_outline_rounded),
              ),
              validator: _requiredValidator,
            ),
            const SizedBox(height: 18),
            FilledButton.icon(
              key: const Key('submit-community-request'),
              onPressed: _submit,
              icon: const Icon(Icons.campaign_outlined),
              label: const Text('Pasang kebutuhan'),
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Data disimpan di perangkat ini dan tidak dikirim ke server.',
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
      CommunityRequest(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        category: _category,
        ownerName: _ownerController.text.trim(),
        createdAt: DateTime.now(),
      ),
    );
  }
}
