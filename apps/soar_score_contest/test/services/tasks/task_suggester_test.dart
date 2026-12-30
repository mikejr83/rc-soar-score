import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:soar_score_contest/services/tasks/task_suggester.dart';
import 'package:soar_score_core/soar_score_core.dart';

F3kTask _task(String code) => f3kTaskForCode(code)!;

/// Every rule a suggestion keeps, checked for the rounds it filled.
void _expectNoRepeats(Map<int, F3kTask> tasks, Iterable<int> filled) {
  for (final round in filled) {
    for (final next in [round - 1, round + 1]) {
      expect(
        tasks[next]?.letter,
        isNot(tasks[round]!.letter),
        reason:
            'rounds $round and $next of ${tasks.map((r, t) => MapEntry(r, t.code))}',
      );
    }
  }
}

void main() {
  test('fills an empty list with no repeats, no Task M and at least five '
      'different tasks', () {
    for (var seed = 0; seed < 300; seed++) {
      final rounds = 1 + seed % 20;
      final suggested = TaskSuggester(Random(seed))
          .suggest(TaskSuggester.emptyRounds(rounds, const {}), const {});

      expect(suggested.keys, [for (var r = 1; r <= rounds; r++) r]);
      _expectNoRepeats(suggested, suggested.keys);
      final letters = {for (final task in suggested.values) task.letter};
      expect(letters, isNot(contains('M')));
      expect(letters.length, min(rounds, 13));
    }
  });

  test('picks the 10:00 variant, and 3 launches for Task C', () {
    final codes = {
      for (var seed = 0; seed < 20; seed++)
        for (final task in TaskSuggester(
          Random(seed),
        ).suggest([for (var r = 1; r <= 13; r++) r], const {}).values)
          task.code,
    };
    expect(codes, {
      'A10', 'B10', 'C3', 'D', 'E10', 'F', 'G', 'H', 'I', 'J', 'K', 'L10', //
      'N',
    });
  });

  test('fills only the empty rounds and respects their neighbours', () {
    final chosen = {
      1: _task('A7'),
      3: _task('A10'),
      4: _task('M'),
      6: _task('G'),
    };
    final empty = TaskSuggester.emptyRounds(6, chosen);
    expect(empty, [2, 5]);
    for (var seed = 0; seed < 200; seed++) {
      final suggested = TaskSuggester(Random(seed)).suggest(empty, chosen);
      expect(suggested.keys, [2, 5]);
      final all = {...chosen, ...suggested};
      _expectNoRepeats(all, empty);
      // A, M and G are chosen, so two new letters make five.
      expect({for (final t in all.values) t.letter}, hasLength(5));
    }
  });

  test('gets as close to five different tasks as the chosen ones allow', () {
    final chosen = {for (var r = 1; r <= 4; r++) r: _task('C3')};
    final suggested = TaskSuggester(Random(1)).suggest([5], chosen);
    expect(suggested[5]!.letter, isNot('C'));
  });

  test('suggest again leaves fixed rounds and Task M alone', () {
    final tasks = {
      1: _task('A10'),
      2: _task('M'),
      3: _task('G'),
      4: _task('H'),
    };
    final open = TaskSuggester.replaceableRounds(4, tasks, fixed: {1});
    expect(open, [3, 4]);

    final suggested = TaskSuggester(Random(3)).suggest(open, tasks);
    expect(suggested.keys, [3, 4]);
    _expectNoRepeats({...tasks, ...suggested}, open);
  });
}
