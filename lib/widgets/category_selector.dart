import 'package:flutter/material.dart';

import '../models/task.dart';

/// Sélecteur de catégorie avec icônes (ChoiceChip).
class CategorySelector extends StatelessWidget {
  final TaskCategory value;
  final ValueChanged<TaskCategory> onChanged;

  const CategorySelector({
    super.key,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final c in TaskCategory.values)
          ChoiceChip(
            avatar: Icon(
              c.icon,
              size: 18,
              color: value == c ? Colors.white : c.color,
            ),
            label: Text(c.label),
            labelStyle: TextStyle(
              color: value == c ? Colors.white : Colors.black87,
            ),
            selected: value == c,
            selectedColor: c.color,
            showCheckmark: false,
            onSelected: (_) => onChanged(c),
          ),
      ],
    );
  }
}
