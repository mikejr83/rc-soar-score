import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soar_score_api/soar_score_api.dart';
import 'package:soar_score_contest/api_client_provider.dart';
import 'package:soar_score_contest/pages/home_page.dart';
import 'package:soar_score_contest/pages/landing_page.dart';
import 'package:soar_score_contest/services/new_contest/copy_mode.dart';
import 'package:soar_score_core/soar_score_core.dart';

import 'journey/journey.dart';
import 'support/interact.dart';
import 'support/launch_app.dart';
import 'support/open_demo_contest.dart';
import 'support/pump_until_gone.dart';
import 'support/wizard_steps.dart';

/// F3K from the wizard: a contest whose rounds each fly a task, created with
/// tasks picked by hand and suggested, then copied, then drawn on the Matrix
/// page with changed tasks. The Workspace and Configuration pages show the
/// tasks, and the Workspace asks for one that goes missing. Then the director
/// scores a round: five attempts, a short row and a confirmed zero.
///
/// This flow keeps its own launch because the lifecycle journey is F5J
/// specific: only F3K has the Tasks step, and its scores are attempts rather
/// than a flight, a landing and a launch height. #1284 extends it with
/// results.
/// See "Standalone files" in `apps/soar_score_contest/AGENTS.md`.
void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('F3K contest: wizard with tasks, copy, draw, missing task', (
    tester,
  ) async {
    final journey = Journey(tester, binding);
    await _runJourney(journey);
    journey.finish();
  }, timeout: const Timeout(Duration(minutes: 8)));
}

const _contestName = 'E2E F3K 2026';
const _copyName = 'E2E F3K copy 2026';
const _rounds = 5;

Finder _key(String key) => find.byKey(ValueKey(key));

Future<void> _runJourney(Journey journey) async {
  final tester = journey.tester;
  late List<RoundTask> saved;

  await journey.phase(1, 'Wizard: an F3K contest', () async {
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
      await wizardPrimary(tester);
    });

    await journey.step('Choose F3K and add the pilots', () async {
      await pumpUntilStep(tester, 'Discipline');
      await tapVisible(tester, _key('discipline-F3K'));
      await wizardPrimary(tester);
      await pumpUntilStep(tester, 'Participant options');
      await wizardPrimary(tester);
      await pumpUntilStep(tester, 'Participants');
      for (final name in demoPilots) {
        await addWizardPilot(tester, name);
      }
      await wizardPrimary(tester);
      await pumpUntilStep(tester, 'Scoring & publication');
      await wizardPrimary(tester);
    });

    await journey.step('Draw options: Man on Man, small group warns', () async {
      await pumpUntilStep(tester, 'Draw options');
      expect(_key('draw-mode-fixed'), findsOneWidget);
      expect(_key('draw-mode-seededManOnMan'), findsNothing);
      await enterIn(tester, fieldWithKey('groups-per-round'), '1');
      await enterIn(tester, fieldWithKey('preliminary-rounds'), '$_rounds');
      // Four pilots can't fill a group of five. It warns, and Next goes on.
      expect(
        find.textContaining(
          '1 group has fewer than 5 pilots',
          findRichText: true,
        ),
        findsOneWidget,
      );
      await wizardPrimary(tester);
    });

    await journey.step('Tasks: every round needs one', () async {
      await pumpUntilStep(tester, 'Tasks');
      await _choose(tester, round: 1, letter: 'A', variant: 'A7');
      await _choose(tester, round: 3, letter: 'M');

      await wizardPrimary(tester);
      await pumpUntilFound(tester, _key('banner-validation'));
      expect(wizardStepTitle(tester), 'Tasks');

      await tapVisible(tester, _key('suggest-tasks'));
      await pumpUntilFound(tester, find.text('Every round has a task'));
      await wizardPrimary(tester);
      await pumpUntilStep(tester, 'Summary & create');
      expect(_key('summary-Tasks'), findsOneWidget);
      expect(_key('wizard-blocked-reason'), findsNothing);
    });

    await journey.step('Create, and find the tasks saved', () async {
      await wizardCreateOnly(tester);
      await pumpUntilGone(tester, _key('summary-Details'));
      await pumpUntilFound(tester, find.text('Scoring pilots'));

      final configuration = await _configurationOf(tester, _contestName);
      expect(configuration.disciplineProfileId, SystemDisciplineProfiles.f3kId);
      final core = configuration.config.coreOptions;
      expect(core.drawMode, DrawMode.standardManOnMan);
      saved = core.roundTasks;
      expect(saved.map((t) => t.round), [1, 2, 3, 4, 5]);
      expect(saved[0].task, 'A7');
      expect(saved[2].task, 'M');
      final letters = [for (final t in saved) f3kTaskForCode(t.task)!.letter];
      for (var i = 1; i < letters.length; i++) {
        expect(letters[i], isNot(letters[i - 1]), reason: '$letters');
      }
      expect(letters.toSet(), hasLength(_rounds));
    });
  });

  await journey.phase(2, 'Wizard: copy the F3K contest', () async {
    await journey.step('The copy brings the tasks', () async {
      await goToMainPage(tester);
      await openWizard(tester);
      await enterWizardDetails(tester, _copyName);
      await chooseCopySource(tester, CopyMode.allPilots, _contestName);
      for (final step in [
        'Discipline',
        'Participant options',
        'Participants',
        'Scoring & publication',
        'Draw options',
        'Tasks',
      ]) {
        await wizardPrimary(tester);
        await pumpUntilStep(tester, step);
      }
      expect(find.text('Tasks copied from $_contestName'), findsOneWidget);
      await wizardPrimary(tester);
      await pumpUntilStep(tester, 'Summary & create');
      await wizardCreateOnly(tester);
      await pumpUntilGone(tester, _key('summary-Details'));
      await pumpUntilFound(tester, find.text('Scoring pilots'));

      final copy = await _configurationOf(tester, _copyName);
      expect(copy.config.coreOptions.roundTasks, saved);
    });
  });

  await journey.phase(3, 'Workspace and Configuration: the tasks', () async {
    await journey.step('The Workspace is ready to draw', () async {
      await goToMainPage(tester);
      await openContest(tester, _contestName);
      await tapRail(tester, 'Workspace');
      await pumpUntilFound(
        tester,
        find.textContaining('$_rounds rounds, all with a task.'),
      );
      expect(find.text('Draw the matrix'), findsOneWidget);
      expect(find.text('Every round has a task'), findsOneWidget);
      expect(find.text('4 of 5 required items done'), findsOneWidget);
    });

    await journey.step('Configuration lists them, and links on', () async {
      await tapRail(tester, 'Configuration');
      final link = _key('config-tasks-matrix');
      await pumpUntilFound(tester, link);
      expect(find.textContaining('A: Last flight (7:00)'), findsOneWidget);
      expect(_key('field-draw_mode'), findsNothing);
      expect(_key('field-lane_mode'), findsNothing);
      await tapVisible(tester, link);
      await pumpUntilFound(tester, _key('draw-rounds'));
    });
  });

  await journey.phase(4, 'Matrix: tasks and the draw', () async {
    Future<Map<int, String>> tasks() async => {
      for (final task in (await _configurationOf(
        tester,
        _contestName,
      )).config.coreOptions.roundTasks)
        task.round: task.task,
    };

    await journey.step('A new round needs a task before the draw', () async {
      expect(find.text('Lane mode'), findsNothing);
      await enterIn(tester, _key('draw-rounds'), '${_rounds + 1}');
      await enterIn(tester, _key('draw-groups'), '1');
      await pumpUntilFound(tester, find.text('Round 6 needs a task.'));
      expect(_key('small-groups'), findsOneWidget);
      await _choose(tester, round: 6, letter: 'K');
      await pumpUntilGone(tester, find.text('Round 6 needs a task.'));
    });

    await journey.step('Save the tasks without drawing', () async {
      await tapVisible(tester, _key('save-tasks'));
      await pumpUntilFound(tester, find.text('The tasks are saved'));
      expect((await tasks())[6], 'K');
      expect(_key('draw-button'), findsOneWidget);
    });

    await journey.step('Draw, and change a task in a round heading', () async {
      await tapVisible(tester, _key('draw-button'));
      await pumpUntilFound(tester, _key('confirm-tasks'));
      await tester.tap(_key('confirm-draw'));
      await pumpUntilFound(tester, _key('round-task-1'));

      await tester.tap(_key('round-task-1'));
      await pumpUntilFound(tester, _key('change-round-task'));
      await tester.tap(_key('change-round-task'));
      await _use(tester, letter: 'N');
      await pumpUntilFound(tester, _key('banner-task-change'));
      expect((await tasks())[1], 'N');
      expect(find.textContaining('configuration changed'), findsNothing);
    });

    await journey.step('Redraw fewer rounds, and their tasks go', () async {
      await tapVisible(tester, _key('redraw-rounds'));
      await pumpUntilFound(tester, _key('draw-rounds'));
      await enterIn(tester, _key('draw-rounds'), '$_rounds');
      await pumpUntilFound(tester, _key('removed-tasks'));
      await tapVisible(tester, _key('draw-button'));
      await pumpUntilFound(tester, _key('confirm-removed-tasks'));
      await tester.tap(_key('confirm-rounds'));
      await pumpUntilFound(tester, find.text('Rounds redrawn.'));
      final left = await tasks();
      expect(left.keys, [1, 2, 3, 4, 5]);
      expect(left[1], 'N');
    });

    await journey.step('Add a round with its task', () async {
      await pumpUntilFound(tester, _key('add-rounds'));
      await tapVisible(tester, _key('add-rounds'));
      await pumpUntilFound(tester, _key('suggest-tasks'));
      await tapVisible(tester, _key('suggest-tasks'));
      await tapVisible(tester, _key('draw-button'));
      await pumpUntilFound(tester, _key('confirm-tasks'));
      await tester.tap(_key('confirm-rounds'));
      await pumpUntilFound(tester, find.text('Rounds added.'));
      expect((await tasks()).keys, [1, 2, 3, 4, 5, 6]);
    });

    await journey.step('The Workspace asks for a missing task', () async {
      await _removeTask(tester, _contestName, round: 6);
      await tapRail(tester, 'Workspace');
      await pumpUntilFound(tester, find.text('Round 6 needs a task'));
      await tapVisible(
        tester,
        find.widgetWithText(FilledButton, 'Choose tasks'),
      );
      await pumpUntilFound(tester, _key('round-task-6'));
      // Without a task there is nothing to show first: the picker opens.
      await tapVisible(tester, _key('round-task-6'));
      await _use(tester, letter: 'K');
      await pumpUntilFound(tester, _key('banner-task-change'));
      expect((await tasks())[6], 'K');

      await tapRail(tester, 'Workspace');
      await pumpUntilFound(tester, find.text('Start scoring'));
    });
  });

  await journey.phase(5, 'Scoring: attempts', () async {
    late List<String> ids;

    await journey.step('Open round 6, flown for Task K', () async {
      await tapVisible(tester, find.text('Enter scores'));
      await pumpUntilFound(tester, _key('round-picker'));
      await tapVisible(tester, _key('round-picker'));
      await pumpUntilFound(tester, _key('picker-item-6'));
      await tapVisible(tester, _key('picker-item-6'));
      await pumpUntilFound(tester, find.textContaining('Task K: Big Ladder'));
      expect(
        find.text('Enter all 5 attempts, in the order flown'),
        findsOneWidget,
      );
      expect(_key('score-change-task'), findsOneWidget);
      ids = _rowIds();
      expect(ids, hasLength(demoPilots.length));
    });

    await journey.step('Five attempts, saved with Enter', () async {
      await _typeAttempts(tester, ids[0], ['101', '128.5', '0', '220', '305']);
      await pumpUntilFound(
        tester,
        _inRow(ids[0], find.text('468.5', skipOffstage: false)),
      );
      await pumpUntilFound(
        tester,
        _inRow(ids[0], find.text('Official', skipOffstage: false)),
      );
      await pumpUntilFound(tester, _key('score-task-fixed'));
      expect(_key('score-change-task'), findsNothing);
      // The next pilot is open.
      await pumpUntilFound(tester, _key('score-band-${ids[1]}'));
    });

    await journey.step('A short row: Enter asks, then saves', () async {
      await _typeAttempts(tester, ids[1], ['55', '125']);
      await pumpUntilFound(
        tester,
        find.textContaining('Enter again', findRichText: true),
      );
      await _enter(tester);
      await pumpUntilFound(
        tester,
        _inRow(ids[1], find.text('140.0', skipOffstage: false)),
      );
      await pumpUntilFound(
        tester,
        _inRow(ids[1], find.text('Official', skipOffstage: false)),
      );
    });

    await journey.step('A zero is confirmed in the row', () async {
      await pumpUntilFound(tester, _key('score-band-${ids[2]}'));
      await tapVisible(tester, _key('score-save-${ids[2]}'));
      await pumpUntilFound(tester, _key('score-confirm-zero-${ids[2]}'));
      await tapVisible(tester, _key('score-confirm-zero-${ids[2]}'));
      await tapVisible(tester, _key('score-save-${ids[2]}'));
      await pumpUntilFound(
        tester,
        _inRow(ids[2], find.text('Official', skipOffstage: false)),
      );
      expect(
        _inRow(ids[2], find.textContaining('confirmed', skipOffstage: false)),
        findsOneWidget,
      );
      expect(
        _inRow(ids[3], find.textContaining('confirmed', skipOffstage: false)),
        findsNothing,
      );
    });

    await journey.step('The attempts are still there after leaving', () async {
      await tapRail(tester, 'Workspace');
      await pumpUntilGone(tester, _key('round-picker'));
      await tapRail(tester, 'Scoring');
      await pumpUntilFound(tester, _key('round-picker'));
      await tapVisible(tester, _key('round-picker'));
      await pumpUntilFound(tester, _key('picker-item-6'));
      await tapVisible(tester, _key('picker-item-6'));
      await pumpUntilFound(tester, _key('score-attempt-5-${ids[0]}'));
      expect(
        [
          for (var i = 1; i <= 5; i++)
            tester
                .widget<TextField>(_key('score-attempt-$i-${ids[0]}'))
                .controller!
                .text,
        ],
        ['1:01.0', '1:28.5', '0', '2:20.0', '3:05.0'],
      );
    });
  });
}

/// [what] in the row [id], also once the next pilot has scrolled it away.
Finder _inRow(String id, Finder what) => find.descendant(
  of: find.byKey(ValueKey('score-row-$id'), skipOffstage: false),
  matching: what,
  skipOffstage: false,
);

/// The assignment ids of the rows on screen, from top to bottom.
List<String> _rowIds() {
  const prefix = 'score-row-';
  return [
    for (final element
        in find
            .byWidgetPredicate(
              (w) => switch (w.key) {
                ValueKey<String>(:final value) => value.startsWith(prefix),
                _ => false,
              },
              description: 'score rows',
              // A small window shows only the first rows.
              skipOffstage: false,
            )
            .evaluate())
      (element.widget.key! as ValueKey<String>).value.substring(prefix.length),
  ];
}

/// Types [times] into the attempts of row [id], with Enter after each.
Future<void> _typeAttempts(
  WidgetTester tester,
  String id,
  List<String> times,
) async {
  for (final (i, time) in times.indexed) {
    final field = _key('score-attempt-${i + 1}-$id');
    await pumpUntilFound(tester, field);
    await enterIn(tester, field, time);
    await _enter(tester);
  }
  if (times.length < 5) await _enter(tester);
}

Future<void> _enter(WidgetTester tester) async {
  await tester.testTextInput.receiveAction(TextInputAction.next);
  await tester.pump(const Duration(milliseconds: 300));
}

/// Takes the task of [round] away, as an import or another device could.
Future<void> _removeTask(
  WidgetTester tester,
  String name, {
  required int round,
}) async {
  final client = apiClientOf(tester.element(find.byType(Scaffold).first))!;
  final before = await _configurationOf(tester, name);
  await client.saveConfiguration(
    before.contestId,
    SaveConfigurationRequest(
      baseRevisionNumber: before.revisionNumber,
      disciplineProfileId: before.disciplineProfileId,
      landingTableId: before.landingTableId,
      config: ContestConfig(
        core: {
          ...before.config.core,
          'round_tasks': [
            for (final task in before.config.coreOptions.roundTasks)
              if (task.round != round) task.toJson(),
          ],
        },
        discipline: before.config.discipline,
      ),
    ),
  );
}

/// Picks task [letter] for [round], in its [variant] when given.
Future<void> _choose(
  WidgetTester tester, {
  required int round,
  required String letter,
  String? variant,
}) async {
  await tapVisible(tester, _key('choose-task-$round'));
  await _use(tester, letter: letter, variant: variant);
}

/// Picks task [letter] in the open task picker.
Future<void> _use(
  WidgetTester tester, {
  required String letter,
  String? variant,
}) async {
  await pumpUntilFound(tester, _key('task-option-$letter'));
  await tapVisible(tester, _key('task-option-$letter'));
  if (variant != null) {
    await tapVisible(tester, _key('task-variant-$variant'));
  }
  await tapVisible(tester, _key('use-task'));
  await pumpUntilGone(tester, _key('use-task'));
}

/// The stored configuration of the contest called [name], read through the
/// app's own API client.
Future<ContestConfigurationRevision> _configurationOf(
  WidgetTester tester,
  String name,
) async {
  final client = apiClientOf(tester.element(find.byType(Scaffold).first))!;
  final contests = await client.contests();
  return client.configuration(contests.firstWhere((c) => c.name == name).id);
}
