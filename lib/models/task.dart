import 'package:flutter/material.dart';

/// Niveau de priorité d'une tâche.
enum Priority { low, medium, high }

extension PriorityX on Priority {
  String get label => switch (this) {
        Priority.low => 'Basse',
        Priority.medium => 'Moyenne',
        Priority.high => 'Haute',
      };

  Color get color => switch (this) {
        Priority.low => Colors.green,
        Priority.medium => Colors.orange,
        Priority.high => Colors.red,
      };
}

/// Catégorie d'une tâche (icône, couleur et image associées).
enum TaskCategory { study, work, personal, shopping, health }

extension TaskCategoryX on TaskCategory {
  String get label => switch (this) {
        TaskCategory.study => 'Études',
        TaskCategory.work => 'Travail',
        TaskCategory.personal => 'Personnel',
        TaskCategory.shopping => 'Courses',
        TaskCategory.health => 'Santé',
      };

  IconData get icon => switch (this) {
        TaskCategory.study => Icons.school_rounded,
        TaskCategory.work => Icons.work_rounded,
        TaskCategory.personal => Icons.person_rounded,
        TaskCategory.shopping => Icons.shopping_cart_rounded,
        TaskCategory.health => Icons.favorite_rounded,
      };

  Color get color => switch (this) {
        TaskCategory.study => const Color(0xFF2196F3),
        TaskCategory.work => const Color(0xFF546E7A),
        TaskCategory.personal => const Color(0xFF9C27B0),
        TaskCategory.shopping => const Color(0xFFFF9800),
        TaskCategory.health => const Color(0xFF009688),
      };

  String get image => switch (this) {
        TaskCategory.study => 'assets/images/cat_study.png',
        TaskCategory.work => 'assets/images/cat_work.png',
        TaskCategory.personal => 'assets/images/cat_personal.png',
        TaskCategory.shopping => 'assets/images/cat_shopping.png',
        TaskCategory.health => 'assets/images/cat_health.png',
      };
}

/// Modèle de données d'une tâche (immuable).
/// [dueDate] contient la date ET l'heure d'échéance.
class Task {
  final String id;
  final String title;
  final String description;
  final Priority priority;
  final TaskCategory category;
  final bool isDone;
  final DateTime? dueDate;
  final String? link;

  const Task({
    required this.id,
    required this.title,
    this.description = '',
    this.priority = Priority.medium,
    this.category = TaskCategory.personal,
    this.isDone = false,
    this.dueDate,
    this.link,
  });

  bool get isOverdue =>
      !isDone && dueDate != null && dueDate!.isBefore(DateTime.now());

  Task copyWith({
    String? title,
    String? description,
    Priority? priority,
    TaskCategory? category,
    bool? isDone,
    DateTime? dueDate,
    String? link,
  }) {
    return Task(
      id: id,
      title: title ?? this.title,
      description: description ?? this.description,
      priority: priority ?? this.priority,
      category: category ?? this.category,
      isDone: isDone ?? this.isDone,
      dueDate: dueDate ?? this.dueDate,
      link: link ?? this.link,
    );
  }
}

// ---------- Formatage date / heure ----------

String _two(int n) => n.toString().padLeft(2, '0');

/// jj/mm/aaaa
String formatDate(DateTime d) => '${_two(d.day)}/${_two(d.month)}/${d.year}';

/// HH:mm
String formatTime(DateTime d) => '${_two(d.hour)}:${_two(d.minute)}';

/// jj/mm/aaaa à HH:mm
String formatDateTime(DateTime d) => '${formatDate(d)} à ${formatTime(d)}';

String _duration(Duration d) {
  if (d.inDays >= 1) return '${d.inDays} j ${d.inHours % 24} h';
  if (d.inHours >= 1) return '${d.inHours} h ${d.inMinutes % 60} min';
  return '${d.inMinutes} min';
}

/// Temps restant avant l'échéance (ou retard).
String remainingLabel(DateTime due) {
  final diff = due.difference(DateTime.now());
  return diff.isNegative
      ? 'En retard de ${_duration(diff.abs())}'
      : 'Dans ${_duration(diff)}';
}

/// Données de démonstration.
List<Task> sampleTasks() {
  final now = DateTime.now();
  return [
    Task(
      id: '1',
      title: 'Réviser le cours Flutter',
      description: 'Widgets, état et navigation.',
      priority: Priority.high,
      category: TaskCategory.study,
      dueDate: DateTime(now.year, now.month, now.day + 2, 14, 30),
      link: 'https://docs.flutter.dev',
    ),
    Task(
      id: '2',
      title: 'Préparer le cahier des charges',
      description: 'Personas, exigences et schéma de navigation.',
      priority: Priority.medium,
      category: TaskCategory.work,
      dueDate: now.add(const Duration(hours: 5)),
    ),
    Task(
      id: '3',
      title: 'Acheter du café et du lait',
      priority: Priority.low,
      category: TaskCategory.shopping,
      dueDate: now.subtract(const Duration(hours: 3)),
    ),
    const Task(
      id: '4',
      title: 'Créer le dépôt GitHub',
      priority: Priority.low,
      category: TaskCategory.work,
      isDone: true,
    ),
  ];
}
