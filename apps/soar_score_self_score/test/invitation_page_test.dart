import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soar_score_self_score/auth/auth_scope.dart';
import 'package:soar_score_self_score/auth/auth_session.dart';
import 'package:soar_score_self_score/auth/e2e_auth_session.dart';
import 'package:soar_score_self_score/data/sample_self_score_repository.dart';
import 'package:soar_score_self_score/data/self_score_repository.dart';
import 'package:soar_score_self_score/data/self_score_scope.dart';
import 'package:soar_score_self_score/l10n/app_localization_delegates.dart';
import 'package:soar_score_self_score/l10n/app_localizations.dart';
import 'package:soar_score_self_score/models/guest_session.dart';
import 'package:soar_score_self_score/models/pilot_overview.dart';
import 'package:soar_score_self_score/router.dart';
import 'package:soar_score_self_score/session/contest_open_gate.dart';
import 'package:soar_score_self_score/session/guest_session_scope.dart';
import 'package:soar_score_self_score/session/guest_session_store.dart';

class _UnreachableRepository extends SampleSelfScoreRepository {
  _UnreachableRepository();

  bool reachable = false;

  @override
  Future<GuestSession> acceptInvitation(String credential) async {
    if (!reachable) throw const SelfScoreLoadException('offline');
    return super.acceptInvitation(credential);
  }
}

class _AccountRepository extends SampleSelfScoreRepository {
  _AccountRepository({this.claimError});

  final Object? claimError;
  final claimed = <String>[];

  @override
  Future<GuestSession> claimInvitation(String credential) async {
    claimed.add(credential);
    final error = claimError;
    if (error != null) throw error;
    return super.claimInvitation(credential);
  }
}

class _ReturningAuth extends E2eAuthSession {
  _ReturningAuth(this._returnTo);

  String? _returnTo;

  @override
  String? takeReturnTo() {
    final path = _returnTo;
    _returnTo = null;
    return path;
  }
}

class _RecordingAuth extends E2eAuthSession {
  final signIns = <String?>[];

  @override
  Future<void> signIn({bool createAccount = false, String? returnTo}) async {
    signIns.add(returnTo);
    await super.signIn(createAccount: createAccount, returnTo: returnTo);
  }
}

Future<void> _pump(
  WidgetTester tester, {
  required GuestSessionStore store,
  SelfScoreRepository repository = const SampleSelfScoreRepository(),
  AuthSession? auth,
  ContestOpenGate? gate,
}) async {
  tester.view.physicalSize = const Size(800, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  Widget app = GuestSessionScope(
    store: store,
    child: SelfScoreScope(
      repository: repository,
      child: MaterialApp.router(
        localizationsDelegates: appLocalizationDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: router,
      ),
    ),
  );
  if (gate != null) app = ContestOpenScope(gate: gate, child: app);
  if (auth != null) app = AuthScope(session: auth, child: app);
  await tester.pumpWidget(app);
}

void main() {
  _securityTests();
  _accountTests();
  testWidgets('a good link asks the pilot to continue as a guest', (
    tester,
  ) async {
    final store = MemoryGuestSessionStore();
    await _pump(tester, store: store);
    router.go(invitationPath('sample-link'));
    await tester.pumpAndSettle();

    expect(find.text('Hello, Jane Smith'), findsOneWidget);
    expect(find.textContaining('Spring Open'), findsOneWidget);
    expect(find.text('Continue as guest'), findsOneWidget);
    // With no sign-in in this build, Sign in is shown but not connected.
    expect(
      tester
          .widget<OutlinedButton>(
            find.widgetWithText(OutlinedButton, 'Sign in'),
          )
          .onPressed,
      isNull,
    );
    expect(store.read(), isNull, reason: 'nothing is kept before accepting');
  });

  testWidgets('continuing stores the session and drops the credential', (
    tester,
  ) async {
    final store = MemoryGuestSessionStore();
    await _pump(tester, store: store);
    router.go(invitationPath('sample-link'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Continue as guest'));
    await tester.pumpAndSettle();

    expect(store.read()?.pilotId, '12');
    expect(store.read()?.token, 'sample-token');
    expect(find.text('Next to score'), findsOneWidget);
    final location = router.routeInformationProvider.value.uri.toString();
    expect(location, '/contests/spring-open/pilots/12');
    expect(location, isNot(contains('sample-link')));
    // The invitation is not left under the pilot overview in the history.
    final stack = router.routerDelegate.currentConfiguration.matches.map(
      (match) => match.matchedLocation,
    );
    expect(stack.any((path) => path.contains('invitations')), isFalse);
  });

  testWidgets('unknown, expired and replaced links share one message', (
    tester,
  ) async {
    await _pump(tester, store: MemoryGuestSessionStore());
    router.go(invitationPath('nope'));
    await tester.pumpAndSettle();

    expect(find.text('This link does not work'), findsOneWidget);
    expect(find.textContaining('Ask your contest director'), findsOneWidget);
    expect(find.text('Continue as guest'), findsNothing);
  });

  testWidgets('an unreachable server offers Retry, not the invalid message', (
    tester,
  ) async {
    final repository = _UnreachableRepository();
    await _pump(
      tester,
      store: MemoryGuestSessionStore(),
      repository: repository,
    );
    router.go(invitationPath('sample-link'));
    await tester.pumpAndSettle();

    expect(find.text('This link does not work'), findsNothing);
    expect(find.text('Retry'), findsOneWidget);

    repository.reachable = true;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(find.text('Continue as guest'), findsOneWidget);
  });

  testWidgets('a guest returning to the contest lands on the pilot overview', (
    tester,
  ) async {
    final store = MemoryGuestSessionStore()
      ..write(
        GuestSession(
          contestId: 'spring-open',
          contestName: 'Spring Open',
          pilotId: '12',
          pilotName: 'Jane Smith',
          token: 'sample-token',
          expiresAt: DateTime.utc(2099),
        ),
      );
    await _pump(tester, store: store);
    router.go('/contests/spring-open');
    await tester.pumpAndSettle();

    expect(
      router.routeInformationProvider.value.uri.path,
      '/contests/spring-open/pilots/12',
    );
    expect(find.text('Next to score'), findsOneWidget);
  });

  testWidgets('the overview says when scoring is closed', (tester) async {
    final store = MemoryGuestSessionStore()
      ..write(
        GuestSession(
          contestId: 'spring-open',
          contestName: 'Spring Open',
          pilotId: '12',
          pilotName: 'Jane Smith',
          token: 't',
          expiresAt: DateTime.utc(2099),
        ),
      );
    await _pump(tester, store: store, repository: _ClosedRepository());
    router.go('/contests/spring-open/pilots/12');
    await tester.pumpAndSettle();
    expect(find.text('Scoring closed'), findsOneWidget);
    expect(find.text('Scoring open'), findsNothing);
  });

  group('a guest session fixes the contest and pilot', () {
    Future<MemoryGuestSessionStore> signedIn(WidgetTester tester) async {
      final store = MemoryGuestSessionStore()
        ..write(
          GuestSession(
            contestId: 'spring-open',
            contestName: 'Spring Open',
            pilotId: '12',
            pilotName: 'Jane Smith',
            token: 'sample-token',
            expiresAt: DateTime.utc(2099),
          ),
        );
      await _pump(tester, store: store);
      return store;
    }

    String path() => router.routeInformationProvider.value.uri.path;

    testWidgets('another contest sends the guest to their own', (tester) async {
      await signedIn(tester);
      for (final address in [
        '/contests/other/results',
        '/contests/other/team',
        '/contests/other/pilots/12',
        '/contests/other/pilots/12/rounds/4',
      ]) {
        router.go(address);
        await tester.pumpAndSettle();
        expect(path(), '/contests/spring-open/pilots/12', reason: address);
      }
    });

    testWidgets('another pilot sends the guest to their own page', (
      tester,
    ) async {
      await signedIn(tester);
      router.go('/contests/spring-open/pilots/99');
      await tester.pumpAndSettle();
      expect(path(), '/contests/spring-open/pilots/12');
    });

    testWidgets('their own contest pages stay where they are', (tester) async {
      await signedIn(tester);
      router.go('/contests/spring-open/results');
      await tester.pumpAndSettle();
      expect(path(), '/contests/spring-open/results');
    });
  });

  group('StringSlotGuestSessionStore', () {
    test('keeps and clears a session', () {
      final slot = _MapSlot();
      final store = StringSlotGuestSessionStore(slot);
      final session = GuestSession(
        contestId: 'c',
        contestName: 'Contest',
        pilotId: 'p',
        pilotName: 'Pat',
        token: 't',
        expiresAt: DateTime.utc(2099),
      );
      store.write(session);
      expect(store.read()?.pilotName, 'Pat');
      // A credential never goes into browser storage.
      expect(slot.value, isNot(contains('"token"')));
      expect(store.read()?.token, isNull);
      store.clear();
      expect(store.read(), isNull);
    });

    test('a session saved with a token before the cookie is dropped', () {
      final slot = _MapSlot()
        ..value =
            '{"contestId":"c","contestName":"C","pilotId":"p","pilotName":"P",'
            '"token":"old-secret","role":"pilot",'
            '"expiresAt":"2099-01-01T00:00:00.000Z"}';
      final store = StringSlotGuestSessionStore(slot);
      expect(store.read(), isNull);
      expect(slot.value, isNull);
    });

    test('a damaged slot reads as no session', () {
      final slot = _MapSlot()..value = '{not json';
      expect(StringSlotGuestSessionStore(slot).read(), isNull);
    });

    test('blocked storage does not throw', () {
      final store = StringSlotGuestSessionStore(_BlockedSlot());
      expect(store.read, returnsNormally);
      expect(
        () => store.write(
          GuestSession(
            contestId: 'c',
            contestName: 'C',
            pilotId: 'p',
            pilotName: 'P',
            token: 't',
            expiresAt: DateTime.utc(2099),
          ),
        ),
        returnsNormally,
      );
      expect(store.clear, returnsNormally);
    });
  });
}

class _MapSlot implements StringSlot {
  String? value;

  @override
  String? read() => value;

  @override
  void write(String value) => this.value = value;

  @override
  void clear() => value = null;
}

class _BlockedSlot implements StringSlot {
  @override
  String? read() => throw StateError('blocked');

  @override
  void write(String value) => throw StateError('blocked');

  @override
  void clear() => throw StateError('blocked');
}

class _RoleLinkRepository extends SampleSelfScoreRepository {
  _RoleLinkRepository(this.role);

  final String role;

  @override
  Future<GuestSession> acceptInvitation(String credential) async {
    final session = await super.acceptInvitation(credential);
    return GuestSession(
      contestId: session.contestId,
      contestName: session.contestName,
      pilotId: session.pilotId,
      pilotName: session.pilotName,
      token: session.token,
      role: role,
      expiresAt: session.expiresAt,
    );
  }
}

class _SessionEndedRepository extends SampleSelfScoreRepository {
  const _SessionEndedRepository();

  @override
  Future<PilotOverview> pilotOverview(String contestId, String pilotId) async =>
      throw const SessionEndedException();
}

void _securityTests() {
  final session = GuestSession(
    contestId: 'spring-open',
    contestName: 'Spring Open',
    pilotId: '12',
    pilotName: 'Jane Smith',
    token: 'sample-token',
    expiresAt: DateTime.utc(2099),
  );

  testWidgets('a hand-edited pilot id returns to the guest\'s own pilot', (
    tester,
  ) async {
    final store = MemoryGuestSessionStore()..write(session);
    await _pump(tester, store: store);
    router.go('/contests/spring-open/pilots/3');
    await tester.pumpAndSettle();
    expect(
      router.routeInformationProvider.value.uri.path,
      '/contests/spring-open/pilots/12',
    );
  });

  testWidgets('another contest\'s pages lead back to the guest\'s contest', (
    tester,
  ) async {
    final store = MemoryGuestSessionStore()..write(session);
    await _pump(tester, store: store);
    router.go('/contests/other/pilots/12');
    await tester.pumpAndSettle();
    expect(
      router.routeInformationProvider.value.uri.path,
      '/contests/spring-open/pilots/12',
    );
  });

  testWidgets('an ended session is dropped when a page finds out', (
    tester,
  ) async {
    final store = MemoryGuestSessionStore()..write(session);
    await _pump(
      tester,
      store: store,
      repository: const _SessionEndedRepository(),
    );
    router.go('/contests/spring-open/pilots/12');
    await tester.pumpAndSettle();
    expect(
      find.textContaining('Open your invitation link again'),
      findsOneWidget,
    );
    expect(store.read(), isNull);

    // Retrying cannot help, so the page offers the way back instead.
    expect(find.text('Retry'), findsNothing);
    await tester.tap(find.text('Back to start'));
    await tester.pumpAndSettle();
    expect(router.routeInformationProvider.value.uri.path, '/');
  });

  testWidgets('a link for another role is not treated as a pilot', (
    tester,
  ) async {
    await _pump(
      tester,
      store: MemoryGuestSessionStore(),
      repository: _RoleLinkRepository('director'),
    );
    router.go(invitationPath('sample-link'));
    await tester.pumpAndSettle();

    expect(find.text('This link is not for scoring yet'), findsOneWidget);
    expect(find.text('Continue as guest'), findsNothing);
  });

  testWidgets('a helper link continues to the team page, with no account', (
    tester,
  ) async {
    final store = MemoryGuestSessionStore();
    await _pump(
      tester,
      store: store,
      repository: _RoleLinkRepository('helper'),
    );
    router.go(invitationPath('sample-link'));
    await tester.pumpAndSettle();

    expect(find.textContaining('helping your team'), findsOneWidget);
    expect(find.text('Sign in'), findsNothing);
    expect(find.text('Create account'), findsNothing);
    await tester.tap(find.byKey(const Key('helper-continue')));
    await tester.pumpAndSettle();

    expect(store.read()?.role, 'helper');
    expect(
      router.routeInformationProvider.value.uri.path,
      '/contests/spring-open/team',
    );
  });

  GuestSession stored(String role) => GuestSession(
    contestId: 'spring-open',
    contestName: 'Spring Open',
    pilotId: 'helper-1',
    pilotName: 'Helper',
    token: 't',
    role: role,
    expiresAt: DateTime.utc(2099),
  );

  testWidgets('a stored helper session opens any pilot page', (tester) async {
    final store = MemoryGuestSessionStore()..write(stored('helper'));
    await _pump(tester, store: store);
    router.go('/contests/spring-open/pilots/pilot-2');
    await tester.pumpAndSettle();
    expect(
      router.routeInformationProvider.value.uri.path,
      '/contests/spring-open/pilots/pilot-2',
    );
  });

  testWidgets('a stored session of another role never routes to a pilot page', (
    tester,
  ) async {
    final store = MemoryGuestSessionStore()..write(stored('director'));
    await _pump(tester, store: store);
    router.go('/contests/spring-open/pilots/helper-1');
    await tester.pumpAndSettle();
    expect(
      router.routeInformationProvider.value.uri.path,
      '/contests/spring-open/team',
    );
  });

  test('a stored session without a readable expiry is not used', () {
    for (final json in [
      '{"contestId":"c","contestName":"C","pilotId":"p","pilotName":"P",'
          '"token":"t"}',
      '{"contestId":"c","contestName":"C","pilotId":"p","pilotName":"P",'
          '"token":"t","expiresAt":"soon"}',
    ]) {
      final slot = _MapSlot()..value = json;
      expect(StringSlotGuestSessionStore(slot).read(), isNull);
    }
  });

  test('credentials with reserved characters stay one path segment', () {
    expect(invitationPath('a/b?c#d e'), '/invitations/a%2Fb%3Fc%23d%20e');
  });

  test('an expired session reads as no session', () {
    final slot = _MapSlot();
    var now = DateTime.utc(2026, 11, 8);
    final store = StringSlotGuestSessionStore(slot, now: () => now)
      ..write(
        GuestSession(
          contestId: 'c',
          contestName: 'C',
          pilotId: 'p',
          pilotName: 'P',
          token: 't',
          expiresAt: DateTime.utc(2026, 11, 9),
        ),
      );
    expect(store.read()?.expiresAt, DateTime.utc(2026, 11, 9));
    now = DateTime.utc(2026, 11, 9);
    expect(store.read(), isNull);
    expect(slot.value, isNull, reason: 'the stale session is removed');
  });
}

class _ClosedRepository extends SampleSelfScoreRepository {
  _ClosedRepository();

  @override
  Future<PilotOverview> pilotOverview(String contestId, String pilotId) async {
    final open = await super.pilotOverview(contestId, pilotId);
    return PilotOverview(
      contestName: open.contestName,
      teamName: open.teamName,
      pilotName: open.pilotName,
      pilotNumber: open.pilotNumber,
      rounds: open.rounds,
      access: ScoringAccess.closed,
    );
  }
}

void _accountTests() {
  testWidgets('signed out, Sign in returns to this link after the redirect', (
    tester,
  ) async {
    final auth = _RecordingAuth();
    await _pump(tester, store: MemoryGuestSessionStore(), auth: auth);
    router.go(invitationPath('sample-link'));
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(OutlinedButton, 'Sign in'));
    await tester.pumpAndSettle();
    expect(auth.signIns, [invitationPath('sample-link')]);
  });

  testWidgets('coming back from sign-in lands on the link once', (
    tester,
  ) async {
    final auth = _ReturningAuth(invitationPath('sample-link'));
    await auth.signIn();
    // The app starts on the landing page, as it does after the redirect.
    router.go('/');
    await _pump(tester, store: MemoryGuestSessionStore(), auth: auth);
    await tester.pumpAndSettle();
    expect(find.text('Hello, Jane Smith'), findsOneWidget);
    expect(find.text('Continue as Penny Pilot'), findsOneWidget);

    // The value is spent: the next visit to the landing page stays there.
    router.go('/app-info');
    await tester.pumpAndSettle();
    router.go('/');
    await tester.pumpAndSettle();
    expect(find.text('Hello, Jane Smith'), findsNothing);
    expect(find.text('Signed in as Penny Pilot'), findsOneWidget);
  });

  testWidgets('signed in, Continue as <name> claims the link', (tester) async {
    final store = MemoryGuestSessionStore();
    final repository = _AccountRepository();
    final auth = E2eAuthSession();
    await auth.signIn();
    await _pump(tester, store: store, repository: repository, auth: auth);
    router.go(invitationPath('sample-link'));
    await tester.pumpAndSettle();

    expect(find.text('Continue as Penny Pilot'), findsOneWidget);
    expect(find.text('Continue as guest'), findsOneWidget);
    await tester.tap(find.text('Continue as Penny Pilot'));
    await tester.pumpAndSettle();

    expect(repository.claimed, ['sample-link']);
    expect(store.read(), isNotNull);
    expect(
      router.routeInformationProvider.value.uri.path,
      contains('/pilots/'),
    );
  });

  testWidgets('a claim during sign-out is not sent and stores nothing', (
    tester,
  ) async {
    final store = MemoryGuestSessionStore();
    final repository = _AccountRepository();
    final auth = E2eAuthSession();
    await auth.signIn();
    final gate = ContestOpenGate();
    await _pump(
      tester,
      store: store,
      repository: repository,
      auth: auth,
      gate: gate,
    );
    router.go(invitationPath('sample-link'));
    await tester.pumpAndSettle();

    await gate.closeAndSettle();
    await tester.tap(find.text('Continue as Penny Pilot'));
    await tester.pumpAndSettle();

    expect(repository.claimed, isEmpty);
    expect(store.read(), isNull);
  });

  testWidgets('signed in, Continue as guest does not claim', (tester) async {
    final store = MemoryGuestSessionStore();
    final repository = _AccountRepository();
    final auth = E2eAuthSession();
    await auth.signIn();
    await _pump(tester, store: store, repository: repository, auth: auth);
    router.go(invitationPath('sample-link'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Continue as guest'));
    await tester.pumpAndSettle();
    expect(repository.claimed, isEmpty);
    expect(store.read(), isNotNull);
  });

  testWidgets('a pilot another account holds is told, and can go on', (
    tester,
  ) async {
    final store = MemoryGuestSessionStore();
    final auth = E2eAuthSession();
    await auth.signIn();
    await _pump(
      tester,
      store: store,
      repository: _AccountRepository(
        claimError: const PilotAlreadyLinkedException(),
      ),
      auth: auth,
    );
    router.go(invitationPath('sample-link'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Continue as Penny Pilot'));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('already linked to another account'),
      findsOneWidget,
    );
    expect(store.read(), isNull);
    expect(find.text('Continue as guest'), findsOneWidget);
  });

  testWidgets('a claim that cannot reach the server offers another try', (
    tester,
  ) async {
    final auth = E2eAuthSession();
    await auth.signIn();
    await _pump(
      tester,
      store: MemoryGuestSessionStore(),
      repository: _AccountRepository(
        claimError: const SelfScoreLoadException('offline'),
      ),
      auth: auth,
    );
    router.go(invitationPath('sample-link'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Continue as Penny Pilot'));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('Could not continue with your account'),
      findsOneWidget,
    );
    expect(
      tester
          .widget<FilledButton>(
            find.widgetWithText(FilledButton, 'Continue as Penny Pilot'),
          )
          .onPressed,
      isNotNull,
    );
  });

  testWidgets('a refused sign-in on a claim offers Sign in again', (
    tester,
  ) async {
    final auth = _RecordingAuth();
    await auth.signIn();
    auth.signIns.clear();
    await _pump(
      tester,
      store: MemoryGuestSessionStore(),
      repository: _AccountRepository(
        claimError: const AccountSignInExpiredException(),
      ),
      auth: auth,
    );
    router.go(invitationPath('sample-link'));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('claim-sign-in-again')), findsNothing);
    await tester.tap(find.text('Continue as Penny Pilot'));
    await tester.pumpAndSettle();
    expect(find.textContaining('sign-in has expired'), findsOneWidget);

    await tester.tap(find.byKey(const Key('claim-sign-in-again')));
    await tester.pumpAndSettle();
    // The new sign-in comes back to this link.
    expect(auth.signIns, [invitationPath('sample-link')]);
  });

  testWidgets('other claim failures have no Sign in again button', (
    tester,
  ) async {
    final auth = E2eAuthSession();
    await auth.signIn();
    await _pump(
      tester,
      store: MemoryGuestSessionStore(),
      repository: _AccountRepository(
        claimError: const PilotAlreadyLinkedException(),
      ),
      auth: auth,
    );
    router.go(invitationPath('sample-link'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Continue as Penny Pilot'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('claim-sign-in-again')), findsNothing);
  });
}
