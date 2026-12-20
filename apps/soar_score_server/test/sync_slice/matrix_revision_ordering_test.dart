import 'dart:convert';

import 'package:soar_score_core/services/services.dart';
import 'package:soar_score_core/soar_score_core.dart' as core;
import 'package:test/test.dart';

import 'sync_slice_support.dart';

/// Scenario 5 (ticket 037, issue #91): "Matrix revision and dependent scores
/// pushed in order; a score with an unknown revision is rejected, then
/// accepted after the revision is pushed."
///
/// The first test is the ordering half: the revision the scores depend on
/// goes up before them, in one batch, and all are accepted. The second is
/// the guard half: a score whose matrix revision the service lacks is
/// rejected with `unknown_matrix_revision`, and once the revision is pushed
/// the score is accepted.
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
      'the matrix revision reaches the service before the scores that depend on it',
      () async {
        final contestId = await drawContest(laptop.repository, server.director);
        final scope = core.ContestScopeKey(contestId);
        final slots = await firstRoundSlots(laptop.repository, contestId);
        await enterOfficial(
          laptop,
          contestId,
          slots.first,
          clientMutationId: 'entry-1',
        );

        // The outbox before the first contest-scope sync: every mutation the
        // batch carries, mapped from its client mutation id to its type.
        final pending = await laptop.syncStore.pendingMutations(scope);
        final typeOf = {
          for (final m in pending) m.clientMutationId: m.entityType,
        };

        expect(
          await laptop.sync(core.DirectorScopeKey(server.director)),
          isNull,
        );
        expect(await laptop.sync(scope), isNull);

        // The wire order of every contest-scope mutation: the revision comes
        // before the attempt, and the attempt before the official score.
        final wireTypes = [
          for (final exchange in server.bridge.exchanges
              .where((e) => e.scope == 'contest'))
            for (final id in exchange.clientMutationIds) typeOf[id] ?? '?',
        ];
        expect(wireTypes, contains('MatrixRevision'));
        expect(wireTypes, contains('ScoreAttempt'));
        expect(wireTypes, contains('OfficialScore'));
        expect(
          wireTypes.indexOf('MatrixRevision'),
          lessThan(wireTypes.indexOf('ScoreAttempt')),
        );
        expect(
          wireTypes.indexOf('ScoreAttempt'),
          lessThan(wireTypes.indexOf('OfficialScore')),
        );

        // All accepted: the service holds the score and nothing is left.
        expect(await server.count('official_scores'), 1);
        expect(await laptop.pendingCount(scope), 0);
        expect(await laptop.rejectedMutations(scope), isEmpty);
      },
    );

    test(
      'a score for a revision the service lacks is rejected, then accepted once the revision is pushed',
      () async {
        final contestId = await drawContest(
          laptop.repository,
          server.director,
          rounds: 1,
        );
        final scope = core.ContestScopeKey(contestId);
        expect(
          await laptop.sync(core.DirectorScopeKey(server.director)),
          isNull,
        );
        expect(await laptop.sync(scope), isNull);

        final slots = await firstRoundSlots(laptop.repository, contestId);
        final placeholder =
            (await laptop.repository.scorePlaceholderRepository
                .findForAssignment(slots.first))!;
        final configRevision =
            (await laptop.repository.contestConfigurationRevisionRepository
                .latestForContest(contestId))!;

        // Fabrication, as the acceptor baseline does for the same guard: the
        // product always creates the revision before its scores, so an
        // out-of-order score reaches the service only through a row placed
        // in the outbox directly. It names a revision the service has never
        // seen.
        final unknownRevision = core.Id.create();
        final attempt = core.ScoreAttempt(
          id: core.Id.create(),
          contestId: contestId,
          scorePlaceholderId: placeholder.id,
          configRevisionId: configRevision.id,
          matrixRevisionId: unknownRevision,
          rawComponents: const {
            'time_flown': 540,
            'launch_height': 200,
            'landing': 'points_50',
          },
          actorId: server.director,
          authority: core.Authority.director,
          clientMutationId: 'fabricated-attempt',
          baseScoreRevision: 0,
          acceptedAt: DateTime.utc(2026, 10, 13),
        );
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
            'ScoreAttempt',
            attempt.id.value,
            attempt.clientMutationId,
            server.director.value,
            // The exact text of Authority.director in
            // plan/data-model/enumerations.md; the enum exposes no getter.
            'Director',
            attempt.acceptedAt.toIso8601String(),
            jsonEncode(MutationPayload.save(attempt.toJson()).toJson()),
            'Pending',
          ],
        );

        // The service refuses the score: its matrix revision is unknown.
        expect(await laptop.sync(scope), isNull);
        final rejected = await laptop.rejectedMutations(scope);
        expect(rejected, hasLength(1));
        expect(rejected.single.clientMutationId, 'fabricated-attempt');
        expect(rejected.single.reasonCode, 'unknown_matrix_revision');
        expect(await server.count('score_attempts'), 0);

        // The revision reaches the service through a real redraw that
        // chooses its id, so the previously unknown revision now exists.
        final current =
            (await laptop.repository.matrixRevisionRepository
                .latestForContest(contestId))!;
        await MatrixRedrawService(laptop.repository).redraw(
          contestId,
          id: unknownRevision,
          firstRound: 2,
          rounds: 1,
          groupsPerRound: 1,
          randomSeed: 7,
          base: current.revisionNumber,
          actorId: server.director,
          metadata: core.MutationMetadata(
            clientMutationId: 'redraw-1',
            authority: core.Authority.director,
            clientTime: DateTime.utc(2026, 10, 14),
            actorId: server.director,
          ),
        );
        expect(await laptop.sync(scope), isNull);
        expect(
          await server.repository.matrixRevisionRepository.findById(
            unknownRevision,
          ),
          isNotNull,
        );

        // With the revision pushed, the score is accepted: the rejected row
        // is never sent again, so the director enters it anew.
        await enterOfficial(
          laptop,
          contestId,
          slots.first,
          clientMutationId: 'entry-after-revision',
        );
        expect(await laptop.sync(scope), isNull);
        expect(await server.count('official_scores'), 1);
        expect(await server.count('score_attempts'), 1);
        final stored = (await server.stores
                .of('ScorePlaceholder')
                .all())
            .cast<core.ScorePlaceholder>()
            .firstWhere((p) => p.assignmentId == slots.first);
        expect(stored.state, core.ScorePlaceholderState.official);

        // The rejected row stays in the outbox as history; nothing waits.
        expect(await laptop.pendingCount(scope), 0);
        expect(
          (await laptop.rejectedMutations(scope))
              .map((m) => m.clientMutationId),
          contains('fabricated-attempt'),
        );
      },
    );
  });
}