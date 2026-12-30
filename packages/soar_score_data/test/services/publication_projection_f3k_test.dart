import 'package:soar_score_core/services/services.dart';
import 'package:soar_score_core/soar_score_core.dart' as core;
import 'package:soar_score_data/soar_score_data.dart';
import 'package:test/test.dart';

import '../support/backends.dart';
import '../support/drawn_contest.dart';
import '../support/fixtures.dart';

void main() => forPostgresOnly(_tests);

/// The task and attempts an F3K publication carries (#1283).
void _tests(Backend backend) {
  group('PublicationProjectionBuilder for F3K', () {
    late Installation inst;
    late Repository repository;
    late core.Id contestId;
    late core.Id roundId;
    late List<core.MatrixAssignment> first;
    final actor = core.Id.create();
    final publicationId = core.Id.create();
    final now = DateTime.utc(2026, 10, 17, 15);
    var mutations = 0;

    core.MutationMetadata meta() => core.MutationMetadata(
      clientMutationId: 'f3kp-${mutations++}',
      authority: core.Authority.director,
      clientTime: now,
      actorId: actor,
    );

    setUp(() async {
      inst = await Installation.open(backend, profile: DatabaseProfile.server);
      await SystemDataSeeder(inst.db).seed();
      repository = Repository(inst.db);
      // Round 1 is Task H; round 2 has no task.
      contestId = await drawnContest(
        repository,
        actor,
        disciplineProfileId: core.SystemDisciplineProfiles.f3kId,
        disciplineOptions: const {},
        coreOptions: const {
          'round_tasks': [
            {'round': 1, 'task': 'H'},
          ],
        },
      );
      await repository.publicationIdentityRepository.save(
        core.PublicationIdentity(
          id: publicationId,
          contestId: contestId,
          verificationEmail: 'director@example.com',
        ),
      );
      final matrix = await MatrixService(repository).current(contestId);
      roundId = matrix.rounds.firstWhere((round) => round.ordinal == 1).id;
      first = [
        for (final a in matrix.assignments)
          if (a.scheduledRoundId == roundId) a,
      ];
    });

    tearDown(() => inst.close());

    Future<void> enter(
      core.MatrixAssignment a,
      Map<String, Object?> components,
    ) => ScoresService(repository, clock: () => now).enterOfficialScore(
      contestId,
      a.id,
      clientMutationId: 'entry-${mutations++}',
      baseScoreRevision: 0,
      components: components,
      actorId: actor,
      metadata: meta(),
    );

    Future<void> scoreRoundOne() async {
      // Flown 50, 250, 100: longest first they take the maximums 240, 180
      // and 120, so only the 250 is capped.
      await enter(first[0], {
        'attempt_1_time': 50,
        'attempt_2_time': 250,
        'attempt_3_time': 100,
      });
      await enter(first[1], {'attempt_1_time': 120.5, 'attempt_2_time': 0});
      await enter(first[2], {'attempt_1_time': 90});
      await enter(first[3], const {});
    }

    Future<(core.PublicationProjection, Map<core.Id, String>)> publish() async {
      final results = ResultsService(repository, clock: () => now);
      await results.recalculate(contestId);
      var keys = 0;
      final built =
          await PublicationProjectionBuilder(
            repository,
            results: results,
            clock: () => now,
            newPilotKey: () => 'p${keys++}',
          ).build(
            contestId: contestId,
            publicationId: publicationId,
            projectionRevision: 1,
            clientMutationId: 'm-${mutations++}',
            publishedBy: actor,
          );
      return (
        built.projection,
        {
          for (final row in built.participants)
            row.sourceParticipationId!: row.pilotKey,
        },
      );
    }

    Map<String, Object?> roundOf(core.PublicationProjection p, int ordinal) =>
        (p.matrixInfo!['rounds']! as List<Object?>)
            .cast<Map<String, Object?>>()
            .singleWhere((round) => round['round'] == ordinal);

    List<(num?, num?)> attemptsOf(Object? entry) => [
      for (final attempt
          in ((entry! as Map<String, Object?>)['attempts']! as List<Object?>)
              .cast<Map<String, Object?>>())
        (attempt['entered'] as num?, attempt['counted'] as num?),
    ];

    test('publishes the task of a round that has one', () async {
      await scoreRoundOne();

      final (p, _) = await publish();

      expect(roundOf(p, 1)['task'], {
        'code': 'H',
        'name': 'H: One, two, three, four',
        'working_time_seconds': 600,
        'attempt_count': 4,
        'letter': 'H',
        'variant': null,
        'attempt_max_seconds': [240, 180, 120, 60],
        'launches': null,
      });
      expect(roundOf(p, 2).containsKey('task'), isFalse);
    });

    test('publishes what was entered and what counts of every attempt, '
        'keeping a zero apart from an attempt not flown', () async {
      await scoreRoundOne();

      final (p, keys) = await publish();

      final entries = {
        for (final entry in p.scores!.cast<Map<String, Object?>>())
          entry['pilot_key']! as String: entry,
      };
      Object? of(int i) => entries[keys[first[i].contestParticipationId]];
      expect(attemptsOf(of(0)), [
        (50, 50),
        (250, 240),
        (100, 100),
        (null, null),
      ]);
      expect(attemptsOf(of(1)), [
        (120.5, 120.5),
        (0, 0),
        (null, null),
        (null, null),
      ]);
      expect(attemptsOf(of(3)), List.filled(4, (null, null)));
      expect((of(0)! as Map)['attempts'], [
        for (var i = 1; i <= 4; i++) containsPair('number', i),
      ]);
    });

    test('a granted flight publishes no attempts and the re-flight uses the '
        'task of its round', () async {
      await scoreRoundOne();
      final claimant = first[0];
      await ReFlightService(repository, clock: () => now).reflyGroup(
        contestId,
        id: core.Id.create(),
        roundId: roundId,
        group: claimant.group,
        awardedParticipationIds: {claimant.contestParticipationId},
        reason: 'Interference',
        actorId: actor,
        metadata: meta(),
      );
      final again = (await MatrixService(repository).current(contestId))
          .assignments
          .singleWhere(
            (a) =>
                a.scheduledRoundId == roundId &&
                a.flightSequence == 2 &&
                a.contestParticipationId == claimant.contestParticipationId,
          );
      await enter(again, {'attempt_1_time': 200});

      final (p, keys) = await publish();

      final flights = [
        for (final entry in p.scores!.cast<Map<String, Object?>>())
          if (entry['pilot_key'] == keys[claimant.contestParticipationId])
            entry,
      ];
      final granted = flights.singleWhere((e) => e['granted'] == true);
      final flown = flights.singleWhere((e) => e['flight_sequence'] == 2);
      expect(granted['attempts'], isEmpty);
      expect(attemptsOf(flown).first, (200, 200));
      expect(attemptsOf(flown), hasLength(4));
    });
  });
}
