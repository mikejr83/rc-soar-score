import 'dart:math';

import 'package:soar_score_core/soar_score_core.dart' as core;

/// One flight the demo scores: the discipline's components entered for a
/// slot and, for a corrected score, the wrong entry that came first.
class DemoFlight {
  DemoFlight(this.components, {this.mistaken, this.mistakenReason});

  final Map<String, Object?> components;

  /// The wrong components entered first, then corrected to [components].
  final Map<String, Object?>? mistaken;

  /// The recorded reason that correction was made; `Timer misread` when
  /// [mistaken] is set and no reason is given.
  final String? mistakenReason;

  /// The [discipline]'s flight for slot [index] of round [round] of contest
  /// [contest].
  ///
  /// Mostly ordinary flights with a deterministic spread; the first rounds
  /// also carry the cases a director meets. In F5J: a corrected timer, a
  /// flight penalty, a late landing and a motor restart that scores zero,
  /// plus a cumulative penalty applied in one slot and removed (with a
  /// recorded reason) in another. In ALES: a corrected timer, a flight
  /// penalty, an over-flight of more than a minute past the target and a
  /// motor restart, both of them scoring zero. In F3J: a corrected timer, a
  /// flight penalty, a late landing and an out-of-bounds flight, the last
  /// of them scoring zero, plus a cumulative penalty applied in one slot and
  /// removed (with a recorded reason) in another and a landing re-scored
  /// with a recorded reason. In Thermal: a corrected timer, a flight
  /// penalty, an over-flight deduction just past the target, an over-flight
  /// of more than a minute and an out-of-bounds landing, both scoring zero,
  /// plus a cumulative penalty applied in one slot and removed (with a
  /// recorded reason) in another. In F3L and F5L: a corrected timer, a flight
  /// penalty, a flight far over the maximum flight time that still scores, a
  /// late landing, and each zero condition of the class (out of bounds, over
  /// 30 seconds late and, in F5L, an invalid launch limiter), plus the same
  /// two cumulative penalties.
  static DemoFlight of({
    required core.DisciplineType discipline,
    required int contest,
    required int round,
    required int index,
  }) {
    final random = Random(contest * 10007 + round * 101 + index);
    if (discipline == core.DisciplineType.ales) {
      return _ales(random, round, index);
    }
    if (discipline == core.DisciplineType.f3j) {
      return _f3j(random, round, index);
    }
    if (discipline == core.DisciplineType.thermalDuration) {
      return _thermal(random, round, index);
    }
    if (discipline == core.DisciplineType.f3l) {
      return _res(random, round, index, maximum: 360, limiter: false);
    }
    if (discipline == core.DisciplineType.f5l) {
      return _res(random, round, index, maximum: 390, limiter: true);
    }
    final landing = 50 - 5 * random.nextInt(6);
    final ordinary = <String, Object?>{
      'time_flown': random.nextInt(4) == 0 ? 599 : 420 + random.nextInt(170),
      'launch_height': 170 + random.nextInt(50),
      'landing': 'points_$landing',
    };
    return switch ((round, index)) {
      (1, 0) => DemoFlight(
        {...ordinary, 'time_flown': 585},
        mistaken: {...ordinary, 'time_flown': 358},
      ),
      (1, 1) => DemoFlight({...ordinary, 'flight_penalty': 20}),
      (2, 1) => DemoFlight({
        'time_flown': 599,
        'launch_height': 200,
        'late_landing': true,
      }),
      // A zeroing flight records no time, height or landing, as the entry
      // form would.
      (3, 2) => DemoFlight({'motor_restart': true}),
      // A cumulative penalty applied to one slot, removed from another with a
      // recorded reason. Both in round 4, slots the other cases do not take.
      (4, 0) => DemoFlight({...ordinary, 'cumulative_penalty': 30}),
      (4, 1) => DemoFlight(
        {...ordinary, 'cumulative_penalty': 0},
        mistaken: {...ordinary, 'cumulative_penalty': 50},
        mistakenReason: 'Penalty removed: the timer slip was a misread',
      ),
      _ => DemoFlight(ordinary),
    };
  }

  /// The ALES flight for a slot. The time stays around the 600 second
  /// target, sometimes under it and sometimes slightly over, and the landing
  /// selects its points straight off the standard table.
  static DemoFlight _ales(Random random, int round, int index) {
    final landing = 50 - 5 * random.nextInt(6);
    final ordinary = <String, Object?>{
      'time_flown': 540 + random.nextInt(116),
      'landing': 'points_$landing',
    };
    return switch ((round, index)) {
      (1, 0) => DemoFlight(
        {...ordinary, 'time_flown': 585},
        mistaken: {...ordinary, 'time_flown': 358},
      ),
      (1, 1) => DemoFlight({...ordinary, 'flight_penalty': 20}),
      // A flight more than a minute past the target is a forced zero with
      // the over-flight flag set, as the entry form requires.
      (2, 1) => DemoFlight({'time_flown': 685, 'overflight_gt_one_min': true}),
      // A zeroing flight records no time or landing, as the entry form would.
      (3, 2) => DemoFlight({'motor_restart': true}),
      // An out-of-bounds landing is a forced zero and records no time or
      // landing, as the entry form would.
      (3, 0) => DemoFlight({'out_of_bounds': true}),
      _ => DemoFlight(ordinary),
    };
  }

  /// The Thermal flight for a slot. The time stays around the 600 second
  /// target, sometimes under it and sometimes slightly over, and the landing
  /// selects its points straight off the standard table.
  static DemoFlight _thermal(Random random, int round, int index) {
    final landing = 50 - 5 * random.nextInt(6);
    final ordinary = <String, Object?>{
      'time_flown': 540 + random.nextInt(116),
      'landing': 'points_$landing',
    };
    return switch ((round, index)) {
      (1, 0) => DemoFlight(
        {...ordinary, 'time_flown': 585},
        mistaken: {...ordinary, 'time_flown': 358},
      ),
      (1, 1) => DemoFlight({...ordinary, 'flight_penalty': 20}),
      // A flight slightly past the target loses the over-flight deduction,
      // twice the excess seconds, but still scores.
      (2, 0) => DemoFlight({...ordinary, 'time_flown': 640}),
      // A flight more than a minute past the target is a forced zero with
      // the over-flight flag set, as the entry form requires.
      (2, 1) => DemoFlight({'time_flown': 685, 'overflight_gt_one_min': true}),
      // An out-of-bounds landing is a forced zero and records no time or
      // landing, as the entry form would.
      (3, 0) => DemoFlight({'out_of_bounds': true}),
      // A cumulative penalty applied to one slot, removed from another with a
      // recorded reason. Both in round 3, slots the other cases do not take.
      (3, 1) => DemoFlight({...ordinary, 'cumulative_penalty': 30}),
      (3, 2) => DemoFlight(
        {...ordinary, 'cumulative_penalty': 0},
        mistaken: {...ordinary, 'cumulative_penalty': 50},
        mistakenReason: 'Penalty removed: the timer slip was a misread',
      ),
      _ => DemoFlight(ordinary),
    };
  }

  /// The F3L or F5L flight for a slot. [maximum] is the class's maximum
  /// flight time in seconds and [limiter] whether it checks a launch limiter
  /// (F5L). The time stays around the maximum, and the landing selects its
  /// points straight off the standard table.
  static DemoFlight _res(
    Random random,
    int round,
    int index, {
    required int maximum,
    required bool limiter,
  }) {
    final landing = 100 - 5 * random.nextInt(6);
    final ordinary = <String, Object?>{
      'time_flown': maximum - 60 + random.nextInt(71),
      'landing': 'points_$landing',
    };
    return switch ((round, index)) {
      (1, 0) => DemoFlight(
        {...ordinary, 'time_flown': maximum - 5},
        mistaken: {...ordinary, 'time_flown': maximum - 105},
      ),
      (1, 1) => DemoFlight({...ordinary, 'flight_penalty': 20}),
      // More than a minute over the maximum: the excess is taken off, and the
      // flight still scores. ALES and Thermal Duration make this a zero.
      (2, 0) => DemoFlight({...ordinary, 'time_flown': maximum + 75}),
      // A late landing keeps the flight points and drops the landing bonus;
      // the entry form leaves the landing unselected for it.
      (2, 1) => DemoFlight({'time_flown': maximum - 5, 'late_landing': true}),
      // The rules took the landing bonus away; the flight points stay.
      (2, 2) => DemoFlight({
        'time_flown': maximum - 10,
        'no_landing_bonus': true,
      }),
      // A zero condition records no time or landing, as the entry form would.
      (3, 0) => DemoFlight({'out_of_bounds': true}),
      (3, 1) => DemoFlight({'overflight_gt_30s': true}),
      (3, 2) when limiter => DemoFlight({'limiter_invalid': true}),
      // A cumulative penalty applied to one slot, removed from another with a
      // recorded reason. Both in round 4, slots the other cases do not take.
      (4, 0) => DemoFlight({...ordinary, 'cumulative_penalty': 30}),
      (4, 1) => DemoFlight(
        {...ordinary, 'cumulative_penalty': 0},
        mistaken: {...ordinary, 'cumulative_penalty': 50},
        mistakenReason: 'Penalty removed: the timer slip was a misread',
      ),
      _ => DemoFlight(ordinary),
    };
  }

  /// The F3J flight for a slot. The time stays well under the 600 second
  /// working time, and the landing selects its points straight off the
  /// standard table, whose lowest entry is 30.
  static DemoFlight _f3j(Random random, int round, int index) {
    final landing = 50 - 5 * random.nextInt(5);
    final ordinary = <String, Object?>{
      'time_flown': 420 + random.nextInt(170),
      'landing': 'points_$landing',
    };
    return switch ((round, index)) {
      (1, 0) => DemoFlight(
        {...ordinary, 'time_flown': 585},
        mistaken: {...ordinary, 'time_flown': 358},
      ),
      (1, 1) => DemoFlight({...ordinary, 'flight_penalty': 20}),
      // A late landing keeps the flight points, drops the landing bonus and
      // takes the fixed 30 point penalty; the entry form leaves the landing
      // unselected for it.
      (2, 1) => DemoFlight({'time_flown': 595, 'late_landing': true}),
      // An out-of-bounds flight is a forced zero and records no time or
      // landing, as the entry form would.
      (3, 0) => DemoFlight({'out_of_bounds': true}),
      // A cumulative penalty applied to one slot, removed from another with a
      // recorded reason. Both in round 3, slots the other cases do not take.
      (3, 1) => DemoFlight({...ordinary, 'cumulative_penalty': 30}),
      (3, 2) => DemoFlight(
        {...ordinary, 'cumulative_penalty': 0},
        mistaken: {...ordinary, 'cumulative_penalty': 50},
        mistakenReason: 'Penalty removed: the timer slip was a misread',
      ),
      // A landing re-scored with a recorded reason, in round 4, a slot the
      // other cases do not take.
      (4, 1) => DemoFlight(
        {...ordinary, 'landing': 'points_40'},
        mistaken: {...ordinary, 'landing': 'points_30'},
        mistakenReason:
            'Landing re-scored: the glider touched down in the zone',
      ),
      _ => DemoFlight(ordinary),
    };
  }
}
