import 'dart:math';

import '../../l10n/app_localizations.dart';
import '../../services/flight_time_input.dart';

/// The hint under the time-flown field: how to type a time at the contest's
/// precision, or how the typed time reads once it is valid. With a [maximum]
/// flight time it also says what flying past it costs.
String timeFlownHint(
  AppLocalizations l10n, {
  required int decimals,
  required double? seconds,
  double? maximum,
}) {
  String text(double value) =>
      FlightTimeInput.format(value, decimals: decimals);
  if (seconds != null) {
    final readsAs = l10n.entryTimeReadsAs(text(seconds));
    if (maximum == null || seconds <= maximum) return readsAs;
    // Each second over the maximum is taken off it, never below zero.
    final counted = max(0.0, 2 * maximum - seconds);
    return '$readsAs ${l10n.entryTimePastMaximum(text(maximum), text(counted))}';
  }
  final String howToType;
  if (decimals == 0) {
    howToType = l10n.entryTimeHintWhole;
  } else {
    final digits = '456'.substring(0, decimals);
    howToType = l10n.entryTimeHintDecimals('630.$digits', '6:30.$digits');
  }
  return maximum == null
      ? howToType
      : '$howToType ${l10n.entryTimeMaximum(text(maximum))}';
}

/// Why a typed time cannot be sent although it reads as one: it is not under
/// the [workingTime]. Null when it is, or when either is not known.
String? workingTimeError(
  AppLocalizations l10n, {
  required double? seconds,
  required double? workingTime,
}) => seconds == null || workingTime == null || seconds < workingTime
    ? null
    : l10n.entryTimeNotUnderWorkingTime(
        FlightTimeInput.format(workingTime, decimals: 3),
      );
