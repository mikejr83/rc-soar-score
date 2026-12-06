import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../data/self_score_scope.dart';
import '../l10n/app_localizations.dart';
import '../l10n/re_flight_labels.dart';
import '../models/entry_context.dart';
import '../router.dart';
import '../widgets/entry/score_entry_form.dart';
import '../widgets/loadable_scaffold.dart';
import '../widgets/self_score_app_bar.dart';

/// F5J score entry for one flight: loads the flight's draw and the contest's
/// landing table, then shows the form.
class ScoreEntryPage extends StatelessWidget {
  const ScoreEntryPage({
    required this.contestId,
    required this.pilotId,
    required this.roundId,
    this.flight,
    super.key,
  });

  final String contestId;
  final String pilotId;
  final String roundId;

  /// The flight of the round this page scores: 1 is the original, a
  /// re-flight is higher. Null means the flight the pilot has to score next.
  final int? flight;

  @override
  Widget build(BuildContext context) {
    final repository = context.repository;
    final round = int.tryParse(roundId) ?? 0;
    void goToRound(int target) =>
        context.go(scoreEntryPath(contestId, pilotId, '$target'));
    return LoadableScaffold<EntryContext>(
      load: () =>
          repository.entryContext(contestId, pilotId, round, flight: flight),
      reloadKey: (repository, contestId, pilotId, roundId, flight),
      appBar: (context, data) => SelfScoreAppBar(
        title: data == null
            ? 'Score entry'
            : data.pilotNumber == null
            ? data.pilotName
            : '${data.pilotName}, pilot ${data.pilotNumber}',
        contextLine: data == null
            ? null
            : [
                'Round ${data.round}',
                if (data.reFlight case final reFlight?)
                  AppLocalizations.of(context).reFlightGroup(reFlight)
                else
                  'Group ${data.group}',
                if (data.lane != null) 'Lane ${data.lane}',
              ].join(' · '),
        onBack: () => context.go(pilotPath(contestId, pilotId)),
        backLabel: 'Back to pilot overview',
        actions: data == null || data.round != round
            ? const []
            : [
                IconButton(
                  tooltip: 'Previous round',
                  onPressed: data.round > 1
                      ? () => goToRound(data.round - 1)
                      : null,
                  icon: const Icon(Icons.chevron_left),
                ),
                IconButton(
                  tooltip: 'Next round',
                  onPressed: data.round < data.lastOpenRound
                      ? () => goToRound(data.round + 1)
                      : null,
                  icon: const Icon(Icons.chevron_right),
                ),
              ],
        showAccount: false,
      ),
      // The form keeps its own state, so a new flight gets a new form. While
      // the flight loads, the previous round's data is still here: wait for
      // the right round instead of building the form from it.
      builder: (context, data) =>
          data.round != round || (flight != null && data.flight != flight)
          ? const Center(child: CircularProgressIndicator())
          : !data.formSupported
          ? const _UnsupportedFlight()
          : ScoreEntryForm(
              key: ValueKey((contestId, pilotId, roundId, data.flight)),
              contestId: contestId,
              pilotId: pilotId,
              data: data,
            ),
    );
  }
}

/// Shown when the server asks for scores this form cannot enter yet.
class _UnsupportedFlight extends StatelessWidget {
  const _UnsupportedFlight();

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Text(
        'This kind of flight cannot be scored here yet. Give your score to '
        'the contest director.',
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.bodyLarge,
      ),
    ),
  );
}
