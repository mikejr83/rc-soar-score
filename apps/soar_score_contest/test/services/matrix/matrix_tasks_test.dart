import 'package:flutter_test/flutter_test.dart';
import 'package:soar_score_contest/services/matrix/matrix_page_data.dart';
import 'package:soar_score_contest/services/matrix/matrix_tasks.dart';
import 'package:soar_score_core/soar_score_core.dart';

import '../../support/matrix_test_support.dart';

MatrixPageData _data(
  ContestConfigurationRevision? configuration, {
  Contest? contest,
  CurrentMatrix? matrix,
}) => MatrixPageData(
  contest: contest ?? matrixContest(),
  configuration: configuration,
  participations: matrixParticipations(),
  profiles: matrixProfiles(),
  teams: const [],
  memberships: const [],
  matrix: matrix ?? CurrentMatrix(),
);

Object? _saved(MatrixPageData data, {Map<int, F3kTask> changed = const {}}) =>
    data.taskRequest(changed: changed)?.config.core['round_tasks'];

void main() {
  test('only a discipline with tasks uses them', () {
    expect(_data(f3kConfiguration(const {})).usesTasks, isTrue);
    expect(_data(matrixConfiguration()).usesTasks, isFalse);
    expect(_data(null).usesTasks, isFalse);
  });

  test('options that can not be read turn tasks off, so none is lost', () {
    final data = _data(
      f3kConfiguration({1: 'D'}, core: const {'draw_mode': 'nonsense'}),
    );
    expect(data.options, isNull);
    expect(data.usesTasks, isFalse);
  });

  test('a save changes only the tasks, in round order', () {
    final data = _data(
      f3kConfiguration(
        {1: 'D', 3: 'G'},
        core: const {'teams_enabled': true, 'team_pilot_count': 3},
      ),
    );
    final request = data.taskRequest(
      changed: {2: f3kTaskForCode('F')!},
      remove: (round) => round > 2,
    )!;
    expect(request.baseRevisionNumber, 14);
    expect(request.disciplineProfileId, SystemDisciplineProfiles.f3kId);
    expect(request.config.core['teams_enabled'], isTrue);
    expect(request.config.core['round_tasks'], [
      {'round': 1, 'task': 'D'},
      {'round': 2, 'task': 'F'},
    ]);
  });

  test('nothing is saved when nothing changes', () {
    final data = _data(f3kConfiguration({1: 'D'}));
    expect(_saved(data), isNull);
    expect(_saved(data, changed: {1: f3kTaskForCode('D')!}), isNull);
    expect(_saved(data, changed: {1: f3kTaskForCode('F')!}), hasLength(1));
  });

  test('a locked or completed contest takes no task changes', () {
    final configuration = f3kConfiguration(const {});
    bool editable(Contest contest) =>
        _data(configuration, contest: contest).tasksEditable;
    expect(editable(matrixContest()), isTrue);
    expect(editable(matrixContest(state: LifecycleState.running)), isTrue);
    expect(editable(matrixContest(lock: AdminLock.locked)), isFalse);
    expect(editable(matrixContest(state: LifecycleState.completed)), isFalse);
  });

  test('drawn rounds without a task are found, scored ones are not', () {
    final data = _data(
      f3kConfiguration(const {}),
      matrix: drawnMatrix(scored: (1, 0)),
    );
    expect(data.scoredRounds, {1});
    expect(data.drawnRoundsWithoutTask, [2]);
  });
}
