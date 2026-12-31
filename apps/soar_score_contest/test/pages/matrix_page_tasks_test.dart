import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soar_score_contest/l10n/app_localizations_en.dart';
import 'package:soar_score_contest/services/sync/app_sync_state.dart';
import 'package:soar_score_contest/services/sync/sync_scope_summary.dart';
import 'package:soar_score_contest/services/tasks/round_task_text.dart';
import 'package:soar_score_contest/widgets/unsaved_changes_guard.dart';
import 'package:soar_score_core/soar_score_core.dart';

import '../support/fake_app_sync.dart';
import '../support/matrix_test_support.dart';

/// Choosing the tasks of an F3K contest on the Matrix page (#1277).
final _l10n = AppLocalizationsEn();

String _title(String code) => taskTitle(_l10n, f3kTaskForCode(code)!);

Finder _key(String key) => find.byKey(ValueKey(key));

final _draw = _key('draw-button');

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> _type(WidgetTester tester, String key, String text) async {
  await tester.enterText(_key(key), text);
  await tester.pumpAndSettle();
}

Future<void> _pick(WidgetTester tester, String letter) async {
  await _tap(tester, _key('task-option-$letter'));
  await _tap(tester, _key('use-task'));
}

Finder _inside(String key, String text) =>
    find.descendant(of: _key(key), matching: find.textContaining(text));

bool _enabled(WidgetTester tester, Finder button) =>
    tester.widget<ButtonStyleButton>(button).enabled;

String _text(WidgetTester tester, String key) =>
    tester.widget<TextField>(_key(key)).controller!.text;

/// A contest before its first draw.
MatrixServer _undrawn(Map<int, String> tasks, {Contest? contest}) =>
    MatrixServer(contest: contest, configuration: f3kConfiguration(tasks));

/// A contest with two drawn rounds.
MatrixServer _drawn(
  Map<int, String> tasks, {
  (int, int)? scored,
  Contest? contest,
  Map<String, Object?> core = const {},
}) => MatrixServer(
  contest: contest ?? matrixContest(state: LifecycleState.ready),
  configuration: f3kConfiguration(tasks, core: core),
  matrix: drawnMatrix(scored: scored),
);

/// Tells the page that sync number [revision] brought changes.
void _synced(FakeAppSync sync, int revision) => sync.state = AppSyncState(
  scopes: {
    ContestScopeKey(contestId): SyncScopeSummary(dataRevision: revision),
  },
);

void main() {
  group('the first draw', () {
    testWidgets('starts from the saved tasks and lists them before drawing', (
      tester,
    ) async {
      final server = _undrawn({1: 'D', 2: 'F'});
      await pumpMatrixPage(tester, server);
      expect(_text(tester, 'draw-rounds'), '2');
      expect(find.text(_l10n.matrixTasksRoundsFromTasks(2)), findsOneWidget);
      expect(find.text(_l10n.matrixTasksStored), findsOneWidget);

      await _type(tester, 'draw-groups', '1');
      await _tap(tester, _draw);
      expect(_inside('confirm-tasks', _title('D')), findsOneWidget);
      expect(_inside('confirm-tasks', _title('F')), findsOneWidget);
      await _tap(tester, _key('confirm-draw'));

      // Nothing changed, so nothing is saved again.
      expect(server.saves, isEmpty);
      expect(server.draws.single['rounds'], 2);
      expect(_key('round-task-1'), findsOneWidget);
    });

    testWidgets('a round without a task blocks, and the link leads to it', (
      tester,
    ) async {
      final server = _undrawn({1: 'D'});
      await pumpMatrixPage(tester, server);
      await _type(tester, 'draw-groups', '1');
      await _type(tester, 'draw-rounds', '3');
      expect(_enabled(tester, _draw), isFalse);
      expect(find.text(_l10n.matrixTasksNeeded(2, '2 and 3')), findsOneWidget);

      await _tap(tester, _key('go-to-task'));
      expect(find.text(_l10n.taskMissingError(2)), findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      await _pick(tester, 'F');
      await _tap(tester, _key('suggest-tasks'));
      expect(_key('draw-reason'), findsNothing);

      await _tap(tester, _draw);
      await _tap(tester, _key('confirm-draw'));
      expect(server.storedTasks.keys, [1, 2, 3]);
      expect(server.storedTasks[1], 'D');
      expect(server.storedTasks[2], 'F');
      expect(server.draws, hasLength(1));
    });

    testWidgets('tasks can be saved without drawing', (tester) async {
      final server = _undrawn(const {});
      await pumpMatrixPage(tester, server);
      expect(find.text(_l10n.matrixTasksNeedRounds), findsOneWidget);
      await _type(tester, 'draw-rounds', '5');
      expect(_enabled(tester, _key('save-tasks')), isFalse);
      await _tap(tester, _key('suggest-tasks'));
      expect(find.text(_l10n.matrixTasksUnsaved), findsOneWidget);
      await _tap(tester, _key('save-tasks'));

      expect(server.saves.single['base_revision_number'], 14);
      expect(server.storedTasks, hasLength(5));
      expect(server.draws, isEmpty);
      expect(find.text(_l10n.matrixTasksSavedOnly), findsOneWidget);
      expect(find.text(_l10n.matrixTasksStored), findsOneWidget);
      expect(find.text(_l10n.matrixTasksRoundsFromTasks(5)), findsOneWidget);
    });

    testWidgets('fewer rounds name the tasks that go, more bring them back', (
      tester,
    ) async {
      final server = _undrawn({1: 'D', 2: 'F', 3: 'G'});
      await pumpMatrixPage(tester, server);
      await _type(tester, 'draw-rounds', '2');
      expect(_inside('removed-tasks', _title('G')), findsOneWidget);
      await _type(tester, 'draw-rounds', '3');
      expect(_key('removed-tasks'), findsNothing);
      expect(find.text(_l10n.matrixTasksStored), findsOneWidget);

      await _type(tester, 'draw-rounds', '2');
      await _type(tester, 'draw-groups', '1');
      await _tap(tester, _draw);
      expect(_inside('confirm-removed-tasks', _title('G')), findsOneWidget);
      await _tap(tester, _key('confirm-draw'));
      expect(server.storedTasks, {1: 'D', 2: 'F'});
    });

    testWidgets('a failed draw keeps the saved tasks and the form', (
      tester,
    ) async {
      final server = _undrawn({1: 'D'})..drawStatus = 422;
      await pumpMatrixPage(tester, server);
      await _type(tester, 'draw-groups', '1');
      await _type(tester, 'draw-rounds', '2');
      await _tap(tester, _key('suggest-tasks'));
      await _tap(tester, _draw);
      await _tap(tester, _key('confirm-draw'));

      expect(server.storedTasks, hasLength(2));
      expect(
        _inside('banner-tasks-kept', _l10n.matrixTasksKeptDraw),
        findsOneWidget,
      );
      expect(_text(tester, 'draw-rounds'), '2');

      // The second try starts from the saved revision and draws.
      server.drawStatus = 200;
      await _tap(tester, _draw);
      await _tap(tester, _key('confirm-draw'));
      expect(server.saves, hasLength(1));
      expect(_key('round-task-2'), findsOneWidget);
    });

    testWidgets('a cancelled draw says the tasks are saved', (tester) async {
      final server = _undrawn({1: 'D'})..holdDraw = Completer<void>();
      await pumpMatrixPage(tester, server);
      await _type(tester, 'draw-groups', '1');
      await _tap(tester, _key('choose-task-1'));
      await _pick(tester, 'F');
      await _tap(tester, _draw);
      await tester.tap(_key('confirm-draw'));
      await tester.pump(const Duration(seconds: 1));
      await tester.ensureVisible(_key('cancel-draw'));
      await tester.pump(const Duration(milliseconds: 500));
      await tester.tap(_key('cancel-draw'));
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();

      expect(server.storedTasks, {1: 'F'});
      expect(
        _inside('banner-tasks-kept', _l10n.matrixTasksKeptCancelled),
        findsOneWidget,
      );
      expect(find.text(_l10n.drawCancelled), findsNothing);
    });

    testWidgets('cancelling while the tasks are saved draws nothing', (
      tester,
    ) async {
      final server = _undrawn({1: 'D'})..holdSave = Completer<void>();
      await pumpMatrixPage(tester, server);
      await _type(tester, 'draw-groups', '1');
      await _tap(tester, _key('choose-task-1'));
      await _pick(tester, 'F');
      await _tap(tester, _draw);
      await tester.tap(_key('confirm-draw'));
      await tester.pump(const Duration(seconds: 1));
      await tester.ensureVisible(_key('cancel-draw'));
      await tester.pump(const Duration(milliseconds: 500));
      await tester.tap(_key('cancel-draw'));
      await tester.pump();
      server.holdSave!.complete();
      await tester.pumpAndSettle();

      expect(server.draws, isEmpty);
      expect(_key('banner-tasks-kept'), findsOneWidget);
      expect(_enabled(tester, _draw), isTrue);
    });

    testWidgets('a stale save draws nothing; reloading keeps the choices', (
      tester,
    ) async {
      final server = _undrawn({1: 'D', 2: 'F'})..saveStatus = 409;
      await pumpMatrixPage(tester, server);
      await _type(tester, 'draw-groups', '1');
      await _tap(tester, _key('choose-task-1'));
      await _pick(tester, 'G');
      await _tap(tester, _draw);
      await _tap(tester, _key('confirm-draw'));
      expect(server.draws, isEmpty);
      expect(
        _inside('banner-tasks-not-saved', _l10n.matrixTasksNotSavedDraw),
        findsOneWidget,
      );

      // Another device chose H for round 2 meanwhile.
      server
        ..saveStatus = 201
        ..configuration = f3kConfiguration({1: 'D', 2: 'H'});
      await _tap(tester, _key('reload-tasks'));
      expect(_key('banner-tasks-not-saved'), findsNothing);
      await _tap(tester, _key('save-tasks'));
      expect(server.storedTasks, {1: 'G', 2: 'H'});
    });

    testWidgets('tasks can be prepared while the draw is blocked', (
      tester,
    ) async {
      final server = _undrawn(const {})
        ..retirements.addAll({1: 1, 2: 1, 3: 1, 4: 1});
      await pumpMatrixPage(tester, server);
      expect(_enabled(tester, _draw), isFalse);
      await _type(tester, 'draw-rounds', '1');
      await _tap(tester, _key('choose-task-1'));
      await _pick(tester, 'D');
      await _tap(tester, _key('save-tasks'));
      expect(server.storedTasks, {1: 'D'});
    });

    testWidgets('a locked contest shows the tasks read-only', (tester) async {
      final server = _undrawn({
        1: 'D',
      }, contest: matrixContest(lock: AdminLock.locked));
      await pumpMatrixPage(tester, server);
      expect(find.text(_title('D')), findsOneWidget);
      await tester.ensureVisible(_key('choose-task-1'));
      await tester.tap(_key('choose-task-1'), warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(_key('use-task'), findsNothing);
    });

    testWidgets('leaving with unsaved tasks asks first', (tester) async {
      final guard = UnsavedChangesGuard();
      final server = _undrawn({1: 'D'});
      await pumpMatrixPage(tester, server, guard: guard);
      expect(await guard.confirmLeave(), isTrue);

      await _tap(tester, _key('choose-task-1'));
      await _pick(tester, 'F');
      expect(UnsavedChangesGuard.anyUnsavedChanges, isTrue);
      final answer = guard.confirmLeave();
      await tester.pumpAndSettle();
      expect(find.text(_l10n.matrixTasksLeaveTitle), findsOneWidget);
      await _tap(tester, find.text(_l10n.matrixTasksLeaveKeep));
      expect(await answer, isFalse);

      await _tap(tester, _key('save-tasks'));
      expect(await guard.confirmLeave(), isTrue);
    });

    testWidgets('leaving asks for a task hidden by fewer rounds', (
      tester,
    ) async {
      final guard = UnsavedChangesGuard();
      await pumpMatrixPage(tester, _undrawn({1: 'D', 2: 'F'}), guard: guard);
      await _type(tester, 'draw-rounds', '3');
      await _tap(tester, _key('choose-task-3'));
      await _pick(tester, 'G');
      await _type(tester, 'draw-rounds', '2');
      final answer = guard.confirmLeave();
      await tester.pumpAndSettle();
      expect(find.text(_l10n.matrixTasksLeaveTitle), findsOneWidget);
      await _tap(tester, find.text(_l10n.matrixTasksLeaveKeep));
      expect(await answer, isFalse);
    });

    testWidgets('small groups warn but do not block, and name the cause', (
      tester,
    ) async {
      final server = _undrawn({1: 'D'});
      await pumpMatrixPage(tester, server);
      await _type(tester, 'draw-groups', '2');
      expect(
        _inside('small-groups', _l10n.wizardSmallGroups(2, 5)),
        findsOneWidget,
      );
      expect(
        find.textContaining(_l10n.wizardSmallGroupsPilots('F3K', 5, 4)),
        findsOneWidget,
      );
      expect(_enabled(tester, _draw), isTrue);
    });

    testWidgets('more than 50 rounds are refused', (tester) async {
      await pumpMatrixPage(tester, _undrawn({1: 'D'}));
      await _type(tester, 'draw-rounds', '51');
      expect(
        find.textContaining(_l10n.wizardValidationRoundsMax(50)),
        findsWidgets,
      );
      expect(find.text(_l10n.matrixTasksNeedRounds), findsOneWidget);
    });

    testWidgets('a stored task far beyond the last round is left out', (
      tester,
    ) async {
      final server = _undrawn({1: 'D', 2: 'F', 900000000: 'G'});
      await pumpMatrixPage(tester, server);
      expect(_text(tester, 'draw-rounds'), '2');
      await _type(tester, 'draw-groups', '1');
      await _tap(tester, _draw);
      await _tap(tester, _key('confirm-draw'));
      expect(server.storedTasks, {1: 'D', 2: 'F'});
      expect(server.draws, hasLength(1));
    });
  });

  group('add rounds', () {
    testWidgets('each new round needs a task, saved before the draw', (
      tester,
    ) async {
      final server = _drawn({1: 'D', 2: 'F'});
      await pumpMatrixPage(tester, server);
      await _tap(tester, _key('add-rounds'));
      expect(_key('task-round-2'), findsNothing);
      expect(find.text(_l10n.taskListBefore(2, _title('F'))), findsOneWidget);
      expect(_key('save-tasks'), findsNothing);
      expect(_enabled(tester, _draw), isFalse);

      await _tap(tester, _key('choose-task-3'));
      await _pick(tester, 'F');
      expect(find.text(_l10n.taskSameAs(1, '2')), findsOneWidget);
      await _tap(tester, _draw);
      expect(_inside('confirm-tasks', _title('F')), findsOneWidget);
      await _tap(tester, _key('confirm-rounds'));
      expect(server.storedTasks, {1: 'D', 2: 'F', 3: 'F'});
      expect(server.redraws.single['first_round'], 3);
    });

    testWidgets('counts the drawn rounds towards the limit of 50', (
      tester,
    ) async {
      await pumpMatrixPage(tester, _drawn({1: 'D', 2: 'F'}));
      await _tap(tester, _key('add-rounds'));
      await _type(tester, 'draw-rounds', '49');
      expect(
        find.textContaining(_l10n.wizardValidationRoundsMax(48)),
        findsWidgets,
      );
      await _type(tester, 'draw-rounds', '48');
      expect(
        find.textContaining(_l10n.wizardValidationRoundsMax(48)),
        findsNothing,
      );
    });

    testWidgets('going back with new tasks asks first', (tester) async {
      await pumpMatrixPage(tester, _drawn({1: 'D', 2: 'F'}));
      await _tap(tester, _key('add-rounds'));
      await _tap(tester, _key('suggest-tasks'));
      await _tap(tester, _key('back-to-matrix'));
      await _tap(tester, find.text(_l10n.matrixTasksLeaveDiscard));
      expect(_key('round-task-1'), findsOneWidget);
    });
  });

  group('redraw', () {
    testWidgets('keeps the tasks', (tester) async {
      final server = _drawn({1: 'D', 2: 'F'}, scored: (0, 0));
      await pumpMatrixPage(tester, server);
      await _tap(tester, _key('redraw-rounds'));
      await _tap(tester, _draw);
      expect(find.text(_l10n.matrixTasksConfirmStay), findsOneWidget);
      expect(_inside('confirm-tasks', _title('D')), findsOneWidget);
      await _tap(tester, _key('confirm-rounds'));
      expect(server.redraws, hasLength(1));
      expect(server.saves, isEmpty);
    });

    testWidgets('fewer rounds drop their tasks only once it succeeded', (
      tester,
    ) async {
      final server = _drawn({1: 'D', 2: 'F', 3: 'G'}, scored: (0, 0))
        ..redrawStatus = 422;
      await pumpMatrixPage(tester, server);
      await _tap(tester, _key('redraw-rounds'));
      await _type(tester, 'draw-rounds', '1');
      expect(_inside('removed-tasks', _title('F')), findsOneWidget);
      await _tap(tester, _draw);
      expect(_inside('confirm-removed-tasks', _title('F')), findsOneWidget);
      // Round 3 is planned but not drawn, so the redraw leaves it alone.
      expect(_inside('confirm-removed-tasks', _title('G')), findsNothing);
      await _tap(tester, _key('confirm-rounds'));
      expect(server.storedTasks, {1: 'D', 2: 'F', 3: 'G'});
      expect(
        _inside('banner-tasks-kept', _l10n.matrixTasksKeptRedraw),
        findsOneWidget,
      );

      server.redrawStatus = 201;
      await _tap(tester, _draw);
      await _tap(tester, _key('confirm-rounds'));
      expect(server.storedTasks, {1: 'D', 3: 'G'});
      expect(find.text(_l10n.matrixRoundsRedrawn), findsOneWidget);
    });

    testWidgets('says so when the dropped tasks could not be removed', (
      tester,
    ) async {
      final server = _drawn({1: 'D', 2: 'F'}, scored: (0, 0))..saveStatus = 500;
      await pumpMatrixPage(tester, server);
      await _tap(tester, _key('redraw-rounds'));
      await _type(tester, 'draw-rounds', '1');
      await _tap(tester, _draw);
      await _tap(tester, _key('confirm-rounds'));
      expect(server.redraws, hasLength(1));
      expect(find.text(_l10n.matrixTasksRemovalFailed), findsOneWidget);
    });
  });

  group('the drawn matrix', () {
    testWidgets('a task changes from the heading and the groups stay', (
      tester,
    ) async {
      final server = _drawn({1: 'D', 2: 'F'}, scored: (0, 0));
      await pumpMatrixPage(tester, server);
      expect(_inside('round-task-2', _title('F')), findsOneWidget);

      await _tap(tester, _key('round-task-2'));
      expect(
        find.text(taskDescription(_l10n, f3kTaskForCode('F')!)),
        findsOneWidget,
      );
      await _tap(tester, _key('change-round-task'));
      await _pick(tester, 'G');

      expect(server.storedTasks, {1: 'D', 2: 'G'});
      expect(server.redraws, isEmpty);
      expect(_inside('round-task-2', _title('G')), findsOneWidget);
      expect(_inside('banner-task-change', _title('F')), findsOneWidget);
      // Not a configuration change since the draw.
      expect(find.text(_l10n.matrixConfigChangedBanner), findsNothing);
      await _tap(tester, _key('dismiss-task-change'));
      expect(_key('banner-task-change'), findsNothing);
    });

    testWidgets('a scored round says why its task is fixed', (tester) async {
      await pumpMatrixPage(tester, _drawn({1: 'D', 2: 'F'}, scored: (1, 0)));
      await _tap(tester, _key('round-task-1'));
      expect(find.textContaining(_l10n.taskFixed), findsOneWidget);
      expect(find.textContaining(_l10n.roundTaskFixedBody(1)), findsOneWidget);
      expect(_key('change-round-task'), findsNothing);
    });

    for (final (contest, reason) in [
      (
        matrixContest(state: LifecycleState.ready, lock: AdminLock.locked),
        _l10n.roundTaskLocked,
      ),
      (
        matrixContest(state: LifecycleState.completed),
        _l10n.roundTaskCompleted,
      ),
    ]) {
      testWidgets('no change: $reason', (tester) async {
        await pumpMatrixPage(
          tester,
          _drawn({1: 'D', 2: 'F'}, contest: contest),
        );
        await _tap(tester, _key('round-task-1'));
        expect(find.text(reason), findsOneWidget);
        expect(_key('change-round-task'), findsNothing);
      });
    }

    testWidgets('a drawn round without a task asks for one', (tester) async {
      final server = _drawn({1: 'D'});
      await pumpMatrixPage(tester, server);
      expect(find.text(_l10n.roundTaskMissingTitle(1, '2')), findsOneWidget);
      await _tap(tester, _key('round-task-2'));
      await _pick(tester, 'F');
      expect(server.storedTasks, {1: 'D', 2: 'F'});
      expect(_key('banner-tasks-missing'), findsNothing);
      expect(
        _inside('banner-task-change', _l10n.roundTaskChosenBody),
        findsOneWidget,
      );
    });

    testWidgets('a score that came in first wins, and the page catches up', (
      tester,
    ) async {
      final server = _drawn({1: 'D', 2: 'F'}, scored: (0, 0));
      await pumpMatrixPage(tester, server);
      server
        ..saveStatus = 409
        ..saveCode = 'round_task_fixed'
        ..matrix = drawnMatrix(scored: (1, 0));
      await _tap(tester, _key('round-task-1'));
      await _tap(tester, _key('change-round-task'));
      await _pick(tester, 'G');
      expect(
        _inside('banner-task-change', _l10n.roundTaskRefused),
        findsOneWidget,
      );
      expect(_inside('round-task-1', _title('D')), findsOneWidget);
      await _tap(tester, _key('round-task-1'));
      expect(_key('change-round-task'), findsNothing);
    });

    testWidgets('a task changed elsewhere while choosing is not overwritten', (
      tester,
    ) async {
      final sync = FakeAppSync();
      final server = _drawn({1: 'D', 2: 'F'}, scored: (0, 0));
      await pumpMatrixPage(tester, server, sync: sync);
      await _tap(tester, _key('round-task-1'));
      await _tap(tester, _key('change-round-task'));

      server.configuration = f3kConfiguration({1: 'F', 2: 'F'});
      sync.state = AppSyncState(
        scopes: {
          ContestScopeKey(contestId): const SyncScopeSummary(dataRevision: 1),
        },
      );
      await tester.pumpAndSettle();
      await _pick(tester, 'G');

      expect(server.saves, isEmpty);
      expect(server.storedTasks, {1: 'F', 2: 'F'});
      expect(_inside('round-task-1', _title('F')), findsOneWidget);
      expect(
        _inside('banner-task-change', _l10n.roundTaskNotChanged(1)),
        findsOneWidget,
      );
      expect(_inside('banner-task-change', _title('F')), findsOneWidget);

      // Choosing again, now knowing the new task, works.
      await _tap(tester, _key('round-task-1'));
      await _tap(tester, _key('change-round-task'));
      await _pick(tester, 'G');
      expect(server.storedTasks, {1: 'G', 2: 'F'});
    });

    testWidgets('a sync while a task is saved shows once it is saved', (
      tester,
    ) async {
      final sync = FakeAppSync();
      final server = _drawn({1: 'D', 2: 'F'})..holdSave = Completer<void>();
      await pumpMatrixPage(tester, server, sync: sync);
      await _tap(tester, _key('round-task-2'));
      await _tap(tester, _key('change-round-task'));
      await _tap(tester, _key('task-option-G'));
      await tester.tap(_key('use-task'));
      await tester.pump();

      // Round 1 gets a score on another device while the save is on its way.
      server.matrix = drawnMatrix(scored: (1, 0));
      _synced(sync, 1);
      await tester.pump();
      server.holdSave!.complete();
      await tester.pumpAndSettle();

      expect(_inside('round-task-2', _title('G')), findsOneWidget);
      expect(_key('banner-task-change'), findsOneWidget);
      await _tap(tester, _key('round-task-1'));
      expect(_key('change-round-task'), findsNothing);
    });

    testWidgets('a sync while a task save fails shows as well', (tester) async {
      final sync = FakeAppSync();
      final server = _drawn({1: 'D', 2: 'F'})
        ..holdSave = Completer<void>()
        ..saveStatus = 500;
      await pumpMatrixPage(tester, server, sync: sync);
      await _tap(tester, _key('round-task-2'));
      await _tap(tester, _key('change-round-task'));
      await _tap(tester, _key('task-option-G'));
      await tester.tap(_key('use-task'));
      await tester.pump();
      server.matrix = drawnMatrix(scored: (1, 0));
      _synced(sync, 1);
      await tester.pump();
      server.holdSave!.complete();
      await tester.pumpAndSettle();

      expect(_key('banner-task-change'), findsOneWidget);
      await _tap(tester, _key('round-task-1'));
      expect(_key('change-round-task'), findsNothing);
    });

    testWidgets('a sync while a form is open waits until it is closed', (
      tester,
    ) async {
      final sync = FakeAppSync();
      final server = _drawn({1: 'D', 2: 'F'});
      await pumpMatrixPage(tester, server, sync: sync);
      await _tap(tester, _key('add-rounds'));
      await _type(tester, 'draw-rounds', '4');

      server.configuration = f3kConfiguration({1: 'G', 2: 'F'});
      _synced(sync, 1);
      await tester.pumpAndSettle();
      expect(_text(tester, 'draw-rounds'), '4');

      await _tap(tester, _key('back-to-matrix'));
      expect(_inside('round-task-1', _title('G')), findsOneWidget);
    });

    testWidgets('a discipline without tasks shows none', (tester) async {
      await pumpMatrixPage(
        tester,
        MatrixServer(
          contest: matrixContest(state: LifecycleState.ready),
          configuration: matrixConfiguration(),
          matrix: drawnMatrix(),
        ),
      );
      expect(_key('round-task-1'), findsNothing);
      await _tap(tester, _key('add-rounds'));
      expect(_key('suggest-tasks'), findsNothing);
    });

    testWidgets('the heading button speaks the task and its time', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await pumpMatrixPage(tester, _drawn({1: 'D', 2: 'F'}));
      final task = f3kTaskForCode('D')!;
      expect(
        find.bySemanticsLabel(
          _l10n.roundTaskOpen(1, _title('D'), taskTimeSpoken(_l10n, task)),
        ),
        findsOneWidget,
      );
      semantics.dispose();
    });
  });

  testWidgets('tabbing to a heading on a phone shows it whole', (tester) async {
    await pumpMatrixPage(
      tester,
      _drawn({1: 'D', 2: 'F'}),
      size: const Size(400, 900),
    );
    final grid = tester.getRect(_key('grid-scroll'));
    for (final round in [1, 2]) {
      final button = _key('round-task-$round');
      bool focused() =>
          button.evaluate().isNotEmpty &&
          Focus.of(
            tester.element(
              find.descendant(of: button, matching: find.byType(Row)).first,
            ),
          ).hasPrimaryFocus;
      for (var i = 0; i < 20 && !focused(); i++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pumpAndSettle();
      }
      expect(focused(), isTrue);
      final rect = tester.getRect(button);
      expect(rect.left, greaterThanOrEqualTo(grid.left + 132));
      expect(rect.right, lessThanOrEqualTo(grid.right));
    }
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(_key('round-task-dialog'), findsOneWidget);
  });

  for (final brightness in Brightness.values) {
    testWidgets('fits 130% text on a tablet and a phone, ${brightness.name}', (
      tester,
    ) async {
      for (final size in const [Size(1024, 900), Size(400, 900)]) {
        await pumpMatrixPage(
          tester,
          _drawn({1: 'H', 2: 'C3'}, scored: (0, 0)),
          size: size,
          textScale: 1.3,
          brightness: brightness,
        );
        expect(tester.takeException(), isNull);
        expect(
          tester.getSize(_key('round-task-1')).height,
          greaterThanOrEqualTo(48),
        );
        await tester.tap(_key('round-task-1'));
        await tester.pumpAndSettle();
        await _tap(tester, find.text(_l10n.roundTaskClose));
        await _tap(tester, _key('redraw-rounds'));
        await _type(tester, 'draw-rounds', '1');
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox());

        await pumpMatrixPage(
          tester,
          _undrawn({1: 'H'}),
          size: size,
          textScale: 1.3,
          brightness: brightness,
        );
        await _type(tester, 'draw-rounds', '2');
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox());
      }
    });
  }
}
