import 'dart:math' show max;

import 'package:soar_score_core/soar_score_core.dart';

import 'scoring_page_data.dart';
import 'scoring_row.dart';

/// How many flights one round counts before and after a pilot retires or is
/// reinstated.
class RoundCountChange {
  const RoundCountChange({
    required this.ordinal,
    required this.before,
    required this.after,
  });

  final int ordinal;
  final int before;
  final int after;
}

/// An entry that sits in a round the pilot would be retired from.
class StrandedEntry {
  const StrandedEntry({
    required this.round,
    required this.group,
    required this.waiting,
  });

  final int round;
  final int group;

  /// True when it is a submission waiting for the director, not official.
  final bool waiting;
}

/// What retiring a pilot from a round on (or taking it back) does to the
/// round counts, worked out from the loaded scores so the confirmation can
/// name it. The server decides the same way: a retired pilot's unscored
/// flights are not missing, and a score already entered still counts.
class RetireImpact {
  const RetireImpact({
    required this.pilot,
    required this.fromRound,
    required this.changes,
    required this.keptScores,
    required this.reinstating,
    this.stranded = const [],
    this.alternative,
  });

  /// The impact of retiring the pilot of [row] from [fromRound] on.
  factory RetireImpact.retire(
    ScoringPageData data,
    ScoringRow row,
    int fromRound,
  ) => RetireImpact._of(data, row, fromRound, reinstating: false);

  /// The impact of taking back the retirement of the pilot of [row], which
  /// holds from its own retirement round on.
  factory RetireImpact.reinstate(ScoringPageData data, ScoringRow row) =>
      RetireImpact._of(
        data,
        row,
        row.pilot.retiredAtRound ?? 1,
        reinstating: true,
      );

  factory RetireImpact._of(
    ScoringPageData data,
    ScoringRow row,
    int fromRound, {
    required bool reinstating,
    bool withAlternative = true,
  }) {
    final changes = <RoundCountChange>[];
    var kept = 0;
    // The last round any entry is in, by the round it is scheduled in (where
    // the page closes it for a retired pilot) or credited to (rule R).
    var lastEntryRound = 0;
    final stranded = <StrandedEntry>[];
    final ordinalById = {for (final r in data.rounds) r.id: r.ordinal};
    for (final round in data.rounds) {
      for (final group in data.groupNumbers(round)) {
        for (final r in data.rowsOf(round, group)) {
          if (r.pilot.participationId != row.pilot.participationId ||
              !r.countsAsScored) {
            continue;
          }
          final credited =
              ordinalById[r.assignment.creditedRoundId] ?? round.ordinal;
          final last = max(credited, round.ordinal);
          if (last > lastEntryRound) lastEntryRound = last;
          if (!reinstating && last >= fromRound) {
            stranded.add(
              StrandedEntry(
                round: round.ordinal,
                group: group,
                waiting: r.hasPendingSubmission,
              ),
            );
          }
        }
      }
    }
    final suggested = PilotRetirementRule.roundAfterLastEntry([lastEntryRound]);
    for (final round in data.rounds) {
      if (round.ordinal < fromRound) continue;
      final rows = [
        for (final group in data.groupNumbers(round))
          ...data.rowsOf(round, group),
      ];
      final before = rows.where((r) => r.isCounted).length;
      final own = rows
          .where((r) => r.pilot.participationId == row.pilot.participationId)
          .toList();
      var after = before;
      for (final flight in own) {
        if (flight.isExcused) {
          // A re-flight was granted for it: it is not counted either way.
          continue;
        } else if (flight.countsAsScored) {
          kept++;
        } else if (reinstating) {
          if (flight.isMissed) after++;
        } else if (!flight.isMissed) {
          after--;
        }
      }
      if (after != before) {
        changes.add(
          RoundCountChange(
            ordinal: round.ordinal,
            before: before,
            after: after,
          ),
        );
      }
    }
    return RetireImpact(
      pilot: row.pilot.name,
      fromRound: fromRound,
      changes: changes,
      keptScores: kept,
      reinstating: reinstating,
      stranded: stranded,
      // Retiring after the last round is not possible: no round is left.
      alternative:
          withAlternative &&
              stranded.isNotEmpty &&
              suggested <= data.rounds.length
          ? RetireImpact._of(
              data,
              row,
              suggested,
              reinstating: false,
              withAlternative: false,
            )
          : null,
    );
  }

  final String pilot;
  final int fromRound;
  final List<RoundCountChange> changes;

  /// Scores already entered, or submitted and waiting, from [fromRound] on;
  /// they stay and still count, as the server counts them.
  final int keptScores;
  final bool reinstating;

  /// Entries (official or waiting) in [fromRound] or later: rule R would
  /// retire the pilot after them. Empty when the choice is fine.
  final List<StrandedEntry> stranded;

  /// The impact of retiring from rule R's round (the round after the pilot's
  /// last entry) instead, when this choice strands entries and a round is
  /// left to retire from, else null.
  final RetireImpact? alternative;

  /// Rule R's round, or null when there is no alternative.
  int? get suggestedRound => alternative?.fromRound;

  /// "Round 3 counts 5 flights instead of 6."
  List<String> get changeLines => [
    for (final change in changes)
      'Round ${change.ordinal} counts ${_flights(change.after)} instead of '
          '${change.before}.',
  ];

  static String _flights(int n) => '$n ${n == 1 ? 'flight' : 'flights'}';
}
