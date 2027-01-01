import 'package:flutter_test/flutter_test.dart';
import 'package:soar_score_contest/l10n/app_localizations_de.dart';
import 'package:soar_score_contest/services/matrix/matrix_page_data.dart';
import 'package:soar_score_contest/services/workspace/checklist/checklist_item.dart';
import 'package:soar_score_contest/services/workspace/checklist/setup_checklist.dart';
import 'package:soar_score_contest/services/workspace/next_step/next_step_kind.dart';
import 'package:soar_score_contest/services/workspace/next_step/next_step_resolver.dart';
import 'package:soar_score_contest/services/workspace/next_step/next_step_target.dart';
import 'package:soar_score_contest/services/workspace/workspace_facts.dart';
import 'package:soar_score_core/soar_score_core.dart';

import '../../support/matrix_test_support.dart';
import '../../support/next_step_support.dart';
import '../../support/workspace_facts_support.dart';

/// Facts for an F3K contest flown for [tasks].
WorkspaceFacts _facts(
  Map<int, String> tasks, {
  LifecycleState state = LifecycleState.configuring,
  AdminLock lock = AdminLock.unlocked,
  CurrentMatrix? matrix,
  Map<(int, int), DateTime> scored = const {},
  List<ContestParticipation>? participations,
}) => WorkspaceFacts.derive(
  data: MatrixPageData(
    contest: matrixContest(state: state, lock: lock),
    configuration: f3kConfiguration(tasks),
    participations: participations ?? matrixParticipations(),
    profiles: matrixProfiles(),
    teams: const [],
    memberships: const [],
    matrix: matrix ?? CurrentMatrix(),
  ),
  scores: matrix == null ? null : scoresFor(matrix, scored),
);

SetupChecklist _checklist(WorkspaceFacts facts) =>
    SetupChecklist.resolve(facts, formatSavedAt: (_) => 'today');

ChecklistItem _row(WorkspaceFacts facts, ChecklistItemId id) =>
    _checklist(facts).required.singleWhere((item) => item.id == id);

void main() {
  group('next step before the draw', () {
    test('is Choose tasks when none is chosen', () {
      final step = stepAt(_facts(const {}));
      expect(step.kind, NextStepKind.chooseTasks);
      expect(step.title, 'Choose tasks');
      expect(
        step.body,
        'Every round needs a task before the matrix can be drawn. Choose '
        'them on the Matrix page.',
      );
      expect(step.primary.label, 'Choose tasks');
      expect(step.primary.target, NextStepTarget.matrix);
      expect(step.secondary, isNull);
    });

    test('names a round left out', () {
      final step = stepAt(_facts(const {1: 'A10', 3: 'G'}));
      expect(step.title, 'Choose tasks');
      expect(step.body, startsWith('Round 2 needs a task. Every round'));
    });

    test('leaves out a task stored far beyond the last possible round', () {
      final facts = _facts(const {1: 'A10', 2: 'G', 900000000: 'D'});
      expect(facts.roundTasks!.rounds, 2);
      expect(facts.roundTasks!.missing, isEmpty);
    });

    test('is adding pilots first', () {
      final step = stepAt(_facts(const {}, participations: const []));
      expect(step.kind, NextStepKind.addPilots);
    });

    test('is Draw the matrix, with the tasks, once every round has one', () {
      final step = stepAt(_facts(const {1: 'A10', 2: 'G'}));
      expect(step.kind, NextStepKind.drawMatrix);
      expect(step.body, contains(' 2 rounds, all with a task. The draw '));
    });

    test('does not mention tasks for another discipline', () {
      final step = stepAt(stepFacts());
      expect(step.kind, NextStepKind.drawMatrix);
      expect(step.body, isNot(contains('task')));
    });

    test('is unlocking when administration is locked', () {
      final step = stepAt(_facts(const {}, lock: AdminLock.locked));
      expect(step.kind, NextStepKind.unlock);
      expect(step.title, 'Choose tasks');
      expect(
        step.body,
        'Administration is locked, so tasks can’t change until you unlock it.',
      );
      expect(step.note, 'Then choose tasks.');
    });

    test('is in the language of the app', () {
      final step = resolveNextStep(
        _facts(const {}),
        now: at(0),
        l10n: AppLocalizationsDe(),
      );
      expect(step.title, 'Aufgaben wählen');
    });
  });

  group('next step on a drawn matrix', () {
    test('names the round without a task before scoring starts', () {
      final step = stepAt(
        _facts(
          const {1: 'A10'},
          state: LifecycleState.ready,
          matrix: drawnMatrix(),
        ),
      );
      expect(step.kind, NextStepKind.chooseTasks);
      expect(step.title, 'Round 2 needs a task');
      expect(step.body, contains('can’t take scores'));
      expect(step.secondary, isNull);
    });

    test('names it while running, and still opens scoring', () {
      final step = stepAt(
        _facts(
          const {1: 'A10'},
          state: LifecycleState.running,
          matrix: drawnMatrix(scored: (1, 0)),
          scored: {(1, 1): at(0)},
        ),
      );
      expect(step.title, 'Round 2 needs a task');
      expect(step.secondary!.label, 'Open Scoring at round 1, group A');
      expect(step.secondary!.round, 1);
    });

    test('opens scoring at a round with a task when no score is left', () {
      final step = stepAt(
        _facts(
          const {2: 'A10'},
          state: LifecycleState.running,
          matrix: drawnMatrix(),
        ),
      );
      expect(step.title, 'Round 1 needs a task');
      expect(step.secondary!.label, 'Open Scoring at round 2, group A');
      expect(step.secondary!.round, 2);
      expect(step.secondary!.group, 1);
    });

    test('does not open scoring when no round has a task', () {
      final step = stepAt(
        _facts(const {}, state: LifecycleState.running, matrix: drawnMatrix()),
      );
      expect(step.kind, NextStepKind.chooseTasks);
      expect(step.secondary, isNull);
    });

    test('ignores a round that already has a score', () {
      final step = stepAt(
        _facts(
          const {2: 'A10'},
          state: LifecycleState.running,
          matrix: drawnMatrix(scored: (1, 0)),
          scored: {(1, 1): at(0)},
        ),
      );
      expect(step.kind, NextStepKind.continueScoring);
      // Round 1 can't take scores without a task.
      expect(step.title, 'Continue scoring: round 2, group A');
      expect(step.body, 'Open Scoring to continue.');
      expect(step.primary.round, 2);
      expect(step.primary.group, 1);
    });

    test('opens scoring past a scored round that has no task', () {
      WorkspaceFacts facts(Map<int, String> tasks) {
        final drawn = drawnMatrix(scored: (1, 0));
        return _facts(
          tasks,
          state: LifecycleState.running,
          matrix: CurrentMatrix(
            revision: drawn.revision,
            rounds: [
              ...drawn.rounds,
              Round(
                id: Id.parse('019c0000-0000-7000-8000-000200000003'),
                contestId: contestId,
                matrixRevisionId: drawn.rounds.first.matrixRevisionId,
                ordinal: 3,
                groupCount: 2,
                status: RoundStatus.open,
              ),
            ],
            groups: drawn.groups,
            assignments: drawn.assignments,
            progress: drawn.progress,
          ),
          scored: {(1, 1): at(0)},
        );
      }

      final step = stepAt(facts(const {3: 'A10'}));
      expect(step.title, 'Round 2 needs a task');
      expect(step.secondary!.label, 'Open Scoring at round 3, group A');
      expect(stepAt(facts(const {})).secondary, isNull);
    });

    test('ignores a cancelled round', () {
      final step = stepAt(
        _facts(
          const {1: 'A10'},
          state: LifecycleState.ready,
          matrix: drawnMatrix(round2Status: RoundStatus.cancelled),
        ),
      );
      expect(step.kind, NextStepKind.startScoring);
    });

    test('asks for nothing when every round is cancelled', () {
      final drawn = drawnMatrix(round2Status: RoundStatus.cancelled);
      final step = stepAt(
        _facts(
          const {},
          state: LifecycleState.ready,
          matrix: CurrentMatrix(
            revision: drawn.revision,
            rounds: [drawn.rounds.last],
            groups: drawn.groups,
            assignments: [
              for (final a in drawn.assignments)
                if (a.scheduledRoundId == drawn.rounds.last.id) a,
            ],
          ),
        ),
      );
      expect(step.kind, NextStepKind.startScoring);
    });

    test('comes back once the suggestion to complete is dismissed', () {
      final facts = _facts(
        const {1: 'A10'},
        state: LifecycleState.running,
        matrix: drawnMatrix(scored: (1, 0)),
        scored: {(1, 1): at(0)},
      );
      const twoDays = 48 * 60;
      expect(stepAt(facts, minutes: twoDays).kind, NextStepKind.completeIdle);
      expect(
        stepAt(facts, minutes: twoDays, dismissed: true).kind,
        NextStepKind.chooseTasks,
      );
    });
  });

  group('setup checklist', () {
    test('has a tasks row before the matrix, five required in all', () {
      final list = _checklist(_facts(const {1: 'A10', 2: 'G'}));
      expect(list.required.map((item) => item.id), [
        ChecklistItemId.configuration,
        ChecklistItemId.discipline,
        ChecklistItemId.pilots,
        ChecklistItemId.tasks,
        ChecklistItemId.matrix,
      ]);
      expect(list.summary, '4 of 5 required items done');
    });

    test('has no tasks row for another discipline', () {
      final list = _checklist(stepFacts());
      expect(list.required, hasLength(4));
      expect(
        list.required.map((item) => item.id),
        isNot(contains(ChecklistItemId.tasks)),
      );
    });

    test('is done with the number of rounds', () {
      final row = _row(_facts(const {1: 'A10', 2: 'G'}), ChecklistItemId.tasks);
      expect(row.status, ChecklistStatus.done);
      expect(row.title, 'Every round has a task');
      expect(row.detail, '2 rounds');
      expect(row.target, ChecklistTarget.matrix);
    });

    test('is to do without tasks, and the matrix waits for them', () {
      final facts = _facts(const {});
      final row = _row(facts, ChecklistItemId.tasks);
      expect(row.status, ChecklistStatus.todo);
      expect(row.title, 'No tasks chosen yet');
      expect(
        _row(facts, ChecklistItemId.matrix).detail,
        'Can be drawn once the items above are done.',
      );
    });

    test('is missing with the rounds that need one', () {
      final row = _row(_facts(const {1: 'A10', 4: 'G'}), ChecklistItemId.tasks);
      expect(row.status, ChecklistStatus.missing);
      expect(row.title, 'Rounds 2 and 3 need a task');
    });

    test('asks for no landing table', () {
      final row = _row(_facts(const {1: 'A10'}), ChecklistItemId.discipline);
      expect(row.status, ChecklistStatus.done);
      expect(row.title, 'Discipline');
      expect(row.detail, 'F3K · no house rules');
    });
  });
}
