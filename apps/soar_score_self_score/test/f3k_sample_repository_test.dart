import 'package:flutter_test/flutter_test.dart';
import 'package:soar_score_api/soar_score_api.dart' show ParticipantErrorCodes;
import 'package:soar_score_self_score/data/f3k_sample_self_score_repository.dart';
import 'package:soar_score_self_score/data/sample_data.dart';
import 'package:soar_score_self_score/models/score_submission.dart';

const _contest = SampleData.contestId;

ScoreSubmission _submission(int round, String taskCode) => ScoreSubmission(
  contestId: _contest,
  pilotId: '12',
  round: round,
  matrixRevision: 0,
  clientMutationId: 'm-$round',
  taskCode: taskCode,
  components: const {'attempt_1_time': 119.8, 'attempt_2_time': 130.0},
);

void main() {
  test('covers the tasks the screens are built against', () async {
    final overview = await F3kSampleSelfScoreRepository().pilotOverview(
      _contest,
      '12',
    );
    expect(
      [for (final round in overview.rounds) round.task?.code],
      ['A10', 'D', 'H', 'G', 'K', null, 'C3', 'E10'],
    );
    expect(overview.rounds[5].taskNotSet, isTrue);
  });

  test('a round without a task asks for nothing', () async {
    final entry = await F3kSampleSelfScoreRepository(nextRound: 6)
        .entryContext(_contest, '12', 6);
    expect(entry.taskNotSet, isTrue);
    expect(entry.fieldKeys, isEmpty);
    expect(entry.formSupported, isFalse);
  });

  test('counts the brief\'s scores', () async {
    final repository = F3kSampleSelfScoreRepository(nextRound: 8);
    Future<String?> raw(int round) async => (await repository.entryContext(
      _contest,
      '12',
      round,
    )).submittedScore!.details!.rawScore;

    expect(await raw(1), '252.3');
    expect(await raw(3), '569');
    expect(await raw(4), '579.9');
    expect(await raw(5), '468.5');
    expect(await raw(7), '130');

    final rows = (await repository.groupResults(_contest, '12', 4)).rows;
    expect(
      [for (final row in rows.take(4)) row.rawScore],
      ['595', '594.7', '579.9', '401.3'],
    );
  });

  test(
    'refuses a score when the task changed, then takes the new one',
    () async {
      final repository = F3kSampleSelfScoreRepository(
        changesTaskOnSubmit: true,
      );
      final refused = await repository.submitScore(_submission(4, 'G'));
      expect(
        refused,
        isA<ScoreRejected>()
            .having((r) => r.code, 'code', ParticipantErrorCodes.taskChanged)
            .having((r) => r.currentTask?.code, 'task', 'I'),
      );
      expect(
        (await repository.entryContext(_contest, '12', 4)).task?.code,
        'I',
      );
      expect(
        await repository.submitScore(_submission(4, 'I')),
        isA<ScoreAccepted>(),
      );
    },
  );

  test(
    'an attempt keeps its number and maximum without the earlier ones',
    () async {
      // Task K, whose attempts can score 60, 90, 120, 150 and 180 seconds.
      final result = await F3kSampleSelfScoreRepository(nextRound: 5)
          .submitScore(
            const ScoreSubmission(
              contestId: _contest,
              pilotId: '12',
              round: 5,
              matrixRevision: 0,
              clientMutationId: 'm-gap',
              taskCode: 'K',
              components: {'attempt_2_time': 100.0},
            ),
          );
      final details = (result as ScoreAccepted).details!;
      expect(details.attempts!.single.number, 2);
      expect(details.attempts!.single.countedSeconds, 90);
      expect(details.rawScore, '90');
    },
  );
}
