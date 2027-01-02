import 'package:soar_score_core/soar_score_core.dart';
import 'package:test/test.dart';

enum TestMode {
  first('First'),
  second('Second');

  const TestMode(this.json);

  final String json;
}

void main() {
  group('number', () {
    test('reads a finite number accepted by the rule', () {
      final parsing = OptionParsing({'value': 2.5});

      expect(parsing.number('value', (v) => v > 0, 'above 0'), 2.5);
      expect(parsing.issues, isEmpty);
    });

    test('rejects a wrong type', () {
      final parsing = OptionParsing({'value': '2.5'});

      expect(parsing.number('value', (v) => v > 0, 'above 0'), isNull);
      expect(parsing.issues, [
        const ScoringIssue(
          code: 'invalid_option',
          fieldId: 'value',
          message: '"value" must be above 0.',
        ),
      ]);
    });

    test('rejects a value the rule refuses', () {
      final parsing = OptionParsing({'value': -1});

      expect(parsing.number('value', (v) => v > 0, 'above 0'), isNull);
      expect(parsing.issues.single.code, 'invalid_option');
      expect(parsing.issues.single.fieldId, 'value');
    });

    test('rejects a non-finite number even when the rule would allow it', () {
      for (final value in [
        double.nan,
        double.infinity,
        double.negativeInfinity,
      ]) {
        final parsing = OptionParsing({'value': value});

        expect(parsing.number('value', (v) => true, 'anything'), isNull);
        expect(parsing.issues.single.message, '"value" must be anything.');
      }
    });

    test('a missing key fails the read', () {
      final parsing = OptionParsing(const {});

      expect(parsing.number('value', (v) => true, 'anything'), isNull);
      expect(parsing.issues.single.fieldId, 'value');
    });
  });

  group('whole', () {
    test('reads an integer accepted by the rule', () {
      final parsing = OptionParsing({'value': 2});

      expect(parsing.whole('value', (v) => v >= 0 && v <= 3, '0 to 3'), 2);
      expect(parsing.issues, isEmpty);
    });

    test('rejects a non-integer number', () {
      final parsing = OptionParsing({'value': 2.5});

      expect(parsing.whole('value', (v) => true, 'anything'), isNull);
      expect(parsing.issues.single.code, 'invalid_option');
    });

    test('rejects a wrong type', () {
      final parsing = OptionParsing({'value': '2'});

      expect(parsing.whole('value', (v) => true, 'anything'), isNull);
      expect(parsing.issues.single.message, '"value" must be anything.');
    });

    test('rejects a value the rule refuses', () {
      final parsing = OptionParsing({'value': 4});

      expect(parsing.whole('value', (v) => v >= 0 && v <= 3, '0 to 3'), isNull);
      expect(parsing.issues.single.message, '"value" must be 0 to 3.');
    });
  });

  group('choice', () {
    test('reads the value whose json text matches', () {
      final parsing = OptionParsing({'value': 'Second'});

      expect(
        parsing.choice('value', TestMode.values, (m) => m.json),
        TestMode.second,
      );
      expect(parsing.issues, isEmpty);
    });

    test('rejects a disallowed text', () {
      final parsing = OptionParsing({'value': 'Third'});

      expect(parsing.choice('value', TestMode.values, (m) => m.json), isNull);
      expect(parsing.issues, [
        const ScoringIssue(
          code: 'invalid_option',
          fieldId: 'value',
          message: '"value" has a value that is not allowed.',
        ),
      ]);
    });

    test('a missing key is not allowed', () {
      final parsing = OptionParsing(const {});

      expect(parsing.choice('value', TestMode.values, (m) => m.json), isNull);
      expect(parsing.issues.single.fieldId, 'value');
    });
  });

  group('issue accumulation', () {
    test('issues keep the call order', () {
      final parsing = OptionParsing(const {});

      parsing.number('first', (v) => v > 0, 'above 0');
      parsing.whole('second', (v) => v >= 0, 'at least 0');
      parsing.choice('third', TestMode.values, (m) => m.json);

      expect(
        [for (final issue in parsing.issues) issue.fieldId],
        ['first', 'second', 'third'],
      );
    });

    test('addIssues appends after the issues already recorded', () {
      final parsing = OptionParsing(const {});

      parsing.number('first', (v) => v > 0, 'above 0');
      parsing.addIssues([
        const ScoringIssue(
          code: 'invalid_option',
          fieldId: 'extra',
          message: 'extra',
        ),
      ]);
      parsing.whole('second', (v) => v >= 0, 'at least 0');

      expect(
        [for (final issue in parsing.issues) issue.fieldId],
        ['first', 'extra', 'second'],
      );
    });

    test('the issues list cannot be mutated by callers', () {
      final parsing = OptionParsing(const {});
      parsing.number('value', (v) => v > 0, 'above 0');

      expect(
        () => parsing.issues.add(const ScoringIssue(code: 'x', message: 'x')),
        throwsUnsupportedError,
      );
    });
  });

  group('throwIfInvalid', () {
    test('throws nothing when no issue was recorded', () {
      final parsing = OptionParsing({'value': 1});
      parsing.number('value', (v) => v > 0, 'above 0');

      expect(parsing.issues, isEmpty);
      expect(parsing.throwIfInvalid, returnsNormally);
    });

    test('throws a ScoringValidationError carrying every issue', () {
      final parsing = OptionParsing(const {});
      parsing.number('first', (v) => v > 0, 'above 0');
      parsing.whole('second', (v) => v >= 0, 'at least 0');

      expect(
        parsing.throwIfInvalid,
        throwsA(
          isA<ScoringValidationError>().having(
            (e) => [for (final issue in e.issues) issue.fieldId],
            'issues',
            ['first', 'second'],
          ),
        ),
      );
    });
  });
}
