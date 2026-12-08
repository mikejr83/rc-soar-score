import 'package:flutter_test/flutter_test.dart';
import 'package:http/testing.dart';
import 'package:soar_score_api/soar_score_api.dart';
import 'package:soar_score_contest/services/scoring/retire_impact.dart';
import 'package:soar_score_contest/services/scoring/scoring_controller.dart';
import 'package:soar_score_contest/services/scoring/scoring_row.dart';
import 'package:soar_score_core/soar_score_core.dart';

import '../../support/matrix_test_support.dart';
import '../../support/scoring_test_support.dart';

const _score = {'time_flown': 480, 'launch_height': 150};

/// The drawn matrix with the round 2 flight of pilot 1 scheduled in
/// [scheduled] and credited to [credited], as a moved flight is.
CurrentMatrix _withCredit({required int scheduled, required int credited}) {
  final base = drawnMatrix();
  Id round(int n) => base.rounds.firstWhere((r) => r.ordinal == n).id;
  final source = scoringAssignmentId(2, 1);
  return CurrentMatrix(
    revision: base.revision,
    rounds: base.rounds,
    groups: base.groups,
    assignments: [
      for (final a in base.assignments)
        if (a.id != source)
          a
        else
          MatrixAssignment(
            id: a.id,
            contestId: a.contestId,
            matrixRevisionId: a.matrixRevisionId,
            contestParticipationId: a.contestParticipationId,
            scheduledRoundId: round(scheduled),
            creditedRoundId: round(credited),
            group: a.group,
            lane: a.lane,
            assignmentType: AssignmentType.moved,
            sourceAssignmentId: scoringAssignmentId(1, 1),
            reason: 'moved for the test',
            actorId: a.actorId,
            createdAt: a.createdAt,
          ),
    ],
    progress: base.progress,
  );
}

Future<ScoringController> _open(ScoringServer server) async {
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
  return c;
}

ScoringRow _row(ScoringController c, int pilot) =>
    c.rows.firstWhere((r) => r.id == scoringAssignmentId(1, pilot));

void main() {
  test('a flight scheduled in the retirement round is named although it is '
      'credited to an earlier round', () async {
    final server = ScoringServer(matrix: _withCredit(scheduled: 2, credited: 1))
      ..seedPendingSubmission(scoringAssignmentId(2, 1), _score);
    final c = await _open(server);

    final impact = RetireImpact.retire(c.data!, _row(c, 1), 2);

    expect(impact.stranded.map((e) => (e.round, e.waiting)), [(2, true)]);
    // Pilot 1 has no score in round 1, so retiring from round 1 strands the
    // round 2 flight as well and no later round is left to suggest.
    expect(impact.alternative, isNull);
  });

  test('a flight credited to the retirement round is named although it is '
      'scheduled earlier', () async {
    final server = ScoringServer(matrix: _withCredit(scheduled: 1, credited: 2))
      ..seedScore(scoringAssignmentId(2, 1), _score);
    final c = await _open(server);

    final impact = RetireImpact.retire(c.data!, _row(c, 1), 2);

    expect(impact.stranded.map((e) => (e.round, e.waiting)), [(1, false)]);
  });

  test('the alternative is rule R from the last entry of either round and '
      'carries its own counts', () async {
    final server = ScoringServer()
      ..seedScore(scoringAssignmentId(1, 2), _score);
    final c = await _open(server);

    final impact = RetireImpact.retire(c.data!, _row(c, 2), 1);

    expect(impact.suggestedRound, 2);
    expect(impact.alternative!.fromRound, 2);
    expect(impact.alternative!.stranded, isEmpty);
    expect(impact.alternative!.alternative, isNull);
  });
}
