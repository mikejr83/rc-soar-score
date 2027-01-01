import 'dart:math';

import '../../errors/scoring_validation_error.dart';
import 'f3k_profile.dart';
import 'f3k_task.dart';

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

/// Why an attempt, or the attempts together, cannot be saved.
enum AttemptProblemKind {
  /// Not a time at all.
  unreadable,

  /// More than 59 seconds.
  secondsTooHigh,

  /// More decimals than the contest records.
  tooPrecise,

  /// A 0 in a task that leaves a missed target empty.
  zeroRefused,

  /// Longer than an attempt of the task can last.
  tooLong,

  /// Empty, with a time after it.
  gap,

  /// The times add up to more than the working time. The flight's problem, not
  /// one attempt's.
  total,
}

/// One attempt as it was typed.
typedef TypedAttempt = ({
  /// The time in seconds, or null when the field is empty or can't be read.
  double? time,

  /// Why the text is not a time, or null when it is one or is empty.
  AttemptProblemKind? unread,
});

/// A problem with the typed attempts.
typedef AttemptIssue = ({
  AttemptProblemKind kind,

  /// The attempt it belongs to, from 1, or null for the attempts together.
  int? number,

  /// What the times add up to, for [AttemptProblemKind.total].
  double? total,
});

/// What a form for the attempts of [task] needs to know while they are typed:
/// which attempts there are, what each one counts for, and what is wrong.
///
/// Shared by the director's and the pilot's score entry. [F3kProfile] stays
/// the authority: the raw score always comes from it.
mixin F3kAttemptRules {
  static final F3kProfile _profile = F3kProfile();

  F3kTask get task;

  /// The contest's `discipline` options, as the profile reads them.
  Map<String, Object?> get options;

  /// The most decimals a time may have.
  late final int timeDecimals = _profile.options(options).timeDecimals;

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

  /// The attempt times in [components], in entry order.
  List<double?> timesOf(Map<String, Object?> components) => [
    for (var i = 1; i <= attemptCount; i++)
      (components[attemptField(i)] as num?)?.toDouble(),
  ];

  /// The components of [times]. An attempt that was not flown is left out.
  Map<String, Object?> componentsOf(List<double?> times) => {
    for (final (i, time) in times.indexed) attemptField(i + 1): ?time,
  };

  /// The raw score of [components], or null while they are not a valid flight.
  double? rawScoreOf(Map<String, Object?> components) {
    try {
      return _profile
          .calculateFlight(
            components,
            overrides: options,
            task: task.definition,
          )
          .rawScore;
    } on ScoringValidationError {
      return null;
    }
  }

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
      sum: _sum([for (final line in lines) line.counted]),
      raw: rawScoreOf(componentsOf(times)),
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

  /// Added in thousandths, so the sum is exact.
  static double _sum(Iterable<double?> times) =>
      times.fold(0, (sum, t) => sum + ((t ?? 0) * 1000).round()) / 1000;

  /// What is wrong with [attempts], by attempt. The total is only checked once
  /// each attempt is right.
  List<AttemptIssue> problemsOf(List<TypedAttempt> attempts) {
    final last = attempts.lastIndexWhere(
      (a) => a.time != null || a.unread != null,
    );
    final found = <AttemptIssue>[
      for (final (i, attempt) in attempts.indexed)
        if (_problemOf(attempt, isBeforeLast: i < last) case final kind?)
          (kind: kind, number: i + 1, total: null),
    ];
    final limit = workingTimeSeconds;
    if (found.isEmpty && limit != null) {
      final total = _sum([for (final attempt in attempts) attempt.time]);
      if (total > limit) {
        return [(kind: AttemptProblemKind.total, number: null, total: total)];
      }
    }
    return found;
  }

  AttemptProblemKind? _problemOf(
    TypedAttempt attempt, {
    required bool isBeforeLast,
  }) {
    if (attempt.unread case final unread?) return unread;
    final time = attempt.time;
    if (time == null) return isBeforeLast ? AttemptProblemKind.gap : null;
    if (time == 0 && !acceptsZero) return AttemptProblemKind.zeroRefused;
    return time > longestSeconds ? AttemptProblemKind.tooLong : null;
  }

  /// Whether [a] and [b] hold the same attempts. Another order is the same
  /// where the task takes them in any order.
  bool hasSameAttempts(Map<String, Object?> a, Map<String, Object?> b) {
    List<double> times(Map<String, Object?> components) {
      final found = timesOf(components).nonNulls.toList();
      return anyOrder ? (found..sort()) : found;
    }

    final x = times(a);
    final y = times(b);
    return x.length == y.length && x.indexed.every((e) => y[e.$1] == e.$2);
  }
}

/// The [F3kAttemptRules] of one task, for code without an entry form.
class F3kAttempts with F3kAttemptRules {
  F3kAttempts(this.task, {this.options = const {}});

  @override
  final F3kTask task;

  @override
  final Map<String, Object?> options;
}
