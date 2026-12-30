import 'package:soar_score_core/soar_score_core.dart';

import 'matrix_rounds_plan.dart';

/// The tasks a draw form edits: those of the rounds it draws, which follow
/// the number of rounds typed in it.
class DrawFormTasks {
  const DrawFormTasks._({
    required this.firstRound,
    required this.lastRound,
    required this.tasks,
    required this.missing,
    required this.removed,
    required this.dirty,
    required this.unsaved,
  });

  /// [chosen] are the form's tasks by round number, [saved] the stored ones
  /// and [rounds] the number typed, or `null` when it is not usable. [intent]
  /// and [plan] are `null` for the first draw.
  factory DrawFormTasks.of({
    required Map<int, F3kTask> chosen,
    required Map<int, F3kTask> saved,
    required int? rounds,
    MatrixIntent? intent,
    MatrixRoundsPlan? plan,
  }) {
    final first = intent == null ? 1 : plan!.firstRound(intent);
    final usable = rounds != null && rounds > 0;
    final last = first - 1 + (usable ? rounds : 0);
    final tasks = {
      for (final MapEntry(key: round, value: task) in chosen.entries)
        if (round <= last) round: task,
    };
    final bool dirty;
    if (intent == null) {
      final now = usable ? tasks : chosen;
      dirty =
          now.length != saved.length ||
          now.entries.any((e) => saved[e.key] != e.value);
    } else {
      dirty = tasks.entries.any(
        (e) => e.key >= first && saved[e.key] != e.value,
      );
    }
    return DrawFormTasks._(
      firstRound: first,
      lastRound: last,
      tasks: tasks,
      missing: [
        for (var round = first; round <= last; round++)
          if (tasks[round] == null) round,
      ],
      removed: {
        if (usable && intent == null)
          for (final round in chosen.keys.toList()..sort())
            if (round > last) round: chosen[round],
        if (usable && intent == MatrixIntent.redraw)
          for (var round = last + 1; round <= plan!.lastRound; round++)
            round: chosen[round],
      },
      dirty: dirty,
      unsaved:
          dirty ||
          chosen.entries.any((e) => e.key >= first && saved[e.key] != e.value),
    );
  }

  /// The rounds the form draws; empty when the number typed is not usable.
  final int firstRound;
  final int lastRound;

  /// The tasks up to [lastRound], earlier rounds included.
  final Map<int, F3kTask> tasks;

  /// The rounds to draw that still need a task.
  final List<int> missing;

  /// The rounds whose task goes because the form has fewer rounds than
  /// before. A redraw also lists removed rounds that have no task.
  final Map<int, F3kTask?> removed;

  /// Whether saving now would change the stored tasks.
  final bool dirty;

  /// Whether leaving the form would lose a choice. Unlike [dirty] this counts
  /// the tasks that the number of rounds hides.
  final bool unsaved;

  bool get isEmpty => lastRound < firstRound;

  /// The tasks of the rounds to draw only.
  Map<int, F3kTask> get drawn => {
    for (final MapEntry(key: round, value: task) in tasks.entries)
      if (round >= firstRound) round: task,
  };
}
