import 'package:soar_score_api/soar_score_api.dart'
    show
        RegisterInstallationRequest,
        SyncExchangeRequest,
        SyncRefusedError,
        SyncScopeDto;
import 'package:soar_score_core/services/services.dart';
import 'package:soar_score_core/soar_score_core.dart' as core;
import 'package:soar_score_sync/soar_score_sync.dart';
import 'package:test/test.dart';

import 'sync_slice_support.dart';

/// Scenario 12 (ticket 037, issue #91): "Old schema version is told to
/// update before syncing."
///
/// An installation from an older app build — one reporting a schema below
/// the service's — is told to update before any sync happens: the engine
/// reads the service's published range at the first sync and stops with
/// `updateRequired` without sending an exchange or registering, and an
/// exchange that carries an old schema is refused with `schema_too_old`
/// (426) before the installation is even looked up.
///
/// The hosted server accepts every schema from `SyncProtocol.minSchemaVersion`
/// (8) up to the database's (8), so "old" here means below that floor: schema 7
/// (v0.2.1), which cannot read the discipline type `F5L` (#1259). A client on
/// the oldest accepted schema syncs instead of being told to update (issue
/// #90). The unit-level contract is in soar_score_core's
/// `sync_versions_test.dart`, soar_score_api_handlers'
/// `sync_version_negotiation_test.dart` and soar_score_sync's
/// `failures_test.dart`.
void main() {
  forEachSyncSliceBackend((backend) {
    late SyncSliceServer server;

    setUp(() async {
      server = await SyncSliceServer.open(backend);
    });

    tearDown(() async {
      await server.close();
    });

    test(
      'an installation on an old schema is told to update before syncing',
      () async {
        final old = await server.openInstallation(
          label: 'Old app build',
          schemaVersion: 7,
        );
        addTearDown(old.close);
        final scope = core.DirectorScopeKey(server.director);

        // A change waits in the old installation's outbox, as any offline edit
        // would.
        final roleId = core.Id.create();
        await RolesService(old.repository).create(
          server.director,
          roleId,
          'Spotter',
          metadata: core.MutationMetadata(
            clientMutationId: 'create-role',
            authority: core.Authority.director,
            clientTime: DateTime.utc(2026, 10, 14),
            actorId: server.director,
          ),
        );

        final exchangesBefore = server.bridge.exchanges.length;
        final failure = await old.sync(scope);

        // Told to update: the engine stopped at the version check.
        expect(failure, SyncFailureKind.updateRequired);
        // No exchange was sent and the installation was never registered —
        // the refusal happens before any sync traffic.
        expect(server.bridge.exchanges, hasLength(exchangesBefore));
        expect(await server.count('installations'), 0);
        // The local data is intact, and the refusal repeats on every sync.
        expect(await old.pendingCount(scope), 1);
        expect(await old.repository.roleRepository.findById(roleId), isNotNull);
        expect(await old.sync(scope), SyncFailureKind.updateRequired);
      },
    );

    test('an installation on the oldest accepted schema still syncs', () async {
      final oldest = await server.openInstallation(
        label: 'Oldest accepted app build',
        schemaVersion: core.SyncProtocol.minSchemaVersion,
      );
      addTearDown(oldest.close);
      final scope = core.DirectorScopeKey(server.director);

      final roleId = core.Id.create();
      await RolesService(oldest.repository).create(
        server.director,
        roleId,
        'Spotter',
        metadata: core.MutationMetadata(
          clientMutationId: 'create-role',
          authority: core.Authority.director,
          clientTime: DateTime.utc(2026, 10, 14),
          actorId: server.director,
        ),
      );

      expect(await oldest.sync(scope), isNull);
      expect(await oldest.pendingCount(scope), 0);
      expect(await server.count('installations'), 1);
    });

    test('an exchange carrying an old schema is refused before the '
        'installation is looked up', () async {
      final client = server.bridge.clientFor(server.director);
      SyncExchangeRequest exchangeWith(int schema, core.Id installation) =>
          SyncExchangeRequest(
            protocolVersion: 1,
            schemaVersion: schema,
            installationId: installation,
            scope: SyncScopeDto.owner(server.director),
            lastAcknowledgedSequence: 0,
          );

      // From an installation the service has never seen: still the version
      // refusal, not `unknown_installation` — the version check comes first.
      await expectLater(
        client.exchange(exchangeWith(7, core.Id.create())),
        throwsA(
          isA<SyncRefusedError>()
              .having(
                (e) => e.reason,
                'reason',
                core.SyncReasonCode.schemaTooOld,
              )
              .having((e) => e.statusCode, 'statusCode', 426)
              .having((e) => e.requiresUpdate, 'requiresUpdate', isTrue),
        ),
      );

      // From a registered installation — the realistic old client — the same
      // refusal: 426 schema_too_old, and the error says an update is needed.
      final registered = core.Id.create();
      await client.registerInstallation(
        RegisterInstallationRequest(
          id: registered,
          label: 'Old app build',
          platform: core.Platform.windows,
        ),
      );
      await expectLater(
        client.exchange(exchangeWith(7, registered)),
        throwsA(
          isA<SyncRefusedError>().having(
            (e) => e.reason,
            'reason',
            core.SyncReasonCode.schemaTooOld,
          ),
        ),
      );
    });
  });
}
