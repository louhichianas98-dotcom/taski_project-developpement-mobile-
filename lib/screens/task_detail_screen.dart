import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/task.dart';
import 'add_edit_task_screen.dart';

/// Détail d'une tâche. Reçoit le modèle par le constructeur et
/// renvoie la tâche modifiée (ou null) via Navigator.pop.
class TaskDetailScreen extends StatelessWidget {
  final Task task;

  const TaskDetailScreen({super.key, required this.task});

  Future<void> _edit(BuildContext context) async {
    final updated = await Navigator.push<Task>(
      context,
      MaterialPageRoute(builder: (_) => AddEditTaskScreen(task: task)),
    );
    if (updated != null && context.mounted) Navigator.pop(context, updated);
  }

  Future<void> _launch(BuildContext context, Uri uri) async {
    final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!ok && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Impossible d\'ouvrir le lien')),
      );
    }
  }

  Uri _normalizedLink() {
    final raw = task.link!.trim();
    return Uri.parse(raw.contains('://') ? raw : 'https://$raw');
  }

  Uri _mailUri() {
    final subject = Uri.encodeComponent('Tâche : ${task.title}');
    final due = task.dueDate != null
        ? '\nÉchéance : ${formatDateTime(task.dueDate!)}'
        : '';
    final body = Uri.encodeComponent(
      '${task.title}\n${task.description}\n'
      'Catégorie : ${task.category.label}\n'
      'Priorité : ${task.priority.label}$due',
    );
    return Uri.parse('mailto:?subject=$subject&body=$body');
  }

  Widget _infoTile(IconData icon, Color color, String title, String value) {
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: color.withValues(alpha: 0.14),
        child: Icon(icon, color: color),
      ),
      title: Text(title, style: const TextStyle(fontSize: 12)),
      subtitle: Text(
        value,
        style: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w600,
          color: Colors.black87,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cat = task.category;
    final due = task.dueDate;
    final overdue = task.isOverdue;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            expandedHeight: 220,
            foregroundColor: Colors.white,
            backgroundColor: cat.color,
            actions: [
              IconButton(
                tooltip: 'Modifier',
                icon: const Icon(Icons.edit_rounded),
                onPressed: () => _edit(context),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              title: Text(
                task.title,
                style: const TextStyle(fontSize: 16, color: Colors.white),
              ),
              background: Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset(cat.image, fit: BoxFit.cover),
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Colors.transparent, Colors.black54],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.all(16),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                Card(
                  child: Column(
                    children: [
                      _infoTile(cat.icon, cat.color, 'Catégorie', cat.label),
                      _infoTile(Icons.flag_rounded, task.priority.color,
                          'Priorité', task.priority.label),
                      _infoTile(
                        task.isDone
                            ? Icons.check_circle_rounded
                            : Icons.pending_rounded,
                        task.isDone ? Colors.green : Colors.indigo,
                        'Statut',
                        task.isDone ? 'Terminée' : 'À faire',
                      ),
                      if (due != null) ...[
                        _infoTile(Icons.event_rounded, Colors.indigo,
                            'Échéance', formatDateTime(due)),
                        if (!task.isDone)
                          _infoTile(
                            Icons.timer_rounded,
                            overdue ? Colors.red : Colors.teal,
                            overdue ? 'Retard' : 'Temps restant',
                            remainingLabel(due),
                          ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Row(
                          children: [
                            Icon(Icons.notes_rounded, size: 20),
                            SizedBox(width: 8),
                            Text('Description',
                                style: TextStyle(fontWeight: FontWeight.w600)),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(task.description.isEmpty
                            ? 'Aucune description.'
                            : task.description),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                ElevatedButton.icon(
                  onPressed: () => Navigator.pop(
                    context,
                    task.copyWith(isDone: !task.isDone),
                  ),
                  icon: Icon(task.isDone
                      ? Icons.undo_rounded
                      : Icons.check_circle_rounded),
                  label: Text(task.isDone
                      ? 'Remettre à faire'
                      : 'Marquer comme terminée'),
                ),
                if (task.link != null) ...[
                  const SizedBox(height: 10),
                  OutlinedButton.icon(
                    onPressed: () => _launch(context, _normalizedLink()),
                    icon: const Icon(Icons.open_in_new_rounded),
                    label: const Text('Ouvrir le lien'),
                  ),
                ],
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  onPressed: () => _launch(context, _mailUri()),
                  icon: const Icon(Icons.mail_outline_rounded),
                  label: const Text('Partager par e-mail'),
                ),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}
