import 'package:soar_score_api/soar_score_api.dart'
    show ActivateInstallationRequest, SyncRefusedError;
import 'package:soar_score_core/services/services.dart';
import 'package:soar_score_core/soar_score_core.dart' as core;
import 'package:test/test.dart';

import 'sync_slice_support.dart';

/// Scenario 10 (ticket 037, issue #91): "Replacement installation activation:
/// the old installation's later administrative mutation is rejected with
/// inactive_installation; reclaim flow works after pull and reconciliation."
///
/// INTERIM (coverage-matrix scenario 10): the contest app has no activation
/// flow yet — the sync engine never calls activateInstallation — so the test
/// drives ApiClient.activateInstallation directly against the handler, the way
/// the #89 replacement-installation proposal will wire it. The final version
/// waits on that client flow.
///
/// The office draws the contest and syncs, which opens its Initial activation.
/// A laptop pulls the contest and activates as the replacement: the office's
/// activation ends, and the office's next administrative change is rejected
/// inactive_installation. The laptop then enters a score, which leaves the
/// office behind: its reclaim is refused reclaim_requires_sync until it has
/// pulled the score and acknowledged it, and then succeeds, ending the
/// laptop's activation.
void main() {
  forEachSyncSliceBackend((backend) {
    group('scenario 10 — replacement installation and reclaim', () {
      late SyncSliceServer server;
      late SyncSliceInstallation office;
      late SyncSliceInstallation laptop;
      late core.Id contestId;
      late core.SyncScopeKey scope;

      setUp(() async {
        server = await SyncSliceServer.open(backend);
        office = await server.openInstallation(label: 'Office desktop');
        laptop = await server.openInstallation(label: 'Field laptop');
        contestId = await drawContest(office.repository, server.director);
        scope = core.ContestScopeKey(contestId);
      });

      tearDown(() async {
        await office.close();
        await laptop.close();
        await server.close();
      });

      /// The installation holding the contest's one open activation.
      Future<core.Id> openHolder() async {
        final activations =
            await server.repository.installationActivationRepository
                .listForContest(contestId);
        final open = activations.where((a) => a.isOpen).toList();
        expect(open, hasLength(1));
        return open.single.installationId;
      }

      Future<void> reclaim(core.Id installationId) async {
        await server.bridge.clientFor(server.director).activateInstallation(
          contestId,
          ActivateInstallationRequest(
            installationId: installationId,
            kind: core.ActivationKind.reclaim,
          ),
        );
      }

      test(
        'a replacement takes the contest, the old installation is refused, and its reclaim works after a pull',
        () async {
          core.MutationMetadata meta(String id) => core.MutationMetadata(
            clientMutationId: id,
            authority: core.Authority.director,
            clientTime: DateTime.utc(2026, 10, 14),
            actorId: server.director,
          );

          // The office uploads the contest, opening its Initial activation.
          expect(
            await office.sync(core.DirectorScopeKey(server.director)),
            isNull,
          );
          expect(await office.sync(scope), isNull);
          expect(await openHolder(), office.installationId);

          // The laptop pulls the contest; it holds no authority yet.
          expect(
            await laptop.sync(core.DirectorScopeKey(server.director)),
            isNull,
          );
          expect(await laptop.sync(scope), isNull);

          // The laptop activates as the replacement: the office's activation
          // ends and the laptop's opens.
          await server
              .bridge
              .clientFor(server.director)
              .activateInstallation(
                contestId,
                ActivateInstallationRequest(
                  installationId: laptop.installationId,
                  kind: core.ActivationKind.replacement,
                ),
              );
          expect(await openHolder(), laptop.installationId);

          // The office's next administrative change is rejected: it no longer
          // administers the contest.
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
          final refused = await office.rejectedMutations(scope);
          // Saving a configuration revision also touches the contest row, so
          // the office's refused write is more than one mutation; every one of
          // them is refused for the same reason.
          expect(refused, isNotEmpty);
          expect(refused.map((m) => m.reasonCode).toSet(), {
            'inactive_installation',
          });
          final configRefused = refused
              .where((m) => m.clientMutationId == 'cfg-office-2')
              .toList();
          expect(configRefused, hasLength(1));
          expect(
            configRefused.single.entityType,
            'ContestConfigurationRevision',
          );

          // The laptop enters a score, which leaves the office behind.
          final slots = await firstRoundSlots(laptop.repository, contestId);
          await enterOfficial(
            laptop,
            contestId,
            slots.first,
            clientMutationId: 'score-laptop-1',
          );
          expect(await laptop.sync(scope), isNull);

          // The office's reclaim is refused until it has pulled the contest's
          // current sequence.
          await expectLater(
            reclaim(office.installationId),
            throwsA(
              isA<SyncRefusedError>()
                  .having(
                    (e) => e.reason,
                    'reason',
                    core.SyncReasonCode.reclaimRequiresSync,
                  )
                  .having((e) => e.statusCode, 'statusCode', 409),
            ),
          );

          // The office pulls the score, then syncs once more to acknowledge
          // it: the service's cursor for an installation advances only to the
          // sequence the installation last reported, and a pull reports the
          // cursor it held before the pull, so the reclaim's behind-check
          // needs the acknowledging exchange as well.
          expect(await office.sync(scope), isNull);
          expect(await office.sync(scope), isNull);

          // The reclaim succeeds and ends the laptop's activation.
          await reclaim(office.installationId);
          expect(await openHolder(), office.installationId);
          final activations =
              await server.repository.installationActivationRepository
                  .listForContest(contestId);
          expect(
            activations.singleWhere((a) => a.isOpen).kind,
            core.ActivationKind.reclaim,
          );
        },
      );
    });
  });
}