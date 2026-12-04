import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../domain/models/community_task.dart';
import 'checklist_view_model.dart';

class ChecklistScreen extends StatelessWidget {
  const ChecklistScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final viewModel = context.read<ChecklistViewModel>();
    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, _) {
        if (viewModel.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }
        if (viewModel.error != null) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('Checklist gagal dimuat: ${viewModel.error}'),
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

        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
          children: [
            const Text(
              'Checklist warga',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 4),
            Text(
              '${viewModel.pendingTasks.length} tugas belum selesai',
              style: TextStyle(color: Colors.blueGrey.shade600),
            ),
            const SizedBox(height: 18),
            const _SectionHeader(
              title: 'Belum selesai',
              icon: Icons.radio_button_unchecked_rounded,
            ),
            const SizedBox(height: 8),
            if (viewModel.pendingTasks.isEmpty)
              const _EmptySection(message: 'Tidak ada checklist yang tertunda.')
            else
              _TaskList(
                tasks: viewModel.pendingTasks,
                onChanged: viewModel.setCompleted,
              ),
            const SizedBox(height: 22),
            const _SectionHeader(
              title: 'Selesai',
              icon: Icons.check_circle_outline_rounded,
            ),
            const SizedBox(height: 8),
            if (viewModel.completedTasks.isEmpty)
              const _EmptySection(message: 'Item yang selesai muncul di sini.')
            else
              _TaskList(
                tasks: viewModel.completedTasks,
                onChanged: viewModel.setCompleted,
              ),
          ],
        );
      },
    );
  }
}

class _TaskList extends StatelessWidget {
  const _TaskList({required this.tasks, required this.onChanged});

  final List<CommunityTask> tasks;
  final Future<void> Function(CommunityTask, bool) onChanged;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Column(
        children: [
          for (var index = 0; index < tasks.length; index++) ...[
            CheckboxListTile(
              value: tasks[index].isCompleted,
              title: Text(tasks[index].title),
              subtitle: Text(
                '${tasks[index].category} · ${tasks[index].description}',
              ),
              controlAffinity: ListTileControlAffinity.leading,
              onChanged: (value) {
                if (value != null) onChanged(tasks[index], value);
              },
            ),
            if (index != tasks.length - 1) const Divider(height: 1),
          ],
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, required this.icon});

  final String title;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: const Color(0xFF0F766E)),
        const SizedBox(width: 8),
        Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
      ],
    );
  }
}

class _EmptySection extends StatelessWidget {
  const _EmptySection({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(16),
    child: Text(message, textAlign: TextAlign.center),
  );
}
