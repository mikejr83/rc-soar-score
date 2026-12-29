import 'package:soar_score_core/services/services.dart';
import 'package:soar_score_core/soar_score_core.dart' as core;
import 'package:soar_score_data/soar_score_data.dart';
import 'package:test/test.dart';

import '../support/backends.dart';
import '../support/drawn_contest.dart';
import '../support/fixtures.dart';

void main() => forEachBackend(_tests);

/// Score entry and results of an F3K contest against the real repositories and
/// the shipped profile.
void _tests(Backend backend) {
  group('F3K scores', () {
    late Installation inst;
    late Repository repository;
    late core.Id contestId;
    late Map<int, List<core.Id>> slots;
    final actor = core.Id.create();

    setUp(() async {
      inst = await Installation.open(backend);
      await SystemDataSeeder(inst.db).seed();
      repository = Repository(inst.db);
      contestId = await drawnContest(
        repository,
        actor,
        disciplineProfileId: core.SystemDisciplineProfiles.f3kId,
        disciplineOptions: const {},
        coreOptions: const {
          'round_tasks': [
            {'round': 1, 'task': 'G'},
          ],
        },
      );
      final matrix = await MatrixService(repository).current(contestId);
      slots = {
        for (final round in matrix.rounds)
          round.ordinal: [
            for (final assignment in matrix.assignments)
              if (assignment.scheduledRoundId == round.id) assignment.id,
          ],
      };
    });

    tearDown(() => inst.close());

    var mutations = 0;
    Future<ScoreEntryResult> enter(
      core.Id assignmentId,
      Map<String, Object?> components,
    ) {
      final id = 'f3k-${mutations++}';
      return ScoresService(repository).enterOfficialScore(
        contestId,
        assignmentId,
        clientMutationId: id,
        baseScoreRevision: 0,
        components: components,
        actorId: actor,
        metadata: core.MutationMetadata(
          clientMutationId: id,
          authority: core.Authority.director,
          clientTime: DateTime.utc(2026, 10, 8),
          actorId: actor,
        ),
      );
    }

    test('scores a round with a task and ranks it', () async {
      const times = [120.0, 90.0, 60.0, 30.0];
      for (var i = 0; i < times.length; i++) {
        final result = await enter(slots[1]![i], {'attempt_1_time': times[i]});
        expect(result.calculated.rawScore, times[i]);
        expect(result.calculated.attempts, hasLength(1));
      }

      final results = await ResultsService(repository).recalculate(contestId);

      expect(
        [for (final standing in results.standings) standing.overallScore],
        [1000.0, 750.0, 500.0, 250.0],
      );
    });

    test('refuses a score for a round without a task', () async {
      await expectLater(
        enter(slots[2]!.first, {'attempt_1_time': 60}),
        throwsA(
          isA<core.ContestStateError>().having(
            (e) => e.code,
            'code',
            'round_has_no_task',
          ),
        ),
      );
    });
  });
}
