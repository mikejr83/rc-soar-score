import 'dart:async';

import 'package:drift/drift.dart' show Variable;
import 'package:soar_score_core/services/services.dart';
import 'package:soar_score_core/soar_score_core.dart' as core;
import 'package:soar_score_data/soar_score_data.dart';
import 'package:test/test.dart';

import '../../support/acceptor_harness.dart';
import '../../support/backends.dart';
import '../../support/overlap_support.dart';

void main() {
  forPostgresOnly(_tests);
  forPostgresOnly(_gateTests);

  test('settling releases the lock and waits for every started operation, '
      'whatever they did', () async {
    final release = Completer<void>();
    var waited = false;
    final parked = release.future.then((_) async {
      await Future<void>.delayed(const Duration(milliseconds: 20));
      waited = true;
    });
    final failing = Future<void>.error(StateError('exchange failed'))..ignore();

    await settleStarted([release], [parked, failing, null]);

    expect(release.isCompleted, isTrue);
    expect(waited, isTrue);
  });
}

/// Two PostgreSQL sessions publish the same contest at once: a manual publish
/// built from the old configuration commits first while the synced
/// configuration edit's publish is already waiting to store. The database
/// compares the publication revision in the update itself, so the sync
/// publish is refused as stale (not by the projection's unique key), rebuilds
/// and leaves the synced configuration public.
void _tests(Backend backend) {
  test('overlapping publishes: the older manual commit does not win', () async {
    final harness = await AcceptorHarness.open(
      backend,
      recalculates: true,
      publishes: true,
    );
    addTearDown(harness.close);
    final contestId = await harness.drawContestOnClient();
    final scope = core.ContestScopeKey(contestId);
    await harness.uploadAll(contestId);
    final contest = (await harness.serverRepository.contestRepository.findById(
      contestId,
    ))!;
    await PublicationService(harness.serverRepository).publish(
      contestId,
      actorId: harness.account,
      authority: core.Authority.director,
      clientMutationId: 'first',
      sourceContestRevision: contest.revision,
    );

    // A second, independent session on the same database.
    final manualDb = SoarScoreDatabase(
      postgresConfig!.named(harness.server.databaseName!).toPgDatabase(),
      profile: DatabaseProfile.server,
    );
    addTearDown(manualDb.close);
    final manualRepository = Repository(manualDb);

    // The manual publish stores (the identity row is now locked) and stays
    // uncommitted.
    final observerDb = SoarScoreDatabase(
      postgresConfig!.named(harness.server.databaseName!).toPgDatabase(),
      profile: DatabaseProfile.server,
    );
    addTearDown(observerDb.close);
    late final int manualPid;
    final stored = Completer<void>();
    final commit = Completer<void>();
    final manual = manualDb.transaction(() async {
      await PublicationService(manualRepository).publish(
        contestId,
        actorId: harness.account,
        authority: core.Authority.director,
        clientMutationId: 'manual',
        sourceContestRevision: contest.revision,
      );
      manualPid =
          (await manualDb
                  .customSelect('SELECT pg_backend_pid() AS pid')
                  .getSingle())
              .read<int>('pid');
      stored.complete();
      await commit.future;
    });
    Future<SyncExchangeOutput>? sync;
    // A manual publish that fails before it is ready ends the wait below.
    manual.then<void>(
      (_) {},
      onError: (Object error, StackTrace stack) {
        if (!stored.isCompleted) stored.completeError(error, stack);
      },
    );
    try {
      await stored.future;

      // The configuration edit syncs; its publish has to wait for that row.
      await ContestConfigurationService(harness.clientRepository).save(
        contestId,
        ConfigurationInput(
          baseRevisionNumber: 1,
          disciplineProfileId: core.SystemDisciplineProfiles.f5jId,
          config: core.ContestConfig(
            core: const {
              'drop_after_rounds': [1],
            },
            discipline: const {'working_time': 600},
          ),
        ),
        createdBy: harness.account,
        metadata: core.MutationMetadata(
          clientMutationId: 'drop-rounds',
          authority: core.Authority.director,
          clientTime: DateTime.utc(2026, 10, 15),
          actorId: harness.account,
        ),
      );
      final sent = await harness.outbox(scope);
      final started = sync = harness.exchange(scope, mutations: sent)..ignore();
      // PostgreSQL itself says when the sync publish waits on the manual
      // transaction's lock, so the two overlap whatever the runner's speed.
      await _waitUntilBlockedBy(observerDb, manualPid);
      commit.complete();
      await manual;
      final out = await started;
      await harness.acknowledge(sent, out.results);

      final identity = (await harness
          .serverRepository
          .publicationIdentityRepository
          .findForContest(contestId))!;
      final current = (await harness
          .serverRepository
          .publicationProjectionRepository
          .findById(identity.currentProjectionId!))!;
      expect(current.configRevision, 2);
      expect(current.clientMutationId, startsWith('auto-pending-'));
      expect(current.projectionRevision, 3);
    } finally {
      // Whatever failed above, release the lock and let both operations end
      // before the databases close; the original failure is the one reported.
      await settleStarted([commit], [manual, sync]);
    }
  });
}

/// A synced Hide Results write takes the contest's score gate before it
/// stores and marks, so a gated publish that read the old visibility cannot
/// clear the marker of a change it did not read (#1206).
void _gateTests(Backend backend) {
  test(
    'a synced visibility change waits for a running gated publish',
    () async {
      final harness = await AcceptorHarness.open(
        backend,
        recalculates: true,
        publishes: true,
      );
      addTearDown(harness.close);
      final contestId = await harness.drawContestOnClient();
      final scope = core.ContestScopeKey(contestId);
      await harness.uploadAll(contestId);
      final contest = (await harness.serverRepository.contestRepository
          .findById(contestId))!;
      await PublicationService(harness.serverRepository).publish(
        contestId,
        actorId: harness.account,
        authority: core.Authority.director,
        clientMutationId: 'first',
        sourceContestRevision: contest.revision,
      );
      // A started round gives hiding its cutoff.
      final assignment = (await MatrixService(
        harness.clientRepository,
      ).current(contestId)).assignments.first;
      await ScoresService(harness.clientRepository).enterOfficialScore(
        contestId,
        assignment.id,
        clientMutationId: 'gate-score',
        baseScoreRevision: 0,
        components: const {
          'time_flown': 500,
          'launch_height': 200,
          'landing': 'points_50',
        },
        actorId: harness.account,
        metadata: core.MutationMetadata(
          clientMutationId: 'gate-score',
          authority: core.Authority.director,
          clientTime: DateTime.utc(2026, 10, 15),
          actorId: harness.account,
        ),
      );
      final scores = await harness.outbox(scope);
      final scored = await harness.exchange(scope, mutations: scores);
      await harness.acknowledge(scores, scored.results);
      final fresh = (await harness.clientRepository.contestRepository.findById(
        contestId,
      ))!;
      await ContestsService(harness.clientRepository).applyAction(
        contestId,
        core.ContestAction.hideResults,
        baseRevision: fresh.revision,
        metadata: core.MutationMetadata(
          clientMutationId: 'gate-hide',
          authority: core.Authority.director,
          clientTime: DateTime.utc(2026, 10, 15),
          actorId: harness.account,
        ),
      );
      final sent = await harness.outbox(scope);

      final otherDb = SoarScoreDatabase(
        postgresConfig!.named(harness.server.databaseName!).toPgDatabase(),
        profile: DatabaseProfile.server,
      );
      addTearDown(otherDb.close);
      final observerDb = SoarScoreDatabase(
        postgresConfig!.named(harness.server.databaseName!).toPgDatabase(),
        profile: DatabaseProfile.server,
      );
      addTearDown(observerDb.close);
      late final int gatePid;
      final held = Completer<void>();
      final release = Completer<void>();
      // A gated publish in another session: holds the contest gate.
      final gated = Repository(otherDb).officialScoreRepository
          .withContestGate(contestId, () async {
            gatePid =
                (await otherDb
                        .customSelect('SELECT pg_backend_pid() AS pid')
                        .getSingle())
                    .read<int>('pid');
            held.complete();
            await release.future;
          });
      Future<SyncExchangeOutput>? sync;
      try {
        await readyOrDone(held.future, gated);
        final started = sync = harness.exchange(scope, mutations: sent)
          ..ignore();
        await _waitUntilBlockedBy(observerDb, gatePid);
        // The hide has not been stored: it waits for the gate.
        // (Read from another session: the exchange holds this one.)
        expect(
          (await Repository(observerDb).contestRepository.findById(contestId))!
              .resultsHiddenThroughRound,
          isNull,
        );
        release.complete();
        await gated;
        await started;
      } finally {
        await settleStarted([release], [gated, sync]);
      }

      final identity = (await harness
          .serverRepository
          .publicationIdentityRepository
          .findForContest(contestId))!;
      expect(identity.resultsHiddenThroughRound, isNotNull);
    },
  );
}

/// Polls until a session waits for a lock held by [blockerPid].
Future<void> _waitUntilBlockedBy(
  SoarScoreDatabase observer,
  int blockerPid,
) async {
  final deadline = DateTime.now().add(const Duration(seconds: 15));
  while (DateTime.now().isBefore(deadline)) {
    final rows = await observer
        .customSelect(
          'SELECT count(*) AS waiting FROM pg_stat_activity '
          r'WHERE $1 = ANY(pg_blocking_pids(pid))',
          variables: [Variable<int>(blockerPid)],
        )
        .get();
    if (rows.single.read<int>('waiting') > 0) return;
    await Future<void>.delayed(const Duration(milliseconds: 25));
  }
  fail('no session waited for the manual publish within 15 seconds');
}
