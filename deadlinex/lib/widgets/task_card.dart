import 'package:flutter/material.dart';

import '../models/task.dart';
import '../utils/date_helper.dart';

enum TaskMenu { edit, delete }

class TaskCard extends StatelessWidget {
  const TaskCard({
    super.key,
    required this.task,
    required this.onTap,
    required this.onToggle,
    required this.onMenu,
  });

  final Task task;
  final VoidCallback onTap;
  final VoidCallback onToggle;
  final ValueChanged<TaskMenu> onMenu;

  Color _deadlineColor(BuildContext context) {
    if (task.isDone) return Colors.green;
    final d = DateHelper.daysLeft(task.deadline);
    if (d < 0) return Theme.of(context).colorScheme.error;
    if (d <= 2) return Colors.orange.shade800;
    return Theme.of(context).colorScheme.primary;
  }

  @override
  Widget build(BuildContext context) {
    final color = _deadlineColor(context);
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(4, 8, 4, 8),
          child: Row(
            children: [
              Checkbox(value: task.isDone, onChanged: (_) => onToggle()),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      task.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        decoration:
                        task.isDone ? TextDecoration.lineThrough : null,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(task.course,
                        style: Theme.of(context).textTheme.bodyMedium),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Icon(Icons.event, size: 16, color: color),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            task.isDone
                                ? 'Selesai · ${DateHelper.format(task.deadline)}'
                                : '${DateHelper.relative(task.deadline)} · '
                                '${DateHelper.format(task.deadline)}',
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(color: color, fontSize: 12.5),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              PopupMenuButton<TaskMenu>(
                onSelected: onMenu,
                itemBuilder: (_) => const [
                  PopupMenuItem(value: TaskMenu.edit, child: Text('Edit')),
                  PopupMenuItem(value: TaskMenu.delete, child: Text('Hapus')),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
