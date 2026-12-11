import 'dart:async';

import 'package:flutter/material.dart';

import '../models/task.dart';
import '../widgets/empty_state.dart';
import '../widgets/task_card.dart';
import 'add_edit_task_screen.dart';
import 'task_detail_screen.dart';

enum TaskFilter {
  all('Toutes', Icons.list_alt),
  todo('À faire', Icons.radio_button_unchecked),
  done('Terminées', Icons.check_circle_outline),
  late('En retard', Icons.warning_amber_rounded);

  const TaskFilter(this.label, this.icon);
  final String label;
  final IconData icon;
}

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
    // Rafraîchit les temps restants toutes les 30 secondes.
    _ticker = Timer.periodic(const Duration(seconds: 30), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  List<Task> get _visible {
    return _tasks.where((t) {
      switch (_filter) {
        case TaskFilter.all:
          return true;
        case TaskFilter.todo:
          return !t.done;
        case TaskFilter.done:
          return t.done;
        case TaskFilter.late:
          return t.isOverdue;
      }
    }).toList();
  }

  void _replace(Task updated) {
    final i = _tasks.indexWhere((t) => t.id == updated.id);
    if (i != -1) _tasks[i] = updated;
  }

  Future<void> _add() async {
    final result = await Navigator.push<Task>(
      context,
      MaterialPageRoute(builder: (_) => const AddEditTaskScreen()),
    );
    if (result != null) setState(() => _tasks.insert(0, result));
  }

  Future<void> _open(Task task) async {
    final result = await Navigator.push<Task>(
      context,
      MaterialPageRoute(builder: (_) => TaskDetailScreen(task: task)),
    );
    if (result != null) setState(() => _replace(result));
  }

  void _toggle(Task task) =>
      setState(() => _replace(task.copyWith(done: !task.done)));

  void _delete(Task task) {
    final index = _tasks.indexWhere((t) => t.id == task.id);
    if (index == -1) return;
    setState(() => _tasks.removeAt(index));
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: Text('« ${task.title} » supprimée'),
          duration: const Duration(seconds: 3),
          persist: false,
          action: SnackBarAction(
            label: 'Annuler',
            onPressed: () => setState(
              () => _tasks.insert(index.clamp(0, _tasks.length), task),
            ),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final visible = _visible;
    final doneCount = _tasks.where((t) => t.done).length;
    final lateCount = _tasks.where((t) => t.isOverdue).length;

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _add,
        icon: const Icon(Icons.add),
        label: const Text('Nouvelle tâche'),
      ),
      body: Column(
        children: [
          _Header(total: _tasks.length, done: doneCount, late: lateCount),
          Expanded(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 720),
                child: Column(
                  children: [
                    SizedBox(
                      height: 56,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 10),
                        children: [
                          for (final f in TaskFilter.values)
                            Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: ChoiceChip(
                                avatar: Icon(f.icon, size: 18),
                                label: Text(f.label),
                                selected: _filter == f,
                                showCheckmark: false,
                                onSelected: (_) =>
                                    setState(() => _filter = f),
                              ),
                            ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: visible.isEmpty
                          ? const EmptyState()
                          : ListView.separated(
                              padding:
                                  const EdgeInsets.fromLTRB(16, 4, 16, 96),
                              itemCount: visible.length,
                              separatorBuilder: (_, _) =>
                                  const SizedBox(height: 10),
                              itemBuilder: (context, i) {
                                final task = visible[i];
                                return TaskCard(
                                  key: ValueKey(task.id),
                                  task: task,
                                  onTap: () => _open(task),
                                  onToggle: () => _toggle(task),
                                  onDelete: () => _delete(task),
                                );
                              },
                            ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.total,
    required this.done,
    required this.late,
  });

  final int total;
  final int done;
  final int late;

  @override
  Widget build(BuildContext context) {
    final progress = total == 0 ? 0.0 : done / total;
    final screenSize = MediaQuery.sizeOf(context);
    final widthBasedHeaderHeight = screenSize.width * 0.4;
    final heightBasedHeaderLimit = screenSize.height * 0.42;
    final headerHeight =
        (widthBasedHeaderHeight < heightBasedHeaderLimit
                ? widthBasedHeaderHeight
                : heightBasedHeaderLimit)
                .clamp(220.0, 320.0)
            .toDouble();

    return ClipRRect(
      borderRadius: const BorderRadius.vertical(bottom: Radius.circular(32)),
      child: SizedBox(
        height: headerHeight,
        width: double.infinity,
        child: Stack(
          fit: StackFit.expand,
          children: [
            const ColoredBox(color: Color(0xFF5B61B8)),
            Image.asset('assets/images/header.png', fit: BoxFit.contain),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withValues(alpha: 0.05),
                    Colors.black.withValues(alpha: 0.55),
                  ],
                ),
              ),
            ),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text(
                      'TASKI',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: (screenSize.width * 0.082)
                            .clamp(28.0, 36.0)
                            .toDouble(),
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '$done / $total terminées'
                      '${late > 0 ? '  ·  $late en retard' : ''}',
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
}
