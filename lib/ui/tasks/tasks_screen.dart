import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../domain/models/community_task.dart';
import 'tasks_view_model.dart';

class TasksScreen extends StatelessWidget {
  const TasksScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final viewModel = context.read<TasksViewModel>();
    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, _) {
        if (viewModel.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }
        if (viewModel.error != null && viewModel.pendingTasks.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('Tugas gagal dimuat: ${viewModel.error}'),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: viewModel.load,
                    child: const Text('Coba lagi'),
                  ),
                ],
              ),
            ),
          );
        }

        return ColoredBox(
          color: const Color(0xFFFBF9F5),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(18, 22, 18, 28),
            children: [
              Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: const Color(0xFF1B4332),
                      borderRadius: BorderRadius.circular(13),
                    ),
                    child: const Icon(
                      Icons.checklist_rounded,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Tugas lapak',
                          style: TextStyle(
                            fontSize: 21,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        SizedBox(height: 2),
                        Text(
                          'Rencanakan hal yang perlu dilakukan.',
                          style: TextStyle(
                            color: Color(0xFF59645E),
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              _TaskSummary(
                pendingCount: viewModel.pendingTasks.length,
                onAddTask: () => _createTask(context, viewModel),
              ),
              const SizedBox(height: 24),
              const _TaskSectionHeading(
                title: 'Perlu dikerjakan',
                icon: Icons.radio_button_unchecked_rounded,
              ),
              const SizedBox(height: 10),
              if (viewModel.pendingTasks.isEmpty)
                const _EmptyTasks(
                  message:
                      'Belum ada tugas. Tambahkan kegiatan untuk lapak Anda.',
                )
              else
                _TaskList(
                  tasks: viewModel.pendingTasks,
                  onChanged: (task, completed) =>
                      _setCompleted(context, viewModel, task, completed),
                  onDelete: (task) => _deleteTask(context, viewModel, task),
                ),
              const SizedBox(height: 24),
              const _TaskSectionHeading(
                title: 'Selesai',
                icon: Icons.check_circle_outline_rounded,
              ),
              const SizedBox(height: 10),
              if (viewModel.completedTasks.isEmpty)
                const _EmptyTasks(
                  message: 'Tugas yang sudah selesai akan muncul di sini.',
                )
              else
                _TaskList(
                  tasks: viewModel.completedTasks,
                  onChanged: (task, completed) =>
                      _setCompleted(context, viewModel, task, completed),
                  onDelete: (task) => _deleteTask(context, viewModel, task),
                ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _createTask(
    BuildContext context,
    TasksViewModel viewModel,
  ) async {
    final draft = await showDialog<_TaskDraft>(
      context: context,
      builder: (_) => const _CreateTaskDialog(),
    );
    if (draft == null || !context.mounted) return;

    final created = await viewModel.addTask(
      title: draft.title,
      description: draft.description,
      category: draft.category,
    );
    if (!context.mounted) return;
    _showResult(
      context,
      created ? 'Tugas berhasil ditambahkan.' : 'Tugas gagal ditambahkan.',
      isError: !created,
    );
  }

  Future<void> _setCompleted(
    BuildContext context,
    TasksViewModel viewModel,
    CommunityTask task,
    bool completed,
  ) async {
    await viewModel.setCompleted(task, completed);
    if (!context.mounted || viewModel.error == null) return;
    _showResult(context, 'Status tugas gagal diperbarui.', isError: true);
  }

  Future<void> _deleteTask(
    BuildContext context,
    TasksViewModel viewModel,
    CommunityTask task,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus tugas?'),
        content: Text('Tugas "${task.title}" akan dihapus dari daftar.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;

    final deleted = await viewModel.deleteTask(task);
    if (!context.mounted) return;
    _showResult(
      context,
      deleted ? 'Tugas berhasil dihapus.' : 'Tugas gagal dihapus.',
      isError: !deleted,
    );
  }

  void _showResult(
    BuildContext context,
    String message, {
    required bool isError,
  }) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: isError ? const Color(0xFFBA1A1A) : null,
        ),
      );
  }
}

class _TaskSummary extends StatelessWidget {
  const _TaskSummary({required this.pendingCount, required this.onAddTask});

  final int pendingCount;
  final VoidCallback onAddTask;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1B4332),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$pendingCount tugas belum selesai',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Catat persiapan, pesanan, dan kebutuhan lapak Anda.',
                  style: TextStyle(
                    color: Color(0xFFE5EEE8),
                    fontSize: 11,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          IconButton.filled(
            key: const Key('add-task-button'),
            tooltip: 'Tambah tugas',
            onPressed: onAddTask,
            style: IconButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: const Color(0xFF012D1D),
            ),
            icon: const Icon(Icons.add_rounded),
          ),
        ],
      ),
    );
  }
}

class _TaskSectionHeading extends StatelessWidget {
  const _TaskSectionHeading({required this.title, required this.icon});

  final String title;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: const Color(0xFF1B4332), size: 20),
        const SizedBox(width: 8),
        Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
      ],
    );
  }
}

class _TaskList extends StatelessWidget {
  const _TaskList({
    required this.tasks,
    required this.onChanged,
    required this.onDelete,
  });

  final List<CommunityTask> tasks;
  final Future<void> Function(CommunityTask, bool) onChanged;
  final ValueChanged<CommunityTask> onDelete;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (final task in tasks)
          Card(
            margin: const EdgeInsets.only(bottom: 9),
            color: Colors.white,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
              side: const BorderSide(color: Color(0xFFE4E2DE)),
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(7, 7, 5, 7),
              child: Row(
                children: [
                  Checkbox(
                    key: ValueKey('task-checkbox-${task.id}'),
                    value: task.isCompleted,
                    onChanged: (value) {
                      if (value != null) onChanged(task, value);
                    },
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          task.title,
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            decoration: task.isCompleted
                                ? TextDecoration.lineThrough
                                : null,
                          ),
                        ),
                        if (task.description.isNotEmpty) ...[
                          const SizedBox(height: 3),
                          Text(
                            task.description,
                            style: TextStyle(
                              color: Colors.blueGrey.shade600,
                              fontSize: 11,
                            ),
                          ),
                        ],
                        const SizedBox(height: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF5F3EF),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            task.category,
                            style: const TextStyle(
                              color: Color(0xFF414844),
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    key: ValueKey('delete-task-${task.id}'),
                    tooltip: 'Hapus tugas ${task.title}',
                    onPressed: () => onDelete(task),
                    icon: const Icon(Icons.delete_outline_rounded),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _EmptyTasks extends StatelessWidget {
  const _EmptyTasks({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: const Color(0xFFE4E2DE)),
      ),
      child: Text(
        message,
        textAlign: TextAlign.center,
        style: TextStyle(color: Colors.blueGrey.shade600, fontSize: 12),
      ),
    );
  }
}

class _TaskDraft {
  const _TaskDraft({
    required this.title,
    required this.description,
    required this.category,
  });

  final String title;
  final String description;
  final String category;
}

class _CreateTaskDialog extends StatefulWidget {
  const _CreateTaskDialog();

  @override
  State<_CreateTaskDialog> createState() => _CreateTaskDialogState();
}

class _CreateTaskDialogState extends State<_CreateTaskDialog> {
  static const _categories = [
    'Lapak',
    'Produk',
    'Pesanan',
    'Pelanggan',
    'Promosi',
    'Lainnya',
  ];

  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  String _category = _categories.first;

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Tambah tugas lapak'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                key: const Key('task-title-input'),
                controller: _titleController,
                autofocus: true,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Nama tugas',
                  hintText: 'Contoh: Perbarui stok produk',
                ),
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'Nama tugas wajib diisi.'
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                key: const Key('task-description-input'),
                controller: _descriptionController,
                textCapitalization: TextCapitalization.sentences,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Catatan (opsional)',
                  hintText: 'Tambahkan detail atau batas waktu',
                ),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                key: const Key('task-category-input'),
                initialValue: _category,
                decoration: const InputDecoration(labelText: 'Kategori'),
                items: [
                  for (final category in _categories)
                    DropdownMenuItem(value: category, child: Text(category)),
                ],
                onChanged: (value) {
                  if (value != null) setState(() => _category = value);
                },
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Batal'),
        ),
        FilledButton(
          key: const Key('save-task-button'),
          onPressed: _save,
          child: const Text('Simpan tugas'),
        ),
      ],
    );
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.pop(
      context,
      _TaskDraft(
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        category: _category,
      ),
    );
  }
}
