import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soar_score_contest/api_client_provider.dart';
import 'package:soar_score_contest/pages/home_page.dart';
import 'package:soar_score_contest/pages/landing_page.dart';
import 'package:soar_score_contest/services/new_contest/copy_mode.dart';
import 'package:soar_score_core/soar_score_core.dart';

import 'journey/journey.dart';
import 'support/interact.dart';
import 'support/launch_app.dart';
import 'support/pump_until_gone.dart';
import 'support/wizard_steps.dart';

/// F3K from the wizard: a contest whose rounds each fly a task, created with
/// tasks picked by hand and suggested, then copied.
///
/// This flow keeps its own launch because the lifecycle journey is F5J
/// specific: only F3K has the Tasks step, and its scores are attempts rather
/// than a flight, a landing and a launch height. #1284 extends it with the
/// draw, scoring and results.
/// See "Standalone files" in `apps/soar_score_contest/AGENTS.md`.
void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('F3K contest: wizard with tasks, saved tasks, copy', (
    tester,
  ) async {
    final journey = Journey(tester, binding);
    await _runJourney(journey);
    journey.finish();
  }, timeout: const Timeout(Duration(minutes: 6)));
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
}

/// Picks task [letter] for [round], in its [variant] when given.
Future<void> _choose(
  WidgetTester tester, {
  required int round,
  required String letter,
  String? variant,
}) async {
  await tapVisible(tester, _key('choose-task-$round'));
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
