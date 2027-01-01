import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soar_score_contest/widgets/contest_scope.dart';
import 'package:soar_score_contest/services/new_contest/contest_draft_store.dart';
import 'package:soar_score_contest/services/new_contest/draw_settings.dart';
import 'package:soar_score_contest/services/sync/app_sync_state.dart';
import 'package:soar_score_contest/services/sync/sync_scope_summary.dart';
import 'package:soar_score_core/soar_score_core.dart';

import '../support/fake_app_sync.dart';
import '../support/matrix_test_support.dart';

final _rounds = find.byKey(const ValueKey('draw-rounds'));
final _groups = find.byKey(const ValueKey('draw-groups'));
final _draw = find.byKey(const ValueKey('draw-button'));

MatrixServer _server({
  Contest? contest,
  int status = 200,
  String error = 'rejected',
}) => MatrixServer(
  contest: contest,
  configuration: matrixConfiguration(),
  drawStatus: status,
  drawError: error,
);

Future<void> _fill(
  WidgetTester tester, {
  String rounds = '3',
  String groups = '2',
}) async {
  await tester.enterText(_rounds, rounds);
  await tester.enterText(_groups, groups);
  await tester.pump();
}

Future<void> _confirm(WidgetTester tester) async {
  await tester.ensureVisible(_draw);
  await tester.tap(_draw);
  await tester.pumpAndSettle();
}

/// Tells the page that sync number [revision] brought changes.
void _synced(FakeAppSync sync, int revision) => sync.state = AppSyncState(
  scopes: {
    ContestScopeKey(contestId): SyncScopeSummary(dataRevision: revision),
  },
);

String? _text(WidgetTester tester, Finder field) =>
    tester.widget<TextField>(field).controller?.text;

void main() {
  testWidgets('prefills groups and rounds from the wizard it was created in', (
    tester,
  ) async {
    final drafts = ContestDraftStore();
    drafts.drawSuggestions[contestId] = const DrawSettings(
      groups: '2',
      rounds: '5',
    );
    await pumpMatrixPage(tester, _server(), drafts: drafts);
    expect(tester.widget<TextField>(_groups).controller?.text, '2');
    expect(tester.widget<TextField>(_rounds).controller?.text, '5');
    expect(
      find.text('From the New Contest wizard: 2 groups per round'),
      findsOneWidget,
    );
    expect(find.text('2 groups: 2, 2 pilots'), findsOneWidget);
  });

  testWidgets('asks when the wizard values are gone', (tester) async {
    await pumpMatrixPage(tester, _server());
    expect(tester.widget<TextField>(_groups).controller?.text, isEmpty);
  });

  testWidgets('shows the empty state and the form with no configured value', (
    tester,
  ) async {
    await pumpMatrixPage(tester, _server());
    expect(find.text('No matrix drawn yet'), findsOneWidget);
    expect(find.text('Draw the first matrix'), findsOneWidget);
    expect(
      find.textContaining('Contest configuration has no value'),
      findsNWidgets(2),
    );
    expect(tester.widget<FilledButton>(_draw).onPressed, isNotNull);
    expect(find.text('4 scoring pilots'), findsOneWidget);
    expect(find.text('1 non-flying participant is excluded.'), findsOneWidget);
    expect(find.text('Configuration revision'), findsOneWidget);
  });

  testWidgets('shows the resulting group sizes as you type', (tester) async {
    await pumpMatrixPage(tester, _server());
    await _fill(tester, groups: '3');
    expect(find.text('3 groups: 2, 1, 1 pilots'), findsOneWidget);
    expect(
      find.textContaining('Group B would have'),
      findsNothing,
      reason: 'two groups would have 1 pilot, so the warning counts them',
    );
    expect(find.textContaining('2 groups would have 1 pilot'), findsOneWidget);
  });

  testWidgets('an empty form is only an error once Draw is pressed', (
    tester,
  ) async {
    await pumpMatrixPage(tester, _server());
    expect(find.textContaining('Enter the number of rounds'), findsNothing);
    await _confirm(tester);
    expect(find.textContaining('Enter the number of rounds'), findsWidgets);
    expect(find.text('Fix 2 fields before drawing'), findsOneWidget);
    expect(find.text('Draw the matrix?'), findsNothing);
  });

  testWidgets('the confirmation names the draw, then the matrix is shown', (
    tester,
  ) async {
    final server = _server();
    await pumpMatrixPage(tester, server);
    await _fill(tester);
    await _confirm(tester);
    expect(find.text('Draw the matrix?'), findsOneWidget);
    expect(find.text('4 scoring pilots'), findsWidgets);
    expect(find.text('3 rounds'), findsOneWidget);
    expect(find.text('2 groups per round (2, 2 pilots)'), findsOneWidget);
    expect(find.text('Configuration revision 14'), findsOneWidget);
    expect(server.draws, isEmpty);

    await tester.tap(find.byKey(const ValueKey('confirm-draw')));
    await tester.pumpAndSettle();
    expect(server.draws, hasLength(1));
    expect(server.draws.single['rounds'], 3);
    expect(server.draws.single['groups_per_round'], 2);
    expect(server.draws.single['attempts_per_round'], 50);
    expect(server.draws.single['seed_count'], 3);
    expect(server.draws.single['random_seed'], isNull);
    expect(find.text('Round 1'), findsOneWidget);
    expect(find.text('Draw the first matrix'), findsNothing);
  });

  testWidgets('after the first draw, changes from another device show', (
    tester,
  ) async {
    final sync = FakeAppSync();
    final server = _server();
    await pumpMatrixPage(tester, server, sync: sync);
    await _fill(tester);
    await _confirm(tester);
    await tester.tap(find.byKey(const ValueKey('confirm-draw')));
    await tester.pumpAndSettle();
    expect(find.textContaining('Back-to-back flights is now'), findsNothing);

    // Drawn with back-to-back flights; another device now turns them off.
    server.matrix = drawnMatrix(config: const {'allow_back_to_back': true});
    server.configuration = matrixConfiguration(const {
      'allow_back_to_back': false,
    });
    sync.state = AppSyncState(
      scopes: {
        ContestScopeKey(contestId): const SyncScopeSummary(dataRevision: 1),
      },
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('Back-to-back flights is now'), findsOneWidget);
  });

  group('a sync behind the first-draw form', () {
    testWidgets('shows a matrix drawn elsewhere when nothing was typed', (
      tester,
    ) async {
      final sync = FakeAppSync();
      final server = _server();
      await pumpMatrixPage(tester, server, sync: sync);
      server.matrix = drawnMatrix();
      _synced(sync, 1);
      await tester.pumpAndSettle();
      expect(find.text('Draw the first matrix'), findsNothing);
      expect(find.text('Round 1'), findsOneWidget);
    });

    testWidgets('shows it over the values from the wizard as well', (
      tester,
    ) async {
      final drafts = ContestDraftStore();
      drafts.drawSuggestions[contestId] = const DrawSettings(
        groups: '2',
        rounds: '5',
      );
      final sync = FakeAppSync();
      final server = _server();
      await pumpMatrixPage(tester, server, sync: sync, drafts: drafts);
      server.matrix = drawnMatrix();
      _synced(sync, 1);
      await tester.pumpAndSettle();
      expect(find.text('Round 1'), findsOneWidget);
    });

    testWidgets('waits while something is typed, until it is undone', (
      tester,
    ) async {
      final sync = FakeAppSync();
      final server = _server();
      await pumpMatrixPage(tester, server, sync: sync);
      await _fill(tester, rounds: '3', groups: '');
      server.matrix = drawnMatrix();
      _synced(sync, 1);
      await tester.pumpAndSettle();
      expect(find.text('Draw the first matrix'), findsOneWidget);
      expect(_text(tester, _rounds), '3');

      await tester.enterText(_rounds, '');
      await tester.pumpAndSettle();
      expect(find.text('Draw the first matrix'), findsNothing);
      expect(find.text('Round 1'), findsOneWidget);
    });

    testWidgets('fills an untouched form in again', (tester) async {
      MatrixServer seeded(int rounds) => MatrixServer(
        configuration: matrixConfiguration({
          'draw_mode': 'SeededManOnMan',
          'preliminary_rounds': rounds,
        }),
      );
      final sync = FakeAppSync();
      final server = seeded(3);
      await pumpMatrixPage(tester, server, sync: sync);
      expect(_text(tester, _rounds), '3');
      server.configuration = seeded(4).configuration;
      _synced(sync, 1);
      await tester.pumpAndSettle();
      expect(_text(tester, _rounds), '4');
    });

    testWidgets('keeps what is typed while it is loading', (tester) async {
      final sync = FakeAppSync();
      final server = _server();
      await pumpMatrixPage(tester, server, sync: sync);
      server.matrix = drawnMatrix();
      final read = server.holdNextMatrixRead = Completer<void>();
      _synced(sync, 1);
      await tester.pumpAndSettle();
      expect(server.holdNextMatrixRead, isNull, reason: 'the read started');
      await tester.enterText(_rounds, '3');
      read.complete();
      await tester.pumpAndSettle();
      expect(find.text('Draw the first matrix'), findsOneWidget);
      expect(_text(tester, _rounds), '3');

      await tester.enterText(_rounds, '');
      await tester.pumpAndSettle();
      expect(find.text('Draw the first matrix'), findsNothing);
      expect(find.text('Round 1'), findsOneWidget);
    });

    testWidgets('waits while the draw is being confirmed', (tester) async {
      final drafts = ContestDraftStore();
      drafts.drawSuggestions[contestId] = const DrawSettings(
        groups: '2',
        rounds: '5',
      );
      final sync = FakeAppSync();
      final server = _server();
      await pumpMatrixPage(tester, server, sync: sync, drafts: drafts);
      await _confirm(tester);
      server.matrix = drawnMatrix();
      _synced(sync, 1);
      await tester.pumpAndSettle();
      expect(find.text('Draw the matrix?'), findsOneWidget);
      expect(find.text('Round 1'), findsNothing);

      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(server.draws, isEmpty);
      expect(find.text('Round 1'), findsOneWidget);
    });
  });

  testWidgets('cancelling the confirmation draws nothing', (tester) async {
    final server = _server();
    await pumpMatrixPage(tester, server);
    await _fill(tester);
    await _confirm(tester);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(server.draws, isEmpty);
    expect(find.text('Draw the first matrix'), findsOneWidget);
  });

  testWidgets('a rejected draw keeps the values and says why', (tester) async {
    await pumpMatrixPage(
      tester,
      _server(status: 400, error: 'Team protection needs 4 groups.'),
    );
    await _fill(tester);
    await _confirm(tester);
    await tester.tap(find.byKey(const ValueKey('confirm-draw')));
    await tester.pumpAndSettle();
    expect(find.text('The server rejected the draw'), findsOneWidget);
    expect(
      find.textContaining('Server: Team protection needs 4 groups.'),
      findsOneWidget,
    );
    expect(find.text('3'), findsOneWidget);
    expect(find.text('Draw the first matrix'), findsOneWidget);
  });

  testWidgets('a conflict asks for a reload and disables the draw', (
    tester,
  ) async {
    await pumpMatrixPage(tester, _server(status: 409));
    await _fill(tester);
    await _confirm(tester);
    await tester.tap(find.byKey(const ValueKey('confirm-draw')));
    await tester.pumpAndSettle();
    expect(find.text('This contest changed on the server'), findsOneWidget);
    expect(find.text('Reload the contest before drawing.'), findsOneWidget);
    expect(tester.widget<FilledButton>(_draw).onPressed, isNull);
  });

  testWidgets('a lost connection offers Try again and keeps the values', (
    tester,
  ) async {
    final server = _server();
    await pumpMatrixPage(tester, server);
    await _fill(tester);
    await _confirm(tester);
    server.offline = true;
    await tester.tap(find.byKey(const ValueKey('confirm-draw')));
    await tester.pumpAndSettle();
    expect(find.text('Couldn’t reach the server'), findsOneWidget);
    expect(find.byKey(const ValueKey('try-again')), findsOneWidget);
    expect(find.text('Draw the first matrix'), findsOneWidget);
  });

  group('disabled form', () {
    Future<void> expectBlocked(
      WidgetTester tester,
      MatrixServer server,
      String reason,
    ) async {
      await pumpMatrixPage(tester, server);
      expect(find.text('Draw the first matrix'), findsOneWidget);
      expect(find.textContaining(reason), findsOneWidget);
      expect(tester.widget<FilledButton>(_draw).onPressed, isNull);
    }

    testWidgets('locked', (tester) async {
      await expectBlocked(
        tester,
        _server(contest: matrixContest(lock: AdminLock.locked)),
        'The contest is locked',
      );
      expect(find.text('Unlock in Configuration'), findsOneWidget);
    });

    testWidgets('completed', (tester) async {
      await expectBlocked(
        tester,
        _server(contest: matrixContest(state: LifecycleState.completed)),
        'The contest is completed',
      );
    });

    testWidgets('no configuration', (tester) async {
      await expectBlocked(
        tester,
        MatrixServer(),
        'No configuration is saved yet',
      );
      expect(find.text('Fix in Configuration'), findsOneWidget);
    });
  });

  testWidgets('a draw reloads the shell contest, which it made Ready', (
    tester,
  ) async {
    var reloads = 0;
    final server = _server();
    await pumpMatrixPage(
      tester,
      server,
      shell: ContestScope(
        contest: matrixContest(),
        reload: () async {
          reloads++;
          return true;
        },
        child: const SizedBox(),
      ),
    );
    await _fill(tester);
    await _confirm(tester);
    expect(reloads, 0);

    await tester.tap(find.byKey(const ValueKey('confirm-draw')));
    await tester.pumpAndSettle();

    expect(server.draws, hasLength(1));
    expect(reloads, 1);
  });
}
