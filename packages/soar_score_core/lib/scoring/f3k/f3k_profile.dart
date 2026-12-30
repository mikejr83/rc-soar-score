import 'dart:math';

import '../../enums/discipline_type.dart';
import '../../enums/score_field_kind.dart';
import '../../enums/score_field_type.dart';
import '../../errors/scoring_validation_error.dart';
import '../group/group_score_calculator.dart';
import '../group/group_score_entry.dart';
import '../group/group_score_options.dart';
import '../group/pilot_round.dart';
import '../profile/entry_form_hints.dart';
import '../profile/scoring_engine_profile.dart';
import '../profile/scoring_field_definition.dart';
import '../profile/scoring_issue.dart';
import '../recalculation/calculation_version.dart';
import '../standings/tie_breaker.dart';
import '../task/flight_attempt.dart';
import '../task/task_definition.dart';
import 'f3k_flight_result.dart';
import 'f3k_options.dart';
import 'f3k_task.dart';
import 'f3k_task_catalogue.dart';

/// The longest time an attempt of a task without a working time can have, in
/// seconds: from the signal to the end of the landing window of Task C.
const int f3kAllUpLongestTimeSeconds = 213;

/// The official F3K scoring profile, rules version 1.
///
/// One profile covers all 14 tasks: the round's task decides how many
/// attempts a score may hold and how much each can score. Field keys and
/// option keys follow `plan/data-model/examples/disciplines/f3k.md`, and the
/// rules `plan/business-requirements/disciplines/f3k.md`.
///
/// Every method that reads a task needs one of the F3K catalogue, and throws
/// an [ArgumentError] without it.
class F3kProfile extends ScoringEngineProfile {
  F3kProfile();

  /// The longest time one attempt of [task] can have, in seconds. A longer
  /// time is physically impossible, unlike a time over the most an attempt can
  /// score, which is accepted and capped.
  static int longestTimeSeconds(TaskDefinition task) =>
      task.workingTimeSeconds ?? f3kAllUpLongestTimeSeconds;

  @override
  DisciplineType get discipline => DisciplineType.f3k;

  @override
  int get rulesVersion => 1;

  @override
  String get calculationVersion => f3kCalculationVersion;

  /// Adds what picks the task's description, the most each attempt can
  /// score and the launches of Task C.
  @override
  Map<String, Object?> publishedTask(TaskDefinition task) {
    final f3kTask = _taskOf(task);
    return {
      ...super.publishedTask(task),
      'letter': f3kTask.letter,
      'variant': f3kTask.variant,
      'attempt_max_seconds': f3kTask.attemptMaxSeconds,
      'launches': f3kTask.launches,
    };
  }

  /// Raw scores of different tasks cannot be compared, so only the dropped
  /// score separates a tie.
  @override
  List<TieBreaker> get tieBreakers => const [TieBreaker.droppedScore];

  @override
  Map<String, Object?> get defaultOptions => const {
    'fractional_seconds': 1,
    'group_score_mode': 'Normalized',
    'rounding_mode': 'Round',
    'decimal_places': 1,
  };

  /// The five attempt times, of which a task uses the first ones, and the
  /// director's cumulative penalty. F3K has no flight penalty.
  @override
  final List<ScoringFieldDefinition> fields = List.unmodifiable([
    for (var i = 1; i <= 5; i++)
      ScoringFieldDefinition(
        id: _attemptKey(i),
        label: 'Attempt $i',
        type: ScoreFieldType.time,
        unit: 's',
        precision: 1,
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

  static String _attemptKey(int number) => 'attempt_${number}_time';

  /// An attempt that was not flown cannot come before one that was.
  @override
  List<ScoringIssue> validateCombination(Map<String, Object?> components) {
    var last = 0;
    for (var i = 1; i <= 5; i++) {
      if (components[_attemptKey(i)] != null) last = i;
    }
    return [
      for (var i = 1; i < last; i++)
        if (components[_attemptKey(i)] == null)
          ScoringIssue(
            code: 'required',
            fieldId: _attemptKey(i),
            message:
                '"${_attemptKey(i)}" is required, because a later attempt '
                'has a time.',
          ),
    ];
  }

  /// Calculates one flight of [task].
  ///
  /// Each attempt counts up to the most it can score; Task H first sorts them
  /// from longest to shortest. The total is limited to the working time less
  /// one second for each attempt with a time above 0, except in Task C. Sums
  /// are made on whole units of the score fields' precision, so they are
  /// exact. An entry the task cannot hold throws [ScoringValidationError] and
  /// nothing is repaired or rounded.
  @override
  F3kFlightResult calculateFlight(
    Map<String, Object?> components, {
    Map<String, Object?>? overrides,
    double landingBonus = 0,
    TaskDefinition? task,
  }) {
    if (landingBonus != 0) {
      throw ArgumentError.value(landingBonus, 'landingBonus');
    }
    final f3kTask = _taskOf(task);
    final options = this.options(overrides);
    validateOrThrow(components);

    final scoreFields = f3kTask.definition.scoreFields;
    final scale = pow(10, scoreFields.first.precision).toInt();
    final times = <double>[
      for (final scoreField in scoreFields)
        if (components[scoreField.key] case final num time) time.toDouble(),
    ];
    final units = [for (final time in times) (time * scale).round()];
    _checkAgainstTask(components, f3kTask, options, units, scale);

    // The position whose maximum each attempt takes.
    final order = [for (var i = 0; i < units.length; i++) i];
    if (f3kTask.letter == 'H') order.sort((a, b) => units[b] - units[a]);
    final maximums = f3kTask.attemptMaxSeconds;
    final counted = List.of(units);
    if (maximums != null) {
      for (var position = 0; position < order.length; position++) {
        final i = order[position];
        counted[i] = min(units[i], maximums[position] * scale);
      }
    }

    var total = counted.fold(0, (sum, value) => sum + value);
    final workingTime = f3kTask.definition.workingTimeSeconds;
    if (workingTime != null) {
      final scored = units.where((value) => value > 0).length;
      total = min(total, (workingTime - scored) * scale);
    }

    return F3kFlightResult(
      attempts: [
        for (var i = 0; i < times.length; i++)
          FlightAttempt(enteredTime: times[i], countedTime: counted[i] / scale),
      ],
      rawScore: total / scale,
    );
  }

  F3kTask _taskOf(TaskDefinition? task) {
    final found = task == null ? null : f3kTaskForCode(task.code);
    if (found == null) {
      throw ArgumentError.value(task?.code, 'task', 'is not an F3K task');
    }
    return found;
  }

  void _checkAgainstTask(
    Map<String, Object?> components,
    F3kTask task,
    F3kOptions options,
    List<int> units,
    int scale,
  ) {
    final issues = <ScoringIssue>[];
    void refuse(String code, String key, String message) =>
        issues.add(ScoringIssue(code: code, fieldId: key, message: message));

    final longest = longestTimeSeconds(task.definition);
    final allowedStep = pow(
      10,
      task.definition.scoreFields.first.precision - options.timeDecimals,
    ).toInt();
    for (var i = task.attemptCount + 1; i <= 5; i++) {
      final key = _attemptKey(i);
      if (components[key] != null) {
        refuse(
          'not_allowed',
          key,
          'Task ${task.code} has ${task.attemptCount} attempts at most.',
        );
      }
    }
    for (var i = 0; i < min(units.length, task.attemptCount); i++) {
      final key = _attemptKey(i + 1);
      if (units[i] % allowedStep != 0) {
        refuse(
          'too_precise',
          key,
          '"$key" allows at most ${options.timeDecimals} decimal places.',
        );
      }
      if (units[i] > longest * scale) {
        refuse('out_of_range', key, '"$key" must be at most $longest.');
      }
      if (units[i] == 0 && task.selection == F3kSelection.targets) {
        refuse(
          'not_allowed',
          key,
          'A target that was not met is left empty, not 0.',
        );
      }
    }
    final workingTime = task.definition.workingTimeSeconds;
    if (issues.isEmpty &&
        workingTime != null &&
        units.fold(0, (sum, value) => sum + value) > workingTime * scale) {
      refuse(
        'out_of_range',
        _attemptKey(units.length),
        'The times add up to more than the working time of $workingTime '
            'seconds.',
      );
    }
    if (issues.isNotEmpty) throw ScoringValidationError(issues);
  }

  /// The parsed options of a contest's [overrides] over the defaults.
  F3kOptions options([Map<String, Object?>? overrides]) =>
      F3kOptions.fromMap(resolveOptions(overrides));

  @override
  PilotRound toPilotRound(
    F3kFlightResult result,
    String pilotId, {
    bool retired = false,
  }) => result.toPilotRound(pilotId, retired: retired);

  @override
  List<GroupScoreEntry> scoreGroup(
    List<PilotRound> pilots,
    GroupScoreOptions options, {
    TaskDefinition? task,
  }) => calculateGroupScores(pilots, options);

  @override
  GroupScoreOptions groupScoreOptions(Map<String, Object?> options) =>
      this.options(options).groupScore;

  @override
  EntryFormHints formHints(
    Map<String, Object?> overrides, {
    TaskDefinition? task,
  }) => EntryFormHints(
    motorRestartAllowed: false,
    timeDecimals: options(overrides).timeDecimals,
  );
}
