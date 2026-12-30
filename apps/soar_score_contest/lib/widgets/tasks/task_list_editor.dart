import 'dart:async';
import 'dart:math';

import 'package:flutter/semantics.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soar_score_core/soar_score_core.dart';

import '../../l10n/app_localizations.dart';
import '../../services/tasks/round_task_rules.dart';
import '../../services/tasks/round_task_text.dart';
import '../../services/tasks/task_suggester.dart';
import '../new_contest/setting_row.dart';
import '../new_contest/wizard_confirm_dialog.dart';
import 'task_picker_dialog.dart';
import 'task_round_row.dart';

/// Chooses the task of each round of an F3K contest: one row per round, and
/// Suggest tasks to fill the empty ones.
///
/// It only edits [tasks]; the number of rounds comes from its parent, which can
/// leave out the first ones with [firstRound]. Those still count for warnings
/// and suggestions. Rounds
/// in [fixedRounds] have scores, so their task is shown but can't change.
/// Warnings never block. A parent that needs a complete list sets
/// [showErrors] once the director tried to continue, and can move to a round
/// with [TaskListEditorState.focusRound].
class TaskListEditor extends StatefulWidget {
  const TaskListEditor({
    super.key,
    required this.rounds,
    required this.tasks,
    required this.onChanged,
    this.firstRound = 1,
    this.fixedRounds = const {},
    this.showErrors = false,
    this.random,
  });

  /// The last round of the list, and so how many rounds the contest has.
  final int rounds;

  /// The first round of the list.
  final int firstRound;

  /// The tasks chosen so far, by round number.
  final Map<int, F3kTask> tasks;

  /// Called with the tasks that changed, by round number.
  final ValueChanged<Map<int, F3kTask>> onChanged;

  final Set<int> fixedRounds;

  /// Whether a round without a task is shown as an error.
  final bool showErrors;

  /// Makes suggestions repeatable in tests.
  final Random? random;

  @override
  State<TaskListEditor> createState() => TaskListEditorState();
}

class TaskListEditorState extends State<TaskListEditor> {
  late final TaskSuggester _suggester = TaskSuggester(widget.random);
  final Map<int, FocusNode> _focus = {};
  final Set<int> _open = {};

  @override
  void dispose() {
    for (final node in _focus.values) {
      node.dispose();
    }
    super.dispose();
  }

  FocusNode _focusOf(int round) => _focus.putIfAbsent(round, FocusNode.new);

  /// Moves focus to the button that chooses the task of [round].
  void focusRound(int round) {
    final node = _focusOf(round)..requestFocus();
    if (node.context case final row?) {
      unawaited(Scrollable.ensureVisible(row, alignment: 0.5));
    }
  }

  Future<void> _pick(int round) async {
    final picked = await showTaskPicker(
      context,
      round: round,
      rounds: widget.rounds,
      tasks: widget.tasks,
    );
    if (picked != null && mounted) {
      widget.onChanged({round: picked});
    }
  }

  Future<void> _suggest() async {
    final fillable = _fillable;
    if (fillable.isNotEmpty) {
      _apply(fillable);
      return;
    }
    final l10n = AppLocalizations.of(context);
    final replace = _replaceable;
    final flyOff = [
      for (var round = widget.firstRound; round <= widget.rounds; round++)
        if (!replace.contains(round) && !widget.fixedRounds.contains(round))
          round,
    ];
    final fixed = [
      for (var round = widget.firstRound; round <= widget.rounds; round++)
        if (widget.fixedRounds.contains(round)) round,
    ];
    final confirmed = await showWizardConfirmDialog(
      context,
      icon: Icons.casino_outlined,
      title: l10n.taskReplaceTitle(replace.length),
      body: l10n.taskReplaceBody(replace.length, roundNumbers(l10n, replace)),
      items: [
        if (flyOff.isNotEmpty)
          WizardConfirmItem(
            Icons.check,
            l10n.taskReplaceKeepsFlyOff(
              flyOff.length,
              roundNumbers(l10n, flyOff),
            ),
          ),
        if (fixed.isNotEmpty)
          WizardConfirmItem(
            Icons.lock_outline,
            l10n.taskReplaceKeepsFixed(fixed.length, roundNumbers(l10n, fixed)),
          ),
      ],
      cancelLabel: l10n.taskReplaceCancel,
      confirmLabel: l10n.taskReplaceConfirm,
    );
    if (confirmed && mounted) {
      _apply(replace);
    }
  }

  /// The rounds Suggest tasks fills: those without a task that can get one.
  List<int> get _fillable => [
    for (final round in TaskSuggester.emptyRounds(widget.rounds, widget.tasks))
      if (round >= widget.firstRound && !widget.fixedRounds.contains(round))
        round,
  ];

  List<int> get _replaceable => [
    for (final round in TaskSuggester.replaceableRounds(
      widget.rounds,
      widget.tasks,
      fixed: widget.fixedRounds,
    ))
      if (round >= widget.firstRound) round,
  ];

  void _apply(List<int> open) {
    // Only this contest's rounds count: a hidden task is not a neighbour.
    final suggested = _suggester.suggest(open, {
      for (final MapEntry(key: round, value: task) in widget.tasks.entries)
        if (round <= widget.rounds) round: task,
    });
    widget.onChanged(suggested);
    unawaited(
      SemanticsService.sendAnnouncement(
        View.of(context),
        AppLocalizations.of(context).taskSuggested(suggested.length),
        Directionality.of(context),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final rounds = widget.rounds;
    final first = widget.firstRound;
    final partial = first > 1;
    final shown = rounds - first + 1;
    final empty = TaskSuggester.emptyRounds(
      rounds,
      widget.tasks,
    ).where((round) => round >= first).length;
    final before = widget.tasks[first - 1];
    final warnings = RoundTaskWarnings.of(rounds, widget.tasks);
    final fixed = widget.fixedRounds
        .where((round) => round >= first && round <= rounds)
        .length;
    final status = [
      if (empty > 0)
        l10n.taskListStatus(shown - empty, shown, empty)
      else
        partial ? l10n.taskListRangeComplete : l10n.taskListComplete,
      if (fixed > 0) l10n.taskListFixedCount(fixed),
    ].join(' · ');
    final again = _fillable.isEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 16,
            runSpacing: 12,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    partial
                        ? l10n.taskListRange(shown, first, rounds)
                        : l10n.taskListTitle(rounds),
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  Text(
                    status,
                    key: const ValueKey('task-list-status'),
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              OutlinedButton.icon(
                key: const ValueKey('suggest-tasks'),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(48, 48),
                ),
                onPressed: again && _replaceable.isEmpty
                    ? null
                    : () => unawaited(_suggest()),
                icon: Icon(again ? Icons.refresh : Icons.casino_outlined),
                label: Text(again ? l10n.taskSuggestAgain : l10n.taskSuggest),
              ),
            ],
          ),
        ),
        for (final note in [
          if (empty == shown)
            SettingNote.info(Icons.info_outline, l10n.taskListEmptyHint),
          if (warnings.tooFewRounds)
            SettingNote.warning(
              Icons.warning_amber,
              l10n.taskTooFewRounds,
              l10n.taskTooFewRoundsBody,
            ),
          if (warnings.tooFewDifferent)
            SettingNote.warning(
              Icons.warning_amber,
              l10n.taskTooFewDifferent(warnings.differentTasks, rounds),
              l10n.taskTooFewDifferentBody,
            ),
        ])
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
            child: SettingNoteBox(note: note),
          ),
        if (before != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
            child: Text(
              l10n.taskListBefore(first - 1, taskTitle(l10n, before)),
              key: const ValueKey('task-list-before'),
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ),
        for (var round = first; round <= rounds; round++) ...[
          Divider(height: 1, color: scheme.outlineVariant),
          TaskRoundRow(
            key: ValueKey('task-round-$round'),
            round: round,
            task: widget.tasks[round],
            sameAs: warnings.repeats[round] ?? const [],
            flyOff: warnings.flyOffRounds.contains(round),
            fixed: widget.fixedRounds.contains(round),
            showError: widget.showErrors,
            open: _open.contains(round),
            onToggle: () => setState(() {
              if (!_open.remove(round)) {
                _open.add(round);
              }
            }),
            onPick: () => unawaited(_pick(round)),
            focusNode: _focusOf(round),
          ),
        ],
      ],
    );
  }
}
