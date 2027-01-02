import 'dart:async';

import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soar_score_core/soar_score_core.dart' show f3kTaskCatalogue;
import 'package:soar_score_self_score/data/f3k_sample_self_score_repository.dart';
import 'package:soar_score_self_score/data/sample_data.dart';
import 'package:soar_score_self_score/data/self_score_repository.dart';
import 'package:soar_score_self_score/data/self_score_scope.dart';
import 'package:soar_score_self_score/l10n/app_localization_delegates.dart';
import 'package:soar_score_self_score/models/entry_context.dart';
import 'package:soar_score_self_score/models/guest_session.dart';
import 'package:soar_score_self_score/models/round_task.dart';
import 'package:soar_score_self_score/models/score_submission.dart';
import 'package:soar_score_self_score/pages/score_entry_page.dart';
import 'package:soar_score_self_score/session/guest_session_scope.dart';
import 'package:soar_score_self_score/session/guest_session_store.dart';
import 'package:soar_score_self_score/session/key_value_store.dart';
import 'package:soar_score_self_score/session/score_draft_store.dart';
import 'package:soar_score_self_score/widgets/entry/attempt_row.dart';
import 'package:soar_score_ui/soar_score_ui.dart';

import 'support/brand_fonts.dart';

const _offline = SelfScoreOfflineException('offline');

/// Round 4 for [code], which the test can change as the director would. Each
/// send takes the next of [answers]; without one the sample scores it.
class _Repository extends F3kSampleSelfScoreRepository {
  _Repository(this.code, {List<Object>? answers, this.timeDecimals = 1})
    : answers = answers ?? [];

  /// Null while the round has no task.
  String? code;
  final int timeDecimals;
  final List<Object> answers;
  final sent = <ScoreSubmission>[];
  bool failsToLoad = false;

  /// Holds back the next answer about the round, which then says what was true
  /// when it was asked.
  Completer<void>? slowLoad;

  /// What the server holds for the flight once someone scored it.
  SubmittedScore? stored;

  @override
  Future<EntryContext> entryContext(
    String contestId,
    String pilotId,
    int round, {
    int? flight,
  }) async {
    if (failsToLoad) throw _offline;
    final code = this.code;
    if (slowLoad case final slow?) {
      slowLoad = null;
      await slow.future;
    }
    return EntryContext(
      pilotName: 'Jane Smith',
      pilotNumber: 12,
      round: round,
      roundCount: 8,
      group: 'B',
      lane: 1,
      landingTable: const [],
      matrixRevision: 3,
      timeDecimals: timeDecimals,
      decimalPlaces: 1,
      alreadySubmitted: stored != null,
      submittedScore: stored,
    ).withTask(RoundTask.ofCode(code));
  }

  @override
  Future<SubmitResult> submitScore(ScoreSubmission submission) async {
    sent.add(submission);
    if (answers.isEmpty) return const ScoreAccepted();
    final answer = answers.removeAt(0);
    if (answer is Future<SubmitResult>) return answer;
    if (answer is SubmitResult) return answer;
    throw answer;
  }
}

class _Helper extends MemoryGuestSessionStore {
  @override
  GuestSession? read() => GuestSession(
    contestId: SampleData.contestId,
    contestName: 'F3K',
    pilotId: '12',
    expiresAt: DateTime.utc(2100),
    role: 'helper',
    pilotName: 'Sam Park',
  );
}

Future<void> _pump(
  WidgetTester tester,
  SelfScoreRepository repository, {
  ScoreDraftStore? drafts,
  GuestSessionStore? sessions,
  Size size = const Size(390, 2000),
  double textScale = 1,
  ThemeData? theme,
  String round = '4',
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    GuestSessionScope(
      store: sessions ?? MemoryGuestSessionStore(),
      child: ScoreDraftScope(
        store: drafts ?? ScoreDraftStore(MemoryKeyValueStore()),
        child: SelfScoreScope(
          repository: repository,
          child: MaterialApp(
            theme: theme ?? SelfScoreAppTheme.lightTheme,
            localizationsDelegates: appLocalizationDelegates,
            builder: (context, child) => MediaQuery.withClampedTextScaling(
              minScaleFactor: textScale,
              maxScaleFactor: textScale,
              child: child!,
            ),
            home: ScoreEntryPage(
              key: UniqueKey(),
              contestId: SampleData.contestId,
              pilotId: '12',
              roundId: round,
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Finder _field(int number) =>
    find.byType(TextField, skipOffstage: false).at(number - 1);

String _text(WidgetTester tester, int number) =>
    tester.widget<TextField>(_field(number)).controller!.text;

/// Types [times] into the attempts from the first, leaving empty ones alone,
/// then leaves the last field.
Future<void> _type(WidgetTester tester, List<String> times) async {
  for (final (i, time) in times.indexed) {
    if (time.isEmpty) continue;
    await tester.ensureVisible(_field(i + 1));
    await tester.pumpAndSettle();
    await tester.enterText(_field(i + 1), time);
  }
  await _leave(tester);
}

Future<void> _leave(WidgetTester tester) async {
  FocusManager.instance.primaryFocus?.unfocus();
  await tester.pumpAndSettle();
}

Future<void> _submit(
  WidgetTester tester, [
  String label = 'Submit score',
]) async {
  await tester.ensureVisible(find.text(label, skipOffstage: false));
  await tester.pumpAndSettle();
  await tester.tap(find.text(label));
  await tester.pumpAndSettle();
}

Map<String, Object?> _components(List<double> times) => {
  for (final (i, time) in times.indexed) RoundTask.attemptKey(i + 1): time,
};

Future<void> _comeBack(WidgetTester tester) async {
  for (final state in [
    AppLifecycleState.inactive,
    AppLifecycleState.hidden,
    AppLifecycleState.inactive,
    AppLifecycleState.resumed,
  ]) {
    tester.binding.handleAppLifecycleStateChanged(state);
  }
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(loadBrandFonts);

  testWidgets('each task has its own number of fields', (tester) async {
    for (final task in f3kTaskCatalogue) {
      await _pump(tester, _Repository(task.code));
      expect(
        find.byType(AttemptRow),
        findsNWidgets(task.attemptCount),
        reason: task.code,
      );
      expect(find.text('Launch height (m)'), findsNothing);
      expect(find.text('Landing'), findsNothing);
      expect(find.text('Flight penalty'), findsNothing);
      expect(tester.takeException(), isNull, reason: task.code);
    }
  });

  group('the worked examples of the brief', () {
    for (final (code, typed, raw) in [
      ('A10', ['412.3'], '252.3'),
      ('B10', ['55', '125'], '140.0'),
      ('B10', ['320', '0'], '200.0'),
      ('C3', ['45', '50', '35'], '130.0'),
      ('E10', ['45', '50', '47'], '142.0'),
      ('E10', ['320', '300', '230.3'], '530.3'),
      ('G', ['201.4', '200.6', '159.2', '158.0', '157.5'], '594.7'),
      ('G', ['200', '159.9', '159.8', '159.6', '159.2'], '595.0'),
      ('H', ['103.0', '359.0', '302.0', '130.0'], '569.0'),
      ('H', ['105.4'], '65.4'),
      ('H', ['400.2', '300.1', '200.1', '59.4'], '596.0'),
      ('K', ['101', '128.5', '0', '220', '305'], '468.5'),
    ]) {
      testWidgets('$code $typed is $raw', (tester) async {
        final repository = _Repository(code);
        await _pump(tester, repository);
        await _type(tester, typed);
        expect(find.text('$raw points'), findsOneWidget);
        await _submit(tester);
        expect(repository.sent.single.taskCode, code);
        expect(repository.sent.single.components, hasLength(typed.length));
      });
    }
  });

  testWidgets('task A: one attempt', (tester) async {
    await _pump(tester, _Repository('A10'));
    expect(find.text('Enter the last attempt'), findsOneWidget);
    expect(find.text('A: Last flight'), findsOneWidget);
    expect(find.textContaining('Most it can score 5:00'), findsOneWidget);
    expect(find.textContaining('Working time 10:00'), findsOneWidget);
    expect(
      find.textContaining('Leave it empty if it was not flown.'),
      findsOneWidget,
    );
    expect(find.text('No attempts entered yet.'), findsOneWidget);
  });

  testWidgets('task C says each launch has its own window', (tester) async {
    await _pump(tester, _Repository('C3'));
    expect(
      find.text('No single working time: each launch has its own window'),
      findsOneWidget,
    );
    await _type(tester, ['45', '400']);
    expect(
      find.text(
        'Longer than 3:33, from the launch signal to the end of the landing '
        'window. Check the time.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('task E takes credited times and refuses a 0', (tester) async {
    final repository = _Repository('E10');
    await _pump(tester, repository);
    expect(
      find.text('Enter one credited time for each target met'),
      findsOneWidget,
    );
    expect(find.textContaining('Most for each the target'), findsOneWidget);
    expect(find.textContaining('Type the credited time:'), findsOneWidget);
    await tester.enterText(_field(1), '45');
    await tester.enterText(_field(2), '0');
    await tester.pump();
    const refused =
        'Poker does not take 0. Leave a target that was not met empty.';
    expect(find.text(refused), findsNothing, reason: 'still being typed');
    await _leave(tester);
    expect(find.text(refused), findsOneWidget);
    await _submit(tester);
    expect(
      find.text('Not sent. Fix the marked time, then submit.'),
      findsOneWidget,
    );
    expect(repository.sent, isEmpty);
    // Fewer targets than three is normal.
    await tester.enterText(_field(2), '');
    await _leave(tester);
    expect(find.textContaining('not flown.'), findsNothing);
    await _submit(tester);
    expect(repository.sent.single.components, {'attempt_1_time': 45.0});
  });

  testWidgets('task G: how each time reads, counts and adds up', (
    tester,
  ) async {
    await _pump(tester, _Repository('G'));
    await tester.enterText(_field(1), '158.2');
    await tester.pump();
    expect(find.text('Reads 1:58.2'), findsOneWidget);
    await tester.enterText(_field(2), '201,4');
    await tester.pump();
    expect(_text(tester, 1), '1:58.2');
    expect(find.text('Reads 2:01.4, counts 2:00'), findsOneWidget);
    await tester.enterText(_field(3), '0');
    await tester.enterText(_field(4), '200');
    await _leave(tester);
    expect(_text(tester, 2), '2:01.4');
    expect(_text(tester, 3), '0');
    expect(_text(tester, 4), '2:00.0', reason: 'always the decimals');
    expect(find.text('Counts 2:00'), findsOneWidget);
    expect(find.text('Scored zero'), findsOneWidget);

    expect(find.text('2:01.4, counts 2:00'), findsOneWidget);
    expect(find.text('0, scored zero'), findsOneWidget);
    expect(find.text('358.2 points'), findsOneWidget);
    expect(
      find.text('4 of 5 attempts entered. The other one counts as not flown.'),
      findsOneWidget,
    );
    expect(
      find.text('Worked out on this phone and not sent yet.'),
      findsOneWidget,
    );
  });

  testWidgets('the limit on the total is explained', (tester) async {
    await _pump(tester, _Repository('G'));
    await _type(tester, ['200', '159.9', '159.8', '159.6', '159.2']);
    expect(find.text('598.5 counted, limited to 595.0'), findsOneWidget);
    expect(
      find.text(
        'The 10:00 working time, less 1 second for each of the 5 attempts '
        'that scored.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('task H matches by length and keeps the fields in place', (
    tester,
  ) async {
    await _pump(tester, _Repository('H'));
    await _type(tester, ['103.0', '359.0', '302.0']);
    expect(find.text('Matched to 2:00'), findsOneWidget);
    expect(find.text('Matched to 4:00'), findsOneWidget);
    final top = tester.getTopLeft(_field(3));
    await _type(tester, ['', '', '', '130.0']);
    expect(find.text('Matched to 1:00 · counts 1:00'), findsOneWidget);
    expect(_text(tester, 1), '1:03.0');
    expect(tester.getTopLeft(_field(3)), top);
  });

  testWidgets('task K and M show the targets in order', (tester) async {
    await _pump(tester, _Repository('K'));
    for (final target in ['1:00', '1:30', '2:00', '2:30', '3:00']) {
      expect(find.text('target $target'), findsOneWidget);
    }
    expect(find.text('For fly-offs'), findsNothing);
    await _pump(tester, _Repository('M'));
    for (final target in ['3:00', '5:00', '7:00']) {
      expect(find.text('target $target'), findsOneWidget);
    }
    expect(find.text('M: Huge Ladder'), findsOneWidget);
    expect(find.text('For fly-offs'), findsOneWidget);
  });

  testWidgets('a contest that times whole seconds', (tester) async {
    await _pump(tester, _Repository('G', timeDecimals: 0));
    expect(find.textContaining('Type 158 for 1:58.'), findsOneWidget);
    await _type(tester, ['158']);
    expect(_text(tester, 1), '1:58');
    expect(find.text('118 points'), findsOneWidget);
    await _type(tester, ['158.2']);
    expect(
      find.text('This contest times whole seconds, so no decimals.'),
      findsOneWidget,
    );
  });

  group('errors', () {
    testWidgets('seconds over 59 wait until the field is left', (tester) async {
      await _pump(tester, _Repository('G'));
      const message =
          'The last two digits are seconds, so they must be 00 to 59.';
      await tester.enterText(_field(1), '75');
      await tester.pump();
      expect(find.text(message), findsNothing);
      await _leave(tester);
      expect(find.text(message), findsOneWidget);
      expect(_text(tester, 1), '75', reason: 'what was typed stays');
      expect(
        find.text('Fix the marked attempt to see the raw score.'),
        findsOneWidget,
      );
    });

    testWidgets('decimals and the working time show at once', (tester) async {
      await _pump(tester, _Repository('G'));
      await tester.enterText(_field(1), '158.25');
      await tester.pump();
      expect(
        find.text('This contest times to 1 decimal place at most.'),
        findsOneWidget,
      );
      await tester.enterText(_field(1), '1000.1');
      await tester.pump();
      expect(
        find.text('Longer than the 10:00 working time. Check the time.'),
        findsOneWidget,
      );
    });

    testWidgets('a gap is marked after Submit, and focused', (tester) async {
      final repository = _Repository('G');
      await _pump(tester, repository);
      await _type(tester, ['158.2', '', '157']);
      final gap = find.textContaining('Empty before a later attempt.');
      expect(gap, findsNothing);
      // The score still builds up.
      expect(find.text('235.2 points'), findsOneWidget);
      await _submit(tester);
      expect(gap, findsOneWidget);
      expect(
        find.text('Not sent. Fix the marked attempt, then submit.'),
        findsOneWidget,
      );
      expect(tester.widget<TextField>(_field(2)).focusNode!.hasFocus, isTrue);
      expect(repository.sent, isEmpty);
    });

    testWidgets('a total over the working time is the form\'s', (tester) async {
      final repository = _Repository('G');
      await _pump(tester, repository);
      await _type(tester, ['205', '205', '205', '205', '205']);
      const reason =
          'The attempts add up to 10:25.0, more than the 10:00 working time. '
          'Check your times.';
      expect(find.text(reason), findsOneWidget);
      expect(find.textContaining('points'), findsNothing);
      await _submit(tester);
      expect(find.text('Not sent. $reason'), findsOneWidget);
      expect(repository.sent, isEmpty);
    });
  });

  group('zero', () {
    testWidgets('is asked about once, and only after Submit', (tester) async {
      final repository = _Repository('G');
      await _pump(tester, repository);
      const question =
          'No attempts are entered. Jane Smith scores zero for this round.';
      expect(find.text(question), findsNothing);
      // A double tap does not answer the question.
      await tester.tap(find.text('Submit score'));
      await tester.pump();
      await tester.tap(find.text('Submit a zero'));
      await tester.pump();
      expect(find.text(question), findsOneWidget);
      expect(repository.sent, isEmpty);
      await tester.pump(const Duration(milliseconds: 600));
      await _submit(tester, 'Submit a zero');
      expect(repository.sent.single.components, isEmpty);
      expect(repository.sent.single.taskCode, 'G');
    });

    testWidgets('going back and typing both cancel it', (tester) async {
      final repository = _Repository('G');
      await _pump(tester, repository);
      await _type(tester, ['0', '0']);
      await _submit(tester);
      expect(
        find.text(
          'Every attempt is a zero. Jane Smith scores zero for this '
          'round.',
        ),
        findsOneWidget,
      );
      await tester.tap(find.text('Go back to the attempts'));
      await tester.pumpAndSettle();
      expect(find.text('Submit a zero'), findsNothing);
      expect(tester.widget<TextField>(_field(1)).focusNode!.hasFocus, isTrue);
      await _submit(tester);
      await tester.enterText(_field(1), '30');
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('Submit a zero'), findsNothing);
      await _submit(tester);
      expect(repository.sent, hasLength(1));
    });
  });

  group('submitted', () {
    Future<void> send(
      WidgetTester tester,
      String code,
      List<String> typed,
      ScoreDetails details,
    ) async {
      final repository = _Repository(
        code,
        answers: [ScoreAccepted(flightScore: '974.6', details: details)],
      );
      await _pump(tester, repository);
      await _type(tester, typed);
      await _submit(tester);
      if (find.text('Submit a zero').evaluate().isNotEmpty) {
        await tester.pump(const Duration(seconds: 1));
        await _submit(tester, 'Submit a zero');
      }
    }

    testWidgets('shows the attempts and scores of the server', (tester) async {
      await send(
        tester,
        'G',
        ['201.4', '0'],
        const ScoreDetails(
          rawScore: '120',
          rawValue: 120,
          roundScore: '974',
          roundValue: 974,
          enteredBy: 'Jane Smith',
          attempts: [
            AttemptResult(
              number: 1,
              enteredSeconds: 121.4,
              countedSeconds: 120,
            ),
            AttemptResult(number: 2, enteredSeconds: 0, countedSeconds: 0),
          ],
        ),
      );
      expect(find.text('Submitted score'), findsOneWidget);
      expect(find.text('G: Five longest flights'), findsOneWidget);
      expect(find.textContaining('Enter the 5 longest'), findsNothing);
      expect(find.byType(TextField), findsNothing);
      expect(find.text('2:01.4, counts 2:00'), findsOneWidget);
      expect(find.text('0, scored zero'), findsOneWidget);
      expect(find.text('Not flown'), findsNWidgets(3));
      expect(find.text('120.0 points'), findsOneWidget);
      expect(find.text('974.0'), findsOneWidget);
      expect(find.text('Score: 974.6'), findsNothing);
      expect(find.text('Entered by Jane Smith'), findsOneWidget);
      expect(find.text('This score is read-only.'), findsOneWidget);
      expect(find.text('See group results'), findsOneWidget);
    });

    testWidgets('a confirmed zero says so', (tester) async {
      await send(
        tester,
        'G',
        const [],
        const ScoreDetails(
          rawScore: '0',
          rawValue: 0,
          roundScore: '0',
          roundValue: 0,
          attempts: [],
        ),
      );
      expect(find.text('Zero recorded'), findsOneWidget);
      expect(find.text('No attempts entered'), findsOneWidget);
      expect(find.text('0.0 points'), findsOneWidget);
    });
  });

  group('no task', () {
    testWidgets('says why, and takes the task once it is set', (tester) async {
      final repository = _Repository(null);
      await _pump(tester, repository);
      expect(find.text('Task not set yet'), findsOneWidget);
      expect(find.text('Submit score'), findsNothing);
      expect(find.byType(TextField), findsNothing);
      repository.code = 'I';
      await _comeBack(tester);
      expect(find.text('I: Three longest flights'), findsOneWidget);
      expect(find.text('The task has changed'), findsNothing);
      expect(find.byType(TextField), findsNWidgets(3));
    });
  });

  group('a changed task', () {
    const typed = ['103.0', '359.0', '302.0', '130.0'];
    const now =
        'Round 4 is now Task I (it was Task H). Your times for Task H were '
        '1:03.0, 3:59.0, 3:02.0 and 1:30.0. Enter the times for Task I.';
    const taskI = 'I: Three longest flights';

    testWidgets('while typing clears the fields and keeps the times', (
      tester,
    ) async {
      final repository = _Repository('H');
      final drafts = ScoreDraftStore(MemoryKeyValueStore());
      await _pump(tester, repository, drafts: drafts);
      await _type(tester, typed);
      repository.code = 'I';
      await _comeBack(tester);
      expect(find.text('The task has changed'), findsOneWidget);
      expect(find.text(now), findsOneWidget);
      expect(find.text(taskI), findsOneWidget);
      expect([for (var i = 1; i <= 3; i++) _text(tester, i)], ['', '', '']);

      // Typing does not take the old times away, and neither does a reload.
      await _type(tester, ['300']);
      expect(find.text(now), findsOneWidget);
      await _pump(tester, repository, drafts: drafts);
      expect(find.text(now), findsOneWidget);
      expect(_text(tester, 1), '3:00.0');

      await _submit(tester);
      expect(repository.sent.single.taskCode, 'I');
      expect(repository.sent.single.components, {'attempt_1_time': 180.0});
      expect(find.text(now), findsNothing);
      expect(drafts.read(SampleData.contestId, '12', 4), isNull);
    });

    testWidgets('found on opening the page again', (tester) async {
      final repository = _Repository('H');
      final drafts = ScoreDraftStore(MemoryKeyValueStore());
      await _pump(tester, repository, drafts: drafts);
      await _type(tester, typed);
      repository.code = 'I';
      await _pump(tester, repository, drafts: drafts);
      expect(find.text(now), findsOneWidget);
      expect(find.byType(TextField), findsNWidgets(3));
    });

    testWidgets('a check that fails changes nothing', (tester) async {
      final repository = _Repository('H');
      await _pump(tester, repository);
      await _type(tester, typed);
      repository.failsToLoad = true;
      await _comeBack(tester);
      expect(_text(tester, 1), '1:03.0');
      expect(find.byType(TextField), findsNWidgets(4));
    });

    testWidgets('refused by the server says that no score was sent', (
      tester,
    ) async {
      final repository = _Repository(
        'H',
        answers: [
          ScoreRejected(
            code: 'task_changed',
            message: '',
            currentTask: RoundTask.ofCode('I'),
          ),
        ],
      );
      await _pump(tester, repository);
      await _type(tester, typed);
      await _submit(tester);
      expect(
        find.text('The task has changed. No score was sent.'),
        findsOneWidget,
      );
      expect(
        find.text(
          'Your score for Task H was waiting on this phone. It did not reach '
          'the contest director.',
        ),
        findsOneWidget,
      );
      expect(find.text(now), findsOneWidget);
      expect(find.text(taskI), findsOneWidget);
      expect(find.text('Submit score'), findsOneWidget);
    });

    testWidgets('names the pilot when a helper enters', (tester) async {
      final repository = _Repository('H');
      await _pump(tester, repository, sessions: _Helper());
      await _type(tester, ['103.0']);
      repository.code = 'I';
      await _comeBack(tester);
      expect(
        find.textContaining("Jane Smith's time for Task H was 1:03.0."),
        findsOneWidget,
      );
    });

    testWidgets('a score waiting to be sent keeps its task over a reload', (
      tester,
    ) async {
      final repository = _Repository('H', answers: [_offline]);
      final drafts = ScoreDraftStore(MemoryKeyValueStore());
      await _pump(tester, repository, drafts: drafts);
      await _type(tester, typed);
      await _submit(tester);
      expect(find.text('Not sent yet'), findsOneWidget);

      // The round is Task I by the time the page opens again.
      final answer = Completer<SubmitResult>();
      repository
        ..code = 'I'
        ..answers.add(answer.future);
      await _pump(tester, repository, drafts: drafts);
      expect(find.text('H: One, two, three, four'), findsOneWidget);
      expect(_text(tester, 2), '3:59.0');
      expect(find.text('The task has changed'), findsNothing);
      final [first, second] = repository.sent;
      expect(second.taskCode, 'H');
      expect(second.clientMutationId, first.clientMutationId);
      expect(second.components, _components([63, 239, 182, 90]));

      answer.complete(
        ScoreRejected(
          code: 'task_changed',
          message: '',
          currentTask: RoundTask.ofCode('I'),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        find.text('The task has changed. No score was sent.'),
        findsOneWidget,
      );
      expect(find.text('Not sent yet'), findsNothing);
      expect(find.text(now), findsOneWidget);

      // The notice and the old times survive another reload.
      await _pump(tester, repository, drafts: drafts);
      expect(
        find.text('The task has changed. No score was sent.'),
        findsOneWidget,
      );
      expect(find.text(now), findsOneWidget);
      expect(repository.sent, hasLength(2));
    });

    testWidgets('a waiting score the server already has is accepted', (
      tester,
    ) async {
      final repository = _Repository('H', answers: [_offline]);
      final drafts = ScoreDraftStore(MemoryKeyValueStore());
      await _pump(tester, repository, drafts: drafts);
      await _type(tester, typed);
      await _submit(tester);
      await _pump(tester, repository, drafts: drafts);
      expect(find.text('Submitted score'), findsOneWidget);
      expect(repository.sent, hasLength(2));
    });

    group('a score someone else sent first shows under its own task', () {
      const attempts = [
        AttemptResult(number: 1, enteredSeconds: 63, countedSeconds: 60),
        AttemptResult(number: 2, enteredSeconds: 110, countedSeconds: 110),
      ];
      const details = ScoreDetails(
        rawScore: '170',
        rawValue: 170,
        roundScore: '900',
        roundValue: 900,
        enteredBy: 'Sam Park',
        attempts: attempts,
      );
      const first = ScoreAlreadySubmitted(flightScore: '900', details: details);
      final stored = SubmittedScore(
        components: _components([63, 110]),
        flightScore: '900',
        details: details,
      );

      void expectTaskH() {
        expect(find.text('Submitted score'), findsOneWidget);
        expect(find.text('H: One, two, three, four'), findsOneWidget);
        expect(find.text('1:03.0, counts 1:00'), findsOneWidget);
        expect(find.text('1:50.0'), findsOneWidget);
        expect(find.text('Not flown'), findsNWidgets(2));
        expect(find.text('Entered by Sam Park'), findsOneWidget);
      }

      for (final (name, opened) in [('another', 'A10'), ('no', null)]) {
        for (final fails in [false, true]) {
          testWidgets('opened with $name task, then changed'
              '${fails ? ', and the round cannot be read' : ''}', (
            tester,
          ) async {
            final repository = _Repository(opened, answers: [first]);
            await _pump(tester, repository);
            repository.code = 'H';
            await _comeBack(tester);
            await _type(tester, ['30']);
            repository
              ..stored = stored
              ..failsToLoad = fails;
            await _submit(tester);
            expectTaskH();
          });
        }
      }

      testWidgets('a change this phone never saw', (tester) async {
        final repository = _Repository('A10', answers: [first]);
        final drafts = ScoreDraftStore(MemoryKeyValueStore());
        await _pump(tester, repository, drafts: drafts);
        await _type(tester, ['30']);
        repository
          ..code = 'H'
          ..stored = stored;
        await _submit(tester);
        expect(repository.sent.single.taskCode, 'A10');
        expectTaskH();
        expect(drafts.read(SampleData.contestId, '12', 4), isNull);
      });

      testWidgets('a waiting score for the old task, and the round cannot be '
          'read', (tester) async {
        final repository = _Repository('A10', answers: [_offline]);
        final drafts = ScoreDraftStore(MemoryKeyValueStore());
        await _pump(tester, repository, drafts: drafts);
        await _type(tester, ['30']);
        await _submit(tester);
        final answer = Completer<SubmitResult>();
        repository
          ..code = 'H'
          ..answers.add(answer.future);
        await _pump(tester, repository, drafts: drafts);
        repository.failsToLoad = true;
        answer.complete(first);
        await tester.pumpAndSettle();
        expectTaskH();
      });
    });

    for (final isRefused in [false, true]) {
      testWidgets('a late answer about the old task is ignored after '
          '${isRefused ? 'a refused score' : 'a newer check'}', (tester) async {
        final repository = _Repository(
          'H',
          answers: [
            if (isRefused)
              ScoreRejected(
                code: 'task_changed',
                message: '',
                currentTask: RoundTask.ofCode('I'),
              ),
          ],
        );
        final drafts = ScoreDraftStore(MemoryKeyValueStore());
        await _pump(tester, repository, drafts: drafts);
        await _type(tester, typed);
        final slow = repository.slowLoad = Completer<void>();
        await _comeBack(tester);
        repository.code = 'I';
        isRefused ? await _submit(tester) : await _comeBack(tester);
        await _type(tester, ['222']);

        slow.complete();
        await tester.pumpAndSettle();
        expect(find.text(taskI), findsOneWidget);
        expect(_text(tester, 1), '2:22.0');
        expect(find.text(now), findsOneWidget);
        final draft = drafts.read(SampleData.contestId, '12', 4)!;
        expect(draft.taskCode, 'I');
        expect(draft.attempts.first, '222');
        expect(draft.replaced?.attempts, typed);
      });
    }

    testWidgets('a task taken away leaves the times readable', (tester) async {
      final repository = _Repository(
        'H',
        answers: [const ScoreRejected(code: 'task_not_set', message: '')],
      );
      await _pump(tester, repository);
      await _type(tester, typed);
      await _submit(tester);
      expect(find.text('Task not set yet'), findsOneWidget);
      expect(
        find.textContaining('Round 4 has no task now (it was Task H).'),
        findsOneWidget,
      );
      expect(find.textContaining('1:03.0, 3:59.0'), findsOneWidget);
      // The task comes back, and so do its times.
      repository.code = 'H';
      await _comeBack(tester);
      expect(_text(tester, 1), '1:03.0');
      expect(find.textContaining('it was Task H'), findsNothing);
    });
  });

  group('on a phone', () {
    const phone = Size(390, 420);

    testWidgets('a refused Submit goes up to the attempt that is wrong', (
      tester,
    ) async {
      await _pump(tester, _Repository('G'), size: phone);
      await _type(tester, ['175', '157', '156', '155', '154']);
      await _submit(tester);
      expect(tester.widget<TextField>(_field(1)).focusNode!.hasFocus, isTrue);
      expect(_field(1).hitTestable(), findsOneWidget);
    });

    testWidgets('pins the instruction and goes on to the next attempt', (
      tester,
    ) async {
      final repository = _Repository('G');
      await _pump(tester, repository, size: phone);
      expect(find.text('Task G'), findsNothing);
      await tester.ensureVisible(_field(1));
      await tester.tap(_field(1));
      await tester.pumpAndSettle();
      expect(find.text('Task G'), findsOneWidget);
      expect(find.text('Raw score –'), findsOneWidget);

      for (var i = 1; i <= 5; i++) {
        final field = tester.widget<TextField>(_field(i));
        expect(field.focusNode!.hasFocus, isTrue, reason: 'attempt $i');
        tester.testTextInput.enterText('158.2');
        await tester.pump();
        final bar = tester
            .getTopLeft(find.textContaining('Raw score ').last)
            .dy;
        final next = i < 5 ? i + 1 : i;
        expect(
          tester.getBottomLeft(_field(next)).dy,
          lessThan(bar),
          reason: 'attempt $next is in view while $i is typed',
        );
        if (i < 5) {
          await tester.tap(
            find.widgetWithText(OutlinedButton, 'Attempt ${i + 1}'),
          );
          await tester.pumpAndSettle();
        }
      }
      expect(find.text('Raw score 591.0 points'), findsOneWidget);
      await tester.tap(find.text('Check'));
      await tester.pumpAndSettle();
      expect(find.text('Task G'), findsNothing);
      expect(
        find.text('Check before you submit').hitTestable(),
        findsOneWidget,
      );
      expect(repository.sent, isEmpty);
    });

    testWidgets('a filled field opens selected, with what was typed', (
      tester,
    ) async {
      await _pump(tester, _Repository('G'));
      await _type(tester, ['158.2', '157']);
      await tester.tap(_field(1));
      await tester.pumpAndSettle();
      final controller = tester.widget<TextField>(_field(1)).controller!;
      expect(controller.text, '158.2');
      expect(
        controller.selection,
        const TextSelection(baseOffset: 0, extentOffset: 5),
      );
    });

    testWidgets('says how far over the working time the times are', (
      tester,
    ) async {
      await _pump(tester, _Repository('G'));
      for (var i = 1; i <= 5; i++) {
        await tester.enterText(_field(i), '205');
      }
      await tester.pump();
      expect(
        find.text('Adds up to 10:25.0, over the 10:00 working time'),
        findsOneWidget,
      );
    });
  });

  testWidgets('the description opens while typing and changes nothing', (
    tester,
  ) async {
    await _pump(tester, _Repository('H'));
    await tester.enterText(_field(1), '103.0');
    await tester.enterText(_field(2), '75');
    final controller = tester.widget<TextField>(_field(2)).controller!
      ..selection = const TextSelection.collapsed(offset: 1);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Task H'));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('Any number of launches in 10:00, in any order.'),
      findsOneWidget,
    );
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();
    expect(_text(tester, 1), '1:03.0');
    expect(controller.text, '75');
    expect(controller.selection, const TextSelection.collapsed(offset: 1));
    expect(tester.widget<TextField>(_field(2)).focusNode!.hasFocus, isTrue);
    expect(
      find.text('The last two digits are seconds, so they must be 00 to 59.'),
      findsNothing,
      reason: 'the field was not left',
    );
  });

  testWidgets('a screen reader hears each state', (tester) async {
    final handle = tester.ensureSemantics();
    await _pump(tester, _Repository('H'));
    await _type(tester, ['401.4', '0', '75']);
    String label(int number) =>
        tester.getSemantics(_field(number)).label.replaceAll('\n', ' ');
    expect(
      label(1),
      contains('Attempt 1, 4:01.4, counts 4:00, matched to 4:00'),
    );
    expect(label(2), contains('Attempt 2, scored zero'));
    expect(label(3), contains('Attempt 3. The last two digits are seconds'));
    expect(label(4), contains('Attempt 4, not flown'));
    expect(
      tester.getSemantics(_field(3)).getSemanticsData().validationResult,
      SemanticsValidationResult.invalid,
    );
    expect(
      find.bySemanticsLabel('About Task H: One, two, three, four'),
      findsOneWidget,
    );
    handle.dispose();
  });

  for (final (name, theme) in [
    ('light', SelfScoreAppTheme.lightTheme),
    ('dark', SelfScoreAppTheme.darkTheme),
  ]) {
    testWidgets('$name theme at 130% text fits 390 px', (tester) async {
      final handle = tester.ensureSemantics();
      for (final code in ['A10', 'C5', 'E10', 'G', 'H', 'K', 'M']) {
        await _pump(
          tester,
          _Repository(code),
          size: const Size(390, 2600),
          textScale: 1.3,
          theme: theme,
        );
        await _type(
          tester,
          [
            '401.4',
            '0',
            '75',
          ].take(find.byType(TextField).evaluate().length).toList(),
        );
        expect(tester.takeException(), isNull, reason: code);
        await tester.tap(_field(1));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: '$code typing');
        await expectLater(tester, meetsGuideline(textContrastGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        for (final field in find.byType(TextField).evaluate()) {
          expect(field.size!.height, greaterThanOrEqualTo(56));
        }
      }
      handle.dispose();
    });
  }
}
