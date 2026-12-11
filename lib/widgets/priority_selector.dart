import 'package:flutter/material.dart';

import '../models/task.dart';

/// Sélecteur de priorité à boutons radio (Basse / Moyenne / Haute).
class PrioritySelector extends StatelessWidget {
  const PrioritySelector({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final Priority value;
  final ValueChanged<Priority> onChanged;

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
              child: InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () => onChanged(p),
                child: Row(
                  children: [
                    Radio<Priority>(value: p),
                    Text(p.label, style: TextStyle(color: p.color)),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
