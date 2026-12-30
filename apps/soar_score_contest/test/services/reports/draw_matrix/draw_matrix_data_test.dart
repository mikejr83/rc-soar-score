import 'package:flutter_test/flutter_test.dart';
import 'package:soar_score_core/soar_score_core.dart';
import 'package:soar_score_contest/services/reports/draw_matrix/draw_matrix_data.dart';

import '../../../support/draw_matrix_support.dart';
import '../../../support/matrix_test_support.dart';
import '../../../support/workspace_facts_support.dart';

void main() {
  test('arranges the rounds by group, pilots in lane order', () {
    final data = DrawMatrixData.of(drawnPage(lanes: true));
    expect(data.hasLanes, isTrue);
    expect(data.rounds.map((r) => r.ordinal), [1, 2]);
    final round1 = data.rounds.first;
    expect(round1.groups.map((g) => g.label), ['A', 'B']);
    expect(round1.groups.first.pilots.map((p) => p.name), [
      'Ray, Bo',
      'Lee, Ann',
    ]);
    expect(round1.groups.first.pilots.map((p) => p.lane), [1, 2]);
    expect(round1.groups.last.pilots.map((p) => p.name), [
      'Fox, Cy',
      'Park, Di',
    ]);
  });

  test('without lanes there is no lane and no Lane column', () {
    final data = DrawMatrixData.of(drawnPage());
    expect(data.hasLanes, isFalse);
    expect(data.rounds.first.groups.first.pilots.first.lane, isNull);
  });

  test('group letters carry on past Z', () {
    expect(DrawMatrixData.groupLabel(0), 'A');
    expect(DrawMatrixData.groupLabel(25), 'Z');
    expect(DrawMatrixData.groupLabel(26), 'AA');
    expect(DrawMatrixData.groupLabel(27), 'AB');
  });

  test('a whole-group re-flight follows its source group, named for it', () {
    final (:matrix, :reFlight) = drawnMatrixWithReFlight();
    final data = DrawMatrixData.of(
      workspaceData(matrix: matrix, reFlights: [reFlight]),
    );
    final round1 = data.rounds.first;
    expect(round1.groups.map((g) => (g.label, g.reFlight)), [
      ('A', null),
      ('A', 1),
      ('B', null),
    ]);
    expect(round1.groups[1].pilots.map((p) => p.name), ['Lee, Ann', 'Ray, Bo']);
    // Round 2 has no re-flight, so it prints no group for it.
    expect(data.rounds.last.groups.map((g) => (g.label, g.reFlight)), [
      ('A', null),
      ('B', null),
    ]);
  });

  test('a cancelled re-flight is not printed', () {
    final (:matrix, :reFlight) = drawnMatrixWithReFlight(cancelled: true);
    final data = DrawMatrixData.of(
      workspaceData(matrix: matrix, reFlights: [reFlight]),
    );
    expect(data.rounds.first.groups.map((g) => (g.label, g.reFlight)), [
      ('A', null),
      ('B', null),
    ]);
  });

  test('a genuinely empty regular group still prints', () {
    final (:matrix, :reFlight) = drawnMatrixWithReFlight();
    final emptied = CurrentMatrix(
      revision: matrix.revision,
      rounds: matrix.rounds,
      groups: matrix.groups,
      // Nobody in group B of round 2.
      assignments: [
        for (final a in matrix.assignments)
          if (!(a.scheduledRoundId == matrix.rounds.last.id && a.group == 2)) a,
      ],
    );
    final data = DrawMatrixData.of(
      workspaceData(matrix: emptied, reFlights: [reFlight]),
    );
    final round2 = data.rounds.last;
    expect(round2.groups.map((g) => (g.label, g.reFlight)), [
      ('A', null),
      ('B', null),
    ]);
    expect(round2.groups.last.pilots, isEmpty);
  });

  test('a round carries the task the contest has for it', () {
    final data = DrawMatrixData.of(
      workspaceData(
        matrix: drawnMatrix(),
        core: {
          'round_tasks': [
            {'round': 2, 'task': 'C5'},
          ],
        },
      ),
    );

    expect([for (final round in data.rounds) round.task?.code], [null, 'C5']);
  });
}
