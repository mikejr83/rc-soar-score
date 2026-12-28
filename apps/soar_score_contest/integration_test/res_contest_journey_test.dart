import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:soar_score_contest/services/scoring/scoring_row.dart';
import 'package:soar_score_contest/services/reports/standings/standings_table.dart';
import 'package:soar_score_contest/widgets/reports/standings/standings_table_view.dart';

import 'journey/journey.dart';
import 'journey/scoring_steps.dart';
import 'support/configuration_fields.dart';
import 'support/interact.dart';
import 'support/launch_app.dart';
import 'support/open_demo_contest.dart';
import 'support/pump_until_gone.dart';
import 'support/wizard_steps.dart';

/// F3L and F5L, each from the wizard to corrected standings: a one-round
/// contest the director draws, scores by hand, corrects and ranks.
///
/// Both classes share one launch, because they share one scoring model and
/// every test file costs a full launch. The flow is not part of the lifecycle
/// journey: that one is F5J specific, and its scoring steps type a launch
/// height, which neither class scores. See "Standalone files" in
/// `apps/soar_score_contest/AGENTS.md`.
///
/// The expected scores come from the worked examples in
/// `plan/business-requirements/disciplines/f3l.md` and `f5l.md`.
void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('F3L and F5L contests: create, draw, score, correct, rank', (
    tester,
  ) async {
    final journey = Journey(tester, binding);
    await journey.phase(1, 'Start', () async {
      await journey.step('Launch the app', () => openMainPage(tester));
    });
    for (final (index, contest) in _contests.indexed) {
      await _runContest(journey, 2 + 4 * index, contest);
    }
    journey.finish();
  }, timeout: const Timeout(Duration(minutes: 10)));
}

/// One flight as the director enters it. [status] is the switch turned on:
/// `late` keeps the time, every other one is a zero without a time. [landing]
/// is typed as table points.
typedef _Flight = ({String? time, String? landing, String? status});

class _ResContest {
  const _ResContest({
    required this.discipline,
    required this.maximum,
    required this.switches,
    required this.absent,
    required this.flights,
    required this.zero,
    required this.zeroText,
    required this.scores,
    required this.corrected,
    required this.correction,
    required this.correctedScores,
  });

  final String discipline;

  /// The maximum flight time as the configuration page shows it.
  final String maximum;

  /// The switches the row offers, and the ones it must not.
  final List<String> switches;
  final List<String> absent;

  final Map<String, _Flight> flights;

  /// The pilot with the zero, and what the history calls it.
  final String zero;
  final String zeroText;

  /// The expected contest scores, best first, before the correction.
  final Map<String, int> scores;

  /// The pilot whose score is corrected, to what, and the scores after it.
  final String corrected;
  final _Flight correction;
  final Map<String, int> correctedScores;

  String get name => 'E2E $discipline 2026';
}

const _avery = 'Avery Brooks';
const _blake = 'Blake Castillo';
const _casey = 'Casey Dunn';
const _devon = 'Devon Ellis';
const _emery = 'Emery Foster';

const _contests = [
  // Raw scores, two points for each counted second plus the landing:
  // Avery  6:04, 4 s over, counts as 356 s: 712 + 100 = 812
  // Blake  5:55:                            710 +  96 = 806
  // Casey  7:30, 90 s over, counts as 270 s: 540 + 90 = 630
  // Devon  5:00, landed late:                600 +  0 = 600
  // Emery  over 30 seconds late:                          0
  // Corrected, Avery flew 7:04, counts as 296 s: 592 + 100 = 692.
  _ResContest(
    discipline: 'F3L',
    maximum: '6:00',
    switches: ['late', 'oob', 'over30'],
    absent: ['limiter', 'overflight', 'restart', 'noalt'],
    flights: {
      _avery: (time: '604', landing: '100', status: null),
      _blake: (time: '555', landing: '96', status: null),
      _casey: (time: '730', landing: '90', status: null),
      _devon: (time: '500', landing: null, status: 'late'),
      _emery: (time: null, landing: null, status: 'over30'),
    },
    zero: _emery,
    zeroText: 'Over 30 seconds late',
    scores: {_avery: 1000, _blake: 993, _casey: 776, _devon: 739, _emery: 0},
    corrected: _avery,
    correction: (time: '704', landing: '100', status: null),
    correctedScores: {
      _blake: 1000,
      _avery: 859,
      _casey: 782,
      _devon: 744,
      _emery: 0,
    },
  ),
  // Avery  6:30:                            780 +  99 = 879
  // Blake  6:37, 7 s over, counts as 383 s: 766 +  91 = 857
  // Casey  6:12:                            744 + 100 = 844
  // Devon  launch limiter invalid:                        0
  // Corrected, the limiter was right: 6:30, 780 + 100 = 880.
  _ResContest(
    discipline: 'F5L',
    maximum: '6:30',
    switches: ['late', 'oob', 'over30', 'limiter'],
    absent: ['overflight', 'restart', 'noalt'],
    flights: {
      _avery: (time: '630', landing: '99', status: null),
      _blake: (time: '637', landing: '91', status: null),
      _casey: (time: '612', landing: '100', status: null),
      _devon: (time: null, landing: null, status: 'limiter'),
    },
    zero: _devon,
    zeroText: 'Launch limiter invalid',
    scores: {_avery: 1000, _blake: 975, _casey: 960, _devon: 0},
    corrected: _devon,
    correction: (time: '630', landing: '100', status: null),
    correctedScores: {_devon: 1000, _avery: 999, _blake: 974, _casey: 959},
  ),
];

Finder _key(String key) => find.byKey(ValueKey(key));

/// The four phases of one contest, numbered from [first].
Future<void> _runContest(
  Journey journey,
  int first,
  _ResContest contest,
) async {
  final tester = journey.tester;
  final discipline = contest.discipline;

  Future<void> inContest(Future<void> Function() body) async {
    await goToMainPage(tester);
    await openContest(tester, contest.name);
    await body();
  }

  await journey.phase(first, '$discipline: create', () async {
    await journey.step('$discipline: fill the wizard and create', () async {
      await goToMainPage(tester);
      await openWizard(tester);
      await enterWizardDetails(tester, contest.name);
      await enterIn(tester, _key('contest-city'), 'Golden');
      await enterIn(tester, _key('contest-region'), 'CO');
      await wizardPrimary(tester);

      await pumpUntilStep(tester, 'Discipline');
      await tapVisible(tester, _key('discipline-$discipline'));
      await wizardPrimary(tester);

      // Participant options: none (no teams, classes or roles).
      await pumpUntilStep(tester, 'Participant options');
      await wizardPrimary(tester);

      await pumpUntilStep(tester, 'Participants');
      for (final name in contest.flights.keys) {
        await addWizardPilot(tester, name);
      }
      await wizardPrimary(tester);

      await pumpUntilStep(tester, 'Scoring & publication');
      await wizardPrimary(tester);

      await pumpUntilStep(tester, 'Draw options');
      await enterIn(tester, fieldWithKey('groups-per-round'), '1');
      await enterIn(tester, fieldWithKey('preliminary-rounds'), '1');
      await wizardPrimary(tester);

      await pumpUntilStep(tester, 'Summary & create');
      expect(_key('wizard-blocked-reason'), findsNothing);
      await wizardCreateOnly(tester);
      // The wizard's summary has the label too: wait until Create has left it.
      await pumpUntilGone(tester, _key('summary-Details'));
      await pumpUntilFound(tester, find.text('Scoring pilots'));
      expect(
        configurationCount(tester, 'Scoring pilots'),
        contest.flights.length,
      );
    });
  });

  await journey.phase(first + 1, '$discipline: draw', () async {
    await journey.step(
      '$discipline: the class defaults are in the configuration',
      () => inContest(() async {
        await openConfiguration(tester);
        expect(_textOf(tester, 'field-d_target_time'), contest.maximum);
        expect(_textOf(tester, 'field-d_working_time'), '9:00');
        expect(radioValue(tester, 'group_score_mode'), 'Normalized');
        // Scores count as soon as the director saves them.
        await tapRadio(tester, 'scores_become_official', 'Manually');
        await tapVisible(
          tester,
          find.widgetWithText(FilledButton, 'Save configuration'),
        );
        await pumpUntilFound(
          tester,
          find.textContaining('Configuration saved as revision'),
        );
      }),
    );

    await journey.step(
      '$discipline: draw the one-round matrix',
      () => inContest(() async {
        await tapRail(tester, 'Matrix');
        await pumpUntilFound(tester, find.text('No matrix drawn yet'));
        await tapVisible(tester, _key('draw-button'));
        await pumpUntilFound(tester, find.text('Draw the matrix?'));
        await tester.tap(_key('confirm-draw'));
        await pumpUntilFound(tester, _key('fairness-score'));
        expect(find.text('Round 1'), findsOneWidget);
      }),
    );
  });

  await journey.phase(first + 2, '$discipline: score', () async {
    await journey.step(
      '$discipline: the form offers the switches of the class only',
      () => inContest(() async {
        await openRoundGroup(tester, 1, 1);
        final row = await _row(tester, contest.flights.keys.first);
        final id = row.id.value;
        await _openRow(tester, row);
        for (final name in contest.switches) {
          expect(_key('score-$name-$id'), findsOneWidget, reason: name);
        }
        for (final name in contest.absent) {
          expect(_key('score-$name-$id'), findsNothing, reason: name);
        }
        expect(_key('score-height-$id'), findsNothing);
        // The working time is the limit, and the maximum flight time is not.
        final time = fieldWithKey('score-time-$id');
        await enterIn(tester, time, '900');
        await pumpUntilFound(tester, _key('score-time-error'));
        await enterIn(tester, time, '859');
        await pumpUntilGone(tester, _key('score-time-error'));
        await tapVisible(tester, _key('score-revert-$id'));
        await pumpUntilGone(tester, find.text('1 unsaved row'));
      }),
    );

    await journey.step(
      '$discipline: enter every flight',
      () => inContest(() async {
        await openRoundGroup(tester, 1, 1);
        for (final MapEntry(key: name, value: flight)
            in contest.flights.entries) {
          await _enterFlight(tester, await _row(tester, name), flight);
        }
        expectGroupScored(tester);
      }),
    );

    await journey.step(
      '$discipline: the history names the zero condition',
      () => inContest(() async {
        await openRoundGroup(tester, 1, 1);
        await openRowHistory(tester, await _row(tester, contest.zero));
        await pumpUntilFound(tester, find.text('Revision 1'));
        expect(find.textContaining(contest.zeroText), findsWidgets);
        await closeHistory(tester);
      }),
    );
  });

  await journey.phase(first + 3, '$discipline: rank and correct', () async {
    await journey.step(
      '$discipline: the standings follow the rules of the class',
      () => inContest(() => _expectStandings(tester, contest.scores)),
    );

    await journey.step(
      '$discipline: correct ${contest.corrected}',
      () => inContest(() async {
        await openRoundGroup(tester, 1, 1);
        final row = await _row(tester, contest.corrected);
        await _openRow(tester, row);
        final before = contest.flights[contest.corrected]!;
        if (before.status case final status?) {
          await tapVisible(tester, _key('score-$status-${row.id.value}'));
        }
        await _type(tester, row, contest.correction);
        await pumpUntilFound(tester, find.text('1 unsaved row'));
        await tapVisible(tester, _key('score-save-${row.id.value}'));
        await pumpUntilGone(tester, find.text('1 unsaved row'));
        await openRowHistory(tester, row);
        await pumpUntilFound(tester, find.text('Revision 2'));
        expect(find.text('Current'), findsOneWidget);
        expect(find.text('Replaced'), findsOneWidget);
        await closeHistory(tester);
      }),
    );

    await journey.step(
      '$discipline: the standings follow the correction',
      () => inContest(() => _expectStandings(tester, contest.correctedScores)),
    );
  });
}

/// The text of the `TextField` in the configuration row called [key].
String _textOf(WidgetTester tester, String key) =>
    tester.widget<TextField>(fieldWithKey(key)).controller!.text;

/// Opens the standings report and checks that it ranks the pilots in the
/// order of [scores], with those contest scores.
Future<void> _expectStandings(
  WidgetTester tester,
  Map<String, int> scores,
) async {
  await tapRail(tester, 'Reports');
  await pumpUntilFound(tester, find.text('Reports are built from'));
  await tapVisible(tester, _key('report-open-standings'));
  await pumpUntilFound(tester, find.text('Rank'));
  final List<StandingsRow> rows = tester
      .widgetList<StandingsTableView>(find.byType(StandingsTableView))
      .first
      .table
      .rows;
  expect(
    [for (final r in rows) (r.place, r.pilot.givenSurname, r.total)],
    [
      for (final (index, MapEntry(key: name, value: score))
          in scores.entries.indexed)
        (index + 1, name, score),
    ],
  );
}

/// The row of the pilot called [name] in the open group.
Future<ScoringRow> _row(WidgetTester tester, String name) async {
  final row = await rowOf(tester, name);
  expect(row, isNotNull, reason: '$name has no row in the open group');
  return row!;
}

/// Opens the entry form of [row]. The row shows its time field before it is
/// open, so the band below it (the landings and switches) tells. Saving one row
/// opens the next a moment later, and a tap on an open row closes it, so look
/// before each tap.
Future<void> _openRow(WidgetTester tester, ScoringRow row) async {
  final id = row.id.value;
  for (var attempt = 0; attempt < 3; attempt++) {
    await tester.pump(const Duration(milliseconds: 500));
    if (_key('score-band-$id').evaluate().isNotEmpty) return;
    if (_key('score-row-$id').evaluate().isEmpty) {
      await rowOf(tester, row.pilot.name);
    }
    await tapVisible(tester, _key('score-row-$id'));
  }
  await pumpUntilFound(tester, _key('score-band-$id'));
}

/// Enters [flight] in the open form of [row].
Future<void> _type(WidgetTester tester, ScoringRow row, _Flight flight) async {
  final id = row.id.value;
  if (flight.time case final time?) {
    await enterIn(tester, fieldWithKey('score-time-$id'), time);
  }
  if (flight.landing case final landing?) {
    final field = fieldWithKey('score-landing-$id');
    await enterIn(tester, field, landing);
    expect(tester.widget<TextField>(field).controller!.text, landing);
  }
  if (flight.status case final status?) {
    await tapVisible(tester, _key('score-$status-$id'));
    if (flight.time == null) {
      // A zero turns the measurements off and has to be confirmed.
      expect(
        tester.widget<TextField>(fieldWithKey('score-time-$id')).enabled,
        isFalse,
      );
      await tapVisible(tester, _key('score-confirm-zero-$id'));
    }
  }
}

/// Opens [row], enters [flight] and saves it, waiting until the group's
/// official count has gone up.
Future<void> _enterFlight(
  WidgetTester tester,
  ScoringRow row,
  _Flight flight,
) async {
  await _openRow(tester, row);
  await _type(tester, row, flight);
  final expected = groupStripCounts(tester).$3 + 1;
  await tapVisible(tester, _key('score-save-${row.id.value}'));
  final end = DateTime.now().add(const Duration(seconds: 30));
  while (DateTime.now().isBefore(end)) {
    await tester.pump(const Duration(milliseconds: 200));
    if (groupStripCounts(tester).$3 >= expected) return;
  }
  fail('The score of ${row.pilot.name} did not become official.');
}
