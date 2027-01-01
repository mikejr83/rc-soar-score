import 'package:soar_score_core/soar_score_core.dart';
import 'package:test/test.dart';

F3kAttempts _rules(String code, {Map<String, Object?> options = const {}}) =>
    F3kAttempts(f3kTaskForCode(code)!, options: options);

/// The problems of [times], where null is an empty attempt.
List<(AttemptProblemKind, int?)> _problems(String code, List<num?> times) => [
  for (final issue in _rules(code).problemsOf([
    for (final time in times) (time: time?.toDouble(), unread: null),
  ]))
    (issue.kind, issue.number),
];

void main() {
  test('only an attempt key is an attempt', () {
    expect(attemptField(3), 'attempt_3_time');
    expect(isAttemptField('attempt_3_time'), isTrue);
    expect(isAttemptField('attempt_3'), isFalse);
    expect(isAttemptField('time_flown'), isFalse);
  });

  test('times show the decimals of the contest', () {
    expect(_rules('G').clock(120), '2:00.0');
    expect(_rules('G').clock(118.2), '1:58.2');
    expect(_rules('G', options: {'fractional_seconds': 0}).clock(600), '10:00');
  });

  group('what the attempts count for', () {
    // Times over and under each limit, out of order for Task H.
    const times = [61.5, 140.2, 30.0, 100.9, 88.8];

    for (final task in f3kTaskCatalogue) {
      test('${task.code} agrees with the scoring profile', () {
        final rules = F3kAttempts(task);
        final typed = times.take(task.attemptCount).toList();
        final flight = F3kProfile().calculateFlight(
          rules.componentsOf(typed),
          task: task.definition,
        );
        final breakdown = rules.breakdown(typed);
        expect(
          [for (final line in breakdown.lines) line.counted],
          [for (final attempt in flight.attempts) attempt.countedTime],
        );
        expect(breakdown.raw, flight.rawScore);
      });
    }

    test('Task H matches the longest time to the longest target', () {
      final lines = _rules('H').breakdown([63, 239, 182, 90]).lines;
      expect([for (final line in lines) line.most], [60, 240, 180, 120]);
    });

    test('equal times in Task H keep their order', () {
      final lines = _rules('H').breakdown([100, 100, null, null]).lines;
      expect([for (final line in lines) line.most], [240, 180, null, null]);
    });

    test('the limit on the total costs a second for each time above 0', () {
      final breakdown = _rules('G')
          .breakdown([120, 119.9, 119.8, 119.6, 119.2]);
      expect(breakdown.sum, 598.5);
      expect(breakdown.raw, 595);
      expect(breakdown.scoring, 5);
      expect(breakdown.isLimited, isTrue);
    });

    test('attempts that are not a valid flight still count, with no score', () {
      final breakdown = _rules('G').breakdown([null, 121, null, null, null]);
      expect(breakdown.lines[1].counted, 120);
      expect(breakdown.raw, isNull);
      expect(breakdown.isLimited, isFalse);
    });
  });

  group('what is wrong with the attempts', () {
    test('nothing for a valid flight or an empty one', () {
      expect(_problems('G', [120, 0, 90, null, null]), isEmpty);
      expect(_problems('G', [null, null, null, null, null]), isEmpty);
      expect(_problems('L10', [600]), isEmpty);
    });

    test('an empty attempt before a later one', () {
      expect(_problems('G', [60, null, null, 60, null]), [
        (AttemptProblemKind.gap, 2),
        (AttemptProblemKind.gap, 3),
      ]);
    });

    test('an attempt that cannot be read counts as filled', () {
      final found = _rules('B10').problemsOf([
        (time: null, unread: null),
        (time: null, unread: AttemptProblemKind.secondsTooHigh),
      ]);
      expect(
        [for (final issue in found) issue.kind],
        [AttemptProblemKind.gap, AttemptProblemKind.secondsTooHigh],
      );
    });

    test('a time no attempt can have', () {
      expect(_problems('L10', [600.1]), [(AttemptProblemKind.tooLong, 1)]);
      expect(_problems('C3', [213, 213.1, null]), [
        (AttemptProblemKind.tooLong, 2),
      ]);
    });

    test('a 0 in poker', () {
      expect(_problems('E10', [0, null, null]), [
        (AttemptProblemKind.zeroRefused, 1),
      ]);
    });

    test('a total over the working time, except in Task C', () {
      final found = _rules('G')
          .problemsOf(List.filled(5, (time: 125.0, unread: null)));
      expect(found.single.kind, AttemptProblemKind.total);
      expect(found.single.number, isNull);
      expect(found.single.total, 625);
      expect(_problems('D', [300, 300]), isEmpty);
      expect(_problems('C5', [210, 210, 210, 210, 210]), isEmpty);
    });
  });

  group('the same attempts', () {
    test('in another order are the same only where order is free', () {
      for (final task in f3kTaskCatalogue.where((t) => t.attemptCount > 1)) {
        final rules = F3kAttempts(task);
        expect(
          rules.hasSameAttempts(
            rules.componentsOf([60, 90]),
            rules.componentsOf([90, 60]),
          ),
          'FGHI'.contains(task.letter),
          reason: task.code,
        );
      }
    });

    test('a 0 and a repeated time count', () {
      final rules = _rules('G');
      bool same(List<double?> a, List<double?> b) =>
          rules.hasSameAttempts(rules.componentsOf(a), rules.componentsOf(b));
      expect(same([60, 90], [60, 90, 0]), isFalse);
      expect(same([60, 60, 90], [60, 90, 90]), isFalse);
      expect(same([60, 60, 90], [90, 60, 60]), isTrue);
    });
  });
}
