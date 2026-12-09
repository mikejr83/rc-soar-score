import 'package:intl/intl.dart';

import '../l10n/app_localizations.dart';

/// "Entered by Helper at 10:42 AM": who entered a score and when. [by] is
/// `you` for the person's own entry on their overview (a name otherwise); with
/// [isYou] false that word is just a name. The time is the device's own, which
/// at the field is the contest's. Left out when the server gave none.
String enteredByLabel(
  AppLocalizations l10n,
  String by,
  DateTime? at, {
  bool isYou = true,
}) {
  final time = at == null
      ? null
      : DateFormat.jm(l10n.localeName).format(at.toLocal());
  final you = isYou && by == 'you';
  return switch ((you, time)) {
    (true, null) => l10n.enteredByYou,
    (true, final t?) => l10n.enteredByYouAt(t),
    (false, null) => l10n.scoreEnteredByLine(by),
    (false, final t?) => l10n.enteredByNameAt(by, t),
  };
}
