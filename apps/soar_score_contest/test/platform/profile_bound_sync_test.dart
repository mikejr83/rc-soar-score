import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:soar_score_api/soar_score_api.dart';
import 'package:soar_score_contest/platform/acting_account.dart';
import 'package:soar_score_contest/platform/auth_epoch.dart';
import 'package:soar_score_contest/platform/profile_bound_sync.dart';
import 'package:soar_score_contest/server/embedded_server.dart';
import 'package:soar_score_core/soar_score_core.dart' as core;
import 'package:soar_score_data/soar_score_data.dart';
import 'package:soar_score_sync/soar_score_sync.dart';

import '../support/fake_auth_session.dart';

/// A sync's local writes belong to the exchange that brought them: once the
/// profile changed or the sign-in ended after the request was sent, the
/// response is not stored and the cursor does not move.
final _rowId = core.Id.parse('019c0000-0000-7000-8000-000000000001');

void main() {
  late Directory dir;
  late EmbeddedServer server;
  late FakeAuthSession auth;
  late AuthEpoch epoch;
  late ActingAccount acting;
  late SyncProfileBinding binding;
  late DriftSyncStore store;
  late ProfileBoundSyncStore bound;
  final accountA = core.Id.create();
  final scope = core.DirectorScopeKey(accountA);

  setUp(() async {
    dir = Directory.systemTemp.createTempSync('profile_bound_sync');
    server = await startEmbeddedServer('${dir.path}/soar_score.db');
    auth = FakeAuthSession(signedIn: true);
    epoch = AuthEpoch(auth);
    acting = ActingAccount(server, epoch);
    expect(acting.actAs(accountA, epoch: epoch.value), isTrue);
    binding = SyncProfileBinding(acting);
    store = DriftSyncStore(server.database);
    bound = ProfileBoundSyncStore(store, binding);
  });

  tearDown(() async {
    await server.close();
    dir.deleteSync(recursive: true);
  });

  void sendExchange() =>
      binding.pin(generation: binding.generation, owner: accountA);

  Future<void> expectRefusedAndUnmoved() async {
    await expectLater(
      bound.writeCursor(scope, 5),
      throwsA(isA<ApiNetworkError>()),
    );
    expect(await store.readCursor(scope), 0);
  }

  test('without a transition the cursor moves', () async {
    sendExchange();
    await bound.writeCursor(scope, 5);
    expect(await store.readCursor(scope), 5);
  });

  test('a first upload is not recorded after signing out', () async {
    final contest = core.ContestScopeKey(core.Id.create());
    sendExchange();
    acting.actAsLocal();

    await expectLater(
      bound.completeFirstUpload(
        contest.contestId,
        accepted: const {},
        acknowledgedSequence: 5,
        at: DateTime.utc(2026),
      ),
      throwsA(isA<ApiNetworkError>()),
    );
    await expectLater(
      bound.beginFirstUpload(contest.contestId, fits: (_) => true),
      throwsA(isA<ApiNetworkError>()),
    );
    expect(await store.readCursor(contest), 0);
  });

  test('signing out after the request is sent stores nothing', () async {
    sendExchange();
    acting.actAsLocal();
    await expectRefusedAndUnmoved();
  });

  test('another account signing in stores nothing', () async {
    sendExchange();
    acting.signedIn('auth0|b');
    await expectRefusedAndUnmoved();
  });

  test('a mismatch or a claim in between stores nothing', () async {
    sendExchange();
    server.markProfileMismatch();
    await expectRefusedAndUnmoved();

    server.actAsLocal();
    sendExchange();
    server.beginClaim(core.Id.create(), 'auth0|c');
    await expectRefusedAndUnmoved();
    server.endClaim();
  });

  test('signing out and in again (a new sign-in) stores nothing', () async {
    sendExchange();
    acting.actAsLocal();
    await auth.signOut();
    await auth.signIn();
    expect(acting.actAs(accountA, epoch: epoch.value), isTrue);
    await expectRefusedAndUnmoved();
  });

  group('dismissing a refusal', () {
    Future<void> insertRejected() => server.database.customStatement(
      'INSERT INTO mutation_records (id, owner_account_id, entity_type, '
      'entity_id, client_mutation_id, authority, client_time, payload, '
      "outcome, reason_code) VALUES ('${_rowId.value}', '${accountA.value}', 'Account', "
      "'e1', 'cm-1', 'Director', '2026-01-01T00:00:00Z', '{}', 'Rejected', "
      "'locked')",
    );

    Future<String?> acknowledgedAt() async =>
        (await server.database
                .customSelect(
                  "SELECT acknowledged_at FROM mutation_records WHERE id = '${_rowId.value}'",
                )
                .getSingle())
            .readNullable<String>('acknowledged_at');

    final at = DateTime.utc(2026, 2, 1);

    test('ignores the pin an old exchange left behind', () async {
      await insertRejected();
      sendExchange();
      // The sign-in ended and began again since that exchange: its pin is
      // stale, but the director's request is made under the new sign-in.
      acting.actAsLocal();
      await auth.signOut();
      await auth.signIn();
      expect(acting.actAs(accountA, epoch: epoch.value), isTrue);

      await bound.acknowledgeRefusals(scope, {_rowId}, at: at);

      expect(await acknowledgedAt(), at.toIso8601String());
    });

    test('a sign-out while it is queued applies nothing', () async {
      await insertRejected();
      final pending = bound.acknowledgeRefusals(scope, {_rowId}, at: at);
      acting.actAsLocal(); // signed out before the write finished

      await expectLater(pending, throwsA(isA<ApiNetworkError>()));
      expect(await acknowledgedAt(), isNull);
    });

    test('another account signing in applies nothing to its profile', () async {
      await insertRejected();
      final pending = bound.acknowledgeRefusals(scope, {_rowId}, at: at);
      acting.signedIn('auth0|b');

      await expectLater(pending, throwsA(isA<ApiNetworkError>()));
      expect(await acknowledgedAt(), isNull);
    });
  });

  test('an applied change that crosses a transition is refused', () async {
    var applied = 0;
    final applier = ProfileBoundChangeApplier(
      _CountingApplier(() => applied++, server),
      binding,
    );
    sendExchange();
    acting.signedIn('auth0|b');

    await expectLater(
      applier.apply(_change(scope)),
      throwsA(isA<ApiNetworkError>()),
    );
    expect(applied, 0);
  });

  test('the transition lands while the remote exchange is in flight', () async {
    final answer = Completer<void>();
    final gateway = ProfileBoundSyncGateway(
      _HeldGateway(answer.future),
      binding,
      (_) async => accountA,
    );

    final exchange = gateway.exchange(_request(accountA));
    await pumpEventQueue();
    acting.actAsLocal(); // signed out while the service is answering
    answer.complete();
    await expectLater(exchange, throwsA(isA<ApiNetworkError>()));

    await expectRefusedAndUnmoved();
  });

  test('a conflict decision does not replace the pin of a sync', () async {
    final gateway = ProfileBoundSyncGateway(
      _HeldGateway(Future.value()),
      binding,
      (_) async => accountA,
    );
    // A sync's exchange is sent, and the profile changes while it answers.
    await expectLater(
      gateway.exchange(_request(accountA)),
      throwsA(isA<ApiNetworkError>()),
    );
    // A mismatch that ended again: the profile looks as it did, but it
    // changed in between, so only the generation tells the exchange apart.
    server.markProfileMismatch();
    server.actAsLocal();

    // A decision starts meanwhile; it must not re-pin to the new state.
    await expectLater(
      gateway.resolveConflict(
        core.Id.create(),
        const ResolveConflictRequest(
          clientMutationId: 'c',
          choice: core.ConflictResolutionChoice.keptAccepted,
        ),
        scope: scope,
      ),
      throwsA(isA<ApiNetworkError>()),
    );

    await expectRefusedAndUnmoved();
  });

  test('the next exchange after a refusal stores normally', () async {
    sendExchange();
    acting.signedIn('auth0|b');
    await expectRefusedAndUnmoved();

    acting.signedIn(null);
    acting.actAsLocal();
    expect(acting.actAs(accountA, epoch: epoch.value), isTrue);
    sendExchange();
    await bound.writeCursor(scope, 5);
    expect(await store.readCursor(scope), 5);
  });
}

core.ReplicatedChange _change(core.SyncScopeKey scope) => core.ReplicatedChange(
  scope: scope,
  sequence: 1,
  entityType: 'contest',
  entityId: core.Id.create(),
  revision: 1,
  payload: const {},
);

SyncExchangeRequest _request(core.Id owner) => SyncExchangeRequest(
  protocolVersion: 1,
  schemaVersion: 1,
  installationId: core.Id.create(),
  scope: SyncScopeDto(ownerAccountId: owner),
  lastAcknowledgedSequence: 0,
  mutations: const [],
);

class _CountingApplier implements core.ReplicatedChangeApplier {
  _CountingApplier(this._onApply, this._server);

  final void Function() _onApply;
  final EmbeddedServer _server;

  @override
  Future<bool> apply(core.ReplicatedChange change) async {
    await _server.database.customStatement('UPDATE contests SET name = name');
    _onApply();
    return true;
  }

  @override
  Future<bool> applyAggregate(List<core.ReplicatedChange> changes) async {
    var changed = false;
    for (final change in changes) {
      if (await apply(change)) changed = true;
    }
    return changed;
  }
}

class _HeldGateway implements SyncGateway {
  _HeldGateway(this._gate);

  final Future<void> _gate;

  @override
  Future<SyncExchangeResponse> exchange(SyncExchangeRequest request) async {
    await _gate;
    throw ApiNetworkError(
      'lost',
      requestUri: Uri.parse('http://hosted.invalid/'),
    );
  }

  @override
  Future<SyncMutationResult> resolveConflict(
    core.Id conflictId,
    ResolveConflictRequest request, {
    required core.SyncScopeKey scope,
  }) async => throw ApiNetworkError(
    'lost',
    requestUri: Uri.parse('http://hosted.invalid/'),
  );

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}
