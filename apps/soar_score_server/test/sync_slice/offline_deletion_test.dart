import 'package:soar_score_core/services/services.dart';
import 'package:soar_score_core/soar_score_core.dart' as core;
import 'package:test/test.dart';

import 'sync_slice_support.dart';

/// Scenario 9 (ticket 037, issue #91): "Offline deletion: tombstone sent;
/// older changes to the deleted entity are rejected with entity_deleted."
///
/// The office renames a role while offline. The laptop deletes the same role
/// while offline and syncs first: the deletion lands and leaves a tombstone.
/// When the office reconnects with its older rename, the service refuses it
/// with `entity_deleted` - the deleted entity stays deleted.
void main() {
  forEachSyncSliceBackend((backend) {
    late SyncSliceServer server;
    late SyncSliceInstallation office;
    late SyncSliceInstallation laptop;

    setUp(() async {
      server = await SyncSliceServer.open(backend);
      office = await server.openInstallation(label: 'Office desktop');
      laptop = await server.openInstallation(label: 'Field laptop');
    });

    tearDown(() async {
      await office.close();
      await laptop.close();
      await server.close();
    });

    test(
      'the tombstone of an offline deletion rejects the older pending rename',
      () async {
        final scope = core.DirectorScopeKey(server.director);
        final roleId = core.Id.create();
        core.MutationMetadata meta(String id) => core.MutationMetadata(
          clientMutationId: id,
          authority: core.Authority.director,
          clientTime: DateTime.utc(2026, 10, 14),
          actorId: server.director,
        );

        // The office adds the role and syncs; the laptop pulls it.
        await RolesService(office.repository).create(
          server.director,
          roleId,
          'Spotter',
          metadata: meta('create-role'),
        );
        expect(await office.sync(scope), isNull);
        expect(await laptop.sync(scope), isNull);

        // The office renames the role offline; the change waits in its outbox.
        final role = await office.repository.roleRepository.findById(roleId);
        await RolesService(office.repository).rename(
          server.director,
          roleId,
          'Spotter II',
          baseRevision: role!.revision,
          metadata: meta('rename-role'),
        );

        // The laptop deletes the same role offline and syncs first.
        await RolesService(laptop.repository).delete(
          server.director,
          roleId,
          metadata: meta('delete-role'),
        );
        expect(await laptop.sync(scope), isNull);

        // The deletion landed: the role is gone and its tombstone is stored.
        expect(await server.repository.roleRepository.findById(roleId), isNull);
        expect(
          await server.repository.syncAcceptorStore.transaction(
            (tx) async => await tx.findTombstone('Role', roleId),
          ),
          isNotNull,
        );
        expect(await laptop.pendingCount(scope), 0);

        // The office reconnects with its older rename: the tombstone refuses
        // it, and the deletion stands.
        expect(await office.sync(scope), isNull);
        final refused = await office.rejectedMutations(scope);
        expect(refused, hasLength(1));
        expect(refused.single.clientMutationId, 'rename-role');
        expect(refused.single.reasonCode, 'entity_deleted');
        expect(await office.pendingCount(scope), 0);
        expect(await server.repository.roleRepository.findById(roleId), isNull);
      },
    );
  });
}