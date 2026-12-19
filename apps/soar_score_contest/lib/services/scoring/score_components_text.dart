import 'package:soar_score_core/soar_score_core.dart';

import 'time_entry.dart';

/// One line that says what an official score holds, for the history view:
/// `9:00 · 200 m · Within 1 m · Late landing`.
abstract final class ScoreComponentsText {
  static String describe(
    Map<String, Object?> components, {
    List<LandingResult> landings = const [],
    double latePenaltyPoints = 0,
  }) {
    final parts = <String>[];
    final time = components['time_flown'];
    if (time is num) parts.add(TimeEntry.clock(time));
    final height = components['launch_height'];
    if (height is num) parts.add('${height.toInt()} m');
    final landing = components['landing'];
    if (landing is String) {
      final match = landings.where((l) => l.entryKey == landing).firstOrNull;
      parts.add(match?.displayValue ?? landing);
    }
    for (final (key, label) in const [
      ('late_landing', 'Late landing'),
      ('motor_restart', 'Motor restart'),
      ('out_of_bounds', 'Out of bounds'),
      ('no_altitude_recorded', 'No altitude recorded'),
      (
        'overflight_gt_one_min',
        'Overflight by more than one minute (zero score)',
      ),
    ]) {
      if (components[key] == true) parts.add(label);
    }
    if (latePenaltyPoints > 0 && F3jProfile.appliesLatePenalty(components)) {
      parts.add('Late landing penalty ${latePenaltyPoints.toInt()}');
    }
    final penalty = components['flight_penalty'];
    if (penalty is num && penalty > 0) parts.add('Penalty ${penalty.toInt()}');
    final cumulative = components['cumulative_penalty'];
    if (cumulative is num) {
      if (cumulative > 0) {
        parts.add('Cumulative penalty ${cumulative.toInt()}');
      } else {
        parts.add('Cumulative penalty removed');
      }
    }
    return parts.isEmpty ? 'Nothing entered' : parts.join(' · ');
  }
}
