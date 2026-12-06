import 'dart:async';

import 'package:flutter/material.dart';

import '../models/task.dart';
import '../widgets/empty_state.dart';
import '../widgets/task_card.dart';
import 'add_edit_task_screen.dart';
import 'task_detail_screen.dart';

enum TaskFilter { all, todo, done }

/// Écran principal : liste des tâches (état local, StatefulWidget).
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final List<Task> _tasks = sampleTasks();
  TaskFilter _filter = TaskFilter.all;
  Timer? _ticker;

  @override
  void initState() {
    super.initState();
    // Rafraîchit les « temps restants » toutes les 30 secondes.
    _ticker = Timer.periodic(
      const Duration(seconds: 30),
      (_) => setState(() {}),
    );
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  List<Task> get _visibleTasks => switch (_filter) {
        TaskFilter.all => _tasks,
        TaskFilter.todo => _tasks.where((t) => !t.isDone).toList(),
        TaskFilter.done => _tasks.where((t) => t.isDone).toList(),
      };

  // ---------- Actions ----------

  Future<void> _addTask() async {
    final created = await Navigator.push<Task>(
      context,
      MaterialPageRoute(builder: (_) => const AddEditTaskScreen()),
    );
    if (created != null) setState(() => _tasks.insert(0, created));
  }

  Future<void> _openDetail(Task task) async {
    final updated = await Navigator.push<Task>(
      context,
      MaterialPageRoute(builder: (_) => TaskDetailScreen(task: task)),
    );
    if (updated != null) _replace(updated);
  }

  void _replace(Task updated) {
    final i = _tasks.indexWhere((t) => t.id == updated.id);
    if (i != -1) setState(() => _tasks[i] = updated);
  }

  void _toggle(Task task) => _replace(task.copyWith(isDone: !task.isDone));

  void _delete(Task task) {
    final index = _tasks.indexWhere((t) => t.id == task.id);
    if (index == -1) return;
    setState(() => _tasks.removeAt(index));
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 4),
          persist: false, // sinon une SnackBar avec action ne disparaît pas seule
          content: Text('« ${task.title} » supprimée'),
          action: SnackBarAction(
            label: 'Annuler',
            onPressed: () => setState(() => _tasks.insert(index, task)),
          ),
        ),
      );
  }

  Future<void> _confirmDelete(Task task) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        icon: const Icon(Icons.delete_outline_rounded, size: 32),
        title: const Text('Supprimer la tâche ?'),
        content: Text(task.title, textAlign: TextAlign.center),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
    if (ok == true) _delete(task);
  }

  // ---------- UI ----------

  @override
  Widget build(BuildContext context) {
    final tasks = _visibleTasks;

    return Scaffold(
      body: Column(
        children: [
          _buildHeader(context),
          _buildFilters(),
          Expanded(
            child: tasks.isEmpty
                ? const EmptyState(message: 'Rien à afficher ici 🎉')
                : ListView.builder(
                    padding: const EdgeInsets.only(top: 4, bottom: 100),
                    itemCount: tasks.length,
                    itemBuilder: (context, i) {
                      final task = tasks[i];
                      return TaskCard(
                        task: task,
                        onTap: () => _openDetail(task),
                        onDoubleTap: () => _toggle(task),
                        onLongPress: () => _confirmDelete(task),
                        onToggle: () => _toggle(task),
                        onDismissed: () => _delete(task),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addTask,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Nouvelle tâche'),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final total = _tasks.length;
    final done = _tasks.where((t) => t.isDone).length;
    final late = _tasks.where((t) => t.isOverdue).length;
    final progress = total == 0 ? 0.0 : done / total;

    return ClipRRect(
      borderRadius: const BorderRadius.vertical(bottom: Radius.circular(30)),
      child: SizedBox(
        height: 230,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset('assets/images/header.png', fit: BoxFit.cover),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.transparent, Colors.black54],
                ),
              ),
            ),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.task_alt_rounded,
                            color: Colors.white, size: 30),
                        const SizedBox(width: 8),
                        Text(
                          'Taski',
                          style: Theme.of(context)
                              .textTheme
                              .headlineMedium
                              ?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '$done / $total terminées'
                      '${late > 0 ? '  •  $late en retard' : ''}',
                      style: const TextStyle(color: Colors.white70),
                    ),
                    const SizedBox(height: 12),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: progress,
                        minHeight: 8,
                        backgroundColor: Colors.white24,
                        valueColor:
                            const AlwaysStoppedAnimation(Colors.white),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilters() {
    const items = {
      TaskFilter.all: ('Toutes', Icons.list_rounded),
      TaskFilter.todo: ('À faire', Icons.radio_button_unchecked),
      TaskFilter.done: ('Terminées', Icons.check_circle_rounded),
    };
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
      child: Row(
        children: [
          for (final f in TaskFilter.values)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                avatar: Icon(
                  items[f]!.$2,
                  size: 18,
                  color: _filter == f ? Colors.white : Colors.black54,
                ),
                label: Text(items[f]!.$1),
                labelStyle: TextStyle(
                  color: _filter == f ? Colors.white : Colors.black87,
                ),
                selectedColor: Theme.of(context).colorScheme.primary,
                showCheckmark: false,
                selected: _filter == f,
                onSelected: (_) => setState(() => _filter = f),
              ),
            ),
        ],
      ),
    );
  }
}
