import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../domain/models/community_task.dart';
import 'tasks_view_model.dart';

class TasksScreen extends StatefulWidget {
  const TasksScreen({super.key});

  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen> {
  String _selectedCategory = 'Semua';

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

        final allTasks = [
          ...viewModel.pendingTasks,
          ...viewModel.completedTasks,
        ];
        final categories =
            allTasks
                .map((task) => task.category)
                .where((category) => category.isNotEmpty)
                .toSet()
                .toList()
              ..sort();
        final selectedCategory = categories.contains(_selectedCategory)
            ? _selectedCategory
            : 'Semua';
        final pendingTasks = viewModel.pendingTasks
            .where(
              (task) =>
                  selectedCategory == 'Semua' ||
                  task.category == selectedCategory,
            )
            .toList();
        final completedTasks = viewModel.completedTasks
            .where(
              (task) =>
                  selectedCategory == 'Semua' ||
                  task.category == selectedCategory,
            )
            .toList();

        return DecoratedBox(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFFEDF5FC), Color(0xFFDFEEFA), Color(0xFFCFE5F7)],
              stops: [0, 0.55, 1],
            ),
          ),
          child: ListView(
            key: const Key('tasks-list'),
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
            children: [
              const _TasksHeader(),
              const SizedBox(height: 18),
              _TaskSummary(
                pendingCount: viewModel.pendingTasks.length,
                completedCount: viewModel.completedTasks.length,
                categoryCount: categories.length,
                onAddTask: () => _createTask(context, viewModel),
              ),
              const SizedBox(height: 18),
              _TaskCategoryFilters(
                categories: categories,
                selectedCategory: selectedCategory,
                pendingTasks: viewModel.pendingTasks,
                onSelected: (category) =>
                    setState(() => _selectedCategory = category),
              ),
              const SizedBox(height: 20),
              _TaskSectionHeading(
                title: 'Perlu dikerjakan',
                icon: Icons.radio_button_unchecked_rounded,
                count: pendingTasks.length,
                color: const Color(0xFF005FA3),
              ),
              const SizedBox(height: 10),
              if (pendingTasks.isEmpty)
                _EmptyTasks(
                  message: viewModel.pendingTasks.isEmpty
                      ? 'Belum ada tugas. Tambahkan kegiatan untuk lapak Anda.'
                      : 'Tidak ada tugas aktif di kategori ini.',
                )
              else
                _TaskList(
                  tasks: pendingTasks,
                  onChanged: (task, completed) =>
                      _setCompleted(context, viewModel, task, completed),
                  onDelete: (task) => _deleteTask(context, viewModel, task),
                ),
              const SizedBox(height: 22),
              _TaskSectionHeading(
                title: 'Selesai',
                icon: Icons.check_circle_outline_rounded,
                count: completedTasks.length,
                color: const Color(0xFF047857),
              ),
              const SizedBox(height: 10),
              if (completedTasks.isEmpty)
                const _EmptyTasks(
                  message: 'Tugas yang sudah selesai akan muncul di sini.',
                )
              else
                _TaskList(
                  tasks: completedTasks,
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

class _TasksHeader extends StatelessWidget {
  const _TasksHeader();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [Colors.white, Color(0xFFDFEEFA), Color(0xFFA8D5FA)],
        ),
        border: Border(
          bottom: BorderSide(
            color: const Color(0xFF005FA3).withValues(alpha: 0.7),
            width: 2,
          ),
        ),
        borderRadius: BorderRadius.circular(14),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1007142B),
            blurRadius: 8,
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
              gradient: const LinearGradient(
                colors: [Color(0xFF005FA3), Color(0xFF3B9AE8)],
              ),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.storefront_rounded,
              color: Colors.white,
              size: 22,
            ),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Lapak Warga',
                  style: GoogleFonts.spaceGrotesk(
                    color: const Color(0xFF07142B),
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                const Text(
                  'Ruang kerja aktivitas lapak',
                  style: TextStyle(
                    color: Color(0xFF2C4263),
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: const Color(0xFF07142B),
              borderRadius: BorderRadius.circular(9),
            ),
            child: const Icon(
              Icons.checklist_rounded,
              color: Color(0xFFA8D5FA),
              size: 21,
            ),
          ),
        ],
      ),
    );
  }
}

class _TaskSummary extends StatelessWidget {
  const _TaskSummary({
    required this.pendingCount,
    required this.completedCount,
    required this.categoryCount,
    required this.onAddTask,
  });

  final int pendingCount;
  final int completedCount;
  final int categoryCount;
  final VoidCallback onAddTask;

  @override
  Widget build(BuildContext context) {
    final totalCount = pendingCount + completedCount;
    final progress = totalCount == 0 ? 0.0 : completedCount / totalCount;
    final progressPercent = (progress * 100).round();

    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Colors.white, Color(0xFFDFEEFA), Color(0xFFA8D5FA)],
        ),
        border: Border.all(color: const Color(0xFF07142B), width: 1.5),
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1607142B),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF07142B),
                        borderRadius: BorderRadius.circular(5),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.task_alt_rounded,
                            color: Color(0xFFA8D5FA),
                            size: 14,
                          ),
                          SizedBox(width: 5),
                          Text(
                            'TUGAS LAPAK',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 9),
                    Text(
                      '$pendingCount tugas belum selesai',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.spaceGrotesk(
                        color: const Color(0xFF07142B),
                        fontSize: 19,
                        height: 1.15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 5),
                    const Text(
                      'Atur pesanan, stok, dan hal penting untuk usaha Anda.',
                      style: TextStyle(
                        color: Color(0xFF2C4263),
                        fontSize: 12,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              FilledButton.icon(
                key: const Key('add-task-button'),
                onPressed: onAddTask,
                icon: const Icon(Icons.add_rounded, size: 19),
                label: const Text('Tambah'),
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFF005FA3),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 11,
                    vertical: 10,
                  ),
                  textStyle: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),
          Container(
            padding: const EdgeInsets.all(11),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.88),
              border: Border.all(color: const Color(0xFFB2CEE8)),
              borderRadius: BorderRadius.circular(11),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Progres keseluruhan',
                        style: TextStyle(
                          color: Color(0xFF07142B),
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    Text(
                      '$completedCount / $totalCount selesai · $progressPercent%',
                      style: const TextStyle(
                        color: Color(0xFF005FA3),
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    key: const Key('task-progress-indicator'),
                    value: progress,
                    minHeight: 9,
                    backgroundColor: const Color(0xFFCFE5F7),
                    valueColor: const AlwaysStoppedAnimation(Color(0xFF005FA3)),
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: _TaskStat(
                        value: '$pendingCount',
                        label: 'Aktif',
                        color: const Color(0xFF005FA3),
                      ),
                    ),
                    const SizedBox(width: 7),
                    Expanded(
                      child: _TaskStat(
                        value: '$completedCount',
                        label: 'Selesai',
                        color: const Color(0xFF047857),
                      ),
                    ),
                    const SizedBox(width: 7),
                    Expanded(
                      child: _TaskStat(
                        value: '$categoryCount',
                        label: 'Kategori',
                        color: const Color(0xFF1E3A6E),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TaskStat extends StatelessWidget {
  const _TaskStat({
    required this.value,
    required this.label,
    required this.color,
  });

  final String value;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 4),
      decoration: BoxDecoration(
        color: const Color(0xFFEDF5FC),
        border: Border.all(color: const Color(0xFFB2CEE8)),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: GoogleFonts.spaceGrotesk(
              color: color,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          Text(
            label,
            style: const TextStyle(color: Color(0xFF2C4263), fontSize: 10),
          ),
        ],
      ),
    );
  }
}

class _TaskCategoryFilters extends StatelessWidget {
  const _TaskCategoryFilters({
    required this.categories,
    required this.selectedCategory,
    required this.pendingTasks,
    required this.onSelected,
  });

  final List<String> categories;
  final String selectedCategory;
  final List<CommunityTask> pendingTasks;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    final filters = ['Semua', ...categories];
    return SizedBox(
      height: 38,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: filters.length,
        separatorBuilder: (context, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final category = filters[index];
          final selected = category == selectedCategory;
          final count = category == 'Semua'
              ? pendingTasks.length
              : pendingTasks.where((task) => task.category == category).length;
          return ChoiceChip(
            key: ValueKey('task-filter-$category'),
            label: Text(category == 'Semua' ? 'Semua ($count)' : category),
            selected: selected,
            showCheckmark: false,
            onSelected: (_) => onSelected(category),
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
}

class _TaskSectionHeading extends StatelessWidget {
  const _TaskSectionHeading({
    required this.title,
    required this.icon,
    required this.count,
    required this.color,
  });

  final String title;
  final IconData icon;
  final int count;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: color, size: 19),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            title,
            style: GoogleFonts.spaceGrotesk(
              color: const Color(0xFF07142B),
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border.all(color: const Color(0xFFB2CEE8)),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Text(
            '$count tugas',
            style: TextStyle(
              color: color,
              fontSize: 10,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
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
            color: task.isCompleted ? const Color(0xFFF8FBFE) : Colors.white,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(
                color: task.isCompleted
                    ? const Color(0xFFB7DDCF)
                    : const Color(0xFFB2CEE8),
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(7, 7, 5, 7),
              child: Row(
                children: [
                  Checkbox(
                    key: ValueKey('task-checkbox-${task.id}'),
                    value: task.isCompleted,
                    activeColor: const Color(0xFF047857),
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
                            color: task.isCompleted
                                ? const Color(0xFF5C7699)
                                : const Color(0xFF07142B),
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
                              color: const Color(0xFF5C7699),
                              fontSize: 12,
                              height: 1.35,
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
                            color: task.isCompleted
                                ? const Color(0xFFE5F5EF)
                                : const Color(0xFFDFEEFA),
                            borderRadius: BorderRadius.circular(5),
                          ),
                          child: Text(
                            task.category,
                            style: TextStyle(
                              color: task.isCompleted
                                  ? const Color(0xFF047857)
                                  : const Color(0xFF005FA3),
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
                    style: IconButton.styleFrom(
                      foregroundColor: const Color(0xFF5C7699),
                    ),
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
        color: Colors.white.withValues(alpha: 0.8),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFB2CEE8)),
      ),
      child: Text(
        message,
        textAlign: TextAlign.center,
        style: const TextStyle(color: Color(0xFF5C7699), fontSize: 12),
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
