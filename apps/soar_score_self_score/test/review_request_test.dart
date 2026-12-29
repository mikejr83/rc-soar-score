import 'dart:async';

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
import 'package:soar_score_self_score/widgets/review/review_form.dart';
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
  _Repository({
    this.review,
    List<Object>? answers,
    this.unavailable,
    this.locked = false,
  }) : answers = answers ?? [];

  ScoreReviewRequest? review;
  Map<String, Object?> stored = _stored;
  int revision = 7;
  final List<Object> answers;
  final ReviewUnavailable? unavailable;
  final bool locked;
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
      locked: locked,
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
  SelfScoreRepository repo, {
  Size size = const Size(800, 2400),
  String initialLocation = '/start',
  bool settle = true,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final router = GoRouter(
    initialLocation: initialLocation,
    routes: [
      GoRoute(path: '/start', builder: (context, state) => home),
      GoRoute(
        path: '/contests/:c/pilots/:p/rounds/:r',
        builder: (context, state) => ScoreEntryPage(
          contestId: state.pathParameters['c']!,
          pilotId: state.pathParameters['p']!,
          roundId: state.pathParameters['r']!,
        ),
      ),
      // A sibling of the score page, as in the app's router.
      GoRoute(
        path: '/contests/:c/pilots/:p/rounds/:r/review',
        builder: (context, state) => ReviewPage(
          contestId: state.pathParameters['c']!,
          pilotId: state.pathParameters['p']!,
          roundId: state.pathParameters['r']!,
        ),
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
  if (settle) {
    await tester.pumpAndSettle();
  } else {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<void> _openReview(
  WidgetTester tester,
  _Repository repository, {
  Size size = const Size(800, 2400),
}) => _pump(
  tester,
  const ReviewPage(
    contestId: SampleData.contestId,
    pilotId: '12',
    roundId: '4',
  ),
  repository,
  size: size,
);

/// A phone: the review form does not fit, so its lazy list unmounts what is
/// scrolled away.
const _phone = Size(390, 700);

/// Scrolls to Send, changes the time and taps Send on a phone-size screen.
Future<void> _sendOnPhone(WidgetTester tester) async {
  await tester.enterText(find.byType(TextField).at(0), '930');
  await tester.pumpAndSettle();
  final send = find.text('Send review request');
  await tester.dragUntilVisible(
    send,
    find.byType(Scrollable).first,
    const Offset(0, -200),
  );
  await tester.tap(send);
  await tester.pumpAndSettle();
}

/// Whether [finder] is on screen and can take a tap, with no scrolling.
bool _reachable(WidgetTester tester, Finder finder) =>
    finder.hitTestable().evaluate().isNotEmpty;

/// Note lengths shared by the form and the API rule (code points of the
/// trimmed note; `reviewMessageMaxLength` on the server).
final _noteCases = <(String, String, bool)>[
  ('499 letters', 'a' * 499, false),
  ('500 letters', 'a' * 500, false),
  ('501 letters', 'a' * 501, true),
  // A decomposed é is two code points and one grapheme.
  ('499 letters and a decomposed é', '${'a' * 499}e\u0301', true),
  ('498 letters and a decomposed é', '${'a' * 498}e\u0301', false),
  // A family emoji is five code points and one grapheme.
  (
    '495 letters and a family emoji',
    '${'a' * 495}\u{1F468}\u200D\u{1F469}\u200D\u{1F467}',
    false,
  ),
  (
    '496 letters and a family emoji',
    '${'a' * 496}\u{1F468}\u200D\u{1F469}\u200D\u{1F467}',
    true,
  ),
  ('500 letters and trailing spaces', '${'a' * 500}   ', false),
];

Future<void> _openEntry(
  WidgetTester tester,
  _Repository repository, {
  bool settle = true,
}) => _pump(
  tester,
  settle: settle,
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

/// Holds the review read of one pilot until [release] completes.
class _HeldRepository extends _Repository {
  _HeldRepository({required this.heldPilot, super.answers});

  final String heldPilot;
  final release = Completer<void>();

  @override
  Future<ScoreReview> scoreReview(
    String contestId,
    String pilotId,
    int round, {
    int flight = 1,
  }) async {
    if (pilotId == heldPilot) await release.future;
    return super.scoreReview(contestId, pilotId, round, flight: flight);
  }
}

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

    testWidgets('a locked score still offers Request review and says so', (
      tester,
    ) async {
      await _openEntry(tester, _Repository(locked: true));
      expect(find.text('Request review'), findsOneWidget);
      expect(find.byKey(const ValueKey('review-locked-note')), findsOneWidget);
      await tester.tap(find.text('Request review'));
      await tester.pumpAndSettle();
      expect(find.text('Request a review'), findsOneWidget);
      expect(
        find.textContaining('This score is locked. You can still ask'),
        findsOneWidget,
      );
      expect(_sendButton(tester).onPressed, isNull);
    });

    testWidgets('an unlocked score has no locked note', (tester) async {
      await _openEntry(tester, _Repository());
      expect(find.byKey(const ValueKey('review-locked-note')), findsNothing);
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

    testWidgets('a failed read leaves the score alone and offers Try again', (
      tester,
    ) async {
      await _openEntry(tester, _ThrowingRepository());
      expect(find.text('Time flown'), findsOneWidget);
      expect(find.text('Request review'), findsNothing);
      expect(
        find.text(
          'Could not check whether this score can be reviewed. Check your '
          'connection and try again.',
        ),
        findsOneWidget,
      );
      expect(find.widgetWithText(OutlinedButton, 'Try again'), findsOneWidget);
    });

    testWidgets('Try again loads the review status again', (tester) async {
      final repository = _FlakyRepository();
      await _openEntry(tester, repository);
      expect(find.text('Request review'), findsNothing);
      await tester.ensureVisible(find.text('Try again'));
      await tester.tap(find.text('Try again'));
      await tester.pumpAndSettle();
      expect(repository.reads, 2);
      expect(find.text('Try again'), findsNothing);
      expect(find.text('Request review'), findsOneWidget);
    });

    testWidgets('shows progress while the status loads', (tester) async {
      final repository = _HeldRepository(heldPilot: '12');
      await _openEntry(tester, repository, settle: false);
      expect(find.byType(CircularProgressIndicator), findsWidgets);
      repository.release.complete();
      await tester.pumpAndSettle();
      expect(find.text('Request review'), findsOneWidget);
    });
  });

  group('the note length', () {
    for (final (name, note, tooLong) in _noteCases) {
      test('the rule counts $name as ${tooLong ? 'too long' : 'fine'}', () {
        expect(reviewNoteTooLong(note), tooLong);
      });

      testWidgets('the form treats $name like the API', (tester) async {
        final repository = _Repository(
          answers: [ReviewAccepted(_request(ReviewStatus.open))],
        );
        await _openReview(tester, repository);
        await tester.enterText(find.byType(TextField).at(0), '930');
        await tester.enterText(find.byType(TextField).at(3), note);
        await tester.pumpAndSettle();
        expect(
          find.textContaining('The note is too long'),
          tooLong ? findsOneWidget : findsNothing,
        );
        expect(_sendButton(tester).onPressed, tooLong ? isNull : isNotNull);
        if (!tooLong) {
          await tester.tap(find.text('Send review request'));
          await tester.pumpAndSettle();
          expect(repository.sent.single.message, note.trim());
        }
      });
    }

    testWidgets('a note the server refuses is explained beside its field', (
      tester,
    ) async {
      final repository = _Repository(
        answers: [
          const ReviewRefused(code: 'validation_failed', fields: {'message'}),
        ],
      );
      await _openReview(tester, repository);
      await tester.enterText(find.byType(TextField).at(0), '930');
      await tester.enterText(find.byType(TextField).at(3), 'fine here');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Send review request'));
      await tester.pumpAndSettle();
      expect(find.textContaining('The note is too long'), findsOneWidget);
      expect(
        find.text('Check your values. The request was not sent.'),
        findsNothing,
      );
      // Editing the note clears the server's word.
      await tester.enterText(find.byType(TextField).at(3), 'fine');
      await tester.pumpAndSettle();
      expect(find.textContaining('The note is too long'), findsNothing);
    });
  });

  group('zero reasons', () {
    testWidgets('one at a time, and the read-only form shows what was sent', (
      tester,
    ) async {
      const proposal = {'no_altitude_recorded': true};
      final repository = _Repository(
        answers: [
          ReviewAccepted(_request(ReviewStatus.open, components: proposal)),
        ],
      )..stored = const {'out_of_bounds': true};
      await _openReview(tester, repository);
      SwitchListTile row(String label) => tester.widget<SwitchListTile>(
        find.widgetWithText(SwitchListTile, label),
      );
      expect(row('Out of bounds').value, isTrue);

      await tester.tap(
        find.widgetWithText(SwitchListTile, 'No altitude recorded'),
      );
      await tester.pumpAndSettle();
      expect(row('Out of bounds').value, isFalse);
      expect(row('No altitude recorded').value, isTrue);

      await tester.tap(find.text('Send review request'));
      await tester.pumpAndSettle();
      expect(repository.sent.single.components, proposal);
      expect(row('Out of bounds').value, isFalse);
      expect(row('No altitude recorded').value, isTrue);
    });

    testWidgets('a zero reason shows late landing cleared before sending', (
      tester,
    ) async {
      final repository = _Repository(
        answers: [
          ReviewAccepted(
            _request(
              ReviewStatus.open,
              components: const {'no_altitude_recorded': true},
            ),
          ),
        ],
      )..stored = const {'time_flown': 540, 'late_landing': true};
      await _openReview(tester, repository);
      final late = find.widgetWithText(SwitchListTile, 'Late landing');
      expect(tester.widget<SwitchListTile>(late).value, isTrue);

      await tester.tap(
        find.widgetWithText(SwitchListTile, 'No altitude recorded'),
      );
      await tester.pumpAndSettle();
      expect(tester.widget<SwitchListTile>(late).value, isFalse);
      // The change marker sits in the Late landing row itself.
      expect(
        find.descendant(of: late, matching: find.text('Changed')),
        findsOneWidget,
      );

      await tester.tap(find.text('Send review request'));
      await tester.pumpAndSettle();
      expect(repository.sent.single.components, {'no_altitude_recorded': true});
    });

    testWidgets('turning a reason off leaves the others alone', (tester) async {
      final repository = _Repository()..stored = const {'out_of_bounds': true};
      await _openReview(tester, repository);
      await tester.tap(find.widgetWithText(SwitchListTile, 'Out of bounds'));
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<SwitchListTile>(
              find.widgetWithText(SwitchListTile, 'Out of bounds'),
            )
            .value,
        isFalse,
      );
    });
  });

  group('switching pilots', () {
    testWidgets('a queued retry never goes out under the next pilot', (
      tester,
    ) async {
      final repository = _HeldRepository(
        heldPilot: '13',
        answers: [
          const SelfScoreOfflineException('offline'),
          ReviewAccepted(_request(ReviewStatus.open)),
        ],
      );
      late BuildContext inside;
      // Start on pilot 12's review through the route itself, so the switch
      // below is a change of parameters on the same route.
      await _pump(
        tester,
        const SizedBox(),
        repository,
        initialLocation:
            '/contests/${SampleData.contestId}/pilots/12/rounds/4/review',
      );
      inside = tester.element(find.byType(ReviewPage));
      await tester.enterText(find.byType(TextField).at(0), '930');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Send review request'));
      await tester.pump();
      await tester.pump();
      expect(find.text('Not sent yet'), findsOneWidget);
      expect(repository.sent.single.pilotId, '12');

      // A helper moves straight to the next pilot, whose answer is slow.
      GoRouter.of(inside)
          .go('/contests/${SampleData.contestId}/pilots/13/rounds/4/review');
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 11));
      expect(repository.sent, hasLength(1));
      expect(find.text('Not sent yet'), findsNothing);

      repository.release.complete();
      await tester.pumpAndSettle();
      expect(repository.sent, hasLength(1));
      expect(_sendButton(tester).onPressed, isNull);
    });
  });

  group('on a phone-size screen', () {
    testWidgets('a lost connection leaves Try again now in reach', (
      tester,
    ) async {
      final repository = _Repository(
        answers: [
          const SelfScoreOfflineException('offline'),
          ReviewAccepted(_request(ReviewStatus.open)),
        ],
      );
      await _openReview(tester, repository, size: _phone);
      await _sendOnPhone(tester);
      expect(_reachable(tester, find.text('Try again now')), isTrue);

      await tester.tap(find.text('Try again now'));
      await tester.pumpAndSettle();
      expect(repository.sent, hasLength(2));
      expect(
        repository.sent.first.clientMutationId,
        repository.sent.last.clientMutationId,
      );
      expect(_reachable(tester, find.text('Review requested')), isTrue);
    });

    testWidgets('a changed score leaves the reload action in reach', (
      tester,
    ) async {
      final repository = _Repository(
        answers: [const ReviewRefused(code: 'score_changed')],
      );
      await _openReview(tester, repository, size: _phone);
      await _sendOnPhone(tester);
      expect(_reachable(tester, find.text('Look at the score again')), isTrue);

      // Reloading shows the new revision, and the next request carries it.
      repository
        ..revision = 8
        ..stored = const {
          'time_flown': 560,
          'launch_height': 45,
          'landing': 'good',
        }
        ..answers.add(ReviewAccepted(_request(ReviewStatus.open)));
      await tester.tap(find.text('Look at the score again'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).at(0), '930');
      await tester.pumpAndSettle();
      await tester.dragUntilVisible(
        find.text('Send review request'),
        find.byType(Scrollable).first,
        const Offset(0, -200),
      );
      await tester.tap(find.text('Send review request'));
      await tester.pumpAndSettle();
      expect(repository.sent.last.baseScoreRevision, 8);
      expect(repository.sent.last.components['time_flown'], 570);
    });

    testWidgets('a plain refusal is in view', (tester) async {
      final repository = _Repository(
        answers: [const ReviewRefused(code: 'review_closed')],
      );
      await _openReview(tester, repository, size: _phone);
      await _sendOnPhone(tester);
      expect(_reachable(tester, find.byIcon(Icons.error_outline)), isTrue);
    });

    testWidgets('an accepted request shows its status card', (tester) async {
      final repository = _Repository(
        answers: [ReviewAccepted(_request(ReviewStatus.open))],
      );
      await _openReview(tester, repository, size: _phone);
      await _sendOnPhone(tester);
      expect(_reachable(tester, find.text('Review requested')), isTrue);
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

    testWidgets('the header names the pilot and the round', (tester) async {
      await _openReview(tester, _Repository());
      expect(find.textContaining(', pilot '), findsOneWidget);
      expect(find.textContaining('Round 4'), findsOneWidget);
    });

    testWidgets('invalid height and penalty explain themselves', (
      tester,
    ) async {
      await _openReview(tester, _Repository());
      await tester.enterText(find.byType(TextField).at(1), '0');
      await tester.enterText(find.byType(TextField).at(2), '-3');
      await tester.pumpAndSettle();
      expect(find.text('Enter whole metres above zero.'), findsOneWidget);
      expect(find.text('Enter whole points, zero or more.'), findsOneWidget);
      expect(_sendButton(tester).onPressed, isNull);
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

    testWidgets('a time typed with a decimal comma can be sent', (
      tester,
    ) async {
      final repository = _Repository(
        answers: [ReviewAccepted(_request(ReviewStatus.open))],
      );
      await _openReview(tester, repository);
      await tester.enterText(find.byType(TextField).at(0), '930,4');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Send review request'));
      await tester.pumpAndSettle();
      expect(repository.sent.single.components['time_flown'], 570.4);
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

    testWidgets('superseded and locked: read-only, with the changes marked', (
      tester,
    ) async {
      await _openReview(
        tester,
        _Repository(
          review: _request(
            ReviewStatus.superseded,
            components: const {
              'time_flown': 570,
              'launch_height': 50,
              'landing': 'good',
            },
          ),
          unavailable: ReviewUnavailable.locked,
        ),
      );
      expect(find.text('Send review request'), findsNothing);
      expect(
        tester.widget<TextField>(find.byType(TextField).at(0)).enabled,
        isFalse,
      );
      // Time and height differ from the stored score; landing does not.
      expect(find.text('Changed'), findsNWidgets(2));
    });

    testWidgets('superseded and locked, unchanged: nothing is marked', (
      tester,
    ) async {
      await _openReview(
        tester,
        _Repository(
          review: _request(ReviewStatus.superseded, components: _stored),
          unavailable: ReviewUnavailable.locked,
        ),
      );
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

/// Fails the first review read, then answers.
class _FlakyRepository extends _Repository {
  @override
  Future<ScoreReview> scoreReview(
    String contestId,
    String pilotId,
    int round, {
    int flight = 1,
  }) async {
    if (reads == 0) {
      reads++;
      throw const SelfScoreLoadException('down');
    }
    return super.scoreReview(contestId, pilotId, round, flight: flight);
  }
}
