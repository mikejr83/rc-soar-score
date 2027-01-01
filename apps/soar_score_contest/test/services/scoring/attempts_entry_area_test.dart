import 'package:flutter_test/flutter_test.dart';
import 'package:soar_score_contest/services/scoring/attempts_draft.dart';
import 'package:soar_score_contest/services/scoring/score_check.dart';
import 'package:soar_score_contest/services/scoring/score_components_text.dart';
import 'package:soar_score_core/soar_score_core.dart';

import '../../support/f3k_scoring_support.dart';

AttemptsDraft _typed(String code, List<String> texts) {
  final draft = attemptsArea(code).newDraft(saved: const {});
  for (final (i, text) in texts.indexed) {
    draft.setAttempt(i, text);
  }
  return draft;
}

List<AttemptProblemKind> _kinds(AttemptsDraft draft) => [
  for (final problem in draft.fieldProblems) problem.kind,
];

void main() {
  group('the fields of each task', () {
    // Attempts, the longest one accepted, whether order is free, whether each
    // place has its own target, and whether 0 is a score.
    const fields = {
      'A7': (1, 420, false, false, true),
      'A10': (1, 600, false, false, true),
      'B7': (2, 420, false, false, true),
      'B10': (2, 600, false, false, true),
      'C3': (3, 213, false, false, true),
      'C4': (4, 213, false, false, true),
      'C5': (5, 213, false, false, true),
      'D': (2, 600, false, false, true),
      'E10': (3, 600, false, false, false),
      'E15': (3, 900, false, false, false),
      'F': (3, 600, true, false, true),
      'G': (5, 600, true, false, true),
      'H': (4, 600, true, false, true),
      'I': (3, 600, true, false, true),
      'J': (3, 600, false, false, true),
      'K': (5, 600, false, true, true),
      'L7': (1, 420, false, false, true),
      'L10': (1, 600, false, false, true),
      'M': (3, 900, false, true, true),
      'N': (1, 600, true, false, true),
    };

    test('covers every task of the catalogue', () {
      expect(fields.keys.toSet(), {for (final t in f3kTaskCatalogue) t.code});
    });

    for (final MapEntry(key: code, value: expected) in fields.entries) {
      test(code, () {
        final area = attemptsArea(code);
        final (count, longest, anyOrder, ladder, zero) = expected;
        expect(area.attemptCount, count);
        expect(area.longestSeconds, longest);
        expect(area.anyOrder, anyOrder);
        expect(area.hasLadder, ladder);
        expect(area.acceptsZero, zero);
        expect(area.newDraft(saved: const {}).texts, List.filled(count, ''));
      });
    }
  });

  group('the worked examples', () {
    for (final (code, times, sum, raw) in <(String, List<num>, num, num)>[
      ('G', [121.4, 120.6, 119.2, 118.0, 117.5], 594.7, 594.7),
      ('G', [120, 98.3, 95.1, 88.8], 402.2, 402.2),
      ('H', [63, 239, 182, 90], 569, 569),
      ('H', [65.4], 65.4, 65.4),
      ('H', [240.2, 180.1, 120.1, 59.4], 599.4, 596),
      ('B10', [55, 85], 140, 140),
      ('B10', [200, 0], 200, 200),
      ('K', [61, 88.5, 0, 140, 185], 468.5, 468.5),
      ('C3', [45, 50, 35], 130, 130),
      ('E10', [45, 50, 47], 142, 142),
      ('E10', [200, 180, 150.3], 530.3, 530.3),
      ('G', [120, 119.9, 119.8, 119.6, 119.2], 598.5, 595),
    ]) {
      test('$code $times', () {
        final area = attemptsArea(code);
        final result = area.breakdown(area.timesOf(attemptTimes(times)));
        expect(result.sum, closeTo(sum, 1e-9));
        expect(result.raw, closeTo(raw, 1e-9));
        expect(result.isLimited, sum != raw);
      });
    }

    test('each attempt counts for what the scoring profile counts', () {
      for (final code in ['G', 'H', 'K', 'B10', 'M']) {
        final area = attemptsArea(code);
        final times = [
          61.5,
          140.2,
          30.0,
          199.9,
          88.8,
        ].take(area.attemptCount).toList();
        final flight = F3kProfile().calculateFlight(
          attemptTimes(times),
          task: area.task.definition,
        );
        expect(
          [for (final l in area.breakdown(times).lines) l.counted],
          [for (final a in flight.attempts) a.countedTime],
          reason: code,
        );
      }
    });
  });

  group('the typed attempts', () {
    test('empty, zero and a time stay apart', () {
      final draft = _typed('G', ['2:01.4', '0']);
      expect(draft.components, attemptTimes([121.4, 0]));
      expect(draft.problems, isEmpty);
      expect(draft.filled, 2);
    });

    test('a saved score fills the fields, a saved 0 included', () {
      final saved = {
        ...attemptTimes([121.4, 0]),
        'cumulative_penalty': 100,
      };
      final draft = attemptsArea('G').newDraft(saved: saved);
      expect(draft.texts, ['2:01.4', '0', '', '', '']);
      expect(draft.cumulativePenaltyText, '100');
      expect(draft.isDirty, isFalse);
    });

    test('clearing a saved 0 is a change', () {
      final draft = attemptsArea('B10').newDraft(saved: attemptTimes([60, 0]))
        ..setAttempt(1, '');
      expect(draft.isDirty, isTrue);
    });

    test('a typing mistake names its attempt and keeps the text', () {
      expect(_kinds(_typed('G', ['1:75'])), [
        AttemptProblemKind.secondsTooHigh,
      ]);
      expect(_kinds(_typed('G', ['1:20.55'])), [AttemptProblemKind.tooPrecise]);
      final draft = _typed('G', ['1:20', '1::2']);
      expect(draft.fieldProblems.single.number, 2);
      expect(draft.texts[1], '1::2');
    });

    test('a time of exactly the working time is accepted', () {
      expect(_typed('L10', ['10:00']).problems, isEmpty);
      expect(_kinds(_typed('L10', ['10:00.1'])), [AttemptProblemKind.tooLong]);
      expect(_typed('E15', ['15:00']).problems, isEmpty);
    });

    test('Task C takes up to the end of the landing window', () {
      expect(_typed('C3', ['3:33']).problems, isEmpty);
      expect(_kinds(_typed('C3', ['3:33.1'])), [AttemptProblemKind.tooLong]);
    });

    test('poker refuses a 0', () {
      expect(_kinds(_typed('E10', ['0'])), [AttemptProblemKind.zeroRefused]);
    });

    test('an empty attempt before a filled one is a gap', () {
      final draft = _typed('G', ['1:00', '', '1:00']);
      expect(_kinds(draft), [AttemptProblemKind.gap]);
      expect(draft.problemAt(1), isNotNull);
      expect(_typed('G', ['1:00', '1:00']).problems, isEmpty);
    });

    test('too much in total is the row\'s problem, not one attempt\'s', () {
      final draft = _typed('G', ['3:00', '3:00', '3:00', '3:00']);
      expect(draft.rowProblem?.kind, AttemptProblemKind.total);
      expect(draft.problemAt(0), isNull);
      // Exactly the working time is possible, and Task C has no limit.
      expect(_typed('D', ['5:00', '5:00']).problems, isEmpty);
      expect(
        _typed('C5', ['3:30', '3:30', '3:30', '3:30', '3:30']).problems,
        isEmpty,
      );
    });

    test('no attempts and only zeros need a confirmed zero', () {
      expect(_typed('G', []).needsZeroConfirmation, isTrue);
      expect(_typed('G', ['0', '0']).needsZeroConfirmation, isTrue);
      expect(_typed('G', ['0', '1:00']).needsZeroConfirmation, isFalse);
    });

    test('Clear attempts keeps the penalty', () {
      final draft = _typed('G', ['1:00'])
        ..setCumulativePenalty('100')
        ..clearAttempts();
      expect(draft.components, {'cumulative_penalty': 100});
    });
  });

  group('the same score on another device', () {
    test('order does not matter where the task takes any order', () {
      for (final code in ['F', 'G', 'H', 'I']) {
        expect(
          attemptsArea(code).isSameScore(
            attemptTimes([60, 90.5, 0]),
            attemptTimes([0, 60.0, 90.5]),
          ),
          isTrue,
          reason: code,
        );
      }
    });

    test('order matters in the other tasks', () {
      for (final code in ['B10', 'C3', 'D', 'E10', 'J', 'K', 'M']) {
        expect(
          attemptsArea(code)
              .isSameScore(attemptTimes([60, 90]), attemptTimes([90, 60])),
          isFalse,
          reason: code,
        );
      }
    });

    test('a penalty, a 0 and a repeated time still count', () {
      final area = attemptsArea('G');
      final score = attemptTimes([60, 90]);
      expect(
        area.isSameScore(score, {...score, 'cumulative_penalty': 100}),
        isFalse,
      );
      expect(area.isSameScore(score, attemptTimes([60, 90, 0])), isFalse);
      expect(
        area.isSameScore(
          attemptTimes([60, 60, 90]),
          attemptTimes([60, 90, 90]),
        ),
        isFalse,
      );
    });
  });

  group('Score check', () {
    ScoreCheckResult check(
      String code,
      Map<String, Object?> components, {
      bool entered = true,
    }) => attemptsArea(code).check([
      CheckInput(
        rowKey: 'a',
        pilot: 'Ann Lee',
        entered: entered,
        components: components,
      ),
    ]);

    test('a full row is clean', () {
      expect(check('G', attemptTimes([60, 60, 60, 60, 60])).isClean, isTrue);
    });

    test('fewer attempts and a zero without attempts only inform', () {
      final fewer = check('G', attemptTimes([60, 60]));
      expect(fewer.findings.single.message, '2 of 5 attempts entered');
      expect(fewer.toResolve, 0);
      expect(fewer.information, 1);
      expect(
        check('G', {}).findings.single.message,
        'Scored zero, no attempts entered',
      );
    });

    test('poker reports only a missing credited time', () {
      expect(check('E10', attemptTimes([60])).isClean, isTrue);
      expect(check('E10', {}).findings.single.message, 'No credited time');
    });

    test('a pilot without a score is still to resolve', () {
      expect(check('G', {}, entered: false).toResolve, 1);
    });
  });

  test('the history names the attempts, and a confirmed zero', () {
    expect(
      ScoreComponentsText.describe({
        ...attemptTimes([121.4, 0]),
        'cumulative_penalty': 100,
      }, attempts: true),
      '2:01.4 · 0 · Cumulative penalty 100',
    );
    expect(
      ScoreComponentsText.describe(const {}, attempts: true),
      'Scored zero, no attempts',
    );
    expect(ScoreComponentsText.describe(const {}), 'Nothing entered');
  });
}
