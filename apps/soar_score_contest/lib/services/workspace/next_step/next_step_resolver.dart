import 'package:soar_score_core/soar_score_core.dart';

import '../../../l10n/app_localizations.dart';
import '../../../l10n/app_localizations_en.dart';
import '../workspace_facts.dart';
import '../../matrix/matrix_rounds_plan.dart';
import 'completion_reminder.dart';
import 'next_step.dart';
import 'next_step_action.dart';
import 'next_step_actions.dart';
import 'next_step_copy.dart';
import 'next_step_kind.dart';
import 'next_step_reason.dart';
import 'next_step_target.dart';
import 'next_step_tone.dart';
import 'next_step_text.dart';

/// Chooses the one step the workspace suggests, and its words
/// (`resolveNextStep`).
///
/// The first matching rule wins; the rules and copy are in the next-step
/// resolver ticket (#343). When administration is locked a step that needs a
/// rejected change becomes an "unlock" step. A completion suggestion the
/// director dismissed becomes `continueScoringAfterDismissal`, or the task a
/// round still needs.
///
/// The texts of the steps that are localized come from [l10n] (English when
/// it is not given).
NextStep resolveNextStep(
  WorkspaceFacts facts, {
  required DateTime now,
  bool completionSuggestionDismissed = false,
  AppLocalizations? l10n,
}) {
  final text = l10n ?? AppLocalizationsEn();
  var kind = _kindOf(facts, now);
  if (completionSuggestionDismissed &&
      (kind == NextStepKind.completeAllScores ||
          kind == NextStepKind.completeIdle)) {
    if (!facts.needsTasks) {
      return _afterDismissal;
    }
    kind = NextStepKind.chooseTasks;
  }
  final step = _build(kind, facts, text);
  if (facts.contest.adminLock == AdminLock.locked &&
      NextStepCopy.blockedByLock(kind)) {
    return NextStepCopy.unlockStep(step, facts, facts.roundCount + 1, text);
  }
  return step;
}

bool _allRoundsComplete(WorkspaceFacts f) =>
    f.rounds.isNotEmpty &&
    f.rounds.every((round) => round.total > 0 && round.scored == round.total);

/// For Standard every round is drawn up front. For Seeded there is another
/// round unless the intended total is known and already drawn.
bool _noMoreRounds(WorkspaceFacts f) {
  if (f.drawMode != DrawMode.seededManOnMan) {
    return true;
  }
  final intended = f.intendedTotalRounds;
  return intended != null && f.roundCount >= intended;
}

NextStepKind _kindOf(WorkspaceFacts f, DateTime now) {
  final lifecycle = f.contest.lifecycleState;
  if (lifecycle == LifecycleState.completed) {
    final p = f.publication;
    return p.isKnown && !p.isPublished && p.supported
        ? NextStepKind.publishResults
        : NextStepKind.viewReports;
  }
  if (lifecycle == LifecycleState.running) {
    final latest = f.latestScore;
    final complete = _allRoundsComplete(f);
    if (complete && _noMoreRounds(f)) {
      return NextStepKind.completeAllScores;
    }
    if (latest != null &&
        now.difference(latest.setAt) >= completionReminderAfter) {
      return NextStepKind.completeIdle;
    }
    if (complete && f.drawMode == DrawMode.seededManOnMan) {
      return NextStepKind.drawNextSeededRound;
    }
    return f.needsTasks
        ? NextStepKind.chooseTasks
        : NextStepKind.continueScoring;
  }
  if (lifecycle == LifecycleState.created) {
    return NextStepKind.finishConfiguration;
  }
  if (!f.hasMatrix) {
    if (f.configurationProblem != null) {
      return NextStepKind.finishConfiguration;
    }
    return f.scoringPilots < 2
        ? NextStepKind.addPilots
        : f.needsTasks
        ? NextStepKind.chooseTasks
        : NextStepKind.drawMatrix;
  }
  if (f.configDrift.isNotEmpty) {
    return NextStepKind.redrawMatrix;
  }
  if (f.needsTasks) {
    return NextStepKind.chooseTasks;
  }
  // A Configuring contest that has a matrix and no drift is ready to score.
  return f.contest.scoringAccess == ScoringAccess.open
      ? NextStepKind.enterScores
      : NextStepKind.startScoring;
}

const _afterDismissal = NextStep(
  kind: NextStepKind.continueScoringAfterDismissal,
  title: 'Continue scoring',
  body: NextStepCopy.afterDismissalBody,
  primary: NextStepAction(
    label: 'Open Scoring',
    target: NextStepTarget.scoring,
  ),
);

String _place(int round, int group) =>
    'round $round, group ${NextStepText.group(group)}';

NextStepAction _openScoringAt(int round, int group) => NextStepActions.scoring(
  'Open Scoring at ${_place(round, group)}',
  round: round,
  group: group,
);

/// Where to go on scoring: where the last score was entered, or, when that
/// round has no task and so can't take scores, the next round that has one.
/// `null` when no round has a task, or nothing is scored in a contest without
/// tasks.
({int round, int group})? _scoringPlace(WorkspaceFacts f) {
  final current = f.currentGroup;
  final withTask = f.roundTasks?.withTask;
  if (current != null &&
      (withTask == null || withTask.contains(current.roundOrdinal))) {
    return (round: current.roundOrdinal, group: current.groupNumber);
  }
  if (withTask == null || withTask.isEmpty) {
    return null;
  }
  final round = withTask.firstWhere(
    (round) => round > (current?.roundOrdinal ?? 0),
    orElse: () => withTask.first,
  );
  return (round: round, group: 1);
}

/// Opens scoring while other rounds still need a task. `null` when no round
/// can take scores.
NextStepAction? _scoringMeanwhile(WorkspaceFacts f) =>
    switch (_scoringPlace(f)) {
      (:final round, :final group) => _openScoringAt(round, group),
      null => null,
    };

NextStep _build(NextStepKind kind, WorkspaceFacts f, AppLocalizations l10n) {
  switch (kind) {
    case NextStepKind.publishResults:
      return NextStep(
        kind: kind,
        title: 'Publish results',
        body: NextStepCopy.publishBody(f),
        primary: NextStepAction(
          label: 'Publish results…',
          target: NextStepTarget.publish,
          enabled: !f.isOffline,
          disabledNote: f.isOffline ? 'Needs a connection.' : null,
        ),
      );
    case NextStepKind.viewReports:
      return NextStep(
        kind: kind,
        title: 'View reports',
        body: NextStepCopy.reportsBody(f),
        primary: const NextStepAction(
          label: 'Open Reports',
          target: NextStepTarget.reports,
        ),
      );
    case NextStepKind.finishConfiguration:
      return NextStep(
        kind: kind,
        title: 'Finish the configuration',
        body: NextStepCopy.finishConfigurationBody(f),
        primary: NextStepActions.openConfiguration,
      );
    case NextStepKind.addPilots:
      return NextStep(
        kind: kind,
        title: 'Add at least 2 scoring pilots',
        body: NextStepCopy.addPilotsBody(f),
        primary: NextStepActions.openParticipants,
      );
    case NextStepKind.chooseTasks:
      return NextStep(
        kind: kind,
        title: NextStepCopy.chooseTasksTitle(f, l10n),
        body: NextStepCopy.chooseTasksBody(f, l10n),
        primary: NextStepAction(
          label: l10n.workspaceTasksChoose,
          target: NextStepTarget.matrix,
        ),
        secondary: f.contest.lifecycleState == LifecycleState.running
            ? _scoringMeanwhile(f)
            : null,
      );
    case NextStepKind.drawMatrix:
      return NextStep(
        kind: kind,
        title: 'Draw the matrix',
        body: NextStepCopy.drawMatrixBody(f, l10n),
        primary: NextStepActions.goToMatrix,
      );
    case NextStepKind.redrawMatrix:
      return NextStep(
        kind: kind,
        title: 'Redraw the matrix',
        body: NextStepCopy.redrawBody,
        reason: NextStepReason(
          lead: 'Changed since the draw:',
          text: f.configDrift.join(' '),
          tone: NextStepTone.warning,
        ),
        primary: NextStepActions.redrawUnscored,
      );
    case NextStepKind.startScoring:
      return NextStep(
        kind: kind,
        title: 'Start scoring',
        body: NextStepCopy.startScoringBody(f),
        primary: const NextStepAction(
          label: 'Open online scoring',
          target: NextStepTarget.openScoring,
          busyLabel: 'Opening…',
        ),
        secondary: NextStepActions.scoring('Enter scores', round: 1, group: 1),
      );
    case NextStepKind.enterScores:
      return NextStep(
        kind: kind,
        title: 'Enter scores for round 1, group A',
        body: NextStepCopy.enterScoresBody,
        primary: NextStepActions.scoring(
          'Open Scoring at round 1, group A',
          round: 1,
          group: 1,
        ),
      );
    case NextStepKind.continueScoring:
      final current = f.currentGroup;
      final place = _scoringPlace(f);
      final round = place?.round ?? current?.roundOrdinal ?? 1;
      final group = place?.group ?? current?.groupNumber ?? 1;
      return NextStep(
        kind: kind,
        title: 'Continue scoring: ${_place(round, group)}',
        // The progress in the text is that of the current group.
        body: round == current?.roundOrdinal
            ? NextStepCopy.continueScoringBody(f)
            : NextStepCopy.openScoringBody,
        primary: _openScoringAt(round, group),
      );
    case NextStepKind.drawNextSeededRound:
      final round = f.roundCount + 1;
      return NextStep(
        kind: kind,
        title: 'Draw round $round',
        body: NextStepCopy.drawNextBody(round),
        primary: NextStepAction(
          label: 'Go to Matrix to draw round $round',
          target: NextStepTarget.matrix,
          round: round,
          matrixIntent: MatrixIntent.addRounds,
        ),
      );
    case NextStepKind.completeAllScores:
    case NextStepKind.completeIdle:
      return NextStep(
        kind: kind,
        isSuggestion: true,
        title: 'Complete the contest',
        body: NextStepCopy.completeBody,
        reason: kind == NextStepKind.completeAllScores
            ? NextStepCopy.allScoresReason(f)
            : NextStepCopy.idleReason(f),
        primary: NextStepActions.completeContest,
        secondary: NextStepActions.notYet,
      );
    case NextStepKind.continueScoringAfterDismissal:
    case NextStepKind.unlock:
      throw StateError('$kind is not chosen by a rule');
  }
}
