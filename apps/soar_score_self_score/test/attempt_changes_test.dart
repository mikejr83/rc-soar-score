import 'package:flutter_test/flutter_test.dart';
import 'package:soar_score_core/soar_score_core.dart';
import 'package:soar_score_self_score/services/attempt_changes.dart';

const _same = (kind: AttemptChangeKind.same, was: null);
const _moved = (kind: AttemptChangeKind.moved, was: null);
AttemptChange _changed(double? was) =>
    (kind: AttemptChangeKind.changed, was: was);

void main() {
  test('another order is no change only where the order is free', () {
    const entered = [63.0, 239.0, 182.0, 90.0];
    const now = [239.0, 63.0, 182.0, 90.0];
    expect(attemptChanges(entered: entered, now: now, anyOrder: true), [
      _moved,
      _moved,
      _same,
      _same,
    ]);
    expect(attemptChanges(entered: entered, now: now, anyOrder: false), [
      _changed(63),
      _changed(239),
      _same,
      _same,
    ]);
  });

  test('a change beside moved times is shown against what has no match', () {
    expect(
      attemptChanges(
        entered: [63, 239, 182, 90],
        now: [239, 110, 182, 90],
        anyOrder: true,
      ),
      [_moved, _changed(63), _same, _same],
    );
  });

  test('a zero, an empty attempt and an unreadable one are changes', () {
    expect(
      attemptChanges(
        entered: [60, 50, null],
        now: [0.0, null, 40.0],
        anyOrder: false,
      ),
      [_changed(60), _changed(50), _changed(null)],
    );
    expect(
      attemptChanges(
        entered: [60],
        now: [AttemptProblemKind.unreadable],
        anyOrder: true,
      ),
      [_changed(60)],
    );
  });

  test('equal times are matched one to one', () {
    expect(
      attemptChanges(
        entered: [120, 120, 90],
        now: [120, 90, 90],
        anyOrder: true,
      ).map((c) => c.kind),
      [
        AttemptChangeKind.same,
        AttemptChangeKind.changed,
        AttemptChangeKind.same,
      ],
    );
  });

  test('agrees with the shared comparison for every task', () {
    for (final task in f3kTaskCatalogue) {
      final rules = F3kAttempts(task);
      final entered = [for (var i = 0; i < task.attemptCount; i++) 50.0 - i];
      for (final now in [
        entered,
        entered.reversed.toList(),
        [...entered]..[0] = 30,
      ]) {
        final changed = attemptChanges(
          entered: entered,
          now: now,
          anyOrder: rules.anyOrder,
        ).any((c) => c.kind == AttemptChangeKind.changed);
        expect(
          changed,
          !rules.hasSameAttempts(
            rules.componentsOf(entered),
            rules.componentsOf(now),
          ),
          reason: '${task.code} $now',
        );
      }
    }
  });
}
