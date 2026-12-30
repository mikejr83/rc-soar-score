import 'package:material_ui/material_ui.dart';
import 'package:soar_score_core/soar_score_core.dart';

import '../../l10n/app_localizations.dart';
import '../../services/tasks/round_task_text.dart';
import 'task_letter_badge.dart';
import 'task_note.dart';

/// One round in the task list: its task, what the task's variant sets, a way
/// to change it, and its description when opened.
class TaskRoundRow extends StatelessWidget {
  const TaskRoundRow({
    super.key,
    required this.round,
    required this.task,
    required this.sameAs,
    required this.flyOff,
    required this.fixed,
    required this.showError,
    required this.open,
    required this.onToggle,
    required this.onPick,
    required this.focusNode,
  });

  final int round;

  /// The round's task; `null` when none is chosen.
  final F3kTask? task;

  /// The rounds next to this one that fly the same task.
  final List<int> sameAs;

  /// Whether the task is the one defined for fly-offs.
  final bool flyOff;

  /// Whether the round has scores, so its task can't change.
  final bool fixed;

  /// Whether a missing task is an error rather than just not chosen yet.
  final bool showError;

  /// Whether the description shows.
  final bool open;
  final VoidCallback onToggle;
  final VoidCallback onPick;

  /// The focus of the button that chooses the task.
  final FocusNode focusNode;

  /// Below this width the button goes under the task.
  static const double _wide = 560;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final task = this.task;
    final error = task == null && showError;
    final warning = sameAs.isNotEmpty || flyOff;
    const button = Size(48, 48);

    final action = fixed
        ? Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.lock_outline,
                size: 20,
                color: scheme.onSurfaceVariant,
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text(l10n.taskFixed, style: theme.textTheme.bodyMedium),
              ),
            ],
          )
        : task == null
        ? FilledButton.tonalIcon(
            key: ValueKey('choose-task-$round'),
            focusNode: focusNode,
            style: FilledButton.styleFrom(minimumSize: button),
            onPressed: onPick,
            icon: const Icon(Icons.add),
            label: Text(
              l10n.taskChoose,
              semanticsLabel: l10n.taskChooseLabel(round),
            ),
          )
        : OutlinedButton.icon(
            key: ValueKey('choose-task-$round'),
            focusNode: focusNode,
            style: OutlinedButton.styleFrom(minimumSize: button),
            onPressed: onPick,
            icon: const Icon(Icons.edit_outlined),
            label: Text(
              l10n.taskChange,
              semanticsLabel: l10n.taskChangeLabel(round),
            ),
          );

    final summary = Wrap(
      spacing: 12,
      runSpacing: 4,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(
          task == null ? l10n.taskMissing : taskTitle(l10n, task),
          style: theme.textTheme.bodyLarge?.copyWith(
            fontWeight: task == null ? null : FontWeight.w500,
            color: task == null ? scheme.onSurfaceVariant : null,
          ),
        ),
        if (task != null) _Time(task: task),
      ],
    );

    final toggle = task == null
        ? const SizedBox(width: 48)
        : IconButton(
            key: ValueKey('task-description-$round'),
            constraints: BoxConstraints.tight(button),
            onPressed: onToggle,
            tooltip: open
                ? l10n.taskHideDescription(round)
                : l10n.taskShowDescription(round),
            icon: Icon(open ? Icons.expand_less : Icons.expand_more),
          );

    return Semantics(
      container: true,
      explicitChildNodes: true,
      child: Container(
        decoration: BoxDecoration(
          color: error ? scheme.errorContainer.withValues(alpha: 0.4) : null,
          border: BorderDirectional(
            start: BorderSide(
              width: 4,
              color: error
                  ? scheme.error
                  : warning
                  ? TaskNote.warningColor(context)
                  : Colors.transparent,
            ),
          ),
        ),
        padding: const EdgeInsetsDirectional.fromSTEB(16, 6, 12, 6),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final wide = constraints.maxWidth >= _wide;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    ConstrainedBox(
                      constraints: const BoxConstraints(minWidth: 72),
                      child: Text(
                        l10n.taskRound(round),
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    TaskLetterBadge(letter: task?.letter, muted: fixed),
                    const SizedBox(width: 12),
                    Expanded(child: summary),
                    if (wide) ...[const SizedBox(width: 12), action],
                    const SizedBox(width: 4),
                    toggle,
                  ],
                ),
                if (!wide)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: action,
                    ),
                  ),
                for (final note in [
                  if (error) TaskNote.error(l10n.taskMissingError(round)),
                  if (sameAs.isNotEmpty)
                    TaskNote.warning(
                      l10n.taskSameAs(
                        sameAs.length,
                        roundNumbers(l10n, sameAs),
                      ),
                    ),
                  if (flyOff) TaskNote.warning(l10n.taskFlyOffWarning),
                ])
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: note,
                  ),
                if (open && task != null)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Text(
                      taskDescription(l10n, task),
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// The working time, or the launches of Task C, with an icon.
class _Time extends StatelessWidget {
  const _Time({required this.task});

  final F3kTask task;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final color = theme.colorScheme.onSurfaceVariant;
    return Semantics(
      label: taskTimeSpoken(l10n, task),
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            task.launches == null ? Icons.hourglass_top : Icons.flight_takeoff,
            size: 16,
            color: color,
          ),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              taskTime(l10n, task),
              style: theme.textTheme.bodyMedium?.copyWith(color: color),
            ),
          ),
        ],
      ),
    );
  }
}
