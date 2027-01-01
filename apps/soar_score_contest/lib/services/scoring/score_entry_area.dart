import 'dart:math';

import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:soar_score_core/soar_score_core.dart';

import 'attempts_draft.dart';
import 'score_check.dart';
import 'score_entry_draft.dart';
import 'score_entry_settings.dart';
import 'score_preview.dart';
import 'score_row_draft.dart';

/// The fields a round's flights are scored with, and the rules that follow
/// from them.
///
/// The scoring page is a frame (the table, the results, the status, saving,
/// locking, the penalties) around an entry area. The area is chosen for each
/// round ([ScoringPageData.entryOf]), so the frame asks it which fields there
/// are and never asks which discipline the contest flies. Its widgets are made
/// by `ScoreEntryFields.of`.
sealed class ScoreEntryArea extends Equatable {
  const ScoreEntryArea();

  /// The task its scores are entered for, or null for a discipline without
  /// tasks and for a round whose task is not chosen.
  String? get taskCode => null;

  /// Whether the round can take scores at all.
  bool get takesScores => true;

  /// Whether its fields have a line of their own under the pilot.
  bool get hasOwnLine => false;

  /// Whether a flight can have a penalty of its own, taken off its raw score.
  bool get hasFlightPenalty => true;

  /// Whether a saved score with no values is a score like any other (a
  /// confirmed zero) for Score check and the history.
  bool get emptyIsScore => false;

  /// Whether saving a row opens the next pilot who has no score yet, instead
  /// of the next row.
  bool get opensNextUnentered => false;

  /// Whether the typed score [a] and the saved score [b] are the same one, so
  /// that there is nothing to choose between when another device saved first.
  bool isSameScore(Map<String, Object?> a, Map<String, Object?> b) => false;

  /// A form for one flight. See [ScoreEntryDraft] for [saved] and [shown].
  ScoreEntryDraft newDraft({
    required Map<String, Object?> saved,
    Map<String, Object?>? shown,
  });

  /// The raw score of typed [components], or null while they do not make a
  /// valid flight. The service is the authority: a saved score replaces it.
  double? preview(Map<String, Object?> components);

  /// The raw score of what [draft] holds now.
  double? previewOf(ScoreEntryDraft draft) => preview(draft.components);

  /// Looks over the rows of a group for missing and unlikely values.
  ScoreCheckResult check(Iterable<CheckInput> inputs);
}

/// One time, a landing and, in F5J, a launch height: the duration disciplines.
final class DurationEntryArea extends ScoreEntryArea {
  const DurationEntryArea({
    required this.settings,
    this.options = const {},
    this.landings = const [],
    this.landingTableName,
  });

  final ScoreEntrySettings settings;

  /// The contest's `discipline` options, as the profile reads them.
  final Map<String, Object?> options;

  /// The choices of the contest's landing table, in table order.
  final List<LandingResult> landings;
  final String? landingTableName;

  @override
  ScoreRowDraft newDraft({
    required Map<String, Object?> saved,
    Map<String, Object?>? shown,
  }) => ScoreRowDraft(settings: settings, saved: saved, shown: shown);

  @override
  double? preview(Map<String, Object?> components) => previewRawScore(
    components,
    discipline: options,
    landings: landings,
    disciplineType: settings.disciplineType,
  );

  /// The height penalty of a launch of [height] metres, or null when there is
  /// none to show.
  double? heightPenalty(int? height) => height == null || height <= 0
      ? null
      : previewHeightPenalty(
          height,
          discipline: options,
          disciplineType: settings.disciplineType,
        );

  @override
  ScoreCheckResult check(Iterable<CheckInput> inputs) => runScoreCheck(inputs);

  @override
  List<Object?> get props => [settings, options, landings, landingTableName];
}

/// The problem id of a limit on the attempts together.
const String attemptsTotalField = 'attempts_total';

/// The component key of attempt [number], from 1.
String attemptField(int number) => 'attempt_${number}_time';

final _attemptKey = RegExp(r'^attempt_(\d)_time$');

/// Whether [key] is the component of an attempt.
bool isAttemptField(String key) => _attemptKey.hasMatch(key);

/// One attempt as it scores.
typedef AttemptLine = ({
  /// From 1, in the order of the fields.
  int number,

  /// The typed time in seconds, or null when it was not flown.
  double? time,

  /// The most it can score, or null in poker, where the time is the target.
  int? most,

  /// What it counts for.
  double counted,
});

/// How a flight's attempts add up to its raw score.
class AttemptsBreakdown {
  const AttemptsBreakdown({
    required this.lines,
    required this.sum,
    required this.raw,
  });

  final List<AttemptLine> lines;

  /// The counted times together, in seconds.
  final double sum;

  /// The raw score, or null while the attempts are not a valid flight.
  final double? raw;

  /// Attempts with a time above 0, which each cost a second of the limit.
  int get scoring => lines.where((l) => (l.time ?? 0) > 0).length;

  /// Whether the limit on the total took something off.
  bool get isLimited => raw != null && raw! < sum;
}

/// One to five attempts of a round's task (F3K).
final class AttemptsEntryArea extends ScoreEntryArea {
  AttemptsEntryArea({required this.task, this.options = const {}})
    : timeDecimals = _profile.options(options).timeDecimals;

  static final F3kProfile _profile = F3kProfile();

  final F3kTask task;

  /// The contest's `discipline` options, as the profile reads them.
  final Map<String, Object?> options;

  /// The most decimals a time may have.
  final int timeDecimals;

  int get attemptCount => task.attemptCount;

  /// Null in the task where each launch has its own window.
  int? get workingTimeSeconds => task.definition.workingTimeSeconds;

  /// The longest time one attempt can have.
  int get longestSeconds => F3kProfile.longestTimeSeconds(task.definition);

  /// Whether the attempts are the credited targets of poker, where a missed
  /// target is left empty instead of 0.
  bool get isCredited => task.selection == F3kSelection.targets;
  bool get acceptsZero => !isCredited;

  /// Whether the attempts may be entered in any order, so that two scores
  /// that differ only in order are the same.
  bool get anyOrder => task.selection == F3kSelection.longest;

  /// Whether the most an attempt can score follows from how long it is among
  /// the others, not from its place.
  bool get matchesByLength => task.letter == 'H';

  /// Whether each place has a target of its own.
  bool get hasLadder =>
      !matchesByLength && (task.attemptMaxSeconds?.toSet().length ?? 0) > 1;

  /// [seconds] as a time with the contest's decimals: `1:58.2`, `2:00.0`.
  String clock(num seconds) {
    final scale = pow(10, timeDecimals).toInt();
    final units = (seconds * scale).round();
    final whole = units ~/ scale;
    final base = '${whole ~/ 60}:${(whole % 60).toString().padLeft(2, '0')}';
    return timeDecimals == 0
        ? base
        : '$base.${(units % scale).toString().padLeft(timeDecimals, '0')}';
  }

  @override
  AttemptsDraft newDraft({
    required Map<String, Object?> saved,
    Map<String, Object?>? shown,
  }) => AttemptsDraft(area: this, saved: saved, shown: shown);

  @override
  double? preview(Map<String, Object?> components) => previewRawScore(
    components,
    discipline: options,
    landings: const [],
    disciplineType: DisciplineType.f3k,
    task: task.definition,
  );

  /// None while an attempt is wrong: leaving it out would show a score that
  /// the row can't get.
  @override
  double? previewOf(ScoreEntryDraft draft) =>
      draft is AttemptsDraft && draft.fieldProblems.isEmpty
      ? preview(draft.components)
      : null;

  /// The attempt times in [components], in entry order.
  List<double?> timesOf(Map<String, Object?> components) => [
    for (var i = 1; i <= attemptCount; i++)
      (components[attemptField(i)] as num?)?.toDouble(),
  ];

  /// How [times] count. It works for times that do not make a valid flight
  /// yet, so each field can say what it counts for while others are typed.
  AttemptsBreakdown breakdown(List<double?> times) {
    final lines = [
      for (final (i, time) in times.indexed)
        (
          number: i + 1,
          time: time,
          most: _mostAt(i, times),
          counted: time == null
              ? 0.0
              : min(time, (_mostAt(i, times) ?? double.infinity).toDouble()),
        ),
    ];
    return AttemptsBreakdown(
      lines: lines,
      sum: lines.fold(0, (sum, l) => sum + (l.counted * 1000).round()) / 1000,
      raw: preview({
        for (final (i, time) in times.indexed) attemptField(i + 1): ?time,
      }),
    );
  }

  int? _mostAt(int index, List<double?> times) {
    final most = task.attemptMaxSeconds;
    if (most == null) return null;
    if (!matchesByLength) return most[index];
    final time = times[index];
    if (time == null) return null;
    // Its place from longest to shortest; equal times keep their order.
    var place = 0;
    for (final (i, other) in times.indexed) {
      if (other != null && (other > time || (other == time && i < index))) {
        place++;
      }
    }
    return most[place];
  }

  /// The same attempts in another order are the same score where the task
  /// takes them in any order. A penalty always counts.
  @override
  bool isSameScore(Map<String, Object?> a, Map<String, Object?> b) {
    List<double> times(Map<String, Object?> components) {
      final found = timesOf(components).nonNulls.toList();
      return anyOrder ? (found..sort()) : found;
    }

    final x = times(a);
    final y = times(b);
    return x.length == y.length &&
        x.indexed.every((e) => y[e.$1] == e.$2) &&
        a['cumulative_penalty'] == b['cumulative_penalty'];
  }

  /// Names what may be missing. Apart from a row with nothing entered, it is
  /// information only: fewer attempts than the task allows is a normal score.
  @override
  ScoreCheckResult check(Iterable<CheckInput> inputs) {
    final findings = <ScoreFinding>[];
    var count = 0;
    for (final input in inputs) {
      count++;
      if (!input.entered) {
        findings.add(
          ScoreFinding(
            rowKey: input.rowKey,
            pilot: input.pilot,
            field: attemptField(1),
            message: 'Nothing entered yet.',
          ),
        );
        continue;
      }
      final entered = timesOf(input.components).nonNulls.length;
      final kind = entered == 0
          ? (isCredited
                ? AttemptsFindingKind.noCredited
                : AttemptsFindingKind.zeroNoAttempts)
          : isCredited || entered == attemptCount
          ? null
          : AttemptsFindingKind.fewer;
      if (kind == null) continue;
      findings.add(
        AttemptsFinding(
          kind: kind,
          entered: entered,
          of: attemptCount,
          rowKey: input.rowKey,
          pilot: input.pilot,
          field: attemptField(min(entered + 1, attemptCount)),
        ),
      );
    }
    return ScoreCheckResult(checked: count, findings: findings);
  }

  @override
  String get taskCode => task.code;

  @override
  bool get hasOwnLine => true;

  @override
  bool get hasFlightPenalty => false;

  @override
  bool get emptyIsScore => true;

  @override
  bool get opensNextUnentered => true;

  @override
  List<Object?> get props => [task, options];
}

/// A round whose task is not chosen: which attempts are entered, and how they
/// score, is not known yet, so the round takes no scores.
final class NoTaskEntryArea extends ScoreEntryArea {
  const NoTaskEntryArea();

  @override
  ScoreEntryDraft newDraft({
    required Map<String, Object?> saved,
    Map<String, Object?>? shown,
  }) => _NoFieldsDraft(saved: saved, shown: shown);

  @override
  bool get takesScores => false;

  @override
  bool get hasOwnLine => true;

  @override
  bool get hasFlightPenalty => false;

  @override
  bool get emptyIsScore => true;

  @override
  double? preview(Map<String, Object?> components) => null;

  @override
  ScoreCheckResult check(Iterable<CheckInput> inputs) =>
      const ScoreCheckResult(checked: 0, findings: []);

  @override
  List<Object?> get props => const [];
}

class _NoFieldsDraft extends ScoreEntryDraft {
  _NoFieldsDraft({super.saved, super.shown});

  @override
  void loadFields(Map<String, Object?> saved) {}
  @override
  List<Object?> get fieldValues => const [];
  @override
  VoidCallback keepFields() => () {};
  @override
  Map<String, Object?> get fieldComponents => const {};
  @override
  List<RowProblem> get fieldProblems => const [];
  @override
  bool get fieldsBlank => true;
  @override
  bool get needsZeroConfirmation => false;

  /// Nothing can be typed, so nothing is ever unsaved.
  @override
  bool get isDirty => false;
}
