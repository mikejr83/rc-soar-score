import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:soar_score_contest/l10n/app_localizations.dart';
import 'package:soar_score_core/soar_score_core.dart';

import '../../tool/l10n_project_check.dart';

/// Guards the files of the translation workflow (docs/translation-workflow.md).
/// Run `dart run tool/check_l10n.dart --warnings` to see the same problems
/// with the warnings.
void main() {
  test('the English sections and every translation are consistent', () {
    final problems = checkProject(
      l10nDir: Directory('lib/l10n'),
      cacheDir: Directory('lib/l10n_cache'),
    );

    expect(
      problems.where((p) => p.isError).map((p) => p.toString()),
      isEmpty,
      reason:
          'Run `dart run smart_arb_translator` and `flutter gen-l10n`, or fix '
          'the message (see docs/translation-workflow.md).',
    );
  });

  test(
    'the app, the preferences and the translations name the same languages',
    () {
      String language(String tag) => tag.split(RegExp('[-_]')).first;

      final app = AppLocalizations.supportedLocales
          .map((locale) => locale.languageCode)
          .toSet();
      final preferences = SupportedLocales.ids.map(language).toSet();
      final files = Directory('lib/l10n')
          .listSync()
          .map((entity) => entity.uri.pathSegments.last)
          .map((name) => RegExp(r'^intl_([A-Za-z]+)\.arb$').firstMatch(name))
          .whereType<RegExpMatch>()
          .map((match) => match.group(1)!)
          .toSet();

      expect(
        app,
        files,
        reason: 'run flutter gen-l10n after adding a language',
      );
      expect(
        preferences,
        files,
        reason:
            'SupportedLocales.ids in soar_score_core lists the languages '
            'a preference may name',
      );
    },
  );
}
