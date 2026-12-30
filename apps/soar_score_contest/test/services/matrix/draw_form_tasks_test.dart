import 'package:flutter_test/flutter_test.dart';
import 'package:soar_score_contest/services/matrix/draw_form_controller.dart';
import 'package:soar_score_contest/services/matrix/draw_form_tasks.dart';
import 'package:soar_score_contest/services/matrix/matrix_rounds_plan.dart';
import 'package:soar_score_core/soar_score_core.dart';

import '../../support/matrix_test_support.dart';

F3kTask _task(String code) => f3kTaskForCode(code)!;

final _a = _task('D'), _b = _task('F'), _c = _task('G'), _d = _task('H');

/// Two rounds, the first with scores: a redraw starts at round 2.
final _plan = MatrixRoundsPlan.of(drawnMatrix(scored: (4, 0)));

void main() {
  group('the first draw', () {
    test('fewer rounds remove tasks, more bring them back', () {
      final saved = {1: _a, 2: _b, 3: _c};
      final fewer = DrawFormTasks.of(chosen: saved, saved: saved, rounds: 2);
      expect(fewer.tasks, {1: _a, 2: _b});
      expect(fewer.removed, {3: _c});
      expect(fewer.missing, isEmpty);
      expect(fewer.dirty, isTrue);

      final again = DrawFormTasks.of(chosen: saved, saved: saved, rounds: 3);
      expect(again.removed, isEmpty);
      expect(again.dirty, isFalse);

      final more = DrawFormTasks.of(chosen: saved, saved: saved, rounds: 5);
      expect(more.missing, [4, 5]);
      expect(more.dirty, isFalse);
    });

    test('an unusable number of rounds hides the tasks and keeps them', () {
      final saved = {1: _a};
      final tasks = DrawFormTasks.of(chosen: saved, saved: saved, rounds: null);
      expect(tasks.isEmpty, isTrue);
      expect(tasks.removed, isEmpty);
      expect(tasks.missing, isEmpty);
      expect(tasks.dirty, isFalse);
      expect(
        DrawFormTasks.of(chosen: {1: _b}, saved: saved, rounds: null).dirty,
        isTrue,
      );
    });
  });

  test('added rounds keep the tasks planned for them', () {
    final saved = {1: _a, 2: _b, 3: _c};
    final tasks = DrawFormTasks.of(
      chosen: saved,
      saved: saved,
      rounds: 2,
      intent: MatrixIntent.addRounds,
      plan: _plan,
    );
    expect(tasks.firstRound, 3);
    expect(tasks.lastRound, 4);
    expect(tasks.drawn, {3: _c});
    expect(tasks.tasks, saved);
    expect(tasks.missing, [4]);
    expect(tasks.removed, isEmpty);
    expect(tasks.dirty, isFalse);
  });

  test('a choice hidden by the number of rounds is still unsaved', () {
    final saved = {1: _a, 2: _b};
    final chosen = {...saved, 3: _c};
    final first = DrawFormTasks.of(chosen: chosen, saved: saved, rounds: 2);
    // Saving would change nothing, but leaving loses round 3.
    expect(first.dirty, isFalse);
    expect(first.unsaved, isTrue);

    for (final rounds in [1, null]) {
      final adding = DrawFormTasks.of(
        chosen: {...saved, 4: _c},
        saved: saved,
        rounds: rounds,
        intent: MatrixIntent.addRounds,
        plan: _plan,
      );
      expect(adding.dirty, isFalse);
      expect(adding.unsaved, isTrue);
    }

    final planned = DrawFormTasks.of(
      chosen: chosen,
      saved: chosen,
      rounds: null,
      intent: MatrixIntent.addRounds,
      plan: _plan,
    );
    expect(planned.unsaved, isFalse);
  });

  test('a redraw removes only rounds of the matrix, planned ones stay', () {
    final plan = MatrixRoundsPlan.of(drawnMatrix(scored: (0, 0)));
    final saved = {1: _a, 3: _c};
    final tasks = DrawFormTasks.of(
      chosen: saved,
      saved: saved,
      rounds: 1,
      intent: MatrixIntent.redraw,
      plan: plan,
    );
    expect(tasks.drawn, {1: _a});
    // Round 2 goes although it has no task; round 3 was never drawn.
    expect(tasks.removed, {2: null});
    expect(tasks.dirty, isFalse);
  });

  test('the form takes over server changes but keeps its own', () {
    final form = DrawFormController(tasks: {1: _a, 2: _b, 3: _c})
      ..setTasks({2: _d});
    addTearDown(form.dispose);
    form.rebaseTasks({1: _a, 2: _b, 3: _c}, {1: _c, 2: _c});
    expect(form.tasks, {1: _c, 2: _d});
  });
}
