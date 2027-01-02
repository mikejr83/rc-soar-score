import 'package:material_ui/material_ui.dart';
import 'package:soar_score_core/soar_score_core.dart' show F3kAttempts;

import '../../l10n/app_localizations.dart';
import '../../models/round_task.dart';
import '../../services/flight_time_input.dart';
import '../../services/task_text.dart';
import '../../session/score_draft_store.dart';

/// Says that the round's task changed after times were typed, with those times
/// so they can be read while the new ones are entered.
class TaskChangedBanner extends StatelessWidget {
  const TaskChangedBanner({
    required this.replaced,
    required this.round,
    required this.current,
    required this.timeDecimals,
    this.pilotName,
    super.key,
  });

  final ReplacedAttempts replaced;
  final int round;

  /// The task the round has now, null for none.
  final RoundTask? current;
  final int timeDecimals;

  /// The pilot by name, when someone else enters the score.
  final String? pilotName;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l10n = AppLocalizations.of(context);
    final was = replaced.taskCode.substring(0, 1);
    final oldTask = RoundTask.ofCode(replaced.taskCode);
    final now = current?.letter;
    // Two variants of one task differ only in their code.
    final sameLetter = now == was;
    final oldName = sameLetter ? replaced.taskCode : was;
    final newName = sameLetter ? current!.code : now;
    final times = [
      for (final typed in replaced.attempts)
        if (typed.trim().isNotEmpty) _read(oldTask, typed),
    ];
    final pilot = pilotName;
    final body = [
      if (newName == null)
        l10n.taskChangedRemoved(round, oldName)
      else
        l10n.taskChangedNow(round, newName, oldName),
      if (times.isNotEmpty)
        pilot == null
            ? l10n.taskChangedTimesYours(
                times.length,
                oldName,
                joinedList(l10n, times),
              )
            : l10n.taskChangedTimesOther(
                pilot,
                times.length,
                oldName,
                joinedList(l10n, times),
              )
      else if (replaced.wasSent)
        l10n.taskChangedNoTimes(oldName),
      if (newName != null) l10n.taskChangedEnter(newName),
    ].join(' ');
    final style = theme.textTheme.bodyLarge?.copyWith(
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    return Semantics(
      liveRegion: true,
      container: true,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: scheme.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: scheme.onSurface, width: 2),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(Icons.sync_problem),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    replaced.wasSent
                        ? l10n.taskChangedNotSentTitle
                        : l10n.taskChangedTitle,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (replaced.wasSent) ...[
                    const SizedBox(height: 6),
                    Text(
                      pilot == null
                          ? l10n.taskChangedNotSentYours(oldName)
                          : l10n.taskChangedNotSentOther(pilot, oldName),
                      style: style,
                    ),
                  ],
                  const SizedBox(height: 6),
                  Text(body, style: style),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// A typed time as it reads, or the text itself when it is not a time.
  String _read(RoundTask? task, String typed) {
    final seconds = FlightTimeInput.parse(typed, decimals: 3).seconds;
    final rules = task?.rules;
    if (seconds == null || rules == null) return typed;
    return seconds == 0
        ? '0'
        : F3kAttempts(
            rules,
            options: {'fractional_seconds': timeDecimals},
          ).clock(seconds);
  }
}
