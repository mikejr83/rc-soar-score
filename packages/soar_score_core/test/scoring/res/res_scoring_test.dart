import 'package:soar_score_core/soar_score_core.dart';
import 'package:test/test.dart';

import 'support.dart';

void main() {
  /// Flight points of [seconds] flown with the default options.
  double points(ResProfile profile, num seconds) =>
      profile.calculate({'time_flown': seconds}).flightPoints;

  test('F3L counts a time over 6:00 down from the target', () {
    expect(points(f3l, 0), 0);
    expect(points(f3l, 1), 2);
    expect(points(f3l, 359), 718);
    expect(points(f3l, 360), 720);
    expect(points(f3l, 361), 718);
    // 60, 61 and 90 seconds over: more than a minute is not a zero.
    expect(points(f3l, 420), 600);
    expect(points(f3l, 421), 598);
    expect(points(f3l, 450), 540);
    // The longest time a 9:00 working time allows: 2 * 360 - 539 = 181.
    expect(points(f3l, 539), 362);
  });

  test('F5L counts a time over 6:30 down from the target', () {
    expect(points(f5l, 0), 0);
    expect(points(f5l, 389), 778);
    expect(points(f5l, 390), 780);
    expect(points(f5l, 391), 778);
    // 60, 61 and 70 seconds over.
    expect(points(f5l, 450), 660);
    expect(points(f5l, 451), 658);
    expect(points(f5l, 460), 640);
    // 2 * 390 - 539 = 241.
    expect(points(f5l, 539), 482);
  });

  for (final profile in resProfiles) {
    group(profile.discipline.name.toUpperCase(), () {
      test('a counted time never goes below zero', () {
        final flight = profile.calculate(
          {'time_flown': 250},
          overrides: {'target_time': 100},
          landingBonus: 50,
        );

        expect(flight.outcome, FlightOutcome.scored);
        expect(flight.flightPoints, 0);
        expect(flight.overflightSeconds, 150);
        // The landing bonus still counts.
        expect(flight.rawScore, 50);
      });

      test('a flight more than a minute over the target still scores', () {
        final target = profile.defaultOptions['target_time']! as int;
        final flight = profile.calculate({
          'time_flown': target + 61,
        }, landingBonus: 90);

        expect(flight.outcome, FlightOutcome.scored);
        expect(flight.zeroReasons, isEmpty);
        expect(flight.overflightSeconds, 61);
        expect(flight.rawScore, 2 * (target - 61) + 90);
      });

      test('a late landing keeps the flight points and loses the bonus', () {
        final flight = profile.calculate({
          'time_flown': 300,
          'late_landing': true,
        }, landingBonus: 100);

        expect(flight.outcome, FlightOutcome.scored);
        expect(flight.lateLanding, isTrue);
        expect(flight.flightPoints, 600);
        expect(flight.landingBonus, 0);
        expect(flight.latePenalty, 0);
        expect(flight.rawScore, 600);
      });

      test('no landing bonus keeps the flight points and loses the bonus', () {
        final flight = profile.calculate({
          'time_flown': 300,
          'no_landing_bonus': true,
        }, landingBonus: 100);

        expect(flight.outcome, FlightOutcome.scored);
        expect(flight.lateLanding, isFalse);
        expect(flight.flightPoints, 600);
        expect(flight.landingBonus, 0);
        expect(flight.rawScore, 600);
      });

      test('each zero condition is a forced zero with its reason', () {
        for (final condition in profile.zeroConditions) {
          final flight = profile.calculate({
            'time_flown': 300,
            condition.code: true,
          }, landingBonus: 100);

          expect(flight.outcome, FlightOutcome.zero, reason: condition.code);
          expect(flight.zeroReasons, [condition]);
          expect(flight.flightPoints, 0);
          expect(flight.landingBonus, 0);
          expect(flight.rawScore, 0);
          expect(flight.nonDroppable, isFalse);
        }
      });

      test('a zero condition needs no time', () {
        for (final condition in profile.zeroConditions) {
          expect(profile.calculate({condition.code: true}).zeroReasons, [
            condition,
          ]);
        }
      });

      test('a blank score is an ordinary zero with no reason', () {
        for (final components in [
          const <String, Object?>{},
          const <String, Object?>{'late_landing': true},
        ]) {
          final flight = profile.calculate(components, landingBonus: 50);

          expect(flight.outcome, FlightOutcome.zero);
          expect(flight.zeroReasons, isEmpty);
          expect(flight.lateLanding, isFalse);
          expect(flight.rawScore, 0);
        }
      });

      test('a zero time with a landing scores the landing', () {
        final flight = profile.calculate({'time_flown': 0}, landingBonus: 50);

        expect(flight.outcome, FlightOutcome.scored);
        expect(flight.rawScore, 50);
      });

      test('the flight penalty is taken off, never below zero', () {
        ResFlightResult penalized(int penalty) => profile.calculate({
          'time_flown': 100,
          'flight_penalty': penalty,
        }, landingBonus: 50);

        expect(penalized(30).rawScore, 220);
        expect(penalized(250).rawScore, 0);
        expect(penalized(300).rawScore, 0);
      });

      test('has no height or late penalty', () {
        final flight = profile.calculate({'time_flown': 100});

        expect(flight.heightPenalty, 0);
        expect(flight.latePenalty, 0);
      });

      test('fractional seconds score when the contest allows them', () {
        final flight = profile.calculate(
          {'time_flown': 100.5},
          overrides: {'fractional_seconds': 1},
        );

        expect(flight.flightPoints, 201);
      });
    });
  }
}
