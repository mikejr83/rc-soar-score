import 'package:soar_score_core/services/services.dart';
import 'package:soar_score_core/soar_score_core.dart' as core;
import 'package:test/test.dart';

import '../../support/acceptor_harness.dart';
import '../../support/backends.dart';

void main() => forEachBackend(_tests);

const _components = {
  'time_flown': 540,
  'launch_height': 200,
  'landing': 'points_50',
};

/// A re-flight flight moved on the client stays a re-flight flight on the
/// server, and its participant follows it (#1108).
void _tests(Backend backend) {
  late AcceptorHarness harness;
  late core.Id contestId;
  late core.ContestScopeKey scope;
  var counter = 0;

  core.MutationMetadata meta() => core.MutationMetadata(
    clientMutationId: 'client-${counter++}',
    authority: core.Authority.director,
    clientTime: DateTime.utc(2026, 10, 14),
    actorId: harness.account,
  );

  Future<void> syncAll() async {
    final sent = await harness.outbox(scope);
    final out = await harness.exchange(scope, mutations: sent);
    await harness.acknowledge(sent, out.results);
  }

  setUp(() async {
    harness = await AcceptorHarness.open(backend, recalculates: true);
    contestId = await harness.drawContestOnClient(pilots: 8, groupsPerRound: 2);
    scope = core.ContestScopeKey(contestId);
    await harness.uploadAll(contestId);
  });

  tearDown(() => harness.close());

  test(
    'moving a re-flight flight keeps its re-flight and participant',
    () async {
      final matrix = await MatrixService(harness.clientRepository)
          .current(contestId);
      final round = matrix.rounds.firstWhere((r) => r.ordinal == 1);
      final first = matrix.assignments.firstWhere(
        (a) => a.scheduledRoundId == round.id && a.group == 1,
      );
      await ScoresService(harness.clientRepository).enterOfficialScore(
        contestId,
        first.id,
        clientMutationId: 'score-${counter++}',
        baseScoreRevision: 0,
        components: const {
          'time_flown': 540,
          'launch_height': 200,
          'landing': 'points_50',
        },
        actorId: harness.account,
        metadata: meta(),
      );
      final reFlight = await ReFlightService(harness.clientRepository)
          .reflyGroup(
            contestId,
            id: core.Id.create(),
            roundId: round.id,
            group: 1,
            awardedParticipationIds: {first.contestParticipationId},
            reason: 'Re-fly whole group',
            actorId: harness.account,
            metadata: meta(),
          );
      await syncAll();
      final participant =
          (await harness.clientRepository.reFlightParticipantRepository
                  .listForReFlight(reFlight.id))
              .firstWhere(
                (p) => p.contestParticipationId == first.contestParticipationId,
              );
      final flight = (await harness.clientRepository.matrixAssignmentRepository
          .findById(participant.assignmentId!))!;
      final replacement = core.Id.create();

      await AssignmentMoveService(harness.clientRepository).move(
        contestId,
        flight.id,
        id: replacement,
        group: 2,
        reason: 'Moved to another group',
        actorId: harness.account,
        metadata: meta(),
      );
      await syncAll();

      final moved = core.MatrixAssignment.fromJson(
        (await harness.stored('MatrixAssignment', replacement))!,
      );
      expect(moved.assignmentType, core.AssignmentType.reflight);
      expect(moved.reFlightId, reFlight.id);
      expect(moved.sourceAssignmentId, flight.sourceAssignmentId);
      expect(
        (await harness.stored(
          'MatrixAssignment',
          flight.id,
        ))!['superseded_by_assignment_id'],
        replacement.value,
      );
      // The original flight the re-flight re-flies is untouched.
      expect(
        (await harness.stored(
          'MatrixAssignment',
          first.id,
        ))!['superseded_by_assignment_id'],
        isNull,
      );
      final onServer =
          (await harness.serverRepository.reFlightParticipantRepository
                  .listForReFlight(reFlight.id))
              .firstWhere((p) => p.id == participant.id);
      expect(onServer.assignmentId, replacement);
    },
  );

  /// A scored re-flight of the first group, synced to the server.
  Future<(core.ReFlight, core.MatrixAssignment)> reflyAndSync() async {
    final matrix = await MatrixService(harness.clientRepository)
        .current(contestId);
    final round = matrix.rounds.firstWhere((r) => r.ordinal == 1);
    final first = matrix.assignments.firstWhere(
      (a) => a.scheduledRoundId == round.id && a.group == 1,
    );
    await ScoresService(harness.clientRepository).enterOfficialScore(
      contestId,
      first.id,
      clientMutationId: 'score-${counter++}',
      baseScoreRevision: 0,
      components: _components,
      actorId: harness.account,
      metadata: meta(),
    );
    final reFlight = await ReFlightService(harness.clientRepository).reflyGroup(
      contestId,
      id: core.Id.create(),
      roundId: round.id,
      group: 1,
      awardedParticipationIds: {first.contestParticipationId},
      reason: 'Re-fly whole group',
      actorId: harness.account,
      metadata: meta(),
    );
    final participants = await harness
        .clientRepository
        .reFlightParticipantRepository
        .listForReFlight(reFlight.id);
    final flight = (await harness.clientRepository.matrixAssignmentRepository
        .findById(
          participants
              .firstWhere(
                (p) => p.contestParticipationId == first.contestParticipationId,
              )
              .assignmentId!,
        ))!;
    await syncAll();
    return (reFlight, flight);
  }

  Future<core.MutationOutcome> forgedMove(core.MatrixAssignment flight) async {
    final replacement = core.Id.create().value;
    final stored = (await harness.stored('MatrixAssignment', flight.id))!;
    final out = await harness.exchange(
      scope,
      mutations: [
        harness.save('MatrixAssignment', {
          ...stored,
          'id': replacement,
          'group': 2,
          'reason': 'Forged move',
          'created_at': '2026-10-14T16:00:00Z',
        }, supersedes: flight.id.value),
      ],
    );
    return out.results.single.outcome;
  }

  for (final closed in ['finalized', 'cancelled']) {
    test('a move of a flight of a $closed re-flight is refused by the '
        'server', () async {
      final (reFlight, flight) = await reflyAndSync();
      if (closed == 'cancelled') {
        await ReFlightService(harness.clientRepository).cancel(
          contestId,
          reFlight.id,
          reason: 'Withdrawn',
          actorId: harness.account,
          metadata: meta(),
        );
      } else {
        for (final p
            in await harness.clientRepository.reFlightParticipantRepository
                .listForReFlight(reFlight.id)) {
          await ScoresService(harness.clientRepository).enterOfficialScore(
            contestId,
            p.assignmentId!,
            clientMutationId: 'score-${counter++}',
            baseScoreRevision: 0,
            components: _components,
            actorId: harness.account,
            metadata: meta(),
          );
        }
      }
      await syncAll();
      final status = core.ReFlight.fromJson(
        (await harness.stored('ReFlight', reFlight.id))!,
      ).status;
      expect(
        status,
        closed == 'cancelled'
            ? core.ReFlightStatus.cancelled
            : core.ReFlightStatus.finalized,
      );

      expect(await forgedMove(flight), core.MutationOutcome.conflict);
      expect(
        (await harness.stored(
          'MatrixAssignment',
          flight.id,
        ))!['superseded_by_assignment_id'],
        isNull,
      );
    });
  }
}
