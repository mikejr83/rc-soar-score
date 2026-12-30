import 'package:flutter_test/flutter_test.dart';
import 'package:soar_score_contest/services/tasks/round_task_rules.dart';
import 'package:soar_score_core/soar_score_core.dart';

/// The warnings for a contest of these task codes; `-` is a round without one.
RoundTaskWarnings _of(String codes) {
  final list = codes.split(' ');
  return RoundTaskWarnings.of(list.length, {
    for (final (index, code) in list.indexed)
      if (code != '-') index + 1: f3kTaskForCode(code)!,
  });
}

void main() {
  test('the picker has 14 tasks, five of them with variants', () {
    expect(f3kTasksByLetter, hasLength(14));
    expect(
      [
        for (final MapEntry(key: letter, value: variants)
            in f3kTasksByLetter.entries)
          if (variants.length > 1) letter,
      ],
      ['A', 'B', 'C', 'E', 'L'],
    );
  });

  test('names the neighbours with the same letter, variants included', () {
    final warnings = _of('A10 A7 G H G');
    expect(warnings.repeats, {
      1: [2],
      2: [1],
    });
    expect(_of('C3 C3 C3').repeats[2], [1, 3]);
  });

  test('a missing round between two equal tasks is not a repeat', () {
    expect(_of('A10 - A10').repeats, isEmpty);
  });

  test('marks Task M', () {
    expect(_of('A10 M G').flyOffRounds, {2});
  });

  test('five or more rounds want five different tasks, once complete', () {
    expect(_of('G A10 G A7 H B10').tooFewDifferent, isTrue);
    expect(_of('G A10 G A7 H B10').differentTasks, 4);
    expect(_of('G A10 G A7 H -').tooFewDifferent, isFalse);
    expect(_of('G A10 H B10 K').tooFewDifferent, isFalse);
    // Fewer rounds have their own warning.
    expect(_of('C3 C3 C3 C3').tooFewDifferent, isFalse);
  });

  test('fewer than five rounds warns', () {
    expect(_of('G A10 H B10').tooFewRounds, isTrue);
    expect(_of('G A10 H B10 K').tooFewRounds, isFalse);
  });

  test('tasks beyond the last round are ignored', () {
    final warnings = RoundTaskWarnings.of(1, {
      1: f3kTaskForCode('A10')!,
      2: f3kTaskForCode('A10')!,
      3: f3kTaskForCode('M')!,
    });
    expect(warnings.repeats, isEmpty);
    expect(warnings.flyOffRounds, isEmpty);
  });
}
