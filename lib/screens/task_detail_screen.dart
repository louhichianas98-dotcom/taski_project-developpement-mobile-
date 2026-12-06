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
    final body = Uri.encodeComponent(
      '${task.title}\n${task.description}\n'
      'Priorité : ${task.priority.label}'
      '${task.dueDate != null ? '\nÉchéance : ${formatDate(task.dueDate!)}' : ''}',
    );
    return Uri.parse('mailto:?subject=$subject&body=$body');
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Détail'),
        actions: [
          IconButton(
            tooltip: 'Modifier',
            icon: const Icon(Icons.edit),
            onPressed: () => _edit(context),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(task.title, style: textTheme.headlineSmall),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            children: [
              Chip(
                avatar: Icon(Icons.flag, color: task.priority.color, size: 18),
                label: Text('Priorité ${task.priority.label.toLowerCase()}'),
              ),
              Chip(
                avatar: Icon(
                  task.isDone ? Icons.check_circle : Icons.pending,
                  size: 18,
                ),
                label: Text(task.isDone ? 'Terminée' : 'À faire'),
              ),
              if (task.dueDate != null)
                Chip(
                  avatar: const Icon(Icons.event, size: 18),
                  label: Text(formatDate(task.dueDate!)),
                ),
            ],
          ),
          const SizedBox(height: 20),
          Text('Description', style: textTheme.titleMedium),
          const SizedBox(height: 6),
          Text(task.description.isEmpty
              ? 'Aucune description.'
              : task.description),
          const SizedBox(height: 28),
          if (task.link != null)
            ElevatedButton.icon(
              onPressed: () => _launch(context, _normalizedLink()),
              icon: const Icon(Icons.open_in_new),
              label: const Text('Ouvrir le lien'),
            ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () => _launch(context, _mailUri()),
            icon: const Icon(Icons.mail_outline),
            label: const Text('Partager par e-mail'),
          ),
        ],
      ),
    );
  }
}
