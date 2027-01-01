import 'dart:math';

import 'package:soar_score_api/soar_score_api.dart';
import 'package:soar_score_core/soar_score_core.dart';

import 'matrix_page_data.dart';

/// The round tasks of the contest on the matrix page (F3K only).
///
/// Tasks are stored in the contest configuration by round number, apart from
/// the draw: a round can have a task before it is drawn, and a redraw keeps
/// it.
extension MatrixTasks on MatrixPageData {
  /// Whether each round of this contest needs a task.
  ///
  /// Not when the stored options can't be read: the page then says so, and
  /// saving tasks would lose the ones stored.
  bool get usesTasks => options != null && _taskProfile != null;

  /// The name of the discipline whose rounds have tasks, or empty.
  String get taskDisciplineName => _taskProfile?.name ?? '';

  DisciplineProfile? get _taskProfile {
    final profileId = configuration?.disciplineProfileId;
    return SystemDisciplineProfiles.all
        .map((p) => p.profile)
        .where(
          (p) => p.id == profileId && taskDefinitionsFor(p.type).isNotEmpty,
        )
        .firstOrNull;
  }

  /// Whether the contest still accepts task changes: it is not locked and
  /// not completed.
  bool get tasksEditable =>
      contest.adminLock != AdminLock.locked &&
      contest.lifecycleState != LifecycleState.completed;

  /// The number of rounds the stored tasks are for, or `null` without any.
  int? get taskRounds {
    final rounds = tasks.keys;
    return rounds.isEmpty ? null : rounds.reduce((a, b) => a > b ? a : b);
  }

  /// How many rounds can still be drawn from [firstRound] on, or `null`
  /// without a limit.
  int? roundsLeftFrom(int firstRound) =>
      usesTasks ? max(0, f3kMaximumRounds - firstRound + 1) : null;

  /// The stored tasks by round number, planned rounds included. A task beyond
  /// the last round that can have one is left out: the Configuration page
  /// offers to remove it.
  Map<int, F3kTask> get tasks => {
    for (final entry in options?.roundTasks ?? const <RoundTask>[])
      if (entry.round <= f3kMaximumRounds)
        entry.round: ?f3kTaskForCode(entry.task),
  };

  /// The rounds whose task is fixed, because they have a score.
  Set<int> get scoredRounds => {
    for (final progress in matrix.progress)
      if (progress.scored > 0) progress.ordinal,
  };

  /// The drawn rounds that have neither a task nor a score.
  List<int> get drawnRoundsWithoutTask {
    final tasks = this.tasks;
    final scored = scoredRounds;
    return [
      for (final round in matrix.rounds)
        if (round.isCurrent &&
            tasks[round.ordinal] == null &&
            !scored.contains(round.ordinal))
          round.ordinal,
    ]..sort();
  }

  /// The next configuration revision with [changed] set and the tasks of the
  /// rounds [remove] picks left out, or `null` when that changes nothing.
  /// Every other setting stays as it is.
  SaveConfigurationRequest? taskRequest({
    Map<int, F3kTask> changed = const {},
    bool Function(int round)? remove,
  }) {
    final revision = configuration!;
    final before = {
      for (final entry in options?.roundTasks ?? const <RoundTask>[])
        entry.round: entry.task,
    };
    final after = {
      ...before,
      for (final MapEntry(key: round, value: task) in changed.entries)
        round: task.code,
    }..removeWhere((round, _) => remove?.call(round) ?? false);
    if (after.length == before.length &&
        after.entries.every((e) => before[e.key] == e.value)) {
      return null;
    }
    return SaveConfigurationRequest(
      baseRevisionNumber: revision.revisionNumber,
      disciplineProfileId: revision.disciplineProfileId,
      landingTableId: revision.landingTableId,
      config: ContestConfig(
        core: {
          ...revision.config.core,
          'round_tasks': [
            for (final round in after.keys.toList()..sort())
              RoundTask(round: round, task: after[round]!).toJson(),
          ],
        },
        discipline: revision.config.discipline,
      ),
    );
  }
}
