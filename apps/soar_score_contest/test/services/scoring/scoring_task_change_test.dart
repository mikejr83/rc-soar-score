import 'package:flutter_test/flutter_test.dart';
import 'package:http/testing.dart';
import 'package:soar_score_api/soar_score_api.dart';
import 'package:soar_score_contest/services/scoring/attempts_draft.dart';
import 'package:soar_score_contest/services/scoring/row_save.dart';
import 'package:soar_score_contest/services/scoring/score_entry_area.dart';
import 'package:soar_score_contest/services/scoring/scoring_controller.dart';
import 'package:soar_score_contest/services/scoring/scoring_row.dart';

import '../../support/f3k_scoring_support.dart';
import '../../support/matrix_test_support.dart';
import '../../support/scoring_test_support.dart';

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

AttemptsDraft _form(ScoringController c, int pilot) =>
    c.formOf(_row(c, pilot)) as AttemptsDraft;

void main() {
  final first = scoringAssignmentId(1, 1);

  test('a save names the task the times were typed for', () async {
    final server = f3kServer({1: 'G'});
    final c = await _open(server);
    _form(c, 1).setAttempt(0, '1:00');
    expect(await c.save(_row(c, 1)), isTrue);
    expect(server.entries.single['task_code'], 'G');
    expect(server.entries.single['components'], {'attempt_1_time': 60.0});
  });

  test('a bulk save names it for each row', () async {
    final server = f3kServer({1: 'G'});
    final c = await _open(server);
    _form(c, 1).setAttempt(0, '1:00');
    _form(c, 2).setAttempt(0, '1:10');
    expect(await c.saveAll(), 2);
    expect([for (final e in server.entries) e['task_code']], ['G', 'G']);
  });

  group('the task changed on another device', () {
    for (final (name, refresh) in [
      ('a sync', (ScoringController c) => c.refreshAfterSync()),
      ('a refresh', (ScoringController c) => c.refresh()),
    ]) {
      test('$name clears and lists the unsaved times', () async {
        final server = f3kServer({1: 'H'});
        final c = await _open(server);
        _form(c, 1)
          ..setAttempt(0, '1:00')
          ..setAttempt(1, '2:00')
          ..setCumulativePenalty('100');

        server.flyTasks({1: 'I'});
        await refresh(c);

        final change = c.taskChange!;
        expect(change.round, 1);
        expect(change.was?.taskCode, 'H');
        expect(change.now?.taskCode, 'I');
        expect(change.cleared.single.times, ['1:00', '2:00']);
        expect(_form(c, 1).texts, ['', '', '']);
        expect(_form(c, 1).cumulativePenaltyText, '100');
        expect(c.isDirty(_row(c, 1)), isTrue);
      });
    }

    test('without unsaved times it is only announced', () async {
      final server = f3kServer({1: 'H'});
      final c = await _open(server);
      _form(c, 1);
      server.flyTasks({1: 'I'});
      await c.refreshAfterSync();
      expect(c.taskChange!.cleared, isEmpty);
      c.dismissTaskChange();
      expect(c.taskChange, isNull);
    });

    for (final (name, refresh) in [
      ('a sync', (ScoringController c) => c.refreshAfterSync()),
      ('a refresh', (ScoringController c) => c.refresh()),
    ]) {
      test('$name takes over a penalty saved elsewhere with it', () async {
        final server = f3kServer({1: 'H'});
        final c = await _open(server);
        expect(_form(c, 1).cumulativePenaltyText, isEmpty);

        server
          ..flyTasks({1: 'I'})
          ..seedScore(first, {
            ...attemptTimes([60]),
            'cumulative_penalty': 100,
          });
        await refresh(c);

        expect(_form(c, 1).area.taskCode, 'I');
        expect(_form(c, 1).cumulativePenaltyText, '100');
        expect(c.isDirty(_row(c, 1)), isFalse);
        expect(c.hasUnsaved, isFalse);
      });
    }

    test('a second change keeps the times of the first', () async {
      final server = f3kServer({1: 'H'});
      final c = await _open(server);
      _form(c, 1).setAttempt(0, '1:00');
      server.flyTasks({1: 'I'});
      await c.refreshAfterSync();
      _form(c, 2).setAttempt(0, '1:10');
      server.flyTasks({1: 'G'});
      await c.refreshAfterSync();
      expect(
        [for (final p in c.taskChange!.cleared) p.times],
        [
          ['1:00'],
          ['1:10'],
        ],
      );
    });

    test(
      'a refusal after the sync already cleared the row is not shown',
      () async {
        final server = f3kServer({1: 'H'});
        final c = await _open(server);
        _form(c, 1).setAttempt(0, '1:00');
        server
          ..entryStatus = 409
          ..entryCode = 'task_changed';
        final save = c.save(_row(c, 1));
        server.flyTasks({1: 'I'});
        await Future.wait([c.refreshAfterSync(), save]);
        expect(c.saveOf(first).kind, RowSaveKind.idle);
        expect(c.taskChange!.cleared, hasLength(1));
      },
    );

    test('another round\'s task is no news here', () async {
      final server = f3kServer({1: 'H', 2: 'G'});
      final c = await _open(server);
      _form(c, 1).setAttempt(0, '1:00');
      server.flyTasks({1: 'H', 2: 'I'});
      await c.refreshAfterSync();
      expect(c.taskChange, isNull);
      expect(_form(c, 1).texts.first, '1:00');
    });

    test('a task that was removed closes the round', () async {
      final server = f3kServer({1: 'H'});
      final c = await _open(server);
      _form(c, 1).setAttempt(0, '1:00');
      server.flyTasks({});
      await c.refreshAfterSync();
      expect(c.taskChange!.now, isA<NoTaskEntryArea>());
      expect(c.taskChange!.cleared, hasLength(1));
      expect(c.hasUnsaved, isFalse);
    });

    test('a single save that is refused clears the times', () async {
      final server = f3kServer({1: 'H'});
      final c = await _open(server);
      _form(c, 1).setAttempt(0, '1:00');
      server
        ..flyTasks({1: 'I'})
        ..entryStatus = 409
        ..entryCode = 'task_changed';

      expect(await c.save(_row(c, 1)), isFalse);
      expect(c.taskChange!.cleared.single.times, ['1:00']);
      expect(c.saveOf(first).kind, RowSaveKind.idle);
      expect(_form(c, 1).filled, 0);
    });

    test('a bulk save that is refused clears every row', () async {
      final server = f3kServer({1: 'H'});
      final c = await _open(server);
      _form(c, 1).setAttempt(0, '1:00');
      _form(c, 2).setAttempt(0, '1:10');
      server
        ..flyTasks({1: 'I'})
        ..entryStatus = 409
        ..entryCode = 'task_changed';

      expect(await c.saveAll(), 0);
      expect(c.taskChange!.cleared, hasLength(2));
    });

    test('a refusal stays on the row when the task can\'t be read', () async {
      final server = f3kServer({1: 'H'});
      final c = await _open(server);
      _form(c, 1).setAttempt(0, '1:00');
      server
        ..entryStatus = 409
        ..entryCode = 'task_changed'
        ..readFailure = 503;

      expect(await c.save(_row(c, 1)), isFalse);
      expect(c.saveOf(first).kind, RowSaveKind.refused);
      expect(_form(c, 1).texts.first, '1:00');
    });
  });

  group('another device saved first', () {
    Future<ScoringController> meanwhile(
      String task,
      Map<String, Object?> theirs,
    ) async {
      final server = f3kServer({1: task})..seedScore(first, attemptTimes([30]));
      final c = await _open(server);
      _form(c, 1)
        ..setAttempt(0, '1:00')
        ..setAttempt(1, '1:30');
      server.seedCorrection(first, theirs, 'Corrected elsewhere');
      await c.refreshAfterSync();
      return c;
    }

    test('the same times in another order settle without a notice', () async {
      final c = await meanwhile('G', attemptTimes([90, 60]));
      expect(c.saveOf(first).kind, RowSaveKind.idle);
      expect(c.isDirty(_row(c, 1)), isFalse);
      expect(_form(c, 1).texts.take(2), ['1:30.0', '1:00.0']);
    });

    test('in a fixed order the same times differ', () async {
      final c = await meanwhile('B10', attemptTimes([90, 60]));
      expect(c.saveOf(first).kind, RowSaveKind.stale);
    });

    test('a penalty that differs still shows', () async {
      final c = await meanwhile('G', {
        ...attemptTimes([90, 60]),
        'cumulative_penalty': 100,
      });
      expect(c.saveOf(first).kind, RowSaveKind.stale);
      expect(c.theirsOf(first)!['cumulative_penalty'], 100);
    });

    test('a save refused as stale settles the same way', () async {
      final server = f3kServer({1: 'G'})..seedScore(first, attemptTimes([30]));
      final c = await _open(server);
      _form(c, 1)
        ..setAttempt(0, '1:00')
        ..setAttempt(1, '1:30');
      server
        ..seedCorrection(first, attemptTimes([90, 60]), 'Elsewhere')
        ..entryStatus = 409
        ..entryCode = 'stale_revision';
      expect(await c.save(_row(c, 1)), isTrue);
      expect(c.saveOf(first).kind, RowSaveKind.idle);
      expect(c.isDirty(_row(c, 1)), isFalse);
    });
  });

  test('a confirmed zero counts as entered in Score check', () async {
    final server = f3kServer({1: 'G'})
      ..seedScore(first, const {})
      ..seedScore(
        scoringAssignmentId(1, 2),
        attemptTimes([60, 60, 60, 60, 60]),
      );
    final c = await _open(server);
    c.runCheck();
    expect(c.check!.toResolve, 0);
    expect(c.check!.information, 1);
  });
}
