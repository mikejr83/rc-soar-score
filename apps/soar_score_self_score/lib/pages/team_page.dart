import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../data/self_score_scope.dart';
import '../l10n/app_localizations.dart';
import '../models/results_snapshot.dart';
import '../models/team_overview.dart';
import '../router.dart';
import '../widgets/connection_indicator.dart';
import '../widgets/loadable_scaffold.dart';
import '../widgets/preliminary_note.dart';
import '../widgets/self_score_app_bar.dart';
import '../widgets/standings_table.dart';
import '../widgets/team_pilot_tile.dart';

/// The helper's view of their team: who flies next, who needs a score, and
/// where the team stands.
class TeamPage extends StatelessWidget {
  const TeamPage({required this.contestId, super.key});

  final String contestId;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final repository = context.repository;
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    return LoadableScaffold<TeamOverview>(
      load: () => repository.teamOverview(contestId),
      reloadKey: (repository, contestId),
      appBar: (context, data) => SelfScoreAppBar(
        title: l10n.teamOverviewTitle,
        contextLine: data?.contestName,
        onBack: () => context.go(contestsPath),
        backLabel: l10n.accountBackToContests,
        actions: const [ConnectionIndicator()],
      ),
      builder: (context, data) => ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(data.teamName, style: theme.textTheme.headlineMedium),
          const SizedBox(height: 4),
          Text(
            l10n.teamOverviewIntro,
            style: theme.textTheme.bodyMedium?.copyWith(color: muted),
          ),
          const SizedBox(height: 16),
          Text(l10n.teamPilotsHeading, style: theme.textTheme.titleLarge),
          const SizedBox(height: 8),
          for (final pilot in data.pilots) ...[
            TeamPilotTile(
              name: pilot.name,
              pilotNumber: pilot.number,
              flight: pilot.flight,
              justFlown: pilot.justFlown,
              state: pilot.state,
              onTap: () => context.push(pilotPath(contestId, pilot.id)),
              scoreFlight: pilot.scoreFlight,
              onEnterScore: pilot.scoreFlight == null
                  ? null
                  : () => context.push(
                      scoreEntryPath(
                        contestId,
                        pilot.id,
                        '${pilot.scoreFlight!.round}',
                      ),
                    ),
            ),
            const SizedBox(height: 8),
          ],
          if (data.noFurtherFlightDrawn) ...[
            Text(
              l10n.teamNoFurtherFlight,
              key: const ValueKey('team-no-further-flight'),
              style: theme.textTheme.bodyLarge,
            ),
            const SizedBox(height: 8),
          ],
          const SizedBox(height: 2),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.info_outline, size: 18, color: muted),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  l10n.teamIndicatorsNote,
                  style: theme.textTheme.bodyMedium?.copyWith(color: muted),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.teamStandingsHeading,
                    style: theme.textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  StandingsTable(
                    nameHeader: l10n.teamColumn,
                    rows: [for (final line in data.standings) _row(line, l10n)],
                  ),
                  if (data.heldAtRound != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      l10n.teamStandingsHeld(data.heldAtRound!),
                      key: const ValueKey('team-standings-held'),
                      style: theme.textTheme.bodyMedium?.copyWith(color: muted),
                    ),
                  ],
                  if (data.preliminary) ...[
                    const SizedBox(height: 8),
                    const PreliminaryNote(policy: null, showReviewHold: false),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          OutlinedButton(
            onPressed: () => context.push(resultsPath(contestId)),
            child: Text(l10n.teamSeeAllResults),
          ),
        ],
      ),
    );
  }

  StandingsRow _row(StandingLine line, AppLocalizations l10n) => StandingsRow(
    place: line.place,
    name: line.name,
    score: line.score,
    isYou: line.isYou,
    youLabel: l10n.teamYourTeam,
    tied: line.tied,
    reviewPending: line.reviewPending,
  );
}
