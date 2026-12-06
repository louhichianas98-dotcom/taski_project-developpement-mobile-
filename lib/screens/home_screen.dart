import 'package:flutter/material.dart';

import '../models/task.dart';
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
        title: const Text('Supprimer la tâche ?'),
        content: Text(task.title),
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
                ? const Center(child: Text('Aucune tâche ici 🎉'))
                : ListView.builder(
                    padding: const EdgeInsets.only(bottom: 90),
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
        icon: const Icon(Icons.add),
        label: const Text('Nouvelle tâche'),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final done = _tasks.where((t) => t.isDone).length;
    return SizedBox(
      height: 190,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset('assets/images/header.png', fit: BoxFit.cover),
          Container(color: Colors.black.withValues(alpha: 0.25)),
          Positioned(
            left: 20,
            bottom: 20,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Taski',
                  style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 4),
                Text(
                  '$done / ${_tasks.length} tâches terminées',
                  style: const TextStyle(color: Colors.white70),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilters() {
    const labels = {
      TaskFilter.all: 'Toutes',
      TaskFilter.todo: 'À faire',
      TaskFilter.done: 'Terminées',
    };
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        children: [
          for (final f in TaskFilter.values)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                label: Text(labels[f]!),
                selected: _filter == f,
                onSelected: (_) => setState(() => _filter = f),
              ),
            ),
        ],
      ),
    );
  }
}
