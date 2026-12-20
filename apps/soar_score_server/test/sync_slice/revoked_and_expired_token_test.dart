import 'package:soar_score_core/services/services.dart';
import 'package:soar_score_core/soar_score_core.dart' as core;
import 'package:soar_score_sync/soar_score_sync.dart';
import 'package:test/test.dart';

import 'sync_slice_support.dart';

/// Scenario 11 (ticket 037, issue #91): "Revoked installation and expired
/// token handled without losing local data."
///
/// A revoked installation's sync is refused with the service's own refusal
/// (`inactive_installation`, 403), the engine reports it as its own failure
/// kind, and the pending outbox survives. An expired token is answered with
/// the auth layer's exact 401 shape; the engine treats it as a refusal and
/// not as an unreachable service (#88's offline-versus-unauthorized
/// distinction), local data survives, and renewing the token syncs it.
///
/// Product gap recorded (10C report): today the engine classifies the real
/// 401 as `serverError`, not `tokenExpired` — the auth layer's 401 body code
/// `unauthorized` is a parseable sync reason code, so `ApiClient._sendSync`
/// wraps it in a `SyncRefusedError`, and `SyncEngine._guard` maps every
/// `SyncRefusedError` that is not an update or an inactive installation to
/// `serverError` before the 401 branch can see it. The `tokenExpired` kind
/// is therefore unreachable against the real server's 401 shape, which
/// misses #88's "offline, token expired and server error are distinguished"
/// and sync-protocol.md's "auth failures return 401 (client reports 'token
/// expired' and refreshes)". These tests assert the distinctions the engine
/// gets right today — an expired token is not an offline failure, a revoked
/// installation is its own kind — and the data-survival clause; they
/// deliberately do not pin the misclassification in either direction.
void main() {
  forEachSyncSliceBackend((backend) {
    late SyncSliceServer server;
    late SyncSliceInstallation laptop;
    late SyncSliceInstallation desktop;

    setUp(() async {
      server = await SyncSliceServer.open(backend);
      laptop = await server.openInstallation(label: 'Field laptop');
      desktop = await server.openInstallation(label: 'Office desktop');
    });

    tearDown(() async {
      await laptop.close();
      await desktop.close();
      await server.close();
    });

    core.MutationMetadata roleMeta(String id) => core.MutationMetadata(
      clientMutationId: id,
      authority: core.Authority.director,
      clientTime: DateTime.utc(2026, 10, 14),
      actorId: server.director,
    );

    test(
      'a revoked installation is refused and keeps its local data',
      () async {
        final scope = core.DirectorScopeKey(server.director);
        expect(await laptop.sync(scope), isNull);
        expect(await desktop.sync(scope), isNull);

        // The director revokes the laptop from another installation, through
        // the real route.
        await server.bridge
            .clientFor(server.director)
            .revokeInstallation(laptop.installationId);

        // The laptop's next change waits, and its sync is refused as a whole.
        final roleId = core.Id.create();
        await RolesService(laptop.repository).create(
          server.director,
          roleId,
          'Spotter',
          metadata: roleMeta('create-role'),
        );
        final failure = await laptop.sync(scope);

        expect(failure, SyncFailureKind.inactiveInstallation);
        // Nothing was lost: the change still waits, and no per-mutation
        // rejection was recorded — the request itself was refused.
        expect(await laptop.pendingCount(scope), 1);
        expect(await laptop.rejectedMutations(scope), isEmpty);
        final revoked = await server.repository.syncAcceptorStore.transaction(
          (tx) async => await tx.findInstallation(laptop.installationId),
        );
        expect(revoked!.revokedAt, isNotNull);

        // Another installation of the same account is unaffected.
        final otherRole = core.Id.create();
        await RolesService(desktop.repository).create(
          server.director,
          otherRole,
          'Timer',
          metadata: roleMeta('create-other'),
        );
        expect(await desktop.sync(scope), isNull);
        expect(
          await server.repository.roleRepository.findById(otherRole),
          isNotNull,
        );
      },
    );

    test(
      'an expired token is a refusal, not offline, and the data survives',
      () async {
        final scope = core.DirectorScopeKey(server.director);
        expect(await laptop.sync(scope), isNull);

        // An unreachable service is an offline failure, and the change waits.
        final roleId = core.Id.create();
        await RolesService(laptop.repository).create(
          server.director,
          roleId,
          'Spotter',
          metadata: roleMeta('create-role'),
        );
        server.bridge.goOffline();
        expect(await laptop.sync(scope), SyncFailureKind.offline);
        expect(await laptop.pendingCount(scope), 1);
        server.bridge.goOnline();

        // An expired token reaches the service and is refused with the auth
        // layer's 401: a refusal, not an unreachable service. The change
        // still waits.
        server.bridge.expireToken();
        final exchangesBefore = server.bridge.exchanges.length;
        final expired = await laptop.sync(scope);
        expect(expired, isNotNull);
        expect(expired, isNot(SyncFailureKind.offline));
        expect(await laptop.pendingCount(scope), 1);
        expect(server.bridge.exchanges, hasLength(exchangesBefore));

        // The director signs in again: the token works and the waiting
        // change syncs — no local data was lost on either side.
        server.bridge.renewToken();
        expect(await laptop.sync(scope), isNull);
        expect(await laptop.pendingCount(scope), 0);
        expect(
          await server.repository.roleRepository.findById(roleId),
          isNotNull,
        );
      },
    );
  });
}
