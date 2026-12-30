import 'package:material_ui/material_ui.dart';
import 'package:soar_score_core/soar_score_core.dart';

import '../../l10n/app_localizations.dart';
import '../../services/tasks/round_task_rules.dart';
import '../../services/tasks/round_task_text.dart';
import 'task_letter_badge.dart';
import 'task_note.dart';

/// Asks which task [round] flies. Returns it, or `null` when cancelled.
///
/// [tasks] are the tasks of all [rounds], to say which are already used.
Future<F3kTask?> showTaskPicker(
  BuildContext context, {
  required int round,
  required int rounds,
  required Map<int, F3kTask> tasks,
}) => showDialog<F3kTask>(
  context: context,
  builder: (context) =>
      TaskPickerDialog(round: round, rounds: rounds, tasks: tasks),
);

/// The 14 F3K tasks with what each asks for, and the variants of the chosen
/// one. Times can only be picked, never typed: the rules define them.
class TaskPickerDialog extends StatefulWidget {
  const TaskPickerDialog({
    super.key,
    required this.round,
    required this.rounds,
    required this.tasks,
  });

  final int round;
  final int rounds;
  final Map<int, F3kTask> tasks;

  @override
  State<TaskPickerDialog> createState() => _TaskPickerDialogState();
}

class _TaskPickerDialogState extends State<TaskPickerDialog> {
  late F3kTask? _picked = widget.tasks[widget.round];
  final GlobalKey _current = GlobalKey();

  @override
  void initState() {
    super.initState();
    // Changing a task starts at the one the round has now.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_current.currentContext case final tile?) {
        Scrollable.ensureVisible(tile, alignment: 0.3);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final picked = _picked;
    final started = widget.tasks[widget.round]?.letter;
    return Dialog(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720, maxHeight: 760),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Semantics(
                    header: true,
                    child: Text(
                      l10n.taskPickerTitle(widget.round),
                      style: theme.textTheme.headlineSmall,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    l10n.taskPickerIntro(widget.round),
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            Divider(height: 1, color: scheme.outlineVariant),
            Flexible(
              child: SingleChildScrollView(
                child: RadioGroup<String>(
                  groupValue: picked?.letter,
                  onChanged: (letter) =>
                      setState(() => _picked = f3kTasksByLetter[letter]!.first),
                  child: Column(
                    children: [
                      for (final variants in f3kTasksByLetter.values)
                        KeyedSubtree(
                          key: variants.first.letter == started
                              ? _current
                              : null,
                          child: _option(l10n, variants),
                        ),
                    ],
                  ),
                ),
              ),
            ),
            Divider(height: 1, color: scheme.outlineVariant),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 12, 24, 20),
              child: Wrap(
                alignment: WrapAlignment.end,
                spacing: 8,
                runSpacing: 8,
                children: [
                  TextButton(
                    style: TextButton.styleFrom(
                      minimumSize: const Size(48, 48),
                    ),
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text(l10n.cancelButton),
                  ),
                  FilledButton(
                    key: const ValueKey('use-task'),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(48, 48),
                    ),
                    onPressed: picked == null
                        ? null
                        : () => Navigator.of(context).pop(picked),
                    child: Text(l10n.taskUse),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _option(AppLocalizations l10n, List<F3kTask> variants) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final letter = variants.first.letter;
    final selected = _picked?.letter == letter;
    final shown = selected ? _picked! : variants.first;
    final muted = theme.textTheme.bodyMedium?.copyWith(
      color: scheme.onSurfaceVariant,
    );
    final used = [
      for (var round = 1; round <= widget.rounds; round++)
        if (round != widget.round && widget.tasks[round]?.letter == letter)
          round,
    ];
    final next = [
      for (final round in used)
        if ((round - widget.round).abs() == 1) round,
    ];
    return ColoredBox(
      color: selected ? scheme.secondaryContainer : Colors.transparent,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Material(
            type: MaterialType.transparency,
            child: RadioListTile<String>(
              key: ValueKey('task-option-$letter'),
              value: letter,
              contentPadding: const EdgeInsets.symmetric(horizontal: 16),
              secondary: TaskLetterBadge(letter: letter, muted: !selected),
              title: Text(taskTitle(l10n, shown)),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(taskTimeChoices(l10n, variants), style: muted),
                  const SizedBox(height: 4),
                  Text(taskDescription(l10n, shown), style: muted),
                  if (next.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: TaskNote.warning(
                        l10n.taskSameAs(next.length, roundNumbers(l10n, next)),
                      ),
                    ),
                  if (used.isNotEmpty || letter == f3kFlyOffLetter)
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        children: [
                          if (used.isNotEmpty)
                            _Tag(
                              icon: Icons.history,
                              text: l10n.taskUsedIn(
                                used.length,
                                roundNumbers(l10n, used),
                              ),
                            ),
                          if (letter == f3kFlyOffLetter)
                            _Tag(
                              icon: Icons.emoji_events_outlined,
                              text: l10n.taskForFlyOffs,
                            ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
          if (selected && variants.length > 1)
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(72, 0, 24, 12),
              child: Semantics(
                container: true,
                label: l10n.taskVariant,
                explicitChildNodes: true,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ExcludeSemantics(
                      child: Text(
                        l10n.taskVariant,
                        style: theme.textTheme.labelLarge,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Wrap(
                      spacing: 8,
                      children: [
                        for (final variant in variants)
                          ChoiceChip(
                            key: ValueKey('task-variant-${variant.code}'),
                            materialTapTargetSize: MaterialTapTargetSize.padded,
                            label: Text(taskTime(l10n, variant)),
                            selected: variant == _picked,
                            onSelected: (_) =>
                                setState(() => _picked = variant),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// A mark on a task, by icon and words. It wraps, because a club contest may
/// use one task in many rounds.
class _Tag extends StatelessWidget {
  const _Tag({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: scheme.onSurfaceVariant),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              text,
              style: theme.textTheme.labelMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
