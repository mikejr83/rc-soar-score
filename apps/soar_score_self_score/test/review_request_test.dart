import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soar_score_self_score/data/sample_data.dart';
import 'package:soar_score_self_score/data/sample_self_score_repository.dart';
import 'package:soar_score_self_score/data/score_changes.dart';
import 'package:soar_score_self_score/data/self_score_repository.dart';
import 'package:soar_score_self_score/data/self_score_scope.dart';
import 'package:soar_score_self_score/l10n/app_localization_delegates.dart';
import 'package:soar_score_self_score/models/entry_context.dart';
import 'package:soar_score_self_score/models/score_review.dart';
import 'package:soar_score_self_score/pages/review_page.dart';
import 'package:soar_score_self_score/pages/score_entry_page.dart';
import 'package:soar_score_self_score/session/guest_session_scope.dart';
import 'package:soar_score_self_score/session/guest_session_store.dart';
import 'package:soar_score_self_score/session/key_value_store.dart';
import 'package:soar_score_self_score/session/score_draft_store.dart';

const _stored = <String, Object?>{
  'time_flown': 540,
  'launch_height': 45,
  'landing': 'good',
};

/// A stored score with a scripted review state.
class _Repository extends SampleSelfScoreRepository {
  _Repository({this.review, List<Object>? answers, this.unavailable})
    : answers = answers ?? [];

  ScoreReviewRequest? review;
  Map<String, Object?> stored = _stored;
  int revision = 7;
  final List<Object> answers;
  final ReviewUnavailable? unavailable;
  int reads = 0;
  final sent = <ReviewSubmission>[];

  @override
  Future<EntryContext> entryContext(
    String contestId,
    String pilotId,
    int round, {
    int? flight,
  }) async {
    final base = await super.entryContext(
      contestId,
      pilotId,
      round,
      flight: flight,
    );
    return EntryContext(
      pilotName: base.pilotName,
      pilotNumber: base.pilotNumber,
      round: base.round,
      roundCount: base.roundCount,
      group: base.group,
      lane: base.lane,
      landingTable: base.landingTable,
      alreadySubmitted: true,
      submittedScore: const SubmittedScore(components: _stored),
    );
  }

  @override
  Future<ScoreReview> scoreReview(
    String contestId,
    String pilotId,
    int round, {
    int flight = 1,
  }) async {
    reads++;
    return ScoreReview(
      scoreRevision: revision,
      components: stored,
      available: unavailable == null && !(review?.isOpen ?? false),
      unavailable: unavailable,
      request: review,
    );
  }

  @override
  Future<ReviewResult> requestReview(ReviewSubmission submission) async {
    sent.add(submission);
    final answer = answers.removeAt(0);
    if (answer is ReviewResult) return answer;
    throw answer;
  }
}

ScoreReviewRequest _request(
  ReviewStatus status, {
  Map<String, Object?> components = const {
    'time_flown': 570,
    'launch_height': 45,
    'landing': 'good',
  },
  String? message,
  String? decision,
  String by = 'pilot',
}) => ScoreReviewRequest(
  id: 'r1',
  status: status,
  components: components,
  requestedBy: by,
  message: message,
  decisionMessage: decision,
);

Future<void> _pump(
  WidgetTester tester,
  Widget home,
  SelfScoreRepository repo,
) async {
  tester.view.physicalSize = const Size(800, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final router = GoRouter(
    initialLocation: '/start',
    routes: [
      GoRoute(path: '/start', builder: (context, state) => home),
      GoRoute(
        path: '/contests/:c/pilots/:p/rounds/:r',
        builder: (context, state) => ScoreEntryPage(
          contestId: state.pathParameters['c']!,
          pilotId: state.pathParameters['p']!,
          roundId: state.pathParameters['r']!,
        ),
        routes: [
          GoRoute(
            path: 'review',
            builder: (context, state) => ReviewPage(
              contestId: state.pathParameters['c']!,
              pilotId: state.pathParameters['p']!,
              roundId: state.pathParameters['r']!,
            ),
          ),
        ],
      ),
    ],
  );
  await tester.pumpWidget(
    GuestSessionScope(
      store: MemoryGuestSessionStore(),
      child: ScoreDraftScope(
        store: ScoreDraftStore(MemoryKeyValueStore()),
        child: SelfScoreScope(
          repository: repo,
          child: MaterialApp.router(
            localizationsDelegates: appLocalizationDelegates,
            routerConfig: router,
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _openReview(WidgetTester tester, _Repository repository) => _pump(
  tester,
  const ReviewPage(
    contestId: SampleData.contestId,
    pilotId: '12',
    roundId: '4',
  ),
  repository,
);

Future<void> _openEntry(WidgetTester tester, _Repository repository) => _pump(
  tester,
  const ScoreEntryPage(
    contestId: SampleData.contestId,
    pilotId: '12',
    roundId: '4',
  ),
  repository,
);

FilledButton _sendButton(WidgetTester tester) => tester.widget<FilledButton>(
  find.widgetWithText(FilledButton, 'Send review request'),
);

void main() {
  setUp(() => scoreChanges.value = 0);

  group('the review card on a submitted score', () {
    testWidgets('offers Request review when one can be made', (tester) async {
      await _openEntry(tester, _Repository());
      expect(find.text('Request review'), findsOneWidget);
      await tester.tap(find.text('Request review'));
      await tester.pumpAndSettle();
      expect(find.text('Request a review'), findsOneWidget);
    });

    testWidgets('shows nothing when no review can be requested', (
      tester,
    ) async {
      await _openEntry(
        tester,
        _Repository(unavailable: ReviewUnavailable.locked),
      );
      expect(find.text('Request review'), findsNothing);
      expect(find.text('Review'), findsNothing);
    });

    testWidgets('shows a waiting request and links to it', (tester) async {
      await _openEntry(
        tester,
        _Repository(review: _request(ReviewStatus.open)),
      );
      expect(find.text('Review requested'), findsOneWidget);
      expect(find.text('Request review'), findsNothing);
      expect(find.text('View review request'), findsOneWidget);
    });

    testWidgets('a failed read leaves the score alone', (tester) async {
      await _openEntry(tester, _ThrowingRepository());
      expect(find.text('Time flown'), findsOneWidget);
      expect(find.text('Request review'), findsNothing);
    });
  });

  group('requesting a review', () {
    testWidgets('starts from the stored score with Send off', (tester) async {
      await _openReview(tester, _Repository());
      expect(
        tester.widget<TextField>(find.byType(TextField).at(0)).controller!.text,
        '900',
      );
      expect(
        tester.widget<TextField>(find.byType(TextField).at(1)).controller!.text,
        '45',
      );
      expect(_sendButton(tester).onPressed, isNull);
      expect(find.text('Change a value to send a request.'), findsOneWidget);
      expect(find.text('Changed'), findsNothing);
    });

    testWidgets('Send turns on after a change and marks it', (tester) async {
      await _openReview(tester, _Repository());
      await tester.enterText(find.byType(TextField).at(0), '930');
      await tester.pumpAndSettle();
      expect(_sendButton(tester).onPressed, isNotNull);
      expect(find.text('Changed'), findsOneWidget);
      // Typing the stored value back leaves nothing to send.
      await tester.enterText(find.byType(TextField).at(0), '900');
      await tester.pumpAndSettle();
      expect(_sendButton(tester).onPressed, isNull);
      expect(find.text('Changed'), findsNothing);
    });

    testWidgets('a zero flag is a change and clears the flight values', (
      tester,
    ) async {
      await _openReview(tester, _Repository());
      await tester.tap(find.widgetWithText(SwitchListTile, 'Out of bounds'));
      await tester.pumpAndSettle();
      expect(_sendButton(tester).onPressed, isNotNull);
      expect(
        tester.widget<TextField>(find.byType(TextField).at(0)).controller!.text,
        isEmpty,
      );
    });

    testWidgets('an invalid value keeps Send off', (tester) async {
      await _openReview(tester, _Repository());
      await tester.enterText(find.byType(TextField).at(0), '675');
      await tester.pumpAndSettle();
      expect(_sendButton(tester).onPressed, isNull);
    });

    testWidgets('sends the changed score, the note and the revision', (
      tester,
    ) async {
      final repository = _Repository(
        answers: [
          ReviewAccepted(
            _request(ReviewStatus.open, message: 'Timer started late'),
          ),
        ],
      );
      await _openReview(tester, repository);
      await tester.enterText(find.byType(TextField).at(0), '930');
      await tester.enterText(
        find.byType(TextField).at(3),
        'Timer started late',
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Send review request'));
      await tester.pumpAndSettle();

      final sent = repository.sent.single;
      expect(sent.round, 4);
      expect(sent.baseScoreRevision, 7);
      expect(sent.message, 'Timer started late');
      expect(sent.clientMutationId, startsWith('review-12-4-'));
      expect(sent.components, {
        'time_flown': 570,
        'launch_height': 45,
        'landing': 'good',
      });
      expect(scoreChanges.value, 1);
      // Read-only now, with the request's state and the changed marker.
      expect(find.text('Review requested'), findsOneWidget);
      expect(find.text('Send review request'), findsNothing);
      expect(find.text('Changed'), findsOneWidget);
      expect(
        tester.widget<TextField>(find.byType(TextField).at(0)).enabled,
        isFalse,
      );
    });

    testWidgets('a lost connection queues it and retries with the same id', (
      tester,
    ) async {
      final repository = _Repository(
        answers: [
          const SelfScoreOfflineException('offline'),
          ReviewAccepted(_request(ReviewStatus.open)),
        ],
      );
      await _openReview(tester, repository);
      await tester.enterText(find.byType(TextField).at(0), '930');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Send review request'));
      await tester.pumpAndSettle();
      expect(find.text('Not sent yet'), findsOneWidget);
      expect(find.text('Review requested'), findsNothing);

      await tester.tap(find.text('Try again now'));
      await tester.pumpAndSettle();
      expect(find.text('Review requested'), findsOneWidget);
      expect(repository.sent, hasLength(2));
      expect(
        repository.sent[1].clientMutationId,
        repository.sent[0].clientMutationId,
      );
      expect(repository.sent[1].components, repository.sent[0].components);
    });

    testWidgets('a queued request sends itself again after a while', (
      tester,
    ) async {
      final repository = _Repository(
        answers: [
          const SelfScoreOfflineException('offline'),
          ReviewAccepted(_request(ReviewStatus.open)),
        ],
      );
      await _openReview(tester, repository);
      await tester.enterText(find.byType(TextField).at(0), '930');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Send review request'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 11));
      await tester.pumpAndSettle();
      expect(repository.sent, hasLength(2));
      expect(find.text('Review requested'), findsOneWidget);
    });

    testWidgets('a refusal explains itself and offers to look again', (
      tester,
    ) async {
      final repository = _Repository(
        answers: [const ReviewRefused(code: 'score_changed')],
      );
      await _openReview(tester, repository);
      await tester.enterText(find.byType(TextField).at(0), '930');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Send review request'));
      await tester.pumpAndSettle();

      expect(
        find.textContaining('The score changed since you opened this page'),
        findsOneWidget,
      );
      expect(find.text('Send review request'), findsOneWidget);
      final reads = repository.reads;
      await tester.tap(find.text('Look at the score again'));
      await tester.pumpAndSettle();
      expect(repository.reads, reads + 1);
    });

    testWidgets('a stored time with more places than tenths is kept', (
      tester,
    ) async {
      final repository =
          _Repository(answers: [ReviewAccepted(_request(ReviewStatus.open))])
            ..stored = {
              'time_flown': 390.04,
              'launch_height': 45,
              'landing': 'good',
            };
      await _openReview(tester, repository);
      // Untouched, the form is the score as entered: nothing to send.
      expect(_sendButton(tester).onPressed, isNull);
      // A change to another value keeps the stored time exactly.
      await tester.tap(find.widgetWithText(SwitchListTile, 'Late landing'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Send review request'));
      await tester.pumpAndSettle();
      expect(repository.sent.single.components['time_flown'], 390.04);
    });

    testWidgets('looking again rebuilds the form from the refreshed score', (
      tester,
    ) async {
      final repository = _Repository(
        answers: [const ReviewRefused(code: 'score_changed')],
      );
      await _openReview(tester, repository);
      await tester.enterText(find.byType(TextField).at(1), '50');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Send review request'));
      await tester.pumpAndSettle();
      // A director's correction changed the time while the form was open.
      repository
        ..stored = {'time_flown': 600, 'launch_height': 45, 'landing': 'good'}
        ..revision = 8;
      await tester.tap(find.text('Look at the score again'));
      await tester.pumpAndSettle();
      // The form shows the new score with nothing changed, not the old
      // fields under the new revision.
      expect(
        tester.widget<TextField>(find.byType(TextField).at(0)).controller!.text,
        '1000',
      );
      expect(
        tester.widget<TextField>(find.byType(TextField).at(1)).controller!.text,
        '45',
      );
      expect(_sendButton(tester).onPressed, isNull);
    });

    testWidgets('a queued request beside a closed one shows both', (
      tester,
    ) async {
      final repository = _Repository(
        review: _request(ReviewStatus.superseded),
        answers: [const SelfScoreOfflineException('offline')],
      );
      await _openReview(tester, repository);
      await tester.enterText(find.byType(TextField).at(0), '930');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Send review request'));
      await tester.pumpAndSettle();
      expect(find.text('Review closed'), findsOneWidget);
      expect(find.text('Not sent yet'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('a locked score cannot be reviewed', (tester) async {
      await _openReview(
        tester,
        _Repository(unavailable: ReviewUnavailable.locked),
      );
      expect(find.textContaining('This score is locked'), findsOneWidget);
      expect(find.text('Send review request'), findsNothing);
      expect(
        tester.widget<TextField>(find.byType(TextField).at(0)).enabled,
        isFalse,
      );
    });
  });

  group('a request on view', () {
    testWidgets('waiting: read-only with the changed values marked', (
      tester,
    ) async {
      await _openReview(
        tester,
        _Repository(
          review: _request(
            ReviewStatus.open,
            message: 'Timer started late',
            by: 'helper',
          ),
        ),
      );
      expect(find.text('Review requested'), findsOneWidget);
      expect(find.text('Requested by a helper'), findsOneWidget);
      expect(
        tester.widget<TextField>(find.byType(TextField).at(0)).controller!.text,
        '930',
      );
      expect(find.text('Changed'), findsOneWidget);
      expect(find.text('Timer started late'), findsOneWidget);
      expect(find.text('Send review request'), findsNothing);
    });

    testWidgets('rejected: shows the director\'s message', (tester) async {
      await _openReview(
        tester,
        _Repository(
          unavailable: ReviewUnavailable.closed,
          review: _request(
            ReviewStatus.rejected,
            decision: 'The logger shows 9:00.',
          ),
        ),
      );
      expect(find.text('Review rejected'), findsOneWidget);
      expect(
        find.text('Message from the director: The logger shows 9:00.'),
        findsOneWidget,
      );
      expect(find.text('Send review request'), findsNothing);
    });

    testWidgets('approved: says so and marks nothing', (tester) async {
      await _openReview(
        tester,
        _Repository(
          unavailable: ReviewUnavailable.closed,
          review: _request(ReviewStatus.approved),
        ),
      );
      expect(find.text('Review approved'), findsOneWidget);
      expect(find.text('Changed'), findsNothing);
    });

    testWidgets('superseded: closed, and a new request can be written', (
      tester,
    ) async {
      await _openReview(
        tester,
        _Repository(review: _request(ReviewStatus.superseded, message: 'old')),
      );
      expect(find.text('Review closed'), findsOneWidget);
      // The old note is not carried into the new request.
      expect(find.text('old'), findsNothing);
      expect(find.text('Send review request'), findsOneWidget);
    });
  });
}

class _ThrowingRepository extends _Repository {
  @override
  Future<ScoreReview> scoreReview(
    String contestId,
    String pilotId,
    int round, {
    int flight = 1,
  }) => throw const SelfScoreLoadException('down');
}
