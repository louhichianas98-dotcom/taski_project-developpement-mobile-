import 'dart:async';

import 'package:flutter/material.dart';

import '../models/task.dart';
import '../widgets/category_banner.dart';
import '../widgets/category_selector.dart';
import '../widgets/priority_selector.dart';

/// Formulaire de création / modification d'une tâche.
/// Renvoie la [Task] par Navigator.pop.
class AddEditTaskScreen extends StatefulWidget {
  const AddEditTaskScreen({super.key, this.task});

  final Task? task;

  @override
  State<AddEditTaskScreen> createState() => _AddEditTaskScreenState();
}

class _AddEditTaskScreenState extends State<AddEditTaskScreen> {
  static const double _maxContentWidth = 720;

  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _title;
  late final TextEditingController _description;
  late final TextEditingController _link;
  late TaskCategory _category;
  late Priority _priority;
  DateTime? _due;
  Timer? _ticker;

  bool get _editing => widget.task != null;

  @override
  void initState() {
    super.initState();
    final t = widget.task;
    _title = TextEditingController(text: t?.title ?? '');
    _description = TextEditingController(text: t?.description ?? '');
    _link = TextEditingController(text: t?.link ?? '');
    _category = t?.category ?? TaskCategory.personal;
    _priority = t?.priority ?? Priority.medium;
    _due = t?.dueDate;
    // Met à jour le temps restant affiché.
    _ticker = Timer.periodic(const Duration(seconds: 30), (_) {
      if (mounted && _due != null) setState(() {});
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _title.dispose();
    _description.dispose();
    _link.dispose();
    super.dispose();
  }

  Future<TimeOfDay?> _pickTime(TimeOfDay initial) {
    return showTimePicker(
      context: context,
      initialTime: initial,
      helpText: 'Choisissez l\'heure',
      builder: (ctx, child) => MediaQuery(
        data: MediaQuery.of(ctx).copyWith(alwaysUse24HourFormat: true),
        child: child!,
      ),
    );
  }

  /// Calendrier, puis sélecteur d'heure automatiquement.
  Future<void> _pickDateThenTime() async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: _due ?? now,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 5),
      helpText: 'Choisissez la date',
    );
    if (date == null || !mounted) return;
    final initial = TimeOfDay.fromDateTime(_due ?? now);
    final time = await _pickTime(initial) ?? initial;
    if (!mounted) return;
    setState(() {
      _due = DateTime(date.year, date.month, date.day, time.hour, time.minute);
    });
  }

  Future<void> _pickTimeOnly() async {
    final current = _due;
    if (current == null) return;
    final time = await _pickTime(TimeOfDay.fromDateTime(current));
    if (time == null || !mounted) return;
    setState(() {
      _due = DateTime(
          current.year, current.month, current.day, time.hour, time.minute);
    });
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final task = Task(
      id: widget.task?.id,
      title: _title.text.trim(),
      description: _description.text.trim(),
      link: _link.text.trim(),
      category: _category,
      priority: _priority,
      dueDate: _due,
      done: widget.task?.done ?? false,
    );
    Navigator.pop(context, task);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final due = _due;

    return Scaffold(
      appBar: AppBar(
        title: Text(_editing ? 'Modifier la tâche' : 'Nouvelle tâche'),
      ),
      body: Form(
        key: _formKey,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: _maxContentWidth),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
              children: [
                // Bannière : image ENTIÈRE, hauteur = ratio natif de l'image.
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 250),
                  child: CategoryBanner(
                    key: ValueKey(_category),
                    imagePath: _category.image,
                    label: _category.label,
                    icon: _category.icon,
                    maxWidth: _maxContentWidth,
                  ),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _title,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    labelText: 'Titre *',
                    prefixIcon: Icon(Icons.title),
                  ),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'Le titre est obligatoire'
                      : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _description,
                  minLines: 3,
                  maxLines: 5,
                  decoration: const InputDecoration(
                    labelText: 'Description',
                    alignLabelWithHint: true,
                    prefixIcon: Icon(Icons.notes),
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _link,
                  keyboardType: TextInputType.url,
                  decoration: const InputDecoration(
                    labelText: 'Lien (optionnel)',
                    prefixIcon: Icon(Icons.link),
                  ),
                ),
                const SizedBox(height: 24),
                const _SectionTitle(icon: Icons.category, text: 'Catégorie'),
                const SizedBox(height: 10),
                CategorySelector(
                  value: _category,
                  onChanged: (c) => setState(() => _category = c),
                ),
                const SizedBox(height: 24),
                const _SectionTitle(icon: Icons.flag, text: 'Priorité'),
                const SizedBox(height: 4),
                PrioritySelector(
                  value: _priority,
                  onChanged: (p) => setState(() => _priority = p),
                ),
                const SizedBox(height: 20),
                const _SectionTitle(icon: Icons.event_available, text: 'Échéance'),
                const SizedBox(height: 10),
                Card(
                  child: ListTile(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    leading: const Icon(Icons.calendar_month),
                    title: Text(due == null
                        ? 'Fixer une date'
                        : formatDateTime(due)),
                    subtitle: Text(
                      due == null
                          ? 'Puis choisissez l\'heure'
                          : remainingLabel(due),
                      style: TextStyle(
                        color: due != null && due.isBefore(DateTime.now())
                            ? Colors.red
                            : null,
                      ),
                    ),
                    trailing: due == null
                        ? const Icon(Icons.chevron_right)
                        : Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                tooltip: 'Modifier l\'heure',
                                icon: const Icon(Icons.access_time),
                                onPressed: _pickTimeOnly,
                              ),
                              IconButton(
                                tooltip: 'Supprimer l\'échéance',
                                icon: const Icon(Icons.close),
                                onPressed: () => setState(() => _due = null),
                              ),
                            ],
                          ),
                    onTap: _pickDateThenTime,
                  ),
                ),
                const SizedBox(height: 28),
                FilledButton.icon(
                  onPressed: _save,
                  icon: const Icon(Icons.check),
                  label: Text(_editing ? 'Enregistrer' : 'Ajouter la tâche'),
                ),
                const SizedBox(height: 8),
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(
                    'Annuler',
                    style: TextStyle(color: theme.colorScheme.outline),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 20, color: Theme.of(context).colorScheme.primary),
        const SizedBox(width: 10),
        Text(
          text,
          style: Theme.of(context)
              .textTheme
              .titleMedium
              ?.copyWith(fontWeight: FontWeight.w600),
        ),
      ],
    );
  }
}
