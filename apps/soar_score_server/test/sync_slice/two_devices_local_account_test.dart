import 'package:soar_score_api/soar_score_api.dart' show ClaimLocalAccountRequest;
import 'package:soar_score_core/soar_score_core.dart' as core;
import 'package:soar_score_data/soar_score_data.dart' show LocalAccountRepository;
import 'package:test/test.dart';

import 'sync_slice_support.dart';

/// Scenario 15 (coverage-matrix; ticket 037): "Two devices / local account."
///
/// This is the slice (server) leg of the scenario the contest app covers in
/// apps/soar_score_contest/test/platform/two_installations_sync_test.dart.
/// Device B works offline under its own Local account and makes a contest; it
/// then signs in, which claims the Local account into the shared director and
/// re-points B's rows to it. Device A syncs again and receives what B made:
/// it lists the account's contests on the service and syncs the one it does
/// not hold — the product's discovery step (NativeSync._discover), driven
/// here directly. A contest's changes ride the contest's own scope stream,
/// never the director's, so the discovery listing is how A finds B's contest
/// without anyone naming its id or asking to look inside it.
///
/// The slice drives the claim with the product's own pieces —
/// LocalAccountRepository.ensure/reassignTo and the local-claims route —
/// instead of the contest app's NativeSync.accountClaimed and
/// LocalAccountClaimer, which live outside this package. reassignTo moves the
/// contest and its pending outbox mutations (mutation_records is one of the
/// re-pointed references, payload included) from the Local id to the
/// director, so B's push carries them as the director's and the service
/// stores the contest under the director.
void main() {
  forEachSyncSliceBackend((backend) {
    group('scenario 15 — two devices and a local account', () {
      late SyncSliceServer server;
      late SyncSliceInstallation a;
      late SyncSliceInstallation b;

      setUp(() async {
        server = await SyncSliceServer.open(backend);
        a = await server.openInstallation(label: 'Device A');
        b = await server.openInstallation(label: 'Device B');
      });

      tearDown(() async {
        await a.close();
        await b.close();
        await server.close();
      });

      test(
        'A receives the contest B made offline under its Local account',
        () async {
          // Device A signs in and syncs first, before B goes offline.
          expect(
            await a.sync(core.DirectorScopeKey(server.director)),
            isNull,
          );

          // B works offline under its own Local account and makes a contest.
          final local = await LocalAccountRepository(b.database).ensure();
          final contestId = core.Id.create();
          await b.repository.contestRepository.save(
            core.Contest(
              id: contestId,
              name: 'Spring B',
              startDateTime: DateTime.utc(2026, 4, 15, 10),
              endDateTime: DateTime.utc(2026, 4, 16, 20),
              timezone: 'America/Denver',
              ownerAccountId: local,
              createdAt: DateTime.utc(2026, 4),
              updatedAt: DateTime.utc(2026, 4),
            ),
            metadata: core.MutationMetadata(
              clientMutationId: 'm-b',
              authority: core.Authority.director,
              clientTime: DateTime.utc(2026, 4),
              actorId: local,
            ),
          );

          // B signs in: the Local account is claimed into the director and the
          // installation's rows move to it.
          await server.bridge.clientFor(server.director).claimLocalAccount(
            ClaimLocalAccountRequest(localAccountId: local),
          );
          await LocalAccountRepository(b.database).reassignTo(server.director);

          // B syncs what the claim made syncable.
          expect(
            await b.sync(core.DirectorScopeKey(server.director)),
            isNull,
          );
          expect(await b.sync(core.ContestScopeKey(contestId)), isNull);

          // The server holds B's contest under the director now.
          expect(
            (await server.repository.contestRepository.findById(contestId))
                ?.ownerAccountId,
            server.director,
          );

          // A syncs again: the director's own data comes down by itself, and
          // a director-scope pull carries no contest changes — a contest's
          // changes ride the contest's own scope. A finds B's contest through
          // the account's contest listing, the call NativeSync._discover
          // makes, and syncs the one it does not hold.
          expect(
            await a.sync(core.DirectorScopeKey(server.director)),
            isNull,
          );
          final listed = await server.bridge
              .clientFor(server.director)
              .contests();
          expect(listed.map((c) => c.id.value), contains(contestId.value));
          expect(
            listed.singleWhere((c) => c.id == contestId).ownerAccountId,
            server.director,
          );
          expect(await a.sync(core.ContestScopeKey(contestId)), isNull);

          // A holds B's contest, owned by the director now.
          final onA = await a.repository.contestRepository.findById(contestId);
          expect(onA?.name, 'Spring B');
          expect(onA?.ownerAccountId, server.director);
        },
      );
    });
  });
}