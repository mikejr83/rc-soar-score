import 'package:flutter_test/flutter_test.dart';
import 'package:soar_score_core/soar_score_core.dart';

import 'package:soar_score_contest/services/reports/csv_export/flight_details_format.dart';
import 'package:soar_score_contest/services/reports/csv_export/score_export_options.dart';
import 'package:soar_score_contest/services/reports/csv_export/score_export_source.dart';

import '../../../support/matrix_test_support.dart';
import '../../../support/standings_fixtures.dart';

const _options = ScoreExportOptions(
  from: 1,
  requestedTo: 2,
  to: 2,
  lastShown: 2,
  rounds: [1, 2],
  percentage: false,
  raw: false,
  team: false,
  number: false,
  pilotClass: false,
);

/// [slot] with [components] as its official score.
ScoreSlot _with(ScoreSlot slot, Map<String, Object?> components) =>
    ScoreSlot.fromJson({
      ...slot.toJson(),
      'official_score': {
        ...slot.officialScore!.toJson(),
        'components': components,
      },
    });

/// The two-round standings contest with round 1 flown for Task M and round 2
/// for Task D, and the given attempt times for each flight of the rounds.
List<List<String?>> _rows(Map<int, List<double>> timesOfRound) {
  final fixture = StandingsFixture();
  final roundOf = {
    for (final round in fixture.roundResults.values)
      for (final flight in round.flights)
        flight.result.scorePlaceholderId: round.ordinal,
  };
  final scores = ContestScores(
    slots: [
      for (final slot in fixture.scores.slots)
        if (roundOf[slot.placeholder.id] case final round?)
          _with(slot, {
            for (final (i, time) in timesOfRound[round]!.indexed)
              'attempt_${i + 1}_time': time,
          })
        else
          slot,
    ],
    rounds: fixture.scores.rounds,
  );
  final source = ScoreExportSource.of(
    ReportData(
      contest: matrixContest(),
      configuration: matrixConfiguration(const {
        'round_tasks': [
          {'round': 1, 'task': 'M'},
          {'round': 2, 'task': 'D'},
        ],
      }),
      participations: matrixParticipations(),
      participants: matrixProfiles(),
      scores: scores,
      results: fixture.standings[2]!,
      roundResults: [...fixture.roundResults.values],
    ),
    _options,
  );
  return const FlightDetailsFormat(_options).build(source);
}

/// The cells of the first row of [round], by column name.
Map<String, String?> _first(List<List<String?>> rows, int round) {
  final row = rows.skip(1).firstWhere((row) => row[1] == '$round');
  return Map.fromIterables(rows.first.cast<String>(), row);
}

void main() {
  test('a contest with tasks lists every attempt in place of the duration '
      'columns', () {
    final rows = _rows(const {
      1: [200, 0],
      2: [310.5, 100],
    });

    expect(rows.first, [
      'Pilot',
      'Round',
      'Task',
      'Group',
      'Attempt 1 (s)',
      'Attempt 1 counted (s)',
      'Attempt 2 (s)',
      'Attempt 2 counted (s)',
      'Attempt 3 (s)',
      'Attempt 3 counted (s)',
      'Flight raw',
      'Cumulative penalty',
      'Round score',
      'Selected',
      'Place',
      'Total',
    ]);

    // Capped, flown for zero, and not flown all read differently.
    final m = _first(rows, 1);
    expect(m['Task'], 'M');
    expect(m['Attempt 1 (s)'], '200.0');
    expect(m['Attempt 1 counted (s)'], '180.0');
    expect(m['Attempt 2 (s)'], '0.0');
    expect(m['Attempt 2 counted (s)'], '0.0');
    expect(m['Attempt 3 (s)'], isNull);
    expect(m['Attempt 3 counted (s)'], isNull);

    final d = _first(rows, 2);
    expect(d['Task'], 'D');
    expect(d['Attempt 1 (s)'], '310.5');
    expect(d['Attempt 1 counted (s)'], '300.0');
    expect(d['Attempt 2 counted (s)'], '100.0');
  });

  test('times that do not fit the round\'s task are kept, with nothing '
      'counted', () {
    final d = _first(
      _rows(const {
        1: [100],
        2: [50, 60, 70],
      }),
      2,
    );

    expect(d['Attempt 1 (s)'], '50.0');
    expect(d['Attempt 3 (s)'], '70.0');
    expect(d['Attempt 1 counted (s)'], isNull);
  });
}
