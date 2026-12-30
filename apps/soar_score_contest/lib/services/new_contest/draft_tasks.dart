import 'package:soar_score_core/soar_score_core.dart';

import 'contest_draft.dart';
import 'draw_settings.dart';
import 'scoring_settings.dart';
import 'wizard_discipline.dart';
import 'wizard_step.dart';

/// The round tasks of a draft (F3K only).
///
/// The draft keeps the task of every round the director ever set, by round
/// number. Lowering the number of rounds only hides the last ones, so raising
/// it again brings them back; what is hidden is never created.
extension DraftTasks on ContestDraft {
  /// Whether each round of this contest needs a task.
  bool get usesTasks => discipline?.usesTasks ?? false;

  /// The number of rounds that need a task: 0 when the discipline has no
  /// tasks or the rounds entered in step 6 are not valid.
  int get taskRounds {
    if (!usesTasks) {
      return 0;
    }
    final rounds = int.tryParse(roundsText.trim()) ?? 0;
    return rounds < 1 || rounds > DrawSettings.maxTaskRounds ? 0 : rounds;
  }

  /// The tasks of the contest's rounds, without the hidden ones.
  Map<int, F3kTask> get tasksInEffect => {
    for (var round = 1; round <= taskRounds; round++)
      if (roundTasks[round] case final code?) round: ?f3kTaskForCode(code),
  };

  /// The rounds that still need a task.
  List<int> get roundsWithoutTask {
    final tasks = tasksInEffect;
    return [
      for (var round = 1; round <= taskRounds; round++)
        if (tasks[round] == null) round,
    ];
  }

  /// The draft with [tasks] for those rounds; other rounds keep theirs.
  ContestDraft withTasks(Map<int, F3kTask> tasks) => copyWith(
    roundTasks: {
      ...roundTasks,
      for (final MapEntry(key: round, value: task) in tasks.entries)
        round: task.code,
    },
  );

  /// The draft without any task, hidden ones included.
  ContestDraft withoutTasks() =>
      copyWith(roundTasks: const {}, tasksCopiedFrom: null);

  /// The draft with everything [discipline] can't have removed: tasks when
  /// it has none, a seeded draw when it has tasks, lanes when it is flown
  /// without them, and steps it doesn't show.
  ///
  /// Call it after the discipline changed, by hand or by copying.
  ContestDraft fittedToDiscipline() {
    final steps = WizardStep.of(discipline).length;
    final draft = copyWith(
      visitedThrough: visitedThrough > steps ? steps : visitedThrough,
      draw: discipline?.usesLanes ?? true
          ? draw
          : draw.copyWith(laneMode: LaneMode.none),
    );
    return usesTasks
        ? draft.copyWith(
            draw: draft.draw.copyWith(drawMode: DrawMode.standardManOnMan),
          )
        : draft.withoutTasks();
  }

  /// The draft with [discipline] instead of the current one. Scoring values
  /// that belong to a discipline go back to the new defaults; the director's
  /// other choices stay.
  ContestDraft withDiscipline(WizardDiscipline discipline) {
    final kept = scoring;
    return copyWith(
      discipline: discipline,
      scoring: kept == null
          ? null
          : ScoringSettings.defaultsFor(discipline).copyWith(
              reviewRequests: kept.reviewRequests,
              publicUpdateMode: kept.publicUpdateMode,
              scoresBecomeOfficial: kept.scoresBecomeOfficial,
            ),
    ).fittedToDiscipline();
  }
}
