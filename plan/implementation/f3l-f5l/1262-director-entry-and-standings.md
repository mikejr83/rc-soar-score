# Plan: #1262 F3L and F5L director score entry, standings and printed reports

Ticket: [#1262](https://github.com/mikejr83/rc-soar-score/issues/1262), part of [#1258](https://github.com/mikejr83/rc-soar-score/issues/1258). Design: [ADR 0008](../../../docs/adr/0008-res-scoring-profiles.md). Rules: [f3l.md](../../business-requirements/disciplines/f3l.md) and [f5l.md](../../business-requirements/disciplines/f5l.md).

## Goal

- The director can enter, correct and clear every F3L and F5L condition, and the scores match the worked examples of the rules documents.
- The form takes its fields from the scoring profile. F3L and F5L show no launch height and no motor restart, and the time is limited by the working time, not by the maximum flight time.
- The standings details have no launch height line for a discipline that records none. ALES and Thermal Duration show an empty one today.
- Score cards and scoring sheets of F3L and F5L say "Out of bounds" where the others say "Over 75 m".

|                 |                                                                      |
| --------------- | -------------------------------------------------------------------- |
| Branch          | `feat/f3l-f5l-1262-director-entry`                                   |
| Branch from     | `feature/f3l-f5l`                                                    |
| Pull request to | `feature/f3l-f5l`                                                    |
| Depends on      | #1259, #1260 and #1261, merged into `feature/f3l-f5l`                |
| Next tickets    | #1263 and later, see [the contract](#contract-for-the-later-tickets) |

### Out of scope

Do not do any of this here, even where it looks unfinished:

- The participant API and the self-scoring app (#1263, #1264), and the public site (#1265).
- New end-to-end journeys and demo contests (#1266). No key, label or route that an existing journey uses changes here, so no journey is edited.
- Translating the English reasons that are inline in `score_row_draft.dart`, `score_components_text.dart` and the column headings of the printed cards and sheets. Only the texts that are new on the screen go into the ARB files.
- New columns on the printed cards and sheets for late landing, over 30 seconds late or launch limiter invalid. F3J has no late landing column either; the timekeeper writes a note.
- The CSV export. It always has a height column, for every discipline, on purpose.
- `README.md`, `PRODUCT.md` and the public site text.

## The rules, in short

| Field                  | Key                 | F3L | F5L | On the form                                                      |
| ---------------------- | ------------------- | --- | --- | ---------------------------------------------------------------- |
| Late landing           | `late_landing`      | Yes | Yes | keeps the time, clears the landing                               |
| Out of bounds          | `out_of_bounds`     | Yes | Yes | zero; "outside the landing zone set by the contest director"     |
| Over 30 seconds late   | `overflight_gt_30s` | Yes | Yes | zero; more than 30 seconds after the end of the **working time** |
| Launch limiter invalid | `limiter_invalid`   | No  | Yes | zero                                                             |

- Only one zero condition at a time, and never together with a late landing. The service refuses both combinations.
- So a zero condition can be turned on while a late landing is on, and it clears the time, the landing and the late landing. The other zero conditions are off until it is turned off. F3J and F5J keep their behavior: there a late landing blocks out of bounds.
- A zero must be confirmed before the row can be saved, as for every discipline.
- With a working time of 9:00, 8:59 is accepted and 9:00 is refused. 7:30 is an ordinary time in both classes: it loses points and gets no warning.

## How to work through this plan

1. Do the steps in order. Each step has everything it needs.
2. All paths are relative to the repository root. Run a command from the repository root unless the step says otherwise. Commands are for Bash (Git Bash on Windows).
3. Do not type the **Create** and **Edit** blocks. A script from step 1 applies all blocks of one step. It writes nothing unless every text to find occurs exactly once.
4. If the script prints `NOTHING WAS CHANGED. STOP AND REPORT.`, do that. Do not make the edit by hand. The heading `Over 75 m` in `card_columns.dart` has a special space in it, so typing it yourself does not work.
5. Run the script once for each step. A second run of the same step reports an error, which is correct.
6. Do not change a test or an expected number to make a test pass.
7. Never edit a file in `lib/l10n_cache`, an `intl_*.arb` file or an `app_localizations*.dart` file by hand. Commands write them.

## Before you start

```bash
git status --short
git fetch origin
git switch -c feat/f3l-f5l-1262-director-entry feature/f3l-f5l
git grep -n "f3l => SystemDisciplineProfiles.f3lId" -- apps/soar_score_contest/lib
git grep -c "overflight_gt_30s" -- packages/soar_score_core/lib/scoring/res/res_zero_reason.dart
git grep -n "isF3j: facts.disciplineLabel" -- apps/soar_score_contest/lib
git grep -n "scoreOverThirty" -- apps/soar_score_contest/lib
```

Expected, in order: nothing; no error from the next two; one line; a line that ends with `:1`; one line; nothing.

**Stop and report** if any of these differs. If the fourth check finds nothing, #1261 is not merged yet or your `feature/f3l-f5l` is old.

```bash
flutter pub get
git status --short
```

`flutter pub get`, `dart run` and `flutter test` can change files that do not belong to this ticket. Whenever one of these shows up in `git status`, restore it:

```bash
git checkout -- pubspec.lock apps/soar_score_contest/windows/flutter apps/soar_score_self_score/lib/l10n
```

## Step 1: create the script

Create the file `.dart_tool/apply_plan.dart` with this content. The folder is ignored by Git, so the script is never committed.

```dart
import 'dart:io';

/// Applies the "#### Create" and "#### Edit" blocks of one section of a plan.
///
/// Usage: dart run .dart_tool/apply_plan.dart PLAN "Step 2"
///
/// Nothing is written unless every text to find occurs exactly once.
void main(List<String> args) {
  final lines = File(args[0]).readAsLinesSync();
  final files = <String, String>{};
  final windows = <String>{};
  final problems = <String>[];
  String? mode;
  String? path;
  String? find;
  var inSection = false;
  var blocks = 0;

  String read(String path) => files[path] ??= () {
    final text = File(path).readAsStringSync();
    if (text.contains('\r\n')) windows.add(path);
    return text.replaceAll('\r\n', '\n');
  }();

  for (var i = 0; i < lines.length; i++) {
    final line = lines[i];
    final fence = RegExp('^`{3,}').stringMatch(line);
    if (fence != null) {
      final end = lines.indexOf(fence, i + 1);
      final text = lines.sublist(i + 1, end).join('\n');
      i = end;
      if (!inSection || path == null) continue;
      if (mode == 'Create') {
        files[path] = '$text\n';
        blocks++;
        mode = null;
      } else if (mode == 'Find') {
        find = text;
      } else if (mode == 'Replace') {
        final before = read(path);
        final count = find!.allMatches(before).length;
        if (count != 1) {
          problems.add('$path: found $count times:\n$find');
        } else if (text.contains(find) && before.contains(text)) {
          problems.add('$path: already changed:\n$find');
        } else {
          files[path] = before.replaceFirst(find, text);
        }
        blocks++;
        mode = null;
      }
      continue;
    }
    if (line.startsWith('## ')) {
      inSection = line.startsWith('## ${args[1]}:');
      path = null;
    }
    final heading = RegExp(r'^#### (Create|Edit) `(.+)`$').firstMatch(line);
    if (heading != null) {
      mode = heading[1];
      path = heading[2];
    } else if (line == 'Find:') {
      mode = 'Find';
    } else if (line == 'Replace with:') {
      mode = 'Replace';
    }
  }

  if (problems.isNotEmpty || blocks == 0) {
    stdout.writeln('NOTHING WAS CHANGED. STOP AND REPORT.');
    problems.forEach(stdout.writeln);
    exitCode = 1;
    return;
  }
  files.forEach((path, text) {
    File(path)
      ..parent.createSync(recursive: true)
      ..writeAsStringSync(
        windows.contains(path) ? text.replaceAll('\n', '\r\n') : text,
      );
    stdout.writeln('wrote $path');
  });
  stdout.writeln('$blocks blocks applied to ${files.length} files.');
}
```

There is nothing to run yet.

## Step 2: the texts

11 new texts, in all five languages:

| Key                        | English                                                                |
| -------------------------- | ---------------------------------------------------------------------- |
| `scoreOutOfBoundsZoneNote` | Landed outside the landing zone set by the contest director. Scores 0. |
| `scoreOverThirty`          | Over 30 seconds late                                                   |
| `scoreOverThirtyNote`      | Landed more than 30 seconds after the working time ended. Scores 0.    |
| `scoreLimiterInvalid`      | Launch limiter invalid                                                 |
| `scoreLimiterInvalidNote`  | The logger settings differed from the required ones. Scores 0.         |
| `scoreFlagOverThirty`      | Over 30 s late                                                         |
| `scoreFlagLimiterInvalid`  | Limiter invalid                                                        |
| `scoreZeroOverThirty`      | Scores 0: over 30 seconds late                                         |
| `scoreZeroLimiterInvalid`  | Scores 0: launch limiter invalid                                       |
| `scoreOffOverThirty`       | Off while over 30 seconds late is on                                   |
| `scoreOffLimiterInvalid`   | Off while launch limiter invalid is on                                 |

```bash
dart run .dart_tool/apply_plan.dart plan/implementation/f3l-f5l/1262-director-entry-and-standings.md "Step 2"
```

Expected last line: `1 blocks applied to 1 files.`

#### Edit `apps/soar_score_contest/lib/l10n/arb/arb_en_scoring_2.arb`

Find:

```text
    "description": "Zero-confirmation note when landing points are selected and the flight time is blank."
```

Replace with:

```text
    "description": "Zero-confirmation note when landing points are selected and the flight time is blank."
  },
  "scoreOutOfBoundsZoneNote": "Landed outside the landing zone set by the contest director. Scores 0.",
  "@scoreOutOfBoundsZoneNote": {
    "description": "Note under the Out of bounds toggle in an F3L or F5L contest, where the contest director sets the landing zone.",
    "x-translations": {
      "de": "Außerhalb der vom Wettbewerbsleiter festgelegten Landezone gelandet. Ergibt 0 Punkte.",
      "es": "Aterrizó fuera de la zona de aterrizaje fijada por el director del concurso. Puntúa 0.",
      "fr": "Atterri hors de la zone d'atterrissage fixée par le directeur du concours. Score : 0.",
      "it": "Atterrato fuori dalla zona di atterraggio stabilita dal direttore di gara. Punteggio 0."
    }
  },
  "scoreOverThirty": "Over 30 seconds late",
  "@scoreOverThirty": {
    "description": "Toggle label of an F3L or F5L flight that landed more than 30 seconds after the working time ended, which scores 0.",
    "x-translations": {
      "de": "Mehr als 30 Sekunden zu spät",
      "es": "Más de 30 segundos tarde",
      "fr": "Plus de 30 secondes de retard",
      "it": "Oltre 30 secondi di ritardo"
    }
  },
  "scoreOverThirtyNote": "Landed more than 30 seconds after the working time ended. Scores 0.",
  "@scoreOverThirtyNote": {
    "description": "Note under the Over 30 seconds late toggle.",
    "x-translations": {
      "de": "Mehr als 30 Sekunden nach dem Ende der Arbeitszeit gelandet. Ergibt 0 Punkte.",
      "es": "Aterrizó más de 30 segundos después del final del tiempo de trabajo. Puntúa 0.",
      "fr": "Atterri plus de 30 secondes après la fin du temps de travail. Score : 0.",
      "it": "Atterrato oltre 30 secondi dopo la fine del tempo di lavoro. Punteggio 0."
    }
  },
  "scoreLimiterInvalid": "Launch limiter invalid",
  "@scoreLimiterInvalid": {
    "description": "Toggle label of an F5L flight whose launch limiter (the logger that stops the motor) was not set as required, which scores 0.",
    "x-translations": {
      "de": "Startbegrenzer ungültig",
      "es": "Limitador de lanzamiento no válido",
      "fr": "Limiteur de lancement non valide",
      "it": "Limitatore di lancio non valido"
    }
  },
  "scoreLimiterInvalidNote": "The logger settings differed from the required ones. Scores 0.",
  "@scoreLimiterInvalidNote": {
    "description": "Note under the Launch limiter invalid toggle.",
    "x-translations": {
      "de": "Die Einstellungen des Loggers wichen von den vorgeschriebenen ab. Ergibt 0 Punkte.",
      "es": "Los ajustes del registrador no eran los exigidos. Puntúa 0.",
      "fr": "Les réglages de l'enregistreur différaient de ceux exigés. Score : 0.",
      "it": "Le impostazioni del logger erano diverse da quelle richieste. Punteggio 0."
    }
  },
  "scoreFlagOverThirty": "Over 30 s late",
  "@scoreFlagOverThirty": {
    "description": "Status chip of an F3L or F5L flight that landed more than 30 seconds after the working time ended.",
    "x-translations": {
      "de": "Über 30 s zu spät",
      "es": "Más de 30 s tarde",
      "fr": "Plus de 30 s de retard",
      "it": "Oltre 30 s di ritardo"
    }
  },
  "scoreFlagLimiterInvalid": "Limiter invalid",
  "@scoreFlagLimiterInvalid": {
    "description": "Status chip of an F5L flight with an invalid launch limiter.",
    "x-translations": {
      "de": "Begrenzer ungültig",
      "es": "Limitador no válido",
      "fr": "Limiteur non valide",
      "it": "Limitatore non valido"
    }
  },
  "scoreZeroOverThirty": "Scores 0: over 30 seconds late",
  "@scoreZeroOverThirty": {
    "description": "Why time and landing cannot be entered while Over 30 seconds late is on.",
    "x-translations": {
      "de": "Ergibt 0: mehr als 30 Sekunden zu spät",
      "es": "Puntúa 0: más de 30 segundos tarde",
      "fr": "Score 0 : plus de 30 secondes de retard",
      "it": "Punteggio 0: oltre 30 secondi di ritardo"
    }
  },
  "scoreZeroLimiterInvalid": "Scores 0: launch limiter invalid",
  "@scoreZeroLimiterInvalid": {
    "description": "Why time and landing cannot be entered while Launch limiter invalid is on.",
    "x-translations": {
      "de": "Ergibt 0: Startbegrenzer ungültig",
      "es": "Puntúa 0: limitador de lanzamiento no válido",
      "fr": "Score 0 : limiteur de lancement non valide",
      "it": "Punteggio 0: limitatore di lancio non valido"
    }
  },
  "scoreOffOverThirty": "Off while over 30 seconds late is on",
  "@scoreOffOverThirty": {
    "description": "Why another toggle cannot be turned on while Over 30 seconds late is on.",
    "x-translations": {
      "de": "Aus, solange „Mehr als 30 Sekunden zu spät“ aktiv ist",
      "es": "Desactivado mientras «Más de 30 segundos tarde» está activo",
      "fr": "Désactivé tant que « Plus de 30 secondes de retard » est actif",
      "it": "Disattivato mentre «Oltre 30 secondi di ritardo» è attivo"
    }
  },
  "scoreOffLimiterInvalid": "Off while launch limiter invalid is on",
  "@scoreOffLimiterInvalid": {
    "description": "Why another toggle cannot be turned on while Launch limiter invalid is on.",
    "x-translations": {
      "de": "Aus, solange „Startbegrenzer ungültig“ aktiv ist",
      "es": "Desactivado mientras «Limitador de lanzamiento no válido» está activo",
      "fr": "Désactivé tant que « Limiteur de lancement non valide » est actif",
      "it": "Disattivato mentre «Limitatore di lancio non valido» è attivo"
    }
```

Now write the translation files and the Dart code from it. The first command is one long line:

```bash
cd apps/soar_score_contest
dart run smart_arb_translator --source_file arb_en_scoring_2.arb --key scoreOutOfBoundsZoneNote --key scoreOverThirty --key scoreOverThirtyNote --key scoreLimiterInvalid --key scoreLimiterInvalidNote --key scoreFlagOverThirty --key scoreFlagLimiterInvalid --key scoreZeroOverThirty --key scoreZeroLimiterInvalid --key scoreOffOverThirty --key scoreOffLimiterInvalid --local_llm_url http://127.0.0.1:1/
flutter gen-l10n
dart run tool/check_l10n.dart
cd ../..
git checkout -- pubspec.lock
```

Expected: `Translations created`; a line that ends with `0 errors, ` and a number of warnings.

About the translator command:

- It needs no language model, no network and no key. The four translations are in the `x-translations` of each text. The address with port 1 makes sure that no model is used: a text without a translation stops the command with a connection error.
- Keep `--source_file` and every `--key`. Without them the command also tries to translate older texts and stops halfway.
- It writes the files of `lib/l10n` and `lib/l10n_cache` in a new order, so a diff of thousands of lines is normal. Only these 11 texts are new, and no older text changes.
- On Windows, `git add` later warns that LF will be replaced by CRLF in these files. That is harmless.
- Nothing stays untranslated. No native speaker has read the German, Spanish, French and Italian texts; write that in the pull request.

If the command stops halfway, run `git checkout -- apps/soar_score_contest/lib/l10n_cache` and the same for `intl_*.arb`, and then stop and report.

## Step 3: the score form

```bash
dart run .dart_tool/apply_plan.dart plan/implementation/f3l-f5l/1262-director-entry-and-standings.md "Step 3"
```

Expected last line: `36 blocks applied to 9 files.`

What it does:

- `score_entry_settings.dart` asks the scoring profile which fields exist, instead of naming disciplines. F5J, F3J, ALES and Thermal Duration get the same answers as before; a test checks all six.
- `score_row_draft.dart` gets the two new conditions. The methods that end in `In(words)` give a reason in the language of the app; the old getters without `In` still answer in English.
- `score_check.dart` does not check the time of a zero, and `score_components_text.dart` names the new conditions in the history, the review and the conflicts.
- The panel shows the two new switches, and the row shows their chips.

#### Edit `apps/soar_score_contest/lib/services/scoring/score_check.dart`

Find:

```dart
        c['overflight_gt_one_min'] == true;
```

Replace with:

```dart
        c['overflight_gt_one_min'] == true ||
        c['overflight_gt_30s'] == true ||
        c['limiter_invalid'] == true;
```

#### Edit `apps/soar_score_contest/lib/services/scoring/score_components_text.dart`

Find:

```dart
import 'package:soar_score_core/soar_score_core.dart';

import 'time_entry.dart';
```

Replace with:

```dart
import 'package:soar_score_core/soar_score_core.dart';

import '../../l10n/app_localizations.dart';
import '../../l10n/app_localizations_en.dart';
import 'time_entry.dart';
```

Find:

```dart
abstract final class ScoreComponentsText {
```

Replace with:

```dart
abstract final class ScoreComponentsText {
  static final AppLocalizations _english = AppLocalizationsEn();

  /// The F3L and F5L zero conditions are named in the language of [words],
  /// English when it is left out.
```

Find:

```dart
  }) {
```

Replace with:

```dart
    AppLocalizations? words,
  }) {
    final texts = words ?? _english;
```

Find:

```dart
    for (final (key, label) in const [
```

Replace with:

```dart
    for (final (key, label) in [
```

Find:

```dart
      ),
```

Replace with:

```dart
      ),
      ('overflight_gt_30s', texts.scoreOverThirty),
      ('limiter_invalid', texts.scoreLimiterInvalid),
```

#### Edit `apps/soar_score_contest/lib/services/scoring/score_entry_settings.dart`

Find:

```dart
      workingTimeSeconds: time is num && time > 0 ? time.toInt() : 600,
```

Replace with:

```dart
      workingTimeSeconds: time is num && time > 0
          ? time.toInt()
          : _profileWorkingTime(disciplineType),
```

Find:

```dart
  }

  /// The discipline profile's official default for the `fractional_seconds`
```

Replace with:

```dart
  }

  /// The scoring profile of each duration discipline. F3K ships none yet.
  static final Map<DisciplineType, DurationScoringProfile> _profiles = {
    for (final profile in ScoringProfileRegistry.standard().profiles)
      if (profile is DurationScoringProfile) profile.discipline: profile,
  };

  /// The keys of the score fields each discipline's profile has.
  static final Map<DisciplineType, Set<String>> _scoreFields = {
    for (final MapEntry(key: type, value: profile) in _profiles.entries)
      type: {for (final field in profile.fields) field.id},
  };

  /// The discipline profile's official default for the `fractional_seconds`
```

Find:

```dart
    final defaults = switch (disciplineType) {
      DisciplineType.f3j => F3jProfile().defaultOptions,
      DisciplineType.f5j => F5jProfile().defaultOptions,
      DisciplineType.ales => AlesProfile().defaultOptions,
      DisciplineType.thermalDuration => ThermalProfile().defaultOptions,
      DisciplineType.f3l => F3lProfile().defaultOptions,
      DisciplineType.f5l => F5lProfile().defaultOptions,
      DisciplineType.f3k => const <String, Object?>{},
    };
    final decimals = defaults['fractional_seconds'];
    return decimals is int && decimals >= 0 && decimals <= 3 ? decimals : 0;
  }
```

Replace with:

```dart
    final decimals =
        _profiles[disciplineType]?.defaultOptions['fractional_seconds'];
    return decimals is int && decimals >= 0 && decimals <= 3 ? decimals : 0;
  }

  /// The discipline profile's default working time in seconds, used when the
  /// contest's stored options omit it. ALES and Thermal have no working time
  /// and never read it.
  static int _profileWorkingTime(DisciplineType disciplineType) {
    final time = _profiles[disciplineType]?.defaultOptions['working_time'];
    return time is num ? time.toInt() : 600;
  }

  bool _hasField(String key) =>
      _scoreFields[disciplineType]?.contains(key) ?? false;
```

Find:

```dart
  bool get hasLaunchHeight => disciplineType == DisciplineType.f5j;

  /// Whether the time field is capped at the working time. F5J and F3J score
  /// against a working time a flight may not reach; ALES and Thermal score
  /// against a target time and allow any length, an over-flight being its own
  /// status.
  bool get capsWorkingTime =>
      disciplineType == DisciplineType.f5j ||
      disciplineType == DisciplineType.f3j;

  /// Whether the form offers a late landing. F5J and F3J score one; ALES and
  /// Thermal have no such concept.
  bool get lateLandingAvailable =>
      disciplineType == DisciplineType.f5j ||
      disciplineType == DisciplineType.f3j;
```

Replace with:

```dart
  bool get hasLaunchHeight => _hasField('launch_height');

  /// Whether the time field is capped at the working time, which is when the
  /// profile has one. F5J, F3J, F3L and F5L flights may not reach it; for F3L
  /// and F5L the maximum flight time is no cap, a longer flight only loses
  /// points. ALES and Thermal score against a target time and allow any
  /// length, an over-flight being its own status.
  bool get capsWorkingTime =>
      _profiles[disciplineType]?.defaultOptions.containsKey('working_time') ??
      false;

  /// Whether the form offers a late landing. ALES and Thermal have no such
  /// concept.
  bool get lateLandingAvailable => _hasField('late_landing');
```

Find:

```dart
  /// Whether the form offers a motor restart. F5J and ALES have one; F3J is
  /// glide-only and Thermal has no engine.
  bool get motorRestartAvailable =>
      disciplineType == DisciplineType.f5j ||
      disciplineType == DisciplineType.ales;
```

Replace with:

```dart
  /// Whether the form offers a motor restart. F5J and ALES have one.
  bool get motorRestartAvailable => _hasField('motor_restart');
```

Find:

```dart
  bool get overflightAvailable =>
      disciplineType == DisciplineType.ales ||
      disciplineType == DisciplineType.thermalDuration;
```

Replace with:

```dart
  bool get overflightAvailable => _hasField('overflight_gt_one_min');

  /// Whether the form offers "over 30 seconds late", the zero of a flight
  /// that landed more than 30 seconds after the working time ended (F3L and
  /// F5L).
  bool get overThirtyAvailable => _hasField('overflight_gt_30s');

  /// Whether the form offers "launch limiter invalid" (F5L).
  bool get limiterAvailable => _hasField('limiter_invalid');

  /// Whether the contest is F3L or F5L. There out of bounds is outside the
  /// landing zone the contest director set, not a fixed 75 m, and a zero
  /// condition replaces a late landing instead of being blocked by it.
  bool get isRes =>
      disciplineType == DisciplineType.f3l ||
      disciplineType == DisciplineType.f5l;
```

#### Edit `apps/soar_score_contest/lib/services/scoring/score_row_draft.dart`

Find:

```dart
import 'package:flutter/foundation.dart';

import 'score_entry_settings.dart';
```

Replace with:

```dart
import 'package:flutter/foundation.dart';

import '../../l10n/app_localizations.dart';
import '../../l10n/app_localizations_en.dart';
import 'score_entry_settings.dart';
```

Find:

```dart
  bool overflight = false;
```

Replace with:

```dart
  bool overflight = false;

  /// Over 30 seconds late (F3L and F5L).
  bool overThirty = false;

  /// Launch limiter invalid (F5L).
  bool limiterInvalid = false;
```

Find:

```dart
    overflight = saved['overflight_gt_one_min'] == true;
```

Replace with:

```dart
    overflight = saved['overflight_gt_one_min'] == true;
    overThirty = saved['overflight_gt_30s'] == true;
    limiterInvalid = saved['limiter_invalid'] == true;
```

Find:

```dart
    overflight,
```

Replace with:

```dart
    overflight,
    overThirty,
    limiterInvalid,
```

Find:

```dart
  /// Motor restart, out of bounds, no altitude recorded or an over-flight of
  /// more than a minute: the flight scores zero and time, height and landing
  /// are not entered.
  bool get zeroing => motorRestart || outOfBounds || noAltitude || overflight;

  /// Why time and height are off, or null when they can be typed.
  String? get measurementsOffReason {
```

Replace with:

```dart
  /// Motor restart, out of bounds, no altitude recorded, an over-flight of
  /// more than a minute, over 30 seconds late or an invalid launch limiter:
  /// the flight scores zero and time, height and landing are not entered.
  bool get zeroing =>
      motorRestart ||
      outOfBounds ||
      noAltitude ||
      overflight ||
      overThirty ||
      limiterInvalid;

  static final AppLocalizations _english = AppLocalizationsEn();

  /// Why time and height are off, or null when they can be typed. In English;
  /// a widget asks [measurementsOffReasonIn] for the app's language.
  String? get measurementsOffReason => measurementsOffReasonIn(_english);

  /// [measurementsOffReason], with the F3L and F5L reasons from [words].
  String? measurementsOffReasonIn(AppLocalizations words) {
```

Find:

```dart
    if (overflight) return 'Scores 0: over-flight of more than one minute';
```

Replace with:

```dart
    if (overflight) return 'Scores 0: over-flight of more than one minute';
    if (overThirty) return words.scoreZeroOverThirty;
    if (limiterInvalid) return words.scoreZeroLimiterInvalid;
```

Find:

```dart
  String? get landingOffReason {
    if (measurementsOffReason != null) return measurementsOffReason;
```

Replace with:

```dart
  String? get landingOffReason => landingOffReasonIn(_english);

  /// [landingOffReason], with the F3L and F5L reasons from [words].
  String? landingOffReasonIn(AppLocalizations words) {
    if (zeroing) return measurementsOffReasonIn(words);
```

Find:

```dart
  String? get lateLandingOffReason {
    if (noAltitude) return 'Off while no altitude is recorded';
    if (outOfBounds) return 'Off while out of bounds is on';
```

Replace with:

```dart
  String? get lateLandingOffReason => lateLandingOffReasonIn(_english);

  /// [lateLandingOffReason], with the F3L and F5L reasons from [words].
  String? lateLandingOffReasonIn(AppLocalizations words) {
    if (noAltitude) return 'Off while no altitude is recorded';
    if (outOfBounds) return 'Off while out of bounds is on';
    if (overThirty) return words.scoreOffOverThirty;
    if (limiterInvalid) return words.scoreOffLimiterInvalid;
    return null;
  }

  /// Why "over 30 seconds late" is off, or null when it can be turned on. A
  /// late landing does not block it: choosing a zero condition clears it.
  String? overThirtyOffReasonIn(AppLocalizations words) {
    if (outOfBounds) return 'Off while out of bounds is on';
    if (limiterInvalid) return words.scoreOffLimiterInvalid;
    return null;
  }

  /// Why "launch limiter invalid" is off, or null when it can be turned on.
  String? limiterInvalidOffReasonIn(AppLocalizations words) {
    if (outOfBounds) return 'Off while out of bounds is on';
    if (overThirty) return words.scoreOffOverThirty;
```

Find:

```dart
  String? get outOfBoundsOffReason {
    if (noAltitude) return 'Off while no altitude is recorded';
    if (motorRestart) return 'Off while motor restart is on';
    if (lateLanding) return 'Off while late landing is on';
    if (overflight) return 'Off while over-flight is on';
```

Replace with:

```dart
  String? get outOfBoundsOffReason => outOfBoundsOffReasonIn(_english);

  /// [outOfBoundsOffReason], with the F3L and F5L reasons from [words].
  String? outOfBoundsOffReasonIn(AppLocalizations words) {
    if (noAltitude) return 'Off while no altitude is recorded';
    if (motorRestart) return 'Off while motor restart is on';
    if (lateLanding && !settings.isRes) return 'Off while late landing is on';
    if (overflight) return 'Off while over-flight is on';
    if (overThirty) return words.scoreOffOverThirty;
    if (limiterInvalid) return words.scoreOffLimiterInvalid;
```

Find:

```dart
  }

  void confirmZero() {
```

Replace with:

```dart
  }

  void setOverThirty(bool on) {
    overThirty = on;
    if (on) _zeroMeasurements();
    _changed();
  }

  void setLimiterInvalid(bool on) {
    limiterInvalid = on;
    if (on) _zeroMeasurements();
    _changed();
  }

  void confirmZero() {
```

Find:

```dart
      out['overflight_gt_one_min'] = true;
```

Replace with:

```dart
      out['overflight_gt_one_min'] = true;
    } else if (overThirty) {
      out['overflight_gt_30s'] = true;
    } else if (limiterInvalid) {
      out['limiter_invalid'] = true;
```

Find:

```dart
      'overflight_gt_one_min',
```

Replace with:

```dart
      'overflight_gt_one_min',
      'overflight_gt_30s',
      'limiter_invalid',
```

Find:

```dart
      overflight = d.overflight,
```

Replace with:

```dart
      overflight = d.overflight,
      overThirty = d.overThirty,
      limiterInvalid = d.limiterInvalid,
```

Find:

```dart
  final bool overflight;
```

Replace with:

```dart
  final bool overflight;
  final bool overThirty;
  final bool limiterInvalid;
```

Find:

```dart
    d.overflight = overflight;
```

Replace with:

```dart
    d.overflight = overflight;
    d.overThirty = overThirty;
    d.limiterInvalid = limiterInvalid;
```

#### Edit `apps/soar_score_contest/lib/widgets/scoring/review_decision_dialog.dart`

Find:

```dart
      latePenaltyPoints: widget.latePenaltyPoints,
    );
```

Replace with:

```dart
      latePenaltyPoints: widget.latePenaltyPoints,
      words: words,
    );
```

Find:

```dart
            latePenaltyPoints: widget.latePenaltyPoints,
```

Replace with:

```dart
            latePenaltyPoints: widget.latePenaltyPoints,
            words: words,
```

#### Edit `apps/soar_score_contest/lib/widgets/scoring/score_entry_panel.dart`

Find:

```dart
    final landingReason = draft.landingOffReason;
```

Replace with:

```dart
    final landingReason = draft.landingOffReasonIn(words);
```

Find:

```dart
                  draft.lateLandingOffReason,
```

Replace with:

```dart
                  draft.lateLandingOffReasonIn(words),
```

Find:

```dart
                draft.outOfBoundsOffReason,
                words.scoreOutOfBoundsNote,
                draft.setOutOfBounds,
              ),
```

Replace with:

```dart
                draft.outOfBoundsOffReasonIn(words),
                settings.isRes
                    ? words.scoreOutOfBoundsZoneNote
                    : words.scoreOutOfBoundsNote,
                draft.setOutOfBounds,
              ),
              if (settings.overThirtyAvailable)
                toggle(
                  'over30',
                  words.scoreOverThirty,
                  draft.overThirty,
                  draft.overThirtyOffReasonIn(words),
                  words.scoreOverThirtyNote,
                  draft.setOverThirty,
                ),
              if (settings.limiterAvailable)
                toggle(
                  'limiter',
                  words.scoreLimiterInvalid,
                  draft.limiterInvalid,
                  draft.limiterInvalidOffReasonIn(words),
                  words.scoreLimiterInvalidNote,
                  draft.setLimiterInvalid,
                ),
```

#### Edit `apps/soar_score_contest/lib/widgets/scoring/score_history_dialog.dart`

Find:

```dart
                latePenaltyPoints: latePenaltyPoints,
              ),
```

Replace with:

```dart
                latePenaltyPoints: latePenaltyPoints,
                words: words,
              ),
```

#### Edit `apps/soar_score_contest/lib/widgets/scoring/score_row_tile.dart`

Find:

```dart
      if (d.overflight) (Icons.flight, words.scoreFlagOverflight),
```

Replace with:

```dart
      if (d.overflight) (Icons.flight, words.scoreFlagOverflight),
      if (d.overThirty) (Icons.alarm_off, words.scoreFlagOverThirty),
      if (d.limiterInvalid) (Icons.power_off, words.scoreFlagLimiterInvalid),
```

#### Edit `apps/soar_score_contest/lib/widgets/scoring/submission_conflicts_panel.dart`

Find:

```dart
      latePenaltyPoints: latePenaltyPoints,
    );
```

Replace with:

```dart
      latePenaltyPoints: latePenaltyPoints,
      words: words,
    );
```

Find:

```dart
                        latePenaltyPoints: latePenaltyPoints,
```

Replace with:

```dart
                        latePenaltyPoints: latePenaltyPoints,
                        words: words,
```

Check:

```bash
cd apps/soar_score_contest
dart format lib/services lib/widgets
flutter analyze --fatal-infos lib
cd ../..
```

Expected: `0 changed`, then `No issues found!`.

## Step 4: standings, score cards and scoring sheets

```bash
dart run .dart_tool/apply_plan.dart plan/implementation/f3l-f5l/1262-director-entry-and-standings.md "Step 4"
```

Expected last line: `16 blocks applied to 8 files.`

What it does: `isF3j` becomes `hasHeight`, which is true for F5J and for a contest without a known discipline. ALES, Thermal Duration, F3L and F5L then get the two detail lines and the shorter rows that F3J already has. The cards and the sheet get the heading "Out of bounds" for F3L and F5L. The column holds the same `out_of_bounds` tick, so its id stays `over75`.

#### Edit `apps/soar_score_contest/lib/services/reports/pilot_cards/card_columns.dart`

Find:

```dart
  /// A real tick box: Over 75 m, motor restart.
```

Replace with:

```dart
  /// A real tick box: Over 75 m or Out of bounds, motor restart.
```

Find:

```dart
  static const withRestart = {'F5J', 'ALES'};

  /// The columns for [discipline] (`F5J`, `F3J`, ...; an unknown one counts as
```

Replace with:

```dart
  static const withRestart = {'F5J', 'ALES'};

  /// The disciplines where out of bounds is outside the landing zone the
  /// contest director set, so "Over 75 m" would be wrong.
  static const withLandingZone = {'F3L', 'F5L'};

  /// The columns for [discipline] (`F5J`, `F3J`, ...; an unknown one counts as
```

Find:

```dart
      const CardColumn(
        CardField.over75,
        'Over 75 m',
```

Replace with:

```dart
      CardColumn(
        CardField.over75,
        withLandingZone.contains(label) ? 'Out of bounds' : 'Over 75 m',
```

#### Edit `apps/soar_score_contest/lib/services/reports/scoring_sheet/scoring_sheet_columns.dart`

Find:

```dart
      const ScoringSheetColumn(
        ScoringSheetColumnId.over75,
        ['Over', '75 m'],
```

Replace with:

```dart
      ScoringSheetColumn(
        ScoringSheetColumnId.over75,
        CardColumns.withLandingZone.contains(label)
            ? const ['Out of', 'bounds']
            : const ['Over', '75 m'],
```

#### Edit `apps/soar_score_contest/lib/services/reports/standings/standings_key.dart`

Find:

```dart
        table.isF3j
            ? l10n.standingsKeyFlightDetails
            : l10n.standingsKeyFlightDetailsHeight,
```

Replace with:

```dart
        table.hasHeight
            ? l10n.standingsKeyFlightDetailsHeight
            : l10n.standingsKeyFlightDetails,
```

#### Edit `apps/soar_score_contest/lib/services/reports/standings/standings_layout.dart`

Find:

```dart
    required bool isF3j,
```

Replace with:

```dart
    required bool hasHeight,
```

Find:

```dart
        ? (isF3j ? detailRowF3j : detailRowF5j)
```

Replace with:

```dart
        ? (hasHeight ? detailRowF5j : detailRowF3j)
```

#### Edit `apps/soar_score_contest/lib/services/reports/standings/standings_table.dart`

Find:

```dart
import '../../../l10n/app_localizations.dart';
```

Replace with:

```dart
import '../../../l10n/app_localizations.dart';
import '../pilot_cards/card_columns.dart';
```

Find:

```dart
    required this.isF3j,
```

Replace with:

```dart
    required this.hasHeight,
```

Find:

```dart
      isF3j: facts.disciplineLabel == 'F3J',
```

Replace with:

```dart
      hasHeight: hasLaunchHeight(facts.disciplineLabel),
```

Find:

```dart
  /// F3J records no launch height, so its detail lines are two.
  final bool isF3j;

  /// The Flight details labels, in line order.
  List<String> detailLabels(AppLocalizations l10n) => isF3j
      ? [l10n.standingsDetailTime, l10n.standingsDetailLanding]
      : [
          l10n.standingsDetailTime,
          l10n.standingsDetailLanding,
          l10n.standingsDetailHeight,
        ];
```

Replace with:

```dart
  /// Whether the discipline records a launch height, the third detail line.
  /// Only F5J does, so the others have two lines.
  final bool hasHeight;

  /// Whether a contest of [disciplineLabel] records a launch height. A contest
  /// whose discipline is not known (null) counts as F5J, so a recorded height
  /// is never hidden.
  static bool hasLaunchHeight(String? disciplineLabel) =>
      disciplineLabel == null ||
      CardColumns.withHeight.contains(disciplineLabel.toUpperCase());

  /// The Flight details labels, in line order.
  List<String> detailLabels(AppLocalizations l10n) => [
    l10n.standingsDetailTime,
    l10n.standingsDetailLanding,
    if (hasHeight) l10n.standingsDetailHeight,
  ];
```

Find:

```dart
    return lines.take(isF3j ? 2 : 3).toList();
```

Replace with:

```dart
    return lines.take(hasHeight ? 3 : 2).toList();
```

#### Edit `apps/soar_score_contest/lib/widgets/reports/standings/standings_controls.dart`

Find:

```dart
import '../../../services/reports/standings/standings_options.dart';
```

Replace with:

```dart
import '../../../services/reports/standings/standings_options.dart';
import '../../../services/reports/standings/standings_table.dart';
```

Find:

```dart
          help: facts.disciplineLabel == 'F3J'
              ? l10n.standingsFlightDetailsF3J
              : l10n.standingsFlightDetailsF5J,
```

Replace with:

```dart
          help: StandingsTable.hasLaunchHeight(facts.disciplineLabel)
              ? l10n.standingsFlightDetailsF5J
              : l10n.standingsFlightDetailsF3J,
```

#### Edit `apps/soar_score_contest/lib/widgets/reports/standings/standings_report.dart`

Find:

```dart
      isF3j: table.isF3j,
```

Replace with:

```dart
      hasHeight: table.hasHeight,
```

#### Edit `apps/soar_score_contest/lib/widgets/reports/standings/standings_table_view.dart`

Find:

```dart
        ? (table.isF3j
              ? StandingsLayout.detailRowF3j
              : StandingsLayout.detailRowF5j)
```

Replace with:

```dart
        ? (table.hasHeight
              ? StandingsLayout.detailRowF5j
              : StandingsLayout.detailRowF3j)
```

Check:

```bash
cd apps/soar_score_contest
dart format lib/services lib/widgets
flutter analyze --fatal-infos lib
cd ../..
```

Expected: `0 changed`, then `No issues found!`. The tests do not compile until step 5.

## Step 5: the tests

```bash
dart run .dart_tool/apply_plan.dart plan/implementation/f3l-f5l/1262-director-entry-and-standings.md "Step 5"
```

Expected last line: `22 blocks applied to 12 files.`

#### Create `apps/soar_score_contest/test/pages/scoring_res_test.dart`

```dart
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soar_score_core/soar_score_core.dart';
import 'package:soar_score_contest/l10n/app_localizations_en.dart';

import '../support/scoring_test_support.dart';

/// The Scoring page of an F3L and an F5L contest (#1262): the statuses each
/// offers, the time it accepts, and that every condition can be entered,
/// corrected and cleared.

final _l10n = AppLocalizationsEn();
final _first = scoringAssignmentId(1, 1);
final _id = _first.value;

Finder _key(String key) => find.byKey(ValueKey(key));
Finder _field(String name) => _key('score-$name-$_id');

String _text(WidgetTester tester, String field) =>
    tester.widget<TextField>(_field(field)).controller!.text;

Future<void> _tap(WidgetTester tester, String name) async {
  await tester.ensureVisible(_field(name));
  await tester.tap(_field(name));
  await tester.pumpAndSettle();
}

Future<void> _type(WidgetTester tester, String field, String text) async {
  await tester.enterText(_field(field), text);
  await tester.pump();
}

Future<void> _land(WidgetTester tester) async {
  await tester.tap(_key('score-landing-$_id-within_1m'));
  await tester.pump();
}

/// Opens the first pilot's row, holding [saved] when it is given.
Future<ScoringServer> _open(
  WidgetTester tester,
  Id profile, {
  Map<String, Object?>? saved,
}) async {
  final server = ScoringServer(disciplineProfileId: profile);
  if (saved != null) server.seedScore(_first, saved);
  await pumpScoringPage(tester, server, round: 1, group: 1);
  await _tap(tester, 'row');
  return server;
}

void main() {
  for (final (name, profile, zeros) in [
    (
      'F3L',
      SystemDisciplineProfiles.f3lId,
      {'oob': 'out_of_bounds', 'over30': 'overflight_gt_30s'},
    ),
    (
      'F5L',
      SystemDisciplineProfiles.f5lId,
      {
        'oob': 'out_of_bounds',
        'over30': 'overflight_gt_30s',
        'limiter': 'limiter_invalid',
      },
    ),
  ]) {
    group(name, () {
      testWidgets('offers the statuses of its rules and no others', (
        tester,
      ) async {
        await _open(tester, profile);

        for (final toggle in ['late', ...zeros.keys]) {
          expect(_field(toggle), findsOneWidget, reason: toggle);
        }
        for (final toggle in ['height', 'restart', 'noalt', 'overflight']) {
          expect(_field(toggle), findsNothing, reason: toggle);
        }
        expect(
          _field('limiter'),
          name == 'F5L' ? findsOneWidget : findsNothing,
        );
        expect(find.text(_l10n.scoreOutOfBoundsZoneNote), findsOneWidget);
        expect(find.textContaining('75 m'), findsNothing);
        expect(find.text('Launch height'), findsNothing);
      });

      testWidgets('accepts a time up to the working time', (tester) async {
        final server = await _open(tester, profile);

        await _type(tester, 'time', '900');
        expect(_key('score-time-error'), findsOneWidget);
        expect(tester.widget<FilledButton>(_field('save')).onPressed, isNull);

        // Past the maximum flight time, and still an ordinary flight.
        await _type(tester, 'time', '730');
        expect(_key('score-time-error'), findsNothing);
        await _land(tester);
        await _tap(tester, 'save');
        expect(server.entries.single['components'], {
          'time_flown': 450,
          'landing': 'within_1m',
        });
      });

      testWidgets('a late landing saves the time without a landing', (
        tester,
      ) async {
        final server = await _open(tester, profile);
        await _type(tester, 'time', '500');
        await _land(tester);
        await _tap(tester, 'late');
        await _tap(tester, 'save');
        expect(server.entries.single['components'], {
          'time_flown': 300,
          'late_landing': true,
        });
      });

      for (final MapEntry(key: toggle, value: flag) in zeros.entries) {
        testWidgets('$flag replaces time and a late landing, and saves', (
          tester,
        ) async {
          final server = await _open(tester, profile);
          await _type(tester, 'time', '500');
          await _tap(tester, 'late');
          await _tap(tester, toggle);

          expect(_text(tester, 'time'), isEmpty);
          expect(tester.widget<TextField>(_field('time')).enabled, isFalse);
          expect(
            tester.widget<FilledButton>(_field('save')).onPressed,
            isNull,
            reason: 'the zero must be confirmed first',
          );
          await _tap(tester, 'confirm-zero');
          await _tap(tester, 'save');
          expect(server.entries.single['components'], {flag: true});
        });

        testWidgets('a saved $flag is corrected to a flown time', (
          tester,
        ) async {
          final server = await _open(tester, profile, saved: {flag: true});
          await _tap(tester, toggle);
          await _type(tester, 'time', '555');
          await _land(tester);
          await _tap(tester, 'save');

          expect(server.entries.single['base_score_revision'], 1);
          expect(server.entries.single['components'], {
            'time_flown': 355,
            'landing': 'within_1m',
          });
        });
      }

      testWidgets('one zero condition turns the others off', (tester) async {
        await _open(tester, profile);
        await _tap(tester, 'over30');
        expect(
          find.text(_l10n.scoreOffOverThirty),
          // Late landing and out of bounds, and the limiter in F5L.
          findsNWidgets(name == 'F5L' ? 3 : 2),
        );
        expect(find.text(_l10n.scoreZeroOverThirty), findsOneWidget);
        expect(find.text(_l10n.scoreFlagOverThirty), findsOneWidget);
      });
    });
  }

  testWidgets('the F5L limiter shows its own reasons and chip', (tester) async {
    await _open(tester, SystemDisciplineProfiles.f5lId);
    await _tap(tester, 'limiter');
    expect(find.text(_l10n.scoreOffLimiterInvalid), findsNWidgets(3));
    expect(find.text(_l10n.scoreZeroLimiterInvalid), findsOneWidget);
    expect(find.text(_l10n.scoreFlagLimiterInvalid), findsOneWidget);
  });

  testWidgets('F3J keeps the 75 m note', (tester) async {
    await _open(tester, SystemDisciplineProfiles.f3jId);
    expect(find.text(_l10n.scoreOutOfBoundsNote), findsOneWidget);
    expect(find.text(_l10n.scoreOutOfBoundsZoneNote), findsNothing);
  });
}
```

#### Create `apps/soar_score_contest/test/server/res_scoring_embedded_test.dart`

```dart
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:soar_score_api/soar_score_api.dart';
import 'package:soar_score_contest/server/embedded_server.dart';
import 'package:soar_score_contest/services/scoring/score_entry_settings.dart';
import 'package:soar_score_contest/services/scoring/score_row_draft.dart';
import 'package:soar_score_core/soar_score_core.dart';

/// One pilot of a worked example: what the director does on the form, and the
/// group score the rules document works out.
typedef _Flight = ({void Function(ScoreRowDraft form) enter, double score});

/// The worked examples of plan/business-requirements/disciplines/f3l.md and
/// f5l.md, typed in the score form and stored by the real server.
void main() {
  late Directory tempDir;
  late EmbeddedServer server;
  late ApiClient client;

  setUp(() async {
    tempDir = Directory.systemTemp.createTempSync('soar_score_res');
    server = await startEmbeddedServer('${tempDir.path}/soar_score.db');
    client = ApiClient(
      baseUrl: server.baseUrl,
      tokenProvider: () async => server.secret,
    );
  });

  tearDown(() async {
    client.close();
    await server.close();
    tempDir.deleteSync(recursive: true);
  });

  /// A running contest of [pilots] pilots in one group of one round.
  Future<(Id, List<MatrixAssignment>)> contestOf(Id profile, int pilots) async {
    final contestId = Id.create();
    await client.createContest(
      CreateContestRequest(
        id: contestId,
        name: 'RES Open',
        startDateTime: DateTime.utc(2026, 10, 17, 14),
        endDateTime: DateTime.utc(2026, 10, 18, 22),
        timezone: 'America/Denver',
      ),
    );
    await client.saveConfiguration(
      contestId,
      SaveConfigurationRequest(
        baseRevisionNumber: 0,
        disciplineProfileId: profile,
        config: ContestConfig(core: const {}, discipline: const {}),
        landingTableId: SystemLandingTables.resStandardId,
      ),
    );
    for (var n = 1; n <= pilots; n++) {
      final participant = await client.createParticipant(
        CreateParticipantRequest(
          id: Id.create(),
          firstName: 'Pilot$n',
          lastName: 'Test',
        ),
      );
      await client.addParticipation(
        contestId,
        AddParticipationRequest(
          id: Id.create(),
          participantProfileId: participant.id,
        ),
      );
    }
    final drawn = await client.drawMatrix(
      contestId,
      DrawMatrixRequest(id: Id.create(), rounds: 1, groupsPerRound: 1),
    );
    return (contestId, drawn.assignments);
  }

  void Function(ScoreRowDraft) fly(String time, int points) =>
      (form) => form
        ..setTime(time)
        ..setLanding('points_$points');

  for (final (type, profile, flights) in <(DisciplineType, Id, List<_Flight>)>[
    (
      DisciplineType.f3l,
      SystemDisciplineProfiles.f3lId,
      [
        (enter: fly('5:55', 96), score: 993),
        (enter: fly('6:04', 100), score: 1000),
        (enter: fly('6:00', 85), score: 991),
        (
          enter: (form) => form
            ..setTime('5:00')
            ..setLateLanding(true),
          score: 739,
        ),
        (enter: fly('7:30', 90), score: 776),
        (enter: (form) => form.setOutOfBounds(true), score: 0),
        (enter: (form) => form.setOverThirty(true), score: 0),
      ],
    ),
    (
      DisciplineType.f5l,
      SystemDisciplineProfiles.f5lId,
      [
        (enter: fly('6:30', 99), score: 1000),
        (enter: fly('6:37', 91), score: 975),
        (enter: fly('6:12', 100), score: 960),
        (enter: (form) => form.setLimiterInvalid(true), score: 0),
      ],
    ),
  ]) {
    test('the ${type.name.toUpperCase()} worked examples', () async {
      final (contestId, slots) = await contestOf(profile, flights.length);
      final settings = ScoreEntrySettings.fromDiscipline(
        const {},
        disciplineType: type,
      );
      for (final (i, flight) in flights.indexed) {
        final form = ScoreRowDraft(settings: settings);
        flight.enter(form);
        expect(form.problems, isEmpty);
        await client.enterScore(
          contestId,
          slots[i].id,
          EnterScoreRequest(
            clientMutationId: Id.create().value,
            baseScoreRevision: 0,
            components: form.components,
          ),
        );
      }

      final results = await client.roundResults(contestId, 1);
      final scores = {
        for (final f in results.flights)
          f.result.contestParticipationId: f.result.groupScore,
      };
      expect(
        [for (final slot in slots) scores[slot.contestParticipationId]],
        [for (final flight in flights) flight.score],
      );
    });
  }
}
```

#### Edit `apps/soar_score_contest/test/services/reports/pilot_cards/card_sizing_test.dart`

Find:

```dart
    });

    test('lanes and motor restart appear only when the contest uses them', () {
```

Replace with:

```dart
    });

    test('F3L and F5L name out of bounds, not 75 m', () {
      for (final discipline in ['F3L', 'F5L']) {
        expect(titles(discipline: discipline), [
          'Round',
          'Group',
          'Lane',
          'Time',
          'Landing',
          'Out of bounds',
          'Penalty',
          'Timer',
          'Validated',
        ]);
      }
    });

    test('lanes and motor restart appear only when the contest uses them', () {
```

#### Edit `apps/soar_score_contest/test/services/reports/scoring_sheet/scoring_sheet_columns_test.dart`

Find:

```dart
      expect(ids, contains(ScoringSheetColumnId.over75));
```

Replace with:

```dart
      expect(ids, contains(ScoringSheetColumnId.over75));
    });

    test('F3L and F5L name out of bounds, not 75 m', () {
      List<String> title(String discipline) =>
          _columns(discipline)
              .firstWhere((c) => c.id == ScoringSheetColumnId.over75)
              .title;
      expect(title('F3J'), ['Over', '75 m']);
      for (final discipline in ['F3L', 'F5L']) {
        expect(title(discipline), ['Out of', 'bounds']);
        final ids = _ids(discipline);
        expect(ids, isNot(contains(ScoringSheetColumnId.height)));
        expect(ids, isNot(contains(ScoringSheetColumnId.restart)));
      }
```

#### Edit `apps/soar_score_contest/test/services/reports/standings/standings_layout_test.dart`

Find:

```dart
    bool f3j = false,
```

Replace with:

```dart
    bool hasHeight = true,
```

Find:

```dart
    isF3j: f3j,
```

Replace with:

```dart
    hasHeight: hasHeight,
```

Find:

```dart
    test('F3J detail rows are shorter than F5J', () {
      final f5j = plan(options({'det': '1'}), rows: 40).pages.first.pilotEnd;
      final f3j = plan(
        options({'det': '1'}),
        rows: 40,
        f3j: true,
      ).pages.first.pilotEnd;
      expect(f3j, greaterThan(f5j));
```

Replace with:

```dart
    test('detail rows without a height are shorter', () {
      final withHeight = plan(
        options({'det': '1'}),
        rows: 40,
      ).pages.first.pilotEnd;
      final without = plan(
        options({'det': '1'}),
        rows: 40,
        hasHeight: false,
      ).pages.first.pilotEnd;
      expect(without, greaterThan(withHeight));
```

#### Edit `apps/soar_score_contest/test/services/reports/standings/standings_table_test.dart`

Find:

```dart
      expect(table.detailLines(null), ['—', '—', '—']);
    });
  });
```

Replace with:

```dart
      expect(table.detailLines(null), ['—', '—', '—']);
    });

    test('only F5J has a launch height line', () {
      for (final (id, height) in [
        (SystemDisciplineProfiles.f5jId, true),
        (SystemDisciplineProfiles.f3jId, false),
        (SystemDisciplineProfiles.alesId, false),
        (SystemDisciplineProfiles.thermalId, false),
        (SystemDisciplineProfiles.f3lId, false),
        (SystemDisciplineProfiles.f5lId, false),
      ]) {
        final table = StandingsTable.build(
          facts: factsOf(fixture, disciplineProfileId: id),
          options: options({'det': '1'}),
          data: _data(fixture, details: true),
        );
        expect(table.hasHeight, height, reason: '$id');
        expect(table.detailLabels(l10n), [
          'Time',
          'Landing',
          if (height) 'Height',
        ]);
        expect(
          table.detailLines(const FlightDetail(seconds: 355, landing: 96)),
          ['5:55', '96', if (height) '—'],
        );
      }
    });
  });
```

#### Edit `apps/soar_score_contest/test/services/scoring/score_check_test.dart`

Find:

```dart
      _in('2', {'overflight_gt_one_min': true}),
```

Replace with:

```dart
      _in('2', {'overflight_gt_one_min': true}),
      _in('3', {'overflight_gt_30s': true, 'time_flown': 90}),
      _in('4', {'limiter_invalid': true, 'time_flown': 90}),
```

#### Edit `apps/soar_score_contest/test/services/scoring/score_components_text_test.dart`

Find:

```dart
import 'package:flutter_test/flutter_test.dart';
```

Replace with:

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:soar_score_contest/l10n/app_localizations_de.dart';
```

Find:

```dart
  });

  test('a low late flight still names the penalty the scorer applied', () {
```

Replace with:

```dart
  });

  test('the F3L and F5L zero conditions are named', () {
    expect(
      ScoreComponentsText.describe(const {'overflight_gt_30s': true}),
      'Over 30 seconds late',
    );
    expect(
      ScoreComponentsText.describe(const {'limiter_invalid': true}),
      'Launch limiter invalid',
    );
    expect(
      ScoreComponentsText.describe(const {
        'limiter_invalid': true,
      }, words: AppLocalizationsDe()),
      'Startbegrenzer ungültig',
    );
  });

  test('a low late flight still names the penalty the scorer applied', () {
```

#### Edit `apps/soar_score_contest/test/services/scoring/score_preview_parity_test.dart`

Find:

```dart
  final f3j = SystemLandingTables.f3jStandard;
```

Replace with:

```dart
  final f3j = SystemLandingTables.f3jStandard;
  final res = SystemLandingTables.resStandard;
```

Find:

```dart
    }, expected: 0),
  ];
```

Replace with:

```dart
    }, expected: 0),
    // The worked examples of plan/business-requirements/disciplines/f3l.md
    // and f5l.md.
    for (final (type, pilot, components, raw)
        in <(DisciplineType, String, Map<String, Object?>, double)>[
          (
            DisciplineType.f3l,
            'A',
            {'time_flown': 355, 'landing': 'points_96'},
            806,
          ),
          (
            DisciplineType.f3l,
            'B',
            {'time_flown': 364, 'landing': 'points_100'},
            812,
          ),
          (
            DisciplineType.f3l,
            'C',
            {'time_flown': 360, 'landing': 'points_85'},
            805,
          ),
          (
            DisciplineType.f3l,
            'D',
            {'time_flown': 300, 'late_landing': true},
            600,
          ),
          (
            DisciplineType.f3l,
            'E',
            {'time_flown': 450, 'landing': 'points_90'},
            630,
          ),
          (DisciplineType.f3l, 'F', {'out_of_bounds': true}, 0),
          (
            DisciplineType.f3l,
            'over 30 s late',
            {'overflight_gt_30s': true},
            0,
          ),
          (
            DisciplineType.f5l,
            'A',
            {'time_flown': 390, 'landing': 'points_99'},
            879,
          ),
          (
            DisciplineType.f5l,
            'B',
            {'time_flown': 397, 'landing': 'points_91'},
            857,
          ),
          (
            DisciplineType.f5l,
            'C',
            {'time_flown': 372, 'landing': 'points_100'},
            844,
          ),
          (DisciplineType.f5l, 'D', {'limiter_invalid': true}, 0),
        ])
      _Case(
        '${type.name.toUpperCase()} example $pilot',
        type,
        res,
        components,
        expected: raw,
      ),
  ];
```

#### Edit `apps/soar_score_contest/test/services/scoring/score_row_draft_test.dart`

Find:

```dart
import 'package:flutter_test/flutter_test.dart';
```

Replace with:

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:soar_score_contest/l10n/app_localizations_en.dart';
```

Find:

```dart
import 'package:soar_score_contest/services/scoring/score_row_draft.dart';
```

Replace with:

```dart
import 'package:soar_score_contest/services/scoring/score_row_draft.dart';

final _en = AppLocalizationsEn();
```

Find:

```dart
  settings: const ScoreEntrySettings(disciplineType: DisciplineType.f3j),
```

Replace with:

```dart
  settings: const ScoreEntrySettings(disciplineType: DisciplineType.f3j),
  saved: saved,
);

ScoreRowDraft _res(
  DisciplineType type, [
  Map<String, Object?> saved = const {},
]) => ScoreRowDraft(
  settings: ScoreEntrySettings.fromDiscipline(null, disciplineType: type),
```

Find:

```dart
  }

  test('a saved late landing that also holds a landing is not dirty', () {
```

Replace with:

```dart
  }

  test('the fields each discipline offers come from its profile', () {
    List<bool> offered(DisciplineType type) {
      final s = ScoreEntrySettings.fromDiscipline(null, disciplineType: type);
      return [
        s.hasLaunchHeight,
        s.capsWorkingTime,
        s.lateLandingAvailable,
        s.motorRestartAvailable,
        s.overflightAvailable,
        s.overThirtyAvailable,
        s.limiterAvailable,
        s.isRes,
      ];
    }

    const t = true;
    const f = false;
    expect(offered(DisciplineType.f5j), [t, t, t, t, f, f, f, f]);
    expect(offered(DisciplineType.f3j), [f, t, t, f, f, f, f, f]);
    expect(offered(DisciplineType.ales), [f, f, f, t, t, f, f, f]);
    expect(offered(DisciplineType.thermalDuration), [f, f, f, f, t, f, f, f]);
    expect(offered(DisciplineType.f3l), [f, t, t, f, f, t, f, t]);
    expect(offered(DisciplineType.f5l), [f, t, t, f, f, t, t, t]);
  });

  for (final type in [DisciplineType.f3l, DisciplineType.f5l]) {
    group('${type.name} (RES)', () {
      final zeros = <String, void Function(ScoreRowDraft, bool)>{
        'out_of_bounds': (d, on) => d.setOutOfBounds(on),
        'overflight_gt_30s': (d, on) => d.setOverThirty(on),
        if (type == DisciplineType.f5l)
          'limiter_invalid': (d, on) => d.setLimiterInvalid(on),
      };

      test('the working time defaults to 9:00 and is the only cap', () {
        expect(_res(type).settings.workingTimeSeconds, 540);
        // Past the maximum flight time (6:00 or 6:30) is an ordinary time.
        final over = _res(type)..setTime('730');
        expect(over.problems, isEmpty);
        expect(over.components, {'time_flown': 450});
        expect(over.overflightSuggested, isFalse);
        expect((_res(type)..setTime('859')).problems, isEmpty);
        expect(
          (_res(type)..setTime('900')).problems.single.message,
          startsWith('The longest possible time is 8:59 with a 9:00 working'),
        );
      });

      test('a contest with a shorter working time is capped at that', () {
        final settings = ScoreEntrySettings.fromDiscipline(const {
          'working_time': 420,
        }, disciplineType: type);
        ScoreRowDraft typed(String time) =>
            ScoreRowDraft(settings: settings)..setTime(time);
        expect(typed('659').problems, isEmpty);
        expect(typed('700').problems, hasLength(1));
      });

      test('a late landing keeps the time and clears the landing', () {
        final d = _res(type)
          ..setTime('500')
          ..setLanding('points_96')
          ..setLateLanding(true);
        expect(d.components, {'time_flown': 300, 'late_landing': true});
        expect(d.needsZeroConfirmation, isFalse);
      });

      for (final MapEntry(key: flag, value: set) in zeros.entries) {
        test('$flag clears time, landing and late landing', () {
          final landed = _res(type)
            ..setTime('555')
            ..setLanding('points_96')
            ..setPenalty('10');
          set(landed, true);
          expect(landed.timeText, isEmpty);
          expect(landed.landing, isNull);
          expect(landed.components, {flag: true, 'flight_penalty': 10});
          expect(landed.needsZeroConfirmation, isTrue);

          // It can be chosen while a late landing is on, and clears it.
          final late = _res(type)
            ..setTime('500')
            ..setLateLanding(true);
          expect(late.outOfBoundsOffReason, isNull);
          expect(late.overThirtyOffReasonIn(_en), isNull);
          expect(late.limiterInvalidOffReasonIn(_en), isNull);
          set(late, true);
          expect(late.lateLanding, isFalse);
          expect(late.components, {flag: true});
        });

        test('$flag turns the other conditions off until it is cleared', () {
          final d = _res(type);
          set(d, true);
          expect(d.measurementsOffReason, startsWith('Scores 0: '));
          expect(d.landingOffReason, d.measurementsOffReason);
          expect(d.lateLandingOffReason, startsWith('Off while '));
          final others = {
            'out_of_bounds': d.outOfBoundsOffReason,
            'overflight_gt_30s': d.overThirtyOffReasonIn(_en),
            'limiter_invalid': d.limiterInvalidOffReasonIn(_en),
          };
          expect(others.remove(flag), isNull);
          expect(others.values, everyElement(startsWith('Off while ')));
          set(d, false);
          expect(d.measurementsOffReason, isNull);
          expect(d.lateLandingOffReason, isNull);
          expect(d.isBlank, isTrue);
        });

        test('a saved $flag reads back, and can be corrected', () {
          final d = _res(type, {flag: true});
          expect(d.isDirty, isFalse);
          expect(d.zeroing, isTrue);
          set(d, false);
          d
            ..setTime('555')
            ..setLanding('points_96');
          expect(d.isDirty, isTrue);
          expect(d.components, {'time_flown': 355, 'landing': 'points_96'});
          d.resetTo({flag: true});
          expect(d.components, {flag: true});
        });

        test('rebasing keeps a typed $flag', () {
          final d = _res(type);
          set(d, true);
          d.rebase({'time_flown': 300});
          expect(d.components, {flag: true});
          expect(d.isDirty, isTrue);
        });
      }
    });
  }

  test('a saved late landing that also holds a landing is not dirty', () {
```

#### Edit `apps/soar_score_contest/test/support/standings_fixtures.dart`

Find:

```dart
/// (teams, numbers, decimals); [participations] replaces the pilots.
```

Replace with:

```dart
/// (teams, numbers, decimals); [participations] replaces the pilots;
/// [disciplineProfileId] makes it a contest of that system profile.
```

Find:

```dart
  LifecycleState state = LifecycleState.running,
```

Replace with:

```dart
  LifecycleState state = LifecycleState.running,
  Id? disciplineProfileId,
```

Find:

```dart
    participations: participations,
```

Replace with:

```dart
    participations: participations,
    disciplineProfileId: disciplineProfileId,
```

#### Edit `apps/soar_score_contest/test/support/workspace_facts_support.dart`

Find:

```dart
}) => MatrixPageData(
  contest: matrixContest(state: state),
  configuration: withConfiguration ? matrixConfiguration(core) : null,
```

Replace with:

```dart
  Id? disciplineProfileId,
}) => MatrixPageData(
  contest: matrixContest(state: state),
  configuration: withConfiguration
      ? _configuration(core, disciplineProfileId)
      : null,
```

Find:

```dart
  reFlights: reFlights,
);

/// A score slot for [assignment]; official when [setAt] is given.
```

Replace with:

```dart
  reFlights: reFlights,
);

/// The fixture configuration, for [disciplineProfileId] when it is given.
ContestConfigurationRevision _configuration(
  Map<String, Object?> core,
  Id? disciplineProfileId,
) {
  final base = matrixConfiguration(core);
  return ContestConfigurationRevision(
    id: base.id,
    contestId: base.contestId,
    revisionNumber: base.revisionNumber,
    disciplineProfileId: disciplineProfileId ?? base.disciplineProfileId,
    config: base.config,
    createdBy: base.createdBy,
    createdAt: base.createdAt,
  );
}

/// A score slot for [assignment]; official when [setAt] is given.
```

Run them:

```bash
cd apps/soar_score_contest
dart format test
flutter analyze --fatal-infos
flutter test test/services/scoring test/services/reports test/l10n test/server/res_scoring_embedded_test.dart test/pages/scoring_res_test.dart test/pages/scoring_disciplines_test.dart test/pages/scoring_thermal_test.dart test/pages/scoring_page_test.dart
cd ../..
```

Expected: `0 changed`, `No issues found!`, `All tests passed!`.

The worked examples, typed in the form and stored by the real service (`res_scoring_embedded_test.dart`):

| Class | Entry                               | Raw score | Group score |
| ----- | ----------------------------------- | --------- | ----------- |
| F3L   | 5:55, landing 96                    | 806       | 993         |
| F3L   | 6:04, landing 100                   | 812       | 1000        |
| F3L   | 6:00, landing 85                    | 805       | 991         |
| F3L   | 5:00, late landing                  | 600       | 739         |
| F3L   | 7:30, landing 90                    | 630       | 776         |
| F3L   | out of bounds, over 30 seconds late | 0         | 0           |
| F5L   | 6:30, landing 99                    | 879       | 1000        |
| F5L   | 6:37, landing 91                    | 857       | 975         |
| F5L   | 6:12, landing 100                   | 844       | 960         |
| F5L   | launch limiter invalid              | 0         | 0           |

## Step 6: the documents

```bash
dart run .dart_tool/apply_plan.dart plan/implementation/f3l-f5l/1262-director-entry-and-standings.md "Step 6"
```

Expected last line: `10 blocks applied to 10 files.`

#### Edit `docs/architecture/contest-app-architecture.md`

Find:

```text
progress card's tiles use it. The page is official F5J score entry for one group (#123): round and group navigation, a row per pilot saved
```

Replace with:

```text
progress card's tiles use it. The page is official score entry for one group (#123), with the fields of the contest's discipline (`ScoreEntrySettings` reads them from the scoring profile): round and group navigation, a row per pilot saved
```

#### Edit `docs/discipline-final-check.md`

Find:

```text
- The entry form offers only the fields the profile has (no launch height outside F5J, no late landing in ALES or Thermal, no motor restart in F3J or Thermal). The contest app suggests the over-flight status when a time is more than a minute past the target time.
```

Replace with:

```text
- The entry form offers only the fields the profile has (no launch height outside F5J, no late landing in ALES or Thermal, no motor restart in F3J, Thermal, F3L or F5L). F3L and F5L are not in the table above yet; their director entry is checked by `scoring_res_test.dart` and, against the real service, `res_scoring_embedded_test.dart`. The contest app suggests the over-flight status when a time is more than a minute past the target time.
```

#### Edit `plan/business-requirements/contest-configuration.md`

Find:

```text
[f3l.md](disciplines/f3l.md) and [f5l.md](disciplines/f5l.md). A new contest can select them in the contest app; score entry, self-scoring and public results are still being built
```

Replace with:

```text
[f3l.md](disciplines/f3l.md) and [f5l.md](disciplines/f5l.md). The contest app can create and score them; self-scoring and public results are still being built
```

#### Edit `plan/business-requirements/disciplines/README.md`

Find:

```text
_The contest app can create an F3L or F5L contest. Score entry for them is not finished yet._
```

Replace with:

```text
_The contest app can create and score an F3L or F5L contest. Self-scoring and public results for them are not finished yet._
```

#### Edit `plan/business-requirements/disciplines/f3l.md`

Find:

```text
**Status: scoring implemented, selectable in the contest app; score entry is not finished yet.** F3L is a **provisional** FAI class,
```

Replace with:

```text
**Status: implemented in the contest app; self-scoring and public results are not finished yet.** F3L is a **provisional** FAI class,
```

#### Edit `plan/business-requirements/disciplines/f5l.md`

Find:

```text
**Status: scoring implemented, selectable in the contest app; score entry is not finished yet.** F5L is a **provisional** FAI class.
```

Replace with:

```text
**Status: implemented in the contest app; self-scoring and public results are not finished yet.** F5L is a **provisional** FAI class.
```

#### Edit `plan/ui/contest-administration/official-scoring.md`

Find:

```text
Time inputs accept compact locale-aware values: `630` means 6:30 and `630.4` means 6:30.4. The field displays the parsed time and rejects impossible values without losing the original input until corrected. Time and whole-number fields request a numeric keypad.
```

Replace with:

```text
Time inputs accept compact locale-aware values: `630` means 6:30 and `630.4` means 6:30.4. The field displays the parsed time and rejects impossible values without losing the original input until corrected. Time and whole-number fields request a numeric keypad.

### Fields by discipline

The form offers the fields of the discipline's scoring profile and no others:

| Field                   | F5J | F3J | ALES | Thermal | F3L | F5L |
| ----------------------- | --- | --- | ---- | ------- | --- | --- |
| Time flown, landing     | Yes | Yes | Yes  | Yes     | Yes | Yes |
| Launch height           | Yes | No  | No   | No      | No  | No  |
| Late landing            | Yes | Yes | No   | No      | Yes | Yes |
| Motor restart           | Yes | No  | Yes  | No      | No  | No  |
| Over-flight > 1 min     | No  | No  | Yes  | Yes     | No  | No  |
| Out of bounds           | Yes | Yes | Yes  | Yes     | Yes | Yes |
| Over 30 seconds late    | No  | No  | No   | No      | Yes | Yes |
| Launch limiter invalid  | No  | No  | No   | No      | No  | Yes |
| No altitude recorded    | Yes | No  | No   | No      | No  | No  |
| Time is below the limit | Yes | Yes | No   | No      | Yes | Yes |

The limit is the working time. In F3L and F5L a time over the maximum flight time is an ordinary time: it loses points and gets no warning.

In F3L and F5L, out of bounds, over 30 seconds late and launch limiter invalid exclude each other. Turning one on clears time, landing and late landing, and the zero must be confirmed before the row can be saved. Out of bounds is described as "outside the landing zone set by the contest director", not as 75 m.
```

#### Edit `plan/ui/contest-administration/reports/overall-standings.md`

Find:

```text
F3J example
```

Replace with:

```text
F3J, ALES, Thermal Duration, F3L and F5L record no launch height, so they have two lines:
```

#### Edit `plan/ui/contest-administration/reports/pilot-scoring-cards.md`

Find:

```text
- Motor Restart\*

\* If enabled by the contest.
```

Replace with:

```text
- Motor Restart\*

F3L and F5L have Time, Landing and Out of bounds. The heading is not "Over 75m", because the contest director sets their landing zone.

\* If enabled by the contest.
```

#### Edit `plan/ui/contest-administration/reports/scoring-sheet.md`

Find:

```text
- Motor Restart\*

\* If the contest has this enabled.
```

Replace with:

```text
- Motor Restart\*

F3L and F5L have Time, Landing and Out of bounds. The heading is not "Over 75m", because the contest director sets their landing zone.

\* If the contest has this enabled.
```

Format and check:

```bash
npx prettier --write docs/architecture/contest-app-architecture.md docs/discipline-final-check.md plan/business-requirements/contest-configuration.md plan/business-requirements/disciplines/README.md plan/business-requirements/disciplines/f3l.md plan/business-requirements/disciplines/f5l.md plan/ui/contest-administration/official-scoring.md plan/ui/contest-administration/reports/overall-standings.md plan/ui/contest-administration/reports/pilot-scoring-cards.md plan/ui/contest-administration/reports/scoring-sheet.md
npx prettier --check "**/*.md"
```

Expected: `All matched files use Prettier code style!`.

## Step 7: final checks

```bash
dart format packages apps
melos analyze --fatal-infos
melos test --scope="soar_score_contest"
```

If `melos` is not on the PATH, use `dart run melos` in its place. Expected: no analysis issues and no failed test. If a test fails, run the same test on `feature/f3l-f5l` in a clean checkout before you decide that it was already failing, and report it.

Restore the files listed in [Before you start](#before-you-start), then run `git status --short`. Expected: these files and no others.

```text
apps/soar_score_contest/lib/l10n/arb/arb_en_scoring_2.arb
apps/soar_score_contest/lib/services/reports/pilot_cards/card_columns.dart
apps/soar_score_contest/lib/services/reports/scoring_sheet/scoring_sheet_columns.dart
apps/soar_score_contest/lib/services/reports/standings/standings_key.dart
apps/soar_score_contest/lib/services/reports/standings/standings_layout.dart
apps/soar_score_contest/lib/services/reports/standings/standings_table.dart
apps/soar_score_contest/lib/services/scoring/score_check.dart
apps/soar_score_contest/lib/services/scoring/score_components_text.dart
apps/soar_score_contest/lib/services/scoring/score_entry_settings.dart
apps/soar_score_contest/lib/services/scoring/score_row_draft.dart
apps/soar_score_contest/lib/widgets/reports/standings/standings_controls.dart
apps/soar_score_contest/lib/widgets/reports/standings/standings_report.dart
apps/soar_score_contest/lib/widgets/reports/standings/standings_table_view.dart
apps/soar_score_contest/lib/widgets/scoring/review_decision_dialog.dart
apps/soar_score_contest/lib/widgets/scoring/score_entry_panel.dart
apps/soar_score_contest/lib/widgets/scoring/score_history_dialog.dart
apps/soar_score_contest/lib/widgets/scoring/score_row_tile.dart
apps/soar_score_contest/lib/widgets/scoring/submission_conflicts_panel.dart
apps/soar_score_contest/test/pages/scoring_res_test.dart
apps/soar_score_contest/test/server/res_scoring_embedded_test.dart
apps/soar_score_contest/test/services/reports/pilot_cards/card_sizing_test.dart
apps/soar_score_contest/test/services/reports/scoring_sheet/scoring_sheet_columns_test.dart
apps/soar_score_contest/test/services/reports/standings/standings_layout_test.dart
apps/soar_score_contest/test/services/reports/standings/standings_table_test.dart
apps/soar_score_contest/test/services/scoring/score_check_test.dart
apps/soar_score_contest/test/services/scoring/score_components_text_test.dart
apps/soar_score_contest/test/services/scoring/score_preview_parity_test.dart
apps/soar_score_contest/test/services/scoring/score_row_draft_test.dart
apps/soar_score_contest/test/support/standings_fixtures.dart
apps/soar_score_contest/test/support/workspace_facts_support.dart
docs/architecture/contest-app-architecture.md
docs/discipline-final-check.md
plan/business-requirements/contest-configuration.md
plan/business-requirements/disciplines/README.md
plan/business-requirements/disciplines/f3l.md
plan/business-requirements/disciplines/f5l.md
plan/ui/contest-administration/official-scoring.md
plan/ui/contest-administration/reports/overall-standings.md
plan/ui/contest-administration/reports/pilot-scoring-cards.md
plan/ui/contest-administration/reports/scoring-sheet.md
apps/soar_score_contest/lib/l10n/app_localizations.dart
apps/soar_score_contest/lib/l10n/app_localizations_de.dart
apps/soar_score_contest/lib/l10n/app_localizations_en.dart
apps/soar_score_contest/lib/l10n/app_localizations_es.dart
apps/soar_score_contest/lib/l10n/app_localizations_fr.dart
apps/soar_score_contest/lib/l10n/app_localizations_it.dart
apps/soar_score_contest/lib/l10n/intl_de.arb
apps/soar_score_contest/lib/l10n/intl_en.arb
apps/soar_score_contest/lib/l10n/intl_es.arb
apps/soar_score_contest/lib/l10n/intl_fr.arb
apps/soar_score_contest/lib/l10n/intl_it.arb
apps/soar_score_contest/lib/l10n_cache/arb/arb_en_scoring_2.arb
apps/soar_score_contest/lib/l10n_cache/de/app_de.arb
apps/soar_score_contest/lib/l10n_cache/de/app_de.arb.provenance.json
apps/soar_score_contest/lib/l10n_cache/es/app_es.arb
apps/soar_score_contest/lib/l10n_cache/es/app_es.arb.provenance.json
apps/soar_score_contest/lib/l10n_cache/fr/app_fr.arb
apps/soar_score_contest/lib/l10n_cache/fr/app_fr.arb.provenance.json
apps/soar_score_contest/lib/l10n_cache/it/app_it.arb
apps/soar_score_contest/lib/l10n_cache/it/app_it.arb.provenance.json
```

Do not commit anything under `graphify-out/`. `AGENTS.md` says generated graph data is not committed. Restore it if a hook changed it.

## Step 8: commit and pull request

Make four commits. End each message with the attribution lines your own session gives you.

1. `feat(contest): add the F3L and F5L score entry texts`: `apps/soar_score_contest/lib/l10n/` and `apps/soar_score_contest/lib/l10n_cache/`.
2. `feat(contest): enter F3L and F5L scores`: `lib/services/scoring/`, `lib/widgets/scoring/`, and in `test/` everything except `services/reports/` and the two files of `support/`.
3. `fix(contest): show a launch height only where one is recorded`: everything else under `apps/`.
4. `docs: record F3L and F5L score entry in the contest app`: every `.md` file.

Open the pull request against `feature/f3l-f5l`, not `master`:

- **Title:** `feat(contest): enter and report F3L and F5L scores`
- **Body:** what changed; that ALES and Thermal Duration lose the empty launch height line in the standings details; that the printed cards and sheets have no column for the other conditions; that the translations have no native review and that the diff in `lib/l10n` and `lib/l10n_cache` is mostly new order; "Implements #1262, part of #1258"; that the end-to-end journeys for both classes come with #1266, and whether the existing ones were run; the checks you ran.

CI runs on pull requests to `feature/**`. Wait for it and report the result.

**For the person who merges:** `AGENTS.md` asks for an end-to-end run after a change to a page, and CI does not do it. Run the four contest journeys (`contest_lifecycle_journey_test.dart`, `f3j_`, `ales_` and `thermal_contest_journey_test.dart`) with `scripts/e2e-contest.ps1` before the merge.

## Stop and report

Stop, change nothing more and report when:

- a check in "Before you start" differs, or the script prints `STOP AND REPORT`;
- the translator stops with a connection error, or `check_l10n.dart` reports an error;
- a new test fails. The code and the tests ran together before this plan was written. Never change an expected number;
- a test of F5J, F3J, ALES or Thermal Duration fails that this plan does not edit.

## Mistakes to avoid

- Capping the time at the maximum flight time, or warning about a time over it.
- Using `overflight_gt_one_min` for the new condition. That is the ALES and Thermal Duration rule and counts from the target time.
- Turning on "over 30 seconds late" from the typed time. Only the director knows when the model landed.
- Blocking out of bounds while a late landing is on in F3L and F5L, or unblocking it in F3J and F5J.
- Writing 75 m anywhere for F3L or F5L.
- Splitting the l10n commit so that the generated files are missing. CI runs `flutter gen-l10n` and fails when the files differ.

## Acceptance criteria

| Criterion                                                                          | Where                                                                                                                                                                                                            |
| ---------------------------------------------------------------------------------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| The director can enter, correct and clear every condition                          | `scoring_res_test.dart`: "... replaces time and a late landing, and saves" and "a saved ... is corrected to a flown time", for each condition of both classes; "a late landing saves the time without a landing" |
| The scores match the worked examples                                               | `res_scoring_embedded_test.dart`: "the F3L worked examples", "the F5L worked examples"; raw scores in `score_preview_parity_test.dart`                                                                           |
| A zero condition clears time, landing and late landing                             | `score_row_draft_test.dart`: "... clears time, landing and late landing"                                                                                                                                         |
| Widget tests cover both classes                                                    | `scoring_res_test.dart`                                                                                                                                                                                          |
| No launch height and no motor restart; no 75 m                                     | `scoring_res_test.dart`: "offers the statuses of its rules and no others"                                                                                                                                        |
| The working time is the limit                                                      | `scoring_res_test.dart`: "accepts a time up to the working time"; `score_row_draft_test.dart`: "the working time defaults to 9:00 and is the only cap"                                                           |
| No launch height line in the standings of F3J, ALES, Thermal Duration, F3L and F5L | `standings_table_test.dart`: "only F5J has a launch height line"                                                                                                                                                 |
| Score cards and scoring sheets                                                     | `card_sizing_test.dart` and `scoring_sheet_columns_test.dart`: "F3L and F5L name out of bounds, not 75 m"                                                                                                        |
| All new text on the screen is in the ARB files                                     | step 2; `test/l10n/translations_test.dart`                                                                                                                                                                       |

The two printed headings "Out of bounds" and "Out of / bounds" are inline, next to the other inline headings of the same tables. In the ARB files they would be the only translated heading of an English table.

## Contract for the later tickets

| What                 | Value                                                                                                                                                                                                     |
| -------------------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Row and field keys   | `score-row-<assignment>`, `score-time-<assignment>`, `score-landing-<assignment>-<entry key>`, `score-penalty-<assignment>`, `score-confirm-zero-<assignment>`, `score-save-<assignment>` (all unchanged) |
| Switch keys          | `score-late-<assignment>`, `score-oob-<assignment>` (unchanged); new: `score-over30-<assignment>`, `score-limiter-<assignment>`                                                                           |
| Keys that are absent | `score-height-`, `score-restart-`, `score-noalt-`, `score-overflight-`                                                                                                                                    |
| Switch labels        | "Late landing", "Out of bounds", "Over 30 seconds late", "Launch limiter invalid"                                                                                                                         |
| Row chips            | "Over 30 s late", "Limiter invalid"                                                                                                                                                                       |
| ARB keys             | the table in [step 2](#step-2-the-texts)                                                                                                                                                                  |
| Landing entry keys   | `points_100` to `points_30` and `points_0` of the RES Standard table                                                                                                                                      |
| Time over the limit  | `score-time-error`: "The longest possible time is 8:59 with a 9:00 working time. ..."                                                                                                                     |
| Settings             | `ScoreEntrySettings.overThirtyAvailable`, `.limiterAvailable`, `.isRes`                                                                                                                                   |
| Standings            | `StandingsTable.hasLaunchHeight(label)`, `StandingsTable.hasHeight`                                                                                                                                       |
| Routes               | unchanged                                                                                                                                                                                                 |

For #1266: one contest-app journey for each class (create, draw, score, correct, rank) can use these keys. `docs/discipline-final-check.md` gets its F3L and F5L columns there.

## Difficulty and model

**Medium in size, low in decisions.** The script makes every edit, and one tool command writes the translation files.

- **Recommended: Haiku, low reasoning.** Nothing is left to decide.
- **Weakest point:** step 2, because of the translator command and its large diff. If its output is not as described, use Sonnet with low reasoning for that step.
- A wrong score in `res_scoring_embedded_test.dart` is for Opus with high reasoning, or for a person. It must not be "fixed".

### What was tried before this plan was written

The changes were made and tested in a copy of the repository at `1e2f7cd5` with #1259, #1260 and #1261 applied. Then this plan was applied with its script and its commands to a second copy, and the result was the same, file by file.

- **Analyzed and passed:** `flutter analyze` of the contest app; the tests of step 5; and all contest-app tests in `test/pages`, `test/widgets`, `test/services/workspace` and `test/services/configuration`.
- **Not run:** the complete `melos test` of step 7, PostgreSQL (nothing here depends on the database), a printed card or sheet on paper, and the end-to-end tests.
