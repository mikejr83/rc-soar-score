# Plan: #1268 Import F3L and F5L contests from GliderScore

Ticket: [#1268](https://github.com/mikejr83/rc-soar-score/issues/1268), part of [#1258](https://github.com/mikejr83/rc-soar-score/issues/1258). Design: [ADR 0006](../../../docs/adr/0006-gliderscore-import-persistence.md), amendment 2, and [ADR 0008](../../../docs/adr/0008-res-scoring-profiles.md). GliderScore's behaviour: [findings.md](../../research/f3l-f5l/findings.md), "How GliderScore scores them".

## Goal

- The GliderScore import accepts `F3L` and `F5L` competitions and restores them whole: settings, draw, scores and state.
- The list of competitions says that the 9:00 working time is assumed, and says when the dropped rounds differ from the FAI rule.
- The import of F5J competitions does not change.

|                 |                                                                                   |
| --------------- | --------------------------------------------------------------------------------- |
| Branch          | `feat/f3l-f5l-1268-gliderscore-import`                                            |
| Branch from     | `feature/f3l-f5l`                                                                 |
| Pull request to | `feature/f3l-f5l`                                                                 |
| Depends on      | #1260, merged into `feature/f3l-f5l`                                              |
| Best after      | #1261 and #1262, so that an imported contest can be opened and checked in the app |

### This plan does not close the ticket

The acceptance criterion needs one anonymised, scored GliderScore contest of each class. **None exists yet.** This plan builds and tests everything that can be built without one, with a fixture made by hand from the FAI rules. That fixture shows that the import follows the rules documents. It cannot show that Soar Score agrees with GliderScore. The ticket stays open after this pull request; [When a real file arrives](#when-a-real-file-arrives) has the rest.

### About #575

The ticket says "follow the approach of #575" and lists it as a dependency. #575 (import of the other classes) is open and not started. Its approach is already in the code, though: a `ClassMapper` and a `ClassScoreMapper` for each class, and a comparison with GliderScore's raw scores that undoes the import when a score differs. F5J uses it. This plan adds two classes the same way and does not wait for #575.

### Out of scope

- F3J, Thermal Duration and ALES (#575). They stay skipped.
- `README.md`, `PRODUCT.md` and the public site. They must not say that F3L or F5L is supported before the release (#1267).
- `scripts/scrub_gliderscore_pilots.dart`. It changes when a real file arrives.
- A way to change the assumed working time in the import wizard.

## Decisions already made

| Subject                    | Decision                                                                                                                                                          |
| -------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Working time               | Always 540 s, always reported                                                                                                                                     |
| Target time above 540 s    | The competition is blocked with "settings are not valid". The engine refuses such a contest, and the import does not guess a longer working time                  |
| Dropped rounds             | GliderScore's setting is kept. A note appears when it is not `[5]` (F3L) or `[6]` (F5L). GliderScore's default for F3L is no drop, so most F3L files get the note |
| Landing                    | The table is chosen by its values: points, metres, or the points awarded. If none fits, the competition's own table is rebuilt                                    |
| `Penalty`                  | Comes off the pilot's total (`cumulative_penalty`). GliderScore does not take it off the raw score in classes other than F5J                                      |
| Late landing, zero reasons | Not recoverable. GliderScore has no flag for them, so the values are imported without a reason                                                                    |
| `FlightScoreDeduction`     | Expected to be 0. Another value refuses the competition                                                                                                           |
| Tolerance                  | Raw scores must be equal (the existing check). Group scores in the tests: half of the last decimal GliderScore stores, 0.51 for 0 decimals and 0.051 for 1        |

## How to work through this plan

1. Do the steps in order. Each step has everything it needs.
2. All paths are relative to the repository root. Run a command from the repository root unless the step names another directory. Commands are for Bash (Git Bash on Windows).
3. Do not type the code. The script of step 1 writes the **Create** and **Replace** blocks and does the **Edit** blocks of one step at a time.
4. Never change an expected number in a test.

## Before you start

```bash
git status --short
git fetch origin
git switch -c feat/f3l-f5l-1268-gliderscore-import feature/f3l-f5l
git grep -n "'F3L': ContestImportReason.classOutOfScope" -- packages/soar_score_core/lib
git grep -n "static final resDistance\b\|static final resStandard\b\|resDistanceId =\|resStandardId =" -- packages/soar_score_core/lib/models/landing/system_landing_tables.dart
git grep -c "class F[35]lProfile" -- packages/soar_score_core/lib/scoring/res
git ls-files packages/soar_score_core/lib/services/glider_score_res_mapping.dart
```

Expected, in order: nothing; no error from the next two; one line; four lines; two lines that end with `:1`; nothing.

**Stop and report** if any of these differs. If the third or fourth check finds nothing, #1260 is not merged yet or your `feature/f3l-f5l` is old.

```bash
flutter pub get
git status --short
```

`flutter pub get`, `dart run` and `dart test` can change files that do not belong to this ticket. Whenever one of these shows up in `git status`, restore it:

```bash
git checkout -- pubspec.lock apps/soar_score_contest/windows/flutter apps/soar_score_self_score/lib/l10n
```

## Step 1: the script

Create the file `.dart_tool/apply_plan.dart` with this content. Git ignores the folder, so the script is never committed.

```dart
import 'dart:io';

/// Does the Create, Replace and Edit blocks of one step of a plan.
/// Checks every block first and writes nothing when one does not fit.
void main(List<String> args) {
  final lines = File(args[0]).readAsLinesSync();
  final step = '## Step ${args[1]}:';
  final files = <String, String>{};
  final crlf = <String>{};
  final log = <String>[];
  var problems = 0;
  var i = lines.indexWhere((l) => l.startsWith(step));
  if (i < 0) throw StateError('no $step');

  // The fenced block at or after line [i]; moves [i] behind it.
  String block() {
    while (!lines[i].startsWith('`' * 3)) {
      i++;
    }
    final fence = RegExp('^`+').stringMatch(lines[i])!;
    final end = lines.indexOf(fence, i + 1);
    final text = lines.sublist(i + 1, end).join('\n');
    i = end + 1;
    return text;
  }

  String? path;
  i++;
  while (i < lines.length && !lines[i].startsWith('## ')) {
    final head = RegExp(r'^#### (Create|Replace|Edit) `(.+)`$')
        .firstMatch(lines[i]);
    if (head != null) {
      path = head[2]!;
      i++;
      if (head[1] != 'Edit') {
        files[path] = '${block()}\n';
        log.add('wrote $path');
      } else {
        final text = File(path).readAsStringSync();
        if (text.contains('\r\n')) crlf.add(path);
        files[path] = text.replaceAll('\r\n', '\n');
      }
    } else if (lines[i] == 'Find:') {
      final find = block();
      while (lines[i] != 'Replace with:') {
        i++;
      }
      final replace = block();
      final count = find.allMatches(files[path]!).length;
      if (count != 1) {
        stdout.writeln('PROBLEM $path: found $count times:\n$find\n');
        problems++;
      } else {
        files[path!] = files[path]!.replaceFirst(find, replace);
        log.add('edited $path');
      }
    } else if (lines[i].startsWith('`' * 3)) {
      block();
    } else {
      i++;
    }
  }
  if (problems > 0) {
    stdout.writeln('$problems problems, nothing written');
    exit(1);
  }
  files.forEach((path, text) {
    File(path)
      ..parent.createSync(recursive: true)
      ..writeAsStringSync(
        crlf.contains(path) ? text.replaceAll('\n', '\r\n') : text,
      );
  });
  log.forEach(stdout.writeln);
  stdout.writeln('${log.length} changes');
}
```

Every later step runs it once with its own number. Running it a second time for the same step reports problems and writes nothing, because the text to find is gone. If it reports a problem the **first** time, stop and report.

## Step 2: the core package

What changes:

- `glider_score_landing.dart` is new. It is the choice of the landing table, moved out of the F5J mapper, with values that can have a fraction.
- `glider_score_res_mapping.dart` is new. It has the mappers of both classes.
- `glider_score_score_mapping.dart` is replaced: the F5J mapper now uses the shared landing choice.
- The other files get the two classes, two notes and one refusal code.

```bash
dart run .dart_tool/apply_plan.dart plan/implementation/f3l-f5l/1268-gliderscore-import.md 2
dart format packages/soar_score_core/lib packages/soar_score_core/tool
(cd packages/soar_score_core && dart analyze lib tool)
(cd packages/soar_score_core && dart test test/services)
```

Expected: `26 changes`; `0 changed`; `No issues found!`; exactly **one** failing test, `the reference file: F5J importable, F3J and F5L skipped`. Step 3 updates it. If another test fails, stop and report.

#### Create `packages/soar_score_core/lib/services/glider_score_landing.dart`

```dart
import '../enums/landing_input_unit.dart';
import '../models/imports/restore_plan.dart';
import '../models/landing/landing_table_with_results.dart';

/// One `LndgPoints` row: the value a scorer picks and what it awards.
typedef LandingRow = ({num value, num points});

/// A GliderScore landing value in the one form used as a key: 20.0 is 20, and
/// a distance with a fraction keeps at most three decimals (0.2).
num landingValue(num value) {
  final rounded = double.parse(value.toStringAsFixed(3));
  final whole = rounded.truncate();
  return rounded == whole ? whole : rounded;
}

/// Finds the landing table that stands for the one a competition used.
///
/// The candidates are the [shipped] tables in order (the first is the
/// default), then, when [pointsFallback] names one of them, that table again
/// matched by the points alone, then the competition's own table rebuilt from
/// [tableRows]. The first one that resolves every [observed] value wins;
/// otherwise the one that resolves most.
///
/// The names in [shipped] are the names of the `SystemLandingTables` fields.
LandingSelection selectLandingTable({
  required Map<String, LandingTableWithResults> shipped,
  required int? sourceTableNo,
  required String? sourceTableName,
  required List<LandingRow> tableRows,
  required Set<num> observed,
  String? pointsFallback,
}) {
  if (observed.isEmpty) {
    return LandingSelection(
      match: LandingMatch.none,
      systemTable: shipped.keys.first,
      sourceTableNo: sourceTableNo,
    );
  }
  // What GliderScore awarded for each landing value. A file without the
  // table is read as a table of points: the value is the points.
  final pointsOf = <num, num>{for (final r in tableRows) r.value: r.points};
  num? awarded(num value) => tableRows.isEmpty ? value : pointsOf[value];

  final candidates = <_Candidate>[
    for (final e in shipped.entries) _Candidate.system(e.key, e.value),
    if (pointsFallback != null)
      _Candidate.byPoints(pointsFallback, shipped[pointsFallback]!),
    if (tableRows.isNotEmpty) _Candidate.rebuilt(tableRows),
  ];

  _Candidate? best;
  var bestResolved = -1;
  Map<num, String> bestKeys = const {};
  for (final c in candidates) {
    final keys = <num, String>{};
    for (final value in observed) {
      final points = awarded(value);
      final key = points == null ? null : c.keyFor(value, points);
      if (key != null) {
        keys[value] = key;
      }
    }
    if (keys.length > bestResolved) {
      best = c;
      bestResolved = keys.length;
      bestKeys = keys;
    }
    if (keys.length == observed.length) {
      break;
    }
  }
  final chosen = best!;
  final unresolved = {
    for (final v in observed)
      if (!bestKeys.containsKey(v)) v,
  };
  return LandingSelection(
    match: unresolved.isNotEmpty
        ? LandingMatch.partial
        : chosen.rebuilt
        ? LandingMatch.reconstructed
        : LandingMatch.system,
    systemTable: chosen.rebuilt ? null : chosen.name,
    reconstructedName: chosen.rebuilt
        ? (sourceTableName ?? 'GliderScore landing table $sourceTableNo')
        : null,
    entries: chosen.rebuilt ? chosen.entries : const [],
    entryKeys: bestKeys,
    unresolved: unresolved,
    sourceTableNo: sourceTableNo,
    inputUnit: chosen.inputUnit,
  );
}

/// A landing table the observed values are tried against.
class _Candidate {
  _Candidate._(
    this.name,
    this.rebuilt,
    this.entries,
    this._table, {
    this.inputUnit = LandingInputUnit.points,
    this.pointsOnly = false,
  });

  /// A table the system ships.
  factory _Candidate.system(String name, LandingTableWithResults table) =>
      _Candidate._(name, false, const [], table);

  /// A shipped table of points, whatever the scorer typed in GliderScore: the
  /// points awarded choose the entry.
  factory _Candidate.byPoints(String name, LandingTableWithResults table) =>
      _Candidate._(name, false, const [], table, pointsOnly: true);

  /// The competition's own table, rebuilt from the file: one entry per
  /// landing value.
  factory _Candidate.rebuilt(List<LandingRow> rows) {
    // A table whose values are the points it awards is picked in points;
    // any other is a table of distances, picked in metres.
    final inPoints = rows.every((r) => r.value == r.points);
    final entries = [
      for (final r in rows)
        LandingEntryDraft(
          entryKey: _rebuiltKey(r.value),
          label: inPoints ? '${r.value}' : '${r.value}m',
          points: r.points.round(),
        ),
    ];
    return _Candidate._(
      'rebuilt',
      true,
      entries,
      null,
      inputUnit: inPoints ? LandingInputUnit.points : LandingInputUnit.meters,
    );
  }

  final String name;
  final bool rebuilt;
  final List<LandingEntryDraft> entries;
  final LandingTableWithResults? _table;
  final LandingInputUnit inputUnit;
  final bool pointsOnly;

  static String _rebuiltKey(num value) => 'gs_$value'.replaceAll('.', '_');

  /// The entry that stands for the landing [value] awarding [points].
  ///
  /// A table the scorer picks points from (`LandingInputUnit.points`) fits a
  /// GliderScore table whose values are the points; a table the scorer picks
  /// a distance from (`meters`) fits one whose values are metres. Either way
  /// the entry must award the points GliderScore awarded, and be the only one
  /// that does. The rebuilt table has an entry for every value.
  String? keyFor(num value, num points) {
    final table = _table;
    if (table == null) {
      return _rebuiltKey(value);
    }
    final keys = <String>[
      for (final r in table.results)
        if (r.pointValue == points &&
            (pointsOnly ||
                (table.table.inputUnit == LandingInputUnit.points
                    ? points == value
                    : r.displayValue == '${value}m')))
          r.entryKey,
    ];
    return keys.length == 1 ? keys.single : null;
  }
}
```

#### Create `packages/soar_score_core/lib/services/glider_score_res_mapping.dart`

```dart
import '../models/discipline/system_discipline_profiles.dart';
import '../models/discipline/discipline_profile_with_rules.dart';
import '../models/imports/contest_import_draft.dart';
import '../models/imports/draw_import_draft.dart';
import '../models/imports/restore_plan.dart';
import '../models/landing/system_landing_tables.dart';
import 'glider_score_contest_mapper.dart';
import 'glider_score_landing.dart';
import 'glider_score_score_mapping.dart';

/// F3L and F5L: the `Dur` row (ADR 0006, amendment 3).
///
/// GliderScore scores both classes as a general duration contest. It has a
/// target time and no working time, so the FAI working time is assumed and
/// reported.
abstract class ResClassMapper extends ClassMapper {
  const ResClassMapper();

  /// The FAI working time of both classes, in seconds.
  static const assumedWorkingTime = 540;

  /// The system profile of the class, for its dropped round.
  DisciplineProfileWithRules get profile;

  @override
  String get sourceClass => disciplineType;

  @override
  ClassScoreMapper get scoreMapper => const ResScoreMapper();

  @override
  List<int> get officialDropAfterRounds =>
      (profile.profile.defaultOptions!['drop_after_rounds']! as List)
          .cast<int>();

  @override
  DisciplineMapping mapDiscipline(Map<String, Object?> row) {
    final settings = <String, Object?>{'working_time': assumedWorkingTime};
    final defaulted = <String>[];
    final warnings = <ContestImportWarning>[
      const ContestImportWarning(
        ContestImportWarning.workingTimeAssumed,
        detail: '$assumedWorkingTime',
      ),
    ];

    // A missing value stays at the profile default without a warning; one
    // that cannot be used stays there with a warning.
    void read(String column, String key, Object? Function(num value) convert) {
      final value = GliderScoreContestMapper.number(row[column]);
      if (value == null) {
        defaulted.add(key);
        return;
      }
      final converted = convert(value);
      if (converted == null) {
        warnings.add(
          ContestImportWarning(
            ContestImportWarning.settingOutOfRange,
            detail: '$key=$value',
          ),
        );
        defaulted.add(key);
        return;
      }
      settings[key] = converted;
    }

    int? whole(num value, int min, int max) =>
        value == value.truncate() && value >= min && value <= max
        ? value.toInt()
        : null;

    read('durTargetTime', 'target_time', (v) => whole(v, 1, 3599));
    read(
      'DurPointsPerSecond',
      'points_per_second',
      (v) => v > 0 ? v.toDouble() : null,
    );
    read('durDecimalsForTiming', 'fractional_seconds', (v) => whole(v, 0, 3));

    final landing = GliderScoreContestMapper.number(row['durLndg'])?.toInt();
    final landingTableNo = landing == 0 ? null : landing;
    if (landingTableNo != null) {
      warnings.add(
        ContestImportWarning(
          ContestImportWarning.landingTableNotImported,
          detail: '$landingTableNo',
        ),
      );
    }
    defaulted.add('landing_table');

    final target = settings['target_time'] as int?;
    return DisciplineMapping(
      settings: settings,
      defaulted: defaulted,
      warnings: warnings,
      sourceLandingTableNo: landingTableNo,
      invalid: target != null && target > assumedWorkingTime
          ? 'target_time=$target is above working_time=$assumedWorkingTime'
          : null,
    );
  }
}

/// The GliderScore class `F3L`.
class F3lClassMapper extends ResClassMapper {
  const F3lClassMapper();

  @override
  String get disciplineType => 'F3L';

  @override
  DisciplineProfileWithRules get profile => SystemDisciplineProfiles.f3l;
}

/// The GliderScore class `F5L`.
class F5lClassMapper extends ResClassMapper {
  const F5lClassMapper();

  @override
  String get disciplineType => 'F5L';

  @override
  DisciplineProfileWithRules get profile => SystemDisciplineProfiles.f5l;
}

/// F3L and F5L flights: duration, landing and penalty.
///
/// GliderScore has no late landing, out of bounds or limiter flag for these
/// classes. The director typed a zero there, so the zero is imported and the
/// reason is not known.
class ResScoreMapper extends ClassScoreMapper {
  const ResScoreMapper();

  @override
  LandingSelection selectLanding({
    required int? sourceTableNo,
    required String? sourceTableName,
    required List<LandingRow> tableRows,
    required Set<num> observed,
  }) => selectLandingTable(
    shipped: {
      'resStandard': SystemLandingTables.resStandard,
      'resDistance': SystemLandingTables.resDistance,
    },
    // A director may have typed centimetres or mixed points and metres. The
    // points are the FAI ones then, so the standard table still fits.
    pointsFallback: 'resStandard',
    sourceTableNo: sourceTableNo,
    sourceTableName: sourceTableName,
    tableRows: tableRows,
    observed: observed,
  );

  @override
  FlightValues mapFlight(FlightDraft flight, ScoreMappingContext context) {
    final raw = rawComponentsOf(flight);
    FlightValues refused(String code, String detail) => FlightValues(
      kind: RestoredFlightKind.entered,
      components: const {},
      rawComponents: raw,
      refusal: code,
      refusalDetail: detail,
    );

    final seconds = unpackSeconds(flight.time1Mins);
    if (seconds == null) {
      return refused(FlightRefusal.timeInvalid, '${flight.time1Mins}');
    }
    if (seconds >= context.workingTimeSeconds) {
      return refused(FlightRefusal.timeOverWorkingTime, '${seconds}s');
    }
    final deduction = flight.flightScoreDeduction ?? 0;
    if (deduction != 0) {
      return refused(FlightRefusal.deductionNotSupported, '$deduction');
    }
    final penalty = flight.penalty ?? 0;
    if (penalty < 0 || penalty != penalty.truncate()) {
      return refused(FlightRefusal.penaltyNotWhole, '$penalty');
    }

    final landing = landingValue(flight.landing ?? 0);
    final landingKey = context.landing.entryKeys[landing];
    final allZero = seconds == 0 && landing == 0 && penalty == 0;
    RestoreWarning warning(String code, [String? detail]) => RestoreWarning(
      code,
      round: flight.roundNo,
      group: flight.groupNo,
      sourcePilotNo: flight.sourcePilotNo,
      detail: detail,
    );
    return FlightValues(
      kind: allZero ? RestoredFlightKind.allZero : RestoredFlightKind.entered,
      components: {
        // A flight with no time is a zero in Soar Score, even with a landing.
        // GliderScore counts the landing, so a time of 0 is written for it.
        if (seconds > 0 || landingKey != null) 'time_flown': seconds,
        'landing': ?landingKey,
        // GliderScore takes the penalty of a general duration contest off the
        // total, not off the flight.
        if (penalty > 0) 'cumulative_penalty': penalty.toInt(),
      },
      rawComponents: raw,
      warnings: [
        if (landing != 0 && landingKey == null)
          warning(RestoreWarning.landingUnresolved, '$landing'),
        if (allZero) warning(RestoreWarning.allZeroFlight),
      ],
    );
  }
}
```

#### Replace `packages/soar_score_core/lib/services/glider_score_score_mapping.dart`

```dart
import '../models/imports/draw_import_draft.dart';
import '../models/imports/restore_plan.dart';
import '../models/landing/system_landing_tables.dart';
import 'glider_score_landing.dart';

/// The class-specific part of the score mapping, behind the [ClassMapper]
/// registry. The restore mapper knows nothing about F5J: it asks the score
/// mapper of the competition's class for the landing table and for the
/// values of each scored flight.
abstract class ClassScoreMapper {
  const ClassScoreMapper();

  /// The landing table the competition used and how each landing value
  /// resolves in Soar Score.
  ///
  /// [tableRows] are the `LndgPoints` rows of the competition's table
  /// (`Distance` is the value a scorer picks, `Points` what it awards);
  /// [observed] are the non-zero landing values found in its scored flights.
  /// A value can have a fraction (0.2 m); both use [landingValue]'s form.
  LandingSelection selectLanding({
    required int? sourceTableNo,
    required String? sourceTableName,
    required List<LandingRow> tableRows,
    required Set<num> observed,
  });

  /// One scored flight's values, or the reason it cannot be represented.
  FlightValues mapFlight(FlightDraft flight, ScoreMappingContext context);
}

/// What a flight is mapped against.
class ScoreMappingContext {
  const ScoreMappingContext({
    required this.restartOption,
    required this.workingTimeSeconds,
    required this.landing,
  });

  /// `F5JMotorRestartOption`: 0 not allowed, 1 and 2 allowed (the flag zeroes
  /// the flight); null in files that predate it.
  final int? restartOption;
  final num workingTimeSeconds;
  final LandingSelection landing;
}

/// The mapped values of one scored flight.
class FlightValues {
  const FlightValues({
    required this.kind,
    required this.components,
    required this.rawComponents,
    this.warnings = const [],
    this.refusal,
    this.refusalDetail,
  });

  final RestoredFlightKind kind;
  final Map<String, Object?> components;
  final Map<String, Object?> rawComponents;
  final List<RestoreWarning> warnings;

  /// A [FlightRefusal] code when the flight cannot be represented.
  final String? refusal;
  final String? refusalDetail;

  bool get isRefused => refusal != null;
}

/// GliderScore's values of [flight] as they are kept in the raw components of
/// the restored attempt; a value the file does not have is left out.
Map<String, Object?> rawComponentsOf(FlightDraft flight) => {
  'time_1_mins': flight.time1Mins,
  'time_1_secs': flight.time1Secs,
  'time_2_mins': flight.time2Mins,
  'time_2_secs': flight.time2Secs,
  'flight_score_deduction': flight.flightScoreDeduction,
  'landing': flight.landing,
  'penalty': flight.penalty,
  'motor_restarted': flight.motorRestarted,
  'helper': flight.helper,
  'laps': flight.laps,
  'landing_over_75m': flight.landingOver75m,
  'draw_frequency': flight.drawFrequency,
  'scores_checked': flight.scoresChecked,
  'original_round_no': flight.originalRoundNo,
  'raw_score': flight.rawScore,
  'normalised_score': flight.normalisedScore,
}..removeWhere((_, v) => v == null);

/// The whole seconds of a packed `M:SS` time: 1458 is 14 minutes 58 seconds.
/// No time is 0. Null when [packed] is negative, has a fraction or has more
/// than 59 seconds.
int? unpackSeconds(num? packed) {
  final value = packed ?? 0;
  if (value < 0 || value != value.truncate() || value % 100 >= 60) return null;
  return (value ~/ 100) * 60 + (value % 100).toInt();
}

/// F5J: duration, launch height, landing, penalty and motor restart.
///
/// Mapping rules: ADR 0006 amendment 2 and mapping plan 5.5.4.
class F5jScoreMapper extends ClassScoreMapper {
  const F5jScoreMapper();

  @override
  LandingSelection selectLanding({
    required int? sourceTableNo,
    required String? sourceTableName,
    required List<LandingRow> tableRows,
    required Set<num> observed,
  }) => selectLandingTable(
    shipped: {
      'f5jStandard': SystemLandingTables.f5jStandard,
      'f5jDistance': SystemLandingTables.f5jDistance,
    },
    sourceTableNo: sourceTableNo,
    sourceTableName: sourceTableName,
    tableRows: tableRows,
    observed: observed,
  );

  @override
  FlightValues mapFlight(FlightDraft flight, ScoreMappingContext context) {
    final raw = rawComponentsOf(flight);

    FlightValues refused(String code, [String? detail]) => FlightValues(
      kind: RestoredFlightKind.entered,
      components: const {},
      rawComponents: raw,
      refusal: code,
      refusalDetail: detail,
    );

    final seconds = unpackSeconds(flight.time1Mins);
    if (seconds == null) {
      return refused(FlightRefusal.timeInvalid, '${flight.time1Mins}');
    }
    final height = flight.flightScoreDeduction ?? 0;
    if (height < 0 || height != height.truncate()) {
      return refused(FlightRefusal.heightNotWhole, '$height');
    }
    final penalty = flight.penalty ?? 0;
    if (penalty < 0 || penalty != penalty.truncate()) {
      return refused(FlightRefusal.penaltyNotWhole, '$penalty');
    }
    final landing = landingValue(flight.landing ?? 0);
    final restartFlag = (flight.motorRestarted ?? 0) != 0;
    final restartZero =
        restartFlag &&
        (context.restartOption == 1 || context.restartOption == 2);

    if ((seconds > 0) != (height > 0)) {
      return refused(
        FlightRefusal.timeHeightMismatch,
        'time ${seconds}s height $height',
      );
    }
    if (!restartZero && seconds >= context.workingTimeSeconds) {
      return refused(FlightRefusal.timeOverWorkingTime, '${seconds}s');
    }

    final warnings = <RestoreWarning>[];
    final components = <String, Object?>{};
    final keys = context.landing.entryKeys;
    if (seconds > 0) {
      components['time_flown'] = seconds;
      components['launch_height'] = height.toInt();
    }
    if (landing != 0) {
      final key = keys[landing];
      if (key == null) {
        warnings.add(
          RestoreWarning(
            RestoreWarning.landingUnresolved,
            round: flight.roundNo,
            group: flight.groupNo,
            sourcePilotNo: flight.sourcePilotNo,
            detail: '$landing',
          ),
        );
      } else {
        components['landing'] = key;
      }
    }
    if (penalty > 0) {
      components['flight_penalty'] = penalty.toInt();
    }

    if (restartZero) {
      components['motor_restart'] = true;
      return FlightValues(
        kind: RestoredFlightKind.restartZero,
        components: components,
        rawComponents: raw,
        warnings: warnings,
      );
    }
    if (restartFlag) {
      warnings.add(
        RestoreWarning(
          RestoreWarning.motorRestartKept,
          round: flight.roundNo,
          group: flight.groupNo,
          sourcePilotNo: flight.sourcePilotNo,
          detail: 'option ${context.restartOption}',
        ),
      );
    }
    final allZero = seconds == 0 && landing == 0 && penalty == 0;
    if (allZero && !restartFlag) {
      warnings.add(
        RestoreWarning(
          RestoreWarning.allZeroFlight,
          round: flight.roundNo,
          group: flight.groupNo,
          sourcePilotNo: flight.sourcePilotNo,
        ),
      );
    }
    return FlightValues(
      kind: restartFlag
          ? RestoredFlightKind.restartKept
          : allZero
          ? RestoredFlightKind.allZero
          : RestoredFlightKind.entered,
      components: components,
      rawComponents: raw,
      warnings: warnings,
    );
  }
}
```

#### Edit `packages/soar_score_core/lib/services/services.dart`

Find:

```dart
export 'glider_score_import_service.dart';
```

Replace with:

```dart
export 'glider_score_import_service.dart';
export 'glider_score_landing.dart';
```

Find:

```dart
export 'sync/sync_versions.dart';
```

Replace with:

```dart
export 'sync/sync_versions.dart';
export 'glider_score_res_mapping.dart';
```

#### Edit `packages/soar_score_core/lib/services/glider_score_contest_mapper.dart`

Find:

```dart
import 'glider_score_pilot_mapper.dart';
```

Replace with:

```dart
import 'glider_score_pilot_mapper.dart';
import 'glider_score_res_mapping.dart';
```

Find:

```dart
  ClassScoreMapper? get scoreMapper => null;
```

Replace with:

```dart
  ClassScoreMapper? get scoreMapper => null;

  /// The rounds after which the rules of the class drop a score, or null when
  /// the import does not compare them with the competition's setting.
  List<int>? get officialDropAfterRounds => null;
```

Find:

```dart
    this.sourceLandingTableNo,
```

Replace with:

```dart
    this.sourceLandingTableNo,
    this.invalid,
```

Find:

```dart
  final int? sourceLandingTableNo;
```

Replace with:

```dart
  final int? sourceLandingTableNo;

  /// Why the settings do not fit together, or null when they do. The
  /// competition is blocked then.
  final String? invalid;
```

Find:

```dart
    this.classMappers = const {'F5J': F5jClassMapper()},
```

Replace with:

```dart
    this.classMappers = const {
      'F5J': F5jClassMapper(),
      'F3L': F3lClassMapper(),
      'F5L': F5lClassMapper(),
    },
```

Find:

```dart
    'F3L': ContestImportReason.classOutOfScope,
    'F5B': ContestImportReason.classOutOfScope,
    'F5L': ContestImportReason.classOutOfScope,
```

Replace with:

```dart
    'F5B': ContestImportReason.classOutOfScope,
```

Find:

```dart
      core['drop_after_rounds'] = drops;
    }

```

Replace with:

```dart
      core['drop_after_rounds'] = drops;
    }
    final officialDrops = classMapper.officialDropAfterRounds;
    if (officialDrops != null &&
        officialDrops.join(',') != (drops ?? const []).join(',')) {
      warnings.add(
        ContestImportWarning(
          ContestImportWarning.dropsDifferFromRules,
          detail: 'file ${drops ?? const []}; rules $officialDrops',
        ),
      );
    }

```

Find:

```dart
    warnings.addAll(discipline.warnings);
```

Replace with:

```dart
    warnings.addAll(discipline.warnings);
    if (discipline.invalid != null) {
      return refused(
        'blocked',
        ContestImportReason.configInvalid,
        discipline.invalid,
      );
    }
```

#### Edit `packages/soar_score_core/lib/services/glider_score_draw_mapper.dart`

Find:

```dart
  const GliderScoreDrawMapper({this.supportedClasses = const {'F5J'}});
```

Replace with:

```dart
  const GliderScoreDrawMapper({
    this.supportedClasses = const {'F5J', 'F3L', 'F5L'},
  });
```

#### Edit `packages/soar_score_core/lib/services/glider_score_restore_mapper.dart`

Find:

```dart
import 'glider_score_draw_mapper.dart';
```

Replace with:

```dart
import 'glider_score_draw_mapper.dart';
import 'glider_score_landing.dart';
```

Find:

```dart
        GliderScoreContestMapper.number(durRow?['durTargetTime']) ??
        contest.config?.discipline['working_time'] as num? ??
```

Replace with:

```dart
        contest.config?.discipline['working_time'] as num? ??
        GliderScoreContestMapper.number(durRow?['durTargetTime']) ??
```

Find:

```dart
          if ((f.landing ?? 0) != 0) f.landing!.toInt(),
```

Replace with:

```dart
          if ((f.landing ?? 0) != 0) landingValue(f.landing!),
```

Find:

```dart
  static List<({int value, num points})> _landingRows(
```

Replace with:

```dart
  static List<LandingRow> _landingRows(
```

Find:

```dart
    final out = <({int value, num points})>[];
```

Replace with:

```dart
    final out = <LandingRow>[];
```

Find:

```dart
        out.add((value: value.toInt(), points: points));
```

Replace with:

```dart
        out.add((value: landingValue(value), points: points));
```

#### Edit `packages/soar_score_core/lib/models/imports/restore_plan.dart`

Find:

```dart
  static const penaltyNotWhole = 'penalty_not_whole';
```

Replace with:

```dart
  static const penaltyNotWhole = 'penalty_not_whole';

  /// `FlightScoreDeduction` is set in a class where the import does not know
  /// its meaning (F3L and F5L).
  static const deductionNotSupported = 'deduction_not_supported';
```

Find:

```dart
  /// `f5jStandard` or `f5jDistance`.
```

Replace with:

```dart
  /// `f5jStandard`, `f5jDistance`, `resStandard` or `resDistance`.
```

Find:

```dart
  final Map<int, String> entryKeys;

  /// Landing values found in the flights that resolve nowhere.
  final Set<int> unresolved;
```

Replace with:

```dart
  final Map<num, String> entryKeys;

  /// Landing values found in the flights that resolve nowhere.
  final Set<num> unresolved;
```

#### Edit `packages/soar_score_core/lib/models/imports/contest_import_draft.dart`

Find:

```dart

  final String code;
```

Replace with:

```dart

  /// GliderScore records no working time for the class; the one of the FAI
  /// rules is used. The detail is that time in seconds.
  static const workingTimeAssumed = 'working_time_assumed';

  /// The dropped rounds of the competition are not those of the FAI rules;
  /// the competition's own are kept.
  static const dropsDifferFromRules = 'drops_differ_from_rules';

  final String code;
```

#### Edit `packages/soar_score_core/tool/gs_compare.dart`

Find:

```dart
    'f5jStandard' => SystemLandingTables.f5jStandard,
```

Replace with:

```dart
    'f5jStandard' => SystemLandingTables.f5jStandard,
    'resDistance' => SystemLandingTables.resDistance,
    'resStandard' => SystemLandingTables.resStandard,
```

Find:

```dart
        profile: F5jProfile(),
```

Replace with:

```dart
        profile: switch (plan.contest.disciplineType) {
          'F3L' => F3lProfile(),
          'F5L' => F5lProfile(),
          _ => F5jProfile(),
        },
```

## Step 3: the core tests

`res_synthetic.json` is made by hand. The scores in it follow the FAI rules: `(counted seconds * 2) + landing points`, then `raw / best raw * 1000` in the group.

| Comp         | Round | Pilot: time, landing → raw → group score                                                                                                                       |
| ------------ | ----- | -------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| 9401 F3L 360 | 1     | 5:55, 1 m → 806 → 993; 6:04, 0.2 m → 812 → 1000; 6:00, 4 m → 805 → 991; 5:00, none → 600 → 739; 7:30, 3 m → 630 → 776; 0 → 0 → 0                               |
| 9401 F3L 360 | 2     | 6:00, 0.2 m → 820 → 1000; 6:10, none → 700 → 854; 5:00, 10 m, penalty 100 → 655 → 799; 4:30, 15 m → 570 → 695; 3:45, 0.8 m → 547 → 667; 1:00, none → 120 → 146 |
| 9402 F5L 390 | 1     | 6:30, 99 → 879 → 1000; 6:37, 91 → 857 → 975; 6:12, 100 → 844 → 960.2; 0 → 0 → 0                                                                                |
| 9402 F5L 390 | 2     | 6:30, 100 → 880 → 1000; 6:35, 30 → 800 → 909.1; 0:45, none → 90 → 102.3; 5:00, 85, penalty 30 → 685 → 778.4                                                    |
| 9403 F3L 600 | none  | Blocked: the target is above 540                                                                                                                               |

```bash
dart run .dart_tool/apply_plan.dart plan/implementation/f3l-f5l/1268-gliderscore-import.md 3
dart format packages/soar_score_core/test
(cd packages/soar_score_core && dart analyze)
(cd packages/soar_score_core && dart test test/services test/fixtures test/scoring/gliderscore_parity_test.dart)
(cd packages/soar_score_core && dart run tool/gs_compare.dart test/fixtures/gliderscore/res_synthetic.json)
```

Expected: `7 changes`; `0 changed`; `No issues found!`; `All tests passed!`; and these three lines:

```text
test/fixtures/gliderscore/res_synthetic.json comp 9401: 12 flights, 0 differ
test/fixtures/gliderscore/res_synthetic.json comp 9402: 8 flights, 0 differ
test/fixtures/gliderscore/res_synthetic.json comp 9403: not restorable (config_invalid)
```

The files in `test/fixtures/gliderscore/expected/` must not change. They prove that F5J is mapped as before.

#### Create `packages/soar_score_core/test/fixtures/gliderscore/res_synthetic.json`

```text
{
  "schema": "gs-import/v1",
  "synthetic": "Built by hand from the FAI rules. GliderScore did not make or score this file.",
  "id": "00000000-0000-7000-8000-000000000001",
  "sourceDbFile": "GliderScoreData.mdb",
  "tables": [
    {
      "name": "Comps",
      "rowCount": 3,
      "rowCapExceeded": false,
      "rows": [
        {"CompNo": 9401, "CompDate": "06/14/26 00:00:00", "CompID": "FIXTURE9401", "CompName": "Fixture Open 9401", "CompVenue": "Example Field", "GSCompClass": "F3L", "GroupScoreDecimals": 0, "GroupScoreOption": 1, "Drop1AtRound": 99, "Drop2AtRound": 99, "Drop3AtRound": 99, "Drop4AtRound": 99, "Drop5AtRound": 99},
        {"CompNo": 9402, "CompDate": "06/14/26 00:00:00", "CompID": "FIXTURE9402", "CompName": "Fixture Open 9402", "CompVenue": "Example Field", "GSCompClass": "F5L", "GroupScoreDecimals": 1, "GroupScoreOption": 1, "Drop1AtRound": 6, "Drop2AtRound": 99, "Drop3AtRound": 99, "Drop4AtRound": 99, "Drop5AtRound": 99},
        {"CompNo": 9403, "CompDate": "06/14/26 00:00:00", "CompID": "FIXTURE9403", "CompName": "Fixture Open 9403", "CompVenue": "Example Field", "GSCompClass": "F3L", "GroupScoreDecimals": 0, "GroupScoreOption": 1, "Drop1AtRound": 5, "Drop2AtRound": 99, "Drop3AtRound": 99, "Drop4AtRound": 99, "Drop5AtRound": 99}
      ]
    },
    {
      "name": "CompPilots",
      "rowCount": 12,
      "rowCapExceeded": false,
      "rows": [
        {"CompNo": 9401, "PilotNo": 2401, "Role": "Plt", "IsPilot": 1},
        {"CompNo": 9401, "PilotNo": 2402, "Role": "Plt", "IsPilot": 1},
        {"CompNo": 9401, "PilotNo": 2403, "Role": "Plt", "IsPilot": 1},
        {"CompNo": 9401, "PilotNo": 2404, "Role": "Plt", "IsPilot": 1},
        {"CompNo": 9401, "PilotNo": 2405, "Role": "Plt", "IsPilot": 1},
        {"CompNo": 9401, "PilotNo": 2406, "Role": "Plt", "IsPilot": 1},
        {"CompNo": 9402, "PilotNo": 2401, "Role": "Plt", "IsPilot": 1},
        {"CompNo": 9402, "PilotNo": 2402, "Role": "Plt", "IsPilot": 1},
        {"CompNo": 9402, "PilotNo": 2403, "Role": "Plt", "IsPilot": 1},
        {"CompNo": 9402, "PilotNo": 2404, "Role": "Plt", "IsPilot": 1},
        {"CompNo": 9403, "PilotNo": 2401, "Role": "Plt", "IsPilot": 1},
        {"CompNo": 9403, "PilotNo": 2402, "Role": "Plt", "IsPilot": 1}
      ]
    },
    {
      "name": "Pilots",
      "rowCount": 6,
      "rowCapExceeded": false,
      "rows": [
        {"PilotNo": 2401, "FirstName": "Res", "LastName": "Pilotone"},
        {"PilotNo": 2402, "FirstName": "Res", "LastName": "Pilottwo"},
        {"PilotNo": 2403, "FirstName": "Res", "LastName": "Pilotthree"},
        {"PilotNo": 2404, "FirstName": "Res", "LastName": "Pilotfour"},
        {"PilotNo": 2405, "FirstName": "Res", "LastName": "Pilotfive"},
        {"PilotNo": 2406, "FirstName": "Res", "LastName": "Pilotsix"}
      ]
    },
    {
      "name": "Dur",
      "rowCount": 3,
      "rowCapExceeded": false,
      "rows": [
        {"CompNo": 9401, "durTargetTime": 360, "durDecimalsForTiming": 0, "durGroupsPerRound": 1, "durLndg": 2, "DurPointsPerSecond": 2, "durRefHeight": 200, "durPenaltyUpToRefHeight": 0.5, "durPenaltyOverRefHeight": 3},
        {"CompNo": 9402, "durTargetTime": 390, "durDecimalsForTiming": 0, "durGroupsPerRound": 1, "durLndg": 3, "DurPointsPerSecond": 2, "durRefHeight": 200, "durPenaltyUpToRefHeight": 0.5, "durPenaltyOverRefHeight": 3},
        {"CompNo": 9403, "durTargetTime": 600, "durDecimalsForTiming": 0, "durGroupsPerRound": 1, "durLndg": 2, "DurPointsPerSecond": 2, "durRefHeight": 200, "durPenaltyUpToRefHeight": 0.5, "durPenaltyOverRefHeight": 3}
      ]
    },
    {
      "name": "LndgNames",
      "rowCount": 2,
      "rowCapExceeded": false,
      "rows": [
        {"LndgNo": 2, "Name": "F3J Enter Dist"},
        {"LndgNo": 3, "Name": "F3J Enter Points"}
      ]
    },
    {
      "name": "LndgPoints",
      "rowCount": 46,
      "rowCapExceeded": false,
      "rows": [
        {"LndgNo": 2, "Distance": 0.2, "Points": 100},
        {"LndgNo": 2, "Distance": 0.4, "Points": 99},
        {"LndgNo": 2, "Distance": 0.6, "Points": 98},
        {"LndgNo": 2, "Distance": 0.8, "Points": 97},
        {"LndgNo": 2, "Distance": 1, "Points": 96},
        {"LndgNo": 2, "Distance": 1.2, "Points": 95},
        {"LndgNo": 2, "Distance": 1.4, "Points": 94},
        {"LndgNo": 2, "Distance": 1.6, "Points": 93},
        {"LndgNo": 2, "Distance": 1.8, "Points": 92},
        {"LndgNo": 2, "Distance": 2, "Points": 91},
        {"LndgNo": 2, "Distance": 3, "Points": 90},
        {"LndgNo": 2, "Distance": 4, "Points": 85},
        {"LndgNo": 2, "Distance": 5, "Points": 80},
        {"LndgNo": 2, "Distance": 6, "Points": 75},
        {"LndgNo": 2, "Distance": 7, "Points": 70},
        {"LndgNo": 2, "Distance": 8, "Points": 65},
        {"LndgNo": 2, "Distance": 9, "Points": 60},
        {"LndgNo": 2, "Distance": 10, "Points": 55},
        {"LndgNo": 2, "Distance": 11, "Points": 50},
        {"LndgNo": 2, "Distance": 12, "Points": 45},
        {"LndgNo": 2, "Distance": 13, "Points": 40},
        {"LndgNo": 2, "Distance": 14, "Points": 35},
        {"LndgNo": 2, "Distance": 15, "Points": 30},
        {"LndgNo": 3, "Distance": 30, "Points": 30},
        {"LndgNo": 3, "Distance": 35, "Points": 35},
        {"LndgNo": 3, "Distance": 40, "Points": 40},
        {"LndgNo": 3, "Distance": 45, "Points": 45},
        {"LndgNo": 3, "Distance": 50, "Points": 50},
        {"LndgNo": 3, "Distance": 55, "Points": 55},
        {"LndgNo": 3, "Distance": 60, "Points": 60},
        {"LndgNo": 3, "Distance": 65, "Points": 65},
        {"LndgNo": 3, "Distance": 70, "Points": 70},
        {"LndgNo": 3, "Distance": 75, "Points": 75},
        {"LndgNo": 3, "Distance": 80, "Points": 80},
        {"LndgNo": 3, "Distance": 85, "Points": 85},
        {"LndgNo": 3, "Distance": 90, "Points": 90},
        {"LndgNo": 3, "Distance": 91, "Points": 91},
        {"LndgNo": 3, "Distance": 92, "Points": 92},
        {"LndgNo": 3, "Distance": 93, "Points": 93},
        {"LndgNo": 3, "Distance": 94, "Points": 94},
        {"LndgNo": 3, "Distance": 95, "Points": 95},
        {"LndgNo": 3, "Distance": 96, "Points": 96},
        {"LndgNo": 3, "Distance": 97, "Points": 97},
        {"LndgNo": 3, "Distance": 98, "Points": 98},
        {"LndgNo": 3, "Distance": 99, "Points": 99},
        {"LndgNo": 3, "Distance": 100, "Points": 100}
      ]
    },
    {
      "name": "Scores",
      "rowCount": 20,
      "rowCapExceeded": false,
      "rows": [
        {"CompNo": 9401, "TaskNo": 1, "RoundNo": 1, "GroupNo": 1, "ReFlightNo": 0, "PilotNo": 2401, "SeqNo": 1, "Time1Mins": 555, "FlightScoreDeduction": 0, "Landing": 1, "Penalty": 0, "RawScore": 806, "NormalisedScore": 993, "OriginalRoundNo": 1, "Updated": "True", "F5JMotorReStarted": 0},
        {"CompNo": 9401, "TaskNo": 1, "RoundNo": 1, "GroupNo": 1, "ReFlightNo": 0, "PilotNo": 2402, "SeqNo": 2, "Time1Mins": 604, "FlightScoreDeduction": 0, "Landing": 0.2, "Penalty": 0, "RawScore": 812, "NormalisedScore": 1000, "OriginalRoundNo": 1, "Updated": "True", "F5JMotorReStarted": 0},
        {"CompNo": 9401, "TaskNo": 1, "RoundNo": 1, "GroupNo": 1, "ReFlightNo": 0, "PilotNo": 2403, "SeqNo": 3, "Time1Mins": 600, "FlightScoreDeduction": 0, "Landing": 4, "Penalty": 0, "RawScore": 805, "NormalisedScore": 991, "OriginalRoundNo": 1, "Updated": "True", "F5JMotorReStarted": 0},
        {"CompNo": 9401, "TaskNo": 1, "RoundNo": 1, "GroupNo": 1, "ReFlightNo": 0, "PilotNo": 2404, "SeqNo": 4, "Time1Mins": 500, "FlightScoreDeduction": 0, "Landing": 0, "Penalty": 0, "RawScore": 600, "NormalisedScore": 739, "OriginalRoundNo": 1, "Updated": "True", "F5JMotorReStarted": 0},
        {"CompNo": 9401, "TaskNo": 1, "RoundNo": 1, "GroupNo": 1, "ReFlightNo": 0, "PilotNo": 2405, "SeqNo": 5, "Time1Mins": 730, "FlightScoreDeduction": 0, "Landing": 3, "Penalty": 0, "RawScore": 630, "NormalisedScore": 776, "OriginalRoundNo": 1, "Updated": "True", "F5JMotorReStarted": 0},
        {"CompNo": 9401, "TaskNo": 1, "RoundNo": 1, "GroupNo": 1, "ReFlightNo": 0, "PilotNo": 2406, "SeqNo": 6, "Time1Mins": 0, "FlightScoreDeduction": 0, "Landing": 0, "Penalty": 0, "RawScore": 0, "NormalisedScore": 0, "OriginalRoundNo": 1, "Updated": "True", "F5JMotorReStarted": 0},
        {"CompNo": 9401, "TaskNo": 1, "RoundNo": 2, "GroupNo": 1, "ReFlightNo": 0, "PilotNo": 2401, "SeqNo": 1, "Time1Mins": 600, "FlightScoreDeduction": 0, "Landing": 0.2, "Penalty": 0, "RawScore": 820, "NormalisedScore": 1000, "OriginalRoundNo": 2, "Updated": "True", "F5JMotorReStarted": 0},
        {"CompNo": 9401, "TaskNo": 1, "RoundNo": 2, "GroupNo": 1, "ReFlightNo": 0, "PilotNo": 2402, "SeqNo": 2, "Time1Mins": 610, "FlightScoreDeduction": 0, "Landing": 0, "Penalty": 0, "RawScore": 700, "NormalisedScore": 854, "OriginalRoundNo": 2, "Updated": "True", "F5JMotorReStarted": 0},
        {"CompNo": 9401, "TaskNo": 1, "RoundNo": 2, "GroupNo": 1, "ReFlightNo": 0, "PilotNo": 2403, "SeqNo": 3, "Time1Mins": 500, "FlightScoreDeduction": 0, "Landing": 10, "Penalty": 100, "RawScore": 655, "NormalisedScore": 799, "OriginalRoundNo": 2, "Updated": "True", "F5JMotorReStarted": 0},
        {"CompNo": 9401, "TaskNo": 1, "RoundNo": 2, "GroupNo": 1, "ReFlightNo": 0, "PilotNo": 2404, "SeqNo": 4, "Time1Mins": 430, "FlightScoreDeduction": 0, "Landing": 15, "Penalty": 0, "RawScore": 570, "NormalisedScore": 695, "OriginalRoundNo": 2, "Updated": "True", "F5JMotorReStarted": 0},
        {"CompNo": 9401, "TaskNo": 1, "RoundNo": 2, "GroupNo": 1, "ReFlightNo": 0, "PilotNo": 2405, "SeqNo": 5, "Time1Mins": 345, "FlightScoreDeduction": 0, "Landing": 0.8, "Penalty": 0, "RawScore": 547, "NormalisedScore": 667, "OriginalRoundNo": 2, "Updated": "True", "F5JMotorReStarted": 0},
        {"CompNo": 9401, "TaskNo": 1, "RoundNo": 2, "GroupNo": 1, "ReFlightNo": 0, "PilotNo": 2406, "SeqNo": 6, "Time1Mins": 100, "FlightScoreDeduction": 0, "Landing": 0, "Penalty": 0, "RawScore": 120, "NormalisedScore": 146, "OriginalRoundNo": 2, "Updated": "True", "F5JMotorReStarted": 0},
        {"CompNo": 9402, "TaskNo": 1, "RoundNo": 1, "GroupNo": 1, "ReFlightNo": 0, "PilotNo": 2401, "SeqNo": 1, "Time1Mins": 630, "FlightScoreDeduction": 0, "Landing": 99, "Penalty": 0, "RawScore": 879, "NormalisedScore": 1000, "OriginalRoundNo": 1, "Updated": "True", "F5JMotorReStarted": 0},
        {"CompNo": 9402, "TaskNo": 1, "RoundNo": 1, "GroupNo": 1, "ReFlightNo": 0, "PilotNo": 2402, "SeqNo": 2, "Time1Mins": 637, "FlightScoreDeduction": 0, "Landing": 91, "Penalty": 0, "RawScore": 857, "NormalisedScore": 975, "OriginalRoundNo": 1, "Updated": "True", "F5JMotorReStarted": 0},
        {"CompNo": 9402, "TaskNo": 1, "RoundNo": 1, "GroupNo": 1, "ReFlightNo": 0, "PilotNo": 2403, "SeqNo": 3, "Time1Mins": 612, "FlightScoreDeduction": 0, "Landing": 100, "Penalty": 0, "RawScore": 844, "NormalisedScore": 960.2, "OriginalRoundNo": 1, "Updated": "True", "F5JMotorReStarted": 0},
        {"CompNo": 9402, "TaskNo": 1, "RoundNo": 1, "GroupNo": 1, "ReFlightNo": 0, "PilotNo": 2404, "SeqNo": 4, "Time1Mins": 0, "FlightScoreDeduction": 0, "Landing": 0, "Penalty": 0, "RawScore": 0, "NormalisedScore": 0, "OriginalRoundNo": 1, "Updated": "True", "F5JMotorReStarted": 0},
        {"CompNo": 9402, "TaskNo": 1, "RoundNo": 2, "GroupNo": 1, "ReFlightNo": 0, "PilotNo": 2401, "SeqNo": 1, "Time1Mins": 630, "FlightScoreDeduction": 0, "Landing": 100, "Penalty": 0, "RawScore": 880, "NormalisedScore": 1000, "OriginalRoundNo": 2, "Updated": "True", "F5JMotorReStarted": 0},
        {"CompNo": 9402, "TaskNo": 1, "RoundNo": 2, "GroupNo": 1, "ReFlightNo": 0, "PilotNo": 2402, "SeqNo": 2, "Time1Mins": 635, "FlightScoreDeduction": 0, "Landing": 30, "Penalty": 0, "RawScore": 800, "NormalisedScore": 909.1, "OriginalRoundNo": 2, "Updated": "True", "F5JMotorReStarted": 0},
        {"CompNo": 9402, "TaskNo": 1, "RoundNo": 2, "GroupNo": 1, "ReFlightNo": 0, "PilotNo": 2403, "SeqNo": 3, "Time1Mins": 45, "FlightScoreDeduction": 0, "Landing": 0, "Penalty": 0, "RawScore": 90, "NormalisedScore": 102.3, "OriginalRoundNo": 2, "Updated": "True", "F5JMotorReStarted": 0},
        {"CompNo": 9402, "TaskNo": 1, "RoundNo": 2, "GroupNo": 1, "ReFlightNo": 0, "PilotNo": 2404, "SeqNo": 4, "Time1Mins": 500, "FlightScoreDeduction": 0, "Landing": 85, "Penalty": 30, "RawScore": 685, "NormalisedScore": 778.4, "OriginalRoundNo": 2, "Updated": "True", "F5JMotorReStarted": 0}
      ]
    }
  ]
}
```

#### Create `packages/soar_score_core/test/services/glider_score_res_mapping_test.dart`

```dart
import 'dart:convert';
import 'dart:io';

import 'package:soar_score_core/soar_score_core.dart';
import 'package:test/test.dart';

// `res_synthetic.json` is built by hand from the FAI rules. It shows that the
// import does what the rules documents say. It does not show that Soar Score
// agrees with GliderScore: only a real contest file can.

GliderScoreImportResult _result(Map<String, List<Map<String, Object?>>> t) =>
    GliderScoreImportResult(
      id: Id.create(),
      sourceDbFile: 'x.mdb',
      tables: [
        for (final e in t.entries)
          GliderScoreTable(
            name: e.key,
            rows: e.value,
            rowCount: e.value.length,
            rowCapExceeded: false,
          ),
      ],
    );

GliderScoreImportResult _synthetic() {
  final json = jsonDecode(
    File('test/fixtures/gliderscore/res_synthetic.json').readAsStringSync(),
  ) as Map<String, Object?>;
  return _result({
    for (final t
        in (json['tables']! as List<Object?>).cast<Map<String, Object?>>())
      t['name']! as String: (t['rows']! as List<Object?>)
          .cast<Map<String, Object?>>(),
  });
}

RestorePlan _plan(int comp) => const GliderScoreRestoreMapper()
    .map(_synthetic())
    .singleWhere((p) => p.sourceCompNo == comp);

/// One competition with one pilot, for the settings.
ContestImportDraft _settings({
  String cls = 'F3L',
  Map<String, Object?> comp = const {},
  Map<String, Object?> dur = const {},
}) => const GliderScoreContestMapper()
    .map(
      _result({
        'Comps': [
          {
            'CompNo': 1,
            'CompName': 'C',
            'GSCompClass': cls,
            'CompDate': '06/14/26 00:00:00',
            ...comp,
          },
        ],
        'CompPilots': [
          {'CompNo': 1, 'PilotNo': 1},
        ],
        'Pilots': [
          {'PilotNo': 1, 'FirstName': 'A', 'LastName': 'B'},
        ],
        'Dur': [
          {'CompNo': 1, ...dur},
        ],
      }),
    )
    .contests
    .single;

String? _detail(ContestImportDraft c, String code) =>
    c.warnings.where((w) => w.code == code).firstOrNull?.detail;

LandingSelection _landing(
  List<LandingRow> rows,
  Set<num> observed, {
  String? name,
}) => const ResScoreMapper().selectLanding(
  sourceTableNo: 11,
  sourceTableName: name,
  tableRows: rows,
  observed: observed,
);

FlightValues _flight({
  num? time,
  num? landing,
  num? penalty,
  num? deduction,
  Map<num, String> keys = const {96: 'points_96'},
}) => const ResScoreMapper().mapFlight(
  FlightDraft(
    taskNo: 1,
    roundNo: 1,
    groupNo: 1,
    reflightNo: 0,
    sourcePilotNo: 7,
    scored: true,
    time1Mins: time,
    landing: landing,
    penalty: penalty,
    flightScoreDeduction: deduction,
  ),
  ScoreMappingContext(
    restartOption: null,
    workingTimeSeconds: 540,
    landing: LandingSelection(
      match: LandingMatch.system,
      systemTable: 'resStandard',
      entryKeys: keys,
    ),
  ),
);

void main() {
  group('settings', () {
    test('F3L: target, points per second and an assumed working time', () {
      final c = _settings(
        dur: {
          'durTargetTime': 360,
          'DurPointsPerSecond': 2,
          'durDecimalsForTiming': 0,
          'durRefHeight': 200,
          'durLndg': 2,
        },
      );
      expect(c.status, ContestImportStatus.importable);
      expect(c.disciplineType, 'F3L');
      expect(c.config!.discipline, {
        'working_time': 540,
        'target_time': 360,
        'points_per_second': 2.0,
        'fractional_seconds': 0,
      });
      expect(c.sourceLandingTableNo, 2);
      expect(_detail(c, ContestImportWarning.workingTimeAssumed), '540');
    });

    test('missing settings stay at the defaults', () {
      final c = _settings();
      expect(c.config!.discipline, {'working_time': 540});
      expect(
        c.defaultedSettings,
        containsAll([
          'discipline.target_time',
          'discipline.points_per_second',
          'discipline.fractional_seconds',
        ]),
      );
    });

    test('a value that cannot be used is reported', () {
      final c = _settings(dur: {'durTargetTime': 360.5});
      expect(
        _detail(c, ContestImportWarning.settingOutOfRange),
        'target_time=360.5',
      );
      expect(c.config!.discipline, isNot(contains('target_time')));
    });

    test('a target of exactly the working time is imported', () {
      expect(
        _settings(dur: {'durTargetTime': 540}).status,
        ContestImportStatus.importable,
      );
    });

    test('a target above the assumed working time blocks the competition', () {
      final c = _settings(dur: {'durTargetTime': 541});
      expect(c.status, ContestImportStatus.blocked);
      expect(c.reason, ContestImportReason.configInvalid);
      expect(c.reasonDetail, 'target_time=541 is above working_time=540');
    });

    test('drops that differ from the rules are kept and reported', () {
      const code = ContestImportWarning.dropsDifferFromRules;
      final none = _settings(comp: {'Drop1AtRound': 99});
      expect(none.config!.core['drop_after_rounds'], isEmpty);
      expect(_detail(none, code), 'file []; rules [5]');
      expect(_detail(_settings(), code), 'file []; rules [5]');
      expect(_detail(_settings(comp: {'Drop1AtRound': 5}), code), isNull);
      expect(
        _detail(_settings(cls: 'F5L', comp: {'Drop1AtRound': 6}), code),
        isNull,
      );
      final two = _settings(
        cls: 'F5L',
        comp: {'Drop1AtRound': 6, 'Drop2AtRound': 12},
      );
      expect(two.config!.core['drop_after_rounds'], [6, 12]);
      expect(_detail(two, code), 'file [6, 12]; rules [6]');
    });

    test('F5J gets neither of the two notes', () {
      final c = _settings(cls: 'F5J', dur: {'durTargetTime': 600});
      expect(_detail(c, ContestImportWarning.workingTimeAssumed), isNull);
      expect(_detail(c, ContestImportWarning.dropsDifferFromRules), isNull);
    });
  });

  group('landing table', () {
    test('a table of points is the standard table', () {
      final s = _landing(
        const [(value: 96, points: 96), (value: 30, points: 30)],
        {96, 30},
      );
      expect(s.match, LandingMatch.system);
      expect(s.systemTable, 'resStandard');
      expect(s.unresolved, isEmpty);
    });

    test('a table of metres is the distance table, with fractions', () {
      final s = _landing(
        const [
          (value: 0.2, points: 100),
          (value: 1, points: 96),
          (value: 3, points: 90),
        ],
        {0.2, 1, 3},
      );
      expect(s.match, LandingMatch.system);
      expect(s.systemTable, 'resDistance');
      expect(s.entryKeys.keys, [0.2, 1, 3]);
    });

    test('centimetres use the standard table by the points', () {
      final s = _landing(
        const [(value: 15, points: 100), (value: 95, points: 96)],
        {15, 95},
      );
      expect(s.match, LandingMatch.system);
      expect(s.systemTable, 'resStandard');
      expect(s.entryKeys, {15: 'points_100', 95: 'points_96'});
    });

    test('other points rebuild the table of the competition', () {
      final s = _landing(
        const [(value: 0.5, points: 50), (value: 2, points: 25)],
        {0.5, 2},
        name: 'Club table',
      );
      expect(s.match, LandingMatch.reconstructed);
      expect(s.reconstructedName, 'Club table');
      expect(s.entryKeys, {0.5: 'gs_0_5', 2: 'gs_2'});
      expect(s.entries.first.label, '0.5m');
    });

    test('a value the table does not have stays unresolved', () {
      final s = _landing(const [(value: 1, points: 96)], {1, 7});
      expect(s.match, LandingMatch.partial);
      expect(s.unresolved, {7});
    });

    test('no landing at all falls back to the standard table', () {
      final s = _landing(const [], {});
      expect(s.match, LandingMatch.none);
      expect(s.systemTable, 'resStandard');
    });

    test('landingValue has one form per value', () {
      expect(landingValue(20.0), 20);
      expect(landingValue(20.0), isA<int>());
      expect(landingValue(0.1 + 0.2), 0.3);
    });
  });

  group('flights', () {
    test('time and landing', () {
      final f = _flight(time: 555, landing: 96);
      expect(f.isRefused, isFalse);
      expect(f.components, {'time_flown': 355, 'landing': 'points_96'});
    });

    test('a penalty comes off the total', () {
      expect(_flight(time: 500, penalty: 100).components, {
        'time_flown': 300,
        'cumulative_penalty': 100,
      });
    });

    test('nothing recorded is a zero with a note', () {
      final f = _flight(time: 0, landing: 0);
      expect(f.kind, RestoredFlightKind.allZero);
      expect(f.components, isEmpty);
      expect(f.warnings.single.code, RestoreWarning.allZeroFlight);
    });

    test('a landing without a time keeps the landing', () {
      expect(_flight(time: 0, landing: 96).components, {
        'time_flown': 0,
        'landing': 'points_96',
      });
    });

    test('a landing that is not in the table is reported', () {
      final f = _flight(time: 500, landing: 7);
      expect(f.components, {'time_flown': 300});
      expect(f.warnings.single.code, RestoreWarning.landingUnresolved);
    });

    test('values that cannot be represented refuse the flight', () {
      expect(_flight(time: 575).refusal, FlightRefusal.timeInvalid);
      expect(_flight(time: 859).refusal, isNull);
      expect(_flight(time: 900).refusal, FlightRefusal.timeOverWorkingTime);
      expect(
        _flight(time: 500, penalty: 0.5).refusal,
        FlightRefusal.penaltyNotWhole,
      );
      expect(
        _flight(time: 500, deduction: 30).refusal,
        FlightRefusal.deductionNotSupported,
      );
    });
  });

  group('the synthetic competitions', () {
    for (final (comp, type, flights, landing) in [
      (9401, 'F3L', 12, 'resDistance'),
      (9402, 'F5L', 8, 'resStandard'),
    ]) {
      test('$type gives the same raw scores as the rules', () {
        final plan = _plan(comp);
        expect(plan.isImportable, isTrue, reason: '${plan.reason}');
        expect(plan.contest.disciplineType, type);
        expect(plan.landing!.systemTable, landing);
        final table = landing == 'resDistance'
            ? SystemLandingTables.resDistance
            : SystemLandingTables.resStandard;
        final result = const GliderScoreRestoreComparison().check(
          plan.flights,
          profile: type == 'F3L' ? F3lProfile() : F5lProfile(),
          overrides: plan.contest.config!.discipline,
          landingPoints: {
            for (final r in table.results) r.entryKey: r.pointValue.toDouble(),
          },
        );
        expect(result.checked, flights);
        expect(result.mismatches, isEmpty);
      });
    }

    test('the target above the working time is not imported', () {
      final plan = _plan(9403);
      expect(plan.isImportable, isFalse);
      expect(plan.reason, ContestImportReason.configInvalid);
    });
  });
}
```

#### Edit `packages/soar_score_core/test/fixtures/gliderscore_fixtures_test.dart`

Find:

```dart
      'reimport_no_compid.json',
    ];
```

Replace with:

```dart
      'reimport_no_compid.json',
      'res_synthetic.json',
    ];
```

Find:

```dart
      'reimport_no_compid.json',
    ]) {
```

Replace with:

```dart
      'reimport_no_compid.json',
      'res_synthetic.json',
    ]) {
```

Find:

```dart

    test('the reference snapshot has the F5J, F3J and F5L competitions', () {
```

Replace with:

```dart

    test('the F3L and F5L snapshot says that it is synthetic', () {
      expect(_load('res_synthetic.json')['synthetic'], startsWith('Built by'));
    });

    test('the reference snapshot has the F5J, F3J and F5L competitions', () {
```

#### Edit `packages/soar_score_core/test/services/glider_score_contest_mapper_test.dart`

Find:

```dart
    test('the reference file: F5J importable, F3J and F5L skipped', () {
```

Replace with:

```dart
    test('the reference file: F5J and F5L importable, F3J skipped', () {
```

Find:

```dart
      expect(_comp(d, 40).status, ContestImportStatus.skipped);
      expect(_comp(d, 40).reason, ContestImportReason.classOutOfScope);
```

Replace with:

```dart
      final f5l = _comp(d, 40);
      expect(f5l.status, ContestImportStatus.importable);
      expect(f5l.disciplineType, 'F5L');
      expect(f5l.participants, hasLength(31));
      expect(f5l.config!.discipline, {
        'working_time': 540,
        'target_time': 390,
        'points_per_second': 2.0,
        'fractional_seconds': 0,
      });
      expect(f5l.config!.core['drop_after_rounds'], [6]);
      expect(_codes(f5l), {
        ContestImportWarning.workingTimeAssumed,
        ContestImportWarning.landingTableNotImported,
      });
```

## Step 4: the data package

The repository knew two landing tables by name and treated every other name as the F5J standard table. An F3L contest would have been given an F5J table. Now it knows four and refuses an unknown name.

```bash
dart run .dart_tool/apply_plan.dart plan/implementation/f3l-f5l/1268-gliderscore-import.md 4
dart format packages/soar_score_data/lib/repositories packages/soar_score_data/test/repositories
(cd packages/soar_score_data && dart analyze)
(cd packages/soar_score_data && dart test test/repositories/contest_import_restore_repository_test.dart test/exchange)
```

Expected: `2 changes`; `0 changed`; `No issues found!`; `All tests passed!`. Tests marked as skipped are the PostgreSQL runs.

#### Edit `packages/soar_score_data/lib/repositories/contest_import_repository.dart`

Find:

```dart
    if (landing.systemTable == 'f5jDistance') {
      return core.SystemLandingTables.f5jDistanceId;
    }
    if (landing.systemTable != null) {
      return core.SystemLandingTables.f5jStandardId;
```

Replace with:

```dart
    final systemTable = landing.systemTable;
    if (systemTable != null) {
      return switch (systemTable) {
        'f5jStandard' => core.SystemLandingTables.f5jStandardId,
        'f5jDistance' => core.SystemLandingTables.f5jDistanceId,
        'resStandard' => core.SystemLandingTables.resStandardId,
        'resDistance' => core.SystemLandingTables.resDistanceId,
        _ => throw StateError('unknown landing table $systemTable'),
      };
```

#### Edit `packages/soar_score_data/test/repositories/contest_import_restore_repository_test.dart`

Find:

```dart

    test('comp 21: only the re-flight selection rule differs', () async {
```

Replace with:

```dart

    // Built by hand from the FAI rules, not scored by GliderScore. The group
    // scores of 9401 are whole numbers, those of 9402 have one decimal.
    for (final (comp, type, table, tolerance) in [
      (9401, 'F3L', core.SystemLandingTables.resDistanceId, 0.51),
      (9402, 'F5L', core.SystemLandingTables.resStandardId, 0.051),
    ]) {
      test('synthetic $type comp $comp is restored and matches', () async {
        final plan = _mapped('res_synthetic.json', comp);
        final done = await restore(plan) as core.CompetitionRestored;
        final setup = await inst.db
            .customSelect(
              'SELECT p.type AS type, r.landing_table_id AS lt '
              'FROM contest_configuration_revisions r '
              'JOIN discipline_profiles p ON p.id = r.discipline_profile_id '
              "WHERE r.contest_id = '${done.contestId.value}'",
            )
            .getSingle();
        expect(setup.read<String>('type'), type);
        expect(setup.read<String>('lt'), table.value);
        final soar = await soarScores(done.contestId);
        final gs = gsScores('res_synthetic.json', comp);
        expect(soar, hasLength(plan.flights.length));
        for (final e in soar.entries) {
          expect(e.value, closeTo(gs[e.key]!, tolerance), reason: e.key);
        }
      });
    }

    test('an F3L penalty comes off the total of the pilot', () async {
      final done = await restore(
        _mapped('res_synthetic.json', 9401),
      ) as core.CompetitionRestored;
      final rows = await inst.db
          .customSelect(
            'SELECT p.last_name AS pn, s.penalty_total AS pt '
            'FROM participation_standings s '
            'JOIN contest_participations cp '
            'ON cp.id = s.contest_participation_id '
            'JOIN participant_profiles p ON p.id = cp.participant_profile_id '
            "WHERE s.contest_id = '${done.contestId.value}'",
          )
          .get();
      expect(
        {
          for (final r in rows)
            if (r.read<double>('pt') != 0)
              r.read<String>('pn'): r.read<double>('pt'),
        },
        {'Pilot2403': 100},
      );
    });

    test('a wrong F3L raw score refuses the whole competition', () async {
      final snapshot = _snapshot('res_synthetic.json');
      final scores = snapshot.tables.firstWhere((t) => t.name == 'Scores');
      scores.rows.first['RawScore'] = 807;
      final plan = const core.GliderScoreRestoreMapper()
          .map(snapshot)
          .firstWhere((p) => p.sourceCompNo == 9401);
      final failed = await restore(plan) as core.CompetitionRestoreFailed;
      expect(failed.code, core.RestoreFailure.comparisonFailed);
      expect(await count('contests'), 0);
      expect(await count('official_scores'), 0);
    });

    test('comp 21: only the re-flight selection rule differs', () async {
```

## Step 5: the contest app

The wizard's list of competitions is the import report. It gets two notes. The strings go into section file 2, because section file 1 already has 250 strings, the most a section can have.

```bash
dart run .dart_tool/apply_plan.dart plan/implementation/f3l-f5l/1268-gliderscore-import.md 5
cd apps/soar_score_contest
dart run smart_arb_translator --source_file arb_en_import_2.arb --local_llm_url http://127.0.0.1:1/
flutter gen-l10n
dart run tool/check_l10n.dart
dart format lib/widgets/competition_import test/widgets/competition_import
dart analyze lib test/widgets/competition_import
flutter test test/widgets/competition_import test/services/competition_import test/l10n
cd ../..
git checkout -- pubspec.lock
```

Expected: `4 changes`; `Translations created`; a line that ends with `0 errors, ` and a number of warnings; `0 changed`; `No issues found!`; `All tests passed!`.

About the translator command:

- The four translations are in the `x-translations` of the two strings, so no language model is needed. The address with port 1 makes sure that none is used: a string without a translation stops the command with a connection error.
- Keep `--source_file`. Without it, the command also tries to translate older strings of other sections and stops halfway.
- It writes the files of `lib/l10n` and `lib/l10n_cache` in a new order. A large diff there is normal. Only two strings are new. Do not edit these files by hand.

#### Edit `apps/soar_score_contest/lib/l10n/arb/arb_en_import_2.arb`

Find:

```text
  "@@locale": "en",
```

Replace with:

```text
  "@@locale": "en",
  "competitionImportWarningWorkingTime": "GliderScore records no working time for this class. The contest uses the FAI working time of 9:00.",
  "@competitionImportWarningWorkingTime": {
    "description": "Note on an F3L or F5L competition: the working time is assumed.",
    "x-translations": {
      "de": "GliderScore erfasst für diese Klasse keine Arbeitszeit. Der Wettbewerb verwendet die FAI-Arbeitszeit von 9:00.",
      "es": "GliderScore no registra un tiempo de trabajo para esta clase. El concurso usa el tiempo de trabajo FAI de 9:00.",
      "fr": "GliderScore n'enregistre pas de temps de travail pour cette classe. Le concours utilise le temps de travail FAI de 9:00.",
      "it": "GliderScore non registra un tempo di lavoro per questa classe. La gara usa il tempo di lavoro FAI di 9:00."
    }
  },
  "competitionImportWarningDrops": "The dropped rounds of this competition differ from the FAI rule for the class. The contest keeps GliderScore's setting.",
  "@competitionImportWarningDrops": {
    "description": "Note on an F3L or F5L competition whose dropped rounds are not those of the FAI rules.",
    "x-translations": {
      "de": "Die gestrichenen Runden dieses Wettbewerbs weichen von der FAI-Regel für die Klasse ab. Der Wettbewerb behält die Einstellung von GliderScore.",
      "es": "Las rondas descartadas de esta competición difieren de la regla FAI para la clase. El concurso conserva el ajuste de GliderScore.",
      "fr": "Les manches éliminées de cette compétition diffèrent de la règle FAI pour la classe. Le concours conserve le réglage de GliderScore.",
      "it": "Le manche scartate di questa competizione differiscono dalla regola FAI per la classe. La gara mantiene l'impostazione di GliderScore."
    }
  },
```

#### Edit `apps/soar_score_contest/lib/widgets/competition_import/competition_import_dialog.dart`

> Later replaced: the import is now a routed wizard. The notes are built in `widgets/competition_import/competition_import_texts.dart`, and the test is in `test/pages/competition_import_page_test.dart`.

Find:

```dart
              w.code != ContestImportWarning.retiredKeptActive &&
```

Replace with:

```dart
              w.code != ContestImportWarning.retiredKeptActive &&
              w.code != ContestImportWarning.workingTimeAssumed &&
              w.code != ContestImportWarning.dropsDifferFromRules &&
```

Find:

```dart
            ' · ${l10n.competitionImportRowFlights(plan.flights.length)}',
```

Replace with:

```dart
            ' · ${l10n.competitionImportRowFlights(plan.flights.length)}',
        if (draft.warnings.any(
          (w) => w.code == ContestImportWarning.workingTimeAssumed,
        ))
          l10n.competitionImportWarningWorkingTime,
        if (draft.warnings.any(
          (w) => w.code == ContestImportWarning.dropsDifferFromRules,
        ))
          l10n.competitionImportWarningDrops,
```

#### Edit `apps/soar_score_contest/test/widgets/competition_import/competition_import_dialog_test.dart`

Find:

```dart
    await tester.tap(key('competition-import-row-4'));
    await tester.pump();
    expect(controller.chosen, isEmpty);
  });

```

Replace with:

```dart
    await tester.tap(key('competition-import-row-4'));
    await tester.pump();
    expect(controller.chosen, isEmpty);
  });

  testWidgets('an F3L competition says what was assumed', (tester) async {
    GliderScoreTable table(String name, List<Map<String, Object?>> rows) =>
        GliderScoreTable(
          name: name,
          rows: rows,
          rowCount: rows.length,
          rowCapExceeded: false,
        );
    await open(
      tester,
      read: (_) async => GliderScoreImportResult(
        id: Id.create(),
        sourceDbFile: 'Contest.mdb',
        tables: [
          table('Comps', [
            {
              'CompNo': 1,
              'CompName': 'Hi-start Open',
              'GSCompClass': 'F3L',
              'CompDate': '06/14/26 00:00:00',
              'Drop1AtRound': 99,
            },
          ]),
          table('CompPilots', [
            {'CompNo': 1, 'PilotNo': 1},
          ]),
          table('Pilots', [
            {'PilotNo': 1, 'FirstName': 'Ada', 'LastName': 'Lovelace'},
          ]),
          table('Dur', [
            {'CompNo': 1, 'durTargetTime': 360, 'DurPointsPerSecond': 2},
          ]),
          table('Scores', [
            {
              'CompNo': 1,
              'TaskNo': 1,
              'RoundNo': 1,
              'GroupNo': 1,
              'ReFlightNo': 0,
              'PilotNo': 1,
              'SeqNo': 1,
              'OriginalRoundNo': 1,
              'Updated': 'True',
              'Time1Mins': 555,
              'Landing': 96,
              'RawScore': 806,
            },
          ]),
        ],
      ),
    );
    expect(
      find.textContaining(l10n.competitionImportWarningWorkingTime),
      findsOneWidget,
    );
    expect(
      find.textContaining(l10n.competitionImportWarningDrops),
      findsOneWidget,
    );
    expect(
      find.textContaining(l10n.competitionImportWarningOther(1)),
      findsNothing,
    );
    await tester.tap(key('competition-import-row-1'));
    await tester.pump();
    expect(controller.chosen, {1});
  });

```

## Step 6: documents

```bash
dart run .dart_tool/apply_plan.dart plan/implementation/f3l-f5l/1268-gliderscore-import.md 6
npx prettier --write docs/import-competitions-from-gliderscore.md docs/adr/0006-gliderscore-import-persistence.md packages/soar_score_core/test/fixtures/gliderscore/README.md plan/research/gliderscore-mdb-import/mapping-plan.md
npx prettier --check "**/*.md"
```

Expected: `11 changes` and `All matched files use Prettier code style!`. If the check names a file that is not one of the four above, leave that file alone and name it in the pull request (`docs/releasing.md` failed this check before F3L and F5L were started).

#### Edit `docs/import-competitions-from-gliderscore.md`

Find:

```text
- Every scored flight: time, launch height, landing, penalty and motor restart.
  Each becomes
```

Replace with:

```text
- Every scored flight: time, launch height, landing, penalty and motor restart
  (F3L and F5L have no launch height or motor restart). Each becomes
```

Find:

```text
## What the warnings mean

- _Teams are named Team 1, Team 2…_: GliderScore has no team names.
```

Replace with:

```text
## F3L and F5L

These two classes were added from the FAI rules and a competition built by hand.
They have not been checked yet against a competition that was flown and scored
in GliderScore, so compare the results with your own before you rely on them.

- GliderScore records no working time for them. The contest uses the FAI working
  time of 9:00. A competition with a target time above 9:00 is not imported,
  because its settings do not fit together, and neither is one with a flight of
  9:00 or longer.
- GliderScore does not record why a flight scored zero. A late landing, a landing
  out of bounds or a failed launch limiter check is imported as the time and
  landing GliderScore holds, without the reason.
- A penalty is taken off the pilot's total, as in GliderScore, not off the
  flight.

## What the warnings mean

- _GliderScore records no working time for this class_: see _F3L and F5L_ above.
- _The dropped rounds of this competition differ from the FAI rule_: the rules
  drop the lowest round once five rounds are complete in F3L, or six in F5L. The
  contest keeps what GliderScore was set to.
- _Teams are named Team 1, Team 2…_: GliderScore has no team names.
```

Find:

```text
- **F5J** competitions can be imported.
```

Replace with:

```text
- **F5J**, **F3L** and **F5L** competitions can be imported.
```

Find:

```text
- **F3B**, **F3K**, **F3L**, **F5B**, **F5L**, speed and electric classes are
  not supported by Soar Score.
```

Replace with:

```text
- **F3B**, **F3K**, **F5B**, speed and electric classes are not supported by Soar
  Score.
```

#### Edit `docs/adr/0006-gliderscore-import-persistence.md`

Find:

```text
## Rejected options
```

Replace with:

```text
## Amendment 3: F3L and F5L (#1268)

Both classes use the restore of amendment 2 with their own `ClassMapper` and `ClassScoreMapper` (`glider_score_res_mapping.dart`). What differs from F5J:

- **Working time.** GliderScore scores both classes as a general duration contest, with a target time and no working time. The mapper writes the FAI working time of 540 s and always warns (`working_time_assumed`). A target time above it blocks the competition (`config_invalid`); the import does not guess a longer working time.
- **Dropped rounds.** The contest keeps GliderScore's setting. When it differs from the system profile's (`[5]` for F3L, `[6]` for F5L), including no drop at all, the list says so (`drops_differ_from_rules`).
- **Landing.** Values can have a fraction (0.2 m), so landing values are `num`; a whole value stays an `int`, and the content hash of an F5J competition does not change. The candidates are `resStandard`, `resDistance`, then `resStandard` chosen by the points awarded (a scorer who typed centimetres), then the competition's own table.
- **Penalty.** For classes other than F5J, GliderScore's `Penalty` does not lower `RawScore`. It is `cumulative_penalty`, taken off the total.
- **Zero reasons.** GliderScore has no late landing, out of bounds or limiter flag. The recorded values are imported and no reason is made up.
- **`FlightScoreDeduction`** has no known meaning in these classes. A value other than 0 refuses the competition (`deduction_not_supported`).

No scored F3L or F5L competition from GliderScore was available. The mapping is tested with a competition built by hand (`res_synthetic.json`); the comparison gate protects a real one, and #1268 stays open until one of each class has been compared.

## Rejected options
```

#### Edit `packages/soar_score_core/test/fixtures/gliderscore/README.md`

Find:

```text
20 (F3J) and 40 (F5L) as skipped classes,
```

Replace with:

```text
20 (F3J, a skipped class) and 40 (F5L, nothing scored),
```

Find:

```text
**Size ceiling:** all snapshots together
```

Replace with:

```text
### Synthetic F3L and F5L snapshot (#1268)

`res_synthetic.json` is **built by hand from the FAI rules. GliderScore did not make or score it**, and its `synthetic` key says so. It shows that the import follows the rules documents, not that Soar Score agrees with GliderScore. It does not meet the acceptance criterion of #1268: an anonymised real contest of each class does.

- **9401** (F3L, target 6:00): two rounds of six pilots, landings in metres (table 2), over-target times, a zero, a penalty of 100, no dropped round.
- **9402** (F5L, target 6:30): two rounds of four pilots, landings in points (table 3), group scores with one decimal, a penalty of 30, dropped round after 6.
- **9403** (F3L, target 10:00): blocked, because the target is above the assumed working time of 9:00.

**Size ceiling:** all snapshots together
```

#### Edit `plan/research/gliderscore-mdb-import/mapping-plan.md`

Find:

```text
| `F3L`         | — (no table data needed) |
```

Replace with:

```text
| `F3L`         | F3L                      |
```

Find:

```text
F3L data not needed by the current app (profile representable but not implemented); comp listed in warnings, not created
```

Replace with:

```text
Imported since #1268 (ADR 0006, amendment 3); working time assumed
```

Find:

```text
| `F5L`         | — (no equivalent)        |
```

Replace with:

```text
| `F5L`         | F5L                      |
```

Find:

```text
New in the analysed file (one comp, no scored rows); no Soar profile; comp listed in warnings, not created
```

Replace with:

```text
Imported since #1268 (ADR 0006, amendment 3); working time assumed
```

## Step 7: final checks

```bash
melos analyze --fatal-infos
melos test --scope="soar_score_core" --scope="soar_score_data" --scope="soar_score_server" -c 2
melos test --scope="soar_score_contest"
```

If `melos` is not on the PATH, use `dart run melos` in its place. Expected: no analysis issues and no failed test, with one exception on Windows: `test/sync/sync_payload_contract_test.dart` in `packages/soar_score_core` can fail with `\r` in every line of its message. That comes from Windows line endings; leave the file alone. If another test fails, run it on `feature/f3l-f5l` in a clean checkout before you decide that it was already failing, and report it.

PostgreSQL, if Docker is running:

```bash
./scripts/test-postgres.sh -- test/repositories
```

Expected: `postgres tests PASSED`. If Docker is missing or not running, do not install or start anything; write "PostgreSQL not run locally" in the pull request. CI runs these tests.

Restore the files listed in [Before you start](#before-you-start), then run `git status --short`. Expected: these files and no others.

```text
apps/soar_score_contest/lib/l10n/ (app_localizations.dart and 5 languages, arb/arb_en_import_2.arb, 5 intl_*.arb)
apps/soar_score_contest/lib/l10n_cache/ (arb/arb_en_import_2.arb, and 2 files for each of de, es, fr, it)
apps/soar_score_contest/lib/widgets/competition_import/competition_import_dialog.dart
apps/soar_score_contest/test/widgets/competition_import/competition_import_dialog_test.dart
docs/adr/0006-gliderscore-import-persistence.md
docs/import-competitions-from-gliderscore.md
packages/soar_score_core/lib/models/imports/contest_import_draft.dart
packages/soar_score_core/lib/models/imports/restore_plan.dart
packages/soar_score_core/lib/services/glider_score_contest_mapper.dart
packages/soar_score_core/lib/services/glider_score_draw_mapper.dart
packages/soar_score_core/lib/services/glider_score_landing.dart (new)
packages/soar_score_core/lib/services/glider_score_res_mapping.dart (new)
packages/soar_score_core/lib/services/glider_score_restore_mapper.dart
packages/soar_score_core/lib/services/glider_score_score_mapping.dart
packages/soar_score_core/lib/services/services.dart
packages/soar_score_core/test/fixtures/gliderscore/README.md
packages/soar_score_core/test/fixtures/gliderscore/res_synthetic.json (new)
packages/soar_score_core/test/fixtures/gliderscore_fixtures_test.dart
packages/soar_score_core/test/services/glider_score_contest_mapper_test.dart
packages/soar_score_core/test/services/glider_score_res_mapping_test.dart (new)
packages/soar_score_core/tool/gs_compare.dart
packages/soar_score_data/lib/repositories/contest_import_repository.dart
packages/soar_score_data/test/repositories/contest_import_restore_repository_test.dart
plan/research/gliderscore-mdb-import/mapping-plan.md
```

Do not commit anything under `graphify-out/`. Restore it if a hook changed it.

## Step 8: commit and pull request

Make three commits. End each message with the attribution lines your own session gives you.

1. `feat(core): map F3L and F5L competitions from GliderScore`: `packages/`, without the fixture `README.md`.
2. `feat(contest): show what an F3L or F5L import assumed`: `apps/`.
3. `docs: describe the F3L and F5L import`: every `.md` file.

Open the pull request against `feature/f3l-f5l`, not `master`:

- **Title:** `feat(import): import F3L and F5L competitions from GliderScore`
- **Body:** what changed; that the 9:00 working time is assumed and shown; that a target above 9:00 blocks a competition; that the fixture is made by hand and **the acceptance criterion of #1268 is not met yet**; that the large diffs in `lib/l10n` and `lib/l10n_cache` are new order from the generator, with two new strings; whether PostgreSQL ran locally; the checks you ran.
- Write "Part of #1268 and #1258". Do **not** write "Closes", "Fixes" or "Implements #1268": the ticket stays open.

CI runs on pull requests to `feature/**`. Wait for it and report the result.

## When a real file arrives

Not part of this pull request. It needs a scored contest of each class, and permission from its owner. The file itself and the names in it never go into the repository, an issue or a pull request.

1. **Mike:** import the file with the Windows app from `feature/f3l-f5l`, into a new local database. The import compares every raw score with GliderScore and keeps nothing when one differs. "Imported" is therefore proof for the raw scores. If it is refused, write down the round, group and pilot number.
2. **Mike:** compare the group scores, totals and places of a few pilots with GliderScore's own report. Different totals are expected if the dropped rounds or penalties differ; write down which.
3. **An agent (Opus, high reasoning):** add the competitions to `scripts/scrub_gliderscore_pilots.dart`, make an anonymised fixture of each class, add it to `gliderscore_fixtures_test.dart` and to the loop "synthetic $type comp $comp is restored and matches" in the data package. Stay under the size limit of 900 KB for all fixtures.
4. Record the result in #1268 and #1267, remove the first paragraph under "F3L and F5L" in `docs/import-competitions-from-gliderscore.md` and the last paragraph of amendment 3 in ADR 0006, and close #1268.

Look first at these places if a score differs. They are assumptions that no file has confirmed:

- Times with decimals while group scores have none. GliderScore rounds the raw score to the decimals of the group score; Soar Score does not.
- A flight with a landing and no time. GliderScore counts the landing; the import does the same.
- A flight more than twice the target long, with a landing.
- A penalty that GliderScore took off the raw score.

## Stop and report

Stop, change nothing more and report when:

- a check in "Before you start" differs;
- the script reports a problem the first time a step runs;
- a file in `test/fixtures/gliderscore/expected/` changes, or a test of the F5J import fails;
- a new test fails. The code and the tests were run together before this plan was written, so a failure means that something else changed. Never change an expected number;
- the translator stops with a connection error.

## Mistakes to avoid

- Calling the synthetic fixture a GliderScore contest, or closing #1268 with it.
- Adding the strings to `arb_en_import_1.arb`. It is full, and `check_l10n.dart` fails.
- Running the translator without `--source_file`.
- Changing `_pinLandingTable` back to a default table for unknown names.
- Saying anywhere outside the import documents that F3L or F5L is supported. That waits for the release.

## Acceptance criteria

| Criterion                                                               | Where                                                                                                                |
| ----------------------------------------------------------------------- | -------------------------------------------------------------------------------------------------------------------- |
| Target time, points per second, dropped rounds and landing table mapped | `glider_score_res_mapping_test.dart`: groups "settings" and "landing table"                                          |
| 9:00 working time, and the report says so                               | "F3L: target, points per second and an assumed working time"; dialog test "an F3L competition says what was assumed" |
| A note when the dropped rounds differ from the FAI rule                 | "drops that differ from the rules are kept and reported"; the same dialog test                                       |
| The import document is up to date                                       | Step 6                                                                                                               |
| One anonymised fixture per class imports and recalculates               | **Not met.** Waits for a real file. Until then: "synthetic F3L comp 9401 …" and "synthetic F5L comp 9402 …"          |
| F5J imports do not change                                               | The files in `expected/` and every existing F5J test, without edits                                                  |

## Difficulty and model

**Low for the implementer, medium for the reviewer.** The script makes every change; the work is running it and comparing output.

- **Recommended: Haiku, low reasoning.**
- **Weakest point:** step 5, because of the translator and its large diff. If its output is not as described, use Sonnet with low reasoning for that step.
- **Reviewer:** Opus, high reasoning. Look at `glider_score_res_mapping.dart` and `glider_score_landing.dart`; the F5J behaviour moved into the second one.
- The part after a real file arrives is for Opus with high reasoning.

### What was tried before this plan was written

All edits and new files were applied with this plan's script to a copy of the repository at `1e2f7cd5`, after the changes of #1259 and #1260.

- **Analyzed and passed on SQLite:** `dart analyze` of the core and data packages, and of the app's `lib` and the import tests; in the core package `test/services`, `test/fixtures` and the GliderScore parity test; in the data package the restore tests and `test/exchange`; in the app the import and translation tests. The commands of steps 2 to 6 gave the output written there.
- **Not run:** PostgreSQL, the complete `melos test` of step 7, the end-to-end tests, and an import with the real Windows app.
- **Not known:** how a real scored F3L or F5L file behaves. A look at one GliderScore file showed one competition of each class, both without scores. The F3L one has a target time of 10:00, so this import would block it.
