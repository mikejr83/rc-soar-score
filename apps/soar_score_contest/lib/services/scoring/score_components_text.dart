import 'package:soar_score_core/soar_score_core.dart';

import '../../l10n/app_localizations.dart';
import '../../l10n/app_localizations_en.dart';
import 'time_entry.dart';

/// One line that says what an official score holds, for the history view:
/// `9:00 · 200 m · Within 1 m · Late landing`.
abstract final class ScoreComponentsText {
  static final AppLocalizations _english = AppLocalizationsEn();

  /// With [attempts] the contest scores attempts, so a score with no values
  /// is a zero the director confirmed and not an empty one.
  ///
  /// The F3L and F5L statuses are named in the language of [words],
  /// English when it is left out.
  static String describe(
    Map<String, Object?> components, {
    List<LandingResult> landings = const [],
    double latePenaltyPoints = 0,
    AppLocalizations? words,
    bool attempts = false,
  }) {
    final texts = words ?? _english;
    final parts = <String>[];
    final times = [
      for (var i = 1; i <= 5; i++)
        if (components['attempt_${i}_time'] case final num seconds) seconds,
    ];
    if (times.isNotEmpty) {
      parts.add(
        [for (final time in times) time == 0 ? '0' : TimeEntry.clock(time)]
            .join(' · '),
      );
    } else if (attempts) {
      parts.add(texts.scoreNoAttempts);
    }
    final time = components['time_flown'];
    if (time is num) parts.add(TimeEntry.clock(time));
    final height = components['launch_height'];
    if (height is num) parts.add('${height.toInt()} m');
    final landing = components['landing'];
    if (landing is String) {
      final match = landings.where((l) => l.entryKey == landing).firstOrNull;
      parts.add(match?.displayValue ?? landing);
    }
    for (final (key, label) in [
      ('late_landing', 'Late landing'),
      ('no_landing_bonus', texts.scoreNoLandingBonus),
      ('motor_restart', 'Motor restart'),
      ('out_of_bounds', 'Out of bounds'),
      ('no_altitude_recorded', 'No altitude recorded'),
      (
        'overflight_gt_one_min',
        'Overflight by more than one minute (zero score)',
      ),
      ('overflight_gt_30s', texts.scoreOverThirty),
      ('limiter_invalid', texts.scoreLimiterInvalid),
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
