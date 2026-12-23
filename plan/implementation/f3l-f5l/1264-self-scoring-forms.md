# Plan: #1264 Self-scoring forms for F3L and F5L

Ticket: [#1264](https://github.com/mikejr83/rc-soar-score/issues/1264), part of [#1258](https://github.com/mikejr83/rc-soar-score/issues/1258). Design: [ADR 0008](../../../docs/adr/0008-res-scoring-profiles.md). Rules: [f3l.md](../../business-requirements/disciplines/f3l.md) and [f5l.md](../../business-requirements/disciplines/f5l.md).

## Goal

A pilot or helper can enter, submit and review an F3L or F5L flight in the self-scoring app:

- "Over 30 seconds late" (both classes) and "Launch limiter invalid" (F5L) are switches in the entry form and the review form, and readable zero reasons in the results.
- Out of bounds says "outside the landing zone set by the contest director" for these classes, instead of 75 m.
- The time field explains what flying past the maximum flight time costs, and refuses a time of the working time or more.

|                 |                                                                |
| --------------- | -------------------------------------------------------------- |
| Branch          | `feat/f3l-f5l-1264-self-scoring-forms`                         |
| Branch from     | `feature/f3l-f5l`                                              |
| Pull request to | `feature/f3l-f5l`                                              |
| Depends on      | #1263, merged into `feature/f3l-f5l`                           |
| Next tickets    | #1265, and #1266 ([the contract](#contract-for-later-tickets)) |

### Out of scope

- **The end-to-end journey.** `AGENTS.md` of this app asks a UI pull request to extend the matching journey phase. #1266 has its own work item for that ("Add both classes to the self-scoring discipline phase") and needs the demo contests, so phase 10 stays as it is here. No existing label changes, so the journey still finds everything. Say this in the pull request.
- Forms of the other disciplines. Their texts and rules do not change.
- Public pages, `README.md` and `PRODUCT.md`.

## How to work through this plan

1. Do the steps in order. Each step has everything it needs.
2. All paths are relative to the repository root. Run a command from the repository root unless the step says otherwise. Commands are for Bash (Git Bash on Windows), unless a block says PowerShell.
3. Do not type the **Create** and **Edit** blocks. A script from step 1 applies all blocks of one step. It writes nothing unless every text to find occurs exactly once.
4. If the script prints `NOTHING WAS CHANGED. STOP AND REPORT.`, do that. Do not make the edit by hand.
5. Run the script once for each step. A second run of the same step reports an error, which is correct.
6. Do not change a test or an expected number to make a test pass.
7. Never edit `app_localizations.dart` or `app_localizations_en.dart` by hand. Step 3 generates them.

## Before you start

```bash
git status --short
git fetch origin
git switch -c feat/f3l-f5l-1264-self-scoring-forms feature/f3l-f5l
git grep -n "final double? workingTime;" -- packages/soar_score_api/lib/dto/participant_entry_dto.dart
git grep -n "overflight_gt_30s" -- apps/soar_score_self_score
flutter --version
```

Expected, in order: nothing; no error from the next two; one line; nothing; `Flutter 3.50.` and a last number.

**Stop and report** if any of these differs.

```bash
flutter pub get
git checkout -- pubspec.lock apps/soar_score_contest/windows/flutter apps/soar_score_self_score/lib/l10n
git status --short
```

Expected: nothing.

**From step 3 on, never restore `apps/soar_score_self_score/lib/l10n`.** It then holds your own changes. Restore only these when they show up in `git status`:

```bash
git checkout -- pubspec.lock apps/soar_score_contest/windows/flutter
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

## Step 2: the models

```bash
dart run .dart_tool/apply_plan.dart plan/implementation/f3l-f5l/1264-self-scoring-forms.md "Step 2"
```

Expected last line: `20 blocks applied to 5 files.`

There is no check here. Step 4 completes the change.

#### Edit `apps/soar_score_self_score/lib/models/entry_context.dart`

Find:

```dart
    this.timeDecimals,
    required this.landingTable,
```

Replace with:

```dart
    this.timeDecimals,
    this.targetTime,
    this.workingTime,
    required this.landingTable,
```

Find:

```dart
  final int? timeDecimals;

```

Replace with:

```dart
  final int? timeDecimals;

  /// The maximum flight time in seconds, past which each second loses points.
  /// Null when the discipline has none, or the server does not name it.
  final double? targetTime;

  /// The working time in seconds, which a flown time must stay below. Null
  /// when the server does not name it.
  final double? workingTime;

```

Find:

```dart
  /// disciplines it scores (F5J, F3J, ALES and Thermal Duration).
```

Replace with:

```dart
  /// disciplines it scores (F5J, F3J, ALES, Thermal Duration, F3L and F5L).
```

Find:

```dart
    'overflight_gt_one_min',
    'flight_penalty',
```

Replace with:

```dart
    'overflight_gt_one_min',
    'overflight_gt_30s',
    'limiter_invalid',
    'flight_penalty',
```

Find:

```dart
  /// Whether a late landing can be recorded (F5J, F3J).
```

Replace with:

```dart
  /// Whether a late landing can be recorded (F5J, F3J, F3L, F5L).
```

Find:

```dart
  bool get hasOverflight => _asked.contains('overflight_gt_one_min');
```

Replace with:

```dart
  bool get hasOverflight => _asked.contains('overflight_gt_one_min');

  /// Whether a landing more than 30 seconds after the working time can be
  /// marked (F3L, F5L).
  bool get hasOver30Late => _asked.contains('overflight_gt_30s');

  /// Whether an invalid launch limiter can be marked (F5L).
  bool get hasLimiterInvalid => _asked.contains('limiter_invalid');

  /// Whether out of bounds means outside a landing zone the contest director
  /// sets, instead of 75 m from the marker. These are the classes that allow
  /// a landing up to 30 seconds late (F3L, F5L).
  bool get usesLandingZone => hasOver30Late;
```

#### Edit `apps/soar_score_self_score/lib/data/api_self_score_repository.dart`

Find:

```dart
      ].firstOrNull,
      landingTable: [
```

Replace with:

```dart
      ].firstOrNull,
      targetTime: entry.targetTime,
      workingTime: entry.workingTime,
      landingTable: [
```

#### Edit `apps/soar_score_self_score/lib/services/score_components.dart`

Find:

```dart
/// F5J, F3J, ALES and Thermal Duration (a flag a discipline does not have is
/// simply never set).
```

Replace with:

```dart
/// F5J, F3J, ALES, Thermal Duration, F3L and F5L (a flag a discipline does not
/// have is simply never set).
```

Find:

```dart
  bool overflight = false,
```

Replace with:

```dart
  bool overflight = false,
  bool over30Late = false,
  bool limiterInvalid = false,
```

Find:

```dart
    out['overflight_gt_one_min'] = true;
```

Replace with:

```dart
    out['overflight_gt_one_min'] = true;
  } else if (over30Late) {
    out['overflight_gt_30s'] = true;
  } else if (limiterInvalid) {
    out['limiter_invalid'] = true;
```

#### Edit `apps/soar_score_self_score/lib/services/score_values.dart`

Find:

```dart
    this.overflight = false,
```

Replace with:

```dart
    this.overflight = false,
    this.over30Late = false,
    this.limiterInvalid = false,
```

Find:

```dart
      overflight: components['overflight_gt_one_min'] == true,
```

Replace with:

```dart
      overflight: components['overflight_gt_one_min'] == true,
      over30Late: components['overflight_gt_30s'] == true,
      limiterInvalid: components['limiter_invalid'] == true,
```

Find:

```dart
  final bool overflight;
```

Replace with:

```dart
  final bool overflight;
  final bool over30Late;
  final bool limiterInvalid;
```

Find:

```dart
    overflight: overflight,
```

Replace with:

```dart
    overflight: overflight,
    over30Late: over30Late,
    limiterInvalid: limiterInvalid,
```

Find:

```dart
      other.overflight == overflight &&
```

Replace with:

```dart
      other.overflight == overflight &&
      other.over30Late == over30Late &&
      other.limiterInvalid == limiterInvalid &&
```

Find:

```dart
    noAltitude,
    overflight,
    penalty,
```

Replace with:

```dart
    noAltitude,
    overflight,
    over30Late,
    limiterInvalid,
    penalty,
```

#### Edit `apps/soar_score_self_score/lib/session/score_draft_store.dart`

Find:

```dart
    this.overflight = false,
```

Replace with:

```dart
    this.overflight = false,
    this.over30Late = false,
    this.limiterInvalid = false,
```

Find:

```dart
    overflight: json['overflight'] as bool? ?? false,
```

Replace with:

```dart
    overflight: json['overflight'] as bool? ?? false,
    over30Late: json['over30Late'] as bool? ?? false,
    limiterInvalid: json['limiterInvalid'] as bool? ?? false,
```

Find:

```dart
  final bool overflight;
```

Replace with:

```dart
  final bool overflight;
  final bool over30Late;
  final bool limiterInvalid;
```

Find:

```dart
    'overflight': overflight,
```

Replace with:

```dart
    'overflight': overflight,
    'over30Late': over30Late,
    'limiterInvalid': limiterInvalid,
```

## Step 3: the texts

This app has one language, English, in `lib/l10n/app_en.arb`. It needs no translation, no translation cache and no secret; the translation workflow of the contest app does not apply. Nothing stays untranslated.

```bash
dart run .dart_tool/apply_plan.dart plan/implementation/f3l-f5l/1264-self-scoring-forms.md "Step 3"
```

Expected last line: `2 blocks applied to 1 files.`

Generate the Dart files. This works offline:

```bash
(cd apps/soar_score_self_score && flutter gen-l10n && dart format lib/l10n)
git diff --stat -- apps/soar_score_self_score/lib/l10n
```

Expected: three changed files, `app_en.arb`, `app_localizations.dart` and `app_localizations_en.dart`. In `app_localizations.dart` a few lines about `GlobalMaterialLocalizations` can change too: the committed copy comes from an earlier Flutter release. Keep that change.

#### Edit `apps/soar_score_self_score/lib/l10n/app_en.arb`

Find:

```text
    "description": "Zero reason: the flight overran the window by more than a minute. Follows 'Zero: '."
  },
```

Replace with:

```text
    "description": "Zero reason: the flight overran the window by more than a minute. Follows 'Zero: '."
  },
  "zeroReasonOver30Late": "over 30 seconds late",
  "@zeroReasonOver30Late": {
    "description": "Zero reason of F3L and F5L: the model landed more than 30 seconds after the working time ended. Follows 'Zero: '."
  },
  "zeroReasonLimiterInvalid": "launch limiter invalid",
  "@zeroReasonLimiterInvalid": {
    "description": "Zero reason of F5L: the launch limiter was not set as the rules require. Follows 'Zero: '."
  },
```

Find:

```text
    "description": "Shown under the over-flight switch, and in the refusal banner, when the server refused a score because its time is over the target by more than a minute and over-flight is off."
  }
```

Replace with:

```text
    "description": "Shown under the over-flight switch, and in the refusal banner, when the server refused a score because its time is over the target by more than a minute and over-flight is off."
  },
  "entryTimeMaximum": "Maximum flight time {maximum}: each second over it is taken off.",
  "@entryTimeMaximum": {
    "description": "Follows the hint on how to type a time on the entry and review forms of F3L and F5L, while no time is typed. The placeholder is the maximum flight time as minutes and seconds.",
    "placeholders": {
      "maximum": {
        "type": "String"
      }
    }
  },
  "entryTimePastMaximum": "Past the maximum flight time of {maximum}, so it counts as {counted}.",
  "@entryTimePastMaximum": {
    "description": "Follows \"Reads as 6:05.\" on the entry and review forms of F3L and F5L when the typed time is over the maximum flight time: each second over is taken off the maximum. The placeholders are times as minutes and seconds.",
    "placeholders": {
      "maximum": {
        "type": "String"
      },
      "counted": {
        "type": "String"
      }
    }
  },
  "entryTimeNotUnderWorkingTime": "The time must be under the working time of {time}.",
  "@entryTimeNotUnderWorkingTime": {
    "description": "Error under the time-flown field of F3L and F5L when the typed time is the working time or more. The placeholder is the working time as minutes and seconds.",
    "placeholders": {
      "time": {
        "type": "String"
      }
    }
  },
  "entryLateLandingHint": "Landed up to 30 seconds after the working time ended. The flight time counts; the landing scores zero.",
  "@entryLateLandingHint": {
    "description": "Explanation under the late landing switch of F3L and F5L."
  },
  "entryOutOfBoundsZoneHint": "Landed outside the landing zone set by the contest director. The flight scores zero.",
  "@entryOutOfBoundsZoneHint": {
    "description": "Explanation under the out of bounds switch of F3L and F5L, where the director sets the landing zone."
  },
  "entryOver30LateLabel": "Over 30 seconds late",
  "@entryOver30LateLabel": {
    "description": "Switch on the score entry and review forms of F3L and F5L: the model landed more than 30 seconds after the working time ended."
  },
  "entryOver30LateHint": "Landed more than 30 seconds after the working time ended. The flight scores zero.",
  "@entryOver30LateHint": {
    "description": "Explanation under the over 30 seconds late switch."
  },
  "entryLimiterInvalidLabel": "Launch limiter invalid",
  "@entryLimiterInvalidLabel": {
    "description": "Switch on the score entry and review forms of F5L: the launch limiter (the logger that stops the motor) was not set as the rules require."
  },
  "entryLimiterInvalidHint": "The launch limiter was not set as the rules require. The flight scores zero.",
  "@entryLimiterInvalidHint": {
    "description": "Explanation under the launch limiter invalid switch."
  }
```

## Step 4: the forms

```bash
dart run .dart_tool/apply_plan.dart plan/implementation/f3l-f5l/1264-self-scoring-forms.md "Step 4"
```

Expected last line: `39 blocks applied to 4 files.`

```bash
(cd apps/soar_score_self_score && dart format lib && flutter analyze --fatal-infos)
```

Expected: `0 changed` and `No issues found!`

#### Edit `apps/soar_score_self_score/lib/l10n/zero_reason_label.dart`

Find:

```dart
    'overflight_gt_one_min' => l10n.zeroReasonOverflight,
```

Replace with:

```dart
    'overflight_gt_one_min' => l10n.zeroReasonOverflight,
    'overflight_gt_30s' => l10n.zeroReasonOver30Late,
    'limiter_invalid' => l10n.zeroReasonLimiterInvalid,
```

#### Edit `apps/soar_score_self_score/lib/widgets/entry/time_hint.dart`

Find:

```dart
/// precision, or how the typed time reads once it is valid.
```

Replace with:

```dart
/// precision, or how the typed time reads once it is valid. With a [maximum]
/// flight time it also says what flying past it costs.
```

Find:

```dart
  required double? seconds,
}) {
  if (seconds != null) {
    return l10n.entryTimeReadsAs(
      FlightTimeInput.format(seconds, decimals: decimals),
    );
  }
  if (decimals == 0) return l10n.entryTimeHintWhole;
  final digits = '456'.substring(0, decimals);
  final read = '6:30.$digits';
  return l10n.entryTimeHintDecimals('630.$digits', read);
}
```

Replace with:

```dart
  required double? seconds,
  double? maximum,
}) {
  String text(double value) =>
      FlightTimeInput.format(value, decimals: decimals);
  if (seconds != null) {
    final readsAs = l10n.entryTimeReadsAs(text(seconds));
    if (maximum == null || seconds <= maximum) return readsAs;
    // Each second over the maximum is taken off it, never below zero.
    final counted = max(0.0, 2 * maximum - seconds);
    return '$readsAs ${l10n.entryTimePastMaximum(text(maximum), text(counted))}';
  }
  final String howToType;
  if (decimals == 0) {
    howToType = l10n.entryTimeHintWhole;
  } else {
    final digits = '456'.substring(0, decimals);
    howToType = l10n.entryTimeHintDecimals('630.$digits', '6:30.$digits');
  }
  return maximum == null
      ? howToType
      : '$howToType ${l10n.entryTimeMaximum(text(maximum))}';
}

/// Why a typed time cannot be sent although it reads as one: it is not under
/// the [workingTime]. Null when it is, or when either is not known.
String? workingTimeError(
  AppLocalizations l10n, {
  required double? seconds,
  required double? workingTime,
}) => seconds == null || workingTime == null || seconds < workingTime
    ? null
    : l10n.entryTimeNotUnderWorkingTime(
        FlightTimeInput.format(workingTime, decimals: 3),
      );
```

Find:

```dart
import '../../l10n/app_localizations.dart';
```

Replace with:

```dart
import 'dart:math';

import '../../l10n/app_localizations.dart';
```

#### Edit `apps/soar_score_self_score/lib/widgets/entry/score_entry_form.dart`

Find:

```dart
/// The score entry form for one flight of F5J, F3J, ALES or Thermal Duration;
/// the fields shown follow what the server asks for. Submit is final: the form then
/// becomes read-only and the button goes away.
```

Replace with:

```dart
/// The score entry form for one flight of F5J, F3J, ALES, Thermal Duration, F3L
/// or F5L; the fields shown follow what the server asks for. Submit is final: the
/// form then becomes read-only and the button goes away.
```

Find:

```dart
    _overflight = draft.overflight;
```

Replace with:

```dart
    _overflight = draft.overflight;
    _over30Late = draft.over30Late;
    _limiterInvalid = draft.limiterInvalid;
```

Find:

```dart
    _overflight = c['overflight_gt_one_min'] == true;
```

Replace with:

```dart
    _overflight = c['overflight_gt_one_min'] == true;
    _over30Late = c['overflight_gt_30s'] == true;
    _limiterInvalid = c['limiter_invalid'] == true;
```

Find:

```dart
        overflight: _overflight,
        pending: _pending,
```

Replace with:

```dart
        overflight: _overflight,
        over30Late: _over30Late,
        limiterInvalid: _limiterInvalid,
        pending: _pending,
```

Find:

```dart
  /// Out of bounds, motor restart, over-flight and no altitude recorded each
  /// score the flight as zero, so time, height and landing are cleared and
  /// disabled.
```

Replace with:

```dart
  /// Out of bounds, motor restart, over-flight, a landing over 30 seconds late,
  /// an invalid launch limiter and no altitude recorded each score the flight as
  /// zero, so time, height and landing are cleared and disabled.
```

Find:

```dart
    if (_overflight) 'over-flight of more than one minute',
```

Replace with:

```dart
    if (_overflight) 'over-flight of more than one minute',
    if (_over30Late) AppLocalizations.of(context).zeroReasonOver30Late,
    if (_limiterInvalid) AppLocalizations.of(context).zeroReasonLimiterInvalid,
```

Find:

```dart
    overflight: _overflight,
    penalty: _penaltyValue,
```

Replace with:

```dart
    overflight: _overflight,
    over30Late: _over30Late,
    limiterInvalid: _limiterInvalid,
    penalty: _penaltyValue,
```

Find:

```dart
    final timeError = _timeInput.error;
    final timeSeconds = _timeInput.seconds;
    final l10n = AppLocalizations.of(context);
```

Replace with:

```dart
    final timeSeconds = _timeInput.seconds;
    final l10n = AppLocalizations.of(context);
    // A stored score is only shown, so it is never called wrong.
    final timeError =
        _timeInput.error ??
        (_submitted
            ? null
            : workingTimeError(
                l10n,
                seconds: timeSeconds,
                workingTime: widget.data.workingTime,
              ));
```

Find:

```dart
  bool _overflight = false;
```

Replace with:

```dart
  bool _overflight = false;
  bool _over30Late = false;
  bool _limiterInvalid = false;
```

Find:

```dart
      _outOfBounds || _motorRestart || _noAltitude || _overflight;
```

Replace with:

```dart
      _outOfBounds ||
      _motorRestart ||
      _noAltitude ||
      _overflight ||
      _over30Late ||
      _limiterInvalid;
```

Find:

```dart
    if (!_timeInput.isValid) return false;
```

Replace with:

```dart
    if (!_timeInput.isValid || !_underWorkingTime) return false;
```

Find:

```dart
  int get _decimals => widget.data.timeDecimalPlaces;
```

Replace with:

```dart
  int get _decimals => widget.data.timeDecimalPlaces;

  /// Whether the typed time is under the working time, when the server names
  /// one; a time of the working time or more is refused.
  bool get _underWorkingTime =>
      (_timeInput.seconds ?? 0) < (widget.data.workingTime ?? double.infinity);
```

Find:

```dart
    bool? overflight,
  }) {
```

Replace with:

```dart
    bool? overflight,
    bool? over30Late,
    bool? limiterInvalid,
  }) {
```

Find:

```dart
      if (outOfBounds ?? motorRestart ?? noAltitude ?? overflight ?? false) {
```

Replace with:

```dart
      if (outOfBounds ??
          motorRestart ??
          noAltitude ??
          overflight ??
          over30Late ??
          limiterInvalid ??
          false) {
```

Find:

```dart
        _overflight = false;

```

Replace with:

```dart
        _overflight = false;
        _over30Late = false;
        _limiterInvalid = false;

```

Find:

```dart
      _overflight = overflight ?? _overflight;
```

Replace with:

```dart
      _overflight = overflight ?? _overflight;
      _over30Late = over30Late ?? _over30Late;
      _limiterInvalid = limiterInvalid ?? _limiterInvalid;
```

Find:

```dart
          hint: timeFlownHint(l10n, decimals: _decimals, seconds: timeSeconds),
```

Replace with:

```dart
          hint: timeFlownHint(
            l10n,
            decimals: _decimals,
            seconds: timeSeconds,
            maximum: widget.data.targetTime,
          ),
```

Find:

```dart
            label: 'Late landing',
```

Replace with:

```dart
            label: 'Late landing',
            hint: widget.data.usesLandingZone
                ? l10n.entryLateLandingHint
                : null,
```

Find:

```dart
            hint: 'Landed more than 75 m from the marker.',
```

Replace with:

```dart
            hint: widget.data.usesLandingZone
                ? l10n.entryOutOfBoundsZoneHint
                : 'Landed more than 75 m from the marker.',
```

Find:

```dart
        if (widget.data.hasNoAltitude)
```

Replace with:

```dart
        if (widget.data.hasOver30Late)
          EntryToggleRow(
            label: l10n.entryOver30LateLabel,
            hint: l10n.entryOver30LateHint,
            value: _over30Late,
            onChanged: editable
                ? (value) => _setZeroing(over30Late: value)
                : null,
          ),
        if (widget.data.hasLimiterInvalid)
          EntryToggleRow(
            label: l10n.entryLimiterInvalidLabel,
            hint: l10n.entryLimiterInvalidHint,
            value: _limiterInvalid,
            onChanged: editable
                ? (value) => _setZeroing(limiterInvalid: value)
                : null,
          ),
        if (widget.data.hasNoAltitude)
```

#### Edit `apps/soar_score_self_score/lib/widgets/review/review_form.dart`

Find:

```dart
    _overflight = values.overflight;
```

Replace with:

```dart
    _overflight = values.overflight;
    _over30Late = values.over30Late;
    _limiterInvalid = values.limiterInvalid;
```

Find:

```dart
    overflight: _overflight,
    penalty: _penaltyValue ?? 0,
```

Replace with:

```dart
    overflight: _overflight,
    over30Late: _over30Late,
    limiterInvalid: _limiterInvalid,
    penalty: _penaltyValue ?? 0,
```

Find:

```dart
          errorText: editable ? _timeInput.error : null,
```

Replace with:

```dart
          errorText: editable
              ? _timeInput.error ??
                    workingTimeError(
                      l10n,
                      seconds: timeSeconds,
                      workingTime: widget.data.workingTime,
                    )
              : null,
```

Find:

```dart
  bool _overflight = false;
```

Replace with:

```dart
  bool _overflight = false;
  bool _over30Late = false;
  bool _limiterInvalid = false;
```

Find:

```dart
      _outOfBounds || _motorRestart || _noAltitude || _overflight;
```

Replace with:

```dart
      _outOfBounds ||
      _motorRestart ||
      _noAltitude ||
      _overflight ||
      _over30Late ||
      _limiterInvalid;
```

Find:

```dart
    if (!_timeInput.isValid) return false;
```

Replace with:

```dart
    if (!_timeInput.isValid || !_underWorkingTime) return false;
```

Find:

```dart
  int get _decimals => widget.data.timeDecimalPlaces;
```

Replace with:

```dart
  int get _decimals => widget.data.timeDecimalPlaces;

  /// Whether the typed time is under the working time, when the server names
  /// one; a time of the working time or more is refused.
  bool get _underWorkingTime =>
      (_timeInput.seconds ?? 0) < (widget.data.workingTime ?? double.infinity);
```

Find:

```dart
    bool? overflight,
  }) {
```

Replace with:

```dart
    bool? overflight,
    bool? over30Late,
    bool? limiterInvalid,
  }) {
```

Find:

```dart
      if (outOfBounds ?? motorRestart ?? noAltitude ?? overflight ?? false) {
```

Replace with:

```dart
      if (outOfBounds ??
          motorRestart ??
          noAltitude ??
          overflight ??
          over30Late ??
          limiterInvalid ??
          false) {
```

Find:

```dart
        _overflight = false;

```

Replace with:

```dart
        _overflight = false;
        _over30Late = false;
        _limiterInvalid = false;

```

Find:

```dart
      _overflight = overflight ?? _overflight;
```

Replace with:

```dart
      _overflight = overflight ?? _overflight;
      _over30Late = over30Late ?? _over30Late;
      _limiterInvalid = limiterInvalid ?? _limiterInvalid;
```

Find:

```dart
          hint: timeFlownHint(l10n, decimals: _decimals, seconds: timeSeconds),
```

Replace with:

```dart
          hint: timeFlownHint(
            l10n,
            decimals: _decimals,
            seconds: timeSeconds,
            maximum: widget.data.targetTime,
          ),
```

Find:

```dart
            label: 'Late landing',
```

Replace with:

```dart
            label: 'Late landing',
            hint: widget.data.usesLandingZone
                ? l10n.entryLateLandingHint
                : null,
```

Find:

```dart
            hint: 'Landed more than 75 m from the marker.',
```

Replace with:

```dart
            hint: widget.data.usesLandingZone
                ? l10n.entryOutOfBoundsZoneHint
                : 'Landed more than 75 m from the marker.',
```

Find:

```dart
        if (widget.data.hasNoAltitude)
```

Replace with:

```dart
        if (widget.data.hasOver30Late)
          EntryToggleRow(
            label: l10n.entryOver30LateLabel,
            hint: l10n.entryOver30LateHint,
            changed: changed((a, b) => a.over30Late != b.over30Late),
            value: _over30Late,
            onChanged: editable
                ? (value) => _setZeroing(over30Late: value)
                : null,
          ),
        if (widget.data.hasLimiterInvalid)
          EntryToggleRow(
            label: l10n.entryLimiterInvalidLabel,
            hint: l10n.entryLimiterInvalidHint,
            changed: changed((a, b) => a.limiterInvalid != b.limiterInvalid),
            value: _limiterInvalid,
            onChanged: editable
                ? (value) => _setZeroing(limiterInvalid: value)
                : null,
          ),
        if (widget.data.hasNoAltitude)
```

## Step 5: the tests

```bash
dart run .dart_tool/apply_plan.dart plan/implementation/f3l-f5l/1264-self-scoring-forms.md "Step 5"
```

Expected last line: `11 blocks applied to 4 files.`

```bash
(cd apps/soar_score_self_score && dart format test && flutter analyze --fatal-infos && flutter test)
```

Expected: `0 changed`, `No issues found!` and `All tests passed!` (499 tests when this plan was written; more is fine).

What the tests check, with the numbers:

| Input                                            | Expected                                                                            |
| ------------------------------------------------ | ----------------------------------------------------------------------------------- |
| F3L, no time                                     | "Maximum flight time 6:00: each second over it is taken off." after the typing hint |
| F3L, `600`                                       | "Reads as 6:00."                                                                    |
| F3L, `604`                                       | counts as 5:56 (720 − 364 = 356 seconds)                                            |
| F3L, `730`                                       | counts as 4:30 (720 − 450 = 270 seconds)                                            |
| F5L, `637`                                       | counts as 6:23 (780 − 397 = 383 seconds)                                            |
| `900` (540 seconds)                              | "The time must be under the working time of 9:00." and Submit is off                |
| `859`                                            | no error, Submit is on                                                              |
| Each zero switch after a time and a late landing | time, late landing and the other zero go; only that one component is sent           |
| ALES, no time                                    | the old hint, unchanged                                                             |

#### Edit `apps/soar_score_self_score/test/entry_context_test.dart`

Find:

```dart
    test('no field list means the F5J form', () {
```

Replace with:

```dart
    test('the F3L and F5L fields are supported', () {
      const f3l = [
        'time_flown',
        'landing',
        'late_landing',
        'out_of_bounds',
        'overflight_gt_30s',
        'flight_penalty',
      ];
      final f3lContext = _context(fieldKeys: f3l);
      expect(f3lContext.formSupported, isTrue);
      expect(f3lContext.hasOver30Late, isTrue);
      expect(f3lContext.usesLandingZone, isTrue);
      expect(f3lContext.hasLimiterInvalid, isFalse);

      final f5lContext = _context(fieldKeys: [...f3l, 'limiter_invalid']);
      expect(f5lContext.formSupported, isTrue);
      expect(f5lContext.hasLimiterInvalid, isTrue);
      for (final context in [f3lContext, f5lContext]) {
        expect(context.hasLaunchHeight, isFalse);
        expect(context.hasMotorRestart, isFalse);
        expect(context.hasNoAltitude, isFalse);
        expect(context.hasOverflight, isFalse);
      }
    });

    test('no field list means the F5J form', () {
```

Find:

```dart
      expect(context.hasOverflight, isFalse);
    });

    test('an unknown field
```

Replace with:

```dart
      expect(context.hasOverflight, isFalse);
      expect(context.usesLandingZone, isFalse);
    });

    test('an unknown field
```

#### Edit `apps/soar_score_self_score/test/api_self_score_repository_test.dart`

Find:

```dart
    // F5J asks for every known field except the over-flight status, which
    // only ALES and Thermal Duration have.
    expect(
      entry.fieldKeys,
      containsAll(
        EntryContext.knownFieldKeys.difference({'overflight_gt_one_min'}),
      ),
    );
```

Replace with:

```dart
    // F5J asks for every known field except the over-flight status, which
    // only ALES and Thermal Duration have, and the two of F3L and F5L.
    expect(
      entry.fieldKeys,
      containsAll(
        EntryContext.knownFieldKeys.difference({
          'overflight_gt_one_min',
          'overflight_gt_30s',
          'limiter_invalid',
        }),
      ),
    );
    expect(entry.targetTime, isNull);
    expect(entry.workingTime, isNull);
```

Find:

```dart
  test('a stored score comes back with the entry context', () async {
```

Replace with:

```dart
  test('the entry context carries the maximum and the working time', () async {
    final body = jsonDecode(_fixture('entry_context')) as Map<String, dynamic>;
    body['target_time'] = 390;
    body['working_time'] = 540;
    final entry = await _repository((_) => _json(jsonEncode(body)))
        .entryContext('c', 'p', 2);
    expect(entry.targetTime, 390);
    expect(entry.workingTime, 540);
  });

  test('a stored score comes back with the entry context', () async {
```

#### Edit `apps/soar_score_self_score/test/official_results_test.dart`

Find:

```dart
      ('overflight_gt_one_min', 'Zero: overflight over one minute'),
```

Replace with:

```dart
      ('overflight_gt_one_min', 'Zero: overflight over one minute'),
      ('overflight_gt_30s', 'Zero: over 30 seconds late'),
      ('limiter_invalid', 'Zero: launch limiter invalid'),
```

#### Edit `apps/soar_score_self_score/test/discipline_forms_test.dart`

Find:

```dart
/// A flight of a chosen discipline, with scripted answers for the send.
```

Replace with:

```dart
const _f3l = [
  'time_flown',
  'landing',
  'late_landing',
  'out_of_bounds',
  'overflight_gt_30s',
  'flight_penalty',
];
const _f5l = [
  'time_flown',
  'landing',
  'late_landing',
  'out_of_bounds',
  'overflight_gt_30s',
  'limiter_invalid',
  'flight_penalty',
];

/// A flight of a chosen discipline, with scripted answers for the send.
```

Find:

```dart
    this.stored,
    this.reviewRefusal,
  });
```

Replace with:

```dart
    this.stored,
    this.reviewRefusal,
    this.targetTime,
    this.workingTime,
  });

  /// An F3L or F5L flight with the times of its rules document.
  _Repository.res(
    List<String> fields, {
    List<Object> answers = const [],
    Map<String, Object?>? stored,
  }) : this(
         fields,
         decimals: 0,
         answers: answers,
         stored: stored,
         targetTime: fields == _f3l ? 360 : 390,
         workingTime: 540,
       );
```

Find:

```dart
  final int? decimals;
  final List<Object> answers;
```

Replace with:

```dart
  final int? decimals;
  final double? targetTime;
  final double? workingTime;
  final List<Object> answers;
```

Find:

```dart
      timeDecimals: decimals,
      allowsMotorRestart
```

Replace with:

```dart
      timeDecimals: decimals,
      targetTime: targetTime,
      workingTime: workingTime,
      allowsMotorRestart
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

bool _isOn(WidgetTester tester, String label) =>
    tester.widget<SwitchListTile>(_toggle(label)).value;

bool _canSubmit(WidgetTester tester, {String label = 'Submit score'}) =>
    tester
        .widget<FilledButton>(find.widgetWithText(FilledButton, label))
        .onPressed !=
    null;
```

Find:

```dart
  group('FlightTimeInput at the contest precision', () {
```

Replace with:

```dart
  group('F3L and F5L', () {
    const zone =
        'Landed outside the landing zone set by the contest director. '
        'The flight scores zero.';
    const late =
        'Landed up to 30 seconds after the working time ended. '
        'The flight time counts; the landing scores zero.';

    /// The class, its fields, and each zero switch with the component it sends.
    final classes = [
      (
        'F3L',
        _f3l,
        {'Out of bounds': 'out_of_bounds', _over30: 'overflight_gt_30s'},
      ),
      (
        'F5L',
        _f5l,
        {
          'Out of bounds': 'out_of_bounds',
          _over30: 'overflight_gt_30s',
          _limiter: 'limiter_invalid',
        },
      ),
    ];

    for (final (name, fields, zeros) in classes) {
      testWidgets('$name: the entry form shows its own fields', (tester) async {
        await _entry(tester, _Repository.res(fields));
        expect(find.text('Time flown'), findsOneWidget);
        expect(_toggle('Late landing'), findsOneWidget);
        expect(_toggle('Out of bounds'), findsOneWidget);
        expect(_toggle(_over30), findsOneWidget);
        expect(
          _toggle(_limiter),
          name == 'F5L' ? findsOneWidget : findsNothing,
        );
        expect(find.text('Launch height (m)'), findsNothing);
        expect(_toggle('Motor restart'), findsNothing);
        expect(_toggle('No altitude recorded'), findsNothing);
        expect(_toggle(_overflight), findsNothing);
        expect(find.text(zone), findsOneWidget);
        expect(find.text(late), findsOneWidget);
        expect(find.textContaining('75 m'), findsNothing);
      });

      testWidgets('$name: the review form shows the same fields', (
        tester,
      ) async {
        await _review(
          tester,
          _Repository.res(
            fields,
            stored: {'time_flown': 300, 'landing': 'good'},
          ),
        );
        expect(_toggle('Late landing'), findsOneWidget);
        expect(_toggle(_over30), findsOneWidget);
        expect(
          _toggle(_limiter),
          name == 'F5L' ? findsOneWidget : findsNothing,
        );
        expect(find.text('Launch height (m)'), findsNothing);
        expect(_toggle('Motor restart'), findsNothing);
        expect(find.text(zone), findsOneWidget);
        expect(find.text(late), findsOneWidget);
        expect(find.textContaining('75 m'), findsNothing);
      });

      for (final MapEntry(key: label, value: component) in zeros.entries) {
        testWidgets('$name: $label clears the rest and is sent alone', (
          tester,
        ) async {
          final repository = _Repository.res(
            fields,
            answers: [const ScoreAccepted(flightScore: '0')],
          );
          await _entry(tester, repository);
          await tester.enterText(find.byType(TextField).at(0), '500');
          await tester.tap(_toggle('Late landing'));
          await tester.pumpAndSettle();
          // Another zero condition first: only the last one stays on.
          final other = zeros.keys.firstWhere((k) => k != label);
          await tester.tap(_toggle(other));
          await tester.pumpAndSettle();
          await tester.tap(_toggle(label));
          await tester.pumpAndSettle();
          expect(_isOn(tester, label), isTrue);
          expect(_isOn(tester, other), isFalse);
          expect(_isOn(tester, 'Late landing'), isFalse);
          expect(
            tester
                .widget<TextField>(find.byType(TextField).at(0))
                .controller!
                .text,
            isEmpty,
          );
          expect(
            find.text('Zero for the flight: ${label.toLowerCase()}'),
            findsOneWidget,
          );
          await tester.tap(find.text('Submit score'));
          await tester.pumpAndSettle();
          expect(repository.sent.single.components, {component: true});
          // The read-only form still names the reason.
          expect(find.text('Submitted'), findsOneWidget);
          expect(_isOn(tester, label), isTrue);
        });

        testWidgets('$name: $label can be asked for in a review', (
          tester,
        ) async {
          final repository = _Repository.res(
            fields,
            stored: {'time_flown': 300, 'landing': 'good'},
          );
          await _review(tester, repository);
          await tester.tap(_toggle(label));
          await tester.pumpAndSettle();
          await tester.tap(find.text('Send review request'));
          await tester.pumpAndSettle();
          expect(repository.reviews.single.components, {component: true});
        });

        testWidgets('$name: a stored $label reads back', (tester) async {
          await _entry(
            tester,
            _Repository.res(fields, stored: {component: true}),
          );
          expect(find.text('Submitted'), findsOneWidget);
          expect(_isOn(tester, label), isTrue);
          expect(
            find.text('Zero for the flight: ${label.toLowerCase()}'),
            findsOneWidget,
          );
        });
      }

      testWidgets('$name: a late landing keeps the time', (tester) async {
        final repository = _Repository.res(
          fields,
          answers: [const ScoreAccepted(flightScore: '739')],
        );
        await _entry(tester, repository);
        await tester.enterText(find.byType(TextField).at(0), '500');
        await tester.tap(_toggle('Late landing'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Submit score'));
        await tester.pumpAndSettle();
        expect(repository.sent.single.components, {
          'time_flown': 300,
          'late_landing': true,
        });
        expect(find.text('Score: 739'), findsOneWidget);
      });
    }

    testWidgets('F3L: the time hint explains the deduction', (tester) async {
      await _entry(tester, _Repository.res(_f3l));
      final time = find.byType(TextField).at(0);
      expect(
        find.text(
          'Type 630 for 6:30. This contest times whole seconds. '
          'Maximum flight time 6:00: each second over it is taken off.',
        ),
        findsOneWidget,
      );
      for (final (typed, hint) in [
        ('555', 'Reads as 5:55.'),
        ('600', 'Reads as 6:00.'),
        (
          '604',
          'Reads as 6:04. Past the maximum flight time of 6:00, '
              'so it counts as 5:56.',
        ),
        (
          '730',
          'Reads as 7:30. Past the maximum flight time of 6:00, '
              'so it counts as 4:30.',
        ),
      ]) {
        await tester.enterText(time, typed);
        await tester.pumpAndSettle();
        expect(find.text(hint), findsOneWidget, reason: typed);
      }
    });

    testWidgets('F5L: the time hint uses the maximum of the class', (
      tester,
    ) async {
      await _entry(tester, _Repository.res(_f5l));
      await tester.enterText(find.byType(TextField).at(0), '637');
      await tester.pumpAndSettle();
      expect(
        find.text(
          'Reads as 6:37. Past the maximum flight time of 6:30, '
          'so it counts as 6:23.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('a time of the working time or more cannot be submitted', (
      tester,
    ) async {
      const error = 'The time must be under the working time of 9:00.';
      await _entry(tester, _Repository.res(_f3l));
      await tester.enterText(find.byType(TextField).at(0), '900');
      await _chooseGood(tester);
      expect(find.text(error), findsOneWidget);
      expect(_canSubmit(tester), isFalse);
      await tester.enterText(find.byType(TextField).at(0), '859');
      await tester.pumpAndSettle();
      expect(find.text(error), findsNothing);
      expect(_canSubmit(tester), isTrue);
    });

    testWidgets('a review cannot ask for the working time or more', (
      tester,
    ) async {
      await _review(
        tester,
        _Repository.res(_f5l, stored: {'time_flown': 300, 'landing': 'good'}),
      );
      await tester.enterText(find.byType(TextField).at(0), '900');
      await tester.pumpAndSettle();
      expect(
        find.text('The time must be under the working time of 9:00.'),
        findsOneWidget,
      );
      expect(_canSubmit(tester, label: 'Send review request'), isFalse);
    });

    testWidgets('F5L fits a small phone', (tester) async {
      await _entry(tester, _Repository.res(_f5l));
      tester.view.physicalSize = const Size(320, 3200);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(_toggle(_limiter), findsOneWidget);
    });
  });

  group('score drafts', () {
    test('the F3L and F5L conditions survive a reload', () {
      final store = ScoreDraftStore(MemoryKeyValueStore());
      store.write('c', 'p', 1, const ScoreDraft(over30Late: true));
      expect(store.read('c', 'p', 1)!.over30Late, isTrue);
      expect(store.read('c', 'p', 1)!.limiterInvalid, isFalse);
      store.write('c', 'p', 1, const ScoreDraft(limiterInvalid: true));
      expect(store.read('c', 'p', 1)!.over30Late, isFalse);
      expect(store.read('c', 'p', 1)!.limiterInvalid, isTrue);
    });

    test('a draft from before F3L and F5L still reads', () {
      final draft = ScoreDraft.fromJson(const {'time': '630'});
      expect(draft.time, '630');
      expect(draft.over30Late, isFalse);
      expect(draft.limiterInvalid, isFalse);
    });
  });

  group('FlightTimeInput at the contest precision', () {
```

## Step 6: the agent guide

```bash
dart run .dart_tool/apply_plan.dart plan/implementation/f3l-f5l/1264-self-scoring-forms.md "Step 6"
```

Expected last line: `5 blocks applied to 1 files.`

#### Edit `apps/soar_score_self_score/AGENTS.md`

Find:

```text
serve F5J, F3J, ALES and Thermal Duration.
```

Replace with:

```text
serve F5J, F3J, ALES, Thermal Duration, F3L and F5L.
```

Find:

```text
late landing (F5J, F3J), motor restart
```

Replace with:

```text
late landing (F5J, F3J, F3L, F5L), motor restart
```

Find:

```text
over-flight of more than one minute (ALES, Thermal). Motor restart, out of bounds, over-flight and no altitude each score zero
```

Replace with:

```text
over-flight of more than one minute (ALES, Thermal), over 30 seconds late (F3L, F5L), launch limiter invalid (F5L). Motor restart, out of bounds, over-flight, over 30 seconds late, launch limiter invalid and no altitude each score zero
```

Find:

```text
`FlightTimeInput` takes as many decimals as the contest times to.
```

Replace with:

```text
`FlightTimeInput` takes as many decimals as the contest times to. When the answer names the target and the working time (`targetTime`, `workingTime`, F3L and F5L only), the hint under the time says what flying past the maximum flight time costs and a time of the working time or more cannot be sent (`widgets/entry/time_hint.dart`). `EntryContext.usesLandingZone` picks the landing-zone wording of out of bounds over the 75 m one.
```

Find:

```text
or a named task (F3K/F3L), is the unsupported page.
```

Replace with:

```text
or a named task (F3K), is the unsupported page.
```

## Step 7: final checks

```bash
dart format packages apps
melos analyze --fatal-infos
melos test --scope="soar_score_self_score"
git checkout -- pubspec.lock apps/soar_score_contest/windows/flutter
git status --short
```

If `melos` is not on the PATH, use `dart run melos` in its place. Expected: no analysis issues, no failed test, and these files and no others:

```text
apps/soar_score_self_score/AGENTS.md
apps/soar_score_self_score/lib/data/api_self_score_repository.dart
apps/soar_score_self_score/lib/l10n/app_en.arb
apps/soar_score_self_score/lib/l10n/app_localizations.dart
apps/soar_score_self_score/lib/l10n/app_localizations_en.dart
apps/soar_score_self_score/lib/l10n/zero_reason_label.dart
apps/soar_score_self_score/lib/models/entry_context.dart
apps/soar_score_self_score/lib/services/score_components.dart
apps/soar_score_self_score/lib/services/score_values.dart
apps/soar_score_self_score/lib/session/score_draft_store.dart
apps/soar_score_self_score/lib/widgets/entry/score_entry_form.dart
apps/soar_score_self_score/lib/widgets/entry/time_hint.dart
apps/soar_score_self_score/lib/widgets/review/review_form.dart
apps/soar_score_self_score/test/api_self_score_repository_test.dart
apps/soar_score_self_score/test/discipline_forms_test.dart
apps/soar_score_self_score/test/entry_context_test.dart
apps/soar_score_self_score/test/official_results_test.dart
```

Do not commit anything under `graphify-out/`. Restore it if a hook changed it.

## Step 8: commit and pull request

Make one commit: `feat(self-score): enter F3L and F5L flights`. It has all files of step 7.

End each message with the attribution lines your own session gives you. Open the pull request against `feature/f3l-f5l`, not `master`:

- **Title:** `feat(self-score): F3L and F5L entry and review forms`
- **Body:**

```text
Implements #1264, part of #1258.

- New switches in the entry and review forms: "Over 30 seconds late" (F3L, F5L) and "Launch limiter invalid" (F5L). Choosing one clears the time, the landing, the late landing and any other zero condition.
- Out of bounds names the landing zone set by the contest director for these classes. The other disciplines keep the 75 m text.
- The time hint explains the deduction past the maximum flight time, and a time of the working time or more cannot be submitted.
- Forms of the other disciplines do not change.

The end-to-end journey is not extended here: #1266 adds both classes to phase 10. No existing label changed.
```

End the body with the attribution line your own session gives you. CI runs on pull requests to `feature/**`. Wait for it and report the result.

## Stop and report

Stop, change nothing more and report when:

- a check in "Before you start" differs, or the script reports a problem;
- `flutter gen-l10n` fails or asks for something;
- a test of F5J, F3J, ALES or Thermal Duration fails;
- a label differs from the table in the contract. The journey of #1266 depends on them.

## Mistakes to avoid

- Restoring `lib/l10n` after step 3. That deletes the new texts.
- Marking the flight as a zero because the time is over the maximum. A long flight still scores.
- Reusing `overflight_gt_one_min` or its texts. That is the ALES and Thermal Duration condition, and it means something else.
- Sending `late_landing` together with a zero condition. The server refuses it.

## Acceptance criteria

| Criterion                                                                                | Where                                                                                                                                                                                         |
| ---------------------------------------------------------------------------------------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| A pilot or helper can enter every condition for both classes on a phone and see a result | `discipline_forms_test.dart`, group "F3L and F5L": "... clears the rest and is sent alone", "a late landing keeps the time", "F5L fits a small phone" (320 wide). A helper uses the same form |
| Launch height and motor restart never appear                                             | The same group: "the entry form shows its own fields", "the review form shows the same fields"                                                                                                |
| Widget tests cover both classes; all new text is in the ARB files                        | The same group runs for F3L and F5L; step 3                                                                                                                                                   |
| The review step and the score details                                                    | "... can be asked for in a review", "a stored ... reads back"; `official_results_test.dart` for the zero reasons                                                                              |

## Contract for later tickets

The app has no widget keys for these switches. The journey finds them by label, as it does for the other disciplines. The routes do not change.

| What                             | Value                                                                                                                   |
| -------------------------------- | ----------------------------------------------------------------------------------------------------------------------- |
| Fields present, F3L              | `Time flown`, `Landing`, `Late landing`, `Out of bounds`, `Over 30 seconds late`, `Flight penalty (points)`             |
| Fields present, F5L              | the same and `Launch limiter invalid`                                                                                   |
| Fields absent, both              | `Launch height (m)`, `Motor restart`, `No altitude recorded`, `Over-flight of more than one minute`                     |
| Summary of a zero                | `Zero for the flight: over 30 seconds late`, `... launch limiter invalid`, `... out of bounds`                          |
| Zero reason in the group results | `Zero: over 30 seconds late`, `Zero: launch limiter invalid`, `Zero: out of bounds`                                     |
| Components sent                  | `overflight_gt_30s: true`, `limiter_invalid: true`, `out_of_bounds: true`, each alone (a flight penalty can go with it) |
| Buttons                          | `Submit score`, `See group results`, `Send review request`, unchanged                                                   |
| Routes                           | `/contests/:contestId/pilots/:pilotId/rounds/:roundId` and the same with `/review`                                      |

## Difficulty and model

**Low to medium.** Two forms change in the same twelve places, but the script makes every edit.

- **Recommended: Haiku, low reasoning.**
- **Weakest point:** step 3, where the generated folder must be kept although earlier plans told you to restore it. The final file list catches a mistake.
- If a widget test fails after the script reported success, use Sonnet with medium reasoning to find out why.

### What was tried before this plan was written

All blocks were applied by the script of step 1, from this document, to a clean copy of the repository at `1e2f7cd5` with the changes of the earlier tickets #1259, #1260 and #1263. The result was the same as the code that was tested.

- **Passed:** `flutter gen-l10n` with Flutter 3.50.2, analysis and all 499 tests of the self-scoring app.
- **Not run:** the end-to-end journey, a real browser or phone, and the complete `melos test`. #1261 and #1262 were not in the copy. They change the contest app and documents, and none of the files of this plan.
