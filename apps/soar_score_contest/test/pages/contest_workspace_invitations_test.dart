import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:soar_score_api/soar_score_api.dart';
import 'package:soar_score_contest/api_client_provider.dart';
import 'package:soar_score_contest/connectivity_provider.dart';
import 'package:soar_score_contest/l10n/app_localization_delegates.dart';
import 'package:soar_score_contest/l10n/app_localizations.dart';
import 'package:soar_score_contest/app_sync_provider.dart';
import 'package:soar_score_contest/pages/contest/workspace_page.dart';
import 'package:soar_score_contest/services/sync/app_sync_state.dart';
import 'package:soar_score_contest/services/sync/sync_scope_summary.dart';
import 'package:soar_score_contest/services/reports/pilot_cards/pilot_invitations.dart';
import 'package:soar_score_core/soar_score_core.dart';

import '../support/fake_app_connectivity.dart';
import '../support/fake_app_sync.dart';
import '../support/matrix_test_support.dart';

class _Source implements PilotInvitationSource {
  _Source({this.failSend = false, this.failReadAfterSend = false});

  bool synchronized = true;

  /// While set, reads wait for it.
  Completer<void>? hold;

  final bool failSend;
  final bool failReadAfterSend;
  final sent = <List<Id>>[];
  final links = <String, String>{};

  /// Who has been emailed, by participation id.
  final emailed = <String>{};

  @override
  Future<PilotInvitations> read(ApiClient client, Id contestId) async {
    await hold?.future;
    if (failReadAfterSend && sent.isNotEmpty) {
      return const PilotInvitations(loadFailed: true);
    }
    return PilotInvitations(
      links: Map.of(links),
      emailStatus: {for (final id in emailed) id: 'accepted'},
      synchronized: synchronized,
    );
  }

  @override
  Future<InvitationEmailReport> send(
    ApiClient client,
    Id contestId,
    List<Id> ids,
  ) async {
    if (failSend) throw StateError('no');
    sent.add(ids);
    for (final id in ids) {
      links[id.value] = 'https://x.test/${id.value}';
    }
    return const InvitationEmailReport.none();
  }

  @override
  Future<String> regenerate(
    ApiClient client,
    Id contestId,
    Id participation,
    String requestId,
  ) async {
    return links[participation.value] =
        'https://x.test/${participation.value}/2';
  }
}

Future<void> _pump(
  WidgetTester tester,
  MatrixServer server, {
  FakeAppConnectivity? connectivity,
  FakeAppSync? sync,
  bool failProfiles = false,
}) async {
  tester.view.physicalSize = const Size(1200, 1800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  Widget app(Widget child) {
    final synced = sync == null
        ? child
        : AppSyncInherited(sync: sync, child: child);
    return connectivity == null
        ? synced
        : AppConnectivityInherited(monitor: connectivity, child: synced);
  }

  await tester.pumpWidget(
    app(
      ApiClientInherited(
        client: ApiClient(
          baseUrl: Uri.parse('http://localhost'),
          httpClient: MockClient((request) async {
            final path = request.url.path;
            if (failProfiles && path.endsWith('/participants')) {
              return http.Response('{}', 500);
            }
            if (path.endsWith('/scores') || path.endsWith('/publication')) {
              return http.Response('{}', 404);
            }
            return server.handle(request);
          }),
        ),
        child: MaterialApp(
          localizationsDelegates: appLocalizationDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: ContestWorkspacePage(contestId: matrixContestId),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  late PilotInvitationSource original;
  setUp(() => original = PilotInvitationSources.current);
  tearDown(() => PilotInvitationSources.current = original);

  testWidgets('the invitations card sits under the setup checklist and sends', (
    tester,
  ) async {
    final source = _Source();
    PilotInvitationSources.current = source;
    await _pump(tester, MatrixServer(configuration: matrixConfiguration()));

    final checklist = tester.getTopLeft(
      find.byKey(const ValueKey('setup-checklist-card')),
    );
    final card = tester.getTopLeft(
      find.byKey(const ValueKey('workspace-invitations')),
    );
    expect(card.dy, greaterThan(checklist.dy));
    expect(card.dx, checklist.dx);
    expect(
      find.textContaining('0 of 4 pilots have a QR code.'),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const ValueKey('workspace-invitations-send')));
    await tester.pumpAndSettle();
    expect(find.textContaining('emailed their link'), findsWidgets);
    await tester.tap(find.byKey(const ValueKey('cards-send-confirm')));
    await tester.pumpAndSettle();

    expect(source.sent.single, hasLength(4));
    expect(
      find.text('4 invitations sent. Nobody was emailed.'),
      findsOneWidget,
    );
    expect(find.textContaining('All 4 pilots have a QR code'), findsOneWidget);
  });

  testWidgets('sending waits until the pilots can be named', (tester) async {
    final source = _Source();
    PilotInvitationSources.current = source;
    await _pump(
      tester,
      MatrixServer(configuration: matrixConfiguration()),
      failProfiles: true,
    );
    expect(
      find.byKey(const ValueKey('workspace-invitations-send')),
      findsNothing,
    );
    expect(
      find.byKey(const ValueKey('workspace-invitations-retry')),
      findsOneWidget,
    );
    expect(source.sent, isEmpty);
  });

  testWidgets('a sync of the contest updates the card without leaving', (
    tester,
  ) async {
    final source = _Source()..synchronized = false;
    PilotInvitationSources.current = source;
    final sync = FakeAppSync();
    await _pump(
      tester,
      MatrixServer(configuration: matrixConfiguration()),
      sync: sync,
    );
    expect(find.textContaining('hasn’t synchronized'), findsOneWidget);

    // The sync puts the contest on the server.
    source.synchronized = true;
    sync.state = AppSyncState(
      scopes: {ContestScopeKey(contestId): SyncScopeSummary(dataRevision: 1)},
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('hasn’t synchronized'), findsNothing);
    expect(
      find.textContaining('0 of 4 pilots have a QR code.'),
      findsOneWidget,
    );
  });

  testWidgets('a running contest still offers the card', (tester) async {
    PilotInvitationSources.current = _Source();
    await _pump(
      tester,
      MatrixServer(
        contest: matrixContest(state: LifecycleState.running),
        configuration: matrixConfiguration(),
        matrix: drawnMatrix(),
      ),
    );

    expect(find.byKey(const ValueKey('workspace-invitations')), findsOneWidget);
  });

  Future<void> sendAll(WidgetTester tester) async {
    await tester.tap(find.byKey(const ValueKey('workspace-invitations-send')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('cards-send-confirm')));
    await tester.pumpAndSettle();
  }

  testWidgets('a failed send says nothing was sent and issues nothing', (
    tester,
  ) async {
    final source = _Source(failSend: true);
    PilotInvitationSources.current = source;
    await _pump(tester, MatrixServer(configuration: matrixConfiguration()));

    await sendAll(tester);

    expect(source.sent, isEmpty);
    expect(
      find.text(
        'The invitations could not be created. Nothing was sent. Try again.',
      ),
      findsOneWidget,
    );
    // Still offered, for a retry.
    expect(
      tester
          .widget<FilledButton>(
            find.byKey(const ValueKey('workspace-invitations-send')),
          )
          .onPressed,
      isNotNull,
    );
  });

  testWidgets('a send whose read-back fails reports that it worked', (
    tester,
  ) async {
    final source = _Source(failReadAfterSend: true);
    PilotInvitationSources.current = source;
    await _pump(tester, MatrixServer(configuration: matrixConfiguration()));

    await sendAll(tester);

    expect(source.sent, hasLength(1));
    expect(
      find.textContaining('were created, but could not be loaded'),
      findsOneWidget,
    );
  });

  testWidgets('going offline turns sending off and sends nothing', (
    tester,
  ) async {
    final source = _Source();
    PilotInvitationSources.current = source;
    final connectivity = FakeAppConnectivity();
    await _pump(
      tester,
      MatrixServer(configuration: matrixConfiguration()),
      connectivity: connectivity,
    );

    connectivity
      ..internetStatus = ConnectivityStatus.unavailable
      ..notifyListeners();
    await tester.pumpAndSettle();

    expect(
      tester
          .widget<FilledButton>(
            find.byKey(const ValueKey('workspace-invitations-send')),
          )
          .onPressed,
      isNull,
    );
    expect(
      find.text('You’re offline, so invitations can’t be sent now.'),
      findsOneWidget,
    );
    expect(source.sent, isEmpty);
  });

  testWidgets('an unreachable server turns sending off with its own reason', (
    tester,
  ) async {
    final source = _Source();
    PilotInvitationSources.current = source;
    final connectivity = FakeAppConnectivity();
    await _pump(
      tester,
      MatrixServer(configuration: matrixConfiguration()),
      connectivity: connectivity,
    );

    // The internet is up, the server is not.
    connectivity
      ..apiStatus = ConnectivityStatus.unavailable
      ..notifyListeners();
    await tester.pumpAndSettle();

    expect(
      tester
          .widget<FilledButton>(
            find.byKey(const ValueKey('workspace-invitations-send')),
          )
          .onPressed,
      isNull,
    );
    expect(
      find.text(
        'The server can’t be reached, so invitations can’t be sent now.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('a connection lost while confirming sends nothing', (
    tester,
  ) async {
    final source = _Source();
    PilotInvitationSources.current = source;
    final connectivity = FakeAppConnectivity();
    await _pump(
      tester,
      MatrixServer(configuration: matrixConfiguration()),
      connectivity: connectivity,
    );

    await tester.tap(find.byKey(const ValueKey('workspace-invitations-send')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('cards-send-dialog')), findsOneWidget);
    // The connection drops while the director decides.
    connectivity
      ..internetStatus = ConnectivityStatus.unavailable
      ..notifyListeners();
    await tester.tap(find.byKey(const ValueKey('cards-send-confirm')));
    await tester.pumpAndSettle();

    expect(source.sent, isEmpty);
    expect(
      find.text('You’re offline, so invitations can’t be sent now.'),
      findsWidgets,
    );
  });

  group('once participant scoring is open', () {
    const optional = ValueKey('next-step-invitations');

    MatrixServer openServer({
      ScoringAccess access = ScoringAccess.open,
      AdminLock lock = AdminLock.unlocked,
    }) => MatrixServer(
      contest: matrixContest(
        state: LifecycleState.ready,
        scoringAccess: access,
        lock: lock,
      ),
      configuration: matrixConfiguration(),
      matrix: drawnMatrix(),
    );

    testWidgets('the next step offers to send, and stops once sent', (
      tester,
    ) async {
      final source = _Source();
      PilotInvitationSources.current = source;
      await _pump(tester, openServer());

      expect(
        find.textContaining('Sending invitations is optional.'),
        findsOneWidget,
      );
      expect(tester.widget(find.byKey(optional)), isA<OutlinedButton>());

      await tester.tap(find.byKey(optional));
      await tester.pumpAndSettle();
      expect(source.sent, isEmpty, reason: 'the director confirms first');
      await tester.tap(find.byKey(const ValueKey('cards-send-confirm')));
      await tester.pumpAndSettle();

      expect(source.sent.single, hasLength(4));
      expect(find.byKey(optional), findsNothing);
      expect(
        find.textContaining('Sending invitations is optional.'),
        findsNothing,
      );
      // The invitations card reads the same state.
      expect(
        find.textContaining('All 4 pilots have a QR code'),
        findsOneWidget,
      );
    });

    testWidgets('sending from the invitations card removes the offer', (
      tester,
    ) async {
      PilotInvitationSources.current = _Source();
      await _pump(tester, openServer());
      expect(find.byKey(optional), findsOneWidget);

      await sendAll(tester);

      expect(find.byKey(optional), findsNothing);
    });

    for (final (name, server, synchronized) in [
      (
        'before scoring is open',
        openServer(access: ScoringAccess.closed),
        true,
      ),
      ('while locked', openServer(lock: AdminLock.locked), true),
      ('before the contest has synchronized', openServer(), false),
    ]) {
      testWidgets('nothing is offered $name', (tester) async {
        PilotInvitationSources.current = _Source()..synchronized = synchronized;
        await _pump(tester, server);

        expect(find.byKey(const ValueKey('next-step-card')), findsOneWidget);
        expect(find.byKey(optional), findsNothing);
      });
    }

    // Opens the next step's dialog, then lets a sync reload the invitations.
    Future<void> syncWhileConfirming(
      WidgetTester tester,
      _Source source, {
      void Function()? change,
    }) async {
      PilotInvitationSources.current = source;
      final sync = FakeAppSync();
      await _pump(tester, openServer(), sync: sync);
      await tester.tap(find.byKey(optional));
      await tester.pumpAndSettle();
      change?.call();
      sync.state = AppSyncState(
        scopes: {ContestScopeKey(contestId): SyncScopeSummary(dataRevision: 1)},
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('cards-send-confirm')));
      await tester.pumpAndSettle();
    }

    testWidgets('a sync during the confirmation still sends once', (
      tester,
    ) async {
      final source = _Source();
      await syncWhileConfirming(tester, source);

      expect(tester.takeException(), isNull);
      expect(source.sent.single, hasLength(4));
      expect(find.byKey(optional), findsNothing);
      expect(
        find.textContaining('All 4 pilots have a QR code'),
        findsOneWidget,
      );
    });

    testWidgets('nothing is sent if a sync brought everyone a link', (
      tester,
    ) async {
      final source = _Source();
      await syncWhileConfirming(
        tester,
        source,
        change: () {
          for (final p in matrixParticipations()) {
            source.links[p.id.value] = 'https://x.test/${p.id.value}';
          }
        },
      );

      expect(source.sent, isEmpty);
      expect(find.byKey(optional), findsNothing);
    });

    testWidgets('confirming waits for a reload still running', (tester) async {
      final source = _Source();
      PilotInvitationSources.current = source;
      final sync = FakeAppSync();
      await _pump(tester, openServer(), sync: sync);
      await tester.tap(find.byKey(optional));
      await tester.pumpAndSettle();
      final hold = source.hold = Completer<void>();
      sync.state = AppSyncState(
        scopes: {ContestScopeKey(contestId): SyncScopeSummary(dataRevision: 1)},
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('cards-send-confirm')));
      await tester.pumpAndSettle();

      expect(source.sent, isEmpty);
      expect(
        tester.widget<OutlinedButton>(find.byKey(optional)).onPressed,
        isNull,
      );
      expect(
        tester
            .widget<FilledButton>(
              find.byKey(const ValueKey('workspace-invitations-send')),
            )
            .onPressed,
        isNull,
      );

      // The reload brings two pilots a link, so the director is asked again.
      final ids = [for (final p in matrixParticipations()) p.id];
      final covered = ids.take(2).toList();
      for (final id in covered) {
        source.links[id.value] = 'https://x.test/${id.value}';
      }
      source.hold = null;
      hold.complete();
      await tester.pumpAndSettle();
      expect(source.sent, isEmpty);
      await tester.tap(find.byKey(const ValueKey('cards-send-confirm')));
      await tester.pumpAndSettle();

      expect(source.sent.single, hasLength(2));
      expect(source.sent.single.toSet().intersection(covered.toSet()), isEmpty);
      expect(find.byKey(optional), findsNothing);
      expect(
        find.textContaining('All 4 pilots have a QR code'),
        findsOneWidget,
      );
    });

    testWidgets('a first send that became a resend is confirmed again', (
      tester,
    ) async {
      final source = _Source();
      PilotInvitationSources.current = source;
      final sync = FakeAppSync();
      await _pump(tester, openServer(), sync: sync);
      const confirm = ValueKey('cards-send-confirm');
      const resendNote = ValueKey('cards-send-again-note');
      await tester.tap(
        find.byKey(const ValueKey('workspace-invitations-send')),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(resendNote), findsNothing);
      final hold = source.hold = Completer<void>();
      sync.state = AppSyncState(
        scopes: {ContestScopeKey(contestId): SyncScopeSummary(dataRevision: 1)},
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(confirm));
      await tester.pumpAndSettle();

      // Everyone was emailed elsewhere: the same four, now a resend.
      for (final p in matrixParticipations()) {
        source.links[p.id.value] = 'https://x.test/${p.id.value}';
        source.emailed.add(p.id.value);
      }
      source.hold = null;
      hold.complete();
      await tester.pumpAndSettle();

      expect(find.byKey(resendNote), findsOneWidget);
      expect(source.sent, isEmpty);
      await tester.tap(find.byKey(confirm));
      await tester.pumpAndSettle();
      expect(source.sent.single, hasLength(4));
    });

    testWidgets('losing the connection withdraws the offer', (tester) async {
      PilotInvitationSources.current = _Source();
      final connectivity = FakeAppConnectivity();
      await _pump(tester, openServer(), connectivity: connectivity);
      expect(find.byKey(optional), findsOneWidget);

      connectivity
        ..apiStatus = ConnectivityStatus.unavailable
        ..notifyListeners();
      await tester.pumpAndSettle();

      expect(find.byKey(optional), findsNothing);
    });
  });
}
