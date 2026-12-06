import 'package:flutter/material.dart';

enum Priority {
  low('Basse', Color(0xFF4CAF50)),
  medium('Moyenne', Color(0xFFFF9800)),
  high('Haute', Color(0xFFF44336));

  const Priority(this.label, this.color);
  final String label;
  final Color color;
}

enum TaskCategory {
  study('Études', Icons.school, Color(0xFF2196F3), 'assets/images/cat_study.png'),
  work('Travail', Icons.work, Color(0xFF546E7A), 'assets/images/cat_work.png'),
  personal('Personnel', Icons.person, Color(0xFF9C27B0),
      'assets/images/cat_personal.png'),
  shopping('Courses', Icons.shopping_cart, Color(0xFFFF7A00),
      'assets/images/cat_shopping.png'),
  health('Santé', Icons.favorite, Color(0xFF009688),
      'assets/images/cat_health.png');

  const TaskCategory(this.label, this.icon, this.color, this.image);
  final String label;
  final IconData icon;
  final Color color;
  final String image;
}

class Task {
  Task({
    String? id,
    required this.title,
    this.description = '',
    this.link = '',
    this.category = TaskCategory.personal,
    this.priority = Priority.medium,
    this.dueDate,
    this.done = false,
  }) : id = id ?? DateTime.now().microsecondsSinceEpoch.toString();

  final String id;
  final String title;
  final String description;
  final String link;
  final TaskCategory category;
  final Priority priority;
  final DateTime? dueDate; // date + heure
  final bool done;

  bool get isOverdue =>
      !done && dueDate != null && dueDate!.isBefore(DateTime.now());

  Task copyWith({
    String? title,
    String? description,
    String? link,
    TaskCategory? category,
    Priority? priority,
    DateTime? dueDate,
    bool? done,
  }) {
    return Task(
      id: id,
      title: title ?? this.title,
      description: description ?? this.description,
      link: link ?? this.link,
      category: category ?? this.category,
      priority: priority ?? this.priority,
      dueDate: dueDate ?? this.dueDate,
      done: done ?? this.done,
    );
  }
}

String _two(int n) => n.toString().padLeft(2, '0');

String formatDate(DateTime d) => '${_two(d.day)}/${_two(d.month)}/${d.year}';

String formatTime(DateTime d) => '${_two(d.hour)}:${_two(d.minute)}';

String formatDateTime(DateTime d) => '${formatDate(d)} à ${formatTime(d)}';

/// Ex. « Dans 2 j 3 h » ou « En retard de 3 h 10 min ».
String remainingLabel(DateTime due, {DateTime? now}) {
  final diff = due.difference(now ?? DateTime.now());
  final late = diff.isNegative;
  final d = diff.abs();
  final String body;
  if (d.inDays > 0) {
    body = '${d.inDays} j ${d.inHours % 24} h';
  } else if (d.inHours > 0) {
    body = '${d.inHours} h ${d.inMinutes % 60} min';
  } else {
    body = '${d.inMinutes} min';
  }
  return late ? 'En retard de $body' : 'Dans $body';
}

List<Task> sampleTasks() {
  final now = DateTime.now();
  return [
    Task(
      title: 'Réviser le cours de Flutter',
      description: 'Chapitres sur les widgets et la navigation.',
      category: TaskCategory.study,
      priority: Priority.high,
      dueDate: now.add(const Duration(days: 1, hours: 2)),
    ),
    Task(
      title: 'Acheter du lait et du pain',
      category: TaskCategory.shopping,
      priority: Priority.low,
      dueDate: now.add(const Duration(hours: 5)),
    ),
    Task(
      title: 'Envoyer le rapport',
      description: 'Rapport d\'intégration de l\'IA.',
      category: TaskCategory.work,
      priority: Priority.medium,
      dueDate: now.subtract(const Duration(hours: 3, minutes: 10)),
    ),
  ];
}
