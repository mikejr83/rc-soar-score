import 'dart:convert';
import 'dart:io';

import 'l10n_check.dart';

/// The most messages one English section file may hold.
const maxKeysPerSection = 250;

final _sectionFile = RegExp(r'^arb_en_[a-z_]+_\d+\.arb$');
final _intlFile = RegExp(r'^intl_([A-Za-z_]+)\.arb$');

/// A problem found in the files of the translation workflow, with the file it
/// belongs to.
class ProjectProblem {
  const ProjectProblem(this.file, this.problem);

  final String file;
  final ArbProblem problem;

  bool get isError => problem.isError;

  @override
  String toString() => '$file: $problem';
}

/// Checks the whole translation workflow under [l10nDir] (`lib/l10n`) and
/// [cacheDir] (`lib/l10n_cache`), the way docs/translation-workflow.md
/// describes it:
///
/// * the English section files are well formed (size, duplicates,
///   descriptions) and merge to exactly `intl_en.arb`;
/// * the cached copies of the sections match the sections;
/// * every `intl_<lng>.arb` is a clean translation of `intl_en.arb`, with no
///   leaked marker, changed placeholder, broken plural or missing message;
/// * the cached translation of each language holds the same messages as its
///   `intl_<lng>.arb`;
/// * every `@x-translations` pin in a section is what the language holds.
///
/// Whether the generated Dart matches is checked by CI running
/// `flutter gen-l10n`, which this check cannot do.
List<ProjectProblem> checkProject({
  required Directory l10nDir,
  required Directory cacheDir,
}) {
  final problems = <ProjectProblem>[];
  void error(String file, String message) =>
      problems.add(ProjectProblem(file, ArbProblem(message)));

  final sectionsDir = Directory('${l10nDir.path}/arb');
  final sections = <String, Map<String, Object?>>{};
  for (final entity in sectionsDir.listSync().whereType<File>()) {
    final name = entity.uri.pathSegments.last;
    if (!_sectionFile.hasMatch(name)) {
      error(
        'arb/$name',
        'is not named arb_en_<section>_<n>.arb, so the translator ignores it',
      );
      continue;
    }
    sections[name] = parseArb(entity.readAsStringSync());
  }
  if (sections.isEmpty) error('arb', 'has no English section files');

  final merged = <String, Object?>{};
  final owner = <String, String>{};
  for (final MapEntry(key: name, value: section) in sections.entries) {
    final keys = section.keys.where(isMessageKey).toList();
    if (keys.length > maxKeysPerSection) {
      error(
        'arb/$name',
        'has ${keys.length} messages; start a new section file after '
            '$maxKeysPerSection',
      );
    }
    for (final key in keys) {
      if (section[key] is! String) {
        error('arb/$name', '"$key" must be text');
        continue;
      }
      final other = owner[key];
      if (other != null) {
        error('arb/$name', '"$key" is also in $other');
        continue;
      }
      owner[key] = name;
      merged[key] = section[key];
      final meta = section['@$key'];
      if (meta is! Map || '${meta['description'] ?? ''}'.trim().isEmpty) {
        error('arb/$name', '"$key" needs a description for translators');
      }
      if (meta != null) merged['@$key'] = meta;
    }
  }

  final enFile = File('${l10nDir.path}/intl_en.arb');
  if (!enFile.existsSync()) {
    error('intl_en.arb', 'is missing; run smart_arb_translator');
    return problems;
  }
  final english = parseArb(enFile.readAsStringSync());
  for (final key in english.keys.where(isMessageKey)) {
    if (!merged.containsKey(key)) {
      error('intl_en.arb', '"$key" is not in any English section file');
    } else if (english[key] != merged[key] ||
        jsonEncode(english['@$key']) != jsonEncode(merged['@$key'])) {
      error('intl_en.arb', '"$key" differs from its English section file');
    }
  }
  for (final key in merged.keys.where(isMessageKey)) {
    if (!english.containsKey(key)) {
      error('intl_en.arb', '"$key" from ${owner[key]} is missing; rerun');
    }
  }

  // The cached sections are the translator's change-detection baseline.
  final cachedSections = Directory('${cacheDir.path}/arb');
  for (final name in sections.keys) {
    final cached = File('${cachedSections.path}/$name');
    final source = File('${sectionsDir.path}/$name');
    if (!cached.existsSync()) {
      error('l10n_cache/arb/$name', 'is missing; rerun smart_arb_translator');
    } else if (cached.readAsStringSync() != source.readAsStringSync()) {
      error('l10n_cache/arb/$name', 'differs from arb/$name; rerun');
    }
  }

  final locales = [
    for (final file in l10nDir.listSync().whereType<File>())
      if (_intlFile.firstMatch(file.uri.pathSegments.last)?.group(1)
          case final locale? when locale != 'en')
        locale,
  ]..sort();
  for (final locale in locales) {
    final name = 'intl_$locale.arb';
    final translation = parseArb(
      File('${l10nDir.path}/$name').readAsStringSync(),
    );
    for (final problem in checkTranslation(
      source: english,
      translation: translation,
      locale: locale,
      missingIsError: true,
    )) {
      problems.add(ProjectProblem(name, problem));
    }

    final cached = File('${cacheDir.path}/$locale/app_$locale.arb');
    if (!cached.existsSync()) {
      error('l10n_cache/$locale', 'has no app_$locale.arb; rerun');
    } else {
      final cache = parseArb(cached.readAsStringSync());
      for (final key in english.keys.where(isMessageKey)) {
        if (cache[key] != translation[key]) {
          error(
            'l10n_cache/$locale/app_$locale.arb',
            '"$key" differs from $name; rerun smart_arb_translator',
          );
        }
      }
    }

    for (final MapEntry(key: sectionName, value: section) in sections.entries) {
      for (final key in section.keys.where(isMessageKey)) {
        final meta = section['@$key'];
        final pins = meta is Map ? meta['@x-translations'] : null;
        if (pins is Map &&
            pins[locale] is String &&
            pins[locale] != translation[key]) {
          error(
            name,
            '"$key" must be the pinned $locale text from arb/$sectionName',
          );
        }
      }
    }
  }
  return problems;
}
