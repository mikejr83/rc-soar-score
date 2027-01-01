import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soar_score_contest/l10n/app_localizations_en.dart';
import 'package:soar_score_contest/pages/contest/scoring_page.dart';
import 'package:soar_score_contest/services/scoring/scoring_place.dart';

import '../support/f3k_scoring_support.dart';
import '../support/scoring_test_support.dart';

final _words = AppLocalizationsEn();

String _id(int pilot) => scoringAssignmentId(1, pilot).value;
Finder _key(String key) => find.byKey(ValueKey(key));
Finder _attempt(int number, {int pilot = 1}) =>
    _key('score-attempt-$number-${_id(pilot)}');
Finder _row(int pilot) => _key('score-row-${_id(pilot)}');
Finder _in(Finder row, String text) =>
    find.descendant(of: row, matching: find.text(text));

TextField _field(WidgetTester tester, Finder finder) =>
    tester.widget<TextField>(finder);

bool _focused(WidgetTester tester, Finder finder) =>
    _field(tester, finder).focusNode!.hasFocus;

Future<void> _enter(WidgetTester tester) async {
  await tester.testTextInput.receiveAction(TextInputAction.next);
  await tester.pumpAndSettle();
}

Future<void> _open(WidgetTester tester, {int pilot = 1}) async {
  await tester.tap(_attempt(1, pilot: pilot));
  await tester.pumpAndSettle();
}

/// Opens round 1, group A, flown for [task].
Future<ScoringServerPage> _pump(
  WidgetTester tester,
  String? task, {
  Size size = const Size(1280, 1300),
  double textScale = 1,
  void Function(dynamic server)? seed,
}) async {
  final server = f3kServer({1: ?task});
  seed?.call(server);
  await pumpScoringPage(
    tester,
    server,
    round: 1,
    group: 1,
    size: size,
    textScale: textScale,
  );
  return server;
}

typedef ScoringServerPage = ScoringServer;

void main() {
  group('the fields of a task', () {
    for (final (task, count, instruction, unit) in [
      ('A10', 1, 'Enter the last attempt', 'm:ss.t'),
      ('C4', 4, 'Enter all 4 attempts, in the order flown', 'm:ss.t'),
      ('E10', 3, 'Enter one credited time for each target met', 'm:ss.t'),
      ('G', 5, 'Enter the 5 longest attempts, in any order', 'm:ss.t'),
      ('H', 4, 'Enter the 4 longest attempts, in any order', 'any order'),
      ('K', 5, 'Enter all 5 attempts, in the order flown', 'target 1:00'),
    ]) {
      testWidgets('Task $task', (tester) async {
        await _pump(tester, task);
        expect(_attempt(count), findsOneWidget);
        expect(_attempt(count + 1), findsNothing);
        expect(find.text(instruction), findsOneWidget);
        expect(find.text(unit), findsWidgets);
        await _open(tester);
        // None of the flight disciplines' fields.
        for (final name in ['time', 'height', 'landing', 'oob', 'penalty']) {
          expect(_key('score-$name-${_id(1)}'), findsNothing, reason: name);
        }
        expect(find.text(_words.scoreFlightPenaltyTitle), findsNothing);
        expect(_key('cumulative-penalty'), findsOneWidget);
      });
    }

    testWidgets('Task C has no working time or limit on the total', (
      tester,
    ) async {
      await _pump(tester, 'C3');
      Finder fact(String label, String value) =>
          find.textContaining('$label: $value', findRichText: true);
      expect(
        fact(_words.scoreTaskWorking, _words.scoreTaskWorkingNone),
        findsOneWidget,
      );
      expect(fact(_words.scoreTaskLongest, '3:33'), findsOneWidget);
      expect(
        fact(_words.scoreTaskTotal, _words.scoreTaskTotalNone),
        findsOneWidget,
      );
    });

    testWidgets('Task K names each target, and poker explains its times', (
      tester,
    ) async {
      await _pump(tester, 'K');
      for (final time in ['1:00', '1:30', '2:00', '2:30', '3:00']) {
        expect(find.text('target $time'), findsOneWidget);
      }
      expect(_key('score-poker-hint'), findsNothing);
      await _pump(tester, 'E10');
      expect(_key('score-poker-hint'), findsOneWidget);
      expect(find.text('Credited time 1'), findsOneWidget);
    });
  });

  group('what a field says', () {
    testWidgets('a time over the most', (tester) async {
      final handle = tester.ensureSemantics();
      await _pump(tester, 'G');
      await _open(tester);
      await tester.enterText(_attempt(1), '201.4');
      await tester.pump();
      expect(find.text('Reads 2:01.4, counts 2:00'), findsOneWidget);
      await _enter(tester);
      expect(_field(tester, _attempt(1)).controller!.text, '2:01.4');
      expect(find.text('counts 2:00'), findsOneWidget);
      expect(
        find.bySemanticsLabel(
          RegExp('Attempt 1, Ann Lee, 2:01.4, counts 2:00'),
        ),
        findsOneWidget,
      );
      expect(
        find.bySemanticsLabel(RegExp('Attempt 3, Ann Lee, not flown')),
        findsOneWidget,
      );
      handle.dispose();
    });

    testWidgets('a zero and a mistake', (tester) async {
      await _pump(tester, 'G');
      await _open(tester);
      await tester.enterText(_attempt(1), '0');
      await _enter(tester);
      expect(
        find.descendant(
          of: _row(1),
          matching: find.text(_words.scoreAttemptScoredZero),
        ),
        findsOneWidget,
      );
      await tester.enterText(_attempt(2), '1:75');
      await _enter(tester);
      expect(find.text(_words.scoreAttemptSecondsTooHigh), findsOneWidget);
      // The other attempts alone are not the row's score.
      expect(_in(_row(1), _words.scoreIncomplete), findsOneWidget);
      // Enter does not leave the mistake, and what was typed stays.
      expect(_focused(tester, _attempt(2)), isTrue);
      expect(_field(tester, _attempt(2)).controller!.text, '1:75');
    });

    testWidgets('Task H matches by length and leaves the times in place', (
      tester,
    ) async {
      await _pump(
        tester,
        'H',
        seed: (s) => s.seedScore(
          scoringAssignmentId(1, 1),
          attemptTimes([63, 239, 182, 90]),
        ),
      );
      expect(
        [
          for (var i = 1; i <= 4; i++)
            _field(tester, _attempt(i)).controller!.text,
        ],
        ['1:03.0', '3:59.0', '3:02.0', '1:30.0'],
      );
      expect(find.text('Matched to 1:00 · counts 1:00'), findsOneWidget);
      expect(find.text('Matched to 4:00'), findsOneWidget);
      expect(find.text('Matched to 3:00 · counts 3:00'), findsOneWidget);
      expect(find.text('Matched to 2:00'), findsOneWidget);
    });

    testWidgets('too much in total is said on the row', (tester) async {
      await _pump(tester, 'G');
      await _open(tester);
      for (var i = 1; i <= 4; i++) {
        await tester.enterText(_attempt(i), '300');
        await _enter(tester);
      }
      expect(
        find.text(_words.scoreAttemptsTotalTooLong('12:00.0', '10:00')),
        findsOneWidget,
      );
      expect(
        tester.widget<FilledButton>(_key('score-save-${_id(1)}')).onPressed,
        isNull,
      );
    });
  });

  group('the keyboard', () {
    testWidgets('Enter goes through the attempts, saves and opens the next '
        'pilot', (tester) async {
      final server = await _pump(tester, 'C3');
      await _open(tester);
      for (final (i, text) in ['45', '50', '35'].indexed) {
        expect(_focused(tester, _attempt(i + 1)), isTrue);
        await tester.enterText(_attempt(i + 1), text);
        await _enter(tester);
      }
      expect(server.entries.single['task_code'], 'C3');
      expect(server.entries.single['components'], attemptTimes([45.0, 50, 35]));
      expect(_focused(tester, _attempt(1, pilot: 2)), isTrue);
    });

    testWidgets('the next pilot opens when far out of view', (tester) async {
      final server = await _pump(tester, 'C5', size: const Size(400, 820));
      await tester.ensureVisible(_attempt(1));
      await tester.pumpAndSettle();
      await _open(tester);
      for (var i = 1; i <= 5; i++) {
        await tester.enterText(_attempt(i), '45');
        await _enter(tester);
      }
      expect(server.entries, hasLength(1));
      expect(_focused(tester, _attempt(1, pilot: 2)), isTrue);
      expect(_attempt(1, pilot: 2).hitTestable(), findsOneWidget);
    });

    testWidgets('the next pilot is the next one not entered yet', (
      tester,
    ) async {
      final server = await _pump(
        tester,
        'A10',
        seed: (s) =>
            s.seedScore(scoringAssignmentId(1, 1), attemptTimes([100])),
      );
      // Nothing is left after the last pilot, so the row stays open.
      await _open(tester, pilot: 2);
      await tester.enterText(_attempt(1, pilot: 2), '200');
      await _enter(tester);
      expect(server.entries, hasLength(1));
      expect(_key('score-band-${_id(2)}'), findsOneWidget);
    });

    testWidgets('Enter on an empty attempt asks, and again saves', (
      tester,
    ) async {
      final server = await _pump(tester, 'G');
      await _open(tester);
      for (final (i, text) in ['100', '110'].indexed) {
        await tester.enterText(_attempt(i + 1), text);
        await _enter(tester);
      }
      await _enter(tester);
      expect(server.entries, isEmpty);
      expect(find.text(_words.scoreAttemptNotFlownAsk(2)), findsOneWidget);
      await _enter(tester);
      expect(server.entries.single['components'], attemptTimes([60.0, 70.0]));
    });

    testWidgets('Tab also reaches the penalty and Clear attempts', (
      tester,
    ) async {
      await _pump(tester, 'A10');
      await _open(tester);
      await tester.enterText(_attempt(1), '100');
      await tester.pump();
      final seen = <String>[];
      for (var i = 0; i < 8; i++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        final focus = FocusManager.instance.primaryFocus?.context;
        for (final name in [
          'cumulative-penalty',
          'score-save-${_id(1)}',
          'score-clear-attempts-${_id(1)}',
        ]) {
          final target = tester.element(_key(name));
          var inside = false;
          focus?.visitAncestorElements((e) => !(inside = e == target));
          if (inside || focus == target) seen.add(name);
        }
      }
      expect(seen.take(3), [
        'cumulative-penalty',
        'score-save-${_id(1)}',
        'score-clear-attempts-${_id(1)}',
      ]);
    });
  });

  group('a zero', () {
    testWidgets('Enter twice on an empty row confirms and saves it', (
      tester,
    ) async {
      final server = await _pump(tester, 'G');
      await _open(tester);
      expect(_key('score-confirm-zero-${_id(1)}'), findsNothing);
      await _enter(tester);
      expect(
        find.text(_words.scoreAttemptsZeroNone('Ann Lee')),
        findsOneWidget,
      );
      expect(server.entries, isEmpty);
      await _enter(tester);
      expect(server.entries.single['components'], isEmpty);
      // It looks different from the pilot who is not entered.
      expect(_in(_row(1), _words.scoreZeroStatusConfirmed), findsOneWidget);
      expect(_in(_row(2), _words.scoreZeroStatusConfirmed), findsNothing);
    });

    testWidgets('Save row opens the confirmation for only zeros', (
      tester,
    ) async {
      final server = await _pump(tester, 'B10');
      await _open(tester);
      await tester.enterText(_attempt(1), '0');
      await tester.pump();
      await tester.tap(_key('score-save-${_id(1)}'));
      await tester.pumpAndSettle();
      expect(server.entries, isEmpty);
      expect(find.text(_words.scoreAttemptsZeroAll('Ann Lee')), findsOneWidget);
      await tester.tap(_key('score-confirm-zero-${_id(1)}'));
      await tester.pumpAndSettle();
      await tester.tap(_key('score-save-${_id(1)}'));
      await tester.pumpAndSettle();
      expect(server.entries.single['components'], attemptTimes([0.0]));
    });
  });

  group('the panel', () {
    testWidgets('adds the attempts up and names the limit', (tester) async {
      await _pump(tester, 'G');
      await _open(tester);
      for (final (i, text) in [
        '2:00.0',
        '1:59.9',
        '1:59.8',
        '1:59.6',
        '1:59.2',
      ].indexed) {
        await tester.enterText(_attempt(i + 1), text);
      }
      await tester.pumpAndSettle();
      final table = _key('attempts-sum');
      expect(_in(table, '598.5 s'), findsOneWidget);
      expect(_in(table, _words.scoreSumLimited('10:00', 5)), findsOneWidget);
      expect(_in(table, '595.0 points'), findsOneWidget);
      expect(_in(_row(1), 'from 598.5'), findsOneWidget);
    });

    testWidgets('Clear attempts empties the fields and keeps the penalty', (
      tester,
    ) async {
      await _pump(tester, 'G');
      await _open(tester);
      await tester.enterText(_attempt(1), '100');
      await tester.enterText(_key('cumulative-penalty'), '100');
      await tester.pump();
      await tester.tap(_key('score-clear-attempts-${_id(1)}'));
      await tester.pumpAndSettle();
      expect(_field(tester, _attempt(1)).controller!.text, isEmpty);
      expect(
        _field(tester, _key('cumulative-penalty')).controller!.text,
        '100',
      );
    });

    testWidgets('the penalty guidance opens and applies nothing', (
      tester,
    ) async {
      await _pump(tester, 'G');
      await _open(tester);
      expect(find.text(_words.scorePenaltyGuidePerson), findsNothing);
      await tester.tap(find.text(_words.scorePenaltyGuidance));
      await tester.pumpAndSettle();
      expect(find.text(_words.scorePenaltyGuidePerson), findsOneWidget);
      expect(
        _field(tester, _key('cumulative-penalty')).controller!.text,
        isEmpty,
      );
    });
  });

  group('the task', () {
    testWidgets('can change while the round has no scores', (tester) async {
      await _pump(tester, 'G');
      expect(_key('score-task-fixed'), findsNothing);
      await tester.tap(_key('score-change-task'));
      await tester.pumpAndSettle();
      expect(find.byType(ContestScoringPage), findsNothing);
    });

    testWidgets('is fixed once the round has a score', (tester) async {
      await _pump(tester, 'A10');
      await _open(tester);
      await tester.enterText(_attempt(1), '100');
      await _enter(tester);
      expect(_key('score-task-fixed'), findsOneWidget);
      expect(_key('score-change-task'), findsNothing);
    });

    testWidgets('missing: says why, and lists the pilots closed', (
      tester,
    ) async {
      await _pump(tester, null);
      expect(find.text(_words.scoreNoTaskTitle(1)), findsOneWidget);
      expect(_key('score-choose-task'), findsOneWidget);
      expect(find.text(_words.scoreNoTaskRow(1)), findsNWidgets(2));
      await tester.tap(_row(1));
      await tester.pumpAndSettle();
      expect(_attempt(1), findsNothing);
      expect(_key('score-band-${_id(1)}'), findsNothing);
      await tester.tap(_key('round-picker'));
      await tester.pumpAndSettle();
      expect(find.text('Round 1 · No task'), findsOneWidget);
      expect(find.text(_words.scorePickerNoTaskNote), findsWidgets);
    });

    testWidgets('changed on another device: the times are listed', (
      tester,
    ) async {
      final server = await _pump(tester, 'H');
      await _open(tester);
      await tester.enterText(_attempt(1), '100');
      await tester.enterText(_attempt(2), '200');
      await tester.pump();
      server
        ..flyTasks({1: 'I'})
        ..entryStatus = 409
        ..entryCode = 'task_changed';
      await tester.tap(_key('score-save-${_id(1)}'));
      await tester.pumpAndSettle();
      final banner = _key('score-task-changed');
      expect(
        find.descendant(
          of: banner,
          matching: find.textContaining('now Task I: Three longest flights'),
        ),
        findsOneWidget,
      );
      expect(_in(banner, 'Ann Lee: 1:00.0 · 200'), findsOneWidget);
      expect(_in(_row(1), _words.scoreReenterForTask('I')), findsOneWidget);
      expect(_field(tester, _attempt(1)).controller!.text, isEmpty);
      await tester.tap(_key('score-task-changed-enter'));
      await tester.pumpAndSettle();
      expect(_focused(tester, _attempt(1)), isTrue);
    });

    testWidgets('is named in the round picker and for the breadcrumb', (
      tester,
    ) async {
      await _pump(tester, 'G');
      await tester.pumpAndSettle();
      expect(ScoringPlace.current.value?.round, 1);
      expect(ScoringPlace.current.value?.task?.letter, 'G');
      await tester.tap(_key('round-picker'));
      await tester.pumpAndSettle();
      expect(find.text('Round 1 · G: Five longest flights'), findsOneWidget);
      expect(find.textContaining(_words.scorePickerCanChange), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
      await tester.pumpAndSettle();
      expect(ScoringPlace.current.value, isNull);
    });
  });

  testWidgets('a stale row compares the attempts', (tester) async {
    final first = scoringAssignmentId(1, 1);
    final server = await _pump(
      tester,
      'B10',
      seed: (s) => s.seedScore(first, attemptTimes([30])),
    );
    await _open(tester);
    await tester.enterText(_attempt(1), '100');
    await tester.pump();
    server
      ..seedCorrection(first, attemptTimes([90]), 'Elsewhere')
      ..entryStatus = 409
      ..entryCode = 'stale_revision';
    await tester.tap(_key('score-save-${_id(1)}'));
    await tester.pumpAndSettle();
    expect(_key('attempts-comparison'), findsOneWidget);
    expect(find.text(_words.scoreStaleDiffers('1:30.0')), findsOneWidget);
    await tester.tap(_key('score-take-theirs'));
    await tester.pumpAndSettle();
    expect(_field(tester, _attempt(1)).controller!.text, '1:30.0');
  });

  testWidgets('Score check informs without asking for anything', (
    tester,
  ) async {
    await _pump(
      tester,
      'G',
      seed: (s) => s
        ..seedScore(scoringAssignmentId(1, 1), attemptTimes([60, 60]))
        ..seedScore(scoringAssignmentId(1, 2), <String, Object?>{}),
    );
    await tester.tap(_key('score-check'));
    await tester.pumpAndSettle();
    expect(find.text(_words.scoreCheckSummary(0, 2)), findsOneWidget);
    expect(find.text(_words.scoreCheckInformationNote), findsOneWidget);
    expect(find.text('Information: 2 of 5 attempts entered'), findsOneWidget);
  });

  testWidgets('the history shows the attempts', (tester) async {
    await _pump(
      tester,
      'G',
      seed: (s) =>
          s.seedScore(scoringAssignmentId(1, 1), attemptTimes([121.4, 0])),
    );
    await tester.tap(_key('row-menu-${_id(1)}'));
    await tester.pumpAndSettle();
    await tester.tap(_key('menu-history'));
    await tester.pumpAndSettle();
    expect(find.text('2:01.4 · 0'), findsOneWidget);
  });

  testWidgets('a locked contest shows the attempts and takes none', (
    tester,
  ) async {
    await _pump(
      tester,
      'G',
      seed: (s) {
        s.seedScore(scoringAssignmentId(1, 1), attemptTimes([121.4]));
        s.lockedScores.add(scoringAssignmentId(1, 1));
      },
    );
    expect(_field(tester, _attempt(1)).enabled, isFalse);
    expect(_field(tester, _attempt(1)).controller!.text, '2:01.4');
  });

  group('the layout', () {
    double top(WidgetTester t, int n) => t.getTopLeft(_attempt(n)).dy;

    for (final (width, scale) in [
      (1280.0, 1.0),
      (900.0, 1.0),
      (700.0, 1.0),
      (400.0, 1.0),
      (1280.0, 1.3),
      (700.0, 1.3),
      (400.0, 1.3),
    ]) {
      for (final task in ['G', 'E10', 'A10', null]) {
        testWidgets('${task ?? 'no task'} at $width, text $scale', (
          tester,
        ) async {
          await _pump(tester, task, size: Size(width, 1300), textScale: scale);
          expect(tester.takeException(), isNull);
          if (task == null) return;
          await _open(tester);
          await tester.enterText(_attempt(1), '1:75');
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
          expect(tester.getSize(_attempt(1)).height, greaterThanOrEqualTo(48));
        });
      }
    }

    testWidgets('five attempts share one line when wide', (tester) async {
      await _pump(tester, 'G');
      expect(top(tester, 5), top(tester, 1));
      await _pump(tester, 'G', size: const Size(400, 1300));
      expect(top(tester, 2), top(tester, 1));
      expect(top(tester, 3), greaterThan(top(tester, 1)));
    });
  });
}
