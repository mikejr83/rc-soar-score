import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soar_score_core/soar_score_core.dart'
    show F3kAttempts, f3kTaskCatalogue;
import 'package:soar_score_self_score/data/f3k_sample_self_score_repository.dart';
import 'package:soar_score_self_score/data/sample_data.dart';
import 'package:soar_score_self_score/data/self_score_scope.dart';
import 'package:soar_score_self_score/l10n/app_localization_delegates.dart';
import 'package:soar_score_self_score/models/entry_context.dart';
import 'package:soar_score_self_score/models/round_task.dart';
import 'package:soar_score_self_score/models/score_review.dart';
import 'package:soar_score_self_score/pages/review_page.dart';
import 'package:soar_score_self_score/session/guest_session_scope.dart';
import 'package:soar_score_self_score/session/guest_session_store.dart';
import 'package:soar_score_self_score/widgets/entry/attempt_row.dart';
import 'package:soar_score_ui/soar_score_ui.dart';

import 'support/brand_fonts.dart';

/// A scored round 4 of [code], with the times of [entered].
class _Repository extends F3kSampleSelfScoreRepository {
  _Repository(this.code, this.entered, {this.requested, this.answer});

  final String code;
  final List<double?> entered;

  /// The times of a request that waits for the director.
  final List<double?>? requested;
  final ReviewResult? answer;
  final sent = <ReviewSubmission>[];

  Map<String, Object?> _components(List<double?> times) =>
      F3kAttempts(RoundTask.ofCode(code)!.rules!).componentsOf(times);

  @override
  Future<EntryContext> entryContext(
    String contestId,
    String pilotId,
    int round, {
    int? flight,
  }) async => EntryContext(
    pilotName: 'Jane Smith',
    pilotNumber: 12,
    round: round,
    roundCount: 8,
    group: 'B',
    lane: 1,
    landingTable: const [],
    timeDecimals: 1,
    decimalPlaces: 1,
    alreadySubmitted: true,
  ).withTask(RoundTask.ofCode(code));

  @override
  Future<ScoreReview> scoreReview(
    String contestId,
    String pilotId,
    int round, {
    int flight = 1,
  }) async => ScoreReview(
    scoreRevision: 3,
    components: _components(entered),
    available: requested == null,
    task: RoundTask.ofCode(code),
    request: requested == null
        ? null
        : ScoreReviewRequest(
            id: 'r',
            status: ReviewStatus.open,
            components: _components(requested!),
            requestedBy: 'pilot',
          ),
  );

  @override
  Future<ReviewResult> requestReview(ReviewSubmission submission) async {
    sent.add(submission);
    return answer ?? await super.requestReview(submission);
  }
}

Future<void> _pump(
  WidgetTester tester,
  _Repository repository, {
  Size size = const Size(390, 2000),
  double textScale = 1,
  ThemeData? theme,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    GuestSessionScope(
      store: MemoryGuestSessionStore(),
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
          home: ReviewPage(
            key: UniqueKey(),
            contestId: SampleData.contestId,
            pilotId: '12',
            roundId: '4',
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Finder _field(int number) => find.descendant(
  of: find.byType(AttemptRow).at(number - 1),
  matching: find.byType(TextField),
);

Future<void> _type(WidgetTester tester, int number, String text) async {
  await tester.enterText(_field(number), text);
  await tester.pumpAndSettle();
}

Future<void> _leave(WidgetTester tester) async {
  FocusManager.instance.primaryFocus?.unfocus();
  await tester.pumpAndSettle();
}

bool _canSend(WidgetTester tester) =>
    tester
        .widget<FilledButton>(
          find.widgetWithText(FilledButton, 'Send review request'),
        )
        .onPressed !=
    null;

const _h = [63.0, 239.0, 182.0, 90.0];

void main() {
  setUpAll(loadBrandFonts);

  testWidgets('starts from the score as entered, with nothing to send', (
    tester,
  ) async {
    await _pump(tester, _Repository('H', _h));
    expect(find.text('Enter the 4 longest attempts, in any order'), findsOne);
    expect(find.text('3:59.0'), findsOneWidget);
    expect(find.text('Matched to 1:00 · counts 1:00'), findsOneWidget);
    expect(find.text('Changed'), findsNothing);
    expect(find.text('569.0 points'), findsNWidgets(2));
    expect(find.text('Change a value to send a request.'), findsOneWidget);
    expect(_canSend(tester), isFalse);
  });

  testWidgets('marks a change, shows both raw scores and sends it', (
    tester,
  ) async {
    final repository = _Repository('H', _h);
    await _pump(tester, repository);
    await _type(tester, 4, '150');
    await _leave(tester);
    expect(find.text('Changed'), findsOneWidget);
    expect(find.text('Submitted: 1:30.0'), findsOneWidget);
    expect(find.text('569.0 points'), findsOneWidget);
    expect(find.text('589.0 points'), findsOneWidget);
    await tester.tap(find.text('Send review request'));
    await tester.pumpAndSettle();
    expect(repository.sent.single.components, {
      'attempt_1_time': 63,
      'attempt_2_time': 239,
      'attempt_3_time': 182,
      'attempt_4_time': 110,
    });
    expect(repository.sent.single.baseScoreRevision, 3);
    // What was sent is on view, and nothing can be typed.
    expect(find.text('Review requested'), findsOneWidget);
    expect(find.byType(TextField), findsNothing);
    expect(find.text('1:50.0'), findsOneWidget);
    expect(find.text('Submitted: 1:30.0'), findsOneWidget);
  });

  for (final code in ['F', 'G', 'H', 'I']) {
    testWidgets('task $code: another order is not a change', (tester) async {
      final task = f3kTaskCatalogue.firstWhere((t) => t.code == code);
      await _pump(
        tester,
        _Repository(code, [
          for (var i = 0; i < task.attemptCount; i++) 59.0 - i,
        ]),
      );
      await _type(tester, 1, '58');
      await _type(tester, 2, '59');
      await _leave(tester);
      expect(find.text('Changed'), findsNothing);
      expect(
        find.textContaining('The same times in a different order'),
        findsOneWidget,
      );
      expect(_canSend(tester), isFalse);
    });
  }

  testWidgets('task K: another order is a change', (tester) async {
    await _pump(tester, _Repository('K', const [59, 58, 57, 56, 55]));
    await _type(tester, 1, '58');
    await _type(tester, 2, '59');
    await _leave(tester);
    expect(find.text('Changed'), findsNWidgets(2));
    expect(_canSend(tester), isTrue);
  });

  testWidgets('a zero, an emptied attempt and an added one', (tester) async {
    final repository = _Repository('C3', const [45, 50, null]);
    await _pump(tester, repository);
    await _type(tester, 3, '35');
    await _leave(tester);
    expect(find.text('Submitted: Not flown'), findsOneWidget);
    await _type(tester, 1, '0');
    await _leave(tester);
    expect(find.text('Submitted: 0:45.0'), findsOneWidget);
    expect(find.text('Scored zero'), findsOneWidget);
    expect(_canSend(tester), isTrue);
    // Empty before a later attempt: the reason is there without a Send.
    await _type(tester, 2, '');
    await _leave(tester);
    expect(find.textContaining('Empty before a later attempt'), findsOneWidget);
    expect(_canSend(tester), isFalse);
  });

  testWidgets('a request for a zero is sent without a second question', (
    tester,
  ) async {
    final repository = _Repository('A10', const [252.3]);
    await _pump(tester, repository);
    await _type(tester, 1, '');
    await _leave(tester);
    expect(find.text('0.0 points'), findsOneWidget);
    await tester.tap(find.text('Send review request'));
    await tester.pumpAndSettle();
    expect(repository.sent.single.components, isEmpty);
    expect(find.text('Review requested'), findsOneWidget);
  });

  testWidgets('says why the raw score as requested is not known', (
    tester,
  ) async {
    await _pump(tester, _Repository('G', const [100, 100, 100, 100, 100]));
    for (var i = 1; i <= 5; i++) {
      await _type(tester, i, '205');
    }
    await _leave(tester);
    expect(
      find.textContaining('The attempts add up to 10:25.0'),
      findsOneWidget,
    );
    // Only the score as submitted has points.
    expect(find.textContaining(' points'), findsOneWidget);
    expect(_canSend(tester), isFalse);
  });

  testWidgets('poker refuses a typed 0', (tester) async {
    await _pump(tester, _Repository('E10', const [45, 50, 47]));
    await _type(tester, 3, '0');
    await _leave(tester);
    expect(find.textContaining('Poker does not take 0'), findsOneWidget);
    expect(_canSend(tester), isFalse);
  });

  testWidgets('a refused attempt is marked until it is edited', (tester) async {
    await _pump(
      tester,
      _Repository(
        'H',
        _h,
        answer: const ReviewRefused(
          code: 'validation_failed',
          fields: {'attempt_4_time'},
        ),
      ),
    );
    await _type(tester, 4, '150');
    await _leave(tester);
    await tester.tap(find.text('Send review request'));
    await tester.pumpAndSettle();
    final refused = find.byWidgetPredicate(
      (w) => w is AttemptRow && w.errorText != null,
    );
    expect(refused, findsOneWidget);
    await _type(tester, 4, '151');
    await _leave(tester);
    expect(refused, findsNothing);
  });

  testWidgets('a waiting request is read-only, with its markers', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await _pump(
      tester,
      _Repository('H', _h, requested: const [63, 239, null, 110]),
    );
    expect(find.byType(TextField), findsNothing);
    expect(find.textContaining('in any order'), findsNothing);
    expect(find.text('Not flown'), findsOneWidget);
    expect(find.text('Changed'), findsNWidgets(2));
    expect(find.text('Send review request'), findsNothing);
    expect(
      find.bySemanticsLabel(
        'Attempt 4, 1:50.0, matched to 3:00, changed, submitted as 1:30.0',
      ),
      findsOneWidget,
    );
    expect(
      find.bySemanticsLabel(
        'Attempt 3, not flown, changed, submitted as 3:02.0',
      ),
      findsOneWidget,
    );
    handle.dispose();
  });

  testWidgets('pins the instruction and ends at Send while typing', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await _pump(tester, _Repository('H', _h), size: const Size(390, 480));
    await tester.ensureVisible(_field(4));
    await tester.pumpAndSettle();
    await tester.tap(_field(4));
    await tester.pumpAndSettle();
    expect(find.text('Raw score 569.0 points'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Go to the raw score and Send'));
    await tester.pumpAndSettle();
    expect(find.text('Send review request').hitTestable(), findsOneWidget);
    expect(find.text('Raw score 569.0 points'), findsNothing);
    handle.dispose();
  });

  testWidgets('the description opens and keeps what was typed', (tester) async {
    final handle = tester.ensureSemantics();
    await _pump(tester, _Repository('H', _h));
    await _type(tester, 4, '15');
    await tester.tap(
      find.bySemanticsLabel('About Task H: One, two, three, four'),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('Any number of launches'), findsOneWidget);
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();
    expect(tester.widget<TextField>(_field(4)).controller!.text, '15');
    handle.dispose();
  });

  testWidgets('every task has its review', (tester) async {
    for (final task in f3kTaskCatalogue) {
      await _pump(
        tester,
        _Repository(task.code, [
          for (var i = 0; i < task.attemptCount; i++) 59.0 - i,
        ]),
      );
      expect(find.byType(AttemptRow), findsNWidgets(task.attemptCount));
      await _type(tester, 1, '40');
      expect(_canSend(tester), isTrue, reason: task.code);
    }
  });

  for (final (name, theme) in [
    ('light', SelfScoreAppTheme.lightTheme),
    ('dark', SelfScoreAppTheme.darkTheme),
  ]) {
    testWidgets('$name theme at 130% text fits 390 px', (tester) async {
      final handle = tester.ensureSemantics();
      for (final requested in [
        null,
        const [59.0, 58.0, 110.0, null, 300.0],
      ]) {
        await _pump(
          tester,
          _Repository('K', const [59, 58, 57, 56, 55], requested: requested),
          textScale: 1.3,
          theme: theme,
        );
        if (requested == null) {
          await _type(tester, 5, '500');
          await _leave(tester);
        }
        expect(find.text('Changed'), findsWidgets);
        expect(tester.takeException(), isNull);
        await expectLater(tester, meetsGuideline(textContrastGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      }
      handle.dispose();
    });
  }
}
