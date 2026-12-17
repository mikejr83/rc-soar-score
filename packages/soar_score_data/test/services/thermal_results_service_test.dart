import 'package:soar_score_core/services/services.dart';
import 'package:soar_score_core/soar_score_core.dart' as core;
import 'package:soar_score_data/soar_score_data.dart';
import 'package:test/test.dart';

import '../support/backends.dart';
import '../support/drawn_contest.dart';
import '../support/fixtures.dart';
import '../support/matrix_slot.dart';

/// The results services against the real repositories for a Thermal Duration
/// contest (600 s target, Normalized group scoring, whole points): what they
/// store, what they read back, and when they call the stored results stale.
void _tests(Backend backend) {
  group('Thermal ResultsService', () {
    late Installation inst;
    late Repository repository;
    late ScoresService scores;
    late ResultsService results;
    late PreliminaryResultsService preliminary;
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
      preliminary = PreliminaryResultsService(repository);
      contestId = await drawnContest(
        repository,
        actor,
        disciplineProfileId: core.SystemDisciplineProfiles.thermalId,
        disciplineOptions: const {},
        name: 'Thermal Open',
      );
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
    Future<void> enter(
      MatrixSlot slot,
      Map<String, Object?> components, {
      int base = 0,
    }) =>
        scores.enterOfficialScore(
          contestId,
          slot.assignmentId,
          clientMutationId: 'entry-${mutations++}',
          baseScoreRevision: base,
          components: components,
          reason: base == 0 ? null : 'Timer misread',
          actorId: actor,
          metadata: core.MutationMetadata(
            clientMutationId: 'meta-${mutations++}',
            authority: core.Authority.director,
            clientTime: now,
            actorId: actor,
          ),
        );

    Future<void> enterTime(MatrixSlot slot, int seconds, {int base = 0}) =>
        enter(
          slot,
          {
            'time_flown': seconds,
            'landing': 'points_50',
          },
          base: base,
        );

    // Raw scores are time + 50 (landing), normalized to the leader's raw.
    const times = [500, 540, 580, 590];
    const raw = [550.0, 590.0, 630.0, 640.0];

    Future<void> scoreRoundOne() async {
      for (var i = 0; i < firstRound.length; i++) {
        await enterTime(firstRound[i], times[i]);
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
      final byPilot = {
        for (final standing in read.standings)
          standing.contestParticipationId: standing,
      };
      // Normalized to the leader's raw 640, rounded to whole points.
      expect(
        [for (final s in read.standings) s.overallScore],
        [1000, 984, 922, 859],
      );
      for (var i = 0; i < 4; i++) {
        final standing = byPilot[firstRound[i].participationId]!;
        expect(standing.place, 4 - i, reason: 'pilot $i');
        expect(
          standing.overallScore,
          closeTo(raw[i] / 640 * 1000, 1),
          reason: 'pilot $i',
        );
        expect(standing.calculationVersion, 'thermal-1');
      }
      expect([for (final s in read.standings) s.place], [1, 2, 3, 4]);
    });

    test('a flight penalty is counted in the standings and stored on the '
        'flight', () async {
      // The leader (raw 640, group 1000) takes a penalty large enough to
      // drop them below the runner-up.
      await enterTime(firstRound[0], times[0]);
      await enterTime(firstRound[1], times[1]);
      await enterTime(firstRound[2], times[2]);
      await enter(
        firstRound[3],
        {
          'time_flown': times[3],
          'landing': 'points_50',
          'cumulative_penalty': 400,
        },
      );

      final read = await results.recalculate(contestId);
      final byPilot = {
        for (final standing in read.standings)
          standing.contestParticipationId: standing,
      };
      final leader = byPilot[firstRound[3].participationId]!;
      final runnerUp = byPilot[firstRound[2].participationId]!;
      expect(leader.penaltyTotal, 400);
      expect(runnerUp.penaltyTotal, 0);
      // The penalty drops the leader to last.
      expect(leader.place, 4);
      expect(runnerUp.place, 1);

      final round = await results.round(contestId, 1);
      final leaderFlight = round.flights.singleWhere(
        (f) => f.participationId == firstRound[3].participationId,
      );
      expect(leaderFlight.result.cumulativePenalty, 400);
    });

    test('the flights of a round are listed with their group', () async {
      await scoreRoundOne();
      await results.recalculate(contestId);

      final round = await results.round(contestId, 1);

      expect(round.ordinal, 1);
      expect(round.isStale, isFalse);
      expect(round.flights, hasLength(4));
      expect({for (final f in round.flights) f.group}, {1});
      expect({for (final f in round.flights) f.result.rawPoints}, raw.toSet());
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
              standing.contestParticipationId ==
              firstRound[2].participationId,
        );
        expect(previousRunnerUp.overallScore, closeTo(1000, 0.05));
      },
    );

    test('a round with missing scores is preliminary', () async {
      await enterTime(firstRound[0], times[0]);
      await enterTime(firstRound[1], times[1]);

      final read = await results.recalculate(contestId);

      expect(read.asOfRound, 1);
      expect(read.isStale, isFalse);
      expect(read.isPreliminary, isTrue);
    });

    test('a score entered after the calculation makes it stale', () async {
      await scoreRoundOne();
      await results.recalculate(contestId);

      now = now.add(const Duration(minutes: 5));
      await enterTime(firstRound[0], 595, base: 1);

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
        await enterTime(firstRound[i], times[i]);
      }
      // The first score is stamped later than its correction, as a clock
      // set back would leave it; only the current score counts.
      now = DateTime.utc(2026, 10, 17, 19);
      await enterTime(firstRound[0], times[0]);
      now = DateTime.utc(2026, 10, 17, 16);
      await enterTime(firstRound[0], 595, base: 1);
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
              'calculation_version': 'thermal-0',
            }),
        ],
      );

      expect((await results.read(contestId)).isStale, isTrue);
    });

    test('a preliminary calculation reads the round and stores nothing',
        () async {
      await scoreRoundOne();

      final calculation = await preliminary.calculate(contestId);

      expect(calculation.input.scored, hasLength(4));
      expect(calculation.recalculation, isNotNull);
      expect(calculation.latestRound, 1);
      // Nothing is persisted: the director's results are still empty.
      expect((await results.read(contestId)).standings, isEmpty);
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
      await expectLater(
        preliminary.calculate(core.Id.create()),
        throwsA(isA<core.EntityNotFoundError>()),
      );
    });

    group('score entry validation', () {
      Future<void> expectEntryRejected(
        MatrixSlot slot,
        Map<String, Object?> components,
      ) =>
          expectLater(
            enter(slot, components),
            throwsA(isA<core.ScoringValidationError>()),
          );

      test('a time more than a minute past the target needs the flag',
          () async {
        await expectEntryRejected(firstRound[0], {'time_flown': 665});
        await enter(firstRound[0], {
          'time_flown': 665,
          'overflight_gt_one_min': true,
        });
        await results.recalculate(contestId);
        // The forced zero is stored with its reason.
        final round = await results.round(contestId, 1);
        final flight = round.flights.singleWhere(
          (f) => f.participationId == firstRound[0].participationId,
        );
        expect(flight.result.outcome, core.FlightOutcome.zero);
        expect(flight.result.rawPoints, 0);
      });

      test('the flag is refused at and under the limit', () async {
        for (final time in const [600, 659, 660]) {
          await expectEntryRejected(
            firstRound[0],
            {'time_flown': time, 'overflight_gt_one_min': true},
          );
        }
      });

      test('out of bounds and the over-flight flag are exclusive', () async {
        await expectEntryRejected(firstRound[0], {
          'time_flown': 700,
          'out_of_bounds': true,
          'overflight_gt_one_min': true,
        });
      });

      test('out of bounds zeroes the flight', () async {
        await enter(firstRound[0], {'out_of_bounds': true});
        await enterTime(firstRound[1], times[1]);
        await enterTime(firstRound[2], times[2]);
        await enterTime(firstRound[3], times[3]);
        final read = await results.recalculate(contestId);
        final byPilot = {
          for (final standing in read.standings)
            standing.contestParticipationId: standing,
        };
        // The zeroed flight scores nothing in the group; the rest are
        // normalized to the leader's raw 640.
        expect(byPilot[firstRound[0].participationId]!.overallScore, 0);
        expect(byPilot[firstRound[3].participationId]!.place, 1);
      });

      test('a motor restart has no place in a thermal score', () async {
        await expectEntryRejected(firstRound[0], {
          'time_flown': 500,
          'motor_restart': true,
        });
      });

      test('a fractional second is rejected at the default precision',
          () async {
        await expectEntryRejected(firstRound[0], {'time_flown': 500.5});
      });
    });

    group('landing table', () {
      /// Stores an official score for the first open flight, bypassing the
      /// service that would refuse an unknown landing entry.
      Future<void> store(Map<String, Object?> components) async {
        final stores = inst.stores;
        final revision = (await repository.contestConfigurationRevisionRepository
            .latestForContest(contestId))!;
        final matrix = (await repository.matrixRevisionRepository
            .latestForContest(contestId))!;
        final placeholder = (await repository.scorePlaceholderRepository
            .listForContest(contestId)).first;
        final attempt = core.ScoreAttempt(
          id: core.Id.create(),
          contestId: contestId,
          scorePlaceholderId: placeholder.id,
          configRevisionId: revision.id,
          matrixRevisionId: matrix.id,
          rawComponents: components,
          actorId: actor,
          authority: core.Authority.director,
          clientMutationId: 'seed-${components.hashCode}',
          baseScoreRevision: 0,
          acceptedAt: DateTime.utc(2026, 10, 17, 15),
        );
        final official = core.OfficialScore(
          id: core.Id.create(),
          contestId: contestId,
          scorePlaceholderId: placeholder.id,
          scoreAttemptId: attempt.id,
          scoreRevision: 1,
          components: components,
          setAt: DateTime.utc(2026, 10, 17, 15),
          setBy: actor,
          reason: 'Seeded',
        );
        await stores
            .of('ScoreAttempt')
            .upsertJson(stores.of('ScoreAttempt').encode(attempt));
        await stores
            .of('OfficialScore')
            .upsertJson(stores.of('OfficialScore').encode(official));
        await stores
            .of('ScorePlaceholder')
            .upsertJson(
              stores
                  .of('ScorePlaceholder')
                  .encode(
                    core.ScorePlaceholder(
                      id: placeholder.id,
                      contestId: contestId,
                      contestParticipationId:
                          placeholder.contestParticipationId,
                      assignmentId: placeholder.assignmentId,
                      state: core.ScorePlaceholderState.official,
                      scoreRevision: 1,
                      revision: placeholder.revision + 1,
                    ),
                  ),
            );
      }

      test('a landing entry the table lacks refuses the calculation',
          () async {
        await store({
          'time_flown': 500,
          'landing': 'not_a_real_entry',
        });

        await expectLater(
          preliminary.calculate(contestId),
          throwsA(isA<core.ScoringValidationError>()),
        );
        await expectLater(
          results.recalculate(contestId),
          throwsA(isA<core.ScoringValidationError>()),
        );
      });

      test('a known landing entry scores', () async {
        await store({
          'time_flown': 500,
          'landing': 'points_50',
        });
        final calculation = await preliminary.calculate(contestId);
        expect(calculation.input.scored, hasLength(1));
        expect(calculation.recalculation, isNotNull);
      });
    });
  });
}

void main() => forEachBackend(_tests);
