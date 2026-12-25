# Plan: #1261 create F3L and F5L contests in the contest app

Ticket: [#1261](https://github.com/mikejr83/rc-soar-score/issues/1261), part of [#1258](https://github.com/mikejr83/rc-soar-score/issues/1258). Design: [ADR 0008](../../../docs/adr/0008-res-scoring-profiles.md). Rules: [f3l.md](../../business-requirements/disciplines/f3l.md) and [f5l.md](../../business-requirements/disciplines/f5l.md).

## Goal

- The New Contest wizard offers F3L and F5L, each with a name, a description and its two times.
- The default dropped round comes from the discipline profile: after round 5 for F3L, after round 6 for F5L.
- The configuration page shows the maximum flight time and the working time as separate settings and refuses a maximum above the working time.
- The defaults of F3J, F5J, ALES and Thermal Duration do not change.

|                 |                                                            |
| --------------- | ---------------------------------------------------------- |
| Branch          | `feat/f3l-f5l-1261-create-contests`                        |
| Branch from     | `feature/f3l-f5l`                                          |
| Pull request to | `feature/f3l-f5l`                                          |
| Depends on      | #1259 and #1260, merged into `feature/f3l-f5l`             |
| Next ticket     | #1262, see [the contract](#contract-for-the-later-tickets) |

### Out of scope

Do not do any of this here, even where it looks unfinished:

- Score entry (#1262). Until #1262 is merged, the app can create an F3L or F5L contest but its score form has no "over 30 seconds late" and no "launch limiter invalid". That is accepted, because `feature/f3l-f5l` is not released in between.
- The scoring engine, the profiles and the landing tables. They are finished in #1260.
- Moving the wizard or configuration texts to the ARB files. The files changed here hold their texts inline, and `AGENTS.md` says not to mix the two in one screen.
- The end-to-end journeys (`integration_test/`). A new journey for each class belongs to #1266. No key, label or route that an existing journey uses changes here.
- `README.md`, `PRODUCT.md` and the public site. They must not say that F3L or F5L is supported before the release.

## The rules, in short

| Setting             | F3L                           | F5L           |
| ------------------- | ----------------------------- | ------------- |
| Maximum flight time | 6:00 (360 s)                  | 6:30 (390 s)  |
| Working time        | 9:00 (540 s)                  | 9:00 (540 s)  |
| Points per second   | 2                             | 2             |
| Dropped round       | after round 5                 | after round 6 |
| Group score         | Normalized, Round, 0 decimals | the same      |
| Landing table       | RES Standard                  | RES Standard  |

- The maximum flight time may be equal to the working time. It may not be longer.
- `drop_after_rounds` is a contest option (`core`). It never goes into the `discipline` options, because the scoring engine refuses an option it does not know.
- The published F3J and F5J profiles name no dropped round, and a published profile is never edited. So the wizard keeps its own default for those two: after round 6.
- The configuration page builds its fields from the profile. The two times appear by themselves; only the check between them is new.

## How to work through this plan

1. Do the steps in order. Each step has everything it needs.
2. All paths are relative to the repository root. Run a command from the repository root unless the step says otherwise. Commands are for Bash (Git Bash on Windows).
3. Do not type the **Create** and **Edit** blocks. A script from step 1 applies all blocks of one step. It writes nothing unless every text to find occurs exactly once.
4. If the script prints `NOTHING WAS CHANGED. STOP AND REPORT.`, do that. Do not make the edit by hand.
5. Run the script once for each step. A second run of the same step reports an error, which is correct.
6. Do not change a test or an expected number to make a test pass.

## Before you start

```bash
git status --short
git fetch origin
git switch -c feat/f3l-f5l-1261-create-contests feature/f3l-f5l
git grep -n "f3lId =\|f5lId =" -- packages/soar_score_core/lib/models/discipline/system_discipline_profiles.dart
git grep -n "'drop_after_rounds'" -- packages/soar_score_core/lib/models/discipline/system
git grep -n "Rules not defined yet" -- apps/soar_score_contest/lib
```

Expected, in order: nothing; no error from the next two; two lines; two lines, one with `[5]` and one with `[6]`; one line in `wizard_discipline.dart`.

**Stop and report** if any of these differs. If the fourth or fifth check finds nothing, #1260 is not merged yet or your `feature/f3l-f5l` is old.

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

## Step 2: the app

```bash
dart run .dart_tool/apply_plan.dart plan/implementation/f3l-f5l/1261-create-contests.md "Step 2"
```

Expected last line: `9 blocks applied to 3 files.`

What it does: the wizard gets the two cards after Thermal Duration and before F3B and F3K; `ScoringSettings` reads the dropped round from the profile; the configuration page checks the maximum flight time.

#### Edit `apps/soar_score_contest/lib/services/configuration/configuration_validation.dart`

Find:

```dart
    }
    _landingTable();
```

Replace with:

```dart
    }
    _maximumFlightTime();
    _landingTable();
```

Find:

```dart
      value == value.roundToDouble() ? '${value.toInt()}' : '$value';

  void _landingTable() {
```

Replace with:

```dart
      value == value.roundToDouble() ? '${value.toInt()}' : '$value';

  /// A discipline with both a maximum flight time and a working time (F3L and
  /// F5L) needs the maximum to fit in the working time. The two may be equal.
  void _maximumFlightTime() {
    const target = '${SettingKeys.disciplinePrefix}target_time';
    const working = '${SettingKeys.disciplinePrefix}working_time';
    if (!draft.catalog.byKey.containsKey(target) ||
        !draft.catalog.byKey.containsKey(working) ||
        _errors.containsKey(target) ||
        _errors.containsKey(working)) {
      return;
    }
    final maximum = SettingValues.parseDuration(draft[target]);
    final limit = SettingValues.parseDuration(draft[working]);
    if (maximum != null && limit != null && maximum > limit) {
      _errors[target] =
          'Can’t be longer than the working time '
          '(${SettingValues.formatDuration(limit)}).';
    }
  }

  void _landingTable() {
```

#### Edit `apps/soar_score_contest/lib/services/new_contest/scoring_settings.dart`

Find:

```dart
  two;
```

Replace with:

```dart
  two;

  /// The policy that drops after the rounds [drops].
  static DropPolicy of(List<int> drops) => switch (drops.length) {
    0 => disabled,
    1 => one,
    _ => two,
  };
```

Find:

```dart
  /// profile's `default_options`, then the dropped-round defaults agreed for
  /// the wizard (F3J and F5J drop one round after round 6).
```

Replace with:

```dart
  /// profile's `default_options`. The published F3J and F5J profiles name no
  /// dropped round, so the default agreed for the wizard applies to them: one
  /// round after round 6.
```

Find:

```dart
      _ => null,
    };
    final resolved = CoreOptions.fromMap({...?profile?.profile.defaultOptions});
    final dropsOne =
        discipline == WizardDiscipline.f3j ||
        discipline == WizardDiscipline.f5j;
```

Replace with:

```dart
      WizardDiscipline.f3l => SystemDisciplineProfiles.f3l,
      WizardDiscipline.f5l => SystemDisciplineProfiles.f5l,
      WizardDiscipline.f3b || WizardDiscipline.f3k || null => null,
    };
    final resolved = CoreOptions.fromMap({
      if (discipline == WizardDiscipline.f3j ||
          discipline == WizardDiscipline.f5j)
        'drop_after_rounds': const [6],
      ...?profile?.profile.defaultOptions,
    });
    final drops = resolved.dropAfterRounds;
```

Find:

```dart
      dropPolicy: dropsOne ? DropPolicy.one : DropPolicy.disabled,
      firstDrop: '6',
      secondDrop: '12',
```

Replace with:

```dart
      dropPolicy: DropPolicy.of(drops),
      firstDrop: drops.isNotEmpty ? '${drops[0]}' : '6',
      secondDrop: drops.length > 1 ? '${drops[1]}' : '12',
```

Find:

```dart
      dropPolicy: switch (drops.length) {
        0 => DropPolicy.disabled,
        1 => DropPolicy.one,
        _ => DropPolicy.two,
      },
```

Replace with:

```dart
      dropPolicy: DropPolicy.of(drops),
```

#### Edit `apps/soar_score_contest/lib/services/new_contest/wizard_discipline.dart`

Find:

```dart
  f3b(name: 'F3B', task: 'Multi-task: duration, distance and speed'),
  f3k(name: 'F3K', task: 'Hand launch, a different task each round'),
  f3l(name: 'F3L', task: 'Rules not defined yet');
```

Replace with:

```dart
  f3l(
    name: 'F3L',
    task:
        '2 m wooden (RES) gliders with a hi-start launch. Fly a set maximum '
        'time within the working time, then land on the spot.',
    time: '6:00 Maximum flight time · 9:00 Working time',
    landing: 'RES landing circle: 100 - 30 pts within 15 m',
    rules: [
      'Flying past the maximum flight time loses 2 pts per second over',
      'Late landing forfeits the landing bonus; over 30 s late scores 0',
      'Out of bounds: outside the landing zone set by the contest director',
    ],
  ),
  f5l(
    name: 'F5L',
    task:
        '2 m wooden (RES) gliders with a limited electric launch. Fly a set '
        'maximum time within the working time, then land on the spot.',
    time: '6:30 Maximum flight time · 9:00 Working time',
    landing: 'RES landing circle: 100 - 30 pts within 15 m',
    rules: [
      'Flying past the maximum flight time loses 2 pts per second over',
      'Late landing forfeits the landing bonus; over 30 s late scores 0',
      'Invalid launch limiter settings score 0; no launch height penalty',
    ],
  ),
  f3b(name: 'F3B', task: 'Multi-task: duration, distance and speed'),
  f3k(name: 'F3K', task: 'Hand launch, a different task each round');
```

Find:

```dart
    f3b || f3k || f3l => null,
```

Replace with:

```dart
    f3l => SystemDisciplineProfiles.f3lId,
    f5l => SystemDisciplineProfiles.f5lId,
    f3b || f3k => null,
```

Check:

```bash
cd apps/soar_score_contest
dart format lib/services
flutter analyze --fatal-infos
cd ../..
```

Expected: `0 changed`, then `No issues found!`.

## Step 3: the tests

```bash
dart run .dart_tool/apply_plan.dart plan/implementation/f3l-f5l/1261-create-contests.md "Step 3"
```

Expected last line: `12 blocks applied to 7 files.`

#### Edit `apps/soar_score_contest/test/pages/contest_configuration_page_test.dart`

Find:

```dart
    expect(find.textContaining('Seconds go up to 59'), findsWidgets);
```

Replace with:

```dart
    expect(find.textContaining('Seconds go up to 59'), findsWidgets);
  });

  testWidgets('F3L: a maximum flight time over the working time blocks Save', (
    tester,
  ) async {
    final server = ConfigServer(
      revision: configRevision(1, profile: SystemDisciplineProfiles.f3l),
    );
    await _pump(tester, server);
    Finder input(String key) => find.descendant(
      of: find.byKey(ValueKey('field-$key')),
      matching: find.byType(TextField),
    );
    String text(String key) =>
        tester.widget<TextField>(input(key)).controller!.text;

    await _scrollTo(tester, input('d_target_time'));
    expect(text('d_target_time'), '6:00');
    expect(text('d_working_time'), '9:00');

    await tester.enterText(input('d_target_time'), '9:30');
    await tester.pumpAndSettle();
    expect(
      find.text('Can’t be longer than the working time (9:00).'),
      findsOneWidget,
    );
    expect(tester.widget<FilledButton>(_saveButton).onPressed, isNull);

    await tester.enterText(input('d_target_time'), '7:00');
    await tester.pumpAndSettle();
    await tester.tap(_saveButton);
    await tester.pumpAndSettle();
    final discipline = (server.saved!['config'] as Map)['discipline'] as Map;
    expect(discipline['target_time'], 420);
    expect(discipline['working_time'], 540);
```

#### Edit `apps/soar_score_contest/test/pages/new_contest_wizard_scoring_test.dart`

Find:

```dart
  });

  test('a copied contest keeps its mode, and none stored reads Manually', () {
```

Replace with:

```dart
  });

  test('the dropped round comes from the discipline profile', () {
    List<int>? drops(WizardDiscipline? discipline) =>
        ScoringSettings.defaultsFor(discipline).dropAfterRounds;
    expect(drops(WizardDiscipline.f3l), [5]);
    expect(drops(WizardDiscipline.f5l), [6]);
    // The disciplines that shipped before keep their defaults.
    expect(drops(WizardDiscipline.f3j), [6]);
    expect(drops(WizardDiscipline.f5j), [6]);
    expect(drops(WizardDiscipline.ales), isEmpty);
    expect(drops(WizardDiscipline.thermalDuration), isEmpty);
    expect(drops(null), isEmpty);
    for (final discipline in WizardDiscipline.values) {
      final settings = ScoringSettings.defaultsFor(discipline);
      expect(settings.secondDrop, '12');
      if (discipline != WizardDiscipline.f3l) expect(settings.firstDrop, '6');
    }
  });

  test('F3L and F5L start normalized, rounded to whole points', () {
    for (final discipline in [WizardDiscipline.f3l, WizardDiscipline.f5l]) {
      final settings = ScoringSettings.defaultsFor(discipline);
      expect(settings.groupScoreMode, GroupScoreMode.normalized);
      expect(settings.roundingMode, RoundingMode.round);
      expect(settings.decimalPlaces, 0);
      expect(settings.dropPolicy, DropPolicy.one);
    }
  });

  test('a copied contest keeps its mode, and none stored reads Manually', () {
```

#### Edit `apps/soar_score_contest/test/pages/new_contest_wizard_steps_test.dart`

Find:

```dart
  });

  testWidgets('changing the discipline asks first and can be kept', (
```

Replace with:

```dart
  });

  testWidgets('F3L and F5L can be chosen and show their two times', (
    tester,
  ) async {
    final wizard = await pumpWizard(tester, respond: emptyApi);
    await fillDetails(tester);
    await next(tester);

    for (final (name, time) in [
      ('F3L', '6:00 Maximum flight time · 9:00 Working time'),
      ('F5L', '6:30 Maximum flight time · 9:00 Working time'),
    ]) {
      final card = find.byKey(ValueKey('discipline-$name'));
      expect(
        find.descendant(of: card, matching: find.text(time)),
        findsOneWidget,
      );
      await wizard.store.update(wizard.store.draft.copyWith(discipline: null));
      await tester.pumpAndSettle();
      await _pick(tester, name);
      expect(wizard.store.draft.discipline?.name, name);
    }
  });

  testWidgets('changing the discipline asks first and can be kept', (
```

#### Edit `apps/soar_score_contest/test/services/configuration_draft_test.dart`

Find:

```dart
}) => ConfigurationDraft.fromSaved(
  contest: configContest(),
  revision: configRevision(1, core: core, discipline: discipline),
  catalog: SettingCatalog.forProfile(SystemDisciplineProfiles.f5j),
```

Replace with:

```dart
  DisciplineProfileWithRules? profile,
}) => ConfigurationDraft.fromSaved(
  contest: configContest(),
  revision: configRevision(
    1,
    core: core,
    discipline: discipline,
    profile: profile,
  ),
  catalog: SettingCatalog.forProfile(profile ?? SystemDisciplineProfiles.f5j),
```

Find:

```dart
    expect(draft.errors['d_working_time'], contains('Seconds go up to 59'));
```

Replace with:

```dart
    expect(draft.errors['d_working_time'], contains('Seconds go up to 59'));
  });

  for (final (profile, maximum) in [
    (SystemDisciplineProfiles.f3l, 360),
    (SystemDisciplineProfiles.f5l, 390),
  ]) {
    group('${profile.profile.name}: the maximum flight time', () {
      test('is a setting of its own beside the working time', () {
        final draft = _draft(profile: profile);
        expect(draft['d_target_time'], maximum);
        expect(draft['d_working_time'], 540);
        expect(
          draft.catalog.byKey['d_target_time']!.label,
          'Maximum Flight Time',
        );
        expect(draft.catalog.byKey['d_working_time']!.label, 'Working Time');
        expect(draft.errors, isEmpty);
      });

      test('above the working time is refused, equal is allowed', () {
        final draft = _draft(profile: profile)..set('d_target_time', '9:01');
        expect(draft.errors, {
          'd_target_time': 'Can’t be longer than the working time (9:00).',
        });
        draft.set('d_target_time', '9:00');
        expect(draft.errors, isEmpty);
      });

      test('is checked when the working time is shortened', () {
        final draft = _draft(profile: profile)..set('d_working_time', '5:00');
        expect(draft.errors, {
          'd_target_time': 'Can’t be longer than the working time (5:00).',
        });
        draft.set('d_target_time', '5:00');
        expect(draft.errors, isEmpty);
      });

      test('a time that is not valid keeps its own message', () {
        final draft = _draft(profile: profile)
          ..setAll({'d_target_time': '9:75', 'd_working_time': '5:00'});
        expect(draft.errors['d_target_time'], contains('Seconds go up to 59'));
        draft.setAll({'d_target_time': '9:30', 'd_working_time': ''});
        expect(draft.errors.keys, ['d_working_time']);
      });
    });
  }

  test('a discipline with only one of the two times is not checked', () {
    final ales = _draft(profile: SystemDisciplineProfiles.ales)
      ..set('d_target_time', '50:00');
    expect(ales.errors, isEmpty);
    final f5j = _draft()..set('d_working_time', '1:00');
    expect(f5j.errors, isEmpty);
```

#### Edit `apps/soar_score_contest/test/services/new_contest/contest_creator_test.dart`

Find:

```dart
    expect(await client.teamMemberships(again.id), hasLength(3));
  });

  test('a seeded ALES draw keeps its seeded and planned rounds', () async {
```

Replace with:

```dart
    expect(await client.teamMemberships(again.id), hasLength(3));
  });

  for (final (discipline, profileId, maximum, drop) in [
    (WizardDiscipline.f3l, SystemDisciplineProfiles.f3lId, 360, 5),
    (WizardDiscipline.f5l, SystemDisciplineProfiles.f5lId, 390, 6),
  ]) {
    test(
      'a new ${discipline.name} contest has the official defaults',
      () async {
        final contest = await ContestCreator(client)
            .create(draft(discipline: discipline), CreationIds('test'));

        expect(contest.lifecycleState, LifecycleState.configuring);
        final configuration = await client.configuration(contest.id);
        expect(configuration.disciplineProfileId, profileId);
        expect(configuration.landingTableId, SystemLandingTables.resStandardId);
        expect(configuration.config.discipline, {
          'target_time': maximum,
          'working_time': 540,
          'fractional_seconds': 0,
          'points_per_second': 2.0,
        });
        final core = configuration.config.coreOptions;
        expect(core.dropAfterRounds, [drop]);
        expect(core.groupScoreMode, GroupScoreMode.normalized);
        expect(core.roundingMode, RoundingMode.round);
        expect(core.decimalPlaces, 0);
      },
    );
  }

  test('a seeded ALES draw keeps its seeded and planned rounds', () async {
```

#### Edit `apps/soar_score_contest/test/services/new_contest/wizard_text_test.dart`

Find:

```dart
      WizardDiscipline.thermalDuration,
    ]);
```

Replace with:

```dart
      WizardDiscipline.thermalDuration,
      WizardDiscipline.f3l,
      WizardDiscipline.f5l,
    ]);
```

Find:

```dart
      WizardDiscipline.thermalDuration,
    );
  });
```

Replace with:

```dart
      WizardDiscipline.thermalDuration,
    );
    expect(
      WizardDiscipline.forProfile(SystemDisciplineProfiles.f3lId),
      WizardDiscipline.f3l,
    );
    expect(
      WizardDiscipline.forProfile(SystemDisciplineProfiles.f5lId),
      WizardDiscipline.f5l,
    );
  });
```

#### Edit `apps/soar_score_contest/test/support/configuration_fixtures.dart`

Find:

```dart
/// An F5J configuration revision with the official discipline options.
```

Replace with:

```dart
/// A configuration revision with the official discipline options, for F5J
/// unless [profile] names another discipline.
```

Find:

```dart
  Map<String, Object?> discipline = const {},
```

Replace with:

```dart
  Map<String, Object?> discipline = const {},
  DisciplineProfileWithRules? profile,
```

Find:

```dart
  disciplineProfileId: SystemDisciplineProfiles.f5jId,
  config: ContestConfig(core: core, discipline: discipline),
  landingTableId: f5jLandingTableId,
```

Replace with:

```dart
  disciplineProfileId: profile?.profile.id ?? SystemDisciplineProfiles.f5jId,
  config: ContestConfig(core: core, discipline: discipline),
  landingTableId: profile?.profile.defaultLandingTableId ?? f5jLandingTableId,
```

Find:

```dart
            },
          ),
```

Replace with:

```dart
            },
            profile: SystemDisciplineProfiles.all
                .where((p) => p.profile.id == revision?.disciplineProfileId)
                .firstOrNull,
          ),
```

Run them:

```bash
cd apps/soar_score_contest
dart format test
flutter analyze --fatal-infos
flutter test test/services/new_contest test/services/configuration test/services/configuration_draft_test.dart test/pages/new_contest_wizard_scoring_test.dart test/pages/new_contest_wizard_steps_test.dart test/pages/contest_configuration_page_test.dart
cd ../..
```

Expected: `0 changed`, `No issues found!`, `All tests passed!`.

What the new tests expect:

| Test                                                           | Input                                      | Result                                                                 |
| -------------------------------------------------------------- | ------------------------------------------ | ---------------------------------------------------------------------- |
| "the dropped round comes from the discipline profile"          | the wizard's defaults                      | F3L `[5]`, F5L `[6]`, F3J `[6]`, F5J `[6]`, ALES and Thermal none      |
| "a new f3l contest has the official defaults" (and f5l)        | a contest created through the real service | 360 or 390, 540, 2.0, 0; RES Standard; drop `[5]` or `[6]`; 0 decimals |
| "above the working time is refused, equal is allowed"          | 9:01, then 9:00, with 9:00 working time    | an error on `d_target_time`, then no error                             |
| "is checked when the working time is shortened"                | working time 5:00                          | an error on `d_target_time`                                            |
| "F3L: a maximum flight time over the working time blocks Save" | 9:30, then 7:00                            | Save is off, then it saves 420 and 540                                 |

## Step 4: the documents

```bash
dart run .dart_tool/apply_plan.dart plan/implementation/f3l-f5l/1261-create-contests.md "Step 4"
```

Expected last line: `11 blocks applied to 10 files.`

#### Edit `docs/discipline-final-check.md`

Find:

```text
- A profile with no scoring support (F3B, F3K, F3L) is listed in the New Contest wizard as "Not supported yet" and cannot be selected, so no apparently working scoring path exists for it.
```

Replace with:

```text
- A profile with no scoring support (F3B, F3K) is listed in the New Contest wizard as "Not supported yet" and cannot be selected, so no apparently working scoring path exists for it.
```

#### Edit `plan/business-requirements/contest-configuration.md`

Find:

```text
- Thermal Duration

F3L and F5L have defined scoring rules ([f3l.md](disciplines/f3l.md), [f5l.md](disciplines/f5l.md)) and the engine scores them, but the apps cannot select them yet. Selecting either one also sets the default dropped round: after round 5 for F3L and after round 6 for F5L. F3K also has defined scoring rules ([f3k.md](disciplines/f3k.md)) and is planned but not implemented. Selecting it sets the default dropped round after round 6, turns on the tie-breaker, and adds a task for each round. The following discipline is to be considered during design but will not be immediately implemented:
```

Replace with:

```text
- Thermal Duration
- F3L
- F5L

F3L and F5L follow [f3l.md](disciplines/f3l.md) and [f5l.md](disciplines/f5l.md). A new contest can select them in the contest app; score entry, self-scoring and public results are still being built ([#1258](https://github.com/mikejr83/rc-soar-score/issues/1258)). Their maximum flight time and working time are separate settings, and a maximum flight time longer than the working time is refused. Selecting either one also sets the default dropped round: after round 5 for F3L and after round 6 for F5L. F3K also has defined scoring rules ([f3k.md](disciplines/f3k.md)) and is planned but not implemented. Selecting it sets the default dropped round after round 6, turns on the tie-breaker, and adds a task for each round. The following discipline is to be considered during design but will not be immediately implemented:
```

#### Edit `plan/business-requirements/disciplines/README.md`

Find:

```text
_The engine scores F3L and F5L. The apps cannot create or score such a contest yet._
```

Replace with:

```text
_The contest app can create an F3L or F5L contest. Score entry for them is not finished yet._
```

#### Edit `plan/business-requirements/disciplines/f3l.md`

Find:

```text
**Status: scoring implemented, not selectable in the apps yet.** F3L is a **provisional** FAI class, so its
```

Replace with:

```text
**Status: scoring implemented, selectable in the contest app; score entry is not finished yet.** F3L is a **provisional** FAI class, so its
```

#### Edit `plan/business-requirements/disciplines/f5l.md`

Find:

```text
**Status: scoring implemented, not selectable in the apps yet.** F5L is a **provisional** FAI class. Source: FAI Sporting Code Section 4, Volume F5, 2026 edition 2 (effective 1 June 2026), section 5.5.12. See the [research findings](../../research/f3l-f5l/findings.md).
```

Replace with:

```text
**Status: scoring implemented, selectable in the contest app; score entry is not finished yet.** F5L is a **provisional** FAI class. Source: FAI Sporting Code Section 4, Volume F5, 2026 edition 2 (effective 1 June 2026), section 5.5.12. See the [research findings](../../research/f3l-f5l/findings.md).
```

#### Edit `plan/data-model/examples/disciplines/f3l.md`

Find:

```text
The app ships these rows. A test compares this document with `system_f3l_profile.dart`, so change both together. The apps cannot create an F3L contest yet ([#1258](https://github.com/mikejr83/rc-soar-score/issues/1258)).
```

Replace with:

```text
The app ships these rows. A test compares this document with `system_f3l_profile.dart`, so change both together.
```

#### Edit `plan/data-model/examples/disciplines/f5l.md`

Find:

```text
The app ships these rows. A test compares this document with `system_f5l_profile.dart`, so change both together. The apps cannot create an F5L contest yet ([#1258](https://github.com/mikejr83/rc-soar-score/issues/1258)).
```

Replace with:

```text
The app ships these rows. A test compares this document with `system_f5l_profile.dart`, so change both together.
```

#### Edit `plan/ui/contest-administration/briefs/configuration.md`

Find:

```text
- **Discipline** (ALES, F3J, F5J, or Thermal Duration) and its rules version: **read-only**. The discipline never changes once set. Explain that in one line.
```

Replace with:

```text
- **Discipline** (ALES, F3J, F5J, Thermal Duration, F3L, or F5L) and its rules version: **read-only**. The discipline never changes once set. Explain that in one line.
```

Find:

```text
  - **ALES:** Target time, Points per second, Fractional seconds.
```

Replace with:

```text
  - **ALES:** Target time, Points per second, Fractional seconds.
  - **F3L and F5L:** Maximum flight time (6:00 or 6:30), Working time (9:00), Points per second (2.0), Fractional seconds. A maximum flight time longer than the working time is refused on the page.
```

#### Edit `plan/ui/contest-administration/briefs/new-contest-wizard.md`

Find:

```text
- Pick exactly one: **ALES, F3J, F5J, Thermal Duration**. Unsupported or placeholder disciplines appear but can't be selected.
```

Replace with:

```text
- Pick exactly one: **F5J, F3J, ALES, Thermal Duration, F3L, F5L**. Unsupported or placeholder disciplines appear but can't be selected.
```

#### Edit `plan/ui/contest-administration/new-contest-wizard.md`

Find:

```text
The user selects one supported discipline. The selection card shows the discipline name, task type, default target or working time, landing-bonus summary, and discipline-specific rules. The initial supported choices are ALES, F3J, F5J, and Thermal Duration. Unsupported or placeholder disciplines are not selectable.

Changing discipline clears incompatible discipline-specific values and requires confirmation. The selected discipline supplies defaults; contest-specific overrides are configured after creation.
```

Replace with:

```text
The user selects one supported discipline. The selection card shows the discipline name, task type, default target or working time, landing-bonus summary, and discipline-specific rules. The supported choices are F5J, F3J, ALES, Thermal Duration, F3L, and F5L. F3L and F5L show both of their times: the maximum flight time and the working time. Unsupported or placeholder disciplines are not selectable.

Changing discipline clears incompatible discipline-specific values and requires confirmation. The selected discipline supplies defaults, including the default dropped round (after round 5 for F3L, after round 6 for F3J, F5J and F5L); contest-specific overrides are configured after creation.
```

Format and check:

```bash
npx prettier --write docs/discipline-final-check.md plan/business-requirements/contest-configuration.md plan/business-requirements/disciplines/README.md plan/business-requirements/disciplines/f3l.md plan/business-requirements/disciplines/f5l.md plan/data-model/examples/disciplines/f3l.md plan/data-model/examples/disciplines/f5l.md plan/ui/contest-administration/briefs/configuration.md plan/ui/contest-administration/briefs/new-contest-wizard.md plan/ui/contest-administration/new-contest-wizard.md
npx prettier --check "**/*.md"
(cd packages/soar_score_core && dart test test/models/discipline)
```

Expected: `All matched files use Prettier code style!` and `All tests passed!`. The last command is needed because a test compares the two example documents with the profiles.

## Step 5: final checks

```bash
dart format packages apps
melos analyze --fatal-infos
melos test --scope="soar_score_contest"
```

If `melos` is not on the PATH, use `dart run melos` in its place. Expected: no analysis issues and no failed test. If a test fails, run the same test on `feature/f3l-f5l` in a clean checkout before you decide that it was already failing, and report it.

Restore the files listed in [Before you start](#before-you-start), then run `git status --short`. Expected: these files and no others.

```text
apps/soar_score_contest/lib/services/configuration/configuration_validation.dart
apps/soar_score_contest/lib/services/new_contest/scoring_settings.dart
apps/soar_score_contest/lib/services/new_contest/wizard_discipline.dart
apps/soar_score_contest/test/pages/contest_configuration_page_test.dart
apps/soar_score_contest/test/pages/new_contest_wizard_scoring_test.dart
apps/soar_score_contest/test/pages/new_contest_wizard_steps_test.dart
apps/soar_score_contest/test/services/configuration_draft_test.dart
apps/soar_score_contest/test/services/new_contest/contest_creator_test.dart
apps/soar_score_contest/test/services/new_contest/wizard_text_test.dart
apps/soar_score_contest/test/support/configuration_fixtures.dart
docs/discipline-final-check.md
plan/business-requirements/contest-configuration.md
plan/business-requirements/disciplines/README.md
plan/business-requirements/disciplines/f3l.md
plan/business-requirements/disciplines/f5l.md
plan/data-model/examples/disciplines/f3l.md
plan/data-model/examples/disciplines/f5l.md
plan/ui/contest-administration/briefs/configuration.md
plan/ui/contest-administration/briefs/new-contest-wizard.md
plan/ui/contest-administration/new-contest-wizard.md
```

Do not commit anything under `graphify-out/`. `AGENTS.md` says generated graph data is not committed. Restore it if a hook changed it.

## Step 6: commit and pull request

Make two commits. End each message with the attribution lines your own session gives you.

1. `feat(contest): create F3L and F5L contests`: everything under `apps/`.
2. `docs: record that the contest app creates F3L and F5L contests`: every `.md` file.

Open the pull request against `feature/f3l-f5l`, not `master`:

- **Title:** `feat(contest): create F3L and F5L contests`
- **Body:** what changed (two wizard cards, the dropped round read from the profile, the check between the two times); that F3J and F5J keep their dropped round through a wizard default, because their published profiles name none; that score entry follows in #1262; "Implements #1261, part of #1258"; that the end-to-end journeys were not run and why no journey changes; the checks you ran.

CI runs on pull requests to `feature/**`. Wait for it and report the result.

## Stop and report

Stop, change nothing more and report when:

- a check in "Before you start" differs, or the script prints `STOP AND REPORT`;
- a new test fails. The code and the tests ran together before this plan was written, so a failure means that something before this ticket is different. Never change an expected value;
- a default of F3J, F5J, ALES or Thermal Duration changes in any test.

## Mistakes to avoid

- Adding `drop_after_rounds` to the F3J or F5J profile, or to the `discipline` options of a contest.
- Refusing a maximum flight time that is equal to the working time.
- Changing the check on the server. #1260 already refuses such a configuration when it is saved; this ticket adds only the check on the page, so that the director sees the problem next to the field.
- Removing the F3B and F3K cards. They stay, as "Not supported yet".
- Writing that F3L or F5L is supported in `README.md`, `PRODUCT.md` or on the site.

## Acceptance criteria

| Criterion                                                                              | Where                                                                                                                                                                   |
| -------------------------------------------------------------------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Both classes can be selected, with names and descriptions                              | `new_contest_wizard_steps_test.dart`: "F3L and F5L can be chosen and show their two times"; `wizard_text_test.dart`                                                     |
| A new F3L contest starts with 6:00, 9:00, 2 points per second and a drop after round 5 | `contest_creator_test.dart`: "a new f3l contest has the official defaults"                                                                                              |
| A new F5L contest starts with 6:30 and a drop after round 6                            | `contest_creator_test.dart`: "a new f5l contest has the official defaults"                                                                                              |
| Defaults of F3J, F5J, ALES and Thermal Duration are unchanged                          | `new_contest_wizard_scoring_test.dart`: "the dropped round comes from the discipline profile", and the older tests of the same files without edits to expected values   |
| Two separate settings; a maximum above the working time is refused                     | `configuration_draft_test.dart`: the group "F3L: the maximum flight time" (and F5L); `contest_configuration_page_test.dart`: "F3L: a maximum flight time over ... Save" |

## Contract for the later tickets

| What                      | Value                                                                                                          |
| ------------------------- | -------------------------------------------------------------------------------------------------------------- |
| Wizard disciplines        | `WizardDiscipline.f3l`, `WizardDiscipline.f5l`; `DisciplineLabel.of` gives `F3L` and `F5L`                     |
| Wizard card keys          | `ValueKey('discipline-F3L')`, `ValueKey('discipline-F5L')`                                                     |
| Configuration field keys  | `ValueKey('field-d_target_time')` ("Maximum Flight Time"), `ValueKey('field-d_working_time')` ("Working Time") |
| Message of the new check  | `Can’t be longer than the working time (9:00).`, on `d_target_time`                                            |
| Stored discipline options | `target_time`, `working_time`, `points_per_second`, `fractional_seconds`                                       |
| Stored dropped round      | `core['drop_after_rounds']`                                                                                    |
| Test fixture              | `configRevision(..., profile: SystemDisciplineProfiles.f3l)`                                                   |

## Difficulty and model

**Low.** Three app files with small edits, and the script makes every edit.

- **Recommended: Haiku, low reasoning.** Nothing is left to decide.
- **Weakest point:** step 3 if a wizard test fails for a reason of its own, such as a card outside the test window. That is for Sonnet with low reasoning.

### What was tried before this plan was written

The changes were made and tested in a copy of the repository at `1e2f7cd5` with #1259 and #1260 applied. Then this plan was applied with its script to a second copy, and the result was the same, file by file.

- **Analyzed and passed:** `flutter analyze` of the contest app, the tests of step 3, and the core tests of step 4.
- **Not run:** the complete `melos test` of step 5, PostgreSQL (nothing here depends on the database), and the end-to-end tests.
