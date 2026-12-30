import 'package:material_ui/material_ui.dart';
import 'package:soar_score_core/soar_score_core.dart';

import '../../l10n/app_localizations.dart';
import '../../services/tasks/round_task_text.dart';

/// Rounds and their tasks as short lines, for the forms and confirmations of
/// the matrix page: `Round 5   D: Two flights only (10:00)`.
class TaskLines extends StatelessWidget {
  const TaskLines({super.key, required this.tasks, this.color});

  /// The tasks by round number; `null` for a round without one.
  final Map<int, F3kTask?> tasks;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final style = TextStyle(color: color);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 4,
      children: [
        for (final MapEntry(key: round, value: task) in tasks.entries)
          MergeSemantics(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 8,
              children: [
                ConstrainedBox(
                  constraints: const BoxConstraints(minWidth: 72),
                  child: Text(
                    l10n.taskRound(round),
                    style: style.copyWith(fontWeight: FontWeight.w500),
                  ),
                ),
                Expanded(
                  child: Text(
                    task == null
                        ? l10n.taskMissing
                        : '${taskTitle(l10n, task)} (${taskTime(l10n, task)})',
                    style: style,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
