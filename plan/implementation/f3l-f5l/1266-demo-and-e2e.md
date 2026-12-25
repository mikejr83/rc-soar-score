# Plan: #1266 Demo contests and end-to-end journeys for F3L and F5L

Ticket: [#1266](https://github.com/mikejr83/rc-soar-score/issues/1266), part of [#1258](https://github.com/mikejr83/rc-soar-score/issues/1258). Rules: [F3L](../../business-requirements/disciplines/f3l.md), [F5L](../../business-requirements/disciplines/f5l.md). Design: [ADR 0008](../../../docs/adr/0008-res-scoring-profiles.md).

## Goal

A demo installation has one scored F3L and one scored F5L contest, and the end-to-end journeys of both apps play both classes from start to end.

|                 |                                                       |
| --------------- | ----------------------------------------------------- |
| Branch          | `feat/f3l-f5l-1266-demo-and-e2e`                      |
| Branch from     | `feature/f3l-f5l`                                     |
| Pull request to | `feature/f3l-f5l`                                     |
| Depends on      | #1259 to #1265, all merged into `feature/f3l-f5l`     |
| Next tickets    | #1267 (release). #1268 does not depend on this ticket |

### Out of scope

- Any change to scoring, forms, routes or public pages. If a journey shows a bug in one of them, stop and report it.
- Public texts and the status lines in `f3l.md` and `f5l.md`. They change with the release (#1267).
- The "Demo data" part of the root `README.md`. It still describes five contests without scores, which was wrong before F3L and F5L.
- Demo contests or journeys of the other disciplines.

## How to work through this plan

1. Do the steps in order. Each step has everything it needs.
2. All paths are relative to the repository root. Run a command from the repository root unless the step says otherwise. Commands are for Bash (Git Bash on Windows).
3. Do not type the **Create** and **Edit** blocks. A script from step 1 applies all blocks of one step. It writes nothing unless every text to find occurs exactly once.
4. If the script prints `NOTHING WAS CHANGED. STOP AND REPORT.`, do that. Do not make the edit by hand.
5. Run the script once for each step. A second run of the same step reports an error, which is correct.
6. Do not change an expected number, a wait or a timeout to make a test pass.

## Before you start

```bash
git status --short
git fetch origin
git switch -c feat/f3l-f5l-1266-demo-and-e2e feature/f3l-f5l
git grep -c "number: 1[345]," -- packages/soar_score_data/lib/seeding/demo/demo_contest_plan.dart
git grep -n "static final f[35]lId" -- packages/soar_score_core/lib/models/discipline/system_discipline_profiles.dart
git grep -c "'limiter'," -- apps/soar_score_contest/lib/widgets/scoring/score_entry_panel.dart
git grep -c '"Launch limiter invalid"' -- apps/soar_score_self_score/lib/l10n/app_en.arb
git grep -c "'f5l-1'," -- apps/soar_score_server/test/api_slice/participant_disciplines_slice_test.dart
git ls-files apps/soar_score_contest/integration_test/res_contest_journey_test.dart
```

Expected, in order:

1. nothing;
2. no error from the next two;
3. a line that ends with `:1`, for contest number 13. `:2` or `:3` means that somebody added a demo contest;
4. two lines, with `019a3c50-8f2a-7b1c-9d4e-6f5a3b2c1a01` (F3L) and `019a3c51-8f2a-7b1c-9d4e-6f5a3b2c1a01` (F5L);
5. three lines that end with `:1`, from #1262, #1264 and #1263;
6. nothing.

**Stop and report** if any of these differs.

```bash
flutter pub get
git checkout -- pubspec.lock apps/soar_score_contest/windows/flutter apps/soar_score_self_score/lib/l10n
git status --short
```

Expected at the end: nothing. `flutter pub get`, `flutter test` and `flutter drive` can change these files again. Whenever one of them shows up in `git status`, restore it with the same command. Nothing in this ticket belongs in those paths.

## Step 1: create the script

Create the file `.dart_tool/apply_plan.dart` with this content. The folder is ignored by Git, so the script is never committed. If the file exists from another ticket, overwrite it.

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

## Step 2: the demo contests

```bash
dart run .dart_tool/apply_plan.dart plan/implementation/f3l-f5l/1266-demo-and-e2e.md "Step 2"
```

Expected last line: `13 blocks applied to 7 files.`

```bash
dart format packages/soar_score_data
(cd packages/soar_score_data && dart analyze --fatal-infos && dart test test/seeding)
```

Expected: `0 changed`; `No issues found!`; `All tests passed!`. Tests marked as skipped are the PostgreSQL runs. `demo_res_scores_test.dart` has 9 tests for each database.

What is new, so that you can read a failure:

| Contest                         | State                                      | Pilots, rounds, groups | Scored                                                                             |
| ------------------------------- | ------------------------------------------ | ---------------------- | ---------------------------------------------------------------------------------- |
| 14 `Rocky Mountain F3L Classic` | Completed, 29 to 30 August 2026, Golden CO | 8, 5, 2                | 40 flights. Five rounds, so every pilot drops one                                  |
| 15 `High Plains F5L Sprint`     | Running, 24 to 25 October 2026, Denver CO  | 10, 6, 2               | 4 rounds and 4 flights of round 5: 44. Three submissions wait and one is in review |

Both contain, at fixed places: a time 75 seconds over the maximum that still scores, a late landing with `2 × (maximum − 5)` points, every zero condition of the class, a flight penalty, and one corrected time and one removed penalty.

#### Edit `packages/soar_score_data/lib/seeding/demo/demo_contest_plan.dart`

Find:

```dart
      return core.DisciplineType.thermalDuration;
```

Replace with:

```dart
      return core.DisciplineType.thermalDuration;
    }
    if (disciplineProfileId == core.SystemDisciplineProfiles.f3lId) {
      return core.DisciplineType.f3l;
    }
    if (disciplineProfileId == core.SystemDisciplineProfiles.f5lId) {
      return core.DisciplineType.f5l;
```

Find:

```dart
    ),
  ];
```

Replace with:

```dart
    ),
    // Five rounds, so the class's dropped round (after round 5) shows.
    DemoContestPlan(
      number: 14,
      name: 'Rocky Mountain F3L Classic',
      start: DateTime.utc(2026, 8, 29, 15),
      end: DateTime.utc(2026, 8, 30, 22),
      city: 'Golden',
      state: 'CO',
      disciplineProfileId: core.SystemDisciplineProfiles.f3lId,
      finalState: core.LifecycleState.completed,
      pilots: 8,
      rounds: 5,
      groupsPerRound: 2,
      scoredRounds: 5,
    ),
    DemoContestPlan(
      number: 15,
      name: 'High Plains F5L Sprint',
      start: DateTime.utc(2026, 10, 24, 15),
      end: DateTime.utc(2026, 10, 25, 22),
      city: 'Denver',
      state: 'CO',
      disciplineProfileId: core.SystemDisciplineProfiles.f5lId,
      finalState: core.LifecycleState.running,
      pilots: 10,
      rounds: 6,
      groupsPerRound: 2,
      scoredRounds: 4,
      partialSlots: 4,
      pendingSlots: 3,
      reviewedSlots: 1,
    ),
  ];
```

#### Edit `packages/soar_score_data/lib/seeding/demo/demo_configuration.dart`

Find:

```dart
        // as ALES does with the Time group score and Thermal with whole
        // points; the wizard's own defaults are Normalized and one decimal.
```

Replace with:

```dart
        // as ALES does with the Time group score, Thermal with whole points
        // and F3L and F5L with their dropped round; the wizard's own defaults
        // are Normalized, one decimal and no dropped round.
```

Find:

```dart
        'drop_after_rounds': <int>[],
```

Replace with:

```dart
        'drop_after_rounds':
            profile.profile.defaultOptions?['drop_after_rounds'] ?? <int>[],
```

#### Edit `packages/soar_score_data/lib/seeding/demo/demo_data_seeder.dart`

Find:

```dart
    core.SystemDisciplineProfiles.thermalId: 'Club Thermal',
```

Replace with:

```dart
    core.SystemDisciplineProfiles.thermalId: 'Club Thermal',
    core.SystemDisciplineProfiles.f3lId: 'Club F3L',
    core.SystemDisciplineProfiles.f5lId: 'Club F5L',
```

#### Edit `packages/soar_score_data/lib/seeding/demo/demo_flight.dart`

Find:

```dart
  /// plus a cumulative penalty applied in one slot and removed (with a
  /// recorded reason) in another.
  static DemoFlight of({
```

Replace with:

```dart
  /// plus a cumulative penalty applied in one slot and removed (with a
  /// recorded reason) in another. In F3L and F5L: a corrected timer, a flight
  /// penalty, a flight far over the maximum flight time that still scores, a
  /// late landing, and each zero condition of the class (out of bounds, over
  /// 30 seconds late and, in F5L, an invalid launch limiter), plus the same
  /// two cumulative penalties.
  static DemoFlight of({
```

Find:

```dart
      return _thermal(random, round, index);
```

Replace with:

```dart
      return _thermal(random, round, index);
    }
    if (discipline == core.DisciplineType.f3l) {
      return _res(random, round, index, maximum: 360, limiter: false);
    }
    if (discipline == core.DisciplineType.f5l) {
      return _res(random, round, index, maximum: 390, limiter: true);
```

Find:

```dart
  }

  /// The F3J flight for a slot. The time stays well under the 600 second
```

Replace with:

```dart
  }

  /// The F3L or F5L flight for a slot. [maximum] is the class's maximum
  /// flight time in seconds and [limiter] whether it checks a launch limiter
  /// (F5L). The time stays around the maximum, and the landing selects its
  /// points straight off the standard table.
  static DemoFlight _res(
    Random random,
    int round,
    int index, {
    required int maximum,
    required bool limiter,
  }) {
    final landing = 100 - 5 * random.nextInt(6);
    final ordinary = <String, Object?>{
      'time_flown': maximum - 60 + random.nextInt(71),
      'landing': 'points_$landing',
    };
    return switch ((round, index)) {
      (1, 0) => DemoFlight(
        {...ordinary, 'time_flown': maximum - 5},
        mistaken: {...ordinary, 'time_flown': maximum - 105},
      ),
      (1, 1) => DemoFlight({...ordinary, 'flight_penalty': 20}),
      // More than a minute over the maximum: the excess is taken off, and the
      // flight still scores. ALES and Thermal Duration make this a zero.
      (2, 0) => DemoFlight({...ordinary, 'time_flown': maximum + 75}),
      // A late landing keeps the flight points and drops the landing bonus;
      // the entry form leaves the landing unselected for it.
      (2, 1) => DemoFlight({'time_flown': maximum - 5, 'late_landing': true}),
      // A zero condition records no time or landing, as the entry form would.
      (3, 0) => DemoFlight({'out_of_bounds': true}),
      (3, 1) => DemoFlight({'overflight_gt_30s': true}),
      (3, 2) when limiter => DemoFlight({'limiter_invalid': true}),
      // A cumulative penalty applied to one slot, removed from another with a
      // recorded reason. Both in round 4, slots the other cases do not take.
      (4, 0) => DemoFlight({...ordinary, 'cumulative_penalty': 30}),
      (4, 1) => DemoFlight(
        {...ordinary, 'cumulative_penalty': 0},
        mistaken: {...ordinary, 'cumulative_penalty': 50},
        mistakenReason: 'Penalty removed: the timer slip was a misread',
      ),
      _ => DemoFlight(ordinary),
    };
  }

  /// The F3J flight for a slot. The time stays well under the 600 second
```

#### Edit `packages/soar_score_data/test/seeding/demo_flight_test.dart`

Find:

```dart
    ]) {
      for (var contest = 1; contest <= 13; contest++) {
```

Replace with:

```dart
      core.DisciplineType.f3l,
      core.DisciplineType.f5l,
    ]) {
      for (var contest = 1; contest <= 15; contest++) {
```

Find:

```dart
                  components['no_altitude_recorded'] == true;
```

Replace with:

```dart
                  components['no_altitude_recorded'] == true ||
                  components['overflight_gt_30s'] == true ||
                  components['limiter_invalid'] == true;
```

Find:

```dart
              expect(components.keys, isNot(contains('landing')));
```

Replace with:

```dart
              expect(components.keys, isNot(contains('landing')));
              expect(components.keys, isNot(contains('late_landing')));
```

#### Edit `packages/soar_score_data/test/seeding/demo_data_seeder_test.dart`

Find:

```dart
    expect(await seeder.seed(), 13);
```

Replace with:

```dart
    expect(await seeder.seed(), 15);
```

#### Create `packages/soar_score_data/test/seeding/demo_res_scores_test.dart`

```dart
import 'package:soar_score_core/services/services.dart' as services;
import 'package:soar_score_core/soar_score_core.dart' as core;
import 'package:soar_score_data/soar_score_data.dart';
import 'package:test/test.dart';

import '../support/backends.dart';
import '../support/fixtures.dart';

void main() => forEachBackend(_tests);

const _f3l = 'Rocky Mountain F3L Classic';
const _f5l = 'High Plains F5L Sprint';

typedef _Flight = ({Map<String, Object?> components, core.FlightResult result});

/// The F3L and F5L demo contests, read back through the same services the
/// apps use: the stored results are the real calculation's, and the cases a
/// director meets in these classes are present.
void _tests(Backend backend) {
  late Installation inst;
  late Repository repository;
  late Map<String, core.Contest> contests;

  setUp(() async {
    inst = await Installation.open(backend);
    await SystemDataSeeder(inst.db).seed();
    repository = Repository(inst.db);
    await DemoDataSeeder(repository, localAccountId: core.Id.create()).seed();
    contests = {
      for (final c in await repository.contestRepository.getAll()) c.name: c,
    };
  });
  tearDown(() => inst.close());

  /// Every scored flight of the contest called [name], with its result.
  Future<List<_Flight>> flightsOf(String name) async {
    final id = contests[name]!.id;
    final results = {
      for (final f in await repository.flightResultRepository.listForContest(
        id,
      ))
        f.scorePlaceholderId: f,
    };
    return [
      for (final slot in (await services.ScoresService(
        repository,
      ).list(id)).slots)
        if (slot.officialScore case final official?)
          (
            components: official.components,
            result: results[slot.placeholder.id]!,
          ),
    ];
  }

  test('there is one scored contest of each class', () {
    expect(contests[_f3l]!.lifecycleState, core.LifecycleState.completed);
    expect(contests[_f3l]!.scoringAccess, core.ScoringAccess.closed);
    expect(contests[_f5l]!.lifecycleState, core.LifecycleState.running);
    expect(contests[_f5l]!.scoringAccess, core.ScoringAccess.open);
  });

  for (final (name, maximum, zeros, version, scored) in [
    (
      _f3l,
      360,
      {'out_of_bounds', 'overflight_gt_30s'},
      core.f3lCalculationVersion,
      40,
    ),
    (
      _f5l,
      390,
      {'out_of_bounds', 'overflight_gt_30s', 'limiter_invalid'},
      core.f5lCalculationVersion,
      44,
    ),
  ]) {
    test('$name: every flight has the raw score of its rules', () async {
      final flights = await flightsOf(name);
      expect(flights, hasLength(scored));
      for (final (:components, :result) in flights) {
        expect(result.calculationVersion, version);
        if (zeros.any((zero) => components[zero] == true)) {
          expect(result.outcome, core.FlightOutcome.zero);
          expect(result.rawPoints, 0, reason: '$components');
          continue;
        }
        final flown = components['time_flown']! as int;
        final counted = flown <= maximum ? flown : 2 * maximum - flown;
        final late = components['late_landing'] == true;
        final landing = late
            ? 0
            : int.parse((components['landing']! as String).split('_').last);
        final penalty = components['flight_penalty'] as int? ?? 0;
        expect(
          result.rawPoints,
          2 * counted + landing - penalty,
          reason: '$components',
        );
      }
    });

    test('$name: the cases of the class are there', () async {
      final flights = await flightsOf(name);
      _Flight only(bool Function(Map<String, Object?> c) test) =>
          flights.where((f) => test(f.components)).single;

      // 2 points for each of the maximum less 5 seconds, and no landing.
      final late = only((c) => c['late_landing'] == true);
      expect(late.result.rawPoints, 2 * (maximum - 5));
      expect(late.result.landingPoints, 0);

      // 75 seconds over the maximum still scores.
      final over = only((c) => c['time_flown'] == maximum + 75);
      expect(over.result.outcome, core.FlightOutcome.scored);
      expect(
        over.result.rawPoints,
        2 * (maximum - 75) + over.result.landingPoints!,
      );

      for (final zero in zeros) {
        expect(only((c) => c[zero] == true).components, {zero: true});
      }
      expect(only((c) => c['flight_penalty'] == 20).result.rawPoints, isNot(0));
      only((c) => c['cumulative_penalty'] == 30);
      for (final f in flights) {
        for (final key in [
          'launch_height',
          'motor_restart',
          'overflight_gt_one_min',
          if (!zeros.contains('limiter_invalid')) 'limiter_invalid',
        ]) {
          expect(f.components.keys, isNot(contains(key)));
        }
      }
    });
  }

  test(
    'the completed F3L contest drops a round and has final results',
    () async {
      final contest = contests[_f3l]!;
      final scores = await services.ScoresService(repository).list(contest.id);
      expect(scores.rounds, hasLength(5));
      expect(scores.rounds.every((round) => round.isComplete), isTrue);

      final results = await services.ResultsService(repository)
          .read(contest.id);
      expect(results.isStale, isFalse);
      final last = results.standings.where((s) => s.asOfRound == 5).toList();
      expect(last, hasLength(8));
      for (final standing in last) {
        expect(standing.droppedRounds, hasLength(1));
        expect(standing.isPreliminary, isFalse);
      }
    },
  );

  test('keeps the corrected scores and their reasons', () async {
    for (final name in [_f3l, _f5l]) {
      final scores = await services.ScoresService(repository)
          .list(contests[name]!.id);
      expect(
        [
          for (final slot in scores.slots)
            if (slot.officialScore?.scoreRevision == 2)
              slot.officialScore!.reason,
        ],
        unorderedEquals([
          'Timer misread',
          'Penalty removed: the timer slip was a misread',
        ]),
        reason: name,
      );
    }
  });

  test('the running F5L contest has submissions waiting', () async {
    final contest = contests[_f5l]!;
    final scores = await services.ScoresService(repository).list(contest.id);
    expect(scores.rounds.first.isComplete, isTrue);
    expect(scores.rounds.last.scored, 0);
    expect(scores.slots.where((s) => s.pendingAttempt != null), hasLength(3));
    expect(
      scores.slots.where(
        (s) => s.placeholder.state == core.ScorePlaceholderState.inReview,
      ),
      hasLength(1),
    );
    final results = await services.ResultsService(repository).read(contest.id);
    expect(results.isStale, isFalse);
    expect(results.standings, hasLength(10));
  });

  test('each class has a saved set of settings', () async {
    final presets = await repository.contestConfigurationPresetRepository
        .listForOwner(contests[_f3l]!.ownerAccountId!);
    final drops = {
      for (final p in presets) p.name: p.config.core['drop_after_rounds'],
    };
    expect(drops['Club F3L'], [5]);
    expect(drops['Club F5L'], [6]);
    expect(drops['Club F3J'], isEmpty);
  });
}
```

## Step 3: the demo contests in all three apps

```bash
dart run .dart_tool/apply_plan.dart plan/implementation/f3l-f5l/1266-demo-and-e2e.md "Step 3"
```

Expected last line: `2 blocks applied to 2 files.`

```bash
dart format apps/soar_score_server/test apps/soar_score_contest/test/server
(cd apps/soar_score_server && dart analyze --fatal-infos && dart test test/api_slice/demo_res_slice_test.dart test/e2e_database_test.dart)
(cd apps/soar_score_contest && flutter test test/server/embedded_server_test.dart)
```

Expected: `0 changed`; `No issues found!`; `All tests passed!` twice. The first test reads the two contests through the routes of the contest app, the public site and the self-scoring app.

#### Create `apps/soar_score_server/test/api_slice/demo_res_slice_test.dart`

```dart
import 'dart:convert';

import 'package:shelf/shelf.dart';
import 'package:soar_score_api_handlers/soar_score_api_handlers.dart';
import 'package:soar_score_core/soar_score_core.dart' as core;
import 'package:soar_score_data/soar_score_data.dart';
import 'package:soar_score_server/handler.dart';
import 'package:test/test.dart';

import 'slice_client.dart';

const _secret = 'a-test-secret-that-is-at-least-32-bytes-long';

/// The F3L and F5L demo contests through the three APIs the apps read: the
/// director's (contest app), the public one (public site) and the pilot's
/// (self-scoring app).
void main() {
  final postgresMissing = PostgresConfig.fromEnvironment() == null;
  for (final backend in SliceBackend.values) {
    group(
      backend.name,
      () => _tests(backend),
      skip: backend == SliceBackend.postgres && postgresMissing
          ? 'no PostgreSQL instance configured (set DATABASE_URL or POSTGRES_PASSWORD)'
          : false,
    );
  }
}

void _tests(SliceBackend backend) {
  late SliceClient api;
  late core.Repository repository;
  late List<Map<String, Object?>> contests;

  setUp(() async {
    api = await SliceClient.open(backend);
    repository = Repository(api.database);
    await DemoDataSeeder(repository, localAccountId: api.director).seed();
    contests = ((await api.expectOk('GET', '/contests'))['contests']! as List)
        .cast<Map<String, Object?>>();
  });
  tearDown(() => api.close());

  for (final (discipline, name, zeros, pilots) in [
    (
      'F3L',
      'Rocky Mountain F3L Classic',
      {'out_of_bounds', 'overflight_gt_30s'},
      8,
    ),
    (
      'F5L',
      'High Plains F5L Sprint',
      {'out_of_bounds', 'overflight_gt_30s', 'limiter_invalid'},
      10,
    ),
  ]) {
    test('$name shows in the contest app and, published, in public', () async {
      final contest = contests.singleWhere((c) => c['name'] == name);
      final published = await api.expectOk(
        'POST',
        '/contests/${contest['id']}/publication',
        status: 201,
        body: {
          'client_mutation_id': 'publish-$discipline',
          'source_contest_revision': contest['revision'],
        },
      );
      final answer = await api.publicGet(
        '/publications/${published['publication_id']}',
      );
      expect(answer.status, 200);
      expect(answer.body['discipline_type'], discipline);
      final scores = (answer.body['scores']! as List)
          .cast<Map<String, Object?>>();
      final shown = {
        for (final score in scores)
          for (final MapEntry(:key, :value)
              in (score['raw_components']! as Map<String, Object?>).entries)
            if (value == true) key,
      };
      expect(shown, {...zeros, 'late_landing'});
      final standings =
          (((answer.body['standings']! as Map)['rounds']! as List).first
                  as Map)['pilots']!
              as List;
      expect(standings, hasLength(pilots));
    });
  }

  test(
    'a pilot of the running F5L contest sees the form and results',
    () async {
      final contest = contests.singleWhere(
        (c) => c['name'] == 'High Plains F5L Sprint',
      );
      final contestId = core.Id.parse(contest['id']! as String);
      final service = core.InvitationService(
        repository,
        core.InvitationCodec.fromText(_secret),
      );
      final pilot =
          (await repository.contestParticipationRepository.listForContest(
            contestId,
          )).first;
      final issued = await service.issue(
        contestId: contestId,
        participationId: pilot.id,
        issuedBy: api.director,
        clientMutationId: 'issue-1',
      );
      final token = (await service.resolve(issued.credential)).sessionToken;
      final handler = createServerHandler(
        api.database,
        authMiddleware: fixedPrincipal(Principal(accountId: api.director)),
        invitationSecret: _secret,
      );
      Future<Map<String, Object?>> read(String path) async {
        final response = await handler(
          Request(
            'GET',
            Uri.parse('http://localhost/api/v1/self-scoring$path'),
            headers: {'authorization': 'Bearer $token'},
          ),
        );
        final text = await response.readAsString();
        expect(response.statusCode, 200, reason: text);
        return jsonDecode(text) as Map<String, Object?>;
      }

      final entry = await read('/rounds/6/entry');
      expect(entry['target_time'], 390);
      expect(entry['working_time'], 540);
      final results = await read('/rounds/1/group-results');
      expect(results['rows'], isNotEmpty);
    },
  );
}
```

#### Edit `apps/soar_score_contest/test/server/embedded_server_test.dart`

Find:

```dart
      expect(seeded, hasLength(13));
```

Replace with:

```dart
      expect(seeded, hasLength(15));
```

## Step 4: the contest app journey

```bash
dart run .dart_tool/apply_plan.dart plan/implementation/f3l-f5l/1266-demo-and-e2e.md "Step 4"
```

Expected last line: `7 blocks applied to 4 files.`

```bash
dart format apps/soar_score_contest/integration_test
(cd apps/soar_score_contest && dart analyze --fatal-infos integration_test)
bash -n scripts/e2e-contest.sh && echo ok
```

Expected: `0 changed`; `No issues found!`; `ok`. The journey itself runs in step 7.

It is one new file for both classes. `apps/soar_score_contest/AGENTS.md` allows a file of its own only with a reason: the lifecycle journey types a launch height, which these classes do not have. Two contests take about 4 minutes in a browser, so the scripts give this file 600 seconds instead of 300.

Hand-computed scores, two points for each counted second plus the landing. The group score is the raw score divided by the best one, times 1000, without decimals:

| F3L            | Entered              | Raw | Score | After Avery is corrected to 7:04    |
| -------------- | -------------------- | --- | ----- | ----------------------------------- |
| Avery Brooks   | 6:04, landing 100    | 812 | 1000  | 296 s counted, 592 + 100 = 692: 859 |
| Blake Castillo | 5:55, landing 96     | 806 | 993   | 1000                                |
| Casey Dunn     | 7:30, landing 90     | 630 | 776   | 782                                 |
| Devon Ellis    | 5:00, late landing   | 600 | 739   | 744                                 |
| Emery Foster   | over 30 seconds late | 0   | 0     | 0                                   |

| F5L            | Entered                | Raw | Score | After Devon is corrected to 6:30, landing 100 |
| -------------- | ---------------------- | --- | ----- | --------------------------------------------- |
| Avery Brooks   | 6:30, landing 99       | 879 | 1000  | 999                                           |
| Blake Castillo | 6:37, landing 91       | 857 | 975   | 974                                           |
| Casey Dunn     | 6:12, landing 100      | 844 | 960   | 959                                           |
| Devon Ellis    | launch limiter invalid | 0   | 0     | 780 + 100 = 880: 1000                         |

#### Create `apps/soar_score_contest/integration_test/res_contest_journey_test.dart`

```dart
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:soar_score_contest/services/scoring/scoring_row.dart';
import 'package:soar_score_contest/services/reports/standings/standings_table.dart';
import 'package:soar_score_contest/widgets/reports/standings/standings_table_view.dart';

import 'journey/journey.dart';
import 'journey/scoring_steps.dart';
import 'support/configuration_fields.dart';
import 'support/interact.dart';
import 'support/launch_app.dart';
import 'support/open_demo_contest.dart';
import 'support/pump_until_gone.dart';
import 'support/wizard_steps.dart';

/// F3L and F5L, each from the wizard to corrected standings: a one-round
/// contest the director draws, scores by hand, corrects and ranks.
///
/// Both classes share one launch, because they share one scoring model and
/// every test file costs a full launch. The flow is not part of the lifecycle
/// journey: that one is F5J specific, and its scoring steps type a launch
/// height, which neither class scores. See "Standalone files" in
/// `apps/soar_score_contest/AGENTS.md`.
///
/// The expected scores come from the worked examples in
/// `plan/business-requirements/disciplines/f3l.md` and `f5l.md`.
void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('F3L and F5L contests: create, draw, score, correct, rank', (
    tester,
  ) async {
    final journey = Journey(tester, binding);
    await journey.phase(1, 'Start', () async {
      await journey.step('Launch the app', () => openMainPage(tester));
    });
    for (final (index, contest) in _contests.indexed) {
      await _runContest(journey, 2 + 4 * index, contest);
    }
    journey.finish();
  }, timeout: const Timeout(Duration(minutes: 10)));
}

/// One flight as the director enters it. [status] is the switch turned on:
/// `late` keeps the time, every other one is a zero without a time. [landing]
/// is typed as table points.
typedef _Flight = ({String? time, String? landing, String? status});

class _ResContest {
  const _ResContest({
    required this.discipline,
    required this.maximum,
    required this.switches,
    required this.absent,
    required this.flights,
    required this.zero,
    required this.zeroText,
    required this.scores,
    required this.corrected,
    required this.correction,
    required this.correctedScores,
  });

  final String discipline;

  /// The maximum flight time as the configuration page shows it.
  final String maximum;

  /// The switches the row offers, and the ones it must not.
  final List<String> switches;
  final List<String> absent;

  final Map<String, _Flight> flights;

  /// The pilot with the zero, and what the history calls it.
  final String zero;
  final String zeroText;

  /// The expected contest scores, best first, before the correction.
  final Map<String, int> scores;

  /// The pilot whose score is corrected, to what, and the scores after it.
  final String corrected;
  final _Flight correction;
  final Map<String, int> correctedScores;

  String get name => 'E2E $discipline 2026';
}

const _avery = 'Avery Brooks';
const _blake = 'Blake Castillo';
const _casey = 'Casey Dunn';
const _devon = 'Devon Ellis';
const _emery = 'Emery Foster';

const _contests = [
  // Raw scores, two points for each counted second plus the landing:
  // Avery  6:04, 4 s over, counts as 356 s: 712 + 100 = 812
  // Blake  5:55:                            710 +  96 = 806
  // Casey  7:30, 90 s over, counts as 270 s: 540 + 90 = 630
  // Devon  5:00, landed late:                600 +  0 = 600
  // Emery  over 30 seconds late:                          0
  // Corrected, Avery flew 7:04, counts as 296 s: 592 + 100 = 692.
  _ResContest(
    discipline: 'F3L',
    maximum: '6:00',
    switches: ['late', 'oob', 'over30'],
    absent: ['limiter', 'overflight', 'restart', 'noalt'],
    flights: {
      _avery: (time: '604', landing: '100', status: null),
      _blake: (time: '555', landing: '96', status: null),
      _casey: (time: '730', landing: '90', status: null),
      _devon: (time: '500', landing: null, status: 'late'),
      _emery: (time: null, landing: null, status: 'over30'),
    },
    zero: _emery,
    zeroText: 'Over 30 seconds late',
    scores: {_avery: 1000, _blake: 993, _casey: 776, _devon: 739, _emery: 0},
    corrected: _avery,
    correction: (time: '704', landing: '100', status: null),
    correctedScores: {
      _blake: 1000,
      _avery: 859,
      _casey: 782,
      _devon: 744,
      _emery: 0,
    },
  ),
  // Avery  6:30:                            780 +  99 = 879
  // Blake  6:37, 7 s over, counts as 383 s: 766 +  91 = 857
  // Casey  6:12:                            744 + 100 = 844
  // Devon  launch limiter invalid:                        0
  // Corrected, the limiter was right: 6:30, 780 + 100 = 880.
  _ResContest(
    discipline: 'F5L',
    maximum: '6:30',
    switches: ['late', 'oob', 'over30', 'limiter'],
    absent: ['overflight', 'restart', 'noalt'],
    flights: {
      _avery: (time: '630', landing: '99', status: null),
      _blake: (time: '637', landing: '91', status: null),
      _casey: (time: '612', landing: '100', status: null),
      _devon: (time: null, landing: null, status: 'limiter'),
    },
    zero: _devon,
    zeroText: 'Launch limiter invalid',
    scores: {_avery: 1000, _blake: 975, _casey: 960, _devon: 0},
    corrected: _devon,
    correction: (time: '630', landing: '100', status: null),
    correctedScores: {_devon: 1000, _avery: 999, _blake: 974, _casey: 959},
  ),
];

Finder _key(String key) => find.byKey(ValueKey(key));

/// The four phases of one contest, numbered from [first].
Future<void> _runContest(
  Journey journey,
  int first,
  _ResContest contest,
) async {
  final tester = journey.tester;
  final discipline = contest.discipline;

  Future<void> inContest(Future<void> Function() body) async {
    await goToMainPage(tester);
    await openContest(tester, contest.name);
    await body();
  }

  await journey.phase(first, '$discipline: create', () async {
    await journey.step('$discipline: fill the wizard and create', () async {
      await goToMainPage(tester);
      await openWizard(tester);
      await enterWizardDetails(tester, contest.name);
      await enterIn(tester, _key('contest-city'), 'Golden');
      await enterIn(tester, _key('contest-region'), 'CO');
      await wizardPrimary(tester);

      await pumpUntilStep(tester, 'Discipline');
      await tapVisible(tester, _key('discipline-$discipline'));
      await wizardPrimary(tester);

      // Participant options: none (no teams, classes or roles).
      await pumpUntilStep(tester, 'Participant options');
      await wizardPrimary(tester);

      await pumpUntilStep(tester, 'Participants');
      for (final name in contest.flights.keys) {
        await addWizardPilot(tester, name);
      }
      await wizardPrimary(tester);

      await pumpUntilStep(tester, 'Scoring & publication');
      await wizardPrimary(tester);

      await pumpUntilStep(tester, 'Draw options');
      await enterIn(tester, fieldWithKey('groups-per-round'), '1');
      await enterIn(tester, fieldWithKey('preliminary-rounds'), '1');
      await wizardPrimary(tester);

      await pumpUntilStep(tester, 'Summary & create');
      expect(_key('wizard-blocked-reason'), findsNothing);
      await wizardPrimary(tester);
      // The wizard's summary has the label too: wait until Create has left it.
      await pumpUntilGone(tester, _key('summary-Details'));
      await pumpUntilFound(tester, find.text('Scoring pilots'));
      expect(
        configurationCount(tester, 'Scoring pilots'),
        contest.flights.length,
      );
    });
  });

  await journey.phase(first + 1, '$discipline: draw', () async {
    await journey.step(
      '$discipline: the class defaults are in the configuration',
      () => inContest(() async {
        await openConfiguration(tester);
        expect(_textOf(tester, 'field-d_target_time'), contest.maximum);
        expect(_textOf(tester, 'field-d_working_time'), '9:00');
        expect(radioValue(tester, 'group_score_mode'), 'Normalized');
        // Scores count as soon as the director saves them.
        await tapRadio(tester, 'scores_become_official', 'Manually');
        await tapVisible(
          tester,
          find.widgetWithText(FilledButton, 'Save configuration'),
        );
        await pumpUntilFound(
          tester,
          find.textContaining('Configuration saved as revision'),
        );
      }),
    );

    await journey.step(
      '$discipline: draw the one-round matrix',
      () => inContest(() async {
        await tapRail(tester, 'Matrix');
        await pumpUntilFound(tester, find.text('No matrix drawn yet'));
        await tapVisible(tester, _key('draw-button'));
        await pumpUntilFound(tester, find.text('Draw the matrix?'));
        await tester.tap(_key('confirm-draw'));
        await pumpUntilFound(tester, _key('fairness-score'));
        expect(find.text('Round 1'), findsOneWidget);
      }),
    );
  });

  await journey.phase(first + 2, '$discipline: score', () async {
    await journey.step(
      '$discipline: the form offers the switches of the class only',
      () => inContest(() async {
        await openRoundGroup(tester, 1, 1);
        final row = await _row(tester, contest.flights.keys.first);
        final id = row.id.value;
        await _openRow(tester, row);
        for (final name in contest.switches) {
          expect(_key('score-$name-$id'), findsOneWidget, reason: name);
        }
        for (final name in contest.absent) {
          expect(_key('score-$name-$id'), findsNothing, reason: name);
        }
        expect(_key('score-height-$id'), findsNothing);
        // The working time is the limit, and the maximum flight time is not.
        final time = fieldWithKey('score-time-$id');
        await enterIn(tester, time, '900');
        await pumpUntilFound(tester, _key('score-time-error'));
        await enterIn(tester, time, '859');
        await pumpUntilGone(tester, _key('score-time-error'));
        await tapVisible(tester, _key('score-revert-$id'));
        await pumpUntilGone(tester, find.text('1 unsaved row'));
      }),
    );

    await journey.step(
      '$discipline: enter every flight',
      () => inContest(() async {
        await openRoundGroup(tester, 1, 1);
        for (final MapEntry(key: name, value: flight)
            in contest.flights.entries) {
          await _enterFlight(tester, await _row(tester, name), flight);
        }
        expectGroupScored(tester);
      }),
    );

    await journey.step(
      '$discipline: the history names the zero condition',
      () => inContest(() async {
        await openRoundGroup(tester, 1, 1);
        await openRowHistory(tester, await _row(tester, contest.zero));
        await pumpUntilFound(tester, find.text('Revision 1'));
        expect(find.textContaining(contest.zeroText), findsWidgets);
        await closeHistory(tester);
      }),
    );
  });

  await journey.phase(first + 3, '$discipline: rank and correct', () async {
    await journey.step(
      '$discipline: the standings follow the rules of the class',
      () => inContest(() => _expectStandings(tester, contest.scores)),
    );

    await journey.step(
      '$discipline: correct ${contest.corrected}',
      () => inContest(() async {
        await openRoundGroup(tester, 1, 1);
        final row = await _row(tester, contest.corrected);
        await _openRow(tester, row);
        final before = contest.flights[contest.corrected]!;
        if (before.status case final status?) {
          await tapVisible(tester, _key('score-$status-${row.id.value}'));
        }
        await _type(tester, row, contest.correction);
        await pumpUntilFound(tester, find.text('1 unsaved row'));
        await tapVisible(tester, _key('score-save-${row.id.value}'));
        await pumpUntilGone(tester, find.text('1 unsaved row'));
        await openRowHistory(tester, row);
        await pumpUntilFound(tester, find.text('Revision 2'));
        expect(find.text('Current'), findsOneWidget);
        expect(find.text('Replaced'), findsOneWidget);
        await closeHistory(tester);
      }),
    );

    await journey.step(
      '$discipline: the standings follow the correction',
      () => inContest(() => _expectStandings(tester, contest.correctedScores)),
    );
  });
}

/// The text of the `TextField` in the configuration row called [key].
String _textOf(WidgetTester tester, String key) =>
    tester.widget<TextField>(fieldWithKey(key)).controller!.text;

/// Opens the standings report and checks that it ranks the pilots in the
/// order of [scores], with those contest scores.
Future<void> _expectStandings(
  WidgetTester tester,
  Map<String, int> scores,
) async {
  await tapRail(tester, 'Reports');
  await pumpUntilFound(tester, find.text('Reports are built from'));
  await tapVisible(tester, _key('report-open-standings'));
  await pumpUntilFound(tester, find.text('Rank'));
  final List<StandingsRow> rows = tester
      .widgetList<StandingsTableView>(find.byType(StandingsTableView))
      .first
      .table
      .rows;
  expect(
    [for (final r in rows) (r.place, r.pilot.givenSurname, r.total)],
    [
      for (final (index, MapEntry(key: name, value: score))
          in scores.entries.indexed)
        (index + 1, name, score),
    ],
  );
}

/// The row of the pilot called [name] in the open group.
Future<ScoringRow> _row(WidgetTester tester, String name) async {
  final row = await rowOf(tester, name);
  expect(row, isNotNull, reason: '$name has no row in the open group');
  return row!;
}

/// Opens the entry form of [row]. The row shows its time field before it is
/// open, so the band below it (the landings and switches) tells. Saving one row
/// opens the next a moment later, and a tap on an open row closes it, so look
/// before each tap.
Future<void> _openRow(WidgetTester tester, ScoringRow row) async {
  final id = row.id.value;
  for (var attempt = 0; attempt < 3; attempt++) {
    await tester.pump(const Duration(milliseconds: 500));
    if (_key('score-band-$id').evaluate().isNotEmpty) return;
    if (_key('score-row-$id').evaluate().isEmpty) {
      await rowOf(tester, row.pilot.name);
    }
    await tapVisible(tester, _key('score-row-$id'));
  }
  await pumpUntilFound(tester, _key('score-band-$id'));
}

/// Enters [flight] in the open form of [row].
Future<void> _type(WidgetTester tester, ScoringRow row, _Flight flight) async {
  final id = row.id.value;
  if (flight.time case final time?) {
    await enterIn(tester, fieldWithKey('score-time-$id'), time);
  }
  if (flight.landing case final landing?) {
    final field = fieldWithKey('score-landing-$id');
    await enterIn(tester, field, landing);
    expect(tester.widget<TextField>(field).controller!.text, landing);
  }
  if (flight.status case final status?) {
    await tapVisible(tester, _key('score-$status-$id'));
    if (flight.time == null) {
      // A zero turns the measurements off and has to be confirmed.
      expect(
        tester.widget<TextField>(fieldWithKey('score-time-$id')).enabled,
        isFalse,
      );
      await tapVisible(tester, _key('score-confirm-zero-$id'));
    }
  }
}

/// Opens [row], enters [flight] and saves it, waiting until the group's
/// official count has gone up.
Future<void> _enterFlight(
  WidgetTester tester,
  ScoringRow row,
  _Flight flight,
) async {
  await _openRow(tester, row);
  await _type(tester, row, flight);
  final expected = groupStripCounts(tester).$3 + 1;
  await tapVisible(tester, _key('score-save-${row.id.value}'));
  final end = DateTime.now().add(const Duration(seconds: 30));
  while (DateTime.now().isBefore(end)) {
    await tester.pump(const Duration(milliseconds: 200));
    if (groupStripCounts(tester).$3 >= expected) return;
  }
  fail('The score of ${row.pilot.name} did not become official.');
}
```

#### Edit `apps/soar_score_contest/integration_test/journey/phase_1_start.dart`

Find:

```dart
      'Winter ALES Classic',
```

Replace with:

```dart
      'Winter ALES Classic',
      'Rocky Mountain F3L Classic',
      'High Plains F5L Sprint',
```

#### Edit `scripts/e2e-contest.sh`

Find:

```bash
# long contest_lifecycle_journey_test.dart gets 1800 seconds by default;
```

Replace with:

```bash
# long contest_lifecycle_journey_test.dart gets 1800 seconds by default, and
# res_contest_journey_test.dart (two contests) 600;
```

Find:

```bash
  # lifecycle journey and 300 for the rest.
```

Replace with:

```bash
  # lifecycle journey, 600 for the two contests of the F3L and F5L journey and
  # 300 for the rest.
```

Find:

```bash
    elif [ "$(basename "$1")" = contest_lifecycle_journey_test.dart ]; then echo 1800
```

Replace with:

```bash
    elif [ "$(basename "$1")" = contest_lifecycle_journey_test.dart ]; then echo 1800
    elif [ "$(basename "$1")" = res_contest_journey_test.dart ]; then echo 600
```

#### Edit `scripts/e2e-contest.ps1`

Find:

```powershell
# long contest_lifecycle_journey_test.dart gets 1800 seconds by default;
```

Replace with:

```powershell
# long contest_lifecycle_journey_test.dart gets 1800 seconds by default, and
# res_contest_journey_test.dart (two contests) 600;
```

Find:

```powershell
                if ($file.Name -eq 'contest_lifecycle_journey_test.dart') { $testTimeout = 1800 }
```

Replace with:

```powershell
                if ($file.Name -eq 'contest_lifecycle_journey_test.dart') { $testTimeout = 1800 }
                if ($file.Name -eq 'res_contest_journey_test.dart') { $testTimeout = 600 }
```

## Step 5: the self-scoring journey

```bash
dart run .dart_tool/apply_plan.dart plan/implementation/f3l-f5l/1266-demo-and-e2e.md "Step 5"
```

Expected last line: `7 blocks applied to 2 files.`

```bash
dart format apps/soar_score_self_score/integration_test
(cd apps/soar_score_self_score && dart analyze --fatal-infos integration_test)
```

Expected: `0 changed`; `No issues found!`. Phase 10 gets 14 new steps, 7 for each class.

#### Edit `apps/soar_score_self_score/integration_test/support/director_api.dart`

Find:

```dart
const thermalProfileId = '019a3c4b-8f2a-7b1c-9d4e-6f5a3b2c3c01';
```

Replace with:

```dart
const thermalProfileId = '019a3c4b-8f2a-7b1c-9d4e-6f5a3b2c3c01';
const f3lProfileId = '019a3c50-8f2a-7b1c-9d4e-6f5a3b2c1a01';
const f5lProfileId = '019a3c51-8f2a-7b1c-9d4e-6f5a3b2c1a01';
```

#### Edit `apps/soar_score_self_score/integration_test/journey/phase_10_disciplines.dart`

Find:

```dart
    required this.absent,
```

Replace with:

```dart
    required this.absent,
    this.zero,
```

Find:

```dart
  final List<String> absent;
```

Replace with:

```dart
  final List<String> absent;

  /// For F3L and F5L: the switch of a zero condition the pilot enters in
  /// round 2, after a time of the 9:00 working time was refused.
  final String? zero;
```

Find:

```dart
const _overflight = 'Over-flight of more than one minute';
```

Replace with:

```dart
const _overflight = 'Over-flight of more than one minute';
const _over30 = 'Over 30 seconds late';
const _limiter = 'Launch limiter invalid';
```

Find:

```dart
  ),
];
```

Replace with:

```dart
  ),
  _Discipline(
    name: 'F3L',
    profileId: f3lProfileId,
    options: {'target_time': 360, 'working_time': 540},
    offset: 0x40000,
    // Four seconds over the 6:00 maximum still scores.
    time: '604',
    reviewTime: '555',
    present: ['Time flown', 'Late landing', 'Out of bounds', _over30],
    absent: [
      'Launch height (m)',
      'Motor restart',
      'No altitude recorded',
      _overflight,
      _limiter,
    ],
    zero: _over30,
  ),
  _Discipline(
    name: 'F5L',
    profileId: f5lProfileId,
    options: {'target_time': 390, 'working_time': 540},
    offset: 0x50000,
    // Seven seconds over the 6:30 maximum still scores.
    time: '637',
    reviewTime: '630',
    present: ['Time flown', 'Late landing', 'Out of bounds', _over30, _limiter],
    absent: [
      'Launch height (m)',
      'Motor restart',
      'No altitude recorded',
      _overflight,
    ],
    zero: _limiter,
  ),
];
```

Find:

```dart
/// other duration disciplines (F3J, ALES, Thermal Duration). Each has its own
/// contest, set up through the API, and the form follows the contest's
```

Replace with:

```dart
/// other duration disciplines (F3J, ALES, Thermal Duration, F3L, F5L). Each has
/// its own contest, set up through the API, and the form follows the contest's
```

Find:

```dart
      }
    }
```

Replace with:

```dart
      }
      if (discipline.zero case final zero?) {
        await journey.step(
          '${discipline.name}: a zero condition replaces the time',
          () async {
            await openPath(tester, scoreEntryPath(contest.id, pilotId, '2'));
            await pumpUntilFound(tester, find.text('Time flown'));
            await tester.enterText(await fieldFor(tester, 'Time flown'), '900');
            await tester.pump(const Duration(milliseconds: 300));
            expect(
              find.text('The time must be under the working time of 9:00.'),
              findsOneWidget,
            );
            await tapVisible(tester, find.text(zero));
            await tester.pump(const Duration(milliseconds: 300));
            expect(
              tester
                  .widget<TextField>(await fieldFor(tester, 'Time flown'))
                  .controller!
                  .text,
              isEmpty,
            );
            await tapVisible(tester, find.text('Submit score'));
            await pumpUntilFound(tester, find.textContaining('Score: '));
          },
        );
        await journey.step(
          '${discipline.name}: the group results name the zero',
          () async {
            await tapVisible(tester, find.text('See group results'));
            await pumpUntilFound(
              tester,
              find.textContaining('Zero: ${zero.toLowerCase()}'),
            );
          },
        );
      }
    }
```

## Step 6: the documents

```bash
dart run .dart_tool/apply_plan.dart plan/implementation/f3l-f5l/1266-demo-and-e2e.md "Step 6"
```

Expected last line: `12 blocks applied to 4 files.`

```bash
npx prettier --write docs/discipline-final-check.md apps/soar_score_contest/AGENTS.md apps/soar_score_contest/README.md apps/soar_score_self_score/AGENTS.md
npx prettier --check "**/*.md"
```

Expected: `All matched files use Prettier code style!`.

#### Edit `docs/discipline-final-check.md`

Find:

```text
# Discipline final check (ALES, F3J, F5J, Thermal Duration)
```

Replace with:

```text
# Discipline final check (ALES, F3J, F5J, Thermal Duration, F3L, F5L)
```

Find:

```text
## The four disciplines
```

Replace with:

```text
## The six disciplines
```

Find:

```text
| Step                                                                          | F5J                                                                                                                                | F3J                                                                         | ALES                                                                        | Thermal Duration                                                            |
| ----------------------------------------------------------------------------- | ---------------------------------------------------------------------------------------------------------------------------------- | --------------------------------------------------------------------------- | --------------------------------------------------------------------------- | --------------------------------------------------------------------------- |
| Create, configure, draw, director entry, officialize, standings (contest app) | by hand: `contest_lifecycle_journey_test.dart`                                                                                     | by hand: `f3j_contest_journey_test.dart`                                    | by hand: `ales_contest_journey_test.dart`                                   | by hand: `thermal_contest_journey_test.dart`                                |
| Same path through the server API, publish, read publicly                      | CI: `f5j_slice_test.dart`; also by hand: the hosted lifecycle journey                                                              | CI: `f3j_slice_test.dart`                                                   | CI: `ales_slice_test.dart`                                                  | CI: `thermal_slice_test.dart`                                               |
| Participant entry context, submission, preliminary vs official, results       | CI: `participant_disciplines_slice_test.dart` covers F3J, ALES and Thermal only; by hand: `self_score_lifecycle_journey_test.dart` | CI: `participant_disciplines_slice_test.dart`; by hand: self-score phase 10 | CI: `participant_disciplines_slice_test.dart`; by hand: self-score phase 10 | CI: `participant_disciplines_slice_test.dart`; by hand: self-score phase 10 |
| Scored demo contest                                                           | CI: demo seeding tests (#592)                                                                                                      | CI: demo seeding tests (#592)                                               | CI: demo seeding tests (#592)                                               | CI: demo seeding tests (#592)                                               |
```

Replace with:

```text
| Step                                                                          | F5J                                                                                                                         | F3J                                                                         | ALES                                                                        | Thermal Duration                                                            | F3L                                                                                | F5L                                                                                |
| ----------------------------------------------------------------------------- | --------------------------------------------------------------------------------------------------------------------------- | --------------------------------------------------------------------------- | --------------------------------------------------------------------------- | --------------------------------------------------------------------------- | ---------------------------------------------------------------------------------- | ---------------------------------------------------------------------------------- |
| Create, configure, draw, director entry, officialize, standings (contest app) | by hand: `contest_lifecycle_journey_test.dart`                                                                              | by hand: `f3j_contest_journey_test.dart`                                    | by hand: `ales_contest_journey_test.dart`                                   | by hand: `thermal_contest_journey_test.dart`                                | by hand: `res_contest_journey_test.dart`                                           | by hand: `res_contest_journey_test.dart`                                           |
| Same path through the server API, publish, read publicly                      | CI: `f5j_slice_test.dart`; also by hand: the hosted lifecycle journey                                                       | CI: `f3j_slice_test.dart`                                                   | CI: `ales_slice_test.dart`                                                  | CI: `thermal_slice_test.dart`                                               | CI: `res_slice_test.dart`                                                          | CI: `res_slice_test.dart`                                                          |
| Participant entry context, submission, preliminary vs official, results       | CI: `participant_disciplines_slice_test.dart` covers the other five only; by hand: `self_score_lifecycle_journey_test.dart` | CI: `participant_disciplines_slice_test.dart`; by hand: self-score phase 10 | CI: `participant_disciplines_slice_test.dart`; by hand: self-score phase 10 | CI: `participant_disciplines_slice_test.dart`; by hand: self-score phase 10 | CI: `participant_disciplines_slice_test.dart`; by hand: self-score phase 10        | CI: `participant_disciplines_slice_test.dart`; by hand: self-score phase 10        |
| Scored demo contest                                                           | CI: demo seeding tests (#592)                                                                                               | CI: demo seeding tests (#592)                                               | CI: demo seeding tests (#592)                                               | CI: demo seeding tests (#592)                                               | CI: `demo_res_scores_test.dart` and, in all three APIs, `demo_res_slice_test.dart` | CI: `demo_res_scores_test.dart` and, in all three APIs, `demo_res_slice_test.dart` |
```

Find:

```text
- The score breakdown carries the discipline's own components: F5J launch height, F3J late landing and its fixed 30 point penalty, ALES motor restart and over-flight, Thermal over-flight and the landing tape.
- The entry form offers only the fields the profile has (no launch height outside F5J, no late landing in ALES or Thermal, no motor restart in F3J, Thermal, F3L or F5L). F3L and F5L are not in the table above yet; their director entry is checked by `scoring_res_test.dart` and, against the real service, `res_scoring_embedded_test.dart`. The contest app suggests the over-flight status when a time is more than a minute past the target time.
```

Replace with:

```text
- The score breakdown carries the discipline's own components: F5J launch height, F3J late landing and its fixed 30 point penalty, ALES motor restart and over-flight, Thermal over-flight and the landing tape, F3L and F5L two points per second with the late landing (no landing points, no penalty) and the over-30-seconds zero, and F5L the launch limiter zero.
- The entry form offers only the fields the profile has (no launch height outside F5J, no late landing in ALES or Thermal, no motor restart in F3J, Thermal, F3L or F5L). The switches of F3L and F5L are also checked by `scoring_res_test.dart` and, against the real service, `res_scoring_embedded_test.dart`. The contest app suggests the over-flight status when a time is more than a minute past the target time.
```

Find:

```text
- Thermal Duration: the 100 inch tape table, the over-target penalty and the zero statuses follow the document.
```

Replace with:

```text
- Thermal Duration: the 100 inch tape table, the over-target penalty and the zero statuses follow the document.
- F3L and F5L: the worked examples of both documents are in `recalculate_res_contest_test.dart`, and `res_contest_journey_test.dart` enters flights of both classes and checks the contest scores and their order by hand-computed numbers.
```

Find:

```text
1. In the contest app, create an F3J, an ALES and a Thermal Duration contest from the wizard, draw one round and enter three flights each (include an over-flight in ALES and a late landing in F3J). Mark them official.
```

Replace with:

```text
1. In the contest app, create an F3J, an ALES, a Thermal Duration, an F3L and an F5L contest from the wizard, draw one round and enter three flights each (include an over-flight in ALES, a late landing in F3J and F3L, a flight over the maximum flight time in F3L and an invalid launch limiter in F5L). Mark them official.
```

#### Edit `apps/soar_score_contest/AGENTS.md`

Find:

```text
    - Per-file timeout (web runs only): 1800 s for the lifecycle file (about 13 minutes on web), 300 s for the others; `E2E_TEST_TIMEOUT` overrides it for every file.
```

Replace with:

```text
    - Per-file timeout (web runs only): 1800 s for the lifecycle file (about 13 minutes on web), 600 s for `res_contest_journey_test.dart` (two contests, about 4 minutes), 300 s for the others; `E2E_TEST_TIMEOUT` overrides it for every file.
```

Find:

```text
    - `ales_contest_journey_test.dart`: the ALES flow end to end, for the same reason: the lifecycle journey types a launch height, which ALES does not score.
```

Replace with:

```text
    - `ales_contest_journey_test.dart`: the ALES flow end to end, for the same reason: the lifecycle journey types a launch height, which ALES does not score.
    - `res_contest_journey_test.dart`: the F3L and F5L flows end to end, for the same reason. Both classes share one file and one launch, because they share one scoring model.
```

Find:

```text
`contest_lifecycle_journey_test.dart` gets 1800 s (others 300 s). Journeys must run on both targets;
```

Replace with:

```text
`contest_lifecycle_journey_test.dart` gets 1800 s and `res_contest_journey_test.dart` 600 s (others 300 s). Journeys must run on both targets;
```

#### Edit `apps/soar_score_contest/README.md`

Find:

```text
the first start with an empty demo database it loads thirteen example contests in every lifecycle state, with participants, teams, drawn matrices, entered scores for all four disciplines and calculated results. The demo data
```

Replace with:

```text
the first start with an empty demo database it loads fifteen example contests in every lifecycle state, with participants, teams, drawn matrices, entered scores for all six scored disciplines and calculated results. The demo data
```

Find:

```text
3. Start the app, choose **Continue offline**, and confirm the contest list shows the thirteen demo contests.
4. Close the app and start it again with the network still disconnected. Confirm the same thirteen contests appear, not twenty-six.
```

Replace with:

```text
3. Start the app, choose **Continue offline**, and confirm the contest list shows the fifteen demo contests.
4. Close the app and start it again with the network still disconnected. Confirm the same fifteen contests appear, not thirty.
```

#### Edit `apps/soar_score_self_score/AGENTS.md`

Find:

```text
(`phase_1_setup.dart` and so on; phase 10 seeds an F3J, an ALES and a Thermal Duration contest beside the F5J one; the `Journey` runner reports
```

Replace with:

```text
(`phase_1_setup.dart` and so on; phase 10 seeds an F3J, an ALES, a Thermal Duration, an F3L and an F5L contest beside the F5J one; the `Journey` runner reports
```

## Step 7: run the journeys

This is the "by hand" half of `docs/discipline-final-check.md`. CI does not run it, so its result must be in the pull request.

The journeys need Chrome and chromedriver. Check:

```bash
ls .e2e-tools/paths.env
netstat -an | grep -E "[:.](4444|18080) .*LISTEN"
```

- If the first line says that there is no such file, run `./scripts/e2e-setup.sh`. It downloads about 220 MB into `.e2e-tools/`, which Git ignores. If Mike has them in another checkout, he can give you the two paths to set as `CHROMEDRIVER` and `CHROME_EXECUTABLE` instead.
- If the second command prints a line, another end-to-end run is active. **Do not stop it.** Wait until it has ended, or report.

Run these one after the other, never two at once. Each one prints nothing for up to a minute, then `[E2E]` lines. Run them in the background if your shell stops a command after some minutes.

```bash
./scripts/e2e-contest.sh -d web -f res_contest_journey_test.dart
E2E_STOP_AFTER=1 ./scripts/e2e-contest.sh -d web -f contest_lifecycle_journey_test.dart
./scripts/e2e-score.sh -f self_score_lifecycle_journey_test.dart
```

| Run | Expected                                                                                            | Took here       |
| --- | --------------------------------------------------------------------------------------------------- | --------------- |
| 1   | 19 steps in phases 1 to 9, each `ok`, and `All tests passed.`                                       | 4 to 5 minutes  |
| 2   | Phase 1 `ok` with "Main page lists the demo contests"; phases 2 to 6 "not run"; `All tests passed.` | about 1 minute  |
| 3   | All phases `ok`, phase 10 with steps 10.17 to 10.30 for F3L and F5L, and `All tests passed.`        | about 5 minutes |

If a run fails, run it once more. If it fails again at the same step, stop and report the lines from `Journey failed at step` to the end. Do not change the journey.

Then check that no server of yours is left. The `netstat` command above must print nothing. If it prints a line, name it in your report; do not stop processes by name.

**Not for you:** the native Windows run. The app allows one instance, and the script closes every running RC Soar Score. Mike runs it, see [For Mike](#for-mike).

## Step 8: final checks

These are the checks that `docs/discipline-final-check.md` marks as "CI", and the packages this ticket touches.

```bash
dart format packages apps
melos analyze --fatal-infos
(cd apps/soar_score_server && dart test test/api_slice)
melos test --scope="soar_score_data" --scope="soar_score_contest" -c 2
git checkout -- pubspec.lock apps/soar_score_contest/windows/flutter apps/soar_score_self_score/lib/l10n
git status --short
```

If `melos` is not on the PATH, use `dart run melos` in its place. Expected: `0 changed`, no analysis issues, no failed test, and these files and no others:

```text
apps/soar_score_contest/AGENTS.md
apps/soar_score_contest/README.md
apps/soar_score_contest/integration_test/journey/phase_1_start.dart
apps/soar_score_contest/integration_test/res_contest_journey_test.dart
apps/soar_score_contest/test/server/embedded_server_test.dart
apps/soar_score_self_score/AGENTS.md
apps/soar_score_self_score/integration_test/journey/phase_10_disciplines.dart
apps/soar_score_self_score/integration_test/support/director_api.dart
apps/soar_score_server/test/api_slice/demo_res_slice_test.dart
docs/discipline-final-check.md
packages/soar_score_data/lib/seeding/demo/demo_configuration.dart
packages/soar_score_data/lib/seeding/demo/demo_contest_plan.dart
packages/soar_score_data/lib/seeding/demo/demo_data_seeder.dart
packages/soar_score_data/lib/seeding/demo/demo_flight.dart
packages/soar_score_data/test/seeding/demo_data_seeder_test.dart
packages/soar_score_data/test/seeding/demo_flight_test.dart
packages/soar_score_data/test/seeding/demo_res_scores_test.dart
scripts/e2e-contest.ps1
scripts/e2e-contest.sh
```

Do not commit anything under `graphify-out/`. Restore it if a hook changed it.

## Step 9: commit and pull request

Three commits. End each message with the attribution lines your own session gives you.

1. `feat(data): add scored F3L and F5L demo contests`: the files under `packages/soar_score_data/`, `demo_res_slice_test.dart`, `embedded_server_test.dart` and `apps/soar_score_contest/README.md`.
2. `test(e2e): play F3L and F5L from the wizard to the standings`: both `integration_test` folders and the two scripts.
3. `docs: add F3L and F5L to the discipline final check`: `docs/discipline-final-check.md` and the two `AGENTS.md` files.

Open the pull request against `feature/f3l-f5l`, not `master`:

- **Title:** `test: demo contests and end-to-end journeys for F3L and F5L`
- **Body:**

```text
Implements #1266, part of #1258.

- Two scored demo contests: "Rocky Mountain F3L Classic" (completed, five rounds with one dropped) and "High Plains F5L Sprint" (running, with submissions waiting). Both have a late landing, every zero condition of the class and a flight 75 seconds over the maximum that still scores. The demo now has 15 contests.
- `res_contest_journey_test.dart`: create, draw, score, correct and rank a contest of each class. Reason for a standalone file: the lifecycle journey types a launch height, which these classes do not score. Both classes share one launch, because they share one scoring model. The scripts give the file 600 seconds.
- Phase 10 of the self-scoring journey plays both classes, with a refused 9:00 time and a zero condition in each.
- `docs/discipline-final-check.md` covers six disciplines.

Needs Mike's agreement: a new entry in the list of standalone files in `apps/soar_score_contest/AGENTS.md`.

End-to-end runs (web): RESULT OF EACH RUN IN STEP 7
Not run: the native Windows journey and the hosted checks.
```

Replace the words in capitals with the results. End the body with the attribution line your own session gives you. CI runs on pull requests to `feature/**`. Wait for it and report the result.

## For Mike

- Agree to the new standalone file, or ask for the two classes as separate files.
- Close RC Soar Score, then run the journey against the Windows app: `./scripts/e2e-contest.ps1 -File res_contest_journey_test.dart`.
- The hosted checks at the end of `docs/discipline-final-check.md` come after the release (#1267).

## Stop and report

Stop, change nothing more and report when:

- a check in "Before you start" differs, or the script reports a problem;
- a test fails with another score than expected. The expected values come from the rules documents;
- a test of F5J, F3J, ALES or Thermal Duration fails;
- the same journey step fails twice.

## Mistakes to avoid

- Changing a seeded value of an existing demo contest. The two contests are appended, so the others stay as they are.
- Making the time 75 seconds over the maximum a zero. That is the rule of ALES and Thermal Duration.
- Giving a late landing a penalty of 30 points. That is F3J.
- Adding a third test file or a second launch for F5L.
- Running `flutter test integration_test`. The scripts run one file at a time.

## Acceptance criteria

| Criterion                                                                                    | Where                                                                                                                                   |
| -------------------------------------------------------------------------------------------- | --------------------------------------------------------------------------------------------------------------------------------------- |
| One scored demo contest per class, with a late landing, a zero and a flight over the maximum | `demo_res_scores_test.dart`: "every flight has the raw score of its rules", "the cases of the class are there"                          |
| A contest app journey per class: create, draw, score, correct, rank                          | `res_contest_journey_test.dart`, phases 2 to 5 (F3L) and 6 to 9 (F5L)                                                                   |
| Both classes in the self-scoring discipline phase                                            | `phase_10_disciplines.dart`, steps 10.17 to 10.30                                                                                       |
| `docs/discipline-final-check.md` run and extended                                            | Steps 6, 7 and 8. The native run and the hosted checks are Mike's                                                                       |
| The journeys pass                                                                            | Step 7                                                                                                                                  |
| The demo contests show in all three apps                                                     | `demo_res_slice_test.dart` (the routes of all three), and "Main page lists the demo contests" in `phase_1_start.dart` (the contest app) |

## Contract for later tickets

| What                       | Value                                                       |
| -------------------------- | ----------------------------------------------------------- |
| Demo contests              | 15. `Rocky Mountain F3L Classic`, `High Plains F5L Sprint`  |
| Saved settings in the demo | `Club F3L` (drop after round 5), `Club F5L` (after round 6) |
| Journey before a release   | `res_contest_journey_test.dart`                             |

## Difficulty and model

**Low to edit, medium to run.** The script makes every edit. The work is in step 7: long runs that print little, and a shared browser port.

- **Recommended: Haiku, low reasoning, for steps 1 to 6, 8 and 9.**
- **Step 7: Sonnet, low reasoning**, if Haiku loses track of a run in the background or starts a second one. Nothing has to be redone for that.
- A journey that fails twice, or a wrong score, is for Opus with high reasoning, or for a person.

### What was tried before this plan was written

The blocks were applied by the script of step 1, from this document, to a clean copy of the repository at `1e2f7cd5` with the plans #1259 to #1265 carried out. The result was the same as the code that was tested.

- **Passed:** analysis of every package; all tests of `soar_score_data`, `soar_score_contest` and `apps/soar_score_server/test/api_slice` on SQLite.
- **Passed in headless Chrome 141 on Windows:** `res_contest_journey_test.dart` and the complete self-scoring journey, both with the scripts of step 7; phase 1 of the lifecycle journey; and, because the list of demo contests got longer, `matrix_rounds`, `back_to_back_draw`, `report_options_setting`, `scoring_sheet_report_options`, `thermal_contest_journey` and `f3j_contest_journey`.
- **Not run:** the native Windows app, phases 2 to 6 of the lifecycle journey, the other journeys, PostgreSQL, and the hosted checks.
