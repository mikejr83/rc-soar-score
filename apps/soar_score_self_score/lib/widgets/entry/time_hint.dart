import '../../l10n/app_localizations.dart';
import '../../services/flight_time_input.dart';

/// The hint under the time-flown field: how to type a time at the contest's
/// precision, or how the typed time reads once it is valid.
String timeFlownHint(
  AppLocalizations l10n, {
  required int decimals,
  required double? seconds,
}) {
  if (seconds != null) {
    return l10n.entryTimeReadsAs(
      FlightTimeInput.format(seconds, decimals: decimals),
    );
  }
  if (decimals == 0) return l10n.entryTimeHintWhole;
  final digits = '456'.substring(0, decimals);
  final read = '6:30.$digits';
  return l10n.entryTimeHintDecimals('630.$digits', read);
}
