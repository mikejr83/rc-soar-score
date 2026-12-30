import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';
import 'package:soar_score_contest/l10n/app_localizations_en.dart';
import 'package:soar_score_contest/services/new_contest/contest_draft_store.dart';
import 'package:soar_score_contest/services/new_contest/draft_participant.dart';
import 'package:soar_score_contest/services/new_contest/draw_settings.dart';
import 'package:soar_score_contest/services/new_contest/wizard_discipline.dart';
import 'package:soar_score_contest/services/participants/participant_option.dart';
import 'package:soar_score_contest/widgets/new_contest/wizard_step_list.dart';
import 'package:soar_score_core/soar_score_core.dart';

import '../support/new_contest_test_support.dart';
import '../support/participant_test_support.dart';
import '../support/participants_step_support.dart';

final _l10n = AppLocalizationsEn();

const _six = {1: 'G', 2: 'A10', 3: 'H', 4: 'C3', 5: 'E10', 6: 'K'};

List<DraftParticipant> _pilots(int n, {int team = 0}) => [
  for (var i = 0; i < n; i++)
    DraftParticipant(
      profileId: Id.parse(
        '019c0000-0000-7000-8000-0000000002${i.toString().padLeft(2, '0')}',
      ),
      name: 'Pilot $i',
      team: i < team ? 'Flying Gators' : '',
    ),
];

/// An F3K draft that got to step [at].
Future<ContestDraftStore> _store({
  int at = 7,
  Map<int, String> tasks = const {},
  String? rounds,
  String? copiedFrom,
  WizardDiscipline discipline = WizardDiscipline.f3k,
  int pilots = 10,
  int team = 0,
  DrawSettings draw = const DrawSettings(),
}) async {
  final store = await storeAtStep4(
    options: {if (team > 0) ParticipantOption.teams},
    participants: _pilots(pilots, team: team),
    discipline: discipline,
    visitedThrough: at,
  );
  await store.update(
    store.draft.copyWith(
      roundTasks: tasks,
      tasksCopiedFrom: copiedFrom,
      draw: draw.copyWith(rounds: rounds),
    ),
  );
  return store;
}

Finder _key(String key) => find.byKey(ValueKey(key));

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> _rounds(WidgetTester tester, String rounds) async {
  final field = find.descendant(
    of: _key('preliminary-rounds'),
    matching: find.byType(TextField),
  );
  await tester.ensureVisible(field);
  await tester.enterText(field, rounds);
  await tester.pumpAndSettle();
}

int _stepCount(WidgetTester tester) =>
    tester.widget<WizardStepList>(find.byType(WizardStepList)).steps.length;

Finder _status(int step, String text) =>
    find.descendant(of: _key('wizard-step-$step'), matching: find.text(text));

void main() {
  testWidgets('F3K adds the Tasks step and other disciplines never show it', (
    tester,
  ) async {
    final wizard = await pumpWizard(tester, respond: emptyApi);
    await fillDetails(tester);
    await next(tester);
    expect(_stepCount(tester), 7);

    final card = _key('discipline-F3K');
    for (final text in [_l10n.wizardF3kTask, _l10n.wizardF3kTime]) {
      expect(
        find.descendant(of: card, matching: find.text(text)),
        findsOneWidget,
      );
    }
    expect(
      find.descendant(of: card, matching: find.text(_l10n.wizardLandingLabel)),
      findsNothing,
    );

    await _tap(tester, card);
    expect(wizard.store.draft.discipline, WizardDiscipline.f3k);
    expect(_stepCount(tester), 8);
    expect(find.text(_l10n.wizardStepTasks), findsOneWidget);

    // Changing to F5J removes it again. Nothing was chosen, so the question
    // names the step only, and never a landing bonus F3K doesn't have.
    await _tap(tester, _key('discipline-F5J'));
    expect(
      find.text(_l10n.wizardChangeDisciplineTasksStep('F5J')),
      findsOneWidget,
    );
    expect(find.text(_l10n.wizardChangeDisciplineLanding('F3K')), findsNothing);
    await _tap(tester, find.text(_l10n.wizardChangeDisciplineConfirm));
    expect(_stepCount(tester), 7);
    expect(find.text(_l10n.wizardStepTasks), findsNothing);
  });

  testWidgets('changing the discipline says the tasks go, and clears them', (
    tester,
  ) async {
    final store = await _store(at: 8, tasks: _six);
    await pumpWizard(tester, respond: stepApi, store: store);
    await _tap(tester, _key('wizard-step-2'));

    await _tap(tester, _key('discipline-F5J'));
    expect(find.text(_l10n.wizardChangeDisciplineTasks(6)), findsOneWidget);
    await _tap(tester, find.text(_l10n.wizardChangeDisciplineCancel('F3K')));
    expect(store.draft.roundTasks, _six);

    await _tap(tester, _key('discipline-F5J'));
    await _tap(tester, find.text(_l10n.wizardChangeDisciplineConfirm));
    expect(store.draft.roundTasks, isEmpty);
    // The summary is step 7 now, and still reachable.
    await _tap(tester, _key('wizard-step-7'));
    expect(stepTitle(tester), _l10n.wizardStepSummaryCreate);
    expect(_key('summary-${_l10n.wizardStepTasks}'), findsNothing);
  });

  testWidgets('changing discipline counts the tasks of the current rounds', (
    tester,
  ) async {
    final store = await _store(
      at: 8,
      tasks: {..._six, 7: 'A7', 8: 'G'},
      draw: const DrawSettings(rounds: '8'),
    );
    await pumpWizard(tester, respond: stepApi, store: store);
    await _tap(tester, _key('wizard-step-6'));
    await _rounds(tester, '5');
    await _tap(tester, _key('wizard-step-2'));
    await _tap(tester, _key('discipline-F5J'));
    expect(find.text(_l10n.wizardChangeDisciplineTasks(5)), findsOneWidget);
    await _tap(tester, find.text(_l10n.wizardChangeDisciplineConfirm));
    expect(store.draft.roundTasks, isEmpty);
  });

  testWidgets('changing to F3K says a seeded draw and lanes go', (
    tester,
  ) async {
    final store = await _store(
      at: 7,
      discipline: WizardDiscipline.f5j,
      draw: const DrawSettings(
        drawMode: DrawMode.seededManOnMan,
        laneMode: LaneMode.random,
      ),
    );
    await pumpWizard(tester, respond: stepApi, store: store);
    await _tap(tester, _key('wizard-step-2'));
    await _tap(tester, _key('discipline-F3K'));
    expect(
      find.text(_l10n.wizardChangeDisciplineSeeded('F3K')),
      findsOneWidget,
    );
    expect(find.text(_l10n.wizardChangeDisciplineLanes('F3K')), findsOneWidget);
    expect(find.text(_l10n.wizardChangeDisciplineFootnote), findsNothing);
    await _tap(tester, find.text(_l10n.wizardChangeDisciplineConfirm));
    expect(store.draft.draw.seeded, isFalse);
    expect(store.draft.draw.laneMode, LaneMode.none);
    // The Tasks step took the place of a visited one, and has nothing in it.
    expect(_status(7, _l10n.wizardStepNeedsAttention), findsOneWidget);
  });

  testWidgets('a round without a task blocks Continue, and the summary link '
      'moves to it', (tester) async {
    final store = await _store(tasks: {..._six}..remove(4));
    await pumpWizard(tester, respond: stepApi, store: store);
    expect(stepTitle(tester), _l10n.wizardStepTasks);
    expect(_key('banner-validation'), findsNothing);

    await next(tester);
    expect(stepTitle(tester), _l10n.wizardStepTasks);
    expect(find.text(_l10n.wizardFieldsNeedAttention(1)), findsOneWidget);
    // In the banner and on the row.
    expect(find.text(_l10n.taskMissingError(4)), findsNWidgets(2));

    await _tap(tester, find.text(_l10n.taskMissingError(4)).first);
    final button = tester.widget<ButtonStyleButton>(_key('choose-task-4'));
    expect(button.focusNode!.hasFocus, isTrue);

    await _tap(tester, _key('suggest-tasks'));
    expect(_key('banner-validation'), findsNothing);
    await next(tester);
    expect(stepTitle(tester), _l10n.wizardStepSummaryCreate);
  });

  testWidgets('warnings do not block Continue', (tester) async {
    final store = await _store(
      rounds: '5',
      tasks: {for (var round = 1; round <= 5; round++) round: 'C3'},
    );
    await pumpWizard(tester, respond: stepApi, store: store);
    expect(find.text(_l10n.taskTooFewDifferent(1, 5)), findsOneWidget);
    await next(tester);
    expect(stepTitle(tester), _l10n.wizardStepSummaryCreate);
  });

  testWidgets('changing the number of rounds hides tasks, brings them back '
      'and asks for new ones', (tester) async {
    final store = await _store(at: 8, tasks: _six);
    await pumpWizard(tester, respond: stepApi, store: store);
    await _tap(tester, _key('wizard-step-7'));
    expect(_key('task-round-6'), findsOneWidget);

    await _tap(tester, _key('wizard-step-6'));
    await _rounds(tester, '4');
    expect(find.text(_l10n.taskTooFewRounds), findsOneWidget);
    await next(tester);
    expect(_key('task-round-4'), findsOneWidget);
    expect(_key('task-round-5'), findsNothing);
    expect(_key('banner-tasks-restored'), findsNothing);

    await _tap(tester, _key('wizard-step-6'));
    await _rounds(tester, '8');
    expect(_status(7, _l10n.wizardStepNeedsAttention), findsOneWidget);
    await next(tester);
    expect(find.text(_l10n.wizardTasksRestored(2, '5 and 6')), findsOneWidget);
    expect(find.text(_l10n.wizardTasksAdded(2, '7 and 8')), findsOneWidget);
    expect(store.draft.roundTasks, _six);

    await _tap(tester, _key('suggest-tasks'));
    expect(_key('banner-tasks-added'), findsNothing);
    expect(store.draft.roundTasks, hasLength(8));
    // Rounds 7 and 8 were just given a task, so they did not come back.
    expect(find.text(_l10n.wizardTasksRestored(2, '5 and 6')), findsOneWidget);
  });

  testWidgets('filling empty added rounds never says their tasks are back', (
    tester,
  ) async {
    final store = await _store(
      at: 8,
      tasks: {for (var round = 1; round <= 4; round++) round: _six[round]!},
      draw: const DrawSettings(rounds: '4'),
    );
    await pumpWizard(tester, respond: stepApi, store: store);
    await _tap(tester, _key('wizard-step-7'));
    await _tap(tester, _key('wizard-step-6'));
    await _rounds(tester, '8');
    await next(tester);
    expect(_key('banner-tasks-added'), findsOneWidget);
    expect(_key('banner-tasks-restored'), findsNothing);

    // By hand.
    await _tap(tester, _key('choose-task-5'));
    await _tap(tester, _key('task-option-N'));
    await _tap(tester, _key('use-task'));
    expect(store.draft.roundTasks, contains(5));
    expect(_key('banner-tasks-restored'), findsNothing);

    // The rest with Suggest tasks.
    await _tap(tester, _key('suggest-tasks'));
    expect(store.draft.roundTasks, hasLength(8));
    expect(_key('banner-tasks-added'), findsNothing);
    expect(_key('banner-tasks-restored'), findsNothing);
  });

  for (final (at, step) in [(7, 'Tasks'), (8, 'the summary')]) {
    testWidgets('a draft reopened on $step says what more rounds did', (
      tester,
    ) async {
      final store = await _store(
        at: at,
        tasks: _six,
        draw: const DrawSettings(rounds: '4'),
      );
      await pumpWizard(tester, respond: stepApi, store: store);
      expect(_key('banner-tasks-restored'), findsNothing);
      expect(_key('banner-tasks-added'), findsNothing);

      await _tap(tester, _key('wizard-step-6'));
      await _rounds(tester, '8');
      await next(tester);
      expect(
        find.text(_l10n.wizardTasksRestored(2, '5 and 6')),
        findsOneWidget,
      );
      expect(find.text(_l10n.wizardTasksAdded(2, '7 and 8')), findsOneWidget);
    });
  }

  testWidgets('a draft not yet on Tasks opens it without a message', (
    tester,
  ) async {
    final store = await _store(at: 6, tasks: const {});
    await pumpWizard(tester, respond: stepApi, store: store);
    await _rounds(tester, '8');
    await next(tester);
    expect(stepTitle(tester), _l10n.wizardStepTasks);
    expect(_key('banner-tasks-added'), findsNothing);
  });

  testWidgets('copied tasks say where they came from and can be cleared', (
    tester,
  ) async {
    final store = await _store(tasks: _six, copiedFrom: 'Spring Hand Launch');
    await pumpWizard(tester, respond: stepApi, store: store);
    expect(
      find.text(_l10n.wizardTasksCopied('Spring Hand Launch')),
      findsOneWidget,
    );

    await _tap(tester, _key('clear-tasks'));
    expect(store.draft.roundTasks, isEmpty);
    expect(_key('banner-tasks-copied'), findsNothing);

    await _tap(tester, find.text(_l10n.wizardTasksUndo));
    expect(store.draft.roundTasks, _six);
    expect(_key('banner-tasks-copied'), findsOneWidget);
  });

  testWidgets('draw options offer no Seeded and warn about small groups', (
    tester,
  ) async {
    final store = await _store(at: 6, pilots: 12, team: 3);
    await pumpWizard(tester, respond: stepApi, store: store);
    expect(stepTitle(tester), _l10n.wizardStepDrawOptions);
    expect(find.text(_l10n.wizardDrawModeFixed('F3K')), findsOneWidget);
    expect(_key('draw-mode-seededManOnMan'), findsNothing);
    expect(find.text(_l10n.wizardDrawModeSeeded), findsNothing);
    final lanes = tester.widget<SegmentedButton<LaneMode>>(_key('lane-mode'));
    expect(lanes.selected, {LaneMode.none});
    expect(lanes.onSelectionChanged, isNull);
    expect(find.text(_l10n.wizardLaneModeFixed('F3K')), findsOneWidget);
    expect(find.text(_l10n.wizardRounds), findsOneWidget);
    expect(
      find.textContaining(_l10n.wizardSmallGroups(3, 5), findRichText: true),
      findsNothing,
    );

    await _tap(tester, _key('team-protection'));
    expect(
      find.textContaining(
        _l10n.wizardSmallGroupsProtection(3, 'F3K', 5),
        findRichText: true,
      ),
      findsOneWidget,
    );
    expect(find.text(_l10n.wizardSeededUnavailableNote2), findsNothing);
    await next(tester);
    expect(stepTitle(tester), _l10n.wizardStepTasks);
  });

  testWidgets('turning team protection off brings the groups back', (
    tester,
  ) async {
    final store = await _store(
      at: 6,
      pilots: 12,
      team: 3,
      draw: const DrawSettings(groups: '2'),
    );
    await pumpWizard(tester, respond: stepApi, store: store);
    await _tap(tester, _key('team-protection'));
    expect(GroupPlan.of(store.draft).groups, 3);
    await _tap(tester, _key('team-protection'));
    expect(GroupPlan.of(store.draft).groups, 2);
  });

  testWidgets('a team too big for the pilots says so, and turning team '
      'protection off fixes it', (tester) async {
    final store = await _store(at: 6, pilots: 6, team: 4);
    await pumpWizard(tester, respond: stepApi, store: store);
    await _tap(tester, _key('team-protection'));
    await next(tester);
    expect(stepTitle(tester), _l10n.wizardStepDrawOptions);
    expect(
      find.textContaining(_l10n.wizardValidationProtectionImpossible),
      findsNWidgets(2),
    );
    expect(
      find.textContaining(
        _l10n.wizardProtectionImpossibleBody(4, 6, 3),
        findRichText: true,
      ),
      findsOneWidget,
    );
    // Neither of the two messages that sent the director back and forth.
    expect(
      find.textContaining(_l10n.wizardValidationGroupsMax(3)),
      findsNothing,
    );
    expect(
      find.textContaining(_l10n.wizardValidationGroupsMin(4)),
      findsNothing,
    );

    await _tap(tester, _key('team-protection'));
    await next(tester);
    expect(stepTitle(tester), _l10n.wizardStepTasks);
  });

  testWidgets('the summary lists the tasks, and Edit returns to them', (
    tester,
  ) async {
    final store = await _store(at: 8, tasks: {..._six}..remove(6));
    await pumpWizard(tester, respond: stepApi, store: store);
    expect(stepTitle(tester), _l10n.wizardStepSummaryCreate);
    final card = _key('summary-${_l10n.wizardStepTasks}');
    expect(
      find.descendant(
        of: card,
        matching: find.text('C: All up, last down (3 launches)'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: card,
        matching: find.text(_l10n.wizardTasksAdded(1, '6')),
      ),
      findsOneWidget,
    );
    expect(find.text(_l10n.wizardLanding), findsNothing);

    await _tap(tester, _key('edit-${_l10n.wizardStepTasks}'));
    expect(stepTitle(tester), _l10n.wizardStepTasks);
  });

  for (final draws in [true, false]) {
    testWidgets('creating ${draws ? 'and drawing ' : ''}saves the tasks', (
      tester,
    ) async {
      Map<String, dynamic>? saved;
      Future<http.Response> api(http.Request request) async {
        final path = request.url.path;
        if (request.method == 'POST' && path == '/api/v1/contests') {
          return json(sourceContest().toJson());
        }
        if (path.endsWith('/configuration')) {
          if (request.method == 'POST') {
            saved = jsonDecode(request.body) as Map<String, dynamic>;
          }
          return errorResponse(
            saved == null ? 404 : 503,
            'unavailable',
            'Stop here.',
          );
        }
        return stepApi(request);
      }

      final store = await _store(at: 8, rounds: '3', tasks: _six);
      await pumpWizard(tester, respond: api, store: store);
      await _tap(
        tester,
        draws ? _key('wizard-primary') : find.text(_l10n.wizardCreateContest),
      );

      final core =
          (saved!['config'] as Map<String, dynamic>)['core']
              as Map<String, dynamic>;
      expect(core['round_tasks'], [
        {'round': 1, 'task': 'G'},
        {'round': 2, 'task': 'A10'},
        {'round': 3, 'task': 'H'},
      ]);
    });
  }

  testWidgets('the Tasks step fits a narrow window', (tester) async {
    final store = await _store(tasks: _six);
    await pumpWizard(
      tester,
      respond: stepApi,
      store: store,
      size: const Size(700, 1100),
    );
    expect(stepTitle(tester), _l10n.wizardStepTasks);
    expect(tester.takeException(), isNull);
  });
}
