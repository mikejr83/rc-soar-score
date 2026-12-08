import 'package:soar_score_core/services/services.dart';
import 'package:soar_score_core/soar_score_core.dart' as core;
import 'package:soar_score_data/soar_score_data.dart';
import 'package:test/test.dart';

import '../support/backends.dart';
import '../support/drawn_contest.dart';
import '../support/fixtures.dart';
import '../support/matrix_slot.dart';

void main() => forEachBackend(_tests);

/// Discarding the score of a re-flight flight (a same-slot reset) and moving
/// a re-flight flight keep the flight a re-flight flight: its claim, group
/// membership and participant link survive (#1108).
void _tests(Backend backend) {
  group('re-flight flight replaced by a reset or move', () {
    late Installation inst;
    late Repository repository;
    late ScoresService scores;
    late ResultsService results;
    late ReFlightService reFlights;
    late core.Id contestId;
    late core.Id roundId;
    late List<MatrixSlot> firstRound;
    final actor = core.Id.create();
    var now = DateTime.utc(2026, 10, 17, 15);
    var mutations = 0;

    setUp(() async {
      inst = await Installation.open(backend);
      await SystemDataSeeder(inst.db).seed();
      repository = Repository(inst.db);
      now = DateTime.utc(2026, 10, 17, 15);
      scores = ScoresService(repository, clock: () => now);
      results = ResultsService(repository, clock: () => now);
      reFlights = ReFlightService(repository, clock: () => now);
      contestId = await drawnContest(repository, actor);
      final matrix = await MatrixService(repository).current(contestId);
      final first = matrix.rounds.firstWhere((round) => round.ordinal == 1);
      roundId = first.id;
      firstRound = [
        for (final assignment in matrix.assignments)
          if (assignment.scheduledRoundId == first.id)
            MatrixSlot(assignment.id, assignment.contestParticipationId),
      ];
    });

    tearDown(() => inst.close());

    core.MutationMetadata meta() => core.MutationMetadata(
      clientMutationId: 'rd-meta-${mutations++}',
      authority: core.Authority.director,
      clientTime: now,
      actorId: actor,
    );

    Future<void> enter(core.Id assignmentId, int seconds, {int base = 0}) =>
        scores.enterOfficialScore(
          contestId,
          assignmentId,
          clientMutationId: 'entry-${mutations++}',
          baseScoreRevision: base,
          components: {
            'time_flown': seconds,
            'launch_height': 200,
            'landing': 'points_50',
          },
          reason: base == 0 ? null : 'Timer misread',
          actorId: actor,
          metadata: meta(),
        );

    Future<List<core.MatrixAssignment>> flightsOf(core.Id reFlightId) async => [
      for (final a
          in await repository.matrixAssignmentRepository.listLiveForRound(
            roundId,
          ))
        if (a.reFlightId == reFlightId) a,
    ];

    /// Scores the first group, awards the re-flight of group 1 to pilot 0 and
    /// returns the re-flight id and its slots in pilot order.
    Future<(core.Id, List<core.MatrixAssignment>)> refly() async {
      for (var i = 0; i < 4; i++) {
        await enter(firstRound[i].assignmentId, [500, 540, 580, 590][i]);
      }
      now = now.add(const Duration(minutes: 5));
      final id = core.Id.create();
      await reFlights.reflyGroup(
        contestId,
        id: id,
        roundId: roundId,
        group: 1,
        awardedParticipationIds: {firstRound[0].participationId},
        reason: 'Interference',
        actorId: actor,
        metadata: meta(),
      );
      return (id, await flightsOf(id));
    }

    Future<core.MatrixAssignment> discard(core.MatrixAssignment flight) async {
      final placeholder = (await repository.scorePlaceholderRepository
          .findForAssignment(flight.id))!;
      final replacement = core.Id.create();
      await AssignmentMoveService(repository, clock: () => now).move(
        contestId,
        flight.id,
        id: replacement,
        group: flight.group,
        lane: flight.lane,
        reason: core.discardScoreReason,
        expectedScoreRevision: placeholder.scoreRevision,
        actorId: actor,
        metadata: meta(),
      );
      return (await repository.matrixAssignmentRepository.findById(
        replacement,
      ))!;
    }

    Future<double> overall(core.Id pilot) async =>
        (await results.read(contestId)).standings
            .firstWhere((s) => s.contestParticipationId == pilot)
            .overallScore;

    test('discarding a claimant\'s re-flight score keeps the claim', () async {
      final (reFlightId, flights) = await refly();
      final pilot = firstRound[0].participationId;
      final claimant = flights.firstWhere(
        (a) => a.contestParticipationId == pilot,
      );
      // The last member has not flown yet, so the re-flight is still open.
      for (final flight in flights.take(3)) {
        await enter(
          flight.id,
          flight.contestParticipationId == pilot ? 400 : 500,
        );
      }
      now = now.add(const Duration(minutes: 5));

      final replacement = await discard(claimant);

      expect(replacement.assignmentType, core.AssignmentType.reflight);
      expect(replacement.reFlightId, reFlightId);
      expect(replacement.sourceAssignmentId, claimant.sourceAssignmentId);
      expect(replacement.flightSequence, claimant.flightSequence);
      expect(replacement.group, claimant.group);
      expect(
        (await repository.matrixAssignmentRepository.findById(claimant.id))!
            .supersededByAssignmentId,
        replacement.id,
      );
      // The participant follows the new row, not the superseded one.
      final participants = await repository.reFlightParticipantRepository
          .listForReFlight(reFlightId);
      expect(
        participants
            .singleWhere((p) => p.contestParticipationId == pilot)
            .assignmentId,
        replacement.id,
      );
      // The original flight is still excused: the claim holds.
      final claims = await core.ReflightClaims.load(repository, contestId);
      expect(claims.isClaimed(replacement), isTrue);
      expect(
        claims.excusedSources(
          await repository.matrixAssignmentRepository.listLiveForRound(roundId),
        ),
        contains(claimant.sourceAssignmentId),
      );
      expect(await flightsOf(reFlightId), hasLength(4));

      // Re-entering the score restores the claimant's re-flight result.
      await enter(replacement.id, 400);
      await enter(flights.last.id, 500);
      await results.recalculate(contestId);
      expect(await overall(pilot), closeTo(350 / 450 * 1000, 1));
      expect(
        (await repository.reFlightRepository.findById(reFlightId))!.status,
        core.ReFlightStatus.finalized,
      );
    });

    test('discarding a non-claimant\'s re-flight score keeps it in the '
        'group and the original keeps counting', () async {
      final (reFlightId, flights) = await refly();
      final member = flights.firstWhere(
        (a) => a.contestParticipationId == firstRound[1].participationId,
      );
      for (final flight in flights.where((a) => a.id != flights.last.id)) {
        await enter(flight.id, 500);
      }

      final replacement = await discard(member);

      expect(replacement.reFlightId, reFlightId);
      final claims = await core.ReflightClaims.load(repository, contestId);
      expect(claims.isClaimed(replacement), isFalse);
      expect(await flightsOf(reFlightId), hasLength(4));
      // The group is not complete until the replacement is scored.
      final round = (await scores.list(contestId)).rounds
          .singleWhere((r) => r.ordinal == 1);
      expect(round.isComplete, isFalse);
      await enter(replacement.id, 500);
      await enter(flights.last.id, 500);
      expect(
        (await scores.list(contestId)).rounds
            .singleWhere((r) => r.ordinal == 1)
            .isComplete,
        isTrue,
      );
    });

    test('repeating the discard with the same id is idempotent', () async {
      final (_, flights) = await refly();
      final flight = flights.first;
      await enter(flight.id, 500);
      final placeholder = (await repository.scorePlaceholderRepository
          .findForAssignment(flight.id))!;
      final replacement = core.Id.create();
      Future<void> run() => AssignmentMoveService(repository).move(
        contestId,
        flight.id,
        id: replacement,
        group: flight.group,
        lane: flight.lane,
        reason: core.discardScoreReason,
        expectedScoreRevision: placeholder.scoreRevision,
        actorId: actor,
        metadata: meta(),
      );
      await run();
      await run();
      expect(
        (await repository.matrixAssignmentRepository.findById(replacement))!
            .reFlightId,
        isNotNull,
      );
    });

    test('a finalized re-flight refuses a discard', () async {
      final (reFlightId, flights) = await refly();
      for (final flight in flights) {
        await enter(flight.id, 500);
      }
      final reFlight = (await repository.reFlightRepository.findById(
        reFlightId,
      ))!;
      // Scoring every flight officially finalizes the re-flight.
      expect(reFlight.status, core.ReFlightStatus.finalized);
      await expectLater(
        discard(flights.first),
        throwsA(
          isA<core.ContestStateError>().having(
            (e) => e.code,
            'code',
            're_flight_closed',
          ),
        ),
      );
    });
  });
}
