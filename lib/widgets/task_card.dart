import 'package:flutter/material.dart';

import '../models/task.dart';

/// Carte d'une tâche avec gestes :
/// appui simple, double appui, appui prolongé et balayage (Dismissible).
class TaskCard extends StatelessWidget {
  final Task task;
  final VoidCallback onTap;
  final VoidCallback onDoubleTap;
  final VoidCallback onLongPress;
  final VoidCallback onToggle;
  final VoidCallback onDismissed;

  const TaskCard({
    super.key,
    required this.task,
    required this.onTap,
    required this.onDoubleTap,
    required this.onLongPress,
    required this.onToggle,
    required this.onDismissed,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final cat = task.category;

    return Dismissible(
      key: ValueKey(task.id),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onDismissed(),
      background: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        padding: const EdgeInsets.only(right: 24),
        alignment: Alignment.centerRight,
        decoration: BoxDecoration(
          color: Colors.red.shade400,
          borderRadius: BorderRadius.circular(18),
        ),
        child: const Icon(Icons.delete_rounded, color: Colors.white),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        child: GestureDetector(
          onTap: onTap,
          onDoubleTap: onDoubleTap,
          onLongPress: onLongPress,
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: IntrinsicHeight(
              child: Row(
                children: [
                  // Bande de priorité
                  Container(
                    width: 6,
                    decoration: BoxDecoration(
                      color: task.priority.color,
                      borderRadius: const BorderRadius.horizontal(
                        left: Radius.circular(18),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  CircleAvatar(
                    radius: 22,
                    backgroundColor: cat.color.withValues(alpha: 0.14),
                    child: Icon(cat.icon, color: cat.color),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            task.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                              decoration: task.isDone
                                  ? TextDecoration.lineThrough
                                  : null,
                              color: task.isDone ? Colors.grey : null,
                            ),
                          ),
                          if (task.dueDate != null) ...[
                            const SizedBox(height: 6),
                            _DueInfo(task: task),
                          ],
                        ],
                      ),
                    ),
                  ),
                  Checkbox(
                    value: task.isDone,
                    shape: const CircleBorder(),
                    onChanged: (_) => onToggle(),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Ligne « date à heure » + temps restant.
class _DueInfo extends StatelessWidget {
  final Task task;

  const _DueInfo({required this.task});

  @override
  Widget build(BuildContext context) {
    final due = task.dueDate!;
    final overdue = task.isOverdue;
    final color = task.isDone
        ? Colors.grey
        : (overdue ? Colors.red : Colors.black54);

    return Wrap(
      spacing: 10,
      runSpacing: 2,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.event_rounded, size: 14, color: color),
            const SizedBox(width: 4),
            Text(formatDate(due),
                style: TextStyle(fontSize: 12, color: color)),
            const SizedBox(width: 8),
            Icon(Icons.schedule_rounded, size: 14, color: color),
            const SizedBox(width: 4),
            Text(formatTime(due),
                style: TextStyle(fontSize: 12, color: color)),
          ],
        ),
        if (!task.isDone)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: (overdue ? Colors.red : Colors.indigo)
                  .withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              remainingLabel(due),
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: overdue ? Colors.red : Colors.indigo,
              ),
            ),
          ),
      ],
    );
  }
}
