import 'package:soar_score_core/services/services.dart';
import 'package:soar_score_core/soar_score_core.dart' as core;
import 'package:test/test.dart';

import 'sync_slice_support.dart';

/// Scenario 6 (ticket 037, issue #91): "Director offline edit versus a
/// participant submission for the same score: the director's value wins, the
/// submission is kept as a silent record and visible in the score history."
///
/// The director enters a score while away from the service. In the meantime
/// the participant submits the same score, which lands on the service as an
/// attempt under participant authority and a `Submitted` placeholder. When
/// the director reconnects, the director's value wins, the submission stays
/// as a silent record that needs no action, and it shows in the score
/// history as not adopted.
void main() {
  forEachSyncSliceBackend((backend) {
    late SyncSliceServer server;
    late SyncSliceInstallation laptop;

    setUp(() async {
      server = await SyncSliceServer.open(backend);
      laptop = await server.openInstallation(label: 'Field laptop');
    });

    tearDown(() async {
      await laptop.close();
      await server.close();
    });

    test(
      "the director's entry beats the participant's submission and keeps it as a silent record",
      () async {
        final contestId = await drawContest(laptop.repository, server.director);
        final scope = core.ContestScopeKey(contestId);
        expect(
          await laptop.sync(core.DirectorScopeKey(server.director)),
          isNull,
        );
        expect(await laptop.sync(scope), isNull);

        final slots = await firstRoundSlots(laptop.repository, contestId);
        // The director enters offline; the entry waits in the outbox.
        await enterOfficial(
          laptop,
          contestId,
          slots.first,
          clientMutationId: 'director-entry',
        );

        // While the director is away, the participant submits the same
        // score: an attempt under participant authority and the placeholder
        // in Submitted, written as the self-scoring path does.
        final placeholder =
            (await server.stores.of('ScorePlaceholder').all())
                .cast<core.ScorePlaceholder>()
                .firstWhere((p) => p.assignmentId == slots.first);
        final configRevision =
            (await server.repository.contestConfigurationRevisionRepository
                .latestForContest(contestId))!;
        final matrixRevision =
            (await server.repository.matrixRevisionRepository
                .latestForContest(contestId))!;
        final submission = core.ScoreAttempt(
          id: core.Id.create(),
          contestId: contestId,
          scorePlaceholderId: placeholder.id,
          configRevisionId: configRevision.id,
          matrixRevisionId: matrixRevision.id,
          rawComponents: const {
            'time_flown': 480,
            'launch_height': 150,
            'landing': 'points_50',
          },
          actorId: core.Id.create(),
          authority: core.Authority.participant,
          clientMutationId: 'participant-1',
          baseScoreRevision: 0,
          acceptedAt: DateTime.utc(2026, 10, 14),
        );
        final submitted = {
          ...placeholder.toJson(),
          'revision': placeholder.revision + 1,
          'state': 'Submitted',
        };
        await server.repository.syncAcceptorStore.transaction((tx) async {
          await tx.writeEntity('ScoreAttempt', submission.toJson());
          await tx.writeEntity('ScorePlaceholder', submitted);
          final sequence = await tx.highestSequence(scope) + 1;
          await tx.recordMutation(
            core.MutationRecord(
              id: core.Id.create(),
              contestId: contestId,
              sequence: sequence,
              entityType: 'ScorePlaceholder',
              entityId: placeholder.id,
              clientMutationId: 'participant-1',
              authority: core.Authority.participant,
              clientTime: DateTime.utc(2026, 10, 14),
              payload: MutationPayload.save(submitted).toJson(),
              outcome: core.MutationOutcome.accepted,
            ),
          );
        });

        // The director reconnects: the entry goes up against the submission.
        expect(await laptop.sync(scope), isNull);

        // The director's value wins.
        expect(await server.count('official_scores'), 1);
        final official =
            (await server.stores.of('OfficialScore').all())
                .cast<core.OfficialScore>()
                .single;
        expect(official.components['time_flown'], 540);
        final stored = (await server.stores
                .of('ScorePlaceholder')
                .all())
            .cast<core.ScorePlaceholder>()
            .firstWhere((p) => p.assignmentId == slots.first);
        expect(stored.state, core.ScorePlaceholderState.official);

        // The submission is kept: both attempts are stored, the participant's
        // as the record that lost.
        expect(await server.count('score_attempts'), 2);

        // It is a silent record: it needs no action and resolves
        // automatically; nothing waits for the director's decision.
        final silent =
            await server.repository.syncAcceptorStore.transaction(
              (tx) async =>
                  await tx.silentConflicts(
                    scope,
                    reasonCode: 'director_over_participant',
                  ),
            );
        expect(silent, hasLength(1));
        expect(silent.single.requiresAction, isFalse);
        expect(silent.single.resolution, core.ConflictResolution.automatic);
        expect(
          await server.repository.syncAcceptorStore.transaction(
            (tx) async => await tx.conflictsNeedingAction(scope),
          ),
          isEmpty,
        );

        // And it is visible in the score history as not adopted, beside the
        // director's current entry.
        final history = await ScoresService(
          server.repository,
        ).history(contestId, slots.first);
        final byAuthority = {
          for (final entry in history.entries) entry.authority: entry,
        };
        expect(
          byAuthority[core.Authority.participant]!.outcome,
          core.ScoreHistoryOutcome.notAdopted,
        );
        expect(
          byAuthority[core.Authority.director]!.outcome,
          core.ScoreHistoryOutcome.current,
        );

        // The laptop holds the outcome: nothing pending, nothing rejected.
        expect(await laptop.pendingCount(scope), 0);
        expect(await laptop.rejectedMutations(scope), isEmpty);
      },
    );
  });
}