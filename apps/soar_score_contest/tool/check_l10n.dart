import 'dart:io';

import 'l10n_project_check.dart';

/// Checks the contest app's translations (see docs/translation-workflow.md).
///
///     dart run tool/check_l10n.dart [--warnings]
///
/// Run from `apps/soar_score_contest` after `dart run smart_arb_translator`.
/// Prints each problem and exits 1 if there is an error. Warnings (a message
/// identical to English) do not fail and are listed only with `--warnings`.
void main(List<String> args) {
  final problems = checkProject(
    l10nDir: Directory('lib/l10n'),
    cacheDir: Directory('lib/l10n_cache'),
  );
  final showWarnings = args.contains('--warnings');
  problems.where((p) => p.isError || showWarnings).forEach(stdout.writeln);
  final errors = problems.where((p) => p.isError).length;
  stdout.writeln('$errors errors, ${problems.length - errors} warnings.');
  exit(errors == 0 ? 0 : 1);
}
