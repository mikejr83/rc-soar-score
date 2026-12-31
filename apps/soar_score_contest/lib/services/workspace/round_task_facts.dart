import 'package:equatable/equatable.dart';

import '../matrix/matrix_page_data.dart';
import '../matrix/matrix_tasks.dart';

/// How far the round tasks of a contest are chosen (F3K only).
class RoundTaskFacts extends Equatable {
  const RoundTaskFacts({
    required this.drawn,
    required this.rounds,
    required this.missing,
    required this.withTask,
  });

  /// The facts for [data], or `null` when its rounds have no tasks.
  ///
  /// Before the draw the stored tasks say how many rounds are planned, so
  /// only a gap before the last one is missing. After it, the drawn rounds
  /// do, and a round that already has a score no longer needs a task.
  static RoundTaskFacts? of(MatrixPageData data) {
    if (!data.usesTasks) {
      return null;
    }
    if (!data.matrix.isEmpty) {
      return RoundTaskFacts(
        drawn: true,
        rounds: data.matrix.rounds.where((round) => round.isCurrent).length,
        missing: data.drawnRoundsWithoutTask,
        withTask: [
          for (final round in data.matrix.rounds)
            if (round.isCurrent && data.tasks[round.ordinal] != null)
              round.ordinal,
        ]..sort(),
      );
    }
    final tasks = data.tasks;
    final rounds = data.taskRounds ?? 0;
    return RoundTaskFacts(
      drawn: false,
      rounds: rounds,
      missing: [
        for (var round = 1; round <= rounds; round++)
          if (tasks[round] == null) round,
      ],
      withTask: [
        for (var round = 1; round <= rounds; round++)
          if (tasks[round] != null) round,
      ],
    );
  }

  /// Whether the matrix is drawn.
  final bool drawn;

  /// The drawn rounds, or before the draw the rounds planned; 0 when no task
  /// is chosen yet.
  final int rounds;

  /// The rounds that still need a task.
  final List<int> missing;

  /// The rounds that have a task, so can take scores once drawn. A round with
  /// a score but no task is in neither list.
  final List<int> withTask;

  /// Whether nothing needs a task. A drawn matrix may have no rounds left,
  /// when all of them are cancelled.
  bool get complete => missing.isEmpty && (drawn || rounds > 0);

  @override
  List<Object?> get props => [drawn, rounds, missing, withTask];
}
