import 'package:flutter/material.dart';

import '../models/task.dart';

/// Sélecteur de priorité avec boutons radio (widget sans état).
/// Nécessite Flutter >= 3.32 (RadioGroup).
class PrioritySelector extends StatelessWidget {
  final Priority value;
  final ValueChanged<Priority> onChanged;

  const PrioritySelector({
    super.key,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return RadioGroup<Priority>(
      groupValue: value,
      onChanged: (p) {
        if (p != null) onChanged(p);
      },
      child: Row(
        children: [
          for (final p in Priority.values)
            Expanded(
              child: RadioListTile<Priority>(
                value: p,
                dense: true,
                contentPadding: EdgeInsets.zero,
                title: Text(p.label, style: TextStyle(color: p.color)),
              ),
            ),
        ],
      ),
    );
  }
}
