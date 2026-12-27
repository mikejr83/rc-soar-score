import 'dart:async';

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

  Future<ScoringController> open(
    ScoringServer server, {
    int? batchLimit,
  }) async {
    final c = ScoringController(
      client: ApiClient(
        baseUrl: Uri.parse('http://localhost'),
        httpClient: MockClient(server.handle),
      ),
      contestId: contestId,
      round: 1,
      group: 1,
      batchLimit: batchLimit,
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

  final second = scoringAssignmentId(1, 2);
  const flight = {'time_flown': 540, 'launch_height': 120};

  test('Save all leaves out a score locked while a batch was out', () async {
    final server = ScoringServer()..holdBulk = Completer<void>();
    final c = await open(server, batchLimit: 1);
    for (final id in [first, second]) {
      c.draftOf(c.rows.firstWhere((r) => r.id == id))
        ..setTime('900')
        ..setHeight('120');
    }

    final saving = c.saveAll();
    await pumpEventQueue();
    expect(server.entryRequests, 1);
    server.lockedScores.add(second);
    await c.refreshAfterSync();
    server.holdBulk!.complete();

    expect(await saving, 1);
    expect(server.entryRequests, 1);
    expect(c.saveOf(second).kind, RowSaveKind.refused);
  });

  test('Mark all leaves out a score locked while a batch was out', () async {
    final held = Completer<void>();
    final server = ScoringServer()
      ..seedPendingSubmission(first, flight)
      ..seedPendingSubmission(second, flight)
      ..holdNextPromote = held;
    final c = await open(server, batchLimit: 1);

    final marking = c.markAllOfficial();
    await pumpEventQueue();
    expect(server.promoteRequests, 1);
    server.lockedScores.add(second);
    await c.refreshAfterSync();
    expect(c.rows.firstWhere((r) => r.id == second).isLocked, isTrue);
    held.complete();

    final summary = await marking;
    expect(server.promoteRequests, 1);
    expect(summary.adopted, 1);
    expect(summary.skipped[MarkOfficialSkip.closed], 1);
    expect(c.saveOf(second).kind, RowSaveKind.idle);
  });
}
