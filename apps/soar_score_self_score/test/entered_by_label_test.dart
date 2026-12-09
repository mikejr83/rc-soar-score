import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:soar_score_self_score/l10n/app_localizations_en.dart';
import 'package:soar_score_self_score/services/entered_by_label.dart';

void main() {
  setUpAll(() => initializeDateFormatting('en'));

  final l10n = AppLocalizationsEn();
  final at = DateTime(2026, 6, 6, 10, 42);
  // The locale's own spacing before AM or PM differs between ICU versions.
  String time() => DateFormat.jm('en').format(at);

  test('the person\'s own entry says "you"', () {
    expect(enteredByLabel(l10n, 'you', null), 'Entered by you');
    expect(enteredByLabel(l10n, 'you', at), 'Entered by you at ${time()}');
  });

  test('someone else is named, with the time when known', () {
    expect(enteredByLabel(l10n, 'Helper', null), 'Entered by Helper');
    expect(
      enteredByLabel(l10n, 'Helper', at),
      'Entered by Helper at ${time()}',
    );
  });

  test(
    'a name that happens to be "you" is a name when the card is read-only',
    () {
      expect(enteredByLabel(l10n, 'you', null, isYou: false), 'Entered by you');
    },
  );
}
