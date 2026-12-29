import 'package:soar_score_core/soar_score_core.dart';
import 'package:test/test.dart';

const _last = F3kSelection.last;
const _longest = F3kSelection.longest;
const _all = F3kSelection.all;
const _targets = F3kSelection.targets;

// The rows of the task catalogue in
// plan/data-model/examples/disciplines/f3k.md, with the shown names from
// plan/business-requirements/disciplines/f3k.md.
const _rows =
    <(String, String, int?, F3kSelection, int, List<int>?, int?, String)>[
      ('A10', 'A', 10, _last, 1, [300], 600, 'A: Last flight'),
      ('A7', 'A', 7, _last, 1, [300], 420, 'A: Last flight'),
      ('B10', 'B', 10, _last, 2, [240, 240], 600, 'B: Last two flights'),
      ('B7', 'B', 7, _last, 2, [180, 180], 420, 'B: Last two flights'),
      ('C3', 'C', 3, _all, 3, [180, 180, 180], null, 'C: All up, last down'),
      (
        'C4',
        'C',
        4,
        _all,
        4,
        [180, 180, 180, 180],
        null,
        'C: All up, last down',
      ),
      (
        'C5',
        'C',
        5,
        _all,
        5,
        [180, 180, 180, 180, 180],
        null,
        'C: All up, last down',
      ),
      ('D', 'D', null, _all, 2, [300, 300], 600, 'D: Two flights'),
      ('E10', 'E', 10, _targets, 3, null, 600, 'E: Poker'),
      ('E15', 'E', 15, _targets, 3, null, 900, 'E: Poker'),
      (
        'F',
        'F',
        null,
        _longest,
        3,
        [180, 180, 180],
        600,
        'F: Three longest of six',
      ),
      (
        'G',
        'G',
        null,
        _longest,
        5,
        [120, 120, 120, 120, 120],
        600,
        'G: Five longest flights',
      ),
      (
        'H',
        'H',
        null,
        _longest,
        4,
        [240, 180, 120, 60],
        600,
        'H: One, two, three, four',
      ),
      (
        'I',
        'I',
        null,
        _longest,
        3,
        [200, 200, 200],
        600,
        'I: Three longest flights',
      ),
      ('J', 'J', null, _last, 3, [180, 180, 180], 600, 'J: Last three flights'),
      ('K', 'K', null, _all, 5, [60, 90, 120, 150, 180], 600, 'K: Big Ladder'),
      ('L10', 'L', 10, _all, 1, [599], 600, 'L: One flight'),
      ('L7', 'L', 7, _all, 1, [419], 420, 'L: One flight'),
      ('M', 'M', null, _all, 3, [180, 300, 420], 900, 'M: Huge Ladder'),
      ('N', 'N', null, _longest, 1, [599], 600, 'N: Best flight'),
    ];

void main() {
  test('has exactly the 20 documented codes, in order', () {
    expect(f3kTaskCatalogue.map((t) => t.code), _rows.map((r) => r.$1));
    expect(_rows, hasLength(20));
  });

  for (final row in _rows) {
    final (code, letter, variant, selection, count, max, working, name) = row;
    test('$code matches its documented row', () {
      final task = f3kTaskForCode(code)!;

      expect(task.letter, letter);
      expect(task.variant, variant);
      expect(task.selection, selection);
      expect(task.attemptCount, count);
      expect(task.attemptMaxSeconds, max);
      expect(task.launches, letter == 'C' ? count : null);
      expect(task.definition.code, code);
      expect(task.definition.name, name);
      expect(task.definition.workingTimeSeconds, working);
      expect(task.definition.minimumGroupSize, 5);
      expect(task.definition.scoreFields, [
        for (var i = 1; i <= count; i++)
          TaskScoreField(
            key: 'attempt_${i}_time',
            name: 'Attempt $i',
            type: ScoreFieldType.time,
            precision: 1,
            unit: 'seconds',
          ),
      ]);
    });
  }

  test('an unknown code has no task', () {
    expect(f3kTaskForCode('A'), isNull);
    expect(f3kTaskForCode('a10'), isNull);
  });

  test('the catalogue and its lists cannot be changed', () {
    final task = f3kTaskForCode('H')!;
    expect(() => f3kTaskCatalogue.removeLast(), throwsUnsupportedError);
    expect(() => task.attemptMaxSeconds!.add(1), throwsUnsupportedError);
    expect(
      () => task.definition.scoreFields.removeLast(),
      throwsUnsupportedError,
    );
  });
}
