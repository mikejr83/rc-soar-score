# Plan: #1260 F3L and F5L scoring profiles and system data

Ticket: [#1260](https://github.com/mikejr83/rc-soar-score/issues/1260), part of [#1258](https://github.com/mikejr83/rc-soar-score/issues/1258). Design: [ADR 0008](../../../docs/adr/0008-res-scoring-profiles.md). Rules: [f3l.md](../../business-requirements/disciplines/f3l.md) and [f5l.md](../../business-requirements/disciplines/f5l.md). Rows: [f3l.md](../../data-model/examples/disciplines/f3l.md) and [f5l.md](../../data-model/examples/disciplines/f5l.md).

## Goal

- The scoring engine scores F3L and F5L flights through a shared `ResProfile`.
- The app ships the two discipline profiles and the two RES landing tables, and an existing installation receives them at its next start.
- The server refuses to save an F3L or F5L configuration whose maximum flight time is above the working time.
- Results of the existing disciplines do not change, and neither do the settings they accept.

|                 |                                                                      |
| --------------- | -------------------------------------------------------------------- |
| Branch          | `feat/f3l-f5l-1260-scoring-profiles`                                 |
| Branch from     | `feature/f3l-f5l`                                                    |
| Pull request to | `feature/f3l-f5l`                                                    |
| Depends on      | #1259, merged into `feature/f3l-f5l`                                 |
| Next tickets    | #1261 and later, see [the contract](#contract-for-the-later-tickets) |

### Out of scope

Do not do any of this here, even where it looks unfinished:

- The New Contest wizard, its default for dropped rounds and the configuration page (#1261). `WizardDiscipline`, `ScoringSettings` and `ContestCreator` stay as they are.
- A check on the configuration page of the app (#1261). This ticket adds the one on the server.
- Score entry pages (#1262 and later), except the one `switch` in step 5.
- The public site, `README.md` and `PRODUCT.md`. They must not say that F3L or F5L is supported before the release.
- Demo contests (#1266) and the release (#1267).
- A combined ranking of qualifying rounds and a fly-off.

## The rules, in short

These are already in the code of this plan. They are here so that you can recognize a wrong result.

| Rule            | F3L                                                                                    | F5L                             |
| --------------- | -------------------------------------------------------------------------------------- | ------------------------------- |
| Target time     | 360 s                                                                                  | 390 s                           |
| Working time    | 540 s                                                                                  | 540 s                           |
| Points          | 2 for each counted second                                                              | the same                        |
| Counted time    | the time up to the target, then `2 * target - time`, never below 0                     | the same                        |
| Refused         | a time of the working time or more; a target above the working time (equal is allowed) | the same                        |
| Late landing    | flight points stay, landing bonus is 0, no other penalty                               | the same                        |
| Zero conditions | `out_of_bounds`, `overflight_gt_30s`                                                   | those two and `limiter_invalid` |
| Combinations    | at most one zero condition, and none together with a late landing                      | the same                        |
| Group score     | Normalized to 1000, rounded to 0 decimals; a group of zeros gives 0                    | the same                        |
| Dropped round   | after round 5                                                                          | after round 6                   |

A flight more than one minute over the target **still scores**. That is the difference with ALES and Thermal Duration.

`drop_after_rounds` is in `default_options` of the system profile row and **not** in `defaultOptions` of the scoring class. The engine refuses an option it does not know, and the contest passes the dropped rounds separately.

## How to work through this plan

1. Do the steps in order. Each step has everything it needs.
2. All paths are relative to the repository root. Run a command from the repository root unless the step names another directory. Commands are for Bash (Git Bash on Windows), unless a block says PowerShell.
3. A **Create** block is a whole new file. Do not type it: step 1 has a script that writes it from this document.
4. An **Edit** block gives text to find and the text that replaces it. The found text occurs exactly once in the file. If it is not there, stop and report.
5. Do not change a test to make it pass, except where a step says so.
6. Never edit `sync_payload_contract.txt`, `system_f3l_profile.dart` or `system_f5l_profile.dart` by hand. A command writes them.

## Before you start

```bash
git status --short
git fetch origin
git switch -c feat/f3l-f5l-1260-scoring-profiles feature/f3l-f5l
git grep -n "currentSchemaVersion = " -- packages/soar_score_data/lib/database.dart
git grep -n "minSchemaVersion = 8" -- packages/soar_score_core/lib/sync/sync_protocol.dart
git grep -n "f5l," -- packages/soar_score_core/lib/enums/discipline_type.dart
git grep -n "sequence = " -- packages/soar_score_core/lib/models/sync/system_seed.dart
git grep -n "_firstRunBudget = " -- packages/soar_score_data/test
git ls-files packages/soar_score_core/lib/scoring/res
```

Expected, in order: nothing; no error from the next two; one line with `currentSchemaVersion = 8;`; one line; one line; one line with `sequence = 4;`; one line with `_firstRunBudget = 50;`; nothing.

**Stop and report** if any of these differs. If the schema version is 7, #1259 is not merged yet or your `feature/f3l-f5l` is old.

```bash
flutter pub get
git status --short
```

`flutter pub get`, `dart run` and `dart test` can change files that do not belong to this ticket. Whenever one of these shows up in `git status`, restore it:

```bash
git checkout -- pubspec.lock apps/soar_score_contest/windows/flutter apps/soar_score_self_score/lib/l10n
```

On Windows, `test/sync/sync_payload_contract_test.dart` in `packages/soar_score_core` can fail before you change anything, with `\r` in every line of its message. That comes from Windows line endings. Step 6 rewrites the file.

## Step 1: write the new files

Create the file `.dart_tool/extract_plan.dart` with this content. The folder is ignored by Git, so the script is never committed.

```dart
import 'dart:io';

/// Writes every "#### Create" block of a plan to its file.
void main(List<String> args) {
  final lines = File(args.single).readAsLinesSync();
  for (var i = 0; i < lines.length; i++) {
    final path = RegExp(r'^#### Create `(.+)`$').firstMatch(lines[i])?[1];
    if (path == null) continue;
    var start = i + 1;
    while (!lines[start].startsWith('`' * 3)) {
      start++;
    }
    final fence = RegExp('^`+').stringMatch(lines[start])!;
    final end = lines.indexOf(fence, start + 1);
    File(path)
      ..parent.createSync(recursive: true)
      ..writeAsStringSync('${lines.sublist(start + 1, end).join('\n')}\n');
    stdout.writeln('wrote $path');
  }
}
```

Run it:

```bash
dart run .dart_tool/extract_plan.dart plan/implementation/f3l-f5l/1260-scoring-profiles-and-system-data.md
```

Expected: 12 lines that start with `wrote`: seven files in `lib/scoring/res/`, three in `test/scoring/res/`, `recalculate_res_contest_test.dart` and `.dart_tool/gen_res_profiles.dart`. All of them are printed below. You do not need to read them to do the steps.

The new files do not compile until step 2 is done.

## Step 2: the scoring classes

Step 1 already wrote these seven files. The options and the result class follow `lib/scoring/thermal/`; the late landing follows `lib/scoring/f3j/`.

#### Create `packages/soar_score_core/lib/scoring/res/res.dart`

```dart
export 'f3l_profile.dart';
export 'f5l_profile.dart';
export 'res_flight_result.dart';
export 'res_options.dart';
export 'res_profile.dart';
export 'res_zero_reason.dart';
```

#### Create `packages/soar_score_core/lib/scoring/res/res_zero_reason.dart`

```dart
import '../recalculation/recalculation_view.dart';

/// A reportable reason an F3L or F5L flight scored zero.
///
/// [code] matches the `zero_reason_code` of the profile's score fields, and
/// is also the key of the status flag that sets it.
enum ResZeroReason implements RecalcZeroReason {
  /// The model came to rest outside the landing zone.
  outOfBounds('out_of_bounds'),

  /// The model landed more than 30 seconds after the working time ended.
  overflightOver30Seconds('overflight_gt_30s'),

  /// The launch limiter settings were not the required ones (F5L only).
  limiterInvalid('limiter_invalid');

  /// Creates a zero reason from its [code].
  const ResZeroReason(this.code);

  /// The `zero_reason_code` of the profile's score fields.
  @override
  final String code;
}
```

#### Create `packages/soar_score_core/lib/scoring/res/res_flight_result.dart`

```dart
import 'package:equatable/equatable.dart';

import '../../enums/flight_outcome.dart';
import '../group/pilot_round.dart';
import '../profile/duration_scoring_profile.dart';
import 'res_zero_reason.dart';

/// The calculated result of one F3L or F5L flight, with its audit values.
class ResFlightResult extends Equatable implements DurationFlightResult {
  /// Builds a flight result. All point values are in points; [zeroReasons]
  /// is empty for an ordinary zero.
  ResFlightResult({
    required this.outcome,
    List<ResZeroReason> zeroReasons = const [],
    this.lateLanding = false,
    this.flightPoints = 0,
    this.landingBonus = 0,
    this.overflightSeconds = 0,
    this.flightPenalty = 0,
  }) : zeroReasons = List.unmodifiable(zeroReasons);

  /// `zero` for a forced zero or a blank score, otherwise `scored`. A scored
  /// flight can still have a raw score of zero.
  @override
  final FlightOutcome outcome;

  /// Why the flight scored zero; empty for an ordinary zero.
  @override
  final List<ResZeroReason> zeroReasons;

  /// True when the pilot landed after the working time, within 30 seconds.
  @override
  final bool lateLanding;

  /// Points for the time flown, after the time over the target is taken off.
  @override
  final double flightPoints;

  /// The landing bonus awarded; zero after a late landing or a forced zero.
  @override
  final double landingBonus;

  /// Seconds flown past the target time.
  final double overflightSeconds;

  /// The flight penalty entered with the score.
  @override
  final double flightPenalty;

  /// A late landing loses the landing bonus and has no fixed penalty.
  @override
  double get latePenalty => 0;

  /// F3L and F5L have no launch height penalty.
  @override
  double get heightPenalty => 0;

  /// F3L and F5L have no non-droppable zero.
  @override
  bool get nonDroppable => false;

  /// Flight points plus the landing bonus less the flight penalty, never
  /// below zero.
  @override
  double get rawScore {
    final score = flightPoints + landingBonus - flightPenalty;
    return score < 0 ? 0 : score;
  }

  /// This flight as input to the group score.
  PilotRound toPilotRound(String pilotId, {bool retired = false}) => PilotRound(
    pilotId: pilotId,
    flightPoints: flightPoints,
    landingBonus: landingBonus,
    deductions: flightPenalty,
    retired: retired,
  );

  /// The values that participate in value equality.
  @override
  List<Object?> get props => [
    outcome,
    zeroReasons,
    lateLanding,
    flightPoints,
    landingBonus,
    overflightSeconds,
    flightPenalty,
  ];
}
```

#### Create `packages/soar_score_core/lib/scoring/res/res_options.dart`

```dart
import 'package:equatable/equatable.dart';

import '../../enums/group_score_mode.dart';
import '../../enums/rounding_mode.dart';
import '../../errors/scoring_validation_error.dart';
import '../duration/target_time_rules.dart';
import '../group/group_score_options.dart';
import '../profile/scoring_issue.dart';

/// The resolved F3L or F5L contest options, parsed and checked.
///
/// Keys follow `plan/data-model/examples/disciplines/f3l.md`, `f5l.md` and
/// `plan/data-model/contest-options.md`.
class ResOptions extends Equatable {
  const ResOptions._({
    required this.targetTime,
    required this.workingTimeSeconds,
    required this.groupScore,
  });

  /// Parses [options]; throws [ScoringValidationError] for bad values,
  /// including a target time above the working time.
  factory ResOptions.fromMap(Map<String, Object?> options) {
    final issues = <ScoringIssue>[];

    void bad(String key, String message) => issues.add(
      ScoringIssue(code: 'invalid_option', fieldId: key, message: message),
    );

    num? number(String key, bool Function(num) ok, String rule) {
      final value = options[key];
      if (value is num && value.isFinite && ok(value)) return value;
      bad(key, '"$key" must be $rule.');
      return null;
    }

    int? whole(String key, bool Function(int) ok, String rule) {
      final value = options[key];
      if (value is int && ok(value)) return value;
      bad(key, '"$key" must be $rule.');
      return null;
    }

    T? choice<T>(String key, List<T> values, String Function(T) text) {
      for (final value in values) {
        if (text(value) == options[key]) return value;
      }
      bad(key, '"$key" has a value that is not allowed.');
      return null;
    }

    final target = number(
      'target_time',
      (v) => v > 0 && v < 3600,
      'above 0 and below 3600',
    );
    final workingTime = number(
      'working_time',
      (v) => v > 0 && v < 3600,
      'above 0 and below 3600',
    );
    if (target != null && workingTime != null) {
      issues.addAll(timeIssues(target: target, workingTime: workingTime));
    }
    final pointsPerSecond = number(
      'points_per_second',
      (v) => v > 0,
      'above 0',
    );
    final fractionalSeconds = whole(
      'fractional_seconds',
      (v) => v >= 0 && v <= 3,
      '0 to 3',
    );
    final mode = choice(
      'group_score_mode',
      GroupScoreMode.values,
      (m) => m.json,
    );
    final rounding = choice(
      'rounding_mode',
      RoundingMode.values,
      (m) => m.json,
    );
    final decimals = whole('decimal_places', (v) => v >= 0 && v <= 3, '0 to 3');

    if (issues.isNotEmpty) throw ScoringValidationError(issues);
    return ResOptions._(
      targetTime: TargetTimeRules(
        pointsPerSecond: pointsPerSecond!.toDouble(),
        targetTimeSeconds: target!.toDouble(),
        timeDecimals: fractionalSeconds!,
      ),
      workingTimeSeconds: workingTime!.toDouble(),
      groupScore: GroupScoreOptions(
        mode: mode!,
        roundingMode: rounding!,
        decimalPlaces: decimals!,
      ),
    );
  }

  /// The problem with a [target] time above the [workingTime], both in
  /// seconds; empty when they fit. They may be equal.
  static List<ScoringIssue> timeIssues({
    required num target,
    required num workingTime,
  }) => [
    if (target > workingTime)
      const ScoringIssue(
        code: 'invalid_option',
        fieldId: 'target_time',
        message: '"target_time" must not be above "working_time".',
      ),
  ];

  /// Target-time scoring: points per second, the target time in seconds, and
  /// the fractional-second digits.
  final TargetTimeRules targetTime;

  /// The working time in seconds: a flown time may never reach it.
  final double workingTimeSeconds;

  /// How the flight feeds into the group score.
  final GroupScoreOptions groupScore;

  /// The values that participate in value equality.
  @override
  List<Object?> get props => [targetTime, workingTimeSeconds, groupScore];
}
```

#### Create `packages/soar_score_core/lib/scoring/res/res_profile.dart`

```dart
import '../../enums/flight_outcome.dart';
import '../../enums/score_field_kind.dart';
import '../../enums/score_field_type.dart';
import '../../errors/scoring_validation_error.dart';
import '../group/group_score_entry.dart';
import '../group/group_score_options.dart';
import '../group/pilot_round.dart';
import '../profile/duration_scoring_profile.dart';
import '../profile/scoring_field_definition.dart';
import '../profile/scoring_issue.dart';
import 'res_flight_result.dart';
import 'res_options.dart';
import 'res_zero_reason.dart';

/// The scoring F3L and F5L share: a target time inside a longer working time
/// (`docs/adr/0008-res-scoring-profiles.md`).
///
/// A class supplies its discipline, versions, default options and zero
/// conditions. Field keys and option keys follow
/// `plan/data-model/examples/disciplines/f3l.md` and `f5l.md`.
abstract class ResProfile extends DurationScoringProfile {
  /// Creates a profile whose flights score zero for any of [zeroConditions].
  ResProfile({required List<ResZeroReason> zeroConditions})
    : zeroConditions = List.unmodifiable(zeroConditions);

  /// The conditions that force a zero, in display order. Each is a status
  /// flag whose key is its [ResZeroReason.code].
  final List<ResZeroReason> zeroConditions;

  static const _zeroLabels = {
    ResZeroReason.outOfBounds: 'Out of Bounds',
    ResZeroReason.overflightOver30Seconds: 'Over 30 Seconds Late',
    ResZeroReason.limiterInvalid: 'Launch Limiter Invalid',
  };

  /// The score fields for a flight: time flown in seconds, the landing, the
  /// status flags and whole-point flight and cumulative penalties.
  @override
  late final List<ScoringFieldDefinition> fields = List.unmodifiable([
    ScoringFieldDefinition(
      id: 'time_flown',
      label: 'Time Flown',
      type: ScoreFieldType.time,
      unit: 's',
      precision: 3,
      min: 0,
    ),
    ScoringFieldDefinition(
      id: 'landing',
      label: 'Landing',
      type: ScoreFieldType.landing,
      dependsOn: ['late_landing'],
    ),
    ScoringFieldDefinition(
      id: 'late_landing',
      label: 'Late Landing',
      type: ScoreFieldType.bool,
      kind: ScoreFieldKind.statusFlag,
      dependsOn: [for (final zero in zeroConditions) zero.code],
    ),
    for (final condition in zeroConditions)
      ScoringFieldDefinition(
        id: condition.code,
        label: _zeroLabels[condition]!,
        type: ScoreFieldType.bool,
        kind: ScoreFieldKind.statusFlag,
        dependsOn: [
          'late_landing',
          for (final other in zeroConditions)
            if (other != condition) other.code,
        ],
      ),
    ScoringFieldDefinition(
      id: 'flight_penalty',
      label: 'Flight Penalty',
      type: ScoreFieldType.int,
      min: 0,
    ),
    ScoringFieldDefinition(
      id: 'cumulative_penalty',
      label: 'Cumulative Penalty',
      type: ScoreFieldType.int,
      min: 0,
    ),
    ScoringFieldDefinition(
      id: 'raw_score',
      label: 'Raw Score',
      type: ScoreFieldType.float,
      kind: ScoreFieldKind.derived,
    ),
  ]);

  List<ResZeroReason> _selectedZeros(Map<String, Object?> components) => [
    for (final condition in zeroConditions)
      if (components[condition.code] == true) condition,
  ];

  /// The zero conditions are mutually exclusive, and none of them can be
  /// combined with a late landing.
  @override
  List<ScoringIssue> validateCombination(Map<String, Object?> components) {
    final zeros = _selectedZeros(components);
    return [
      if (zeros.length > 1)
        const ScoringIssue(
          code: 'exclusive_status',
          message: 'Select only one zero condition.',
        ),
      if (zeros.isNotEmpty && components['late_landing'] == true)
        const ScoringIssue(
          code: 'exclusive_status',
          message: 'Late landing cannot be combined with a zero condition.',
        ),
    ];
  }

  /// The target time must not be above the working time. A contest that breaks
  /// this is refused when it is configured, not first when it is scored.
  @override
  List<ScoringIssue> validateOptionCombination(Map<String, Object?> options) =>
      ResOptions.timeIssues(
        target: options['target_time']! as num,
        workingTime: options['working_time']! as num,
      );

  /// Calculates one flight.
  ///
  /// [overrides] are the contest's option overrides over the official
  /// defaults. [landingBonus] is the point value of the landing table entry
  /// the pilot selected, which the caller resolves from the stored table.
  ///
  /// A zero condition is a forced zero with the reason kept: time and landing
  /// are ignored. A time over the target loses the excess and is never a zero
  /// condition by itself, however long it is. A late landing keeps the flight
  /// points and loses the landing bonus. A blank score is an ordinary zero
  /// with no reason. Anything invalid throws [ScoringValidationError] and
  /// nothing is repaired.
  @override
  ResFlightResult calculate(
    Map<String, Object?> components, {
    Map<String, Object?>? overrides,
    double landingBonus = 0,
  }) {
    if (!landingBonus.isFinite || landingBonus < 0) {
      throw ArgumentError.value(landingBonus, 'landingBonus');
    }
    final options = this.options(overrides);
    validateOrThrow(components);

    final flightPenalty = (components['flight_penalty'] as int? ?? 0)
        .toDouble();

    final zeros = _selectedZeros(components);
    if (zeros.isNotEmpty) {
      return ResFlightResult(
        outcome: FlightOutcome.zero,
        zeroReasons: zeros,
        flightPenalty: flightPenalty,
      );
    }
    final time = (components['time_flown'] as num?)?.toDouble();
    if (time == null) {
      return ResFlightResult(
        outcome: FlightOutcome.zero,
        flightPenalty: flightPenalty,
      );
    }
    if (time >= options.workingTimeSeconds) {
      throw ScoringValidationError(const [
        ScoringIssue(
          code: 'out_of_range',
          fieldId: 'time',
          message: 'Time must be less than the working time.',
        ),
      ]);
    }

    final late = components['late_landing'] == true;
    return ResFlightResult(
      outcome: FlightOutcome.scored,
      lateLanding: late,
      flightPoints: options.targetTime.flightPoints(time),
      landingBonus: late ? 0 : landingBonus,
      overflightSeconds: options.targetTime.overflightSeconds(time),
      flightPenalty: flightPenalty,
    );
  }

  /// The parsed options of a contest's [overrides] over the defaults.
  ResOptions options([Map<String, Object?>? overrides]) =>
      ResOptions.fromMap(resolveOptions(overrides));

  @override
  PilotRound toPilotRound(
    DurationFlightResult result,
    String pilotId, {
    bool retired = false,
  }) => (result as ResFlightResult).toPilotRound(pilotId, retired: retired);

  /// If all pilots of a group receive a zero raw score, they are awarded 0
  /// for the round, whatever the group's score mode.
  @override
  List<GroupScoreEntry> groupScores(
    List<PilotRound> pilots,
    GroupScoreOptions options,
  ) {
    final allZeroRaw = pilots
        .where((p) => !p.retired)
        .every((p) => p.rawScore == 0);
    if (!allZeroRaw) return super.groupScores(pilots, options);
    return [
      for (final p in pilots)
        GroupScoreEntry(
          pilotId: p.pilotId,
          rawScore: p.rawScore,
          groupScore: 0,
        ),
    ];
  }

  @override
  GroupScoreOptions groupScoreOptions(Map<String, Object?> options) =>
      this.options(options).groupScore;

  @override
  EntryFormHints entryFormHints(Map<String, Object?> overrides) =>
      EntryFormHints(
        // Neither class records a motor restart, so the form never offers it.
        motorRestartAllowed: false,
        timeDecimals: options(overrides).targetTime.timeDecimals,
      );
}
```

#### Create `packages/soar_score_core/lib/scoring/res/f3l_profile.dart`

```dart
import '../../enums/discipline_type.dart';
import '../recalculation/calculation_version.dart';
import 'res_profile.dart';
import 'res_zero_reason.dart';

/// The official F3L scoring profile, rules version 1.
///
/// Rules: `plan/business-requirements/disciplines/f3l.md`.
class F3lProfile extends ResProfile {
  /// Creates the official F3L profile.
  F3lProfile()
    : super(
        zeroConditions: const [
          ResZeroReason.outOfBounds,
          ResZeroReason.overflightOver30Seconds,
        ],
      );

  /// The discipline this profile implements.
  @override
  DisciplineType get discipline => DisciplineType.f3l;

  /// The F3L rules version implemented by this profile.
  @override
  int get rulesVersion => 1;

  /// The official defaults: 6:00 inside a 9:00 working time.
  @override
  Map<String, Object?> get defaultOptions => const {
    'target_time': 360,
    'working_time': 540,
    'points_per_second': 2.0,
    'fractional_seconds': 0,
    'group_score_mode': 'Normalized',
    'rounding_mode': 'Round',
    'decimal_places': 0,
  };

  @override
  String get calculationVersion => f3lCalculationVersion;
}
```

#### Create `packages/soar_score_core/lib/scoring/res/f5l_profile.dart`

```dart
import '../../enums/discipline_type.dart';
import '../recalculation/calculation_version.dart';
import 'res_profile.dart';
import 'res_zero_reason.dart';

/// The official F5L scoring profile, rules version 1.
///
/// Rules: `plan/business-requirements/disciplines/f5l.md`.
class F5lProfile extends ResProfile {
  /// Creates the official F5L profile.
  F5lProfile()
    : super(
        zeroConditions: const [
          ResZeroReason.outOfBounds,
          ResZeroReason.overflightOver30Seconds,
          ResZeroReason.limiterInvalid,
        ],
      );

  /// The discipline this profile implements.
  @override
  DisciplineType get discipline => DisciplineType.f5l;

  /// The F5L rules version implemented by this profile.
  @override
  int get rulesVersion => 1;

  /// The official defaults: 6:30 inside a 9:00 working time.
  @override
  Map<String, Object?> get defaultOptions => const {
    'target_time': 390,
    'working_time': 540,
    'points_per_second': 2.0,
    'fractional_seconds': 0,
    'group_score_mode': 'Normalized',
    'rounding_mode': 'Round',
    'decimal_places': 0,
  };

  @override
  String get calculationVersion => f5lCalculationVersion;
}
```

Now connect them.

#### Edit `packages/soar_score_core/lib/scoring/scoring.dart`

Find:

```dart
export 'recalculation/recalculation.dart';
```

Replace with:

```dart
export 'recalculation/recalculation.dart';
export 'res/res.dart';
```

#### Edit `packages/soar_score_core/lib/scoring/recalculation/calculation_version.dart`

At the end of the file.

Find:

```dart
const String thermalCalculationVersion = 'thermal-1';
```

Replace with:

```dart
const String thermalCalculationVersion = 'thermal-1';

/// The version of the F3L calculation logic, stamped on every stored result.
///
/// Bump it by hand whenever a change alters any F3L score, ranking or total
/// for the same inputs. Every result stamped with an older value is then
/// stale and is recomputed before it is shown as official.
const String f3lCalculationVersion = 'f3l-1';

/// The version of the F5L calculation logic, stamped on every stored result.
///
/// Bump it by hand whenever a change alters any F5L score, ranking or total
/// for the same inputs. Every result stamped with an older value is then
/// stale and is recomputed before it is shown as official.
const String f5lCalculationVersion = 'f5l-1';
```

#### Edit `packages/soar_score_core/lib/scoring/profile/scoring_profile_registry.dart`

Find:

```dart
import '../f5j/f5j_profile.dart';
```

Replace with:

```dart
import '../f5j/f5j_profile.dart';
import '../res/f3l_profile.dart';
import '../res/f5l_profile.dart';
```

Find:

```dart
    ThermalProfile(),
```

Replace with:

```dart
    ThermalProfile(),
    F3lProfile(),
    F5lProfile(),
```

#### Edit `packages/soar_score_core/lib/scoring/profile/duration_scoring_profile.dart`

F3L is not a multi-task discipline.

Find:

```dart
/// [ScoringProfile] stays the generic contract; multi-task profiles
/// (F3K/F3L) extend it directly and never reach this level.
```

Replace with:

```dart
/// [ScoringProfile] stays the generic contract; a multi-task profile (F3K)
/// extends it directly and never reaches this level.
```

Next, the check of the two times when a contest is configured. The rule is in `ResOptions.timeIssues`, and the engine and the configuration check both use it. The configuration check gets it from the scoring profile, so it never names a discipline.

#### Edit `packages/soar_score_core/lib/scoring/profile/scoring_profile.dart`

Find:

```dart
  /// The definition of the field with [id], or null if none matches.
```

Replace with:

```dart
  /// Checks rules that span several contest options, after each option passed
  /// its own checks. [options] are resolved: the defaults with the contest's
  /// overrides over them. The default has none.
  List<ScoringIssue> validateOptionCombination(Map<String, Object?> options) =>
      const [];

  /// The definition of the field with [id], or null if none matches.
```

#### Edit `packages/soar_score_core/lib/services/discipline_config_validator.dart`

Every place that saves a new configuration calls `DisciplineConfigValidator.validate`, so no other file changes.

Find:

```dart
import '../errors/scoring_validation_error.dart';
```

Replace with:

```dart
import '../errors/scoring_validation_error.dart';
import '../errors/unknown_scoring_profile_error.dart';
```

Find:

```dart
import '../scoring/profile/scoring_issue.dart';
```

Replace with:

```dart
import '../scoring/profile/scoring_issue.dart';
import '../scoring/profile/scoring_profile.dart';
import '../scoring/profile/scoring_profile_registry.dart';
```

Find:

```dart
/// configuration fields of its discipline profile.
```

Replace with:

```dart
/// configuration fields of its discipline profile, and then against the rules
/// of the scoring profile that span several settings.
```

Find:

```dart
    if (issues.isNotEmpty) throw ScoringValidationError(issues);
  }
```

Replace with:

```dart
    if (issues.isEmpty) issues.addAll(_checkCombination(profile, discipline));
    if (issues.isNotEmpty) throw ScoringValidationError(issues);
  }

  /// The problems between settings that are valid by themselves, by the rules
  /// of the scoring profile. A discipline that has none yet has no such rules.
  static List<ScoringIssue> _checkCombination(
    DisciplineProfileWithRules profile,
    Map<String, Object?> discipline,
  ) {
    final ScoringProfile scoring;
    try {
      scoring = ScoringProfileRegistry.standard().resolve(
        profile.profile.type,
        profile.profile.version,
      );
    } on UnknownScoringProfileError {
      return const [];
    }
    return scoring.validateOptionCombination({
      ...scoring.defaultOptions,
      for (final MapEntry(:key, :value) in discipline.entries) key: ?value,
    });
  }
```

| Way to store a configuration                                                           | Checked                                                                                                                                                                                                |
| -------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| `POST /contests/{id}/configuration`, on the hosted service and in the app's own server | Yes, through `ContestConfigurationService.save`. The answer is 400 `invalid_request`, and nothing is stored                                                                                            |
| New Contest wizard, demo data                                                          | Yes, through the same service                                                                                                                                                                          |
| GliderScore import, contest and restore                                                | Yes, in `contest_import_repository.dart`                                                                                                                                                               |
| A change of only one of the two times                                                  | Yes. A save always holds all settings. One that is left out is the default, never the value of the revision before                                                                                     |
| A different time for one round                                                         | Does not exist. A contest has one set of discipline settings for all rounds                                                                                                                            |
| Synchronization from an installation, `.rcsoar` import and restoring an archive        | No, on purpose. They copy a revision that another installation has already saved and checked, and they check no setting of any discipline. Refusing one here would block the contest and not repair it |

Do not add a check to the last row.

Check:

```bash
(cd packages/soar_score_core && dart analyze --fatal-infos lib)
```

Expected: `No issues found!`.

## Step 3: the landing tables

The two RES tables have the values of the F3J tables, so both use the same entries. The F3J tables do not change.

#### Edit `packages/soar_score_core/lib/models/landing/system_landing_tables.dart`

Six edits, in this order.

Find:

```dart
    '019a3c4b-8f2a-7b1c-9d4e-6f5a3b2c3c02',
  );
```

Replace with:

```dart
    '019a3c4b-8f2a-7b1c-9d4e-6f5a3b2c3c02',
  );

  /// The F3L and F5L default: the scorer selects the points directly.
  static final resStandardId = Id.parse('019a3c52-8f2a-7b1c-9d4e-6f5a3b2c1a01');

  /// The official F3L and F5L table: the scorer selects a distance in meters.
  static final resDistanceId = Id.parse('019a3c52-8f2a-7b1c-9d4e-6f5a3b2c1a02');
```

Find:

```dart
    thermalStandard,
  ];
```

Replace with:

```dart
    thermalStandard,
    resStandard,
    resDistance,
  ];
```

Find:

```dart
    entries: [
      for (final (_, points) in _f3jDistances)
        (key: 'points_$points', label: '$points pts', points: points),
      (key: 'points_0', label: '0 pts', points: 0),
    ],
  );
```

Replace with:

```dart
    entries: _f3jPointEntries,
  );
```

Find:

```dart
    entries: [
      for (final (meters, points) in _f3jDistances)
        (
          key: 'within_${meters.replaceAll('.', '_')}m',
          label: '${meters}m',
          points: points,
        ),
      (key: 'over_15m', label: 'Over 15m', points: 0),
    ],
  );
```

Replace with:

```dart
    entries: _f3jDistanceEntries,
  );

  /// The RES tables have the values of the F3J tables under their own ids, so
  /// a rule change to one class does not touch the other.
  static final resStandard = _table(
    id: resStandardId,
    name: 'RES Standard Landing Table',
    inputUnit: LandingInputUnit.points,
    idPrefix: '019a3c52-8f2a-7b1c-9d4e-6f5a3b2c1b',
    entries: _f3jPointEntries,
    createdAt: DateTime.utc(2026, 12, 22),
  );

  static final resDistance = _table(
    id: resDistanceId,
    name: 'RES Landing Distance Table',
    inputUnit: LandingInputUnit.meters,
    idPrefix: '019a3c52-8f2a-7b1c-9d4e-6f5a3b2c1d',
    entries: _f3jDistanceEntries,
    createdAt: DateTime.utc(2026, 12, 22),
  );

  static List<({String key, String label, int points})> get _f3jPointEntries =>
      [
        for (final (_, points) in _f3jDistances)
          (key: 'points_$points', label: '$points pts', points: points),
        (key: 'points_0', label: '0 pts', points: 0),
      ];

  static List<({String key, String label, int points})>
  get _f3jDistanceEntries => [
    for (final (meters, points) in _f3jDistances)
      (
        key: 'within_${meters.replaceAll('.', '_')}m',
        label: '${meters}m',
        points: points,
      ),
    (key: 'over_15m', label: 'Over 15m', points: 0),
  ];
```

Find:

```dart
    int firstEntry = 1,
  }) =>
```

Replace with:

```dart
    int firstEntry = 1,
    DateTime? createdAt,
  }) =>
```

Find:

```dart
      createdAt: DateTime.utc(2026, 9, 15),
```

Replace with:

```dart
      createdAt: createdAt ?? DateTime.utc(2026, 9, 15),
```

The ids of the entries are new here, because the example document does not give them: the prefix in `idPrefix` and a two-digit hexadecimal counter from `01`. They can never change after a release.

## Step 4: the discipline profiles

The rows are already complete in `plan/data-model/examples/disciplines/f3l.md` and `f5l.md`, and a test compares the code with those documents. A throwaway script copies them, so that nobody types 1000 lines. Step 1 already wrote the script.

#### Create `.dart_tool/gen_res_profiles.dart`

````dart
import 'dart:convert';
import 'dart:io';

/// Writes system_f3l_profile.dart and system_f5l_profile.dart from the example
/// documents. Run from the repository root. Throwaway: never committed.
void main() {
  for (final name in ['f3l', 'f5l']) {
    final text = File('plan/data-model/examples/disciplines/$name.md')
        .readAsStringSync()
        .replaceAll('\r\n', '\n');
    Object? block(String heading) {
      final start = text.indexOf('\n## $heading\n');
      if (start < 0) throw StateError('$name: no section $heading');
      final from = text.indexOf('```json\n', start) + 8;
      return jsonDecode(text.substring(from, text.indexOf('\n```', from)));
    }

    String list(String type, String field) {
      final rows = [
        for (final row in block(type)! as List)
          '$type.fromJson(const ${literal(row)}),',
      ];
      return '$field: [\n${rows.join('\n')}\n],';
    }

    final upper = name.toUpperCase();
    final camel = 'systemF${name.substring(1)}Profile';
    File(
      'packages/soar_score_core/lib/models/discipline/system/system_${name}_profile.dart',
    ).writeAsStringSync('''
import '../discipline_config_field.dart';
import '../discipline_formula.dart';
import '../discipline_profile.dart';
import '../discipline_profile_with_rules.dart';
import '../discipline_rule.dart';
import '../discipline_score_field.dart';
import '../discipline_validation.dart';

/// The $upper discipline profile the system ships.
///
/// Mirrors `plan/data-model/examples/disciplines/$name.md`; a test compares
/// the two, so change the document and this file together.
final $camel = DisciplineProfileWithRules(
profile: DisciplineProfile.fromJson(const ${literal(block('DisciplineProfile'))}),
${list('DisciplineConfigField', 'configFields')}
${list('DisciplineScoreField', 'scoreFields')}
${list('DisciplineValidation', 'validations')}
${list('DisciplineFormula', 'formulas')}
${list('DisciplineRule', 'rules')}
);
''');
  }
}

/// [value] as a Dart literal.
String literal(Object? value) => switch (value) {
  final Map<String, Object?> map =>
    '{${map.entries.map((e) => '${literal(e.key)}: ${literal(e.value)}').join(', ')}}',
  final List<Object?> list => '[${list.map(literal).join(', ')}]',
  final String text =>
    "'${text.replaceAll(r'\', r'\\').replaceAll("'", r"\'").replaceAll(r'$', r'\$')}'",
  _ => '$value',
};
````

Run it once and format the result:

```bash
dart run .dart_tool/gen_res_profiles.dart
dart format packages/soar_score_core/lib/models/discipline/system
```

Expected: the new files `system_f3l_profile.dart` and `system_f5l_profile.dart` in `packages/soar_score_core/lib/models/discipline/system/`.

#### Edit `packages/soar_score_core/lib/models/discipline/system_discipline_profiles.dart`

Find:

```dart
import 'system/system_f3j_profile.dart';
```

Replace with:

```dart
import 'system/system_f3j_profile.dart';
import 'system/system_f3l_profile.dart';
```

Find:

```dart
import 'system/system_f5j_profile.dart';
```

Replace with:

```dart
import 'system/system_f5j_profile.dart';
import 'system/system_f5l_profile.dart';
```

Find:

```dart
  static final thermalId = Id.parse('019a3c4b-8f2a-7b1c-9d4e-6f5a3b2c3c01');
```

Replace with:

```dart
  static final thermalId = Id.parse('019a3c4b-8f2a-7b1c-9d4e-6f5a3b2c3c01');
  static final f3lId = Id.parse('019a3c50-8f2a-7b1c-9d4e-6f5a3b2c1a01');
  static final f5lId = Id.parse('019a3c51-8f2a-7b1c-9d4e-6f5a3b2c1a01');
```

Find:

```dart
  static final thermal = systemThermalProfile;
```

Replace with:

```dart
  static final thermal = systemThermalProfile;
  static final f3l = systemF3lProfile;
  static final f5l = systemF5lProfile;
```

Find:

```dart
  static List<DisciplineProfileWithRules> get all => [f5j, f3j, ales, thermal];
```

Replace with:

```dart
  static List<DisciplineProfileWithRules> get all => [
    f5j,
    f3j,
    ales,
    thermal,
    f3l,
    f5l,
  ];
```

#### Edit `packages/soar_score_core/lib/models/sync/system_seed.dart`

An installation on sequence 4 installs the system data again at its next start and adds what is missing.

Find:

```dart
  static const int sequence = 4;
```

Replace with:

```dart
  static const int sequence = 5;
```

## Step 5: the contest app

#### Edit `apps/soar_score_contest/lib/services/scoring/score_entry_settings.dart`

In `_profileTimeDecimals`. The result stays 0 for both. It now comes from the profile.

Find:

```dart
  /// decimal place, the other disciplines whole seconds. F3L, F5L and F3K ship
  /// no scoring profile yet and resolve to 0.
```

Replace with:

```dart
  /// decimal place, the other disciplines whole seconds. F3K ships no scoring
  /// profile yet and resolves to 0.
```

Find:

```dart
      DisciplineType.f3l ||
      DisciplineType.f5l ||
      DisciplineType.f3k => const <String, Object?>{},
```

Replace with:

```dart
      DisciplineType.f3l => F3lProfile().defaultOptions,
      DisciplineType.f5l => F5lProfile().defaultOptions,
      DisciplineType.f3k => const <String, Object?>{},
```

No other line of the apps changes. The wizard still shows F3L as "Not supported yet", because it has its own list.

## Step 6: update the existing tests

Adding two profiles and two tables breaks these tests and no others. All of them check a list or a count.

#### Edit `packages/soar_score_core/test/models/discipline/system_discipline_profiles_test.dart`

Find:

```dart
    'thermal': SystemDisciplineProfiles.thermal,
```

Replace with:

```dart
    'thermal': SystemDisciplineProfiles.thermal,
    'f3l': SystemDisciplineProfiles.f3l,
    'f5l': SystemDisciplineProfiles.f5l,
```

Find:

```dart
ships F5J, F3J, ALES and Thermal with the example ids
```

Replace with:

```dart
ships every implemented discipline with the example ids
```

Find:

```dart
        '019a3c4b-8f2a-7b1c-9d4e-6f5a3b2c3c01',
```

Replace with:

```dart
        '019a3c4b-8f2a-7b1c-9d4e-6f5a3b2c3c01',
        '019a3c50-8f2a-7b1c-9d4e-6f5a3b2c1a01',
        '019a3c51-8f2a-7b1c-9d4e-6f5a3b2c1a01',
```

Find:

```dart
        DisciplineType.thermalDuration,
```

Replace with:

```dart
        DisciplineType.thermalDuration,
        DisciplineType.f3l,
        DisciplineType.f5l,
```

Find:

```dart
      expect(SystemDisciplineProfiles.thermal.profile.defaultOptions, {
        'decimal_places': 0,
      });
```

Replace with:

```dart
      expect(SystemDisciplineProfiles.thermal.profile.defaultOptions, {
        'decimal_places': 0,
      });
      expect(SystemDisciplineProfiles.f3l.profile.defaultOptions, {
        'decimal_places': 0,
        'drop_after_rounds': [5],
      });
      expect(SystemDisciplineProfiles.f5l.profile.defaultOptions, {
        'decimal_places': 0,
        'drop_after_rounds': [6],
      });
```

#### Edit `packages/soar_score_core/test/models/discipline/system_profiles_engine_test.dart`

`drop_after_rounds` is the first suggested option that the engine does not know. This is by design (ADR 0008, decision 6).

Find:

```dart
const _coreOptions = {'group_score_mode', 'rounding_mode', 'decimal_places'};
```

Replace with:

```dart
const _coreOptions = {'group_score_mode', 'rounding_mode', 'decimal_places'};

/// Core options a profile can suggest that the engine never reads: the
/// contest passes them to the totals.
const _contestOnlyOptions = {'drop_after_rounds'};
```

Find:

```dart
    ThermalProfile(),
```

Replace with:

```dart
    ThermalProfile(),
    F3lProfile(),
    F5lProfile(),
```

Find:

```dart
            in (data.defaultOptions ?? const <String, Object?>{}).entries) {
```

Replace with:

```dart
            in (data.defaultOptions ?? const <String, Object?>{}).entries) {
          if (_contestOnlyOptions.contains(key)) continue;
```

#### Edit `packages/soar_score_core/test/models/landing/landing_table_with_results_test.dart`

Find:

```dart
    test('the shipped entry keys, ids and positions are unique per table', () {
```

Replace with:

```dart
    test('the RES tables have the F3J values under their own ids', () {
      final pairs = [
        (SystemLandingTables.resStandard, SystemLandingTables.f3jStandard),
        (SystemLandingTables.resDistance, SystemLandingTables.f3jDistance),
      ];
      for (final (res, f3j) in pairs) {
        expect(res.table.inputUnit, f3j.table.inputUnit);
        expect(res.table.createdAt, DateTime.utc(2026, 12, 22));
        expect(
          [
            for (final r in res.results)
              (r.entryKey, r.displayValue, r.pointValue, r.ordinalPosition),
          ],
          [
            for (final r in f3j.results)
              (r.entryKey, r.displayValue, r.pointValue, r.ordinalPosition),
          ],
        );
      }
      final standard = SystemLandingTables.resStandard;
      expect(standard.table.id, SystemLandingTables.resStandardId);
      expect(standard.table.name, 'RES Standard Landing Table');
      expect(standard.table.inputUnit, LandingInputUnit.points);
      expect(
        standard.results.first.id.value,
        '019a3c52-8f2a-7b1c-9d4e-6f5a3b2c1b01',
      );
      final distance = SystemLandingTables.resDistance;
      expect(distance.table.id, SystemLandingTables.resDistanceId);
      expect(distance.table.name, 'RES Landing Distance Table');
      expect(distance.table.inputUnit, LandingInputUnit.meters);
      expect(
        distance.results.first.id.value,
        '019a3c52-8f2a-7b1c-9d4e-6f5a3b2c1d01',
      );
      // The F3J tables keep their own date.
      expect(
        SystemLandingTables.f3jStandard.table.createdAt,
        DateTime.utc(2026, 9, 15),
      );
    });

    test('the shipped entry keys, ids and positions are unique per table', () {
```

Find:

```dart
        '019a3c4b-8f2a-7b1c-9d4e-6f5a3b2c3c02',
```

Replace with:

```dart
        '019a3c4b-8f2a-7b1c-9d4e-6f5a3b2c3c02',
        '019a3c52-8f2a-7b1c-9d4e-6f5a3b2c1a01',
        '019a3c52-8f2a-7b1c-9d4e-6f5a3b2c1a02',
```

#### Edit `packages/soar_score_data/test/repositories/discipline_profile_repository_test.dart`

Find:

```dart
        'f3j',
        'f5j',
        'thermalDuration',
```

Replace with:

```dart
        'f3j',
        'f3l',
        'f5j',
        'f5l',
        'thermalDuration',
```

#### Edit `packages/soar_score_data/test/repositories/landing_table_repository_test.dart`

Find:

```dart
      expect(names, [...shipped, 'Mine', 'Thermal Standard Landing Table']);
      expect(anonymous, [...shipped, 'Thermal Standard Landing Table']);
```

Replace with:

```dart
      const shippedAfterMine = [
        'RES Landing Distance Table',
        'RES Standard Landing Table',
        'Thermal Standard Landing Table',
      ];
      expect(names, [...shipped, 'Mine', ...shippedAfterMine]);
      expect(anonymous, [...shipped, ...shippedAfterMine]);
```

#### Edit `packages/soar_score_data/test/seeding/system_data_seeder_statements_test.dart`

The file says to raise the budget only with a reason. The reason: two more tables and two more profiles need 18 more statements, 2 for each table and 7 for each profile. The measured count was 44 before this ticket and is 62 now; the 48 in the comment was out of date.

Find:

```dart
in multi-row inserts (48 now), so
```

Replace with:

```dart
in multi-row inserts (62 now), so
```

Find:

```dart
const _firstRunBudget = 50;
```

Replace with:

```dart
const _firstRunBudget = 64;
```

#### Edit `packages/soar_score_data/test/seeding/system_data_seeder_test.dart`

A new test: an installation on sequence 4, with four profiles and six tables, receives the new ones.

Find:

```dart
    test('a failure partway leaves no partial data', () async {
```

Replace with:

```dart
    test('an installation from before F3L and F5L gains them', () async {
      // Sequence 4 shipped four profiles and six landing tables.
      final added = {
        core.SystemDisciplineProfiles.f3lId,
        core.SystemDisciplineProfiles.f5lId,
        core.SystemLandingTables.resStandardId,
        core.SystemLandingTables.resDistanceId,
      };
      await SystemDataSeeder(
        inst.db,
        landingTables: [
          for (final table in core.SystemLandingTables.all)
            if (!added.contains(table.table.id)) table,
        ],
        profiles: [
          for (final profile in core.SystemDisciplineProfiles.all)
            if (!added.contains(profile.profile.id)) profile,
        ],
        sequence: 4,
      ).seed();
      expect(await count('discipline_profiles'), 4);
      expect(await count('landing_tables'), 6);

      expect(
        await SystemDataSeeder(inst.db).seed(),
        SystemSeedOutcome.installed,
      );

      expect(
        await repository.disciplineProfileRepository.listPublished(),
        unorderedEquals(core.SystemDisciplineProfiles.all),
      );
      expect(
        await repository.landingTableRepository.listVisibleTo(),
        unorderedEquals(core.SystemLandingTables.all),
      );
      expect(await count('mutation_records'), 0);
    });

    test('a failure partway leaves no partial data', () async {
```

#### Edit `apps/soar_score_contest/test/server/embedded_server_test.dart`

Find:

```dart
lists the four discipline profiles straight
```

Replace with:

```dart
lists the shipped discipline profiles straight
```

Find:

```dart
          DisciplineType.f3j,
          DisciplineType.f5j,
          DisciplineType.thermalDuration,
```

Replace with:

```dart
          DisciplineType.f3j,
          DisciplineType.f3l,
          DisciplineType.f5j,
          DisciplineType.f5l,
          DisciplineType.thermalDuration,
```

Find:

```dart
        hasLength(4),
```

Replace with:

```dart
        hasLength(SystemDisciplineProfiles.all.length),
```

Refresh the fingerprint of the synchronized data. The change is additive: new rows of system data. The floor stays at 8. Bash:

```bash
(cd packages/soar_score_core && UPDATE_SYNC_CONTRACT=1 dart test test/sync/sync_payload_contract_test.dart)
```

PowerShell, in `packages/soar_score_core`:

```powershell
$env:UPDATE_SYNC_CONTRACT = '1'; dart test test/sync/sync_payload_contract_test.dart; Remove-Item Env:UPDATE_SYNC_CONTRACT
```

Then:

```bash
git diff -- packages/soar_score_core/test/sync/sync_payload_contract.txt
```

Expected: two added lines (`system_f3l_profile.dart`, `system_f5l_profile.dart`) and three changed lines (`system_discipline_profiles.dart`, `system_landing_tables.dart`, `system_seed.dart`). **Stop and report** if any other line changed.

## Step 7: the new tests

Step 1 already wrote these four files.

#### Create `packages/soar_score_core/test/scoring/res/support.dart`

```dart
import 'package:soar_score_core/soar_score_core.dart';

final f3l = F3lProfile();
final f5l = F5lProfile();

/// Both classes, for the rules they share.
final resProfiles = <ResProfile>[f3l, f5l];

/// The points the RES distance table gives for the entry shown as [label],
/// for example `0.2m`.
double landing(String label) => SystemLandingTables.resDistance.results
    .singleWhere((r) => r.displayValue == label)
    .pointValue
    .toDouble();

List<String> issueCodes(void Function() run) {
  try {
    run();
  } on ScoringValidationError catch (e) {
    return [for (final i in e.issues) i.code];
  }
  return const [];
}
```

#### Create `packages/soar_score_core/test/scoring/res/res_scoring_test.dart`

```dart
import 'package:soar_score_core/soar_score_core.dart';
import 'package:test/test.dart';

import 'support.dart';

void main() {
  /// Flight points of [seconds] flown with the default options.
  double points(ResProfile profile, num seconds) =>
      profile.calculate({'time_flown': seconds}).flightPoints;

  test('F3L counts a time over 6:00 down from the target', () {
    expect(points(f3l, 0), 0);
    expect(points(f3l, 1), 2);
    expect(points(f3l, 359), 718);
    expect(points(f3l, 360), 720);
    expect(points(f3l, 361), 718);
    // 60, 61 and 90 seconds over: more than a minute is not a zero.
    expect(points(f3l, 420), 600);
    expect(points(f3l, 421), 598);
    expect(points(f3l, 450), 540);
    // The longest time a 9:00 working time allows: 2 * 360 - 539 = 181.
    expect(points(f3l, 539), 362);
  });

  test('F5L counts a time over 6:30 down from the target', () {
    expect(points(f5l, 0), 0);
    expect(points(f5l, 389), 778);
    expect(points(f5l, 390), 780);
    expect(points(f5l, 391), 778);
    // 60, 61 and 70 seconds over.
    expect(points(f5l, 450), 660);
    expect(points(f5l, 451), 658);
    expect(points(f5l, 460), 640);
    // 2 * 390 - 539 = 241.
    expect(points(f5l, 539), 482);
  });

  for (final profile in resProfiles) {
    group(profile.discipline.name.toUpperCase(), () {
      test('a counted time never goes below zero', () {
        final flight = profile.calculate(
          {'time_flown': 250},
          overrides: {'target_time': 100},
          landingBonus: 50,
        );

        expect(flight.outcome, FlightOutcome.scored);
        expect(flight.flightPoints, 0);
        expect(flight.overflightSeconds, 150);
        // The landing bonus still counts.
        expect(flight.rawScore, 50);
      });

      test('a flight more than a minute over the target still scores', () {
        final target = profile.defaultOptions['target_time']! as int;
        final flight = profile.calculate({
          'time_flown': target + 61,
        }, landingBonus: 90);

        expect(flight.outcome, FlightOutcome.scored);
        expect(flight.zeroReasons, isEmpty);
        expect(flight.overflightSeconds, 61);
        expect(flight.rawScore, 2 * (target - 61) + 90);
      });

      test('a late landing keeps the flight points and loses the bonus', () {
        final flight = profile.calculate({
          'time_flown': 300,
          'late_landing': true,
        }, landingBonus: 100);

        expect(flight.outcome, FlightOutcome.scored);
        expect(flight.lateLanding, isTrue);
        expect(flight.flightPoints, 600);
        expect(flight.landingBonus, 0);
        expect(flight.latePenalty, 0);
        expect(flight.rawScore, 600);
      });

      test('each zero condition is a forced zero with its reason', () {
        for (final condition in profile.zeroConditions) {
          final flight = profile.calculate({
            'time_flown': 300,
            condition.code: true,
          }, landingBonus: 100);

          expect(flight.outcome, FlightOutcome.zero, reason: condition.code);
          expect(flight.zeroReasons, [condition]);
          expect(flight.flightPoints, 0);
          expect(flight.landingBonus, 0);
          expect(flight.rawScore, 0);
          expect(flight.nonDroppable, isFalse);
        }
      });

      test('a zero condition needs no time', () {
        for (final condition in profile.zeroConditions) {
          expect(profile.calculate({condition.code: true}).zeroReasons, [
            condition,
          ]);
        }
      });

      test('a blank score is an ordinary zero with no reason', () {
        for (final components in [
          const <String, Object?>{},
          const <String, Object?>{'late_landing': true},
        ]) {
          final flight = profile.calculate(components, landingBonus: 50);

          expect(flight.outcome, FlightOutcome.zero);
          expect(flight.zeroReasons, isEmpty);
          expect(flight.lateLanding, isFalse);
          expect(flight.rawScore, 0);
        }
      });

      test('a zero time with a landing scores the landing', () {
        final flight = profile.calculate({'time_flown': 0}, landingBonus: 50);

        expect(flight.outcome, FlightOutcome.scored);
        expect(flight.rawScore, 50);
      });

      test('the flight penalty is taken off, never below zero', () {
        ResFlightResult penalized(int penalty) => profile.calculate({
          'time_flown': 100,
          'flight_penalty': penalty,
        }, landingBonus: 50);

        expect(penalized(30).rawScore, 220);
        expect(penalized(250).rawScore, 0);
        expect(penalized(300).rawScore, 0);
      });

      test('has no height or late penalty', () {
        final flight = profile.calculate({'time_flown': 100});

        expect(flight.heightPenalty, 0);
        expect(flight.latePenalty, 0);
      });

      test('fractional seconds score when the contest allows them', () {
        final flight = profile.calculate(
          {'time_flown': 100.5},
          overrides: {'fractional_seconds': 1},
        );

        expect(flight.flightPoints, 201);
      });
    });
  }
}
```

#### Create `packages/soar_score_core/test/scoring/res/res_validation_test.dart`

```dart
import 'package:soar_score_core/soar_score_core.dart';
import 'package:test/test.dart';

import 'support.dart';

void main() {
  test('F3L has the official defaults', () {
    expect(f3l.discipline, DisciplineType.f3l);
    expect(f3l.rulesVersion, 1);
    expect(f3l.calculationVersion, 'f3l-1');
    expect(f3l.defaultOptions, {
      'target_time': 360,
      'working_time': 540,
      'points_per_second': 2.0,
      'fractional_seconds': 0,
      'group_score_mode': 'Normalized',
      'rounding_mode': 'Round',
      'decimal_places': 0,
    });
  });

  test('F5L has the official defaults', () {
    expect(f5l.discipline, DisciplineType.f5l);
    expect(f5l.rulesVersion, 1);
    expect(f5l.calculationVersion, 'f5l-1');
    expect(f5l.defaultOptions, {
      'target_time': 390,
      'working_time': 540,
      'points_per_second': 2.0,
      'fractional_seconds': 0,
      'group_score_mode': 'Normalized',
      'rounding_mode': 'Round',
      'decimal_places': 0,
    });
  });

  test('the standard registry resolves both', () {
    final registry = ScoringProfileRegistry.standard();

    expect(registry.resolve(DisciplineType.f3l, 1), isA<F3lProfile>());
    expect(registry.resolve(DisciplineType.f5l, 1), isA<F5lProfile>());
  });

  test('only F5L has the launch limiter', () {
    expect(
      [for (final field in f3l.fields) field.id],
      [
        'time_flown',
        'landing',
        'late_landing',
        'out_of_bounds',
        'overflight_gt_30s',
        'flight_penalty',
        'cumulative_penalty',
        'raw_score',
      ],
    );
    expect(
      [for (final field in f5l.fields) field.id],
      [
        'time_flown',
        'landing',
        'late_landing',
        'out_of_bounds',
        'overflight_gt_30s',
        'limiter_invalid',
        'flight_penalty',
        'cumulative_penalty',
        'raw_score',
      ],
    );
    expect(issueCodes(() => f3l.calculate({'limiter_invalid': true})), [
      'unknown_field',
    ]);
  });

  for (final profile in resProfiles) {
    group(profile.discipline.name.toUpperCase(), () {
      List<String> codes(
        Map<String, Object?> components, {
        Map<String, Object?>? overrides,
      }) =>
          issueCodes(() => profile.calculate(components, overrides: overrides));

      test('a time at or above the working time is refused', () {
        expect(codes({'time_flown': 539}), isEmpty);
        expect(codes({'time_flown': 540}), ['out_of_range']);
        expect(codes({'time_flown': 600}), ['out_of_range']);
        // The contest's own working time counts, not the default.
        expect(
          codes({'time_flown': 540}, overrides: {'working_time': 600}),
          isEmpty,
        );
        expect(codes({'time_flown': 480}, overrides: {'working_time': 480}), [
          'out_of_range',
        ]);
      });

      test('a negative or too precise time is refused', () {
        expect(codes({'time_flown': -1}), ['out_of_range']);
        expect(codes({'time_flown': 100.5}), ['too_precise']);
      });

      test('a target above the working time is refused', () {
        List<String> options(int target, int working) => issueCodes(
          () =>
              profile.options({'target_time': target, 'working_time': working}),
        );

        expect(options(539, 540), isEmpty);
        expect(options(540, 540), isEmpty);
        expect(options(541, 540), ['invalid_option']);
      });

      test('bad option values are refused', () {
        for (final overrides in <Map<String, Object?>>[
          {'target_time': 0},
          {'working_time': 3600},
          {'points_per_second': 0},
          {'fractional_seconds': 4},
          {'group_score_mode': 'Other'},
          {'rounding_mode': 'Other'},
          {'decimal_places': 4},
        ]) {
          expect(issueCodes(() => profile.options(overrides)), [
            'invalid_option',
          ], reason: '$overrides');
        }
        // The dropped round belongs to the contest, not to the engine.
        expect(
          issueCodes(
            () => profile.options({
              'drop_after_rounds': [5],
            }),
          ),
          ['unknown_option'],
        );
      });

      test('two zero conditions are refused', () {
        final conditions = profile.zeroConditions;
        for (final a in conditions) {
          for (final b in conditions) {
            if (a == b) continue;
            expect(codes({a.code: true, b.code: true}), [
              'exclusive_status',
            ], reason: '${a.code} and ${b.code}');
          }
        }
      });

      test('a late landing with a zero condition is refused', () {
        for (final condition in profile.zeroConditions) {
          expect(codes({'late_landing': true, condition.code: true}), [
            'exclusive_status',
          ], reason: condition.code);
        }
      });

      test('a flag that is false combines with anything', () {
        expect(
          codes({
            'time_flown': 300,
            'late_landing': true,
            for (final condition in profile.zeroConditions)
              condition.code: false,
          }),
          isEmpty,
        );
      });

      test('fields of other disciplines are unknown', () {
        for (final id in [
          'launch_height',
          'motor_restart',
          'overflight_gt_one_min',
        ]) {
          expect(codes({id: null}), ['unknown_field'], reason: id);
        }
      });

      test('the raw score cannot be submitted', () {
        expect(codes({'raw_score': 100}), ['derived_field']);
      });

      test('a negative penalty or landing bonus is refused', () {
        expect(codes({'flight_penalty': -1}), ['out_of_range']);
        expect(codes({'cumulative_penalty': -1}), ['out_of_range']);
        expect(
          () => profile.calculate({'time_flown': 1}, landingBonus: -1),
          throwsArgumentError,
        );
      });

      test('the entry form offers no motor restart', () {
        expect(profile.entryFormHints(const {}).motorRestartAllowed, isFalse);
        expect(profile.entryFormHints(const {}).timeDecimals, 0);
        expect(
          profile.entryFormHints(const {'fractional_seconds': 2}).timeDecimals,
          2,
        );
      });
    });
  }
}
```

#### Create `packages/soar_score_core/test/scoring/recalculation/recalculate_res_contest_test.dart`

```dart
import 'package:soar_score_core/soar_score_core.dart';
import 'package:test/test.dart';

import '../res/support.dart';

/// F3L and F5L through the shared recalculation: the worked examples of
/// `plan/business-requirements/disciplines/f3l.md` and `f5l.md`, groups of
/// zeros, and the dropped round.

FlightEntry entry(
  String id,
  Map<String, Object?> components, {
  double bonus = 0,
}) => FlightEntry(pilotId: id, components: components, landingBonus: bonus);

/// Runs [rounds], each one group, with the profile's default options.
Recalculation run(
  ResProfile profile,
  List<List<FlightEntry>> rounds, {
  Map<String, Object?> options = const {},
  List<int> dropAfterRounds = const [],
}) => recalculateContest(
  ContestInput(
    pilotIds: {
      for (final round in rounds)
        for (final flight in round) flight.pilotId,
    }.toList(),
    rounds: [
      for (final (index, flights) in rounds.indexed)
        RoundInput(round: index + 1, groups: [flights]),
    ],
  ),
  profile: profile,
  options: options,
  completedRounds: rounds.length,
  dropAfterRounds: dropAfterRounds,
);

Map<String, double> rawScores(Recalculation result) => {
  for (final f in result.flights) f.pilotId: f.flight.rawScore,
};

Map<String, double> groupScores(Recalculation result) => {
  for (final f in result.flights) f.pilotId: f.group.groupScore,
};

void main() {
  test('the F3L worked examples', () {
    final result = run(f3l, [
      [
        entry('A', {'time_flown': 355}, bonus: landing('1m')),
        entry('B', {'time_flown': 364}, bonus: landing('0.2m')),
        entry('C', {'time_flown': 360}, bonus: landing('4m')),
        entry('D', {'time_flown': 300, 'late_landing': true}),
        entry('E', {'time_flown': 450}, bonus: landing('3m')),
        entry('F', {'out_of_bounds': true}),
      ],
    ]);

    expect(result.calculationVersion, 'f3l-1');
    expect(rawScores(result), {
      'A': 806,
      'B': 812,
      'C': 805,
      'D': 600,
      'E': 630,
      'F': 0,
    });
    expect(groupScores(result), {
      'A': 993,
      'B': 1000,
      'C': 991,
      'D': 739,
      'E': 776,
      'F': 0,
    });
  });

  test('the F5L worked examples', () {
    final result = run(f5l, [
      [
        entry('A', {'time_flown': 390}, bonus: landing('0.4m')),
        entry('B', {'time_flown': 397}, bonus: landing('2m')),
        entry('C', {'time_flown': 372}, bonus: landing('0.2m')),
        entry('D', {'time_flown': 385, 'limiter_invalid': true}),
      ],
    ]);

    expect(result.calculationVersion, 'f5l-1');
    expect(rawScores(result), {'A': 879, 'B': 857, 'C': 844, 'D': 0});
    expect(groupScores(result), {'A': 1000, 'B': 975, 'C': 960, 'D': 0});
  });

  for (final profile in resProfiles) {
    final name = profile.discipline.name.toUpperCase();

    test('$name: a group of zeros scores zero in every mode', () {
      for (final mode in GroupScoreMode.values) {
        final result = run(
          profile,
          [
            [
              entry('a', {'out_of_bounds': true}),
              entry('b', {'overflight_gt_30s': true}),
              entry('c', const {}),
              entry('d', {'time_flown': 10, 'flight_penalty': 20}),
            ],
          ],
          options: {'group_score_mode': mode.json},
        );

        expect(groupScores(result), {
          'a': 0,
          'b': 0,
          'c': 0,
          'd': 0,
        }, reason: mode.json);
      }
    });

    test('$name: a time at the working time fails the recalculation', () {
      expect(
        () => run(profile, [
          [
            entry('a', {'time_flown': 540}),
          ],
        ]),
        throwsA(isA<ScoringValidationError>()),
      );
    });

    // F3L drops after round 5 and F5L after round 6.
    final shipped = SystemDisciplineProfiles.all.singleWhere(
      (p) => p.profile.type == profile.discipline,
    );
    final drops = [
      for (final round
          in shipped.profile.defaultOptions!['drop_after_rounds']! as List)
        round as int,
    ];
    final dropRound = profile == f3l ? 5 : 6;
    final target = profile.defaultOptions['target_time']! as int;

    /// Pilot `a` always flies the target. Pilot `b` scores [first], then
    /// 700, 800, 900 and 1000 for every later round.
    Recalculation season(int rounds, Map<String, Object?> first) =>
        run(profile, [
          for (var round = 1; round <= rounds; round++)
            [
              entry('a', {'time_flown': target}),
              entry(
                'b',
                round == 1
                    ? first
                    : {
                        'time_flown': switch (round) {
                          2 => target * 7 ~/ 10,
                          3 => target * 8 ~/ 10,
                          4 => target * 9 ~/ 10,
                          _ => target,
                        },
                      },
              ),
            ],
        ], dropAfterRounds: drops);

    ContestTotal totalOfB(Recalculation result) =>
        result.standings.last.totals.singleWhere((t) => t.pilotId == 'b');

    test('$name: the lowest score drops after round $dropRound', () {
      expect(drops, [dropRound]);
      final half = {'time_flown': target ~/ 2};

      final before = totalOfB(season(dropRound - 1, half));
      expect(before.droppedRounds, isEmpty);
      // 500 + 700 + 800 + 900, and one more 1000 for F5L.
      expect(before.overallScore, profile == f3l ? 2900 : 3900);

      final after = totalOfB(season(dropRound, half));
      expect(after.droppedRounds, [1]);
      // Another 1000, less the 500.
      expect(after.overallScore, profile == f3l ? 3400 : 4400);
    });

    test('$name: every zero condition can be dropped', () {
      for (final condition in profile.zeroConditions) {
        final total = totalOfB(season(dropRound, {condition.code: true}));

        expect(total.droppedRounds, [1], reason: condition.code);
        expect(total.overallScore, profile == f3l ? 3400 : 4400);
      }
    });
  }
}
```

Now add tests for the configuration check to three existing files. Change nothing else in them.

#### Edit `packages/soar_score_core/test/services/discipline_config_validator_test.dart`

Find:

```dart
  group('a required setting with no default', () {
```

Replace with:

```dart
  for (final (shipped, scoring, target) in [
    (SystemDisciplineProfiles.f3l, F3lProfile(), 360),
    (SystemDisciplineProfiles.f5l, F5lProfile(), 390),
  ]) {
    group('${shipped.profile.name}: the maximum flight time', () {
      const tooLong = ['target_time:invalid_option'];

      test('may be the working time and never more', () {
        expect(
          problems({'target_time': 541, 'working_time': 540}, profile: shipped),
          tooLong,
        );
        expect(
          problems({'target_time': 540, 'working_time': 540}, profile: shipped),
          isEmpty,
        );
      });

      test('is checked against the default working time', () {
        expect(problems({'target_time': 541}, profile: shipped), tooLong);
        expect(problems({'target_time': 540}, profile: shipped), isEmpty);
      });

      test('is checked by its default against a shorter working time', () {
        expect(
          problems({'working_time': target - 1}, profile: shipped),
          tooLong,
        );
        expect(problems({'working_time': target}, profile: shipped), isEmpty);
        // An empty setting reads as its default too.
        expect(
          problems({
            'target_time': null,
            'working_time': target - 1,
          }, profile: shipped),
          tooLong,
        );
      });

      test('is only compared when both times are valid', () {
        expect(
          problems({'target_time': 541, 'working_time': 0}, profile: shipped),
          ['working_time:out_of_range'],
        );
      });

      test('is refused with the words of the scoring engine', () {
        const settings = {'target_time': 541, 'working_time': 540};
        List<ScoringIssue> issuesOf(void Function() check) {
          try {
            check();
          } on ScoringValidationError catch (e) {
            return e.issues;
          }
          return const [];
        }

        final refused = issuesOf(
          () => DisciplineConfigValidator.validate(shipped, settings),
        );
        expect(refused, hasLength(1));
        expect(refused, issuesOf(() => scoring.options(settings)));
      });
    });
  }

  test('the other disciplines have no rule between their settings', () {
    expect(problems({'working_time': 1}), isEmpty);
    expect(
      problems({'working_time': 1}, profile: SystemDisciplineProfiles.f3j),
      isEmpty,
    );
    for (final profile in [
      SystemDisciplineProfiles.ales,
      SystemDisciplineProfiles.thermal,
    ]) {
      expect(problems({'target_time': 3599}, profile: profile), isEmpty);
    }
  });

  group('a required setting with no default', () {
```

#### Edit `packages/soar_score_core/test/services/contest_configuration_service_test.dart`

Find:

```dart
    test(
      'rejects a landing table that does not exist or is not usable',
```

Replace with:

```dart
    test('rejects an F3L flight time above the working time', () async {
      final f3lId = SystemDisciplineProfiles.f3lId;
      final refused = throwsA(
        isA<ScoringValidationError>().having(
          (e) => [
            for (final issue in e.issues) '${issue.fieldId}:${issue.code}',
          ],
          'issues',
          ['target_time:invalid_option'],
        ),
      );

      await expectLater(
        save(
          input(
            profileId: f3lId,
            discipline: {'target_time': 541, 'working_time': 540},
          ),
        ),
        refused,
      );
      expect(revisions.stored, isEmpty);

      await save(
        input(
          profileId: f3lId,
          discipline: {'target_time': 500, 'working_time': 540},
        ),
      );
      // Shortening the working time alone breaks the rule as well.
      await expectLater(
        save(
          input(
            base: 1,
            profileId: f3lId,
            discipline: {'target_time': 500, 'working_time': 480},
          ),
          key: 'm2',
        ),
        refused,
      );
      expect(revisions.stored, hasLength(1));

      // A save holds every setting: one that is left out is the default of
      // 360, not the 500 of the revision before.
      final saved = await save(
        input(base: 1, profileId: f3lId, discipline: {'working_time': 480}),
        key: 'm3',
      );
      expect(saved.revision.revisionNumber, 2);
    });

    test(
      'rejects a landing table that does not exist or is not usable',
```

#### Edit `packages/soar_score_api_handlers/test/handlers/configuration_handlers_test.dart`

Find:

```dart
    test('a different discipline after the first revision is 409', () async {
```

Replace with:

```dart
    test('an F5L flight time above the working time is 400', () async {
      final f5l = SystemDisciplineProfiles.f5lId.value;

      // The default maximum flight time is 390 seconds.
      final refused = await save(
        _body(profile: f5l, discipline: {'working_time': 389}),
      );
      expect(refused.statusCode, 400);
      final error = errorOf(await json(refused));
      expect(error['code'], 'invalid_request');
      expect(
        error['message'],
        contains('"target_time" must not be above "working_time".'),
      );
      expect(repository.configurations.stored, isEmpty);

      final equal = await save(
        _body(profile: f5l, discipline: {'working_time': 390}),
      );
      expect(equal.statusCode, 201);
    });

    test('a different discipline after the first revision is 409', () async {
```

The values that matter, worked out from the rules documents:

| Case                         | F3L                                                     | F5L                                           |
| ---------------------------- | ------------------------------------------------------- | --------------------------------------------- |
| At the target                | 360 s = 720                                             | 390 s = 780                                   |
| 1 s over                     | 361 s = 359 s = 718                                     | 391 s = 389 s = 778                           |
| 61 s over                    | 421 s = 299 s = 598                                     | 451 s = 329 s = 658                           |
| Longest allowed time         | 539 s = 181 s = 362                                     | 539 s = 241 s = 482                           |
| At the working time          | 540 s refused, `out_of_range`                           | 540 s refused, `out_of_range`                 |
| Never below zero             | target 100 s, time 250 s = 0                            | the same                                      |
| Worked examples, raw         | 806, 812, 805, 600, 630, 0                              | 879, 857, 844, 0                              |
| Worked examples, group score | 993, 1000, 991, 739, 776, 0                             | 1000, 975, 960, 0                             |
| Before the dropped round     | 4 rounds: 500 + 700 + 800 + 900 = 2900, nothing dropped | 5 rounds: 2900 + 1000 = 3900, nothing dropped |
| At the dropped round         | 5 rounds: 3900 - 500 = 3400, round 1 dropped            | 6 rounds: 4900 - 500 = 4400, round 1 dropped  |

The two times in a configuration. "Default" means that the setting is left out:

| Maximum flight time | Working time | F3L                               | F5L                         |
| ------------------- | ------------ | --------------------------------- | --------------------------- |
| 541                 | 540          | refused                           | refused                     |
| 540                 | 540          | saved                             | saved                       |
| 541                 | default 540  | refused                           | refused                     |
| default             | 359          | refused, the default is 360       | refused, the default is 390 |
| default             | 360          | saved                             | refused                     |
| default             | 389          | saved                             | refused                     |
| default             | 390          | saved                             | saved                       |
| 500, saved with 540 | then 480     | refused, the first revision stays | refused                     |

Refused means one issue, `invalid_option` on `target_time`. An F5J or F3J contest with a working time of 1 s and an ALES or Thermal Duration contest with a target of 3599 s are still saved.

Check. The commands after `dart format` can run at the same time:

```bash
dart format packages apps
(cd packages/soar_score_core && dart analyze --fatal-infos && dart test test/models test/scoring test/services test/sync)
(cd packages/soar_score_api_handlers && dart analyze --fatal-infos && dart test test/handlers/configuration_handlers_test.dart)
(cd packages/soar_score_data && dart analyze --fatal-infos . && dart test test/seeding test/repositories test/services/contest_configuration_service_test.dart)
(cd apps/soar_score_contest && flutter analyze --fatal-infos && flutter test test/server/embedded_server_test.dart test/services)
```

Expected: `No issues found!` and `All tests passed!` each time. In the data package the PostgreSQL groups are reported as skipped.

## Step 8: documents

#### Edit `plan/data-model/examples/disciplines/f3l.md`

Find:

```markdown
**Planned, not shipped.** These rows define the data to add. When the profile is implemented, this document and the shipped profile must match. `F3L` is already an allowed discipline type.
```

Replace with:

```markdown
The app ships these rows. A test compares this document with `system_f3l_profile.dart`, so change both together. The apps cannot create an F3L contest yet ([#1258](https://github.com/mikejr83/rc-soar-score/issues/1258)).
```

Find:

```markdown
in [f3j.md](f3j.md#landingresult), under new ids.
```

Replace with:

```markdown
in [f3j.md](f3j.md#landingresult), under new ids: `019a3c52-8f2a-7b1c-9d4e-6f5a3b2c1b` (standard) or `019a3c52-8f2a-7b1c-9d4e-6f5a3b2c1d` (distance) and a two-digit hexadecimal counter from `01`.
```

#### Edit `plan/data-model/examples/disciplines/f5l.md`

Find:

```markdown
**Planned, not shipped.** These rows define the data to add. When the profile is implemented, this document and the shipped profile must match.
```

Replace with:

```markdown
The app ships these rows. A test compares this document with `system_f5l_profile.dart`, so change both together. The apps cannot create an F5L contest yet ([#1258](https://github.com/mikejr83/rc-soar-score/issues/1258)).
```

#### Edit `plan/business-requirements/disciplines/f3l.md`

Find:

```markdown
**Status: requirements ready, not implemented.**
```

Replace with:

```markdown
**Status: scoring implemented, not selectable in the apps yet.**
```

#### Edit `plan/business-requirements/disciplines/f5l.md`

Find:

```markdown
**Status: requirements ready, not implemented.**
```

Replace with:

```markdown
**Status: scoring implemented, not selectable in the apps yet.**
```

#### Edit `plan/business-requirements/disciplines/README.md`

Find:

```markdown
_F3L and F5L have defined rules but are not implemented yet._
```

Replace with:

```markdown
_The engine scores F3L and F5L. The apps cannot create or score such a contest yet._
```

#### Edit `plan/business-requirements/contest-configuration.md`

Find:

```markdown
and are planned but not implemented. Selecting either one also sets
```

Replace with:

```markdown
and the engine scores them, but the apps cannot select them yet. Selecting either one also sets
```

#### Edit `plan/data-model/contest-options.md`

In the rows `decimal_places` and `drop_after_rounds`.

Find:

```markdown
F3L and F5L 0 (planned), F3K 1 (planned)
```

Replace with:

```markdown
F3L and F5L 0, F3K 1 (planned)
```

Find:

```markdown
Planned profile defaults: F3L `[5]`, F5L `[6]`, F3K `[6]`
```

Replace with:

```markdown
Profile defaults: F3L `[5]`, F5L `[6]`, F3K `[6]` (planned)
```

#### Edit `plan/data-model/entities/discipline_profile.md`

Find:

```markdown
- F3L, F5L and F3K are defined but not implemented; see the planned rows in [f3l.md](../examples/disciplines/f3l.md), [f5l.md](../examples/disciplines/f5l.md) and [f3k.md](../examples/disciplines/f3k.md).
```

Replace with:

```markdown
- F3K is defined but not implemented; see the planned rows in [f3k.md](../examples/disciplines/f3k.md).
```

#### Edit `plan/architecture-requirements/data/disciplines-and-configuration.md`

Find:

```markdown
F3L, F5L and F3K are defined and planned; see [F3L and F5L](../discipline-scoring.md#f3l-and-f5l-planned) and [F3K](../discipline-scoring.md#f3k-planned).
```

Replace with:

```markdown
The scoring of [F3L and F5L](../discipline-scoring.md#f3l-and-f5l-planned) is implemented and their use in the apps is planned. [F3K](../discipline-scoring.md#f3k-planned) is defined and planned.
```

#### Edit `plan/architecture-requirements/discipline-scoring.md`

Keep the heading "F3L and F5L (planned)". Other documents link to it.

Find:

```markdown
F3L, F5L and F3K are defined below and planned.
```

Replace with:

```markdown
The engine also scores F3L and F5L; their use in the apps is planned. F3K is defined below and planned.
```

Find:

```markdown
The target time must not exceed the working time. A submitted
```

Replace with:

```markdown
The target time must not exceed the working time; a configuration that breaks this is refused when it is saved. A submitted
```

#### Edit `docs/shared-discipline-scoring-pipeline-plan.md`

Find:

```markdown
(multi-task F3K/F3L profiles extend it later)
```

Replace with:

```markdown
(a multi-task F3K profile extends it later)
```

Find:

```markdown
out of the multi-task contract F3K/F3L will use
```

Replace with:

```markdown
out of the multi-task contract F3K will use
```

#### Edit `packages/soar_score_core/lib/scoring/README.md`

Find:

```markdown
- `f3j/` holds the official F3J profile: field definitions, option parsing, zero
  reasons and the flight calculation with the fixed late landing penalty.
```

Replace with:

```markdown
- `f3j/` holds the official F3J profile: field definitions, option parsing, zero
  reasons and the flight calculation with the fixed late landing penalty.
- `res/` holds the scoring F3L and F5L share (`ResProfile`): a target time
  inside a longer working time. `F3lProfile` and `F5lProfile` supply the
  defaults, versions and zero conditions.
```

Format and check. Run the document test again, because it reads the two example documents:

```bash
npx prettier --write plan/data-model/examples/disciplines/f3l.md plan/data-model/examples/disciplines/f5l.md plan/business-requirements/disciplines/f3l.md plan/business-requirements/disciplines/f5l.md plan/business-requirements/disciplines/README.md plan/business-requirements/contest-configuration.md plan/data-model/contest-options.md plan/data-model/entities/discipline_profile.md plan/architecture-requirements/data/disciplines-and-configuration.md plan/architecture-requirements/discipline-scoring.md docs/shared-discipline-scoring-pipeline-plan.md packages/soar_score_core/lib/scoring/README.md
npx prettier --check "**/*.md"
(cd packages/soar_score_core && dart test test/models/discipline)
```

Expected: `All matched files use Prettier code style!` and `All tests passed!`.

## Step 9: final checks

```bash
dart format packages apps
melos analyze --fatal-infos
melos test --scope="soar_score_core" --scope="soar_score_api" --scope="soar_score_api_handlers" --scope="soar_score_sync" -c 2
melos test --scope="soar_score_data" --scope="soar_score_server" -c 2
melos test --scope="soar_score_contest"
```

If `melos` is not on the PATH, use `dart run melos` in its place. Expected: no analysis issues and no failed test. If a test fails, run the same test on `feature/f3l-f5l` in a clean checkout before you decide that it was already failing, and report it.

PostgreSQL, if Docker is running (`scripts/test-postgres.ps1` in PowerShell):

```bash
./scripts/test-postgres.sh -- test/seeding test/repositories
```

Expected: `postgres tests PASSED`. If the script says that Docker is missing or not running, do not install or start anything; write "PostgreSQL not run locally" in the pull request. CI runs these tests on PostgreSQL.

Restore the files listed in [Before you start](#before-you-start), then:

```bash
git status --short
```

Expected: these files and no others.

```text
apps/soar_score_contest/lib/services/scoring/score_entry_settings.dart
apps/soar_score_contest/test/server/embedded_server_test.dart
docs/shared-discipline-scoring-pipeline-plan.md
packages/soar_score_api_handlers/test/handlers/configuration_handlers_test.dart
packages/soar_score_core/lib/models/discipline/system/system_f3l_profile.dart
packages/soar_score_core/lib/models/discipline/system/system_f5l_profile.dart
packages/soar_score_core/lib/models/discipline/system_discipline_profiles.dart
packages/soar_score_core/lib/models/landing/system_landing_tables.dart
packages/soar_score_core/lib/models/sync/system_seed.dart
packages/soar_score_core/lib/scoring/README.md
packages/soar_score_core/lib/scoring/profile/duration_scoring_profile.dart
packages/soar_score_core/lib/scoring/profile/scoring_profile.dart
packages/soar_score_core/lib/scoring/profile/scoring_profile_registry.dart
packages/soar_score_core/lib/scoring/recalculation/calculation_version.dart
packages/soar_score_core/lib/scoring/res/ (7 files)
packages/soar_score_core/lib/scoring/scoring.dart
packages/soar_score_core/lib/services/discipline_config_validator.dart
packages/soar_score_core/test/models/discipline/system_discipline_profiles_test.dart
packages/soar_score_core/test/models/discipline/system_profiles_engine_test.dart
packages/soar_score_core/test/models/landing/landing_table_with_results_test.dart
packages/soar_score_core/test/scoring/recalculation/recalculate_res_contest_test.dart
packages/soar_score_core/test/scoring/res/ (3 files)
packages/soar_score_core/test/services/contest_configuration_service_test.dart
packages/soar_score_core/test/services/discipline_config_validator_test.dart
packages/soar_score_core/test/sync/sync_payload_contract.txt
packages/soar_score_data/test/repositories/discipline_profile_repository_test.dart
packages/soar_score_data/test/repositories/landing_table_repository_test.dart
packages/soar_score_data/test/seeding/system_data_seeder_statements_test.dart
packages/soar_score_data/test/seeding/system_data_seeder_test.dart
plan/architecture-requirements/data/disciplines-and-configuration.md
plan/architecture-requirements/discipline-scoring.md
plan/business-requirements/contest-configuration.md
plan/business-requirements/disciplines/README.md
plan/business-requirements/disciplines/f3l.md
plan/business-requirements/disciplines/f5l.md
plan/data-model/contest-options.md
plan/data-model/entities/discipline_profile.md
plan/data-model/examples/disciplines/f3l.md
plan/data-model/examples/disciplines/f5l.md
```

Results of the other disciplines cannot change: no file in `lib/scoring/ales`, `f3j`, `f5j`, `thermal`, `duration`, `group`, `totals` or `standings` is in this list, and their tests and the GliderScore parity test pass without edits.

Do not commit anything under `graphify-out/`. `AGENTS.md` says generated graph data is not committed. Restore it if a hook changed it.

## Step 10: commit and pull request

Make four commits. End each message with the attribution lines your own session gives you.

1. `feat(core): add the F3L and F5L scoring profiles`: `lib/scoring/` without its `README.md`, and `test/scoring/`.
2. `feat(core): ship the F3L and F5L system data`: `lib/models/`, `test/models/`, the fingerprint, `packages/soar_score_data/` and `apps/`.
3. `feat(core): refuse a flight time above the working time`: `discipline_config_validator.dart`, `test/services/` and `packages/soar_score_api_handlers/`.
4. `docs: record the F3L and F5L scoring profiles`: every `.md` file.

Open the pull request against `feature/f3l-f5l`, not `master`:

- **Title:** `feat(core): add F3L and F5L scoring profiles and system data`
- **Body:** what changed (shared `ResProfile`, two profiles, two landing tables, seed sequence 5); that a configuration with a maximum flight time above the working time is now refused with 400, and that synchronized and imported `.rcsoar` contests are not checked again; that the apps cannot select the classes yet; that the statement budget rose from 50 to 64 and why; "Implements #1260, part of #1258"; whether PostgreSQL ran locally; the checks you ran.

CI runs on pull requests to `feature/**`. Wait for it and report the result.

## Stop and report

Stop, change nothing more and report when:

- a check in "Before you start" differs, or a text to find is not in its file;
- a new test of step 7 fails. The code and the tests were run together before this plan was written, so a failure means that a copy or an edit went wrong. Compare first; never change an expected number;
- `system_discipline_profiles_test.dart` says that a profile does not match its document;
- the statement count is above 64;
- a test of ALES, Thermal Duration, F3J or F5J fails, or one of them refuses a setting that it accepted before.

## Mistakes to avoid

- Adding `drop_after_rounds` to `defaultOptions` of a scoring class. Every calculation then fails with `unknown_option`.
- Using `overflight_gt_one_min` for the new flag. The new key is `overflight_gt_30s`, and it means late landing time, not time over the target.
- Setting `overflight_gt_30s` or a zero from the flight time. A long flight is never a zero by itself.
- Giving the late landing the 30 point penalty of F3J.
- Editing the F3J tables or their dates. A shipped table never changes.
- Renaming "Maximum Flight Time" to "Target Time". The key is `target_time`; the name is what the rules call it.
- Comparing the two times in `ContestConfigurationService`, in a handler or by discipline name. `DisciplineConfigValidator` asks the scoring profile, and the GliderScore import uses that check too.
- Refusing a maximum flight time that is equal to the working time.
- Putting `f3l` and `f5l` in the middle of a list in `SystemDisciplineProfiles.all` or `SystemLandingTables.all`. They go last.

## Acceptance criteria

| Criterion                                                                  | Where                                                                                                                  |
| -------------------------------------------------------------------------- | ---------------------------------------------------------------------------------------------------------------------- |
| Every worked example in both rules documents passes as a test              | `recalculate_res_contest_test.dart`: "the F3L worked examples", "the F5L worked examples"                              |
| A flight more than one minute over the target still scores                 | `res_scoring_test.dart`: "a flight more than a minute over the target still scores"                                    |
| Each zero condition, late landing, a group of zeros                        | `res_scoring_test.dart`, and "a group of zeros scores zero in every mode"                                              |
| Dropped round: 4 and 5 rounds for F3L, 5 and 6 for F5L                     | `recalculate_res_contest_test.dart`: "the lowest score drops after round 5" and "... 6"                                |
| A time of the working time or more, and a target above it, are refused     | `res_validation_test.dart`                                                                                             |
| A configuration with a target above the working time is refused when saved | `discipline_config_validator_test.dart`, `contest_configuration_service_test.dart`, `configuration_handlers_test.dart` |
| An existing installation receives the new profiles and tables              | `system_data_seeder_test.dart`: "an installation from before F3L and F5L gains them"                                   |
| Results of the existing disciplines do not change                          | Their tests and `gliderscore_parity_test.dart` pass without edits                                                      |
| No comment calls F3L a multi-task discipline                               | Steps 2 and 8                                                                                                          |

## Contract for the later tickets

Later tickets can rely on these names. Changing one after a release needs a new profile version.

| What                       | Value                                                                                                                                                                                                                          |
| -------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| Discipline types           | `DisciplineType.f3l` = `F3L`, `DisciplineType.f5l` = `F5L`                                                                                                                                                                     |
| Scoring classes            | `ResProfile` (abstract), `F3lProfile`, `F5lProfile`, `ResOptions`, `ResFlightResult`, `ResZeroReason`                                                                                                                          |
| Zero conditions of a class | `ResProfile.zeroConditions`, in display order; `ResZeroReason.code` is the field key and the reason code                                                                                                                       |
| Versions                   | rules version 1; `f3lCalculationVersion` = `f3l-1`, `f5lCalculationVersion` = `f5l-1`                                                                                                                                          |
| Option keys                | `target_time` ("Maximum Flight Time"), `working_time`, `points_per_second`, `fractional_seconds`, `landing_table`                                                                                                              |
| Defaults                   | F3L 360, F5L 390; both 540, 2.0, 0; `Normalized`, `Round`, 0 decimals                                                                                                                                                          |
| Dropped round              | `profile.defaultOptions['drop_after_rounds']` of the system profile: F3L `[5]`, F5L `[6]`                                                                                                                                      |
| Score field keys, in order | `time_flown`, `landing`, `late_landing`, `out_of_bounds`, `overflight_gt_30s`, `limiter_invalid` (F5L only), `flight_penalty`, `cumulative_penalty`                                                                            |
| Issue codes                | `exclusive_status` for two zero conditions, or a late landing with one; `out_of_range` with field `time` for a time of the working time or more; `invalid_option` with field `target_time` for a target above the working time |
| System profiles            | `SystemDisciplineProfiles.f3l`, `.f5l`, `.f3lId`, `.f5lId`                                                                                                                                                                     |
| Landing tables             | `SystemLandingTables.resStandard` (default, points) and `.resDistance` (meters), with `resStandardId` and `resDistanceId`                                                                                                      |
| Seed sequence              | `SystemSeed.sequence` = 5                                                                                                                                                                                                      |

| Configuration check | `ScoringProfile.validateOptionCombination(options)`, empty by default; `ResOptions.timeIssues`. A save with a target above the working time gives 400 `invalid_request` with the text `"target_time" must not be above "working_time".` |

Two things the later tickets must handle:

- **#1261:** the server refuses a maximum flight time above the working time, with a text that names the setting keys. The configuration page has to refuse it first, with its own text next to the field.
- **#1262:** late landing together with a zero condition is refused. F3J accepts and ignores that combination, so a form copied from F3J must clear the late landing when a zero condition is chosen.

## Difficulty and model

**Low to medium.** Many files, but no open decision: new classes, copied rows and changed lists.

- **Recommended: Haiku, low reasoning.** The scripts write the long files, and the tests compare the result with the rules documents.
- **Weakest point:** steps 3 and 6 have many exact replacements in a row. If Haiku loses its place there, repeat the step with Sonnet and low reasoning.
- A failing number in step 7 is for Opus with high reasoning, or for a person. It must not be "fixed".

### What was tried before this plan was written

All edits and new files were applied to a copy of `feature/f3l-f5l` at `ce0a5e72`, with #1259 merged, and to an earlier copy.

- **Analyzed and passed on SQLite:** every Dart snippet; the core, API handler and data package tests that step 7 names; the contest app's `test/server/embedded_server_test.dart` and its configuration, new-contest and scoring service tests; the import tests of the data package; the server's configuration synchronization tests.
- **Passed in the earlier copy, before the configuration check was added:** all tests of the API, API handlers and sync packages, the server's `test/api_slice`, and the rest of the contest app's `test/services`.
- **Not run:** anything on PostgreSQL, the complete `melos test` of step 9, and the end-to-end tests. No page changes, so the end-to-end tests are not part of this ticket.
