import 'package:flutter_test/flutter_test.dart';
import 'package:http/testing.dart';
import 'package:soar_score_api/soar_score_api.dart';
import 'package:soar_score_contest/services/scoring/row_save.dart';
import 'package:soar_score_contest/services/scoring/scoring_controller.dart';

import '../../support/matrix_test_support.dart';
import '../../support/scoring_test_support.dart';

/// The server takes a director's change through score locks, so a lock that
/// arrives after the director typed has to be held back by the app.
void main() {
  final first = scoringAssignmentId(1, 1);

  Future<ScoringController> open(ScoringServer server) async {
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

  for (final all in [false, true]) {
    test('${all ? 'Save all' : 'saving the row'} sends nothing for a score '
        'locked since it was typed', () async {
      final server = ScoringServer();
      final c = await open(server);
      c.draftOf(c.rows.firstWhere((r) => r.id == first))
        ..setTime('900')
        ..setHeight('120');
      server.lockedScores.add(first);
      await c.refresh();
      final row = c.rows.firstWhere((r) => r.id == first);
      expect(row.isLocked, isTrue);

      if (all) {
        expect(await c.saveAll(), 0);
      } else {
        expect(await c.save(row), isFalse);
      }

      expect(server.entries, isEmpty);
      expect(c.saveOf(first).kind, RowSaveKind.refused);
    });
  }

  test('saving a row held from before the lock sends nothing', () async {
    final server = ScoringServer();
    final c = await open(server);
    final held = c.rows.firstWhere((r) => r.id == first);
    c.draftOf(held)
      ..setTime('900')
      ..setHeight('120');
    server.lockedScores.add(first);
    await c.refresh();

    expect(await c.save(held), isFalse);

    expect(server.entries, isEmpty);
    expect(c.saveOf(first).kind, RowSaveKind.refused);
  });

  test(
    'marking a row held from before the lock official sends nothing',
    () async {
      final server = ScoringServer()
        ..seedPendingSubmission(first, const {
          'time_flown': 540,
          'launch_height': 120,
        });
      final c = await open(server);
      final held = c.rows.firstWhere((r) => r.id == first);
      server.lockedScores.add(first);
      await c.refresh();

      expect(await c.markOfficial(held), isFalse);

      expect(server.promoteRequests, 0);
    },
  );
}
