import 'package:equatable/equatable.dart';

import '../../enums/score_field_type.dart';

/// One value the scorer enters for a task.
class TaskScoreField extends Equatable {
  const TaskScoreField({
    required this.key,
    required this.name,
    required this.type,
    required this.precision,
    this.unit,
  });

  /// Field key in the score's raw components.
  final String key;

  final String name;
  final ScoreFieldType type;

  /// The most decimal places the value may carry. A contest may allow fewer.
  final int precision;

  /// Unit of the stored value, for example `seconds`.
  final String? unit;

  @override
  List<Object?> get props => [key, name, type, precision, unit];
}

/// The general part of a task a round is flown for (ADR 0009).
///
/// Shared code and screens use only this part. What a discipline knows beyond
/// it, such as F3K attempt maximums, lives with that discipline.
class TaskDefinition extends Equatable {
  TaskDefinition({
    required this.code,
    required this.name,
    required this.workingTimeSeconds,
    required List<TaskScoreField> scoreFields,
    required this.minimumGroupSize,
  }) : scoreFields = List.unmodifiable(scoreFields);

  /// What a contest stores for a round.
  final String code;

  /// The name shown to users, in English.
  final String name;

  /// Null when the task has no single working time.
  final int? workingTimeSeconds;

  /// The values entered for one pilot's round, in entry order.
  final List<TaskScoreField> scoreFields;

  /// Fewest pilots the rules allow in a group. A smaller group is warned
  /// about, not refused.
  final int minimumGroupSize;

  @override
  List<Object?> get props => [
    code,
    name,
    workingTimeSeconds,
    scoreFields,
    minimumGroupSize,
  ];
}
