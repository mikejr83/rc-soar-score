import 'package:flutter_test/flutter_test.dart';
import 'package:soar_score_core/soar_score_core.dart' show f3kTaskCatalogue;
import 'package:soar_score_self_score/models/entry_context.dart';
import 'package:soar_score_self_score/models/round_task.dart';

EntryContext _context({String? taskType, List<String> fieldKeys = const []}) =>
    EntryContext(
      pilotName: 'Alex Rivera',
      round: 1,
      roundCount: 3,
      group: 'A',
      taskType: taskType,
      fieldKeys: fieldKeys,
      landingTable: const [],
    );

void main() {
  group('EntryContext.formSupported', () {
    test('every F5J field the server sends is supported', () {
      expect(
        _context(
          fieldKeys: [
            'time_flown',
            'launch_height',
            'landing',
            'late_landing',
            'motor_restart',
            'out_of_bounds',
            'no_altitude_recorded',
            'flight_penalty',
          ],
        ).formSupported,
        isTrue,
      );
    });

    test('the F3J, ALES and Thermal Duration fields are supported', () {
      for (final keys in [
        ['time_flown', 'landing', 'late_landing', 'out_of_bounds'],
        ['time_flown', 'landing', 'motor_restart', 'overflight_gt_one_min'],
        ['time_flown', 'landing', 'out_of_bounds', 'overflight_gt_one_min'],
      ]) {
        expect(
          _context(fieldKeys: keys).formSupported,
          isTrue,
          reason: '$keys',
        );
      }
    });

    test('the F3L and F5L fields are supported', () {
      const f3l = [
        'time_flown',
        'landing',
        'late_landing',
        'no_landing_bonus',
        'out_of_bounds',
        'overflight_gt_30s',
        'flight_penalty',
      ];
      final f3lContext = _context(fieldKeys: f3l);
      expect(f3lContext.formSupported, isTrue);
      expect(f3lContext.hasOver30Late, isTrue);
      expect(f3lContext.usesLandingZone, isTrue);
      expect(f3lContext.hasLimiterInvalid, isFalse);

      final f5lContext = _context(fieldKeys: [...f3l, 'limiter_invalid']);
      expect(f5lContext.formSupported, isTrue);
      expect(f5lContext.hasLimiterInvalid, isTrue);
      for (final context in [f3lContext, f5lContext]) {
        expect(context.hasNoLandingBonus, isTrue);
        expect(context.hasLaunchHeight, isFalse);
        expect(context.hasMotorRestart, isFalse);
        expect(context.hasNoAltitude, isFalse);
        expect(context.hasOverflight, isFalse);
      }
    });

    test('no field list means the F5J form', () {
      final context = _context();
      expect(context.formSupported, isTrue);
      expect(context.hasLaunchHeight, isTrue);
      expect(context.hasNoLandingBonus, isFalse);
      expect(context.hasNoAltitude, isTrue);
      expect(context.hasOverflight, isFalse);
      expect(context.usesLandingZone, isFalse);
    });

    test('an unknown field is not supported', () {
      expect(
        _context(fieldKeys: ['time_flown', 'no_altitude']).formSupported,
        isFalse,
      );
    });

    test('a named task is not supported', () {
      expect(
        _context(taskType: 'poker', fieldKeys: ['time_flown']).formSupported,
        isFalse,
      );
    });

    test('every task of the catalogue is supported with its own attempts', () {
      expect(f3kTaskCatalogue, hasLength(20));
      for (final task in f3kTaskCatalogue) {
        final context = _context().withTask(RoundTask.ofCode(task.code));
        expect(context.fieldKeys, [
          for (var i = 1; i <= task.attemptCount; i++) 'attempt_${i}_time',
        ]);
        expect(context.formSupported, isTrue, reason: task.code);
        // The review form does not show attempts yet.
        expect(context.reviewSupported, isFalse, reason: task.code);
      }
    });

    test('a task this build has other rules for is not supported', () {
      const keys = ['attempt_1_time', 'attempt_2_time', 'attempt_3_time'];
      EntryContext context(
        String code, {
        int working = 600,
        int most = 200,
        List<String> fieldKeys = keys,
        int? timeDecimals,
      }) => EntryContext(
        pilotName: 'Alex Rivera',
        round: 1,
        roundCount: 3,
        group: 'A',
        task: RoundTask(
          code: code,
          name: 'A task',
          workingTimeSeconds: working,
          attemptCount: 3,
          attemptMaxSeconds: [most, most, most],
        ),
        fieldKeys: fieldKeys,
        timeDecimals: timeDecimals,
        landingTable: const [],
      );
      expect(context('I').formSupported, isTrue);
      expect(context('Z').formSupported, isFalse);
      expect(context('I', working: 420).formSupported, isFalse);
      expect(context('I', most: 180).formSupported, isFalse);
      expect(context('I', timeDecimals: 2).formSupported, isFalse);
      expect(
        context('I', fieldKeys: [...keys, 'flight_penalty']).formSupported,
        isFalse,
      );
      expect(context('I', fieldKeys: keys.sublist(1)).formSupported, isFalse);
    });
  });
}
