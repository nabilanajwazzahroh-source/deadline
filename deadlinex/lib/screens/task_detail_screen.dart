import 'package:flutter/material.dart';

import '../controllers/task_controller.dart';
import '../utils/date_helper.dart';
import '../widgets/confirm_dialog.dart';
import '../widgets/guarded.dart';
import 'task_form_screen.dart';

class TaskDetailScreen extends StatelessWidget {
  const TaskDetailScreen({
    super.key,
    required this.controller,
    required this.taskId,
  });

  final TaskController controller;
  final String taskId;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final task = controller.findById(taskId);
        if (task == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Detail Tugas')),
            body: const Center(child: Text('Tugas tidak ditemukan')),
          );
        }
        final text = Theme.of(context).textTheme;
        return Scaffold(
          appBar: AppBar(
            title: const Text('Detail Tugas'),
            actions: [
              IconButton(
                tooltip: 'Edit',
                icon: const Icon(Icons.edit_outlined),
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        TaskFormScreen(controller: controller, task: task),
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Hapus',
                icon: const Icon(Icons.delete_outline),
                onPressed: () async {
                  final nav = Navigator.of(context);
                  final messenger = ScaffoldMessenger.of(context);
                  if (await confirmDelete(context, task.title)) {
                    final ok = await runGuarded(
                        messenger, () => controller.delete(task.id));
                    if (ok) nav.pop();
                  }
                },
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Text(task.title, style: text.headlineSmall),
              const SizedBox(height: 16),
              _row(context, Icons.menu_book_outlined, 'Mata kuliah', task.course),
              _row(context, Icons.event, 'Deadline',
                  DateHelper.format(task.deadline)),
              _row(
                context,
                task.isDone ? Icons.check_circle : Icons.pending_actions,
                'Status',
                task.isDone
                    ? 'Selesai'
                    : 'Belum selesai (${DateHelper.relative(task.deadline)})',
              ),
              _row(context, Icons.notes, 'Catatan',
                  task.note.isEmpty ? '-' : task.note),
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: () => runGuarded(
                  ScaffoldMessenger.of(context),
                      () => controller.toggleDone(task.id),
                ),
                icon: Icon(task.isDone ? Icons.undo : Icons.check),
                label: Text(task.isDone
                    ? 'Tandai belum selesai'
                    : 'Tandai selesai'),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _row(BuildContext context, IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: Theme.of(context).colorScheme.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: Theme.of(context).textTheme.labelMedium),
                Text(value, style: Theme.of(context).textTheme.bodyLarge),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
