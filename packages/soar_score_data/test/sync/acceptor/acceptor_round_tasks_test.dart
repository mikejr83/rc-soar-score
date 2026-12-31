import 'package:soar_score_core/services/services.dart';
import 'package:soar_score_core/soar_score_core.dart' as core;
import 'package:test/test.dart';

import '../../support/acceptor_harness.dart';
import '../../support/backends.dart';

void main() => forEachBackend(_tests);

final _f3kId = core.SystemDisciplineProfiles.f3kId;

List<Map<String, Object?>> _tasks(Map<int, String> byRound) => [
  for (final entry in byRound.entries)
    {'round': entry.key, 'task': entry.value},
];

/// The tasks of a contest's rounds: which changes are refused once a round has
/// a score, online and from a synced installation (#1274).
void _tests(Backend backend) {
  late AcceptorHarness harness;
  late core.Id contestId;
  late core.ContestScopeKey scope;
  var requests = 0;

  core.MutationMetadata meta() => core.MutationMetadata(
    clientMutationId: 'tasks-${requests++}',
    authority: core.Authority.director,
    clientTime: DateTime.utc(2026, 10, 14),
    actorId: harness.account,
  );

  Future<core.ContestConfigurationRevision> latest(core.Repository on) async =>
      (await on.contestConfigurationRevisionRepository.latestForContest(
        contestId,
      ))!;

  Future<core.SavedConfiguration> saveTasks(
    core.Repository on,
    Map<int, String> byRound, {
    Map<String, Object?> extra = const {},
  }) async {
    final previous = await latest(on);
    return ContestConfigurationService(on).save(
      contestId,
      ConfigurationInput(
        baseRevisionNumber: previous.revisionNumber,
        disciplineProfileId: _f3kId,
        config: core.ContestConfig(
          core: {'round_tasks': _tasks(byRound), ...extra},
          discipline: const {},
        ),
      ),
      createdBy: harness.account,
      metadata: meta(),
    );
  }

  /// The first flight of round [ordinal].
  Future<(core.MatrixAssignment, core.ScorePlaceholder)> flight(
    core.Repository on,
    int ordinal,
  ) async {
    final round = (await on.roundRepository.listForContest(contestId))
        .singleWhere((r) => r.ordinal == ordinal);
    final assignment = (await on.matrixAssignmentRepository.listLiveForRound(
      round.id,
    )).first;
    final placeholder = await on.scorePlaceholderRepository.findForAssignment(
      assignment.id,
    );
    return (assignment, placeholder!);
  }

  core.ScorePlaceholder submitted(
    core.ScorePlaceholder slot,
    core.Id attemptId,
  ) => core.ScorePlaceholder(
    id: slot.id,
    contestId: contestId,
    contestParticipationId: slot.contestParticipationId,
    assignmentId: slot.assignmentId,
    state: core.ScorePlaceholderState.submitted,
    scoreRevision: 1,
    currentAttemptId: attemptId,
    revision: slot.revision,
  );

  /// Enters a waiting score for the first flight of round [ordinal] on [on].
  Future<core.ScorePlaceholder> score(core.Repository on, int ordinal) async {
    final (assignment, slot) = await flight(on, ordinal);
    final attempt = core.ScoreAttempt(
      id: core.Id.create(),
      contestId: contestId,
      scorePlaceholderId: slot.id,
      configRevisionId: (await latest(on)).id,
      matrixRevisionId: assignment.matrixRevisionId,
      rawComponents: const {'attempt_1_time': 60.0},
      actorId: harness.account,
      authority: core.Authority.director,
      clientMutationId: 'attempt-${requests++}',
      baseScoreRevision: 0,
      acceptedAt: DateTime.utc(2026, 10, 14),
    );
    await on.scoreAttemptRepository.append(attempt, metadata: meta());
    return on.scorePlaceholderRepository.save(
      submitted(slot, attempt.id),
      metadata: meta(),
    );
  }

  /// Sends the client's pending changes of the contest and records the
  /// answers, returning them by entity type.
  Future<Map<String, core.MutationResult>> send() async {
    final sent = await harness.outbox(scope, storedOrder: true);
    final out = await harness.exchange(scope, mutations: sent);
    await harness.acknowledge(sent, out.results);
    return {
      for (var i = 0; i < sent.length; i++) sent[i].entityType: out.results[i],
    };
  }

  Future<String?> serverTask(int round) async =>
      (await latest(harness.serverRepository)).config.coreOptions
          .taskForRound(round);

  setUp(() async {
    requests = 0;
    harness = await AcceptorHarness.open(backend);
    // Round 2 is left without a task: that still uploads.
    contestId = await harness.drawContestOnClient(
      disciplineProfileId: _f3kId,
      coreOptions: {
        'round_tasks': _tasks({1: 'G'}),
      },
    );
    scope = core.ContestScopeKey(contestId);
    await harness.uploadAll(contestId);
  });

  tearDown(() => harness.close());

  group('the service', () {
    test('refuses a seeded draw, an unknown task and another discipline', () {
      expect(
        saveTasks(
          harness.serverRepository,
          {1: 'G'},
          extra: {'draw_mode': 'SeededManOnMan'},
        ),
        throwsArgumentError,
      );
      expect(
        saveTasks(harness.serverRepository, {1: 'Z'}),
        throwsArgumentError,
      );
      expect(
        saveTasks(harness.serverRepository, {1: 'G', 51: 'H'}),
        throwsArgumentError,
      );
      expect(
        RoundTaskRules.problem(
          core.DisciplineType.f5j,
          core.CoreOptions(
            roundTasks: const [core.RoundTask(round: 1, task: 'G')],
          ),
        ),
        isNotNull,
      );
    });

    test(
      'fixes the task of a scored round until its score is discarded',
      () async {
        final server = harness.serverRepository;
        final slot = await score(server, 1);

        await expectLater(
          saveTasks(server, {1: 'H'}),
          throwsA(
            isA<core.ContestStateError>().having(
              (e) => e.code,
              'code',
              'round_task_fixed',
            ),
          ),
        );
        await saveTasks(server, {1: 'G', 2: 'H'});
        expect(await serverTask(2), 'H');

        final (assignment, _) = await flight(server, 1);
        await AssignmentMoveService(server).move(
          contestId,
          assignment.id,
          id: core.Id.create(),
          group: assignment.group,
          reason: 'wrong task flown',
          expectedScoreRevision: slot.scoreRevision,
          actorId: harness.account,
          metadata: meta(),
        );
        await saveTasks(server, {1: 'H', 2: 'H'});
        expect(await serverTask(1), 'H');
      },
    );
  });

  group('a synced installation', () {
    test('changes the task of an unscored round', () async {
      await saveTasks(harness.clientRepository, {1: 'G', 2: 'H'});

      final results = await send();

      expect(
        results['ContestConfigurationRevision']!.outcome,
        core.MutationOutcome.accepted,
      );
      expect(await serverTask(2), 'H');
    });

    test('cannot change the task of a round scored meanwhile', () async {
      await score(harness.serverRepository, 1);
      await saveTasks(harness.clientRepository, {1: 'H'});

      final sent = await harness.outbox(scope, storedOrder: true);
      final out = await harness.exchange(scope, mutations: sent);

      final i = sent.indexWhere(
        (m) => m.entityType == 'ContestConfigurationRevision',
      );
      expect(out.results[i].outcome, core.MutationOutcome.conflict);
      expect(await serverTask(1), 'G');
      // Taking the installation's side is held to the same rule.
      final decided = await harness.service.resolveConflict(
        accountId: harness.account,
        conflictId: out.conflicts.single.id,
        clientMutationId: 'decide',
        choice: core.ConflictResolutionChoice.tookCompeting,
      );
      expect(decided.outcome, core.MutationOutcome.rejected);
      expect(await serverTask(1), 'G');
    });

    test('gets a conflict when both sides edited the tasks', () async {
      await saveTasks(harness.serverRepository, {1: 'G', 2: 'H'});
      await saveTasks(harness.clientRepository, {1: 'G', 2: 'I'});

      final results = await send();

      expect(
        results['ContestConfigurationRevision']!.outcome,
        core.MutationOutcome.conflict,
      );
      expect(await serverTask(2), 'H');
    });

    test(
      'cannot send a task for a round after the last possible one',
      () async {
        Future<core.MutationOutcome> sendTaskOf(int round) async {
          final previous = await latest(harness.serverRepository);
          final out = await harness.exchange(
            scope,
            mutations: [
              harness.save('ContestConfigurationRevision', {
                ...previous.toJson(),
                'id': core.Id.create().value,
                'revision_number': previous.revisionNumber + 1,
                'config': {
                  'core': {
                    ...previous.config.core,
                    'round_tasks': _tasks({1: 'G', round: 'H'}),
                  },
                  'discipline': <String, Object?>{},
                },
              }),
            ],
          );
          return out.results.single.outcome;
        }

        expect(await sendTaskOf(51), core.MutationOutcome.rejected);
        expect(await sendTaskOf(50), core.MutationOutcome.accepted);
      },
    );

    test('cannot send a seeded draw', () async {
      final previous = await latest(harness.serverRepository);
      final out = await harness.exchange(
        scope,
        mutations: [
          harness.save('ContestConfigurationRevision', {
            ...previous.toJson(),
            'id': core.Id.create().value,
            'revision_number': previous.revisionNumber + 1,
            'config': {
              'core': {...previous.config.core, 'draw_mode': 'SeededManOnMan'},
              'discipline': <String, Object?>{},
            },
          }),
        ],
      );

      expect(out.results.single.outcome, core.MutationOutcome.rejected);
    });

    test('sends a score entered under the task its round has', () async {
      await score(harness.clientRepository, 1);

      final results = await send();

      expect(results['ScoreAttempt']!.outcome, core.MutationOutcome.accepted);
    });

    test('cannot send a score entered under an earlier task', () async {
      await score(harness.clientRepository, 1);
      await saveTasks(harness.serverRepository, {1: 'H'});

      final results = await send();

      expect(results['ScoreAttempt']!.outcome, core.MutationOutcome.rejected);
      expect(
        results['ScoreAttempt']!.reasonCode,
        core.SyncReasonCode.staleSource.code,
      );
    });

    test('cannot send a score for a round without a task', () async {
      await score(harness.clientRepository, 2);

      final results = await send();

      expect(results['ScoreAttempt']!.outcome, core.MutationOutcome.rejected);
    });
  });
}
