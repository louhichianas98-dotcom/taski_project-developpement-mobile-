import 'package:flutter/material.dart';

import '../models/task.dart';
import '../widgets/category_selector.dart';
import '../widgets/priority_selector.dart';

/// Formulaire de création / modification d'une tâche.
/// Renvoie la [Task] saisie via Navigator.pop.
class AddEditTaskScreen extends StatefulWidget {
  /// Tâche à modifier (null = création).
  final Task? task;

  const AddEditTaskScreen({super.key, this.task});

  @override
  State<AddEditTaskScreen> createState() => _AddEditTaskScreenState();
}

class _AddEditTaskScreenState extends State<AddEditTaskScreen> {
  late final TextEditingController _titleCtrl;
  late final TextEditingController _descCtrl;
  late final TextEditingController _linkCtrl;
  late Priority _priority;
  late TaskCategory _category;
  late bool _isDone;
  DateTime? _dueDate; // date + heure
  String? _titleError;

  bool get _isEditing => widget.task != null;

  @override
  void initState() {
    super.initState();
    final t = widget.task;
    _titleCtrl = TextEditingController(text: t?.title ?? '');
    _descCtrl = TextEditingController(text: t?.description ?? '');
    _linkCtrl = TextEditingController(text: t?.link ?? '');
    _priority = t?.priority ?? Priority.medium;
    _category = t?.category ?? TaskCategory.personal;
    _isDone = t?.isDone ?? false;
    _dueDate = t?.dueDate;
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    _linkCtrl.dispose();
    super.dispose();
  }

  /// Choisit la date, puis enchaîne automatiquement sur le choix de l'heure.
  Future<void> _pickDateThenTime() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _dueDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
      helpText: 'Choisir la date',
    );
    if (date == null || !mounted) return;

    final time = await showTimePicker(
      context: context,
      initialTime: _dueDate != null
          ? TimeOfDay.fromDateTime(_dueDate!)
          : TimeOfDay.now(),
      helpText: 'Choisir l\'heure',
      builder: (ctx, child) => MediaQuery(
        data: MediaQuery.of(ctx).copyWith(alwaysUse24HourFormat: true),
        child: child!,
      ),
    );
    if (!mounted) return;

    final t = time ?? const TimeOfDay(hour: 9, minute: 0);
    setState(() {
      _dueDate = DateTime(date.year, date.month, date.day, t.hour, t.minute);
    });
  }

  /// Modifie uniquement l'heure (une date doit déjà être fixée).
  Future<void> _pickTimeOnly() async {
    if (_dueDate == null) return _pickDateThenTime();
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_dueDate!),
      helpText: 'Choisir l\'heure',
      builder: (ctx, child) => MediaQuery(
        data: MediaQuery.of(ctx).copyWith(alwaysUse24HourFormat: true),
        child: child!,
      ),
    );
    if (time == null || !mounted) return;
    final d = _dueDate!;
    setState(() {
      _dueDate = DateTime(d.year, d.month, d.day, time.hour, time.minute);
    });
  }

  void _save() {
    if (_titleCtrl.text.trim().isEmpty) {
      setState(() => _titleError = 'Le titre est obligatoire');
      return;
    }
    final link = _linkCtrl.text.trim();
    Navigator.pop(
      context,
      Task(
        id: widget.task?.id ??
            DateTime.now().microsecondsSinceEpoch.toString(),
        title: _titleCtrl.text.trim(),
        description: _descCtrl.text.trim(),
        priority: _priority,
        category: _category,
        isDone: _isDone,
        dueDate: _dueDate,
        link: link.isEmpty ? null : link,
      ),
    );
  }

  Widget _sectionTitle(String text, IconData icon) => Padding(
        padding: const EdgeInsets.only(top: 22, bottom: 8),
        child: Row(
          children: [
            Icon(icon, size: 20, color: Theme.of(context).colorScheme.primary),
            const SizedBox(width: 8),
            Text(text,
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.w600)),
          ],
        ),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Modifier la tâche' : 'Nouvelle tâche'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Aperçu de la catégorie choisie
            ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: SizedBox(
                height: 110,
                width: double.infinity,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.asset(_category.image, fit: BoxFit.cover),
                    Positioned(
                      left: 14,
                      bottom: 12,
                      child: Row(
                        children: [
                          Icon(_category.icon, color: Colors.white),
                          const SizedBox(width: 8),
                          Text(
                            _category.label,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 18),
            TextField(
              controller: _titleCtrl,
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(
                labelText: 'Titre *',
                prefixIcon: const Icon(Icons.title_rounded),
                errorText: _titleError,
              ),
              onChanged: (_) {
                if (_titleError != null) setState(() => _titleError = null);
              },
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _descCtrl,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Description',
                prefixIcon: Icon(Icons.notes_rounded),
              ),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _linkCtrl,
              keyboardType: TextInputType.url,
              decoration: const InputDecoration(
                labelText: 'Lien (optionnel)',
                prefixIcon: Icon(Icons.link_rounded),
              ),
            ),

            _sectionTitle('Catégorie', Icons.category_rounded),
            CategorySelector(
              value: _category,
              onChanged: (c) => setState(() => _category = c),
            ),

            _sectionTitle('Priorité', Icons.flag_rounded),
            PrioritySelector(
              value: _priority,
              onChanged: (p) => setState(() => _priority = p),
            ),

            _sectionTitle('Échéance', Icons.event_available_rounded),
            Card(
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.event_rounded),
                    title: Text(_dueDate == null
                        ? 'Fixer une date'
                        : formatDate(_dueDate!)),
                    subtitle: const Text('Puis choisissez l\'heure'),
                    trailing: _dueDate == null
                        ? const Icon(Icons.chevron_right_rounded)
                        : IconButton(
                            tooltip: 'Supprimer l\'échéance',
                            icon: const Icon(Icons.close_rounded),
                            onPressed: () => setState(() => _dueDate = null),
                          ),
                    onTap: _pickDateThenTime,
                  ),
                  const Divider(height: 1),
                  ListTile(
                    enabled: _dueDate != null,
                    leading: const Icon(Icons.schedule_rounded),
                    title: Text(_dueDate == null
                        ? 'Heure'
                        : formatTime(_dueDate!)),
                    subtitle: _dueDate == null
                        ? null
                        : Text(remainingLabel(_dueDate!)),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: _pickTimeOnly,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 8),
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              title: const Text('Tâche terminée'),
              value: _isDone,
              onChanged: (v) => setState(() => _isDone = v ?? false),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Annuler'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: ElevatedButton.icon(
                    onPressed: _save,
                    icon: const Icon(Icons.check_rounded),
                    label: Text(_isEditing ? 'Enregistrer' : 'Ajouter'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
