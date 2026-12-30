import 'package:flutter_test/flutter_test.dart';
import 'package:soar_score_contest/services/new_contest/contest_creator.dart';
import 'package:soar_score_contest/services/new_contest/contest_draft.dart';
import 'package:soar_score_contest/services/new_contest/copy_mode.dart';
import 'package:soar_score_contest/services/new_contest/copy_source.dart';
import 'package:soar_score_contest/services/new_contest/draft_copy.dart';
import 'package:soar_score_contest/services/new_contest/draft_participant.dart';
import 'package:soar_score_contest/services/new_contest/draft_tasks.dart';
import 'package:soar_score_contest/services/new_contest/draft_validation.dart';
import 'package:soar_score_contest/services/new_contest/draw_settings.dart';
import 'package:soar_score_contest/services/new_contest/scoring_settings.dart';
import 'package:soar_score_contest/services/new_contest/wizard_discipline.dart';
import 'package:soar_score_contest/services/new_contest/wizard_step.dart';
import 'package:soar_score_contest/services/participants/participant_option.dart';
import 'package:soar_score_core/soar_score_core.dart';

import '../../support/new_contest_test_support.dart';

const _six = {1: 'G', 2: 'A10', 3: 'H', 4: 'C3', 5: 'E10', 6: 'K'};

ContestDraft _f3k({
  String? rounds,
  Map<int, String> tasks = _six,
  DrawSettings draw = const DrawSettings(),
}) => ContestDraft(
  discipline: WizardDiscipline.f3k,
  roundTasks: tasks,
  draw: draw.copyWith(rounds: rounds),
);

List<DraftParticipant> _pilots(int n, {int team = 0}) => [
  for (var i = 0; i < n; i++)
    DraftParticipant(
      profileId: Id.parse(
        '019c0000-0000-7000-8000-0000000002${i.toString().padLeft(2, '0')}',
      ),
      name: 'Pilot $i',
      team: i < team ? 'Gators' : '',
    ),
];

CopySource _source(WizardDiscipline discipline, CoreOptions options) =>
    CopySource(
      contest: sourceContest(name: 'Spring Hand Launch'),
      discipline: discipline,
      options: options,
    );

void main() {
  group('rounds', () {
    test('fewer rounds hide the last tasks and more bring them back', () {
      final four = _f3k(rounds: '4');
      expect(four.tasksInEffect.keys, [1, 2, 3, 4]);
      expect(DraftValidation.tasks(four), isTrue);

      final again = four.copyWith(draw: four.draw.copyWith(rounds: '8'));
      expect(again.tasksInEffect[6]!.code, 'K');
      expect(again.roundsWithoutTask, [7, 8]);
      expect(DraftValidation.tasks(again), isFalse);
    });

    test('hidden tasks are not created', () {
      expect(ContestCreator.coreOptionsOf(_f3k(rounds: '2'))['round_tasks'], [
        {'round': 1, 'task': 'G'},
        {'round': 2, 'task': 'A10'},
      ]);
    });

    test('a number that is not valid has no rounds, so nothing is lost', () {
      final typing = _f3k(rounds: '');
      expect(typing.taskRounds, 0);
      expect(DraftValidation.tasks(typing), isFalse);
      expect(typing.roundTasks, _six);
      expect(_f3k(rounds: '600').taskRounds, 0);
    });

    test('at least five are suggested, following the dropped round', () {
      expect(_f3k().roundsText, '6');
      final early = _f3k().copyWith(
        scoring: ScoringSettings.defaultsFor(WizardDiscipline.f3k)
            .copyWith(firstDrop: '3'),
      );
      expect(early.roundsText, '5');
    });
  });

  group('discipline', () {
    test('F3K takes its defaults from the profile and has the extra step', () {
      final settings = ScoringSettings.defaultsFor(WizardDiscipline.f3k);
      expect(settings.dropAfterRounds, [6]);
      expect(settings.decimalPlaces, 1);
      expect(settings.tiebreakerEnabled, isTrue);
      expect(WizardStep.of(WizardDiscipline.f3k), WizardStep.values);
      expect(
        WizardStep.of(WizardDiscipline.f5j),
        isNot(contains(WizardStep.tasks)),
      );
    });

    test('leaving F3K clears every task and the step it had', () {
      final left = _f3k(rounds: '4')
          .copyWith(visitedThrough: 8, tasksCopiedFrom: 'Spring')
          .withDiscipline(WizardDiscipline.f5j);
      expect(left.roundTasks, isEmpty);
      expect(left.tasksCopiedFrom, isNull);
      expect(left.visitedThrough, 7);
      expect(
        ContestCreator.coreOptionsOf(left),
        isNot(contains('round_tasks')),
      );
    });

    test('choosing F3K clears a seeded draw for good', () {
      const seeded = ContestDraft(
        discipline: WizardDiscipline.f5j,
        draw: DrawSettings(drawMode: DrawMode.seededManOnMan),
      );
      final f3k = seeded.withDiscipline(WizardDiscipline.f3k);
      expect(f3k.draw.seeded, isFalse);
      expect(f3k.withDiscipline(WizardDiscipline.f5j).draw.seeded, isFalse);
    });

    test('a stored seeded F3K draft is still drawn Man on Man', () {
      final draft = _f3k(
        draw: const DrawSettings(drawMode: DrawMode.seededManOnMan),
      );
      expect(draft.drawSettings.seeded, isFalse);
      expect(
        ContestCreator.coreOptionsOf(draft)['draw_mode'],
        DrawMode.standardManOnMan.json,
      );
    });

    test('F3K never has lanes, chosen, copied or stored', () {
      const lanes = DrawSettings(laneMode: LaneMode.random);
      const f5j = ContestDraft(discipline: WizardDiscipline.f5j, draw: lanes);
      expect(f5j.drawSettings.laneMode, LaneMode.random);
      expect(
        f5j.withDiscipline(WizardDiscipline.f3k).draw.laneMode,
        LaneMode.none,
      );
      final copied = const ContestDraft().withSource(
        _source(WizardDiscipline.f3k, CoreOptions(laneMode: LaneMode.random)),
      );
      expect(copied.draw.laneMode, LaneMode.none);
      expect(
        ContestCreator.coreOptionsOf(_f3k(draw: lanes))['lane_mode'],
        LaneMode.none.json,
      );
    });

    test('only F3K saves the tie-breaker', () {
      expect(
        ContestCreator.coreOptionsOf(_f3k())['tiebreaker_enabled'],
        isTrue,
      );
      expect(
        ContestCreator.coreOptionsOf(
          const ContestDraft(discipline: WizardDiscipline.f5j),
        )['tiebreaker_enabled'],
        isFalse,
      );
    });
  });

  group('copying', () {
    test('an F3K contest brings its tasks, rounds and tie-breaker', () {
      final copied = const ContestDraft(copyMode: CopyMode.configuration)
          .withSource(
            _source(
              WizardDiscipline.f3k,
              CoreOptions(
                roundTasks: const [
                  RoundTask(round: 1, task: 'G'),
                  RoundTask(round: 3, task: 'M'),
                ],
              ),
            ),
          );
      expect(copied.discipline, WizardDiscipline.f3k);
      expect(copied.tasksInEffect.map((r, t) => MapEntry(r, t.code)), {
        1: 'G',
        3: 'M',
      });
      expect(copied.taskRounds, 3);
      expect(copied.roundsWithoutTask, [2]);
      expect(copied.tasksCopiedFrom, 'Spring Hand Launch');
      expect(copied.scoringSettings.tiebreakerEnabled, isFalse);
    });

    test('a contest of another discipline replaces and clears the tasks', () {
      final copied = _f3k()
          .copyWith(visitedThrough: 8)
          .withSource(_source(WizardDiscipline.f3j, CoreOptions()));
      expect(copied.discipline, WizardDiscipline.f3j);
      expect(copied.roundTasks, isEmpty);
      expect(copied.tasksCopiedFrom, isNull);
      expect(copied.visitedThrough, 7);
    });

    test('an F3K contest without tasks says nothing was copied', () {
      final copied = const ContestDraft().withSource(
        _source(WizardDiscipline.f3k, CoreOptions()),
      );
      expect(copied.roundTasks, isEmpty);
      expect(copied.tasksCopiedFrom, isNull);
      // This configuration drops no round, so the general default applies.
      expect(copied.taskRounds, 8);
    });
  });

  group('groups of fewer than five', () {
    GroupPlan plan(
      int pilots, {
      String? groups,
      int team = 0,
      WizardDiscipline discipline = WizardDiscipline.f3k,
    }) => GroupPlan.of(
      ContestDraft(
        discipline: discipline,
        options: const {ParticipantOption.teams},
        participants: _pilots(pilots, team: team),
        draw: DrawSettings(groups: groups, teamProtection: team > 0),
      ),
    );

    test('says that fewer groups would fix it', () {
      final small = plan(14, groups: '3');
      expect(small.smallGroupCause, SmallGroupCause.tooManyGroups);
      expect(small.smallGroups, 1);
      expect(small.recommendedGroups, 2);
      expect(small.ok, isTrue);
    });

    test('says when team protection forces it', () {
      final small = plan(12, team: 3);
      expect(small.groups, 3);
      expect(small.smallGroupCause, SmallGroupCause.teamProtection);
      expect(small.smallGroups, 3);
    });

    test('says when there are too few pilots', () {
      expect(
        plan(4, groups: '1').smallGroupCause,
        SmallGroupCause.tooFewPilots,
      );
    });

    test('is silent at five, for other disciplines, and when blocked', () {
      expect(plan(10).smallGroupCause, isNull);
      expect(plan(8, discipline: WizardDiscipline.f5j).smallGroupCause, isNull);
      final blocked = plan(4, groups: '3');
      expect(blocked.ok, isFalse);
      expect(blocked.smallGroupCause, isNull);
    });
  });
}
