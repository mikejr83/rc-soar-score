import 'package:soar_score_core/soar_score_core.dart';
import 'package:test/test.dart';

import 'support.dart';

void main() {
  test('F3L has the official defaults', () {
    expect(f3l.discipline, DisciplineType.f3l);
    expect(f3l.rulesVersion, 1);
    expect(f3l.calculationVersion, 'f3l-1');
    expect(f3l.defaultOptions, {
      'target_time': 360,
      'working_time': 540,
      'points_per_second': 2.0,
      'fractional_seconds': 0,
      'group_score_mode': 'Normalized',
      'rounding_mode': 'Round',
      'decimal_places': 0,
    });
  });

  test('F5L has the official defaults', () {
    expect(f5l.discipline, DisciplineType.f5l);
    expect(f5l.rulesVersion, 1);
    expect(f5l.calculationVersion, 'f5l-1');
    expect(f5l.defaultOptions, {
      'target_time': 390,
      'working_time': 540,
      'points_per_second': 2.0,
      'fractional_seconds': 0,
      'group_score_mode': 'Normalized',
      'rounding_mode': 'Round',
      'decimal_places': 0,
    });
  });

  test('the standard registry resolves both', () {
    final registry = ScoringProfileRegistry.standard();

    expect(registry.resolve(DisciplineType.f3l, 1), isA<F3lProfile>());
    expect(registry.resolve(DisciplineType.f5l, 1), isA<F5lProfile>());
  });

  test('only F5L has the launch limiter', () {
    expect(
      [for (final field in f3l.fields) field.id],
      [
        'time_flown',
        'landing',
        'late_landing',
        'no_landing_bonus',
        'out_of_bounds',
        'overflight_gt_30s',
        'flight_penalty',
        'cumulative_penalty',
        'raw_score',
      ],
    );
    expect(
      [for (final field in f5l.fields) field.id],
      [
        'time_flown',
        'landing',
        'late_landing',
        'no_landing_bonus',
        'out_of_bounds',
        'overflight_gt_30s',
        'limiter_invalid',
        'flight_penalty',
        'cumulative_penalty',
        'raw_score',
      ],
    );
    expect(issueCodes(() => f3l.calculate({'limiter_invalid': true})), [
      'unknown_field',
    ]);
  });

  for (final profile in resProfiles) {
    group(profile.discipline.name.toUpperCase(), () {
      List<String> codes(
        Map<String, Object?> components, {
        Map<String, Object?>? overrides,
      }) =>
          issueCodes(() => profile.calculate(components, overrides: overrides));

      test('a time at or above the working time is refused', () {
        expect(codes({'time_flown': 539}), isEmpty);
        expect(codes({'time_flown': 540}), ['out_of_range']);
        expect(codes({'time_flown': 600}), ['out_of_range']);
        // The contest's own working time counts, not the default.
        expect(
          codes({'time_flown': 540}, overrides: {'working_time': 600}),
          isEmpty,
        );
        expect(codes({'time_flown': 480}, overrides: {'working_time': 480}), [
          'out_of_range',
        ]);
      });

      test('a negative or too precise time is refused', () {
        expect(codes({'time_flown': -1}), ['out_of_range']);
        expect(codes({'time_flown': 100.5}), ['too_precise']);
      });

      test('a target above the working time is refused', () {
        List<String> options(int target, int working) => issueCodes(
          () =>
              profile.options({'target_time': target, 'working_time': working}),
        );

        expect(options(539, 540), isEmpty);
        expect(options(540, 540), isEmpty);
        expect(options(541, 540), ['invalid_option']);
      });

      test('simultaneous option issues keep the parse order', () {
        expect(
          issues(
            () => profile.options({
              'target_time': 601,
              'working_time': 600,
              'points_per_second': 0,
            }),
          ),
          [
            ScoringIssue(
              code: 'invalid_option',
              fieldId: 'target_time',
              message: '"target_time" must not be above "working_time".',
            ),
            ScoringIssue(
              code: 'invalid_option',
              fieldId: 'points_per_second',
              message: '"points_per_second" must be above 0.',
            ),
          ],
        );
      });

      test('bad option values are refused', () {
        for (final overrides in <Map<String, Object?>>[
          {'target_time': 0},
          {'working_time': 3600},
          {'points_per_second': 0},
          {'fractional_seconds': 4},
          {'group_score_mode': 'Other'},
          {'rounding_mode': 'Other'},
          {'decimal_places': 4},
        ]) {
          expect(issueCodes(() => profile.options(overrides)), [
            'invalid_option',
          ], reason: '$overrides');
        }
        // The dropped round belongs to the contest, not to the engine.
        expect(
          issueCodes(
            () => profile.options({
              'drop_after_rounds': [5],
            }),
          ),
          ['unknown_option'],
        );
      });

      test('no landing bonus excludes a late landing and every zero', () {
        const noBonus = {'time_flown': 300, 'no_landing_bonus': true};
        expect(codes(noBonus), isEmpty);
        expect(codes({...noBonus, 'late_landing': false}), isEmpty);
        expect(codes({...noBonus, 'late_landing': true}), ['exclusive_status']);
        for (final zero in profile.zeroConditions) {
          expect(codes({...noBonus, zero.code: true}), [
            'exclusive_status',
          ], reason: zero.code);
        }
      });

      test('two zero conditions are refused', () {
        final conditions = profile.zeroConditions;
        for (final a in conditions) {
          for (final b in conditions) {
            if (a == b) continue;
            expect(codes({a.code: true, b.code: true}), [
              'exclusive_status',
            ], reason: '${a.code} and ${b.code}');
          }
        }
      });

      test('a late landing with a zero condition is refused', () {
        for (final condition in profile.zeroConditions) {
          expect(codes({'late_landing': true, condition.code: true}), [
            'exclusive_status',
          ], reason: condition.code);
        }
      });

      test('a flag that is false combines with anything', () {
        expect(
          codes({
            'time_flown': 300,
            'late_landing': true,
            for (final condition in profile.zeroConditions)
              condition.code: false,
          }),
          isEmpty,
        );
      });

      test('fields of other disciplines are unknown', () {
        for (final id in [
          'launch_height',
          'motor_restart',
          'overflight_gt_one_min',
        ]) {
          expect(codes({id: null}), ['unknown_field'], reason: id);
        }
      });

      test('the raw score cannot be submitted', () {
        expect(codes({'raw_score': 100}), ['derived_field']);
      });

      test('a negative penalty or landing bonus is refused', () {
        expect(codes({'flight_penalty': -1}), ['out_of_range']);
        expect(codes({'cumulative_penalty': -1}), ['out_of_range']);
        expect(
          () => profile.calculate({'time_flown': 1}, landingBonus: -1),
          throwsArgumentError,
        );
      });

      test('the entry form offers no motor restart', () {
        expect(profile.entryFormHints(const {}).motorRestartAllowed, isFalse);
        expect(profile.entryFormHints(const {}).timeDecimals, 0);
        expect(
          profile.entryFormHints(const {'fractional_seconds': 2}).timeDecimals,
          2,
        );
      });

      test('the entry form is told the target and the working time', () {
        final official = profile.entryFormHints(const {});
        expect(
          official.targetTimeSeconds,
          profile.discipline == DisciplineType.f3l ? 360 : 390,
        );
        expect(official.workingTimeSeconds, 540);

        final shortened = profile.entryFormHints(const {
          'target_time': 300,
          'working_time': 480,
        });
        expect(shortened.targetTimeSeconds, 300);
        expect(shortened.workingTimeSeconds, 480);
      });
    });
  }
}
