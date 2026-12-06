import 'package:flutter/material.dart' show Color, Colors;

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

/// Modèle de données d'une tâche (immuable).
class Task {
  final String id;
  final String title;
  final String description;
  final Priority priority;
  final bool isDone;
  final DateTime? dueDate;
  final String? link;

  const Task({
    required this.id,
    required this.title,
    this.description = '',
    this.priority = Priority.medium,
    this.isDone = false,
    this.dueDate,
    this.link,
  });

  Task copyWith({
    String? title,
    String? description,
    Priority? priority,
    bool? isDone,
    DateTime? dueDate,
    String? link,
  }) {
    return Task(
      id: id,
      title: title ?? this.title,
      description: description ?? this.description,
      priority: priority ?? this.priority,
      isDone: isDone ?? this.isDone,
      dueDate: dueDate ?? this.dueDate,
      link: link ?? this.link,
    );
  }
}

/// Formate une date en jj/mm/aaaa.
String formatDate(DateTime d) =>
    '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

/// Données de démonstration.
List<Task> sampleTasks() => [
      Task(
        id: '1',
        title: 'Réviser le cours Flutter',
        description: 'Widgets, état et navigation.',
        priority: Priority.high,
        dueDate: DateTime.now().add(const Duration(days: 2)),
        link: 'https://docs.flutter.dev',
      ),
      const Task(
        id: '2',
        title: 'Préparer le cahier des charges',
        description: 'Personas, exigences et schéma de navigation.',
        priority: Priority.medium,
      ),
      const Task(
        id: '3',
        title: 'Créer le dépôt GitHub',
        priority: Priority.low,
        isDone: true,
      ),
    ];
