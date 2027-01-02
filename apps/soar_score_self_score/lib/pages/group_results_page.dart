import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../data/self_score_scope.dart';
import '../models/group_results.dart';
import '../l10n/app_localizations.dart';
import '../l10n/re_flight_labels.dart';
import '../models/pilot_round.dart';
import '../router.dart';
import '../widgets/attempts_result_table.dart';
import '../widgets/group_result_tile.dart';
import '../widgets/loadable_scaffold.dart';
import '../widgets/preliminary_note.dart';
import '../widgets/self_score_app_bar.dart';
import '../widgets/status_chip.dart';
import '../widgets/tasks/task_name_button.dart';

/// Preliminary results for the group a pilot flew in, shown after a score is
/// entered. Participant submissions show as they arrive.
class GroupResultsPage extends StatelessWidget {
  const GroupResultsPage({
    required this.contestId,
    required this.pilotId,
    required this.roundId,
    this.flight,
    this.now,
    super.key,
  });

  final String contestId;
  final String pilotId;
  final String roundId;

  /// The flight of the round whose group is shown: 1 is the original, a
  /// re-flight is higher. Null shows the group of the flight that counts.
  final int? flight;
  final DateTime Function()? now;

  @override
  Widget build(BuildContext context) {
    final repository = context.repository;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final muted = scheme.onSurfaceVariant;
    final labelStyle = theme.textTheme.bodySmall?.copyWith(
      color: muted,
      fontWeight: FontWeight.w600,
    );
    return LoadableScaffold<GroupResults>(
      allowRefresh: true,
      now: now ?? DateTime.now,
      load: () => repository.groupResults(
        contestId,
        pilotId,
        int.tryParse(roundId) ?? 0,
        flight: flight,
      ),
      reloadKey: (repository, contestId, pilotId, roundId, flight),
      appBar: (context, data) => SelfScoreAppBar(
        title: data == null
            ? 'Group results'
            : data.isReFlightGroup
            ? '${AppLocalizations.of(context).reFlightGroupHeading(data.sourceGroup!, data.reFlightNumber!)} results'
            : 'Group ${data.group} results',
        contextLine: data == null
            ? null
            : '${data.contestName} · Round ${data.round}',
        // Back to wherever the pilot came from: the score entry form, or the
        // pilot overview when it was opened by Flight Results.
        onBack: () => context.canPop()
            ? context.pop()
            : context.go(pilotPath(contestId, pilotId)),
        showAccount: false,
      ),
      builder: (context, data) => ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      if (data.preliminary) ...[
                        const StatusChip(
                          label: 'Preliminary',
                          icon: Icons.pending_outlined,
                        ),
                        const SizedBox(width: 8),
                      ],
                      Expanded(
                        child: Text(
                          AppLocalizations.of(context).resultsRefreshHint,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: muted,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  if (data.task case final task?) ...[
                    TaskNameButton(task: task),
                    Text(
                      AppLocalizations.of(context).groupTaskExplained,
                      style: theme.textTheme.bodySmall?.copyWith(color: muted),
                    ),
                  ] else
                    Text(
                      'Time, height and landing are the values entered for each '
                      'flight. Raw is the score before normalising; Score is the '
                      'flight score that counts. A dash means no value yet.',
                      style: theme.textTheme.bodySmall?.copyWith(color: muted),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          OutlinedButton(
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(48),
              side: BorderSide(color: scheme.onSurface, width: 1.5),
              padding: const EdgeInsets.symmetric(horizontal: 14),
            ),
            onPressed: () => context.push(
              resultsPath(contestId, asOfRound: data.latestRound),
            ),
            child: Row(
              children: [
                const Icon(Icons.leaderboard_outlined, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Overall results as of round ${data.latestRound}',
                  ),
                ),
                Icon(Icons.chevron_right, color: muted),
              ],
            ),
          ),
          const SizedBox(height: 12),
          if (data.task case final task?)
            AttemptsResultTable(results: data, task: task)
          else
            // The table scrolls sideways on a narrow screen so the columns stay
            // aligned; it sits still on a wide one.
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      SizedBox(
                        width: GroupResultColumns.name,
                        child: Text('Pilot and flight', style: labelStyle),
                      ),
                      const SizedBox(width: GroupResultColumns.gap),
                      _heading('Time', GroupResultColumns.time, labelStyle),
                      _heading('Height', GroupResultColumns.height, labelStyle),
                      _heading(
                        'Landing',
                        GroupResultColumns.landing,
                        labelStyle,
                      ),
                      if (data.hasNoLandingBonus)
                        _heading(
                          AppLocalizations.of(context).groupNoBonusColumn,
                          GroupResultColumns.noBonus,
                          labelStyle,
                        ),
                      _heading('Raw', GroupResultColumns.raw, labelStyle),
                      _heading('Score', GroupResultColumns.score, labelStyle),
                    ],
                  ),
                  const SizedBox(height: 6),
                  for (final row in data.rows)
                    GroupResultTile(
                      row: row,
                      noBonusColumn: data.hasNoLandingBonus,
                    ),
                ],
              ),
            ),
          if (data.hasIndicators) ...[
            const SizedBox(height: 16),
            for (final indicator in RoundIndicator.values)
              if (data.rows.any((row) => row.indicator == indicator))
                Text(
                  AppLocalizations.of(context).indicatorLegend(indicator),
                  style: theme.textTheme.bodySmall?.copyWith(color: muted),
                ),
          ],
          const SizedBox(height: 16),
          if (data.preliminary)
            PreliminaryNote(
              policy: data.policy,
              showReviewHold: data.hasReviewHold,
            ),
        ],
      ),
    );
  }
}

/// One heading over a column, matching the width its cells use.
Widget _heading(String label, double width, TextStyle? style) {
  return SizedBox(
    width: width,
    child: Text(label, textAlign: TextAlign.right, style: style),
  );
}
