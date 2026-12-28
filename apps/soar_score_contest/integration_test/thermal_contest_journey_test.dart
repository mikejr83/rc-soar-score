import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:soar_score_contest/pages/home_page.dart';
import 'package:soar_score_contest/pages/landing_page.dart';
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

/// Thermal Duration from the wizard to the final results: a one-round contest
/// the director scores by hand, with an over-flight and an out-of-bounds zero
/// and a correction that changes the winner.
///
/// This flow keeps its own launch because the lifecycle journey is F5J
/// specific: its scoring steps type a launch height, which Thermal Duration
/// does not score, and its contest runs several rounds with waiting
/// submissions. See "Standalone files" in `apps/soar_score_contest/AGENTS.md`.
///
/// The standings must rank the flight that overflew the 600 s target by 40 s
/// (it loses twice the excess) and then follow a corrected time, and both
/// zero flights must rank last. That only holds when the target-time rules
/// and the zero statuses travel from the entry form, through the engine, to
/// the report.
void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'Thermal Duration contest: wizard, draw, scoring, correction, results',
    (tester) async {
      final journey = Journey(tester, binding);
      await _runJourney(journey);
      journey.finish();
    },
    timeout: const Timeout(Duration(minutes: 6)),
  );
}

const _contestName = 'E2E Thermal 2026';

/// Four demo-roster pilots. The first flew 9:50 to a 50 pt landing (640
/// points), the second 10:40 to a 40 pt landing (640 s counts as 560 s, plus
/// 40 = 600), the third overflew the target by more than a minute and the
/// fourth landed out of bounds: both score zero.
const _first = 'Avery Brooks';
const _second = 'Blake Castillo';
const _overflown = 'Casey Dunn';
const _outOfBounds = 'Devon Ellis';

Finder _key(String key) => find.byKey(ValueKey(key));

Future<void> _runJourney(Journey journey) async {
  final tester = journey.tester;

  Future<void> inContest(Future<void> Function() body) async {
    await goToMainPage(tester);
    await openContest(tester, _contestName);
    await body();
  }

  await journey.phase(1, 'Wizard: a Thermal Duration contest', () async {
    await journey.step('Launch and fill the details', () async {
      await launchApp(tester);
      await pumpUntilFound(
        tester,
        find.byWidgetPredicate(
          (w) => w is LandingPage || w is HomePage,
          description: 'LandingPage or HomePage',
        ),
      );
      // A restored Auth0 session (Windows) goes straight to the main page.
      if (find.byType(LandingPage).evaluate().isNotEmpty) {
        await continueFromLanding(tester);
      }
      await pumpUntilFound(tester, find.byType(HomePage));
      await openWizard(tester);
      await enterWizardDetails(tester, _contestName);
      await enterIn(
        tester,
        find.byKey(const ValueKey('contest-city')),
        'Golden',
      );
      await enterIn(tester, find.byKey(const ValueKey('contest-region')), 'CO');
      await wizardPrimary(tester);
    });

    await journey.step('Choose Thermal Duration and add the pilots', () async {
      await pumpUntilStep(tester, 'Discipline');
      await tapVisible(
        tester,
        find.byKey(const ValueKey('discipline-Thermal Duration')),
      );
      await wizardPrimary(tester);

      // Participant options: none (no teams, classes or roles).
      await pumpUntilStep(tester, 'Participant options');
      await wizardPrimary(tester);

      await pumpUntilStep(tester, 'Participants');
      for (final name in [_first, _second, _overflown, _outOfBounds]) {
        await addWizardPilot(tester, name);
      }
      await wizardPrimary(tester);
    });

    await journey.step('Draw options and create', () async {
      await pumpUntilStep(tester, 'Scoring & publication');
      await wizardPrimary(tester);

      await pumpUntilStep(tester, 'Draw options');
      await enterIn(tester, fieldWithKey('groups-per-round'), '1');
      await enterIn(tester, fieldWithKey('preliminary-rounds'), '1');
      await wizardPrimary(tester);
      await pumpUntilStep(tester, 'Summary & create');
      expect(find.byKey(const ValueKey('wizard-blocked-reason')), findsNothing);
      await wizardCreateOnly(tester);
      // The wizard's summary has the label too: wait until Create has left it.
      await pumpUntilGone(
        tester,
        find.byKey(const ValueKey('summary-Details')),
      );
      await pumpUntilFound(tester, find.text('Scoring pilots'));
      expect(configurationCount(tester, 'Scoring pilots'), 4);
    });
  });

  await journey.phase(
    2,
    'Set up: the discipline options and the draw',
    () async {
      await journey.step(
        'The Thermal defaults are in the configuration; scores are saved '
        'as the director enters them',
        () => inContest(() async {
          await openConfiguration(tester);
          expect(radioValue(tester, 'scores_become_official'), 'EndOfRound');
          // Normalized group scoring is the Thermal Duration default.
          expect(radioValue(tester, 'group_score_mode'), 'Normalized');
          await tapRadio(tester, 'scores_become_official', 'Manually');
          expect(find.text('1 unsaved change'), findsOneWidget);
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
        'Draw the one-round matrix',
        () => inContest(() async {
          await tapRail(tester, 'Matrix');
          await pumpUntilFound(tester, find.text('No matrix drawn yet'));
          await tapVisible(tester, _key('draw-button'));
          await pumpUntilFound(tester, find.text('Draw the matrix?'));
          await tester.tap(_key('confirm-draw'));
          await pumpUntilFound(tester, _key('fairness-score'));
          expect(find.text('Round 1'), findsOneWidget);
          expect(find.text('Group A'), findsWidgets);
          expect(find.text('No matrix drawn yet'), findsNothing);
        }),
      );
    },
  );

  await journey.phase(3, 'Score round 1 with the Thermal form', () async {
    await journey.step(
      'The form offers the Thermal statuses only',
      () => inContest(() async {
        await openRoundGroup(tester, 1, 1);
        final row = await _row(tester, _first);
        final id = row.id.value;
        await tapVisible(tester, _key('score-row-$id'));
        await pumpUntilFound(tester, fieldWithKey('score-time-$id'));
        // Thermal scores an over-flight and out of bounds, and nothing else:
        // no late landing, no motor restart and no altitude status.
        expect(_key('score-overflight-$id'), findsOneWidget);
        expect(_key('score-oob-$id'), findsOneWidget);
        expect(_key('score-late-$id'), findsNothing);
        expect(_key('score-restart-$id'), findsNothing);
        expect(_key('score-noalt-$id'), findsNothing);
        // The target time caps nothing: a flight past 10:00 is accepted by
        // the field (the over-flight status is the director's call).
        await enterIn(tester, fieldWithKey('score-time-$id'), '1105');
        expect(find.byKey(const ValueKey('score-time-error')), findsNothing);
        // Revert clears the typed value, so the row is clean when the step
        // ends.
        await tapVisible(tester, _key('score-revert-$id'));
        await pumpUntilGone(tester, find.text('11:05'));
      }),
    );

    await journey.step(
      'Enter the two flights, the over-flight and the out-of-bounds zero',
      () => inContest(() async {
        await openRoundGroup(tester, 1, 1);
        await _enterFlight(
          tester,
          await _row(tester, _first),
          time: '950',
          landing: '50',
        );
        // 40 s past the target: scored, losing twice the excess.
        await _enterFlight(
          tester,
          await _row(tester, _second),
          time: '1040',
          landing: '40',
        );
        await _enterFlight(
          tester,
          await _row(tester, _overflown),
          status: 'overflight',
        );
        await _enterFlight(
          tester,
          await _row(tester, _outOfBounds),
          status: 'oob',
        );
        expectGroupScored(tester);
      }),
    );

    await journey.step(
      'A zero keeps its status in the row and the history',
      () => inContest(() async {
        await openRoundGroup(tester, 1, 1);
        final row = await _row(tester, _overflown);
        await openRowHistory(tester, row);
        await pumpUntilFound(tester, find.text('Revision 1'));
        expect(
          find.textContaining('Overflight by more than one minute'),
          findsWidgets,
        );
        await closeHistory(tester);
      }),
    );
  });

  await journey.phase(4, 'Results and a correction', () async {
    await journey.step(
      'The standings follow the target-time rules and the zeros rank last',
      () => inContest(() async {
        final rows = await _standings(tester);
        final places = {for (final r in rows) r.pilot.givenSurname: r.place};
        expect(places[_first], 1, reason: '640 against 600');
        expect(places[_second], 2);
        // Both zeros are behind the two scored flights.
        expect(places[_overflown], greaterThan(2));
        expect(places[_outOfBounds], greaterThan(2));
        final totals = {for (final r in rows) r.pilot.givenSurname: r.total};
        expect(
          totals[_first],
          1000,
          reason: 'the group winner normalizes to 1000',
        );
        // 600 / 640 of 1000, in whole points.
        expect(totals[_second], 938);
        expect(totals[_overflown], 0);
        expect(totals[_outOfBounds], 0);
      }),
    );

    await journey.step(
      'Correct the first flight: the winner changes',
      () => inContest(() async {
        await openRoundGroup(tester, 1, 1);
        final row = await _row(tester, _first);
        final id = row.id.value;
        final time = fieldWithKey('score-time-$id');
        await tapVisible(tester, _key('score-row-$id'));
        await pumpUntilFound(tester, time);
        await tapVisible(tester, time);
        // 8:00 and the 50 pt landing is 530 points, behind the 600.
        await enterIn(tester, time, '800');
        await pumpUntilFound(tester, find.text('1 unsaved row'));
        await tapVisible(tester, _key('score-save-$id'));
        await pumpUntilGone(tester, find.text('1 unsaved row'));
        await openRowHistory(tester, row);
        await pumpUntilFound(tester, find.text('Revision 2'));
        expect(find.text('Current'), findsOneWidget);
        expect(find.text('Replaced'), findsOneWidget);
        expect(
          find.text('Reason: Corrected on the scoring page'),
          findsOneWidget,
        );
        await closeHistory(tester);
      }),
    );

    await journey.step(
      'The standings are recalculated from the correction',
      () => inContest(() async {
        final rows = await _standings(tester);
        final places = {for (final r in rows) r.pilot.givenSurname: r.place};
        expect(places[_second], 1);
        expect(places[_first], 2);
        final totals = {for (final r in rows) r.pilot.givenSurname: r.total};
        expect(totals[_second], 1000);
        // 530 / 600 of 1000, in whole points.
        expect(totals[_first], 883);
      }),
    );
  });

  await journey.phase(
    5,
    'Complete the contest and read the final results',
    () async {
      await journey.step(
        'Complete: every flight is scored, so the contest completes',
        () => inContest(() async {
          await pumpUntilFound(tester, _key('status-summary'));
          await tapVisible(tester, _key('control-complete'));
          await pumpUntilFound(tester, _key('complete-dialog'));
          expect(_key('complete-dialog-missing'), findsNothing);
          expect(_key('complete-dialog-unflown'), findsNothing);
          await tester.tap(_key('complete-dialog-confirm'));
          await pumpUntilGone(tester, _key('complete-dialog'));
          await pumpUntilFound(tester, find.text('Completed'));
          expect(
            tester.widget<Text>(_key('status-lifecycle-value')).data,
            'Completed',
          );
          expect(
            tester.widget<Text>(_key('status-scoring-value')).data,
            'Closed',
          );
        }),
      );

      await journey.step(
        'The final standings are the corrected ones',
        () => inContest(() async {
          final rows = await _standings(tester);
          final places = {for (final r in rows) r.pilot.givenSurname: r.place};
          expect(places[_second], 1);
          expect(places[_first], 2);
          expect(places[_overflown], greaterThan(2));
          expect(places[_outOfBounds], greaterThan(2));
        }),
      );
    },
  );
}

/// The standings rows of the contest's report.
Future<List<StandingsRow>> _standings(WidgetTester tester) async {
  await tapRail(tester, 'Reports');
  await pumpUntilFound(tester, find.text('Reports are built from'));
  await tapVisible(tester, _key('report-open-standings'));
  await pumpUntilFound(tester, find.text('Rank'));
  return tester
      .widgetList<StandingsTableView>(find.byType(StandingsTableView))
      .first
      .table
      .rows;
}

/// The row of the pilot called [name] in the open group.
Future<ScoringRow> _row(WidgetTester tester, String name) async {
  final row = await rowOf(tester, name);
  expect(row, isNotNull, reason: '$name has no row in the open group');
  return row!;
}

/// Opens the row of [row], enters its Thermal flight and saves it, waiting
/// until the group's official count has gone up. A [status] (`overflight` or
/// `oob`) is a zero the director confirms: time and landing stay empty.
Future<void> _enterFlight(
  WidgetTester tester,
  ScoringRow row, {
  String? time,
  String? landing,
  String? status,
}) async {
  final id = row.id.value;
  final name = row.pilot.name;
  Finder timeField() => fieldWithKey('score-time-$id');
  // Saving one row opens the next a moment later, but a tap on a row that is
  // already open closes it, so look and open again.
  for (var attempt = 0; attempt < 3; attempt++) {
    await tester.pump(const Duration(milliseconds: 500));
    if (timeField().evaluate().isNotEmpty) {
      break;
    }
    if (_key('score-row-$id').evaluate().isEmpty) {
      await rowOf(tester, name);
    }
    await tapVisible(tester, _key('score-row-$id'));
  }
  if (timeField().evaluate().isEmpty) {
    fail('Could not open the row of $name ($id).');
  }
  await pumpUntilFound(tester, timeField());
  if (status != null) {
    await tapVisible(tester, _key('score-$status-$id'));
    // The status turns the measurements off and the zero must be confirmed.
    expect(tester.widget<TextField>(timeField()).enabled, isFalse);
    await tapVisible(tester, _key('score-confirm-zero-$id'));
  } else {
    await tapVisible(tester, timeField());
    await enterIn(tester, timeField(), time!);
    final landingField = fieldWithKey('score-landing-$id');
    await enterIn(tester, landingField, landing!);
    expect(tester.widget<TextField>(landingField).controller!.text, landing);
  }
  final officialBefore = groupStripCounts(tester).$3;
  await tapVisible(tester, _key('score-save-$id'));
  await _pumpUntilOfficial(tester, officialBefore + 1, name);
}

/// Waits until the group's strip counts [expected] official scores.
Future<void> _pumpUntilOfficial(
  WidgetTester tester,
  int expected,
  String name,
) async {
  final end = DateTime.now().add(const Duration(seconds: 30));
  while (DateTime.now().isBefore(end)) {
    await tester.pump(const Duration(milliseconds: 200));
    if (groupStripCounts(tester).$3 >= expected) {
      return;
    }
  }
  fail('The score of $name did not become official ($expected official).');
}
