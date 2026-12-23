import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soar_score_api/soar_score_api.dart';
import 'package:soar_score_self_score/auth/auth_scope.dart';
import 'package:soar_score_self_score/auth/auth_session.dart';
import 'package:soar_score_self_score/auth/e2e_auth_session.dart';
import 'package:soar_score_self_score/data/api_self_score_repository.dart';
import 'package:soar_score_self_score/data/sample_self_score_repository.dart';
import 'package:soar_score_self_score/data/self_score_repository.dart';
import 'package:soar_score_self_score/data/self_score_scope.dart';
import 'package:soar_score_self_score/l10n/app_localization_delegates.dart';
import 'package:soar_score_self_score/models/contests_view.dart';
import 'package:soar_score_self_score/models/link_candidate.dart';
import 'package:soar_score_self_score/pages/contests_page.dart';
import 'package:soar_score_self_score/session/guest_session_store.dart';
import 'package:soar_score_self_score/widgets/is_this_you_card.dart';
import 'package:soar_score_self_score/widgets/link_candidates_section.dart';

/// Offers one candidate and records the answers; [answer] can fail them.
class _Repository extends SampleSelfScoreRepository {
  _Repository({List<LinkCandidate>? candidates, this.answer})
    : _given = candidates;

  static final _one = [
    LinkCandidate(
      id: 'c1',
      pilotName: 'Penny Pilot',
      contests: [
        LinkCandidateContest(
          name: 'Spring Open',
          startDate: DateTime.utc(2026, 10, 10),
          endDate: DateTime.utc(2026, 10, 11),
        ),
      ],
    ),
  ];

  late final List<LinkCandidate> candidates = _given ?? _one;
  final List<LinkCandidate>? _given;
  final Future<void> Function()? answer;
  final confirmed = <String>[];
  final declined = <String>[];
  int contestLoads = 0;
  int candidateLoads = 0;

  @override
  Future<List<LinkCandidate>> linkCandidates() async {
    candidateLoads++;
    return candidates;
  }

  @override
  Future<void> confirmLinkCandidate(String candidateId) async {
    await answer?.call();
    confirmed.add(candidateId);
  }

  @override
  Future<void> declineLinkCandidate(String candidateId) async {
    await answer?.call();
    declined.add(candidateId);
  }

  @override
  Future<ContestsView> contests() async {
    contestLoads++;
    return ContestsView(
      contests: [
        for (var i = 0; i < manyContests; i++) _summary('Filler $i'),
        if (confirmed.isNotEmpty) _summary('Linked Cup'),
      ],
    );
  }

  /// How many other contests the list holds, to make the page scroll.
  int manyContests = 0;

  static ContestSummary _summary(String name) => ContestSummary(
    participationId: 'p-$name',
    contestId: 'c-$name',
    name: name,
    startDate: DateTime.utc(2026, 10, 10),
    endDate: DateTime.utc(2026, 10, 11),
    phase: ContestPhase.invited,
  );
}

Widget _app(
  SelfScoreRepository repository,
  Widget home, {
  bool signedIn = true,
}) => AuthScope(
  session: E2eAuthSession().._signedInForTest(signedIn),
  child: SelfScoreScope(
    repository: repository,
    child: MaterialApp(
      localizationsDelegates: appLocalizationDelegates,
      home: home,
    ),
  ),
);

Future<void> _tall(WidgetTester tester) async {
  tester.view.physicalSize = const Size(800, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

void main() {
  testWidgets('a candidate is shown with its contests and both answers', (
    tester,
  ) async {
    await _tall(tester);
    await tester.pumpWidget(
      _app(_Repository(), const Scaffold(body: LinkCandidatesSection())),
    );
    await tester.pumpAndSettle();

    expect(find.text('Is this you?'), findsOneWidget);
    expect(
      find.text('The email on your account matches the pilot Penny Pilot.'),
      findsOneWidget,
    );
    expect(
      find.text('Spring Open, Sat, Oct 10, 2026 to Sun, Oct 11, 2026'),
      findsOneWidget,
    );
    expect(find.text("Yes, that's me"), findsOneWidget);
    expect(find.text('Not me'), findsOneWidget);
  });

  testWidgets('no candidates shows nothing', (tester) async {
    await _tall(tester);
    await tester.pumpWidget(
      _app(
        _Repository(candidates: const []),
        const Scaffold(body: LinkCandidatesSection()),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Is this you?'), findsNothing);
  });

  testWidgets('Yes sends the confirmation, drops the card, tells the page', (
    tester,
  ) async {
    await _tall(tester);
    final repository = _Repository();
    var linked = 0;
    await tester.pumpWidget(
      _app(
        repository,
        Scaffold(body: LinkCandidatesSection(onLinked: () => linked++)),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text("Yes, that's me"));
    await tester.pumpAndSettle();

    expect(repository.confirmed, ['c1']);
    expect(repository.declined, isEmpty);
    expect(linked, 1);
    expect(find.text('Is this you?'), findsNothing);
  });

  testWidgets('Not me sends the decline and drops the card', (tester) async {
    await _tall(tester);
    final repository = _Repository();
    var linked = 0;
    await tester.pumpWidget(
      _app(
        repository,
        Scaffold(body: LinkCandidatesSection(onLinked: () => linked++)),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Not me'));
    await tester.pumpAndSettle();

    expect(repository.declined, ['c1']);
    expect(repository.confirmed, isEmpty);
    expect(linked, 0);
    expect(find.text('Is this you?'), findsNothing);
  });

  testWidgets('buttons are off while an answer is in flight', (tester) async {
    await _tall(tester);
    final release = Completer<void>();
    final repository = _Repository(answer: () => release.future);
    await tester.pumpWidget(
      _app(repository, const Scaffold(body: LinkCandidatesSection())),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text("Yes, that's me"));
    await tester.pump();
    expect(
      tester
          .widget<FilledButton>(
            find.widgetWithText(FilledButton, "Yes, that's me"),
          )
          .onPressed,
      isNull,
    );
    expect(
      tester
          .widget<OutlinedButton>(find.widgetWithText(OutlinedButton, 'Not me'))
          .onPressed,
      isNull,
    );
    release.complete();
    await tester.pumpAndSettle();
  });

  testWidgets('a failed answer keeps the card so it can be sent again', (
    tester,
  ) async {
    await _tall(tester);
    var fail = true;
    final repository = _Repository(
      answer: () async {
        if (fail) throw const SelfScoreOfflineException('offline');
      },
    );
    await tester.pumpWidget(
      _app(repository, const Scaffold(body: LinkCandidatesSection())),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text("Yes, that's me"));
    await tester.pumpAndSettle();
    expect(find.text('Could not save your answer. Try again.'), findsOneWidget);
    expect(find.text('Is this you?'), findsOneWidget);

    fail = false;
    await tester.tap(find.text("Yes, that's me"));
    await tester.pumpAndSettle();
    expect(repository.confirmed, ['c1']);
    expect(find.text('Is this you?'), findsNothing);
  });

  testWidgets('an answer refused with 401 offers Sign in again', (
    tester,
  ) async {
    await _tall(tester);
    final auth = E2eAuthSession().._signedInForTest(true);
    final repository = _Repository(
      answer: () async => throw const SignedOutException(),
    );
    await tester.pumpWidget(
      AuthScope(
        session: auth,
        child: SelfScoreScope(
          repository: repository,
          child: MaterialApp(
            localizationsDelegates: appLocalizationDelegates,
            home: const Scaffold(body: LinkCandidatesSection()),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text("Yes, that's me"));
    await tester.pumpAndSettle();
    expect(find.textContaining('Your sign-in has ended'), findsOneWidget);
    expect(find.text('Is this you?'), findsOneWidget, reason: 'card stays');
    await tester.tap(find.byKey(const Key('is-this-you-sign-in-again')));
    await tester.pumpAndSettle();
    expect(auth.isSignedIn, isTrue);
  });

  testWidgets('a pilot held by another account says so, then goes', (
    tester,
  ) async {
    await _tall(tester);
    final repository = _Repository(
      answer: () async => throw const LinkCandidateGoneException(
        LinkCandidateGoneReason.alreadyLinked,
      ),
    );
    var linked = 0;
    await tester.pumpWidget(
      _app(
        repository,
        Scaffold(body: LinkCandidatesSection(onLinked: () => linked++)),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text("Yes, that's me"));
    await tester.pump();
    await tester.pump();
    expect(
      find.text('This pilot is already linked to another account.'),
      findsOneWidget,
    );
    await tester.pump(const Duration(seconds: 4));
    expect(find.text('Is this you?'), findsNothing);
    expect(linked, 0);
  });

  testWidgets('a match that is gone says so', (tester) async {
    await _tall(tester);
    final repository = _Repository(
      answer: () async => throw const LinkCandidateGoneException(
        LinkCandidateGoneReason.notAvailable,
      ),
    );
    await tester.pumpWidget(
      _app(repository, const Scaffold(body: LinkCandidatesSection())),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Not me'));
    await tester.pump();
    await tester.pump();
    expect(find.text('This match is no longer available.'), findsOneWidget);
    await tester.pump(const Duration(seconds: 4));
    expect(find.text('Is this you?'), findsNothing);
  });

  testWidgets('a failed load offers Try again and does not break the page', (
    tester,
  ) async {
    await _tall(tester);
    final repository = _FlakyCandidates();
    await tester.pumpWidget(
      _app(repository, const Scaffold(body: LinkCandidatesSection())),
    );
    await tester.pumpAndSettle();
    expect(find.text('Could not check for matching pilots.'), findsOneWidget);

    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(find.text('Is this you?'), findsOneWidget);
    expect(find.text('Could not check for matching pilots.'), findsNothing);
  });

  testWidgets('the Try again button is off while a retry is pending', (
    tester,
  ) async {
    await _tall(tester);
    final gate = Completer<List<LinkCandidate>>();
    final repository = _GatedCandidates(gate);
    await tester.pumpWidget(
      _app(repository, const Scaffold(body: LinkCandidatesSection())),
    );
    await tester.pumpAndSettle();
    // The first load failed: the message and the Try again button are shown.
    expect(find.text('Could not check for matching pilots.'), findsOneWidget);
    expect(
      tester
          .widget<TextButton>(find.widgetWithText(TextButton, 'Try again'))
          .onPressed,
      isNotNull,
    );

    await tester.tap(find.text('Try again'));
    await tester.pump();
    // The retry is out: the button is off while the new future waits, and the
    // message stays visible.
    expect(
      tester
          .widget<TextButton>(find.widgetWithText(TextButton, 'Try again'))
          .onPressed,
      isNull,
    );
    expect(find.text('Could not check for matching pilots.'), findsOneWidget);

    gate.complete(repository.candidates);
    await tester.pumpAndSettle();
    expect(find.text('Is this you?'), findsOneWidget);
  });

  testWidgets('two rapid taps on Try again only start one retry', (
    tester,
  ) async {
    await _tall(tester);
    final gate = Completer<List<LinkCandidate>>();
    final repository = _GatedCandidates(gate);
    await tester.pumpWidget(
      _app(repository, const Scaffold(body: LinkCandidatesSection())),
    );
    await tester.pumpAndSettle();
    expect(find.text('Could not check for matching pilots.'), findsOneWidget);

    // Tap twice rapidly without pumping between taps. The guard must block
    // the second tap so only one retry request is started.
    await tester.tap(find.text('Try again'));
    await tester.tap(find.text('Try again'), warnIfMissed: false);
    await tester.pump();

    // Only the initial failed load plus one retry: the guard blocked the
    // second tap.
    expect(repository.candidateLoads, 2);

    // The button is off while the retry is in flight.
    expect(
      tester
          .widget<TextButton>(find.widgetWithText(TextButton, 'Try again'))
          .onPressed,
      isNull,
    );

    gate.complete(repository.candidates);
    await tester.pumpAndSettle();
    expect(find.text('Is this you?'), findsOneWidget);
  });

  testWidgets('the Try again button works again after a failed retry', (
    tester,
  ) async {
    await _tall(tester);
    final gate = Completer<List<LinkCandidate>>();
    final repository = _GatedCandidates(gate);
    await tester.pumpWidget(
      _app(repository, const Scaffold(body: LinkCandidatesSection())),
    );
    await tester.pumpAndSettle();
    expect(find.text('Could not check for matching pilots.'), findsOneWidget);

    // The retry is out; once it fails the button is on again, so the pilot
    // can send it once more.
    await tester.tap(find.text('Try again'));
    await tester.pump();
    gate.completeError(const SelfScoreOfflineException('down'));
    await tester.pumpAndSettle();
    expect(find.text('Could not check for matching pilots.'), findsOneWidget);
    expect(
      tester
          .widget<TextButton>(find.widgetWithText(TextButton, 'Try again'))
          .onPressed,
      isNotNull,
    );
    expect(repository.candidateLoads, 2);
  });

  testWidgets('the contests page loads its list again after a link', (
    tester,
  ) async {
    await _tall(tester);
    final repository = _Repository();
    await tester.pumpWidget(_app(repository, const ContestsPage()));
    await tester.pumpAndSettle();
    expect(find.text('Is this you?'), findsOneWidget);
    expect(repository.contestLoads, 1);

    await tester.tap(find.text("Yes, that's me"));
    await tester.pumpAndSettle();
    expect(repository.contestLoads, 2);
    expect(find.text('Is this you?'), findsNothing);
  });

  testWidgets('a confirmation that ends offscreen still refreshes the list', (
    tester,
  ) async {
    final release = Completer<void>();
    final repository = _Repository(answer: () => release.future)
      ..manyContests = 40;
    await tester.pumpWidget(_app(repository, const ContestsPage()));
    await tester.pumpAndSettle();
    await tester.tap(find.text("Yes, that's me"));
    await tester.pump();

    // Scroll far enough that a lazy list would dispose the section.
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -6000));
    await tester.pumpAndSettle();
    expect(find.text('Is this you?'), findsNothing);

    release.complete();
    await tester.pumpAndSettle();
    expect(repository.contestLoads, 2);
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -6000));
    await tester.pumpAndSettle();
    expect(find.text('Linked Cup', skipOffstage: false), findsOneWidget);
  });

  testWidgets('a renewal that fails once is retried from the load error', (
    tester,
  ) async {
    await _tall(tester);
    final auth = _FlakyTokenAuth();
    final requests = <String>[];
    final api = ApiClient(
      baseUrl: Uri.parse('http://localhost:8080'),
      httpClient: MockClient((request) async {
        requests.add(request.url.path);
        expect(request.headers['authorization'], 'Bearer renewed');
        final body = request.url.path.endsWith('link-candidates')
            ? {'candidates': <Object>[]}
            : {
                'participations': [
                  {
                    'participation_id': '019c0000-0000-7000-8000-00000000d201',
                    'contest_id': '019c0000-0000-7000-8000-000000000045',
                    'contest_name': 'Spring Open',
                    'start_date_time': '2026-10-17T14:00:00.000Z',
                    'end_date_time': '2026-10-19T04:00:00.000Z',
                    'start_date': '2026-10-17',
                    'end_date': '2026-10-18',
                    'timezone': 'America/Denver',
                    'phase': 'in_progress',
                    'read_only': false,
                    'host': null,
                    'city': null,
                    'state': null,
                    'country': null,
                    'public_results_url': null,
                  },
                ],
              };
        return http.Response(
          jsonEncode(body),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      }),
      accountTokenProvider: auth.accessToken,
    );
    await tester.pumpWidget(
      AuthScope(
        session: auth,
        child: SelfScoreScope(
          repository: ApiSelfScoreRepository(api, MemoryGuestSessionStore()),
          child: MaterialApp(
            localizationsDelegates: appLocalizationDelegates,
            home: const ContestsPage(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // The failed renewal sent nothing and offers Retry, not sign-in.
    expect(requests, isEmpty);
    expect(find.text('Retry'), findsOneWidget);
    expect(find.text('Sign in'), findsNothing);

    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(find.text('Spring Open'), findsOneWidget);
    expect(requests, contains('/api/v1/account/participations'));
    expect(requests, contains('/api/v1/account/link-candidates'));
    expect(auth.signIns, 0);
  });

  testWidgets('a guest on the contests page never asks for matches', (
    tester,
  ) async {
    await _tall(tester);
    final repository = _Repository();
    await tester.pumpWidget(
      _app(repository, const ContestsPage(), signedIn: false),
    );
    await tester.pumpAndSettle();
    expect(repository.candidateLoads, 0);
    expect(find.text('Is this you?'), findsNothing);
    expect(find.text('Could not check for matching pilots.'), findsNothing);
  });

  testWidgets('signing out drops the cards', (tester) async {
    await _tall(tester);
    final auth = E2eAuthSession();
    await auth.signIn();
    await tester.pumpWidget(
      AuthScope(
        session: auth,
        child: SelfScoreScope(
          repository: _Repository(),
          child: MaterialApp(
            localizationsDelegates: appLocalizationDelegates,
            home: const ContestsPage(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Is this you?'), findsOneWidget);

    await auth.signOut();
    await tester.pumpAndSettle();
    expect(find.text('Is this you?'), findsNothing);
  });

  testWidgets('a second tap during the dismissal window sends nothing', (
    tester,
  ) async {
    await _tall(tester);
    var sent = 0;
    final repository = _Repository(
      answer: () async {
        sent++;
        throw const LinkCandidateGoneException(
          LinkCandidateGoneReason.alreadyLinked,
        );
      },
    );
    await tester.pumpWidget(
      _app(repository, const Scaffold(body: LinkCandidatesSection())),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text("Yes, that's me"));
    await tester.pump();
    await tester.pump();
    expect(
      tester
          .widget<FilledButton>(
            find.widgetWithText(FilledButton, "Yes, that's me"),
          )
          .onPressed,
      isNull,
    );
    expect(
      tester
          .widget<OutlinedButton>(find.widgetWithText(OutlinedButton, 'Not me'))
          .onPressed,
      isNull,
    );
    await tester.tap(find.text('Not me'), warnIfMissed: false);
    await tester.pump(const Duration(seconds: 4));
    expect(sent, 1);
    expect(find.text('Is this you?'), findsNothing);
  });

  testWidgets('a card removed while its reason shows never calls back', (
    tester,
  ) async {
    await _tall(tester);
    final auth = E2eAuthSession();
    await auth.signIn();
    final repository = _Repository(
      answer: () async => throw const LinkCandidateGoneException(
        LinkCandidateGoneReason.alreadyLinked,
      ),
    );
    await tester.pumpWidget(
      AuthScope(
        session: auth,
        child: SelfScoreScope(
          repository: repository,
          child: MaterialApp(
            localizationsDelegates: appLocalizationDelegates,
            home: const ContestsPage(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text("Yes, that's me"));
    await tester.pump();
    await tester.pump();
    expect(
      find.text('This pilot is already linked to another account.'),
      findsOneWidget,
    );

    // The pilot signs out while the reason is on screen.
    await auth.signOut();
    await tester.pump();
    expect(find.text('Is this you?'), findsNothing);
    await tester.pump(const Duration(seconds: 4));
    expect(tester.takeException(), isNull);
  });

  testWidgets('a removed card does not call onGone after the delay', (
    tester,
  ) async {
    await _tall(tester);
    var gone = 0;
    final show = ValueNotifier(true);
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: appLocalizationDelegates,
        home: Scaffold(
          body: ValueListenableBuilder<bool>(
            valueListenable: show,
            builder: (context, visible, _) => visible
                ? IsThisYouCard(
                    candidate: _Repository._one.single,
                    onConfirm: () async =>
                        throw const LinkCandidateGoneException(
                          LinkCandidateGoneReason.notAvailable,
                        ),
                    onDecline: () async {},
                    onGone: () => gone++,
                  )
                : const SizedBox.shrink(),
          ),
        ),
      ),
    );
    await tester.tap(find.text("Yes, that's me"));
    await tester.pump();
    await tester.pump();
    show.value = false;
    await tester.pump();
    await tester.pump(const Duration(seconds: 4));
    expect(gone, 0);
    expect(tester.takeException(), isNull);
  });

  testWidgets('declining does not reload the contests list', (tester) async {
    await _tall(tester);
    final repository = _Repository();
    await tester.pumpWidget(_app(repository, const ContestsPage()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Not me'));
    await tester.pumpAndSettle();
    expect(repository.contestLoads, 1);
  });
}

extension on E2eAuthSession {
  void _signedInForTest(bool signedIn) {
    if (signedIn) signIn();
  }
}

class _FlakyCandidates extends _Repository {
  @override
  Future<List<LinkCandidate>> linkCandidates() async {
    if (candidateLoads++ == 0) throw const SelfScoreOfflineException('down');
    return candidates;
  }
}

/// The first load fails; later loads wait on [gate].
class _GatedCandidates extends _Repository {
  _GatedCandidates(this.gate);

  final Completer<List<LinkCandidate>> gate;

  @override
  Future<List<LinkCandidate>> linkCandidates() async {
    if (candidateLoads++ == 0) throw const SelfScoreOfflineException('down');
    return gate.future;
  }
}

/// Signed in, but the first token renewal fails as if Auth0 were unreachable.
class _FlakyTokenAuth extends E2eAuthSession {
  _FlakyTokenAuth() {
    super.signIn();
  }

  int signIns = 0;
  int _calls = 0;

  @override
  Future<void> signIn({bool createAccount = false, String? returnTo}) async {
    signIns++;
  }

  @override
  Future<String?> accessToken() async {
    if (_calls++ == 0) throw const AuthTokenUnavailableException();
    return 'renewed';
  }
}
