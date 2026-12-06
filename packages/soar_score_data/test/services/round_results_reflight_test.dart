import 'package:soar_score_core/services/services.dart';
import 'package:soar_score_core/soar_score_core.dart' as core;
import 'package:soar_score_data/soar_score_data.dart';
import 'package:test/test.dart';

import '../support/backends.dart';
import '../support/drawn_contest.dart';
import '../support/fixtures.dart';
import '../support/matrix_slot.dart';

void main() => forEachBackend(_tests);

/// What a director's round results say about a re-flight: which flight is the
/// claimant's (`†`), which pilots improved because the re-flight counted
/// (`‡`), the flights a claim re-flies, and the pending and cancelled
/// re-flights the detail view lists.
void _tests(Backend backend) {
  group('round results with a re-flight', () {
    late Installation inst;
    late Repository repository;
    late ScoresService scores;
    late ResultsService results;
    late ReFlightService service;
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
      service = ReFlightService(repository, clock: () => now);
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
      clientMutationId: 'rr-meta-${mutations++}',
      authority: core.Authority.director,
      clientTime: now,
      actorId: actor,
    );

    Future<void> enter(MatrixSlot slot, int seconds) =>
        scores.enterOfficialScore(
          contestId,
          slot.assignmentId,
          clientMutationId: 'entry-${mutations++}',
          baseScoreRevision: 0,
          components: {
            'time_flown': seconds,
            'launch_height': 200,
            'landing': 'points_50',
          },
          actorId: actor,
          metadata: meta(),
        );

    Future<core.Id> reflyGroup(Set<core.Id> claimants) async {
      final id = core.Id.create();
      await service.reflyGroup(
        contestId,
        id: id,
        roundId: roundId,
        group: 1,
        awardedParticipationIds: claimants,
        reason: 'Interference',
        actorId: actor,
        metadata: meta(),
      );
      return id;
    }

    Future<List<MatrixSlot>> reFlightSlots() async => [
      for (final a in (await MatrixService(
        repository,
      ).current(contestId)).assignments)
        if (a.scheduledRoundId == roundId && a.group == 2)
          MatrixSlot(a.id, a.contestParticipationId),
    ];

    Future<RoundResults> roundOne() async {
      await results.recalculate(contestId);
      return results.round(contestId, 1);
    }

    RoundFlightResult flightOf(
      RoundResults round,
      core.Id pilot, {
      required bool reFlight,
    }) => round.flights.singleWhere(
      (f) => f.participationId == pilot && f.isReFlight == reFlight,
    );

    test(
      'marks the claimant, the improved non-claimant and the rest',
      () async {
        // Original group: pilot 0 flew badly, 1 and 3 modestly, 2 was best.
        final times = [300, 500, 590, 520];
        for (var i = 0; i < 4; i++) {
          await enter(firstRound[i], times[i]);
        }
        final pilots = [for (final s in firstRound) s.participationId];
        await reflyGroup({pilots[0]});
        final again = await reFlightSlots();
        expect(again, hasLength(4));
        // Re-flight: pilot 0 (claimant) 560, pilot 1 improves, 2 and 3 do not.
        final second = {
          pilots[0]: 560,
          pilots[1]: 590,
          pilots[2]: 400,
          pilots[3]: 300,
        };
        for (final slot in again) {
          await enter(slot, second[slot.participationId]!);
        }

        final round = await roundOne();

        final claimant = flightOf(round, pilots[0], reFlight: true);
        expect(claimant.claimed, isTrue);
        expect(claimant.result.isSelected, isTrue);
        expect(claimant.mark, RoundScoreMark.claimant);
        expect(claimant.group, 2);
        expect(claimant.flightSequence, 2);
        // Their original does not count and carries no mark.
        expect(
          flightOf(round, pilots[0], reFlight: false).mark,
          RoundScoreMark.none,
        );

        final improved = flightOf(round, pilots[1], reFlight: true);
        expect(improved.claimed, isFalse);
        expect(improved.mark, RoundScoreMark.improved);

        // The original was higher: it counts, with no mark either way.
        for (final pilot in [pilots[2], pilots[3]]) {
          expect(
            flightOf(round, pilot, reFlight: false).result.isSelected,
            isTrue,
          );
          expect(
            flightOf(round, pilot, reFlight: false).mark,
            RoundScoreMark.none,
          );
          expect(
            flightOf(round, pilot, reFlight: true).mark,
            RoundScoreMark.none,
          );
        }

        // The re-flight, its claimant and the flight the claim re-flies.
        expect(round.reFlights, hasLength(1));
        final reFlight = round.reFlights.single;
        expect(reFlight.type, core.ReFlightType.reflyEntireGroup);
        expect(reFlight.isCancelled, isFalse);
        expect(reFlight.sourceGroup, 1);
        expect(reFlight.flownGroup, 2);
        expect(reFlight.claimants, [pilots[0]]);
        expect(reFlight.claimedSources, [firstRound[0].assignmentId]);

        // It survives the wire.
        expect(RoundResults.fromJson(round.toJson()), round);
      },
    );

    test('an original flight alone has no re-flight facts', () async {
      for (var i = 0; i < 4; i++) {
        await enter(firstRound[i], 500 + i * 10);
      }
      final round = await roundOne();
      expect(round.reFlights, isEmpty);
      expect(
        round.flights.every(
          (f) => !f.isReFlight && !f.claimed && f.mark == RoundScoreMark.none,
        ),
        isTrue,
      );
    });

    test('a cancelled re-flight is listed but its flights are not', () async {
      for (var i = 0; i < 4; i++) {
        await enter(firstRound[i], 500 + i * 10);
      }
      final pilots = [for (final s in firstRound) s.participationId];
      final id = await reflyGroup({pilots[0]});
      now = now.add(const Duration(minutes: 5));
      await service.cancel(
        contestId,
        id,
        reason: 'Withdrawn',
        actorId: actor,
        metadata: meta(),
      );

      final round = await roundOne();

      expect(round.flights, hasLength(4));
      expect(round.flights.every((f) => !f.isReFlight), isTrue);
      final cancelled = round.reFlights.single;
      expect(cancelled.id, id);
      expect(cancelled.isCancelled, isTrue);
      expect(cancelled.isPending, isFalse);
      // The claim is gone with the re-flight: no original reads "granted".
      expect(cancelled.claimedSources, isEmpty);
    });

    test('a re-flight being arranged is pending', () async {
      for (var i = 0; i < 4; i++) {
        await enter(firstRound[i], 500 + i * 10);
      }
      final pilots = [for (final s in firstRound) s.participationId];
      await ReFlightService(repository, clock: () => now).proposeRandomDraw(
        contestId,
        id: core.Id.create(),
        roundId: roundId,
        group: 1,
        awardedParticipationIds: {pilots[0]},
        reason: 'Interference',
        seed: 7,
        actorId: actor,
        metadata: meta(),
      );

      final round = await roundOne();

      final draw = round.reFlights.single;
      expect(draw.type, core.ReFlightType.randomDraw);
      expect(draw.isPending, isTrue);
      expect(draw.claimants, [pilots[0]]);
    });
  });
}
