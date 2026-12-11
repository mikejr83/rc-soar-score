import 'package:soar_score_core/services/services.dart';
import 'package:soar_score_core/soar_score_core.dart' as core;
import 'package:soar_score_data/soar_score_data.dart';
import 'package:test/test.dart';

import '../support/backends.dart';
import '../support/drawn_contest.dart';
import '../support/fixtures.dart';
import '../support/matrix_slot.dart';

void main() => forEachBackend(_tests);

/// The results service against the real repositories: what it stores, what
/// it reads back, and when it calls the stored results stale.
void _tests(Backend backend) {
  group('ResultsService', () {
    late Installation inst;
    late Repository repository;
    late ScoresService scores;
    late ResultsService results;
    late core.Id contestId;
    late List<MatrixSlot> firstRound;
    final actor = core.Id.create();
    var now = DateTime.utc(2026, 10, 17, 15);

    setUp(() async {
      inst = await Installation.open(backend);
      await SystemDataSeeder(inst.db).seed();
      repository = Repository(inst.db);
      now = DateTime.utc(2026, 10, 17, 15);
      scores = ScoresService(repository, clock: () => now);
      results = ResultsService(repository, clock: () => now);
      contestId = await drawnContest(repository, actor);
      final matrix = await MatrixService(repository).current(contestId);
      final first = matrix.rounds.firstWhere((round) => round.ordinal == 1);
      firstRound = [
        for (final assignment in matrix.assignments)
          if (assignment.scheduledRoundId == first.id)
            MatrixSlot(assignment.id, assignment.contestParticipationId),
      ];
    });

    tearDown(() => inst.close());

    var mutations = 0;
    Future<void> enter(MatrixSlot slot, int seconds, {int base = 0}) =>
        scores.enterOfficialScore(
          contestId,
          slot.assignmentId,
          clientMutationId: 'entry-${mutations++}',
          baseScoreRevision: base,
          components: {
            'time_flown': seconds,
            'launch_height': 200,
            'landing': 'points_50',
          },
          reason: base == 0 ? null : 'Timer misread',
          actorId: actor,
          metadata: core.MutationMetadata(
            clientMutationId: 'meta-${mutations++}',
            authority: core.Authority.director,
            clientTime: now,
            actorId: actor,
          ),
        );

    Future<void> enterPenalty(MatrixSlot slot, int seconds, int penalty) =>
        scores.enterOfficialScore(
          contestId,
          slot.assignmentId,
          clientMutationId: 'entry-${mutations++}',
          baseScoreRevision: 0,
          components: {
            'time_flown': seconds,
            'launch_height': 200,
            'landing': 'points_50',
            'cumulative_penalty': penalty,
          },
          actorId: actor,
          metadata: core.MutationMetadata(
            clientMutationId: 'meta-${mutations++}',
            authority: core.Authority.director,
            clientTime: now,
            actorId: actor,
          ),
        );

    // Raw scores are time + 50 (landing) - 100 (height penalty).
    const times = [500, 540, 580, 590];

    Future<void> scoreRoundOne() async {
      for (var i = 0; i < firstRound.length; i++) {
        await enter(firstRound[i], times[i]);
      }
    }

    test(
      'a contest with no scores has no standings and is not stale',
      () async {
        final read = await results.read(contestId);

        expect(read.asOfRound, isNull);
        expect(read.standings, isEmpty);
        expect(read.isStale, isFalse);
        expect(read.isPreliminary, isFalse);
      },
    );

    test('scores nobody has calculated yet read as stale', () async {
      await scoreRoundOne();

      final read = await results.read(contestId);

      expect(read.standings, isEmpty);
      expect(read.isStale, isTrue);
      expect(read.isPreliminary, isTrue);
    });

    test('standings match the scoring engine for a scored round', () async {
      await scoreRoundOne();

      final read = await results.recalculate(contestId);

      expect(read.asOfRound, 1);
      expect(read.isStale, isFalse);
      expect(read.isPreliminary, isFalse);
      expect(read.standings, hasLength(4));
      final byPlace = {
        for (final standing in read.standings)
          standing.contestParticipationId: standing,
      };
      // The winner of the only group scores 1000; the others are scaled by
      // their raw score against the winner's.
      const raw = [450.0, 490.0, 530.0, 540.0];
      for (var i = 0; i < 4; i++) {
        final standing = byPlace[firstRound[i].participationId]!;
        expect(standing.place, 4 - i, reason: 'pilot $i');
        expect(
          standing.overallScore,
          closeTo(raw[i] / 540 * 1000, 0.05),
          reason: 'pilot $i',
        );
        expect(standing.calculationVersion, 'f5j-3');
      }
      expect([for (final s in read.standings) s.place], [1, 2, 3, 4]);
    });

    test('a cumulative penalty is counted in the standings and stored on the flight', () async {
      // The leader (raw 540, group 1000) takes a penalty large enough to
      // drop them below the runner-up.
      await enter(firstRound[0], times[0]);
      await enter(firstRound[1], times[1]);
      await enter(firstRound[2], times[2]);
      await enterPenalty(firstRound[3], times[3], 400);

      final read = await results.recalculate(contestId);
      expect(read.standings, hasLength(4));
      final byPilot = {
        for (final standing in read.standings)
          standing.contestParticipationId: standing,
      };
      final leader = byPilot[firstRound[3].participationId]!;
      final runnerUp = byPilot[firstRound[2].participationId]!;
      expect(leader.penaltyTotal, 400);
      expect(runnerUp.penaltyTotal, 0);
      // The penalty drops the leader to last, behind the three others.
      expect(leader.place, 4);
      expect(runnerUp.place, 1);
      expect(
        [
          for (final standing in read.standings)
            standing.contestParticipationId,
        ],
        [
          firstRound[2].participationId,
          firstRound[1].participationId,
          firstRound[0].participationId,
          firstRound[3].participationId,
        ],
      );

      final round = await results.round(contestId, 1);
      final leaderFlight = round.flights.singleWhere(
        (f) => f.participationId == firstRound[3].participationId,
      );
      final otherFlight = round.flights.singleWhere(
        (f) => f.participationId == firstRound[0].participationId,
      );
      expect(leaderFlight.result.cumulativePenalty, 400);
      expect(otherFlight.result.cumulativePenalty, isNull);
    });

    test('the flights of a round are listed with their group', () async {
      await scoreRoundOne();
      await results.recalculate(contestId);

      final round = await results.round(contestId, 1);

      expect(round.ordinal, 1);
      expect(round.isStale, isFalse);
      expect(round.flights, hasLength(4));
      expect({for (final f in round.flights) f.group}, {1});
      expect(
        {for (final f in round.flights) f.result.rawPoints},
        {450.0, 490.0, 530.0, 540.0},
      );
    });

    test(
      'discarding an original removes it and renormalizes the group',
      () async {
        await scoreRoundOne();
        await results.recalculate(contestId);
        final discarded = firstRound.last;
        final source = (await repository.matrixAssignmentRepository.findById(
          discarded.assignmentId,
        ))!;
        await AssignmentMoveService(repository).move(
          contestId,
          source.id,
          id: core.Id.create(),
          group: source.group,
          lane: source.lane,
          reason: 'Discarded by the contest director.',
          expectedScoreRevision: 1,
          actorId: actor,
          metadata: core.MutationMetadata(
            clientMutationId: 'discard-original',
            authority: core.Authority.director,
            clientTime: now,
            actorId: actor,
          ),
        );

        final standings = await results.recalculate(contestId);
        final round = await results.round(contestId, 1);
        expect(standings.isPreliminary, isTrue);
        expect(round.flights, hasLength(3));
        expect(
          round.flights.map((flight) => flight.participationId),
          isNot(contains(discarded.participationId)),
        );
        final previousRunnerUp = standings.standings.singleWhere(
          (standing) =>
              standing.contestParticipationId == firstRound[2].participationId,
        );
        expect(previousRunnerUp.overallScore, closeTo(1000, 0.05));
      },
    );

    test('a scored reflight of a finalized re-flight cannot be discarded, so '
        'the claim keeps its result', () async {
      await scoreRoundOne();
      final source = (await repository.matrixAssignmentRepository.findById(
        firstRound.last.assignmentId,
      ))!;
      final config = (await repository.contestConfigurationRevisionRepository
          .latestForContest(contestId))!;
      // A re-flight is flown in a group of its own, after the round's groups.
      final reFlightGroup =
          (await repository.matrixAssignmentRepository.listLiveForRound(
            source.scheduledRoundId,
          )).map((a) => a.group).reduce((a, b) => a > b ? a : b) +
          1;
      core.MutationMetadata metadata(String id) => core.MutationMetadata(
        clientMutationId: id,
        authority: core.Authority.director,
        clientTime: now,
        actorId: actor,
      );
      final reflight = await repository.reFlightRepository.save(
        core.ReFlight(
          id: core.Id.create(),
          contestId: contestId,
          creditedRoundId: source.creditedRoundId,
          sourceRoundId: source.scheduledRoundId,
          sourceGroup: source.group,
          type: core.ReFlightType.reflyEntireGroup,
          sequence: 1,
          status: core.ReFlightStatus.readyToFly,
          reason: 'Interference',
          scheduledRoundId: source.scheduledRoundId,
          flownGroup: reFlightGroup,
          configRevisionId: config.id,
          createdBy: actor,
          createdAt: now,
          groupFinalizedBy: actor,
          groupFinalizedAt: now,
        ),
        metadata: metadata('reflight-record'),
      );
      final flight = core.MatrixAssignment(
        id: core.Id.create(),
        contestId: contestId,
        matrixRevisionId: source.matrixRevisionId,
        contestParticipationId: source.contestParticipationId,
        scheduledRoundId: source.scheduledRoundId,
        creditedRoundId: source.creditedRoundId,
        group: reFlightGroup,
        flightSequence: 2,
        assignmentType: core.AssignmentType.reflight,
        sourceAssignmentId: source.id,
        reFlightId: reflight.id,
        actorId: actor,
        reason: 'Interference',
        createdAt: now,
      );
      await repository.matrixAssignmentRepository.append(
        flight,
        metadata: metadata('reflight-assignment'),
      );
      await repository.scorePlaceholderRepository.save(
        core.ScorePlaceholder(
          id: core.Id.create(),
          contestId: contestId,
          contestParticipationId: source.contestParticipationId,
          assignmentId: flight.id,
        ),
        metadata: metadata('reflight-slot'),
      );
      // The pilot claims the re-flight, so its score replaces the original.
      await repository.reFlightParticipantRepository.save(
        core.ReFlightParticipant(
          id: core.Id.create(),
          contestId: contestId,
          reFlightId: reflight.id,
          contestParticipationId: source.contestParticipationId,
          role: core.ReFlightParticipantRole.awarded,
          drawPosition: 1,
          assignmentId: flight.id,
        ),
        metadata: metadata('reflight-claim'),
      );
      await enter(MatrixSlot(flight.id, source.contestParticipationId), 500);
      await results.recalculate(contestId);
      final before = await results.round(contestId, 1);
      expect(
        before.flights
            .singleWhere(
              (f) =>
                  f.participationId == source.contestParticipationId &&
                  f.result.isSelected,
            )
            .result
            .rawPoints,
        450,
      );

      // Scoring the only flight finalized the re-flight, and a finalized
      // re-flight is immutable: the discard is refused.
      await expectLater(
        AssignmentMoveService(repository).move(
          contestId,
          flight.id,
          id: core.Id.create(),
          group: flight.group,
          reason: 'Discarded by the contest director.',
          expectedScoreRevision: 1,
          actorId: actor,
          metadata: metadata('discard-reflight'),
        ),
        throwsA(
          isA<core.ContestStateError>().having(
            (e) => e.code,
            'code',
            're_flight_closed',
          ),
        ),
      );
      await results.recalculate(contestId);
      final round = await results.round(contestId, 1);
      expect(
        round.flights
            .singleWhere(
              (f) =>
                  f.participationId == source.contestParticipationId &&
                  f.result.isSelected,
            )
            .result
            .rawPoints,
        450,
      );
    });

    test('a round with missing scores is preliminary', () async {
      await enter(firstRound[0], times[0]);
      await enter(firstRound[1], times[1]);

      final read = await results.recalculate(contestId);

      expect(read.asOfRound, 1);
      expect(read.isStale, isFalse);
      expect(read.isPreliminary, isTrue);
    });

    test('a pending-only last round does not persist standings', () async {
      await scoreRoundOne();
      final matrix = await MatrixService(repository).current(contestId);
      final roundTwo = matrix.rounds.singleWhere((r) => r.ordinal == 2);
      final assignment = matrix.assignments.firstWhere(
        (a) => a.scheduledRoundId == roundTwo.id,
      );
      final placeholder = (await repository.scorePlaceholderRepository
          .findForAssignment(assignment.id))!;
      final configuration = (await repository
          .contestConfigurationRevisionRepository
          .latestForContest(contestId))!;
      final pilot = core.Id.create();
      final attempt = core.ScoreAttempt(
        id: core.Id.create(),
        contestId: contestId,
        scorePlaceholderId: placeholder.id,
        configRevisionId: configuration.id,
        matrixRevisionId: assignment.matrixRevisionId,
        rawComponents: const {'time_flown': 540, 'launch_height': 200},
        actorId: pilot,
        authority: core.Authority.participant,
        clientMutationId: 'pending-round-two',
        baseScoreRevision: 0,
        acceptedAt: now,
      );
      await repository.scoreAttemptRepository.recordAttempt(
        attempt,
        core.ScorePlaceholder(
          id: placeholder.id,
          contestId: contestId,
          contestParticipationId: assignment.contestParticipationId,
          assignmentId: assignment.id,
          state: core.ScorePlaceholderState.submitted,
          revision: placeholder.revision,
        ),
        metadata: core.MutationMetadata(
          clientMutationId: 'record-pending-round-two',
          authority: core.Authority.participant,
          clientTime: now,
          actorId: pilot,
        ),
      );
      final contests = ContestsService(repository);
      final running = await contests.getContest(contestId);
      await contests.applyAction(
        contestId,
        core.ContestAction.complete,
        baseRevision: running.revision,
        metadata: core.MutationMetadata(
          clientMutationId: 'complete-with-pending-round-two',
          authority: core.Authority.director,
          clientTime: now,
          actorId: actor,
        ),
      );
      await results.recalculate(contestId);

      final report = await ReportDataService(repository)
          .read(contestId, include: const ReportInclude(asOfRound: 2));
      expect(report.contest.lifecycleState, core.LifecycleState.completed);
      expect(
        report.scores!.rounds.singleWhere((r) => r.ordinal == 2).scored,
        1,
      );
      expect(report.results, isNull);
      expect((await results.read(contestId)).asOfRound, 1);
    });

    test('a score entered after the calculation makes it stale', () async {
      await scoreRoundOne();
      await results.recalculate(contestId);

      now = now.add(const Duration(minutes: 5));
      await enter(firstRound[0], 595, base: 1);

      final stale = await results.read(contestId);
      expect(stale.isStale, isTrue);
      expect(stale.isPreliminary, isTrue);

      now = now.add(const Duration(minutes: 1));
      final fresh = await results.recalculate(contestId);
      expect(fresh.isStale, isFalse);
      final winner = fresh.standings.firstWhere((s) => s.place == 1);
      expect(winner.contestParticipationId, firstRound[0].participationId);
    });

    test('a backdated correction does not make the results stale', () async {
      for (var i = 1; i < firstRound.length; i++) {
        await enter(firstRound[i], times[i]);
      }
      // The first score is stamped later than its correction, as a clock
      // set back would leave it; only the current score counts.
      now = DateTime.utc(2026, 10, 17, 19);
      await enter(firstRound[0], times[0]);
      now = DateTime.utc(2026, 10, 17, 16);
      await enter(firstRound[0], 595, base: 1);
      now = DateTime.utc(2026, 10, 17, 17);
      await results.recalculate(contestId);

      expect((await results.read(contestId)).isStale, isFalse);
    });

    test('results of another calculation version read as stale', () async {
      await scoreRoundOne();
      await results.recalculate(contestId);
      final stored = await repository.participationStandingRepository
          .listForContest(contestId);
      await repository.participationStandingRepository.replaceForContest(
        contestId,
        [
          for (final standing in stored)
            core.ParticipationStanding.fromJson({
              ...standing.toJson(),
              'calculation_version': 'f5j-0',
            }),
        ],
      );

      expect((await results.read(contestId)).isStale, isTrue);
    });

    test('a round that does not exist is refused', () async {
      await expectLater(
        results.round(contestId, 9),
        throwsA(isA<ArgumentError>()),
      );
    });

    test('a contest that does not exist is refused', () async {
      await expectLater(
        results.read(core.Id.create()),
        throwsA(isA<core.EntityNotFoundError>()),
      );
    });
  });
}
