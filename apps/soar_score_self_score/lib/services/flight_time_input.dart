import 'package:soar_score_core/soar_score_core.dart' show AttemptProblemKind;

/// Reads the compact time a pilot types on the entry form.
///
/// `630` is 6:30 and `630.4` is 6:30.4: the digits left of the point are
/// minutes then two-digit seconds, and up to [maxDecimals] fractional digits
/// may follow. A comma works as the decimal separator too, because a phone set
/// to a comma locale may offer no full stop. The contest's time precision
/// decides [maxDecimals]; one place is the default for a flight that does not
/// say.
class FlightTimeInput {
  const FlightTimeInput._(this.seconds, this.error, [this.problem]);

  /// The time in seconds, or null when the text is empty or rejected.
  final double? seconds;

  /// Why the text was rejected, or null when it is empty or valid.
  final String? error;

  /// [error] as a kind, for a form with its own words.
  final AttemptProblemKind? problem;

  bool get isValid => seconds != null;

  /// The fractional digits a time may have when the contest does not say.
  static const defaultDecimals = 1;

  static FlightTimeInput parse(String text, {int decimals = defaultDecimals}) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return const FlightTimeInput._(null, null);
    final match = RegExp(r'^(\d{1,4})(?:[.,](\d+))?$').firstMatch(trimmed);
    if (match == null) {
      return const FlightTimeInput._(
        null,
        'Type the time as digits, for example 630 for 6:30.',
        AttemptProblemKind.unreadable,
      );
    }
    final fraction = match.group(2) ?? '';
    if (fraction.length > decimals) {
      return FlightTimeInput._(
        null,
        decimals == 0
            ? 'This contest times whole seconds, so no decimals.'
            : 'This contest times to $decimals decimal '
                  '${decimals == 1 ? 'place' : 'places'} at most.',
        AttemptProblemKind.tooPrecise,
      );
    }
    final whole = int.parse(match.group(1)!);
    final minutes = whole ~/ 100;
    final secs = whole % 100;
    if (secs > 59) {
      return const FlightTimeInput._(
        null,
        'The last two digits are seconds, so they must be 00 to 59.',
        AttemptProblemKind.secondsTooHigh,
      );
    }
    final scale = _pow10(decimals);
    final units = fraction.isEmpty
        ? 0
        : int.parse(fraction.padRight(decimals, '0'));
    return FlightTimeInput._(minutes * 60 + secs + units / scale, null);
  }

  /// The digits a pilot would type for [seconds]: `630.4` for 6:30.4. The
  /// inverse of [parse], for filling the field with a stored time.
  static String typed(double seconds, {int decimals = defaultDecimals}) {
    final parts = _split(seconds, decimals);
    final whole = parts.minutes * 100 + parts.secs;
    return parts.fraction.isEmpty ? '$whole' : '$whole.${parts.fraction}';
  }

  /// `6:30.4`, or `6:30` when there are no fractional digits.
  static String format(double seconds, {int decimals = defaultDecimals}) {
    final parts = _split(seconds, decimals);
    final base = '${parts.minutes}:${parts.secs.toString().padLeft(2, '0')}';
    return parts.fraction.isEmpty ? base : '$base.${parts.fraction}';
  }

  static int _pow10(int n) {
    var out = 1;
    for (var i = 0; i < n; i++) {
      out *= 10;
    }
    return out;
  }

  /// Minutes, seconds and the fractional digits with trailing zeros dropped.
  static ({int minutes, int secs, String fraction}) _split(
    double seconds,
    int decimals,
  ) {
    final scale = _pow10(decimals);
    final total = (seconds * scale).round();
    final whole = total ~/ scale;
    var fraction = decimals == 0
        ? ''
        : (total % scale).toString().padLeft(decimals, '0');
    fraction = fraction.replaceFirst(RegExp(r'0+$'), '');
    return (minutes: whole ~/ 60, secs: whole % 60, fraction: fraction);
  }
}
