import 'package:flutter_test/flutter_test.dart';
import 'package:soar_score_self_score/session/key_value_store.dart';
import 'package:soar_score_self_score/session/score_draft_store.dart';

const _key = 'soar_score_self_score.draft.c.12.4';
const _times = ['103.0', '359.0', '302.0', '130.0'];

void main() {
  test('a draft stored before tasks still loads', () {
    final store = MemoryKeyValueStore()
      ..write(
        _key,
        '{"time":"630.4","height":"45","penalty":"0","landingId":"good",'
        '"lateLanding":false,"motorRestart":false,"outOfBounds":false,'
        '"noAltitude":false,"overflight":false,'
        '"pending":{"mutationId":"m-1","matrixRevision":3}}',
      );
    final draft = ScoreDraftStore(store).read('c', '12', 4)!;
    expect(draft.time, '630.4');
    expect(draft.landingId, 'good');
    expect(draft.attempts, isEmpty);
    expect(draft.taskCode, isNull);
    expect(draft.replaced, isNull);
    expect(draft.pending!.mutationId, 'm-1');
    expect(draft.pending!.taskCode, isNull);
    expect(draft.pending!.components, isNull);
    // A flight without a task never has one to change.
    expect(identical(draft.forTask(null), draft), isTrue);
  });

  test('a draft without a task is stored as it always was', () {
    expect(
      const ScoreDraft(time: '630').toJson().keys,
      isNot(anyOf(contains('attempts'), contains('taskCode'))),
    );
  });

  test('attempts, their task and a waiting score survive a reload', () {
    final store = ScoreDraftStore(MemoryKeyValueStore());
    store.write(
      'c',
      '12',
      4,
      const ScoreDraft(
        attempts: _times,
        taskCode: 'H',
        replaced: ReplacedAttempts(
          taskCode: 'A7',
          attempts: ['412'],
          wasSent: true,
        ),
        pending: PendingSubmission(
          mutationId: 'm-1',
          matrixRevision: 3,
          taskCode: 'H',
          components: {'attempt_1_time': 63.0},
        ),
      ),
    );
    final draft = store.read('c', '12', 4)!;
    expect(draft.attempts, _times);
    expect(draft.taskCode, 'H');
    expect(draft.replaced!.taskCode, 'A7');
    expect(draft.replaced!.attempts, ['412']);
    expect(draft.replaced!.wasSent, isTrue);
    expect(draft.pending!.taskCode, 'H');
    expect(draft.pending!.components, {'attempt_1_time': 63.0});
  });

  group('forTask', () {
    const typed = ScoreDraft(attempts: _times, taskCode: 'H');

    test('moves the times aside and keeps none for the new task', () {
      final next = typed.forTask('I');
      expect(next.taskCode, 'I');
      expect(next.attempts, isEmpty);
      expect(next.replaced!.taskCode, 'H');
      expect(next.replaced!.attempts, _times);
      expect(next.replaced!.wasSent, isFalse);
    });

    test('the old times stay through another change', () {
      final next = typed.forTask('I').forTask('G');
      expect(next.replaced!.taskCode, 'H');
      expect(next.replaced!.attempts, _times);
    });

    test('a round that loses its task keeps them, and gives them back', () {
      final none = typed.forTask(null);
      expect(none.taskCode, isNull);
      expect(none.replaced!.attempts, _times);
      final back = none.forTask('H');
      expect(back.attempts, _times);
      expect(back.replaced, isNull);
    });

    test('an untouched form has nothing to tell, unless it was on screen', () {
      const empty = ScoreDraft(attempts: ['', ''], taskCode: 'D');
      expect(empty.forTask('I').replaced, isNull);
      expect(empty.forTask('I', wasShown: true).replaced!.taskCode, 'D');
    });

    test('a zero that was waiting is told even without times', () {
      const empty = ScoreDraft(attempts: ['', ''], taskCode: 'D');
      expect(empty.forTask('I', wasSent: true).replaced!.wasSent, isTrue);
    });
  });
}
