import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/task.dart';
import 'add_edit_task_screen.dart';

/// Détail d'une tâche. Renvoie la tâche (éventuellement modifiée)
/// à l'écran précédent par Navigator.pop.
class TaskDetailScreen extends StatefulWidget {
  const TaskDetailScreen({super.key, required this.task});

  final Task task;

  @override
  State<TaskDetailScreen> createState() => _TaskDetailScreenState();
}

class _TaskDetailScreenState extends State<TaskDetailScreen> {
  late Task _task = widget.task;

  void _close() => Navigator.pop(context, _task);

  Future<void> _edit() async {
    final result = await Navigator.push<Task>(
      context,
      MaterialPageRoute(builder: (_) => AddEditTaskScreen(task: _task)),
    );
    if (result != null) setState(() => _task = result);
  }

  void _toggleDone() => setState(() => _task = _task.copyWith(done: !_task.done));

  void _error(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _launch(Uri uri) async {
    try {
      final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!ok) _error('Impossible d\'ouvrir ce lien.');
    } catch (_) {
      _error('Impossible d\'ouvrir ce lien.');
    }
  }

  Future<void> _openLink() {
    var text = _task.link.trim();
    if (!text.startsWith('http://') && !text.startsWith('https://')) {
      text = 'https://$text';
    }
    final uri = Uri.tryParse(text);
    if (uri == null) {
      _error('Lien invalide.');
      return Future.value();
    }
    return _launch(uri);
  }

  Future<void> _shareByEmail() {
    final t = _task;
    final body = StringBuffer()
      ..writeln('Tâche : ${t.title}')
      ..writeln('Catégorie : ${t.category.label}')
      ..writeln('Priorité : ${t.priority.label}');
    if (t.dueDate != null) body.writeln('Échéance : ${formatDateTime(t.dueDate!)}');
    if (t.description.isNotEmpty) body.writeln('\n${t.description}');
    if (t.link.isNotEmpty) body.writeln('\nLien : ${t.link}');
    final uri = Uri.parse(
      'mailto:?subject=${Uri.encodeComponent('Tâche : ${t.title}')}'
      '&body=${Uri.encodeComponent(body.toString())}',
    );
    return _launch(uri);
  }

  @override
  Widget build(BuildContext context) {
    final t = _task;
    final due = t.dueDate;
    final overdue = t.isOverdue;
    final screenSize = MediaQuery.sizeOf(context);
    final widthBasedHeaderHeight = screenSize.width * 0.4;
    final heightBasedHeaderLimit = screenSize.height * 0.42;
    final expandedHeaderHeight =
        (widthBasedHeaderHeight < heightBasedHeaderLimit
                ? widthBasedHeaderHeight
                : heightBasedHeaderLimit)
            .clamp(160.0, 320.0)
            .toDouble();
    final titleInset = (screenSize.width * 0.14).clamp(48.0, 72.0).toDouble();

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _close();
      },
      child: Scaffold(
        body: CustomScrollView(
          slivers: [
            SliverAppBar(
              pinned: true,
              expandedHeight: expandedHeaderHeight,
              backgroundColor: t.category.color,
              foregroundColor: Colors.white,
              leading: IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: _close,
              ),
              actions: [
                IconButton(
                  tooltip: 'Modifier',
                  icon: const Icon(Icons.edit),
                  onPressed: _edit,
                ),
              ],
              flexibleSpace: FlexibleSpaceBar(
                expandedTitleScale: 1.0,
                titlePadding: EdgeInsetsDirectional.only(
                  start: titleInset,
                  bottom: 16,
                  end: titleInset,
                ),
                title: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(
                    t.title,
                    maxLines: 1,
                    style: const TextStyle(color: Colors.white),
                  ),
                ),
                background: Stack(
                  fit: StackFit.expand,
                  children: [
                    ColoredBox(color: t.category.color),
                    Image.asset(t.category.image, fit: BoxFit.contain),
                    DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.transparent,
                            Colors.black.withValues(alpha: 0.45),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 720),
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                                vertical: 8, horizontal: 12),
                            child: Column(
                              children: [
                                _InfoTile(
                                  icon: t.category.icon,
                                  color: t.category.color,
                                  label: 'Catégorie',
                                  value: t.category.label,
                                ),
                                _InfoTile(
                                  icon: Icons.flag,
                                  color: t.priority.color,
                                  label: 'Priorité',
                                  value: t.priority.label,
                                ),
                                _InfoTile(
                                  icon: t.done
                                      ? Icons.check_circle
                                      : Icons.more_horiz,
                                  color: t.done
                                      ? Colors.green
                                      : const Color(0xFF3F51B5),
                                  label: 'Statut',
                                  value: t.done ? 'Terminée' : 'À faire',
                                ),
                                if (due != null)
                                  _InfoTile(
                                    icon: Icons.event,
                                    color: const Color(0xFF009688),
                                    label: 'Échéance',
                                    value: formatDateTime(due),
                                  ),
                                if (due != null && !t.done)
                                  _InfoTile(
                                    icon: Icons.timer_outlined,
                                    color: overdue
                                        ? Colors.red
                                        : const Color(0xFFFF9800),
                                    label: 'Temps restant',
                                    value: remainingLabel(due),
                                  ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(20),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    const Icon(Icons.notes, size: 20),
                                    const SizedBox(width: 10),
                                    Text(
                                      'Description',
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleMedium
                                          ?.copyWith(
                                            fontWeight: FontWeight.w600,
                                          ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Text(t.description.isEmpty
                                    ? 'Aucune description.'
                                    : t.description),
                              ],
                            ),
                          ),
                        ),
                        if (t.link.isNotEmpty) ...[
                          const SizedBox(height: 16),
                          Card(
                            child: ListTile(
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(20),
                              ),
                              leading: const Icon(Icons.link),
                              title: Text(t.link,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis),
                              trailing: const Icon(Icons.open_in_new),
                              onTap: _openLink,
                            ),
                          ),
                        ],
                        const SizedBox(height: 24),
                        FilledButton.tonalIcon(
                          onPressed: _toggleDone,
                          icon: Icon(
                              t.done ? Icons.undo : Icons.check_circle),
                          label: Text(t.done
                              ? 'Rouvrir la tâche'
                              : 'Marquer comme terminée'),
                        ),
                        const SizedBox(height: 12),
                        OutlinedButton.icon(
                          onPressed: _shareByEmail,
                          icon: const Icon(Icons.mail_outline),
                          label: const Text('Partager par e-mail'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  const _InfoTile({
    required this.icon,
    required this.color,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final Color color;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          CircleAvatar(
            radius: 25,
            backgroundColor: color.withValues(alpha: 0.15),
            child: Icon(icon, color: color),
          ),
          const SizedBox(width: 14),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: Theme.of(context).textTheme.bodySmall),
              Text(
                value,
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
