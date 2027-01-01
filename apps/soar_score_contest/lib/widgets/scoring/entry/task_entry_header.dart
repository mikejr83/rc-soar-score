import 'package:material_ui/material_ui.dart';
import 'package:soar_score_core/soar_score_core.dart';

import '../../../l10n/app_localizations.dart';
import '../../../services/scoring/score_entry_area.dart';
import '../../../services/scoring/time_entry.dart';
import '../../../services/tasks/round_task_text.dart';
import '../../tasks/task_letter_badge.dart';

/// What the round in view is flown for, over the table of scores: the task,
/// which attempts to enter and in what order, and what limits them. A round
/// without a task says why it takes no scores.
///
/// It stays in view while the scores scroll. [dense] draws it smaller, for a
/// short screen. Null from [of] when the discipline has no tasks.
class TaskEntryHeader extends StatelessWidget {
  const TaskEntryHeader._({
    required this.area,
    required this.round,
    required this.fixed,
    required this.onChangeTask,
    required this.dense,
  });

  static Widget? of(
    ScoreEntryArea area, {
    required int round,
    required bool fixed,
    required VoidCallback? onChangeTask,
    required bool dense,
  }) => switch (area) {
    DurationEntryArea() => null,
    AttemptsEntryArea() || NoTaskEntryArea() => TaskEntryHeader._(
      area: area,
      round: round,
      fixed: fixed,
      onChangeTask: onChangeTask,
      dense: dense,
    ),
  };

  final ScoreEntryArea area;

  /// The number of the round the scores count for.
  final int round;

  /// Whether the task can't change, because the round has scores.
  final bool fixed;

  /// Opens the page where the task is chosen, or null when it can't change.
  final VoidCallback? onChangeTask;
  final bool dense;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      container: true,
      child: Container(
        key: const ValueKey('task-entry-header'),
        width: double.infinity,
        padding: EdgeInsets.symmetric(horizontal: 14, vertical: dense ? 6 : 12),
        decoration: BoxDecoration(
          color: scheme.surfaceContainerLow,
          border: Border.all(color: scheme.outlineVariant),
          borderRadius: BorderRadius.circular(12),
        ),
        child: switch (area) {
          final AttemptsEntryArea area => _task(context, area),
          _ => _noTask(context),
        },
      ),
    );
  }

  Widget _noTask(BuildContext context) {
    final theme = Theme.of(context);
    final words = AppLocalizations.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TaskLetterBadge(letter: null, size: dense ? 32 : 48),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                words.scoreNoTaskTitle(round),
                style: theme.textTheme.titleMedium,
              ),
              const SizedBox(height: 2),
              Text(words.scoreNoTaskBody, style: theme.textTheme.bodyMedium),
              if (onChangeTask != null) ...[
                const SizedBox(height: 8),
                FilledButton.icon(
                  key: const ValueKey('score-choose-task'),
                  onPressed: onChangeTask,
                  icon: const Icon(Icons.grid_on, size: 18),
                  label: Text(words.scoreNoTaskAction),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _task(BuildContext context, AttemptsEntryArea area) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final words = AppLocalizations.of(context);
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: scheme.onSurfaceVariant,
    );
    final working = area.workingTimeSeconds;
    final facts = [
      (words.scoreTaskMost, _most(words, area)),
      (
        words.scoreTaskWorking,
        working == null ? words.scoreTaskWorkingNone : TimeEntry.clock(working),
      ),
      if (working == null)
        (words.scoreTaskLongest, TimeEntry.clock(area.longestSeconds)),
      (
        words.scoreTaskTotal,
        working == null
            ? words.scoreTaskTotalNone
            : words.scoreTaskTotalLimit(TimeEntry.clock(working)),
      ),
    ];
    final Widget? state = fixed
        ? Row(
            key: const ValueKey('score-task-fixed'),
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.lock_outline,
                size: 16,
                color: scheme.onSurfaceVariant,
              ),
              const SizedBox(width: 4),
              Flexible(child: Text(words.scoreTaskFixed, style: muted)),
            ],
          )
        : onChangeTask == null
        ? null
        : TextButton(
            key: const ValueKey('score-change-task'),
            onPressed: onChangeTask,
            child: Text(words.scoreTaskChange),
          );
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TaskLetterBadge(letter: area.task.letter, size: dense ? 32 : 48),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 12,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    words.scoreTaskEyebrow(round, taskTitle(words, area.task)),
                    key: const ValueKey('score-task-title'),
                    style: theme.textTheme.labelLarge,
                  ),
                  ?state,
                ],
              ),
              Text(
                _instruction(words, area),
                key: const ValueKey('score-task-instruction'),
                style: dense
                    ? theme.textTheme.titleSmall
                    : theme.textTheme.titleMedium?.copyWith(fontSize: 18),
              ),
              SizedBox(height: dense ? 2 : 6),
              Wrap(
                spacing: 16,
                runSpacing: 2,
                children: [
                  for (final (label, value) in facts)
                    Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(text: '$label: ', style: muted),
                          TextSpan(
                            text: value,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
              if (area.isCredited)
                Padding(
                  padding: EdgeInsets.only(top: dense ? 2 : 6),
                  child: Text(
                    words.scoreTaskPokerHint,
                    key: const ValueKey('score-poker-hint'),
                    style: theme.textTheme.bodySmall,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  static String _instruction(AppLocalizations words, AttemptsEntryArea area) {
    final count = area.attemptCount;
    return switch (area.task.selection) {
      F3kSelection.last => words.scoreTaskEnterLast(count),
      F3kSelection.longest => words.scoreTaskEnterLongest(count),
      F3kSelection.all when count == 1 => words.scoreTaskEnterOnly,
      F3kSelection.all => words.scoreTaskEnterAll(count),
      F3kSelection.targets => words.scoreTaskEnterTargets,
    };
  }

  static String _most(AppLocalizations words, AttemptsEntryArea area) {
    final most = area.task.attemptMaxSeconds;
    if (most == null) return words.scoreTaskMostTarget;
    if (area.matchesByLength) return most.map(TimeEntry.clock).join(', ');
    return area.hasLadder
        ? words.scoreTaskMostRising(
            TimeEntry.clock(most.first),
            TimeEntry.clock(most.last),
          )
        : TimeEntry.clock(most.first);
  }
}
