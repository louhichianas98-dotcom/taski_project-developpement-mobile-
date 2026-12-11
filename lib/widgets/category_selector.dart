import 'package:flutter/material.dart';

import '../models/task.dart';

/// Choix de la catégorie sous forme de puces avec icônes.
class CategorySelector extends StatelessWidget {
  const CategorySelector({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final TaskCategory value;
  final ValueChanged<TaskCategory> onChanged;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 10,
      runSpacing: 8,
      children: [
        for (final c in TaskCategory.values)
          ChoiceChip(
            avatar: Icon(
              c.icon,
              size: 18,
              color: c == value ? Colors.white : c.color,
            ),
            label: Text(c.label),
            labelStyle: TextStyle(
              color: c == value ? Colors.white : null,
              fontWeight: FontWeight.w500,
            ),
            selected: c == value,
            selectedColor: c.color,
            backgroundColor: Colors.white,
            showCheckmark: false,
            side: BorderSide.none,
            shape: const StadiumBorder(),
            onSelected: (_) => onChanged(c),
          ),
      ],
    );
  }
}
