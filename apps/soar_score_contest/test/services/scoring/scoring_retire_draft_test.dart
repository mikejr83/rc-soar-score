import 'package:flutter_test/flutter_test.dart';
import 'package:http/testing.dart';
import 'package:soar_score_api/soar_score_api.dart';
import 'package:soar_score_contest/services/scoring/scoring_controller.dart';
import 'package:soar_score_contest/services/scoring/scoring_row.dart';

import '../../support/matrix_test_support.dart';
import '../../support/scoring_test_support.dart';

const _score = {'time_flown': 480, 'launch_height': 150};

Future<(ScoringController, ScoringServer)> _open() async {
  final server = ScoringServer()..seedScore(scoringAssignmentId(1, 1), _score);
  final c = ScoringController(
    client: ApiClient(
      baseUrl: Uri.parse('http://localhost'),
      httpClient: MockClient(server.handle),
    ),
    contestId: contestId,
    round: 1,
    group: 1,
  );
  addTearDown(c.dispose);
  await c.load();
  return (c, server);
}

ScoringRow _row(ScoringController c) =>
    c.rows.firstWhere((r) => r.id == scoringAssignmentId(1, 1));

void main() {
  test('retiring from a later round keeps the typed correction', () async {
    final (c, _) = await _open();
    c.draftOf(_row(c)).setHeight('99');
    expect(c.hasUnsavedInput(_row(c)), isTrue);

    await c.retire(_row(c), round: 2);

    expect(_row(c).retired, isFalse);
    expect(c.hasUnsavedInput(_row(c)), isTrue);
    expect(c.draftOf(_row(c)).heightText, '99');
  });

  test(
    'retiring from the round in view drops the draft of the closed row',
    () async {
      final (c, _) = await _open();
      c.draftOf(_row(c)).setHeight('99');

      await c.retire(_row(c), round: 1);

      expect(_row(c).retired, isTrue);
      expect(c.hasUnsavedInput(_row(c)), isFalse);
    },
  );

  test('reinstating drops the draft', () async {
    final (c, server) = await _open();
    server.matrixServer.retirements[1] = 2;
    await c.refresh();
    c.draftOf(_row(c)).setHeight('99');

    await c.reinstate(_row(c));

    expect(c.hasUnsavedInput(_row(c)), isFalse);
  });
}
