import 'package:soar_score_core/soar_score_core.dart';

/// A test-only profile with two tasks, for what the engine does for a
/// profile with tasks. In [longest] the longest attempt scores most; in
/// [fastest] the lowest time wins, as in a speed task.
class TaskTestProfile extends ScoringEngineProfile {
  static final longest = _task('LONG', 'Longest');
  static final fastest = _task('FAST', 'Fastest');

  static TaskDefinition _task(String code, String name) => TaskDefinition(
    code: code,
    name: name,
    workingTimeSeconds: 600,
    scoreFields: [
      for (var i = 1; i <= 2; i++)
        TaskScoreField(
          key: 'attempt_${i}_time',
          name: 'Attempt $i',
          type: ScoreFieldType.time,
          precision: 1,
        ),
    ],
    minimumGroupSize: 2,
  );

  @override
  DisciplineType get discipline => DisciplineType.f3k;

  @override
  int get rulesVersion => 1;

  @override
  String get calculationVersion => 'task-test-1';

  @override
  List<TaskDefinition> get tasks => [longest, fastest];

  @override
  List<TieBreaker> get tieBreakers => const [];

  @override
  late final List<ScoringFieldDefinition> fields = [
    for (var i = 1; i <= 2; i++)
      ScoringFieldDefinition(
        id: 'attempt_${i}_time',
        label: 'Attempt $i',
        type: ScoreFieldType.time,
        min: 0,
      ),
  ];

  @override
  Map<String, Object?> get defaultOptions => const {};

  /// The raw score is the best attempt of the task; an entered 0 is a zero
  /// attempt, and a flight with no other has no valid result.
  @override
  TaskTestResult calculateFlight(
    Map<String, Object?> components, {
    Map<String, Object?>? overrides,
    double landingBonus = 0,
    TaskDefinition? task,
  }) {
    if (task == null) throw StateError('a task is required');
    validateOrThrow(components);
    final attempts = [
      for (var i = 1; i <= 2; i++)
        if (components['attempt_${i}_time'] case final num time)
          FlightAttempt(
            enteredTime: time.toDouble(),
            countedTime: time.toDouble(),
          ),
    ];
    final times = [
      for (final attempt in attempts)
        if (!attempt.isZero) attempt.countedTime,
    ]..sort();
    return TaskTestResult(
      attempts: attempts,
      rawScore: times.isEmpty
          ? 0
          : task == fastest
          ? times.first
          : times.last,
    );
  }

  @override
  PilotRound toPilotRound(
    TaskTestResult result,
    String pilotId, {
    bool retired = false,
  }) => PilotRound(
    pilotId: pilotId,
    flightPoints: result.rawScore,
    retired: retired,
    hasResult: result.outcome == FlightOutcome.scored,
  );

  @override
  List<GroupScoreEntry> scoreGroup(
    List<PilotRound> pilots,
    GroupScoreOptions options, {
    TaskDefinition? task,
  }) {
    if (task != fastest) return calculateGroupScores(pilots, options);
    final times = [
      for (final p in pilots)
        if (p.hasResult && !p.retired) p.rawScore,
    ]..sort();
    return [
      for (final p in pilots)
        GroupScoreEntry(
          pilotId: p.pilotId,
          rawScore: p.rawScore,
          groupScore: p.hasResult && !p.retired
              ? applyFinalRounding(
                  times.first / p.rawScore * normalizedTopScore,
                  options.roundingMode,
                  options.decimalPlaces,
                )
              : 0,
        ),
    ];
  }

  @override
  GroupScoreOptions groupScoreOptions(Map<String, Object?> options) =>
      GroupScoreOptions();

  @override
  EntryFormHints formHints(
    Map<String, Object?> overrides, {
    TaskDefinition? task,
  }) => const EntryFormHints(motorRestartAllowed: false, timeDecimals: 1);
}

class TaskTestResult implements AttemptedFlightResult {
  TaskTestResult({required this.attempts, required this.rawScore});

  @override
  final List<FlightAttempt> attempts;

  @override
  final double rawScore;

  @override
  FlightOutcome get outcome => attempts.any((a) => !a.isZero)
      ? FlightOutcome.scored
      : FlightOutcome.zero;

  @override
  double get landingBonus => 0;

  @override
  double get flightPenalty => 0;

  @override
  bool get nonDroppable => false;

  @override
  List<RecalcZeroReason> get zeroReasons => const [];
}
