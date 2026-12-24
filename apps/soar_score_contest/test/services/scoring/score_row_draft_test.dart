import 'package:flutter_test/flutter_test.dart';
import 'package:soar_score_contest/l10n/app_localizations_en.dart';
import 'package:soar_score_core/soar_score_core.dart';
import 'package:soar_score_contest/services/scoring/score_entry_settings.dart';
import 'package:soar_score_contest/services/scoring/score_row_draft.dart';

final _en = AppLocalizationsEn();

ScoreRowDraft _draft([Map<String, Object?> saved = const {}]) =>
    ScoreRowDraft(settings: const ScoreEntrySettings(), saved: saved);

ScoreRowDraft _thermal([Map<String, Object?> saved = const {}]) =>
    ScoreRowDraft(
      settings: const ScoreEntrySettings(
        disciplineType: DisciplineType.thermalDuration,
      ),
      saved: saved,
    );

ScoreRowDraft _ales([Map<String, Object?> saved = const {}]) => ScoreRowDraft(
  settings: const ScoreEntrySettings(disciplineType: DisciplineType.ales),
  saved: saved,
);

ScoreRowDraft _f3j([Map<String, Object?> saved = const {}]) => ScoreRowDraft(
  settings: const ScoreEntrySettings(disciplineType: DisciplineType.f3j),
  saved: saved,
);

ScoreRowDraft _res(
  DisciplineType type, [
  Map<String, Object?> saved = const {},
]) => ScoreRowDraft(
  settings: ScoreEntrySettings.fromDiscipline(null, disciplineType: type),
  saved: saved,
);

void main() {
  test('builds the request components from typed values', () {
    final d = _draft()
      ..setTime('630')
      ..setHeight('180')
      ..setLanding('within_1m')
      ..setPenalty('20');
    expect(d.components, {
      'time_flown': 390,
      'launch_height': 180,
      'landing': 'within_1m',
      'flight_penalty': 20,
    });
    expect(d.problems, isEmpty);
  });

  test('a saved row reads back as the same text and is not dirty', () {
    // The saved precision is one the contest allows: a 0-decimal contest
    // never stored 390.4, the server validates with the same option.
    final d = ScoreRowDraft(
      settings: const ScoreEntrySettings(timeDecimals: 1),
      saved: {'time_flown': 390.4, 'launch_height': 180},
    );
    expect(d.timeText, '6:30.4');
    expect(d.heightText, '180');
    expect(d.isDirty, isFalse);
    d.setHeight('181');
    expect(d.isDirty, isTrue);
  });

  test('late landing clears the landing and turns it off', () {
    final d = _draft()
      ..setLanding('within_1m')
      ..setLateLanding(true);
    expect(d.landing, isNull);
    expect(d.landingOffReason, contains('Late landing'));
    expect(d.outOfBoundsOffReason, contains('late landing'));
    expect(d.components['late_landing'], true);
  });

  test('out of bounds zeroes time, height and landing', () {
    final d = _draft()
      ..setTime('630')
      ..setHeight('180')
      ..setLanding('within_1m')
      ..setOutOfBounds(true);
    expect(d.timeText, isEmpty);
    expect(d.heightText, isEmpty);
    expect(d.landing, isNull);
    expect(d.measurementsOffReason, 'Scores 0: out of bounds');
    expect(d.components, {'out_of_bounds': true});
    expect(d.motorRestartOffReason, isNotNull);
    expect(d.noAltitudeOffReason, isNotNull);
  });

  test('no altitude recorded switches the other toggles off', () {
    final d = _draft()..setNoAltitude(true);
    expect(d.lateLandingOffReason, isNotNull);
    expect(d.motorRestartOffReason, isNotNull);
    expect(d.outOfBoundsOffReason, isNotNull);
    expect(d.components, {'no_altitude_recorded': true});
  });

  test(
    'a time without a height, and a height without a time, are problems',
    () {
      expect(
        (_draft()..setTime('630')).problems.map((p) => p.field),
        contains('launch_height'),
      );
      expect(
        (_draft()..setHeight('180')).problems.map((p) => p.field),
        contains('time_flown'),
      );
    },
  );

  test('0 m is a problem and is flagged for No altitude recorded', () {
    final d = _draft()
      ..setTime('630')
      ..setHeight('0');
    expect(d.heightZero, isTrue);
    expect(d.problems.map((p) => p.field), contains('launch_height'));
  });

  test('a launch above 300 m asks, and still saves', () {
    final d = _draft()
      ..setTime('630')
      ..setHeight('350');
    expect(d.heightUnusual, isTrue);
    expect(d.problems, isEmpty);
  });

  test('a blank row and a zeroing row need a confirmation', () {
    expect(_draft().needsZeroConfirmation, isTrue);
    expect((_draft()..setMotorRestart(true)).needsZeroConfirmation, isTrue);
    expect(
      (_draft()
            ..setTime('630')
            ..setHeight('180'))
          .needsZeroConfirmation,
      isFalse,
    );
  });

  test('editing after a confirmation asks again', () {
    final d = _draft()
      ..setOutOfBounds(true)
      ..confirmZero();
    expect(d.zeroConfirmed, isTrue);
    d.setPenalty('5');
    expect(d.zeroConfirmed, isFalse);
  });

  test('a late landing with a blank time needs zero confirmation', () {
    for (final d in [_f3j(), _draft()]) {
      d.setLateLanding(true);
      expect(d.needsZeroConfirmation, isTrue);
      expect(d.components, {'late_landing': true});
      d.confirmZero();
      expect(d.zeroConfirmed, isTrue);
      d.setTime('630');
      expect(d.needsZeroConfirmation, isFalse);
      d.setTime('');
      expect(d.needsZeroConfirmation, isTrue);
      expect(d.zeroConfirmed, isFalse);
    }
  });

  test('a landing without a flight time needs zero confirmation', () {
    for (final d in [_f3j(), _draft()]) {
      d.setLanding('points_50');
      expect(d.needsZeroConfirmation, isTrue);
      expect(d.components, {'landing': 'points_50'});
      d.confirmZero();
      expect(d.zeroConfirmed, isTrue);
      d.setTime('630');
      expect(d.needsZeroConfirmation, isFalse);
      d.setTime('');
      expect(d.needsZeroConfirmation, isTrue);
      expect(d.zeroConfirmed, isFalse);
    }
  });

  group('cumulative penalty', () {
    test('is absent, applied or removed by the text', () {
      final draft = _draft({'time_flown': 390, 'launch_height': 180});
      expect(draft.cumulativePenalty, isNull);
      expect(draft.components.containsKey('cumulative_penalty'), isFalse);

      draft.setCumulativePenalty('25');
      expect(draft.cumulativePenalty, 25);
      expect(draft.components['cumulative_penalty'], 25);

      draft.setCumulativePenalty('0');
      expect(draft.cumulativePenalty, 0);
      expect(draft.components['cumulative_penalty'], 0);
    });

    test('reads back from the saved row', () {
      expect(_draft({'cumulative_penalty': 5}).cumulativePenaltyText, '5');
      expect(_draft({'cumulative_penalty': 0}).cumulativePenaltyText, '0');
      expect(
        _draft({
          'time_flown': 390,
          'launch_height': 180,
          'cumulative_penalty': 5,
        }).isDirty,
        isFalse,
      );
    });

    test('a removal from a saved 5 is a change, and saving it keeps it 0', () {
      final d = _draft({
        'time_flown': 390,
        'launch_height': 180,
        'cumulative_penalty': 5,
      });
      d.setCumulativePenalty('0');
      expect(d.isDirty, isTrue);
      expect(d.components['cumulative_penalty'], 0);
      d.resetTo(d.components);
      expect(d.isDirty, isFalse);
    });

    test('empty text stores no key and not a problem, and the row is blank again when nothing else was entered', () {
      final d = _draft({'cumulative_penalty': 5})..setCumulativePenalty('');
      expect(d.components.containsKey('cumulative_penalty'), isFalse);
      expect(
        d.problems.map((p) => p.field),
        isNot(contains('cumulative_penalty')),
      );
      expect(_draft().isBlank, isTrue);
      expect((_draft()..setCumulativePenalty('0')).isBlank, isFalse);
    });

    test('non-numeric or negative text is a problem', () {
      for (final text in ['a lot', '-5', '1.5']) {
        final d = _draft()..setCumulativePenalty(text);
        expect(
          d.problems.map((p) => p.field),
          contains('cumulative_penalty'),
          reason: text,
        );
      }
      expect((_draft()..setCumulativePenalty('0')).problems, isEmpty);
    });

    test('a flight-penalty 0 is still stripped, like before', () {
      expect(
        (_draft()..setPenalty('0')).components.containsKey('flight_penalty'),
        isFalse,
      );
    });
  });

  test('settings follow the contest', () {
    expect(const ScoreEntrySettings().restartsAllowed, isTrue);
    final s = ScoreEntrySettings.fromDiscipline({
      'motor_restart_mode': 'non_droppable',
      'working_time': 480,
    });
    expect(s.restartsNonDroppable, isTrue);
    expect(s.workingTimeSeconds, 480);
    expect(
      ScoreEntrySettings.fromDiscipline({'motor_restart_mode': 'not_allowed'})
          .restartsAllowed,
      isFalse,
    );
  });

  group('Thermal duration (no launch height)', () {
    test('the settings know which disciplines record a height', () {
      expect(const ScoreEntrySettings().hasLaunchHeight, isTrue);
      expect(
        const ScoreEntrySettings(disciplineType: DisciplineType.thermalDuration)
            .hasLaunchHeight,
        isFalse,
      );
    });

    test('does not require a height with a time', () {
      final d = _thermal()..setTime('630');
      expect(d.problems, isEmpty);
      expect(d.problems.map((p) => p.field), isNot(contains('launch_height')));
    });

    test('does not submit a height, even one that was typed', () {
      final d = _thermal()
        ..setTime('630')
        ..setHeight('180');
      expect(d.components, {'time_flown': 390});
      expect(d.problems, isEmpty);
    });

    test('a saved time-only flight reads back and is not dirty', () {
      final d = _thermal({'time_flown': 390});
      expect(d.timeText, '6:30');
      expect(d.heightText, isEmpty);
      expect(d.isDirty, isFalse);
    });
  });

  group('discipline gating', () {
    test('F5J and F3J cap the working time and offer a late landing', () {
      expect(const ScoreEntrySettings().capsWorkingTime, isTrue);
      expect(const ScoreEntrySettings().lateLandingAvailable, isTrue);
      const f3j = ScoreEntrySettings(disciplineType: DisciplineType.f3j);
      expect(f3j.capsWorkingTime, isTrue);
      expect(f3j.lateLandingAvailable, isTrue);
      expect(f3j.motorRestartAvailable, isFalse);
      expect(f3j.overflightAvailable, isFalse);
    });

    test('only F3J deducts a fixed late-landing penalty', () {
      expect(const ScoreEntrySettings().latePenaltyPoints, 0);
      const f3j = ScoreEntrySettings(disciplineType: DisciplineType.f3j);
      expect(f3j.latePenaltyPoints, 30);
      const ales = ScoreEntrySettings(disciplineType: DisciplineType.ales);
      expect(ales.latePenaltyPoints, 0);
      const thermal = ScoreEntrySettings(
        disciplineType: DisciplineType.thermalDuration,
      );
      expect(thermal.latePenaltyPoints, 0);
    });

    test('ALES and Thermal score against a target time', () {
      const ales = ScoreEntrySettings(disciplineType: DisciplineType.ales);
      expect(ales.capsWorkingTime, isFalse);
      expect(ales.lateLandingAvailable, isFalse);
      expect(ales.motorRestartAvailable, isTrue);
      expect(ales.overflightAvailable, isTrue);
      const thermal = ScoreEntrySettings(
        disciplineType: DisciplineType.thermalDuration,
      );
      expect(thermal.capsWorkingTime, isFalse);
      expect(thermal.lateLandingAvailable, isFalse);
      expect(thermal.motorRestartAvailable, isFalse);
      expect(thermal.overflightAvailable, isTrue);
    });

    test('fractional_seconds sets the decimal places, defaulting to none', () {
      expect(
        ScoreEntrySettings.fromDiscipline({'fractional_seconds': 2})
            .timeDecimals,
        2,
      );
      expect(ScoreEntrySettings.fromDiscipline(null).timeDecimals, 0);
      expect(
        ScoreEntrySettings.fromDiscipline({'fractional_seconds': 9})
            .timeDecimals,
        0,
      );
    });

    test('an F3J contest without the key scores one decimal place', () {
      expect(
        ScoreEntrySettings.fromDiscipline(
          {},
          disciplineType: DisciplineType.f3j,
        ).timeDecimals,
        1,
      );
      expect(
        ScoreEntrySettings.fromDiscipline(
          null,
          disciplineType: DisciplineType.f3j,
        ).timeDecimals,
        1,
      );
      final settings = ScoreEntrySettings.fromDiscipline(
        {},
        disciplineType: DisciplineType.f3j,
      );
      final accepted = ScoreRowDraft(settings: settings)..setTime('630.4');
      expect(
        accepted.problems.map((p) => p.field),
        isNot(contains('time_flown')),
      );
      expect(accepted.time.seconds, 390.4);
      final rejected = ScoreRowDraft(settings: settings)..setTime('630.44');
      expect(rejected.problems.map((p) => p.field), contains('time_flown'));
      final reopened = ScoreRowDraft(
        settings: settings,
        saved: const {'time_flown': 390.4},
      );
      expect(reopened.timeText, '6:30.4');
      expect(reopened.problems, isEmpty);
      expect(reopened.isDirty, isFalse);
    });

    test('F5J still defaults to whole seconds', () {
      expect(ScoreEntrySettings.fromDiscipline(null).timeDecimals, 0);
      expect(
        ScoreEntrySettings.fromDiscipline({'fractional_seconds': 2})
            .timeDecimals,
        2,
      );
      expect(
        ScoreEntrySettings.fromDiscipline({'fractional_seconds': 9})
            .timeDecimals,
        0,
      );
    });

    test('an explicit F3J override of zero rejects tenths', () {
      final settings = ScoreEntrySettings.fromDiscipline({
        'fractional_seconds': 0,
      }, disciplineType: DisciplineType.f3j);
      expect(settings.timeDecimals, 0);
      final d = ScoreRowDraft(settings: settings)..setTime('630.4');
      expect(d.problems.map((p) => p.field), contains('time_flown'));
    });

    test('the working-time disciplines also check the contest decimals', () {
      final f3j = ScoreRowDraft(
        settings: const ScoreEntrySettings(
          disciplineType: DisciplineType.f3j,
          timeDecimals: 1,
        ),
      )..setTime('630.444');
      expect(f3j.time.error, contains('at most 1 decimal places'));
      expect(f3j.problems.map((p) => p.field), contains('time_flown'));
      final allowed = ScoreRowDraft(
        settings: const ScoreEntrySettings(
          disciplineType: DisciplineType.f3j,
          timeDecimals: 1,
        ),
      )..setTime('630.4');
      expect(allowed.time.seconds, 390.4);
      expect(allowed.problems, isEmpty);
      // The default F5J setting allows no decimals.
      final strict = ScoreRowDraft(settings: const ScoreEntrySettings())
        ..setTime('630.4');
      expect(strict.problems.map((p) => p.field), contains('time_flown'));
      // The working-time cap still refuses a whole time above it.
      final capped = ScoreRowDraft(
        settings: const ScoreEntrySettings(
          disciplineType: DisciplineType.f3j,
          timeDecimals: 1,
        ),
      )..setTime('1000');
      expect(capped.time.error, contains('longest possible time'));
    });
  });

  group('target-time disciplines', () {
    test('ALES accepts a time past the old working-time cap', () {
      final d = _ales()..setTime('1000');
      expect(d.time.seconds, 600);
      expect(d.problems, isEmpty);
      expect(d.components, {'time_flown': 600});
    });

    test('the decimal places the contest allows are checked', () {
      final strict = ScoreRowDraft(
        settings: const ScoreEntrySettings(
          disciplineType: DisciplineType.ales,
          timeDecimals: 1,
        ),
      )..setTime('630.44');
      expect(strict.problems.map((p) => p.field), contains('time_flown'));
      final loose = ScoreRowDraft(
        settings: const ScoreEntrySettings(
          disciplineType: DisciplineType.ales,
          timeDecimals: 1,
        ),
      )..setTime('630.4');
      expect(loose.problems, isEmpty);
    });
  });

  group('over-flight (ALES and Thermal)', () {
    test('zeroes time and landing and blocks the other statuses', () {
      final d = _ales()
        ..setTime('630')
        ..setLanding('within_1m')
        ..setOverflight(true);
      expect(d.timeText, isEmpty);
      expect(d.landing, isNull);
      expect(
        d.measurementsOffReason,
        'Scores 0: over-flight of more than one minute',
      );
      expect(d.motorRestartOffReason, contains('over-flight'));
      expect(d.outOfBoundsOffReason, contains('over-flight'));
      expect(d.components, {'overflight_gt_one_min': true});
      expect(d.needsZeroConfirmation, isTrue);
    });

    test('suggests it once the time is over a minute past the target', () {
      // Target 10:00 by default. 1100 is 11:00, exactly a minute over.
      expect((_ales()..setTime('1100')).overflightSuggested, isFalse);
      expect((_ales()..setTime('1101')).overflightSuggested, isTrue);
      expect((_thermal()..setTime('1105')).overflightSuggested, isTrue);
      expect((_ales()..setTime('955')).overflightSuggested, isFalse);
      expect(_ales().overflightSuggested, isFalse);
    });

    test('follows the contest target time and stops once it is on', () {
      final d = ScoreRowDraft(
        settings: ScoreEntrySettings.fromDiscipline(const {
          'target_time': 720,
        }, disciplineType: DisciplineType.ales),
        saved: const {},
      )..setTime('1300');
      expect(d.overflightSuggested, isFalse);
      d.setTime('1301');
      expect(d.overflightSuggested, isTrue);
      d.setOverflight(true);
      expect(d.overflightSuggested, isFalse);
    });

    test('is never suggested for F5J or F3J', () {
      expect((_draft()..setTime('1105')).overflightSuggested, isFalse);
      expect((_f3j()..setTime('1105')).overflightSuggested, isFalse);
    });

    test('the other zeroing statuses block it', () {
      final d = _ales()..setOverflight(true);
      expect(d.overflightOffReason, isNull);
      d.setMotorRestart(true);
      expect(d.overflightOffReason, contains('motor restart'));
      final o = _ales()
        ..setOverflight(true)
        ..setOutOfBounds(true);
      expect(o.overflightOffReason, contains('out of bounds'));
      expect(o.components, {'out_of_bounds': true});
    });

    test('a saved over-flight that also holds measurements is not dirty', () {
      final d = _ales({
        'time_flown': 500,
        'landing': 'points_30',
        'overflight_gt_one_min': true,
      });
      expect(d.components, {'overflight_gt_one_min': true});
      expect(d.isDirty, isFalse);
      d.setOverflight(false);
      expect(d.isDirty, isTrue);
    });
  });

  group('F3J', () {
    test('scores time and landing without a height', () {
      final d = _f3j()..setTime('630');
      expect(d.problems, isEmpty);
      expect(d.components, {'time_flown': 390});
    });

    test('still caps the time at the working time', () {
      final d = _f3j()..setTime('1000');
      expect(d.problems.map((p) => p.field), contains('time_flown'));
    });
  });

  for (final flag in [
    'motor_restart',
    'out_of_bounds',
    'no_altitude_recorded',
    'overflight_gt_one_min',
  ]) {
    test('a saved $flag score that also holds measurements is not dirty', () {
      final d = _draft({
        'time_flown': 500,
        'launch_height': 190,
        'landing': 'points_30',
        flag: true,
      });
      expect(d.components, {flag: true});
      expect(d.isDirty, isFalse);
      d.setMotorRestart(false);
      d
        ..setOutOfBounds(false)
        ..setNoAltitude(false)
        ..setOverflight(false);
      expect(d.isDirty, isTrue);
    });
  }

  test('the fields each discipline offers come from its profile', () {
    List<bool> offered(DisciplineType type) {
      final s = ScoreEntrySettings.fromDiscipline(null, disciplineType: type);
      return [
        s.hasLaunchHeight,
        s.capsWorkingTime,
        s.lateLandingAvailable,
        s.noLandingBonusAvailable,
        s.motorRestartAvailable,
        s.overflightAvailable,
        s.overThirtyAvailable,
        s.limiterAvailable,
        s.isRes,
      ];
    }

    const t = true;
    const f = false;
    expect(offered(DisciplineType.f5j), [t, t, t, f, t, f, f, f, f]);
    expect(offered(DisciplineType.f3j), [f, t, t, f, f, f, f, f, f]);
    expect(offered(DisciplineType.ales), [f, f, f, f, t, t, f, f, f]);
    expect(offered(DisciplineType.thermalDuration), [
      f,
      f,
      f,
      f,
      f,
      t,
      f,
      f,
      f,
    ]);
    expect(offered(DisciplineType.f3l), [f, t, t, t, f, f, t, f, t]);
    expect(offered(DisciplineType.f5l), [f, t, t, t, f, f, t, t, t]);
  });

  for (final type in [DisciplineType.f3l, DisciplineType.f5l]) {
    group('${type.name} (RES)', () {
      final zeros = <String, void Function(ScoreRowDraft, bool)>{
        'out_of_bounds': (d, on) => d.setOutOfBounds(on),
        'overflight_gt_30s': (d, on) => d.setOverThirty(on),
        if (type == DisciplineType.f5l)
          'limiter_invalid': (d, on) => d.setLimiterInvalid(on),
      };

      test('the working time defaults to 9:00 and is the only cap', () {
        expect(_res(type).settings.workingTimeSeconds, 540);
        // Past the maximum flight time (6:00 or 6:30) is an ordinary time.
        final over = _res(type)..setTime('730');
        expect(over.problems, isEmpty);
        expect(over.components, {'time_flown': 450});
        expect(over.overflightSuggested, isFalse);
        expect((_res(type)..setTime('859')).problems, isEmpty);
        expect(
          (_res(type)..setTime('900')).problems.single.message,
          startsWith('The longest possible time is 8:59 with a 9:00 working'),
        );
      });

      test('a contest with a shorter working time is capped at that', () {
        final settings = ScoreEntrySettings.fromDiscipline(const {
          'working_time': 420,
        }, disciplineType: type);
        ScoreRowDraft typed(String time) =>
            ScoreRowDraft(settings: settings)..setTime(time);
        expect(typed('659').problems, isEmpty);
        expect(typed('700').problems, hasLength(1));
      });

      test('a late landing keeps the time and clears the landing', () {
        final d = _res(type)
          ..setTime('500')
          ..setLanding('points_96')
          ..setLateLanding(true);
        expect(d.components, {'time_flown': 300, 'late_landing': true});
        expect(d.needsZeroConfirmation, isFalse);
      });

      test('no landing bonus keeps the time and clears the landing', () {
        final d = _res(type)
          ..setTime('555')
          ..setLanding('points_96')
          ..setNoLandingBonus(true);
        const stored = {'time_flown': 355, 'no_landing_bonus': true};
        expect(d.landing, isNull);
        expect(d.landingOffReason, _en.scoreLandingOffNoBonus);
        expect(d.components, stored);
        expect(d.needsZeroConfirmation, isFalse);

        // It reads back, survives a rebase and can be corrected.
        final saved = _res(type, stored);
        expect(saved.noLandingBonus, isTrue);
        expect(saved.isDirty, isFalse);
        d.rebase({'time_flown': 300});
        expect(d.components, stored);
        saved
          ..setNoLandingBonus(false)
          ..setLanding('points_96');
        expect(saved.components, {'time_flown': 355, 'landing': 'points_96'});
      });

      test('no landing bonus without a time needs a confirmed zero', () {
        final d = _res(type)..setNoLandingBonus(true);
        expect(d.isBlank, isFalse);
        expect(d.needsZeroConfirmation, isTrue);
      });

      test('a late landing or a zero condition replaces no landing bonus', () {
        final late = _res(type)
          ..setTime('555')
          ..setNoLandingBonus(true)
          ..setLateLanding(true);
        expect(late.components, {'time_flown': 355, 'late_landing': true});
        expect(late.noLandingBonusOffReasonIn(_en), _en.scoreOffLateLanding);
        for (final MapEntry(key: flag, value: set) in zeros.entries) {
          final d = _res(type)..setNoLandingBonus(true);
          set(d, true);
          expect(d.components, {flag: true});
          expect(
            d.noLandingBonusOffReasonIn(_en),
            startsWith('Off while '),
            reason: flag,
          );
        }
      });

      for (final MapEntry(key: flag, value: set) in zeros.entries) {
        test('$flag clears time, landing and late landing', () {
          final landed = _res(type)
            ..setTime('555')
            ..setLanding('points_96')
            ..setPenalty('10');
          set(landed, true);
          expect(landed.timeText, isEmpty);
          expect(landed.landing, isNull);
          expect(landed.components, {flag: true, 'flight_penalty': 10});
          expect(landed.needsZeroConfirmation, isTrue);

          // It can be chosen while a late landing is on, and clears it.
          final late = _res(type)
            ..setTime('500')
            ..setLateLanding(true);
          expect(late.outOfBoundsOffReason, isNull);
          expect(late.overThirtyOffReasonIn(_en), isNull);
          expect(late.limiterInvalidOffReasonIn(_en), isNull);
          set(late, true);
          expect(late.lateLanding, isFalse);
          expect(late.components, {flag: true});
        });

        test('$flag turns the other conditions off until it is cleared', () {
          final d = _res(type);
          set(d, true);
          expect(d.measurementsOffReason, startsWith('Scores 0: '));
          expect(d.landingOffReason, d.measurementsOffReason);
          expect(d.lateLandingOffReason, startsWith('Off while '));
          final others = {
            'out_of_bounds': d.outOfBoundsOffReason,
            'overflight_gt_30s': d.overThirtyOffReasonIn(_en),
            'limiter_invalid': d.limiterInvalidOffReasonIn(_en),
          };
          expect(others.remove(flag), isNull);
          expect(others.values, everyElement(startsWith('Off while ')));
          set(d, false);
          expect(d.measurementsOffReason, isNull);
          expect(d.lateLandingOffReason, isNull);
          expect(d.isBlank, isTrue);
        });

        test('a saved $flag reads back, and can be corrected', () {
          final d = _res(type, {flag: true});
          expect(d.isDirty, isFalse);
          expect(d.zeroing, isTrue);
          set(d, false);
          d
            ..setTime('555')
            ..setLanding('points_96');
          expect(d.isDirty, isTrue);
          expect(d.components, {'time_flown': 355, 'landing': 'points_96'});
          d.resetTo({flag: true});
          expect(d.components, {flag: true});
        });

        test('rebasing keeps a typed $flag', () {
          final d = _res(type);
          set(d, true);
          d.rebase({'time_flown': 300});
          expect(d.components, {flag: true});
          expect(d.isDirty, isTrue);
        });
      }
    });
  }

  test('a saved late landing that also holds a landing is not dirty', () {
    final d = _draft({
      'time_flown': 599,
      'launch_height': 200,
      'landing': 'points_30',
      'late_landing': true,
    });
    expect(d.isDirty, isFalse);
  });
}
