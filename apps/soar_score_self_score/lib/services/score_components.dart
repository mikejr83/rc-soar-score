/// Turns what the pilot typed into the score components the API takes, for
/// F5J, F3J, ALES, Thermal Duration, F3L and F5L (a flag a discipline does not
/// have is simply never set).
/// The keys and the zeroing rules match the director's score entry in the
/// contest app, so both screens store the same thing.
Map<String, Object?> buildScoreComponents({
  required double? seconds,
  required int? height,
  required String? landingId,
  required bool lateLanding,
  required bool motorRestart,
  required bool outOfBounds,
  required bool noAltitude,
  bool overflight = false,
  bool over30Late = false,
  bool limiterInvalid = false,
  bool noLandingBonus = false,
  required int? penalty,
}) {
  final out = <String, Object?>{};
  if (noAltitude) {
    out['no_altitude_recorded'] = true;
  } else if (motorRestart) {
    out['motor_restart'] = true;
  } else if (outOfBounds) {
    out['out_of_bounds'] = true;
  } else if (overflight) {
    out['overflight_gt_one_min'] = true;
  } else if (over30Late) {
    out['overflight_gt_30s'] = true;
  } else if (limiterInvalid) {
    out['limiter_invalid'] = true;
  } else {
    if (seconds != null) {
      out['time_flown'] = seconds == seconds.roundToDouble()
          ? seconds.toInt()
          : seconds;
    }
    if (height != null) out['launch_height'] = height;
    if (lateLanding) {
      out['late_landing'] = true;
    } else if (noLandingBonus) {
      out['no_landing_bonus'] = true;
    } else if (landingId != null) {
      out['landing'] = landingId;
    }
  }
  if (penalty != null && penalty > 0) out['flight_penalty'] = penalty;
  return out;
}
