import 'package:equatable/equatable.dart';

import '../task/task_definition.dart';

/// Which attempts the scorer records for an F3K task.
enum F3kSelection {
  /// The last attempts, in the order flown.
  last,

  /// The longest attempts.
  longest,

  /// Every attempt, in the order flown.
  all,

  /// The poker targets met, each entered as its credited time.
  targets,
}

/// One F3K task code: the general [definition] plus the F3K parts.
///
/// See `plan/data-model/examples/disciplines/f3k.md`.
class F3kTask extends Equatable {
  F3kTask({
    required this.definition,
    required this.letter,
    required this.selection,
    required this.attemptCount,
    required List<int>? attemptMaxSeconds,
    this.variant,
    this.launches,
  }) : attemptMaxSeconds = attemptMaxSeconds == null
           ? null
           : List.unmodifiable(attemptMaxSeconds);

  final TaskDefinition definition;

  /// The FAI task letter, `A` to `N`.
  final String letter;

  /// The number in the code of a task with variants, such as 7 in `A7`.
  final int? variant;

  final F3kSelection selection;

  /// The most attempts a score may hold.
  final int attemptCount;

  /// The most each attempt can score, by position. Null for poker, where each
  /// entry is already a credited time. Task H applies these to the attempts
  /// sorted from longest to shortest.
  final List<int>? attemptMaxSeconds;

  /// The number of group launches in Task C. Null for every other task.
  final int? launches;

  String get code => definition.code;

  @override
  List<Object?> get props => [
    definition,
    letter,
    variant,
    selection,
    attemptCount,
    attemptMaxSeconds,
    launches,
  ];
}
