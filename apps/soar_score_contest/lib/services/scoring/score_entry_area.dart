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

/// One to five attempts of a round's task (F3K).
final class AttemptsEntryArea extends ScoreEntryArea with F3kAttemptRules {
  AttemptsEntryArea({required this.task, this.options = const {}});

  @override
  final F3kTask task;

  @override
  final Map<String, Object?> options;

  @override
  AttemptsDraft newDraft({
    required Map<String, Object?> saved,
    Map<String, Object?>? shown,
  }) => AttemptsDraft(area: this, saved: saved, shown: shown);

  @override
  double? preview(Map<String, Object?> components) => rawScoreOf(components);

  /// None while an attempt is wrong: leaving it out would show a score that
  /// the row can't get.
  @override
  double? previewOf(ScoreEntryDraft draft) =>
      draft is AttemptsDraft && draft.fieldProblems.isEmpty
      ? preview(draft.components)
      : null;

  /// The same attempts in another order are the same score where the task
  /// takes them in any order. A penalty always counts.
  @override
  bool isSameScore(Map<String, Object?> a, Map<String, Object?> b) =>
      hasSameAttempts(a, b) &&
      a['cumulative_penalty'] == b['cumulative_penalty'];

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
