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
    core.MutationMetadata meta() => core.MutationMetadata(
      clientMutationId: 'f3k-request-${mutations++}',
      authority: core.Authority.director,
      clientTime: DateTime.utc(2026, 10, 8),
      actorId: actor,
    );

    Future<ScoreEntryResult> enter(
      core.Id assignmentId,
      Map<String, Object?> components, {
      String? taskCode,
      String? mutation,
    }) {
      final id = mutation ?? 'f3k-${mutations++}';
      return ScoresService(repository).enterOfficialScore(
        contestId,
        assignmentId,
        clientMutationId: id,
        baseScoreRevision: 0,
        components: components,
        taskCode: taskCode,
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

    /// Makes [task] the task of round 1, as the director does on the Matrix
    /// page.
    Future<void> changeTask(String task) async {
      final latest = (await repository.contestConfigurationRevisionRepository
          .latestForContest(contestId))!;
      await ContestConfigurationService(repository).save(
        contestId,
        ConfigurationInput(
          baseRevisionNumber: latest.revisionNumber,
          disciplineProfileId: latest.disciplineProfileId,
          landingTableId: latest.landingTableId,
          config: core.ContestConfig(
            core: {
              ...latest.config.core,
              'round_tasks': [
                {'round': 1, 'task': task},
              ],
            },
            discipline: latest.config.discipline,
          ),
        ),
        createdBy: actor,
        metadata: meta(),
      );
    }

    Matcher changedTo(String task) => throwsA(
      isA<core.TaskChangedError>()
          .having((e) => e.code, 'code', 'task_changed')
          .having((e) => e.currentTaskCode, 'current task', task),
    );

    Future<int> storedRevision(core.Id slot) async =>
        (await repository.scorePlaceholderRepository.findForAssignment(slot))!
            .scoreRevision;

    test(
      'a score entered for another task is refused and not stored',
      () async {
        final slot = slots[1]!.first;
        await changeTask('I');

        await expectLater(
          enter(slot, {'attempt_1_time': 60.0}, taskCode: 'G'),
          changedTo('I'),
        );
        expect(await storedRevision(slot), 0);

        final saved = await enter(slot, {
          'attempt_1_time': 60.0,
        }, taskCode: 'I');
        expect(saved.officialScore.scoreRevision, 1);
      },
    );

    test('a score that names no task counts for the current one', () async {
      await changeTask('K');

      final saved = await enter(slots[1]!.first, {'attempt_1_time': 75.5});

      expect(saved.calculated.rawScore, 60);
    });

    test('a bulk save refuses only the entry for another task', () async {
      final [first, second, third, ...] = slots[1]!;
      BulkScoreEntry entry(core.Id slot, String id, String? task) =>
          BulkScoreEntry(
            assignmentId: slot,
            clientMutationId: id,
            baseScoreRevision: 0,
            components: const {'attempt_1_time': 60.0},
            taskCode: task,
          );

      final outcomes = await ScoresService(repository).enterOfficialScores(
        contestId,
        [
          entry(first, 'bulk-a', 'G'),
          entry(second, 'bulk-b', 'H'),
          entry(third, 'bulk-c', null),
        ],
        actorId: actor,
        metadata: meta(),
      );

      expect([for (final o in outcomes) o.isSaved], [true, false, true]);
      expect(outcomes[1].statusCode, 409);
      expect(outcomes[1].code, 'task_changed');
      expect(outcomes[1].currentTaskCode, 'G');
      expect(BulkScoreOutcome.fromJson(outcomes[1].toJson()), outcomes[1]);
      expect(await storedRevision(second), 0);
      expect(await storedRevision(third), 1);
    });

    test('a saved request is replayed after its round changed task', () async {
      final slot = slots[1]!.first;
      const times = {'attempt_1_time': 100.0, 'attempt_2_time': 90.0};
      await enter(slot, times, taskCode: 'G', mutation: 'kept');
      // The same request again, while the task is the same.
      final again = await enter(slot, times, taskCode: 'G', mutation: 'kept');
      expect(again.officialScore.scoreRevision, 1);

      // A discard releases the round; its next task takes one attempt only.
      final matrix = await MatrixService(repository).current(contestId);
      final source = matrix.assignments.firstWhere((a) => a.id == slot);
      await AssignmentMoveService(repository).move(
        contestId,
        slot,
        id: core.Id.create(),
        group: source.group,
        lane: source.lane,
        reason: discardScoreReason,
        actorId: actor,
        metadata: meta(),
      );
      await changeTask('A7');

      final replay = await enter(slot, times, taskCode: 'G', mutation: 'kept');

      expect(replay.officialScore.id, again.officialScore.id);
      expect(replay.calculated.rawScore, 190);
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
