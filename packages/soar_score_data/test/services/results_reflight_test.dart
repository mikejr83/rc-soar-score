import 'package:soar_score_core/services/services.dart';
import 'package:soar_score_core/soar_score_core.dart' as core;
import 'package:soar_score_data/soar_score_data.dart';
import 'package:test/test.dart';

import '../support/backends.dart';
import '../support/drawn_contest.dart';
import '../support/fixtures.dart';
import '../support/matrix_slot.dart';

void main() => forEachBackend(_tests);

/// The re-flight rule of decision #80 through the real scoring pipeline:
/// re-flight rows, official scores in both groups, recalculation, stored
/// results (the selected flight per pilot and round) and round progress.
void _tests(Backend backend) {
  group('re-flight results', () {
    late Installation inst;
    late Repository repository;
    late ScoresService scores;
    late ResultsService results;
    late core.Id contestId;
    late List<MatrixSlot> firstRound;
    late core.Id roundId;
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
      clientMutationId: 'rf-meta-${mutations++}',
      authority: core.Authority.director,
      clientTime: now,
      actorId: actor,
    );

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
          metadata: meta(),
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
          metadata: meta(),
        );

    /// Re-flies the whole first group as group 2 (flight sequence [sequence]),
    /// awarding the pilots in [claimants]. Returns the new slots, in pilot
    /// order.
    Future<List<MatrixSlot>> reflyGroup({
      required Set<int> claimants,
      int sequence = 2,
      int group = 2,
      core.ReFlightStatus status = core.ReFlightStatus.finalized,
    }) async {
      final matrix = await MatrixService(repository).current(contestId);
      final config = (await repository.contestConfigurationRevisionRepository
          .latestForContest(contestId))!;
      final sources = [
        for (final slot in firstRound)
          matrix.assignments.firstWhere((a) => a.id == slot.assignmentId),
      ];
      final done = status == core.ReFlightStatus.finalized;
      final cancelled = status == core.ReFlightStatus.cancelled;
      final reFlight = await repository.reFlightRepository.save(
        core.ReFlight(
          id: core.Id.create(),
          contestId: contestId,
          creditedRoundId: roundId,
          sourceRoundId: roundId,
          sourceGroup: 1,
          type: core.ReFlightType.reflyEntireGroup,
          sequence: sequence - 1,
          status: status,
          reason: 'Interference',
          scheduledRoundId: roundId,
          flownGroup: group,
          configRevisionId: config.id,
          createdBy: actor,
          createdAt: now,
          groupFinalizedBy: done ? actor : null,
          groupFinalizedAt: done ? now : null,
          finalizedBy: done ? actor : null,
          finalizedAt: done ? now : null,
          cancelledBy: cancelled ? actor : null,
          cancelledAt: cancelled ? now : null,
          cancelReason: cancelled ? 'Withdrawn' : null,
        ),
        metadata: meta(),
      );
      final slots = <MatrixSlot>[];
      for (var i = 0; i < sources.length; i++) {
        final source = sources[i];
        final assignment = await repository.matrixAssignmentRepository.append(
          core.MatrixAssignment(
            id: core.Id.create(),
            contestId: contestId,
            matrixRevisionId: source.matrixRevisionId,
            contestParticipationId: source.contestParticipationId,
            scheduledRoundId: roundId,
            creditedRoundId: roundId,
            group: group,
            flightSequence: sequence,
            assignmentType: core.AssignmentType.reflight,
            sourceAssignmentId: source.id,
            reFlightId: reFlight.id,
            actorId: actor,
            reason: 'Interference',
            createdAt: now,
          ),
          metadata: meta(),
        );
        await repository.scorePlaceholderRepository.save(
          core.ScorePlaceholder(
            id: core.Id.create(),
            contestId: contestId,
            contestParticipationId: source.contestParticipationId,
            assignmentId: assignment.id,
          ),
          metadata: meta(),
        );
        await repository.reFlightParticipantRepository.save(
          core.ReFlightParticipant(
            id: core.Id.create(),
            contestId: contestId,
            reFlightId: reFlight.id,
            contestParticipationId: source.contestParticipationId,
            role: claimants.contains(i)
                ? core.ReFlightParticipantRole.awarded
                : core.ReFlightParticipantRole.groupMember,
            drawPosition: i + 1,
            assignmentId: assignment.id,
          ),
          metadata: meta(),
        );
        slots.add(MatrixSlot(assignment.id, source.contestParticipationId));
      }
      return slots;
    }

    Future<Map<(core.Id, int), core.FlightResult>> storedFlights() async {
      await results.recalculate(contestId);
      final byPlaceholder = {
        for (final p
            in await repository.scorePlaceholderRepository.listForContest(
              contestId,
            ))
          p.id: p,
      };
      final assignments = {
        for (final a in (await MatrixService(
          repository,
        ).current(contestId)).assignments)
          a.id: a,
      };
      return {
        for (final flight
            in await repository.flightResultRepository.listForRound(
              contestId,
              roundId,
            ))
          (
            flight.contestParticipationId,
            assignments[byPlaceholder[flight.scorePlaceholderId]!.assignmentId]!
                .flightSequence,
          ): flight,
      };
    }

    Future<core.RoundProgress> roundOne() async =>
        (await scores.list(contestId)).rounds
            .singleWhere((r) => r.ordinal == 1);

    test('a re-flight yields one selected score per pilot, and the claimant\'s '
        'unscored original does not hold the round open', () async {
      // Pilot 0 was awarded the re-flight and has no original score.
      for (var i = 1; i < 4; i++) {
        await enter(firstRound[i], [0, 540, 580, 590][i]);
      }
      final again = await reflyGroup(claimants: {0});
      expect((await roundOne()).isComplete, isFalse); // re-flight pending
      for (var i = 0; i < 4; i++) {
        await enter(again[i], [560, 500, 500, 500][i]);
      }

      final progress = await roundOne();
      expect(progress.isComplete, isTrue);
      expect(progress.total, 7);

      final flights = await storedFlights();
      final pilots = [for (final s in firstRound) s.participationId];
      expect(flights, hasLength(7));
      // The claimant counts the re-flight; the rest keep the better of two.
      expect(flights[(pilots[0], 2)]!.isSelected, isTrue);
      expect(flights[(pilots[1], 1)]!.isSelected, isTrue);
      expect(flights[(pilots[1], 2)]!.isSelected, isFalse);
      // Each flight is normalized in its own group: the original group's
      // winner is pilot 3, the re-flight group's is pilot 0.
      expect(flights[(pilots[3], 1)]!.groupScore, 1000);
      expect(flights[(pilots[0], 2)]!.groupScore, 1000);
      expect(flights[(pilots[3], 2)]!.groupScore, closeTo(882.4, 0.05));

      final read = await results.read(contestId);
      expect(read.isPreliminary, isFalse);
      expect(read.standings, hasLength(4));
      final byPilot = {
        for (final s in read.standings) s.contestParticipationId: s,
      };
      expect(byPilot[pilots[0]]!.overallScore, 1000);
      expect(byPilot[pilots[3]]!.overallScore, 1000);
      expect(byPilot[pilots[1]]!.overallScore, closeTo(490 / 540 * 1000, 1));
    });

    test('a pending awarded re-flight keeps the claimant\'s original out of '
        'the round score until it is scored', () async {
      for (var i = 0; i < 4; i++) {
        await enter(firstRound[i], [500, 540, 580, 590][i]);
      }
      final again = await reflyGroup(claimants: {0});
      for (var i = 1; i < 4; i++) {
        await enter(again[i], 500);
      }
      final pilots = [for (final s in firstRound) s.participationId];

      var read = await results.recalculate(contestId);
      var flights = await storedFlights();

      expect(read.isPreliminary, isTrue);
      // The original still normalizes its group, but does not count.
      expect(flights[(pilots[0], 1)]!.isSelected, isFalse);
      expect(flights[(pilots[3], 1)]!.groupScore, 1000);
      expect(
        read.standings
            .singleWhere((s) => s.contestParticipationId == pilots[0])
            .overallScore,
        0,
      );

      await enter(again[0], 400);
      read = await results.recalculate(contestId);
      flights = await storedFlights();

      expect(read.isPreliminary, isFalse);
      expect(flights[(pilots[0], 2)]!.isSelected, isTrue);
      expect(flights[(pilots[0], 1)]!.isSelected, isFalse);
      expect(
        read.standings
            .singleWhere((s) => s.contestParticipationId == pilots[0])
            .overallScore,
        closeTo(350 / 450 * 1000, 1),
      );
    });

    group('awarded and cancelled through the re-flight service', () {
      late ReFlightService service;
      setUp(() => service = ReFlightService(repository, clock: () => now));

      Future<void> award(MatrixSlot claimant) async {
        await service.reflyGroup(
          contestId,
          id: core.Id.create(),
          roundId: roundId,
          group: 1,
          awardedParticipationIds: {claimant.participationId},
          reason: 'Interference',
          actorId: actor,
          metadata: meta(),
        );
      }

      Future<List<MatrixSlot>> reflightSlots() async => [
        for (final a in (await MatrixService(
          repository,
        ).current(contestId)).assignments)
          if (a.scheduledRoundId == roundId && a.group == 2)
            MatrixSlot(a.id, a.contestParticipationId),
      ];

      Future<double> overall(core.Id pilot) async =>
          (await results.read(contestId)).standings
              .firstWhere((s) => s.contestParticipationId == pilot)
              .overallScore;

      test('an award makes calculated results stale; the original stops '
          'counting until the re-flight is scored', () async {
        for (var i = 0; i < 4; i++) {
          await enter(firstRound[i], [500, 540, 580, 590][i]);
        }
        await results.recalculate(contestId);
        final pilot = firstRound[0].participationId;
        expect(await overall(pilot), greaterThan(0));

        now = now.add(const Duration(minutes: 5));
        await award(firstRound[0]);

        // Before any new score: the result says it is out of date.
        expect((await results.read(contestId)).isStale, isTrue);
        await results.recalculate(contestId);
        var flights = await storedFlights();
        expect((await results.read(contestId)).isStale, isFalse);
        expect(flights[(pilot, 1)]!.isSelected, isFalse);
        expect(await overall(pilot), 0);

        // Score the re-flight group: selection and standing move to it.
        now = now.add(const Duration(minutes: 5));
        final again = await reflightSlots();
        expect(again, hasLength(4));
        for (final slot in again) {
          await enter(slot, slot.participationId == pilot ? 400 : 500);
        }
        await results.recalculate(contestId);
        flights = await storedFlights();
        expect(flights[(pilot, 2)]!.isSelected, isTrue);
        expect(flights[(pilot, 1)]!.isSelected, isFalse);
        expect(await overall(pilot), closeTo(350 / 450 * 1000, 1));
      });

      test('cancelling the award makes results stale and the original '
          'counts again', () async {
        for (var i = 0; i < 4; i++) {
          await enter(firstRound[i], [500, 540, 580, 590][i]);
        }
        final pilot = firstRound[0].participationId;
        now = now.add(const Duration(minutes: 5));
        final reFlightId = core.Id.create();
        await service.reflyGroup(
          contestId,
          id: reFlightId,
          roundId: roundId,
          group: 1,
          awardedParticipationIds: {pilot},
          reason: 'Interference',
          actorId: actor,
          metadata: meta(),
        );
        now = now.add(const Duration(minutes: 5));
        await results.recalculate(contestId);
        expect((await storedFlights())[(pilot, 1)]!.isSelected, isFalse);

        now = now.add(const Duration(minutes: 5));
        await service.cancel(
          contestId,
          reFlightId,
          reason: 'Withdrawn',
          actorId: actor,
          metadata: meta(),
        );

        expect((await results.read(contestId)).isStale, isTrue);
        await results.recalculate(contestId);
        expect((await storedFlights())[(pilot, 1)]!.isSelected, isTrue);
        expect(await overall(pilot), greaterThan(0));
      });
    });

    test('a claimant takes the re-flight even when it is worse', () async {
      for (var i = 0; i < 4; i++) {
        await enter(firstRound[i], [590, 540, 580, 500][i]);
      }
      final again = await reflyGroup(claimants: {0});
      for (var i = 0; i < 4; i++) {
        await enter(again[i], [300, 500, 500, 500][i]);
      }

      final flights = await storedFlights();
      final pilot = firstRound[0].participationId;
      expect(flights[(pilot, 2)]!.isSelected, isTrue);
      expect(flights[(pilot, 1)]!.isSelected, isFalse);
      final standing = (await results.read(contestId)).standings
          .firstWhere((s) => s.contestParticipationId == pilot);
      expect(standing.overallScore, closeTo(250 / 450 * 1000, 1));
    });

    test('a review of the original after a re-flight changes the outcome '
        'for a pilot who did not claim', () async {
      for (var i = 0; i < 4; i++) {
        await enter(firstRound[i], [500, 540, 580, 590][i]);
      }
      final again = await reflyGroup(claimants: {0});
      for (var i = 0; i < 4; i++) {
        await enter(again[i], [560, 500, 500, 500][i]);
      }
      final pilot = firstRound[1].participationId;
      final before = await results.recalculate(contestId);
      final scoreBefore = before.standings
          .firstWhere((s) => s.contestParticipationId == pilot)
          .overallScore;

      now = now.add(const Duration(minutes: 5));
      await enter(firstRound[1], 585, base: 1);
      expect((await results.read(contestId)).isStale, isTrue);
      final after = await results.recalculate(contestId);

      final scoreAfter = after.standings
          .firstWhere((s) => s.contestParticipationId == pilot)
          .overallScore;
      expect(scoreAfter, greaterThan(scoreBefore));
    });

    test('a re-flight of a re-flight counts the latest claim', () async {
      for (var i = 0; i < 4; i++) {
        await enter(firstRound[i], [500, 540, 580, 590][i]);
      }
      final second = await reflyGroup(claimants: {0});
      for (var i = 0; i < 4; i++) {
        await enter(second[i], [560, 500, 500, 500][i]);
      }
      final third = await reflyGroup(claimants: {0}, sequence: 3, group: 3);
      for (var i = 0; i < 4; i++) {
        await enter(third[i], [400, 500, 500, 500][i]);
      }

      final flights = await storedFlights();
      final pilot = firstRound[0].participationId;
      expect(flights, hasLength(12));
      expect(flights[(pilot, 3)]!.isSelected, isTrue);
      expect(flights[(pilot, 2)]!.isSelected, isFalse);
      expect(flights[(pilot, 1)]!.isSelected, isFalse);
      expect(
        flights.values.where((f) => f.isSelected),
        hasLength(4),
        reason: 'one selected flight per pilot and round',
      );
    });

    test('a cancelled re-flight is ignored', () async {
      for (var i = 0; i < 4; i++) {
        await enter(firstRound[i], [500, 540, 580, 590][i]);
      }
      final again = await reflyGroup(
        claimants: {0},
        status: core.ReFlightStatus.cancelled,
      );
      // Its flights hold no score and must not hold the round open.
      expect(again, hasLength(4));

      final flights = await storedFlights();

      expect(flights, hasLength(4));
      expect(flights.values.every((f) => f.isSelected), isTrue);
      expect((await results.read(contestId)).isPreliminary, isFalse);
    });

    test('a penalty on a superseded flight counts in the standings and '
        'stays on its flight', () async {
      // Pilot 1 is the claimant, so pilot 0 keeps the better of its two
      // flights (the original, 450 of 540 raw, 833.3).
      for (var i = 0; i < 4; i++) {
        await enter(firstRound[i], [500, 540, 580, 590][i]);
      }
      final again = await reflyGroup(claimants: {1});
      await enterPenalty(again[0], 400, 400);
      await enter(again[1], 590);
      await enter(again[2], 500);
      await enter(again[3], 500);

      final flights = await storedFlights();
      final pilots = [for (final s in firstRound) s.participationId];
      // The penalty stays on the unselected re-flight.
      expect(flights[(pilots[0], 1)]!.isSelected, isTrue);
      expect(flights[(pilots[0], 1)]!.cumulativePenalty, isNull);
      expect(flights[(pilots[0], 2)]!.isSelected, isFalse);
      expect(flights[(pilots[0], 2)]!.cumulativePenalty, 400);

      final read = await results.read(contestId);
      final byPilot = {
        for (final s in read.standings) s.contestParticipationId: s,
      };
      // The unselected flight's penalty still counts for the round.
      expect(byPilot[pilots[0]]!.penaltyTotal, 400);
      expect(
        byPilot[pilots[0]]!.overallScore,
        closeTo(450 / 540 * 1000 - 400, 1),
      );
      expect(byPilot[pilots[1]]!.penaltyTotal, 0);
      expect(byPilot[pilots[2]]!.penaltyTotal, 0);
      expect(byPilot[pilots[3]]!.penaltyTotal, 0);
    });
  });
}
