import 'dart:convert';

import 'package:soar_score_core/services/services.dart';
import 'package:soar_score_core/soar_score_core.dart' as core;
import 'package:test/test.dart';

import 'sync_slice_support.dart';

/// Scenario 7 (ticket 037, issue #91): "Configuration revision conflict:
/// two revisions with the same number from two installations -> Conflict with
/// side-by-side payloads; resolve and renumber."
///
/// The office saves the next configuration revision and syncs. The laptop
/// holds a revision of the same number: when it reaches the service, the
/// service refuses to number both revisions the same and records a conflict
/// holding both payloads side by side. The director takes the laptop's
/// revision; the service gives it the next free number, and every
/// installation ends on the renumbered series.
///
/// The laptop's revision reaches the service through a row placed in its
/// outbox directly, as the acceptor baseline does for the same conflict: the
/// product always numbers a revision from the latest one it holds, and the
/// two-installation construction (both installations saving the same number
/// offline) is blocked by a product gap - the losing installation's pull
/// collides with its own pending revision on the client's unique index of
/// (contest_id, revision_number) and its sync throws before the push, so the
/// conflict never occurs. See the issue #91 report for the evidence.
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
      'two revisions of the same number conflict side by side and the decision renumbers',
      () async {
        final contestId = await drawContest(office.repository, server.director);
        final scope = core.ContestScopeKey(contestId);
        expect(
          await office.sync(core.DirectorScopeKey(server.director)),
          isNull,
        );
        expect(await office.sync(scope), isNull);
        expect(
          await laptop.sync(core.DirectorScopeKey(server.director)),
          isNull,
        );
        expect(await laptop.sync(scope), isNull);

        core.MutationMetadata meta(String id) => core.MutationMetadata(
          clientMutationId: id,
          authority: core.Authority.director,
          clientTime: DateTime.utc(2026, 10, 14),
          actorId: server.director,
        );

        // The office saves the next revision (700 seconds) and syncs it.
        final officeLatest = await ContestConfigurationService(
          office.repository,
        ).latest(contestId);
        await ContestConfigurationService(office.repository).save(
          contestId,
          ConfigurationInput(
            baseRevisionNumber: officeLatest.revisionNumber,
            disciplineProfileId: officeLatest.disciplineProfileId,
            config: core.ContestConfig(
              core: officeLatest.config.core,
              discipline: const {'working_time': 700},
            ),
          ),
          createdBy: server.director,
          metadata: meta('cfg-office-2'),
        );
        expect(await office.sync(scope), isNull);
        final officeCfg = await ContestConfigurationService(
          office.repository,
        ).latest(contestId);
        expect(officeCfg.revisionNumber, 2);

        // The laptop takes over the contest's administration: a contest has
        // one open activation, held by the installation that writes to it,
        // and the laptop's competing revision has to reach the service.
        await InstallationSyncService(server.repository).activate(
          accountId: server.director,
          contestId: contestId,
          installationId: laptop.installationId,
          kind: core.ActivationKind.replacement,
        );

        // The laptop holds a revision of the same number (650 seconds). It
        // never saw the office's, and the service numbers revisions, so the
        // laptop's reaches the service only through its outbox: the office's
        // shape with a fresh id, claiming the number 2 the office took. No
        // entity row is written locally, so the laptop's pull applies the
        // office's revision cleanly and the push carries the laptop's.
        final competingId = core.Id.create();
        final competing = {
          ...officeCfg.toJson(),
          'id': competingId.value,
          'config': {
            ...officeCfg.config.toJson(),
            'discipline': const {'working_time': 650},
          },
        };
        await laptop.database.customStatement(
          'INSERT INTO mutation_records (id, contest_id, owner_account_id, '
          'sequence, entity_type, entity_id, base_revision, client_mutation_id, '
          'actor_id, authority, source_installation_id, source_device, '
          'client_time, server_acceptance_time, server_rejection_time, '
          'acknowledged_at, payload, outcome, reason_code, error_message, '
          'depends_on_mutation_id, aggregate_id) '
          'VALUES (?, ?, NULL, NULL, ?, ?, NULL, ?, ?, ?, NULL, NULL, ?, '
          'NULL, NULL, NULL, ?, ?, NULL, NULL, NULL, NULL)',
          [
            core.Id.create().value,
            contestId.value,
            'ContestConfigurationRevision',
            competingId.value,
            'cfg-laptop-2',
            server.director.value,
            // The exact text of Authority.director in
            // plan/data-model/enumerations.md; the enum exposes no getter.
            'Director',
            DateTime.utc(2026, 10, 14).toIso8601String(),
            jsonEncode(MutationPayload.save(competing).toJson()),
            'Pending',
          ],
        );

        // The laptop reconnects: the service keeps the office's revision and
        // records the laptop's as a conflict.
        expect(await laptop.sync(scope), isNull);
        expect(await office.sync(scope), isNull);

        final conflicts = await office.syncStore.conflictsNeedingAction(scope);
        expect(conflicts, hasLength(1));
        final conflict = conflicts.single;
        expect(conflict.reasonCode, 'config_revision_conflict');
        expect(conflict.requiresAction, isTrue);
        expect(conflict.entityId, competingId);
        // Both revisions are held side by side: the accepted office one and
        // the competing laptop one.
        expect(conflict.acceptedPayload?['id'], officeCfg.id.value);
        expect(conflict.competingPayload?['id'], competingId.value);

        // The director takes the laptop's revision.
        final outcome = await office.engine.resolveConflict(
          scope,
          conflict.id,
          clientMutationId: 'resolve-cfg-1',
          choice: core.ConflictResolutionChoice.tookCompeting,
        );
        expect(outcome.failure, isNull);
        expect(outcome.result?.outcome, core.MutationOutcome.accepted);

        // No conflict waits for a decision any more.
        expect(await office.syncStore.conflictsNeedingAction(scope), isEmpty);

        // The service renumbered the laptop's revision to the next free one.
        final revisions = await ContestConfigurationService(
          server.repository,
        ).revisions(contestId);
        expect([for (final r in revisions) r.revisionNumber], [1, 2, 3]);
        expect(revisions.last.id, competingId);
        expect(revisions.last.config.discipline['working_time'], 650);

        // The laptop ends on the renumbered series, with nothing pending.
        expect(await laptop.sync(scope), isNull);
        final laptopFinal = await ContestConfigurationService(
          laptop.repository,
        ).latest(contestId);
        expect(laptopFinal.revisionNumber, 3);
        expect(laptopFinal.config.discipline['working_time'], 650);
        expect(await laptop.pendingCount(scope), 0);
      },
    );
  });
}