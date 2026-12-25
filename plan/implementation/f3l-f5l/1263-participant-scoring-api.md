# Plan: #1263 Participant scoring API and preliminary results for F3L and F5L

Ticket: [#1263](https://github.com/mikejr83/rc-soar-score/issues/1263), part of [#1258](https://github.com/mikejr83/rc-soar-score/issues/1258). Design: [ADR 0008](../../../docs/adr/0008-res-scoring-profiles.md). Rules: [f3l.md](../../business-requirements/disciplines/f3l.md) and [f5l.md](../../business-requirements/disciplines/f5l.md).

## Goal

- The participant entry context tells the client the target time and the working time of an F3L or F5L contest.
- A refused score says why in the engine's own words, and names the field the client sent.
- Server tests prove that a pilot's F3L or F5L score gives the same result as the director's.

|                 |                                                                  |
| --------------- | ---------------------------------------------------------------- |
| Branch          | `feat/f3l-f5l-1263-participant-scoring-api`                      |
| Branch from     | `feature/f3l-f5l`                                                |
| Pull request to | `feature/f3l-f5l`                                                |
| Depends on      | #1259 to #1262, merged into `feature/f3l-f5l`                    |
| Next tickets    | #1264 and later, see [the contract](#contract-for-later-tickets) |

### What is already there

The participant API reads its fields from the scoring profile, so `overflight_gt_30s` and `limiter_invalid` are served without a change, and #1259 already added both classes to the discipline text. This ticket adds only what is missing.

### Out of scope

- The self-scoring app (#1264) and the public site (#1265).
- Demo contests and end-to-end journeys (#1266).
- The message a **director** gets. The contest app has its own checks (#1262).

## How to work through this plan

1. Do the steps in order. Each step has everything it needs.
2. All paths are relative to the repository root. Run a command from the repository root unless the step says otherwise. Commands are for Bash (Git Bash on Windows), unless a block says PowerShell.
3. Do not type the **Create** and **Edit** blocks. A script from step 1 applies all blocks of one step. It writes nothing unless every text to find occurs exactly once.
4. If the script prints `NOTHING WAS CHANGED. STOP AND REPORT.`, do that. Do not make the edit by hand.
5. Run the script once for each step. A second run of the same step reports an error, which is correct.
6. Do not change a test or an expected number to make a test pass.
7. Never edit `sync_payload_contract.txt` or a `.g.dart` file by hand. A command writes them.

## Before you start

```bash
git status --short
git fetch origin
git switch -c feat/f3l-f5l-1263-participant-scoring-api feature/f3l-f5l
git grep -c "ResProfile" -- packages/soar_score_core/lib/scoring/res/res_profile.dart
git grep -n "DisciplineType.f5l:" -- packages/soar_score_api_handlers/lib/handlers/participant_views.dart
git grep -n "workingTimeSeconds" -- packages/soar_score_core/lib/scoring/profile/duration_scoring_profile.dart
git ls-files apps/soar_score_server/test/api_slice/res_slice_test.dart
```

Expected, in order: nothing; no error from the next two; a line that ends with a number; one line; nothing; nothing.

**Stop and report** if any of these differs.

```bash
flutter pub get
git status --short
```

`flutter pub get`, `dart run` and `dart test` can change files that do not belong to this ticket. Whenever one of these shows up in `git status`, restore it:

```bash
git checkout -- pubspec.lock apps/soar_score_contest/windows/flutter apps/soar_score_self_score/lib/l10n
```

On Windows, `test/sync/sync_payload_contract_test.dart` in `packages/soar_score_core` can fail before you change anything, with `\r` in every line of its message. That comes from Windows line endings. Step 2 rewrites the file.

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

## Step 2: the engine, the DTO and the API

```bash
dart run .dart_tool/apply_plan.dart plan/implementation/f3l-f5l/1263-participant-scoring-api.md "Step 2"
```

Expected last line: `11 blocks applied to 8 files.`

Then write the generated files:

```bash
(cd packages/soar_score_api && dart run build_runner build --delete-conflicting-outputs)
```

The DTO is part of the synced payload fingerprint. The change only adds two optional fields, so `SyncProtocol.minSchemaVersion` stays 8. Write the fingerprint:

```bash
(cd packages/soar_score_core && UPDATE_SYNC_CONTRACT=1 dart test test/sync/sync_payload_contract_test.dart)
```

PowerShell, in `packages/soar_score_core`:

```powershell
$env:UPDATE_SYNC_CONTRACT = '1'; dart test test/sync/sync_payload_contract_test.dart; Remove-Item Env:UPDATE_SYNC_CONTRACT
```

```bash
dart format packages
git diff --stat
```

Expected: 10 changed files, and perhaps `pubspec.lock`, which you restore. The two that commands wrote are `participant_entry_dto.g.dart` (12 added lines), and `sync_payload_contract.txt` with one changed line, `participant_entry_dto.dart e27c06006c7bf2e0`. If other `.g.dart` files show up in `git status` but not in `git diff --stat`, only their line endings changed: ignore them.

```bash
(cd packages/soar_score_core && dart analyze --fatal-infos)
(cd packages/soar_score_api && dart analyze --fatal-infos && dart test)
(cd packages/soar_score_api_handlers && dart analyze --fatal-infos && dart test)
```

Expected: `No issues found!` three times and `All tests passed!` twice.

#### Edit `packages/soar_score_core/lib/scoring/profile/duration_scoring_profile.dart`

Find:

```dart
    required this.motorRestartAllowed,
    required this.timeDecimals,
  });
```

Replace with:

```dart
    required this.motorRestartAllowed,
    required this.timeDecimals,
    this.targetTimeSeconds,
    this.workingTimeSeconds,
  });
```

Find:

```dart
  /// The number of fractional digits the flight-time field accepts.
  final int timeDecimals;
}
```

Replace with:

```dart
  /// The number of fractional digits the flight-time field accepts.
  final int timeDecimals;

  /// The time a flight aims for, past which each second loses points. Only a
  /// discipline whose form explains that deduction names it (F3L, F5L).
  final double? targetTimeSeconds;

  /// The working time, which a flown time must stay below. Only a discipline
  /// whose form names it to the pilot sets it (F3L, F5L).
  final double? workingTimeSeconds;
}
```

#### Edit `packages/soar_score_core/lib/scoring/res/res_profile.dart`

Find:

```dart
  EntryFormHints entryFormHints(Map<String, Object?> overrides) =>
      EntryFormHints(
        // Neither class records a motor restart, so the form never offers it.
        motorRestartAllowed: false,
        timeDecimals: options(overrides).targetTime.timeDecimals,
      );
```

Replace with:

```dart
  EntryFormHints entryFormHints(Map<String, Object?> overrides) {
    final options = this.options(overrides);
    return EntryFormHints(
      // Neither class records a motor restart, so the form never offers it.
      motorRestartAllowed: false,
      timeDecimals: options.targetTime.timeDecimals,
      targetTimeSeconds: options.targetTime.targetTimeSeconds,
      workingTimeSeconds: options.workingTimeSeconds,
    );
  }
```

#### Edit `packages/soar_score_core/lib/services/scores_service_participant.dart`

Find:

```dart
        'validation_failed',
        'the score has fields that are missing or not allowed',
        fieldErrors: _issueFieldErrors(error.issues),
```

Replace with:

```dart
        'validation_failed',
        _issueMessage(error.issues),
        fieldErrors: _issueFieldErrors(error.issues),
```

Find:

```dart
  List<SubmissionFieldError> _issueFieldErrors(List<ScoringIssue> issues) => [
    for (final issue in issues)
      SubmissionFieldError(issue.fieldId ?? 'score', switch (issue.code) {
        'required' => 'required',
        'unknown_field' || 'derived_field' => 'not_allowed',
        'wrong_type' || 'invalid_type' => 'wrong_type',
        'not_allowed' => 'not_allowed',
        _ => 'out_of_range',
      }),
  ];
```

Replace with:

```dart
  /// What is wrong with a refused score, in the engine's own words.
  String _issueMessage(List<ScoringIssue> issues) =>
      {for (final issue in issues) issue.message}.join(' ');

  /// The refused fields by the key the client sent. The shared time rules name
  /// the flight time `time`; the component is `time_flown`.
  List<SubmissionFieldError> _issueFieldErrors(List<ScoringIssue> issues) => [
    for (final issue in issues)
      SubmissionFieldError(
        switch (issue.fieldId) {
          null => 'score',
          'time' => 'time_flown',
          final field => field,
        },
        switch (issue.code) {
          'required' => 'required',
          'unknown_field' || 'derived_field' => 'not_allowed',
          'wrong_type' || 'invalid_type' => 'wrong_type',
          'not_allowed' => 'not_allowed',
          _ => 'out_of_range',
        },
      ),
  ];
```

#### Edit `packages/soar_score_core/lib/services/scores_service_review.dart`

Find:

```dart
        'validation_failed',
        'the proposal has fields that are missing or not allowed',
        fieldErrors: _scores._issueFieldErrors(error.issues),
```

Replace with:

```dart
        'validation_failed',
        _scores._issueMessage(error.issues),
        fieldErrors: _scores._issueFieldErrors(error.issues),
```

#### Edit `packages/soar_score_api/lib/dto/participant_entry_dto.dart`

Find:

```dart
    required this.landingTable,
    this.allowsMotorRestart = true,
    this.submittedScore,
```

Replace with:

```dart
    required this.landingTable,
    this.allowsMotorRestart = true,
    this.targetTime,
    this.workingTime,
    this.submittedScore,
```

Find:

```dart
  final bool allowsMotorRestart;

```

Replace with:

```dart
  final bool allowsMotorRestart;

  /// The time to aim for in seconds, past which each second loses points
  /// (F3L, F5L: the maximum flight time). Null when the discipline has none,
  /// or its form does not name it.
  final double? targetTime;

  /// The working time in seconds, which a flown time must stay below. Null
  /// when the discipline's form does not name it.
  final double? workingTime;

```

#### Edit `packages/soar_score_api_handlers/lib/handlers/participant_views.dart`

Find:

```dart
    allowsMotorRestart: allowsRestart,
```

Replace with:

```dart
    allowsMotorRestart: allowsRestart,
    targetTime: hints.targetTimeSeconds,
    workingTime: hints.workingTimeSeconds,
```

#### Edit `packages/soar_score_api/fixtures/self_scoring/entry_context.json`

Find:

```text
"allows_motor_restart":true,"submitted_score":null
```

Replace with:

```text
"allows_motor_restart":true,"target_time":null,"working_time":null,"submitted_score":null
```

#### Edit `packages/soar_score_api/fixtures/self_scoring/entry_context_reflight.json`

Find:

```text
"allows_motor_restart":true,"submitted_score":null
```

Replace with:

```text
"allows_motor_restart":true,"target_time":null,"working_time":null,"submitted_score":null
```

## Step 3: the tests

```bash
dart run .dart_tool/apply_plan.dart plan/implementation/f3l-f5l/1263-participant-scoring-api.md "Step 3"
```

Expected last line: `5 blocks applied to 5 files.`

```bash
dart format packages apps/soar_score_server
(cd packages/soar_score_core && dart test test/scoring test/services test/sync)
(cd packages/soar_score_api && dart test)
(cd apps/soar_score_server && dart test test/api_slice/res_slice_test.dart test/api_slice/participant_disciplines_slice_test.dart)
```

Expected: `0 changed` from the format command and `All tests passed!` three times. The PostgreSQL groups say `Skip` when no database is configured.

The numbers in the tests:

| Class | Pilot | Entered                | Counted time | Raw score | Group score |
| ----- | ----- | ---------------------- | ------------ | --------- | ----------- |
| F3L   | 1     | 355 s, landing 96      | 355          | 806       | 993         |
| F3L   | 2     | 364 s, landing 100     | 356          | 812       | 1000        |
| F3L   | 3     | 360 s, landing 85      | 360          | 805       | 991         |
| F3L   | 4     | 300 s, late landing    | 300          | 600       | 739         |
| F3L   | 5     | 450 s, landing 90      | 270          | 630       | 776         |
| F3L   | 6     | out of bounds          |              | 0         | 0           |
| F5L   | 1     | 390 s, landing 99      | 390          | 879       | 1000        |
| F5L   | 2     | 397 s, landing 91      | 383          | 857       | 975         |
| F5L   | 3     | 372 s, landing 100     | 372          | 844       | 960         |
| F5L   | 4     | launch limiter invalid |              | 0         | 0           |

When the best flight is corrected to "over 30 seconds late", the group scores become 1000, 0, 999, 744, 782, 0 for F3L and 0, 1000, 985, 0 for F5L.

#### Edit `packages/soar_score_core/test/scoring/res/res_validation_test.dart`

Find:

```dart
          profile.entryFormHints(const {'fractional_seconds': 2}).timeDecimals,
          2,
        );
      });
```

Replace with:

```dart
          profile.entryFormHints(const {'fractional_seconds': 2}).timeDecimals,
          2,
        );
      });

      test('the entry form is told the target and the working time', () {
        final official = profile.entryFormHints(const {});
        expect(
          official.targetTimeSeconds,
          profile.discipline == DisciplineType.f3l ? 360 : 390,
        );
        expect(official.workingTimeSeconds, 540);

        final shortened = profile.entryFormHints(const {
          'target_time': 300,
          'working_time': 480,
        });
        expect(shortened.targetTimeSeconds, 300);
        expect(shortened.workingTimeSeconds, 480);
      });
```

#### Edit `packages/soar_score_core/test/scoring/recalculation/recalculate_f3j_contest_test.dart`

Find:

```dart
      final hints = F3jProfile().entryFormHints(const {});
```

Replace with:

```dart
      final hints = F3jProfile().entryFormHints(const {});
      // The F3J form does not name its times.
      expect(hints.targetTimeSeconds, isNull);
      expect(hints.workingTimeSeconds, isNull);
```

#### Edit `packages/soar_score_api/test/dto/participant_dto_test.dart`

Find:

```dart
  test('a missing credential fails to decode', () {
```

Replace with:

```dart
  test('the entry context carries the target and the working time', () {
    final plain = _fixture('entry_context');
    final f5l = ParticipantEntryContextDto.fromJson(
      Map<String, dynamic>.of(plain)
        ..['target_time'] = 390
        ..['working_time'] = 540,
    );
    expect(f5l.targetTime, 390);
    expect(f5l.workingTime, 540);

    // A server from before F3L and F5L sends neither.
    final older = ParticipantEntryContextDto.fromJson(
      Map<String, dynamic>.of(plain)
        ..remove('target_time')
        ..remove('working_time'),
    );
    expect(older.targetTime, isNull);
    expect(older.workingTime, isNull);
  });

  test('a missing credential fails to decode', () {
```

#### Edit `apps/soar_score_server/test/api_slice/participant_disciplines_slice_test.dart`

Find:

```dart
    // Five-point steps up to 50.
    landingPresent: {'points_50', 'points_45', 'points_0'},
    landingAbsent: {'points_100', 'points_47'},
  ),
];
```

Replace with:

```dart
    // Five-point steps up to 50.
    landingPresent: {'points_50', 'points_45', 'points_0'},
    landingAbsent: {'points_100', 'points_47'},
  ),
  _Discipline(
    'F3L',
    core.SystemDisciplineProfiles.f3lId,
    'f3l-1',
    const {},
    fields: {
      'time_flown',
      'landing',
      'late_landing',
      'out_of_bounds',
      'overflight_gt_30s',
      'flight_penalty',
    },
    // The RES table equals the F3J table.
    landingPresent: {'points_100', 'points_99', 'points_50', 'points_0'},
    landingAbsent: {'points_25'},
  ),
  _Discipline(
    'F5L',
    core.SystemDisciplineProfiles.f5lId,
    'f5l-1',
    const {},
    fields: {
      'time_flown',
      'landing',
      'late_landing',
      'out_of_bounds',
      'overflight_gt_30s',
      'limiter_invalid',
      'flight_penalty',
    },
    landingPresent: {'points_100', 'points_99', 'points_50', 'points_0'},
    landingAbsent: {'points_25'},
  ),
];
```

#### Create `apps/soar_score_server/test/api_slice/res_slice_test.dart`

```dart
import 'dart:convert';

import 'package:shelf/shelf.dart';
import 'package:soar_score_api_handlers/soar_score_api_handlers.dart';
import 'package:soar_score_core/soar_score_core.dart' as core;
import 'package:soar_score_data/soar_score_data.dart';
import 'package:soar_score_server/handler.dart';
import 'package:test/test.dart';

import 'slice_client.dart';

const _contestId = '019c0000-0000-7000-8000-000000000035';
const _secret = 'a-test-secret-that-is-at-least-32-bytes-long';

String _profileId(int n) => '019c0000-0000-7000-8000-0000000035${_pad(n)}';
String _participationId(int n) =>
    '019c0000-0000-7000-8000-0000000036${_pad(n)}';
String _pad(int n) => n.toString().padLeft(2, '0');

typedef _Example = ({
  Map<String, Object?> components,
  num raw,
  num group,
  String? zero,
});

/// A class under test with the worked examples of its rules document, one
/// pilot per row. The pilots fly in one group.
class _ResClass {
  const _ResClass(
    this.name,
    this.profileId, {
    required this.targetTime,
    required this.zeroKeys,
    required this.examples,
  });

  final String name;
  final core.Id profileId;
  final int targetTime;
  final Set<String> zeroKeys;
  final List<_Example> examples;
}

final _classes = [
  _ResClass(
    'F3L',
    core.SystemDisciplineProfiles.f3lId,
    targetTime: 360,
    zeroKeys: const {'out_of_bounds', 'overflight_gt_30s'},
    examples: const [
      (
        components: {'time_flown': 355, 'landing': 'points_96'},
        raw: 806,
        group: 993,
        zero: null,
      ),
      (
        components: {'time_flown': 364, 'landing': 'points_100'},
        raw: 812,
        group: 1000,
        zero: null,
      ),
      (
        components: {'time_flown': 360, 'landing': 'points_85'},
        raw: 805,
        group: 991,
        zero: null,
      ),
      (
        components: {'time_flown': 300, 'late_landing': true},
        raw: 600,
        group: 739,
        zero: null,
      ),
      (
        components: {'time_flown': 450, 'landing': 'points_90'},
        raw: 630,
        group: 776,
        zero: null,
      ),
      (
        components: {'out_of_bounds': true},
        raw: 0,
        group: 0,
        zero: 'out_of_bounds',
      ),
    ],
  ),
  _ResClass(
    'F5L',
    core.SystemDisciplineProfiles.f5lId,
    targetTime: 390,
    zeroKeys: const {'out_of_bounds', 'overflight_gt_30s', 'limiter_invalid'},
    examples: const [
      (
        components: {'time_flown': 390, 'landing': 'points_99'},
        raw: 879,
        group: 1000,
        zero: null,
      ),
      (
        components: {'time_flown': 397, 'landing': 'points_91'},
        raw: 857,
        group: 975,
        zero: null,
      ),
      (
        components: {'time_flown': 372, 'landing': 'points_100'},
        raw: 844,
        group: 960,
        zero: null,
      ),
      (
        components: {'limiter_invalid': true},
        raw: 0,
        group: 0,
        zero: 'limiter_invalid',
      ),
    ],
  ),
];

/// F3L and F5L through the deployed handler (#1263): a pilot's score, its
/// correction and review, and the stored results. One real database per test;
/// no socket and no mocks.
void main() {
  final postgresMissing = PostgresConfig.fromEnvironment() == null;
  for (final backend in SliceBackend.values) {
    for (final resClass in _classes) {
      group(
        '${backend.name} ${resClass.name}',
        () => _tests(backend, resClass),
        skip: backend == SliceBackend.postgres && postgresMissing
            ? 'no PostgreSQL instance configured (set DATABASE_URL or POSTGRES_PASSWORD)'
            : false,
      );
    }
  }
}

void _tests(SliceBackend backend, _ResClass resClass) {
  late SliceClient api;
  late core.Repository repository;
  late core.InvitationService service;
  late Handler handler;
  late List<Map<String, Object?>> rounds;
  late List<Map<String, Object?>> assignments;
  late int matrixRevision;
  final examples = resClass.examples;

  /// Opens a contest of two rounds with one group each, a pilot per example.
  Future<void> open({Map<String, Object?> discipline = const {}}) async {
    api = await SliceClient.open(backend);
    repository = Repository(api.database);
    service = core.InvitationService(
      repository,
      core.InvitationCodec.fromText(_secret),
    );
    handler = createServerHandler(
      api.database,
      authMiddleware: fixedPrincipal(Principal(accountId: api.director)),
      invitationSecret: _secret,
    );
    await api.expectOk(
      'POST',
      '/contests',
      status: 201,
      body: {
        'id': _contestId,
        'name': '${resClass.name} Open',
        'start_date_time': '2026-10-17T14:00:00.000Z',
        'end_date_time': '2026-10-18T22:00:00.000Z',
        'timezone': 'America/Denver',
      },
    );
    await api.expectOk(
      'POST',
      '/contests/$_contestId/configuration',
      status: 201,
      body: {
        'base_revision_number': 0,
        'discipline_profile_id': resClass.profileId.value,
        'config': {
          'core': <String, Object?>{'review_requests_enabled': true},
          'discipline': discipline,
        },
      },
    );
    for (var n = 1; n <= examples.length; n++) {
      await api.expectOk(
        'POST',
        '/participants',
        status: 201,
        body: {
          'id': _profileId(n),
          'first_name': 'P$n',
          'last_name': 'Pilot$n',
        },
      );
      await api.expectOk(
        'POST',
        '/contests/$_contestId/participations',
        status: 201,
        body: {
          'id': _participationId(n),
          'participant_profile_id': _profileId(n),
          'role_id': core.SystemRoles.pilotId.value,
        },
      );
    }
    final matrix = await api.expectOk(
      'POST',
      '/contests/$_contestId/matrix/draws',
      status: 201,
      body: {
        'id': '019c0000-0000-7000-8000-000000003501',
        'rounds': 2,
        'groups_per_round': 1,
        'random_seed': 7,
      },
    );
    rounds = (matrix['rounds']! as List).cast<Map<String, Object?>>();
    assignments = (matrix['assignments']! as List).cast<Map<String, Object?>>();
    matrixRevision =
        (await repository.matrixRevisionRepository.latestForContest(
          core.Id.parse(_contestId),
        ))!.revisionNumber;
    await api.expectOk(
      'POST',
      '/contests/$_contestId/actions',
      body: {
        'action': 'openScoring',
        'base_revision': (await api.expectOk(
          'GET',
          '/contests/$_contestId',
        ))['revision'],
      },
    );
  }

  tearDown(() => api.close());

  Future<String> sessionFor(int n) async {
    final issued = await service.issue(
      contestId: core.Id.parse(_contestId),
      participationId: core.Id.parse(_participationId(n)),
      issuedBy: api.director,
      clientMutationId: 'issue-$n',
    );
    return (await service.resolve(issued.credential)).sessionToken;
  }

  Future<(int, Map<String, Object?>)> call(
    String path,
    int pilot, {
    Object? body,
  }) async {
    final response = await handler(
      Request(
        body == null ? 'GET' : 'POST',
        Uri.parse('http://localhost/api/v1/self-scoring$path'),
        body: body == null ? null : jsonEncode(body),
        headers: {'authorization': 'Bearer ${await sessionFor(pilot)}'},
      ),
    );
    return (
      response.statusCode,
      jsonDecode(await response.readAsString()) as Map<String, Object?>,
    );
  }

  Future<(int, Map<String, Object?>)> submit(
    int pilot,
    Map<String, Object?> components, {
    String mutation = 'm',
  }) => call(
    '/rounds/1/scores',
    pilot,
    body: {
      'client_mutation_id': '$mutation-$pilot',
      'matrix_revision': matrixRevision,
      'components': components,
    },
  );

  String slotOf(int round, int pilot) =>
      assignments.singleWhere(
            (a) =>
                a['scheduled_round_id'] == rounds[round - 1]['id'] &&
                a['contest_participation_id'] == _participationId(pilot),
          )['id']!
          as String;

  Future<Map<String, Object?>> directorEnters(
    int round,
    int pilot,
    Map<String, Object?> components, {
    int base = 0,
  }) => api.expectOk(
    'POST',
    '/contests/$_contestId/assignments/${slotOf(round, pilot)}/scores',
    status: 201,
    body: {
      'client_mutation_id': 'director-$round-$pilot-$base',
      'base_score_revision': base,
      'components': components,
      if (base > 0) 'reason': 'Checked with the timekeeper',
    },
  );

  Future<void> submitExamples() async {
    for (var n = 1; n <= examples.length; n++) {
      final (status, body) = await submit(n, examples[n - 1].components);
      expect(status, 201, reason: 'pilot $n: $body');
    }
  }

  /// The group's rows as pilot 1 sees them, by pilot number.
  Future<Map<int, Map<String, Object?>>> groupRows(int round) async {
    final (status, body) = await call('/rounds/$round/group-results', 1);
    expect(status, 200, reason: '$body');
    final rows = (body['rows']! as List).cast<Map<String, Object?>>();
    return {
      for (var n = 1; n <= examples.length; n++)
        n: rows.singleWhere((r) => r['pilot_name'] == 'P$n Pilot$n'),
    };
  }

  /// The stored results of [round] after a recalculation, by pilot number.
  Future<Map<int, Map<String, Object?>>> storedRound(int round) async {
    await api.expectOk('POST', '/contests/$_contestId/results/recalculation');
    final body = await api.expectOk(
      'GET',
      '/contests/$_contestId/results/rounds/$round',
    );
    final flights = [
      for (final f in (body['flights']! as List).cast<Map>())
        (f['result']! as Map).cast<String, Object?>(),
    ];
    return {
      for (var n = 1; n <= examples.length; n++)
        n: flights.singleWhere(
          (f) => f['contest_participation_id'] == _participationId(n),
        ),
    };
  }

  test('the entry context names the fields and both times', () async {
    await open();
    final (status, context) = await call('/rounds/1/entry', 1);
    expect(status, 200, reason: '$context');
    expect(
      [for (final f in (context['fields']! as List).cast<Map>()) f['key']],
      [
        'time_flown',
        'landing',
        'late_landing',
        ...resClass.zeroKeys,
        'flight_penalty',
      ],
    );
    expect(context['target_time'], resClass.targetTime);
    expect(context['working_time'], 540);
    expect(context['allows_motor_restart'], isFalse);

    final (_, overview) = await call('/overview', 1);
    expect((overview['contest']! as Map)['discipline_type'], resClass.name);
  });

  test('the entry context follows the times of the contest', () async {
    await open(discipline: {'target_time': 300, 'working_time': 480});
    final (_, context) = await call('/rounds/1/entry', 1);
    expect(context['target_time'], 300);
    expect(context['working_time'], 480);

    final (status, body) = await submit(1, {
      'time_flown': 480,
      'landing': 'points_50',
    });
    expect(status, 400, reason: '$body');
  });

  test('a pilot scores the same as the director for the same values', () async {
    await open();
    // Round 1 comes from the pilots, round 2 from the director.
    await submitExamples();
    for (var n = 1; n <= examples.length; n++) {
      await directorEnters(2, n, examples[n - 1].components);
    }
    final mine = await groupRows(1);
    final theirs = await groupRows(2);
    for (var n = 1; n <= examples.length; n++) {
      final example = examples[n - 1];
      expect(mine[n]!['raw_score'], example.raw, reason: 'raw of pilot $n');
      expect(mine[n]!['flight_score'], example.group, reason: 'pilot $n');
      expect(mine[n]!['zero_reason'], example.zero, reason: 'pilot $n');
      expect(mine[n]!['launch_height'], isNull);
      for (final key in [
        'time_flown_seconds',
        'landing',
        'landing_points',
        'raw_score',
        'flight_score',
        'round_score',
        'zero_reason',
      ]) {
        expect(mine[n]![key], theirs[n]![key], reason: '$key of pilot $n');
      }
    }

    // Marked official, the pilots' scores are stored with the same numbers.
    final items = <Map<String, Object?>>[];
    for (var n = 1; n <= examples.length; n++) {
      final slot = (await repository.scorePlaceholderRepository
          .findForAssignment(core.Id.parse(slotOf(1, n))))!;
      items.add({
        'assignment_id': slot.assignmentId.value,
        'source_attempt_id': slot.currentAttemptId!.value,
        'expected_score_revision': slot.scoreRevision,
      });
    }
    await api.expectOk(
      'POST',
      '/contests/$_contestId/rounds/${rounds[0]['id']}/groups/1/scores/official',
      body: {'items': items},
    );
    final first = await storedRound(1);
    final second = await storedRound(2);
    for (var n = 1; n <= examples.length; n++) {
      expect(first[n]!['raw_points'], examples[n - 1].raw);
      expect(first[n]!['group_score'], examples[n - 1].group);
      expect(second[n]!['raw_points'], examples[n - 1].raw);
      expect(second[n]!['group_score'], examples[n - 1].group);
    }
  });

  test('a correction recalculates the stored results of the group', () async {
    await open();
    await submitExamples();
    for (var n = 1; n <= examples.length; n++) {
      await directorEnters(1, n, examples[n - 1].components, base: 1);
    }
    // The best flight of the group landed more than 30 seconds late.
    final best = examples.indexWhere((e) => e.group == 1000) + 1;
    final corrected = await directorEnters(1, best, {
      'overflight_gt_30s': true,
    }, base: 2);
    expect((corrected['calculated']! as Map)['zero_reasons'], [
      'overflight_gt_30s',
    ]);

    // The next best flight is the new 1000.
    final expected = switch (resClass.name) {
      'F3L' => [1000, 0, 999, 744, 782, 0],
      _ => [0, 1000, 985, 0],
    };
    final stored = await storedRound(1);
    for (var n = 1; n <= examples.length; n++) {
      expect(stored[n]!['group_score'], expected[n - 1], reason: 'pilot $n');
    }
    final row = (await groupRows(1))[best]!;
    expect(row['state'], 'zero');
    expect(row['zero_reason'], 'overflight_gt_30s');
    expect(row['time_flown_seconds'], isNull);
  });

  test('a time of the working time or more is refused and says why', () async {
    await open();
    for (final (i, time) in [540, 541, 600].indexed) {
      final (status, body) = await submit(1, {
        'time_flown': time,
        'landing': 'points_50',
      }, mutation: 'late-$i');
      expect(status, 400, reason: '$time: $body');
      expect(body['code'], 'validation_failed');
      expect(body['message'], 'Time must be less than the working time.');
      expect(body['field_errors'], [
        {'field': 'time_flown', 'code': 'out_of_range'},
      ]);
    }
    // One second less is accepted, far past the target as it is.
    final (status, body) = await submit(1, {
      'time_flown': 539,
      'landing': 'points_50',
    });
    expect(status, 201, reason: '$body');
    // Counted time 2 * target - 539, two points a second, plus 50.
    expect(
      (body['score']! as Map)['raw_score'],
      2 * (2 * resClass.targetTime - 539) + 50,
    );
  });

  test('conditions that exclude each other are refused', () async {
    await open();
    final zeros = resClass.zeroKeys.toList();
    for (final (i, (components, message)) in [
      ({zeros[0]: true, zeros[1]: true}, 'Select only one zero condition.'),
      (
        {zeros.last: true, 'late_landing': true},
        'Late landing cannot be combined with a zero condition.',
      ),
    ].indexed) {
      final (status, body) = await submit(1, components, mutation: 'both-$i');
      expect(status, 400, reason: '$body');
      expect(body['message'], message);
    }
  });

  test('a field the class does not have is refused', () async {
    await open();
    for (final (i, key) in [
      'launch_height',
      'motor_restart',
      'overflight_gt_one_min',
      if (resClass.name == 'F3L') 'limiter_invalid',
    ].indexed) {
      final (status, body) = await submit(1, {
        'time_flown': 300,
        'landing': 'points_50',
        key: key == 'launch_height' ? 80 : true,
      }, mutation: 'unknown-$i');
      expect(status, 400, reason: '$key: $body');
      expect(body['field_errors'], [
        {'field': key, 'code': 'not_allowed'},
      ]);
    }
  });

  test('a review request takes every zero condition', () async {
    await open();
    final zeros = resClass.zeroKeys.toList();
    for (final (i, key) in zeros.indexed) {
      final pilot = i + 1;
      await submit(pilot, {'time_flown': 300, 'landing': 'points_50'});
      final (status, body) = await call(
        '/rounds/1/review',
        pilot,
        body: {
          'client_mutation_id': 'review-$pilot',
          'base_score_revision': 1,
          'components': {key: true},
        },
      );
      expect(status, 201, reason: '$key: $body');
      expect((body['review']! as Map)['components'], {key: true});
    }

    // A refused proposal explains itself like a refused score.
    await submit(4, {'time_flown': 300, 'landing': 'points_50'});
    final (status, body) = await call(
      '/rounds/1/review',
      4,
      body: {
        'client_mutation_id': 'review-4',
        'base_score_revision': 1,
        'components': {'time_flown': 540, 'landing': 'points_50'},
      },
    );
    expect(status, 400, reason: '$body');
    expect(body['message'], 'Time must be less than the working time.');
    expect(body['field_errors'], [
      {'field': 'time_flown', 'code': 'out_of_range'},
    ]);
  });
}
```

## Step 4: the document

```bash
dart run .dart_tool/apply_plan.dart plan/implementation/f3l-f5l/1263-participant-scoring-api.md "Step 4"
```

Expected last line: `1 blocks applied to 1 files.`

#### Edit `plan/architecture-requirements/discipline-scoring.md`

Find:

```text
7. F5L records no launch height and no motor restart.
```

Replace with:

```text
7. F5L records no launch height and no motor restart.
8. The participant entry context names the target time and the working time of the contest, in seconds, so the pilot's form can explain the deduction and refuse a time the engine would refuse. Both are null for the other disciplines.
```

## Step 5: final checks

```bash
dart format packages apps
melos analyze --fatal-infos
melos test --scope="soar_score_core" --scope="soar_score_api" --scope="soar_score_api_handlers" -c 2
melos test --scope="soar_score_server"
melos test --scope="soar_score_self_score"
```

If `melos` is not on the PATH, use `dart run melos` in its place. Expected: no analysis issues and no failed test.

PostgreSQL, if Docker is running (`scripts/test-postgres.ps1` in PowerShell). The script always runs all of the server's `test/api_slice` on PostgreSQL; the argument only limits the data package:

```bash
./scripts/test-postgres.sh -- test/seeding
```

Expected: `postgres tests PASSED`. If the script says that Docker is missing or not running, do not install or start anything; write "PostgreSQL not run locally" in the pull request. CI runs these tests on PostgreSQL.

Restore the files listed in [Before you start](#before-you-start), then run `git status --short`. Expected: these files and no others. Files that show no line in `git diff --stat` have only different line endings.

```text
apps/soar_score_server/test/api_slice/participant_disciplines_slice_test.dart
apps/soar_score_server/test/api_slice/res_slice_test.dart
packages/soar_score_api/fixtures/self_scoring/entry_context.json
packages/soar_score_api/fixtures/self_scoring/entry_context_reflight.json
packages/soar_score_api/lib/dto/participant_entry_dto.dart
packages/soar_score_api/lib/dto/participant_entry_dto.g.dart
packages/soar_score_api/test/dto/participant_dto_test.dart
packages/soar_score_api_handlers/lib/handlers/participant_views.dart
packages/soar_score_core/lib/scoring/profile/duration_scoring_profile.dart
packages/soar_score_core/lib/scoring/res/res_profile.dart
packages/soar_score_core/lib/services/scores_service_participant.dart
packages/soar_score_core/lib/services/scores_service_review.dart
packages/soar_score_core/test/scoring/recalculation/recalculate_f3j_contest_test.dart
packages/soar_score_core/test/scoring/res/res_validation_test.dart
packages/soar_score_core/test/sync/sync_payload_contract.txt
plan/architecture-requirements/discipline-scoring.md
```

Do not commit anything under `graphify-out/`. Restore it if a hook changed it.

## Step 6: commit and pull request

Make two commits:

1. `feat(api): serve the F3L and F5L times to participants`: everything under `packages/` and `plan/`.
2. `test(server): cover F3L and F5L participant scoring`: everything under `apps/`.

End each message with the attribution lines your own session gives you. Open the pull request against `feature/f3l-f5l`, not `master`:

- **Title:** `feat(api): F3L and F5L participant scoring`
- **Body:**

```text
Implements #1263, part of #1258.

- The entry context has two new optional fields, target_time and working_time (seconds). They are null for every discipline except F3L and F5L, so existing forms do not change.
- A refused score or review request now carries the engine's own message, for example "Time must be less than the working time."
- The refused field is named as the client sent it: time_flown, not time. This also corrects F5J, F3J, ALES and Thermal Duration. Error codes do not change.
- New server tests cover both classes: submission, correction, recalculation, stored results, review requests and refusals.
- The payload fingerprint changed because of the two optional fields. The minimum schema version stays 8.

PostgreSQL: <ran locally and passed, or not run locally>
```

End the body with the attribution line your own session gives you. CI runs on pull requests to `feature/**`. Wait for it and report the result.

## Stop and report

Stop, change nothing more and report when:

- a check in "Before you start" differs, or the script reports a problem;
- an expected number in `res_slice_test.dart` differs. The code and the tests were run together before this plan was written;
- the fingerprint changes in any line other than `participant_entry_dto.dart`;
- a test of another discipline fails.

## Mistakes to avoid

- Raising `SyncProtocol.minSchemaVersion`. The new fields are optional, so an older client ignores them.
- Giving the target and working time to the other disciplines. Their forms would then change without a decision.
- Changing the error codes. The self-scoring app chooses its texts by code.
- Taking a time over the target for an error. It scores with a deduction up to one second below the working time.

## Acceptance criteria

| Criterion                                                                             | Where                                                                                                                   |
| ------------------------------------------------------------------------------------- | ----------------------------------------------------------------------------------------------------------------------- |
| A participant's score gives the same result as the same score entered by the director | `res_slice_test.dart`: "a pilot scores the same as the director for the same values"                                    |
| A time equal to or above the working time is refused with a clear message             | `res_slice_test.dart`: "a time of the working time or more is refused and says why" (540, 541 and 600; 539 is accepted) |
| Both classes in the discipline text, and the new fields served                        | `res_slice_test.dart`: "the entry context names the fields and both times"; `participant_disciplines_slice_test.dart`   |
| Submission, correction, recalculation and stored results on SQLite and PostgreSQL     | `res_slice_test.dart`: all tests, in the groups `sqlite` and `postgres`                                                 |

## Contract for later tickets

| What                | Value                                                                                                                                       |
| ------------------- | ------------------------------------------------------------------------------------------------------------------------------------------- |
| New JSON fields     | `target_time` and `working_time` in `GET /self-scoring/rounds/N/entry`: seconds, or null                                                    |
| DTO                 | `ParticipantEntryContextDto.targetTime` and `.workingTime`, both `double?`                                                                  |
| Engine              | `EntryFormHints.targetTimeSeconds` and `.workingTimeSeconds`, both `double?`                                                                |
| Refused time        | status 400, code `validation_failed`, field `time_flown`, field code `out_of_range`, message "Time must be less than the working time."     |
| Refused combination | status 400, code `validation_failed`, message "Select only one zero condition." or "Late landing cannot be combined with a zero condition." |
| Test file to extend | `res_slice_test.dart` (#1265 adds the publication test)                                                                                     |

## Difficulty and model

**Low.** The script makes every edit, and two commands write the generated files.

- **Recommended: Haiku, low reasoning.**
- **Weakest point:** telling real changes from line-ending noise in `git status` after `build_runner` on Windows. `git diff --stat` decides.
- A failing number is for Opus with high reasoning, or for a person.

### What was tried before this plan was written

All blocks were applied by the script of step 1, from this document, to a clean copy of the repository at `1e2f7cd5` with the changes of the earlier tickets #1259 and #1260. The result was the same as the code that was tested.

- **Passed on SQLite:** the tests of `soar_score_core` in `test/scoring`, `test/services` and `test/sync`, all tests of the API and API handlers packages, and all of the server's `test/api_slice`. Analysis had no issues in those packages and the server.
- **Not run:** anything on PostgreSQL, the complete `melos test`, the contest app's tests, and the end-to-end tests. #1261 and #1262 were not in the copy. They change the contest app and documents, and none of the files of this plan.
