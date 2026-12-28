import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:soar_score_contest/pages/home_page.dart';
import 'package:soar_score_contest/pages/landing_page.dart';
import 'package:soar_score_contest/services/scoring/scoring_row.dart';
import 'package:soar_score_contest/widgets/reports/standings/standings_table_view.dart';

import 'journey/journey.dart';
import 'journey/scoring_steps.dart';
import 'support/configuration_fields.dart';
import 'support/interact.dart';
import 'support/launch_app.dart';
import 'support/open_demo_contest.dart';
import 'support/pump_until_gone.dart';
import 'support/wizard_steps.dart';

/// ALES from the wizard to the standings: a one-round contest the director
/// scores by hand, with one over-flight among the flights.
///
/// This flow keeps its own launch because the lifecycle journey is F5J
/// specific: its scoring steps type a launch height, which ALES does not
/// score, and its contest runs several rounds with waiting submissions.
/// See "Standalone files" in `apps/soar_score_contest/AGENTS.md`.
///
/// The over-flight must rank last even though it is the longest flight. That
/// only holds when the over-flight status travels from the entry form,
/// through the engine, to the report.
void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('ALES contest: wizard, draw, ALES scoring, standings', (
    tester,
  ) async {
    final journey = Journey(tester, binding);
    await _runJourney(journey);
    journey.finish();
  }, timeout: const Timeout(Duration(minutes: 6)));
}

const _contestName = 'E2E ALES 2026';

/// The three pilots the contest scores: the winner flew 9:55 (just inside
/// the 10:00 target) to a 50 pt landing, the over-flight is marked as flown
/// more than a minute past the target, and the shorter flight flew 9:20 to
/// a 40 pt landing.
const _winningPilot = 'Avery Brooks';
const _overflightPilot = 'Blake Castillo';
const _shortPilot = 'Casey Dunn';

Finder _key(String key) => find.byKey(ValueKey(key));

Future<void> _runJourney(Journey journey) async {
  final tester = journey.tester;

  Future<void> inContest(Future<void> Function() body) async {
    await goToMainPage(tester);
    await openContest(tester, _contestName);
    await body();
  }

  await journey.phase(1, 'Wizard: an ALES contest', () async {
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

    await journey.step('Choose ALES and add the three pilots', () async {
      await pumpUntilStep(tester, 'Discipline');
      await tapVisible(tester, find.byKey(const ValueKey('discipline-ALES')));
      await wizardPrimary(tester);

      // Participant options: none (no teams, classes or roles).
      await pumpUntilStep(tester, 'Participant options');
      await wizardPrimary(tester);

      await pumpUntilStep(tester, 'Participants');
      for (final name in [_winningPilot, _overflightPilot, _shortPilot]) {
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
      expect(find.text('Scores become official'), findsOneWidget);
      expect(find.text('At end of round'), findsOneWidget);
      await wizardCreateOnly(tester);
      // The wizard's summary has the label too: wait until Create has left it.
      await pumpUntilGone(
        tester,
        find.byKey(const ValueKey('summary-Details')),
      );
      await pumpUntilFound(tester, find.text('Scoring pilots'));
      expect(configurationCount(tester, 'Scoring pilots'), 3);
    });
  });

  await journey.phase(
    2,
    'Set up: manual officialization and the draw',
    () async {
      await journey.step(
        'Scores become official as the director saves them',
        () => inContest(() async {
          await openConfiguration(tester);
          expect(radioValue(tester, 'scores_become_official'), 'EndOfRound');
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
          expect(
            tester
                .widget<TextField>(fieldWithKey('draw-rounds'))
                .controller!
                .text,
            '1',
          );
          expect(
            tester
                .widget<TextField>(fieldWithKey('draw-groups'))
                .controller!
                .text,
            '1',
          );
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

  await journey.phase(3, 'Score round 1 with the ALES form', () async {
    await journey.step(
      'The form offers the ALES statuses only',
      () => inContest(() async {
        await openRoundGroup(tester, 1, 1);
        final row = await _row(tester, _winningPilot);
        final id = row.id.value;
        // Opening the row shows its entry form.
        await tapVisible(tester, _key('score-row-$id'));
        await pumpUntilFound(tester, fieldWithKey('score-time-$id'));
        // ALES scores an over-flight and out of bounds, and takes a motor
        // restart; it has no late landing (the target time replaces the
        // working time) and no launch height, so no height field and no
        // altitude status.
        expect(_key('score-overflight-$id'), findsOneWidget);
        expect(_key('score-oob-$id'), findsOneWidget);
        expect(_key('score-restart-$id'), findsOneWidget);
        expect(_key('score-late-$id'), findsNothing);
        expect(_key('score-noalt-$id'), findsNothing);
        expect(_key('score-height-$id'), findsNothing);
        expect(find.text('Launch height'), findsNothing);
        // No working time caps the flight: 10:00 is the target, not a limit.
        // Revert clears the value, so the row is clean when the step ends.
        await enterIn(tester, fieldWithKey('score-time-$id'), '1000');
        expect(find.text('Out of range'), findsNothing);
        await tapVisible(tester, _key('score-revert-$id'));
      }),
    );

    await journey.step(
      'Enter the three flights',
      () => inContest(() async {
        await openRoundGroup(tester, 1, 1);
        await _enterAlesFlight(
          tester,
          await _row(tester, _winningPilot),
          time: '955',
          landing: '50',
        );
        await _enterAlesFlight(
          tester,
          await _row(tester, _overflightPilot),
          overflight: true,
        );
        await _enterAlesFlight(
          tester,
          await _row(tester, _shortPilot),
          time: '920',
          landing: '40',
        );
        expectGroupScored(tester);
      }),
    );
  });

  await journey.phase(4, 'Results: the ALES standings', () async {
    await journey.step(
      'The over-flight ranks last',
      () => inContest(() async {
        await tapRail(tester, 'Reports');
        await pumpUntilFound(tester, find.text('Reports are built from'));
        expect(
          find.descendant(
            of: _key('reports-fact-result-status'),
            matching: find.text('Official'),
          ),
          findsOneWidget,
        );
        await tapVisible(tester, _key('report-open-standings'));
        await pumpUntilFound(tester, find.text('Rank'));

        final rows = tester
            .widgetList<StandingsTableView>(find.byType(StandingsTableView))
            .first
            .table
            .rows;
        expect(
          rows.map((r) => r.pilot.givenSurname).toList(),
          unorderedEquals([_winningPilot, _overflightPilot, _shortPilot]),
        );
        expect(rows.first.place, 1);
        // The winner: 9:55 inside the target plus a 50 pt landing beats the
        // 9:20 flight with its 40 pt landing. The over-flight scores zero, so
        // it ranks last though it flew the longest.
        final places = {for (final r in rows) r.pilot.givenSurname: r.place};
        expect(
          places[_winningPilot],
          1,
          reason: 'the longest clean flight wins',
        );
        expect(
          places[_shortPilot],
          2,
          reason: 'the shorter clean flight is second',
        );
        expect(
          places[_overflightPilot],
          3,
          reason: 'the over-flight ranks last',
        );
        for (var i = 1; i < rows.length; i++) {
          expect(rows[i].total, lessThanOrEqualTo(rows[i - 1].total));
        }
      }),
    );
  });
}

/// The row of the pilot called [name] in the open group.
Future<ScoringRow> _row(WidgetTester tester, String name) async {
  final row = await rowOf(tester, name);
  expect(row, isNotNull, reason: '$name has no row in the open group');
  return row!;
}

/// Opens the row of [row], types its ALES flight and saves it, waiting until
/// the group's official count has gone up. [overflight] marks a flight of more
/// than a minute past the target: it scores zero, so no time or landing is
/// typed.
Future<void> _enterAlesFlight(
  WidgetTester tester,
  ScoringRow row, {
  String? time,
  String? landing,
  bool overflight = false,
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
  if (overflight) {
    // A time over the target by more than a minute suggests the status; the
    // suggestion's action turns it on.
    await tapVisible(tester, timeField());
    await enterIn(tester, timeField(), '1105');
    final suggestion = find.text('Turn on Over-flight > 1 min');
    await pumpUntilFound(tester, suggestion);
    await tapVisible(tester, suggestion);
    expect(suggestion, findsNothing);
    // A zero is confirmed before it can be saved.
    final confirm = _key('score-confirm-zero-$id');
    if (confirm.evaluate().isNotEmpty) {
      await tapVisible(tester, confirm);
    }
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
