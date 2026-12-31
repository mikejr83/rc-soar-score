import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soar_score_contest/services/sync/app_sync_state.dart';
import 'package:soar_score_contest/services/sync/sync_scope_summary.dart';
import 'package:soar_score_contest/widgets/matrix/matrix_drawn_view.dart';
import 'package:soar_score_core/soar_score_core.dart';

import '../support/fake_app_sync.dart';
import '../support/matrix_move_support.dart';
import '../support/matrix_test_support.dart';

/// The number of the group the page shows [pilot] in for [round].
int _shownGroup(WidgetTester tester, {required int pilot, required int round}) {
  final matrix = tester
      .widget<MatrixDrawnView>(find.byType(MatrixDrawnView))
      .data
      .matrix;
  final shown = matrix.rounds.singleWhere((r) => r.ordinal == round);
  return matrix.assignments
      .singleWhere(
        (a) =>
            a.contestParticipationId == participationId(pilot) &&
            a.scheduledRoundId == shown.id &&
            a.supersededByAssignmentId == null,
      )
      .group;
}

/// Moving a pilot from the matrix page (#263): the flow and when it is off.
void main() {
  group('moving a pilot', () {
    testWidgets('a pilot moves to another group and the grid says so', (
      tester,
    ) async {
      final server = moveServer();
      await pumpMatrixPage(tester, server);
      await openMove(tester, 'Ann Lee', 1);

      expect(find.text('Move Ann Lee'), findsOneWidget);
      expect(find.text('Now flying round 1, group A.'), findsOneWidget);
      // Round 2, group B holds pilots 2 and 4, who are on the other team.
      await tester.tap(keyOf('move-round'));
      await settle(tester);
      await tester.tap(find.text('Round 2').last);
      await settle(tester);
      expect(markOf(tester, 'B'), 'Recommended');
      await tapAndSettle(tester, keyOf('move-group-B'));
      await enterReason(tester, 'Lane swap for the sun');
      await tapAndSettle(tester, keyOf('move-confirm'));

      expect(server.moves, hasLength(1));
      expect(server.moves.single['assignment'], assignmentId(1, 1).value);
      final body = server.moves.single['body'] as Map<String, dynamic>;
      expect(body['scheduled_round_id'], isNotNull);
      expect(body['group'], 2);
      expect(body['reason'], 'Lane swap for the sun');
      expect(body['id'], isNotNull);
      expect(find.byType(AlertDialog), findsNothing);
      expect(find.text('Ann Lee moved.'), findsOneWidget);
      // The grid shows the Moved label on the moved tile, and the panel the
      // reason.
      expect(
        find.descendant(
          of: tileOf('Ann Lee', 2),
          matching: keyOf('moved-label'),
        ),
        findsOneWidget,
      );
      expect(find.text('Moved'), findsOneWidget);
      expect(find.text('Moves'), findsOneWidget);
      expect(find.text('Round 2: Lane swap for the sun'), findsOneWidget);
    });

    testWidgets('its answer does not replace what a sync brought meanwhile', (
      tester,
    ) async {
      final sync = FakeAppSync();
      final server = moveServer()..holdMove = Completer<void>();
      await pumpMatrixPage(tester, server, sync: sync);
      await openMove(tester, 'Ann Lee', 1);
      await tapAndSettle(tester, keyOf('move-group-B'));
      await enterReason(tester, 'Lane swap for the sun');
      await tester.ensureVisible(keyOf('move-confirm'));
      await tester.tap(keyOf('move-confirm'));
      await tester.pump();
      expect(server.moves, hasLength(1));

      // Another device cancels round 2 before the answer arrives.
      final moved = server.matrix!;
      server.matrix = CurrentMatrix(
        revision: moved.revision,
        rounds: drawnMatrix(round2Status: RoundStatus.cancelled).rounds,
        groups: moved.groups,
        assignments: moved.assignments,
      );
      sync.state = AppSyncState(
        scopes: {
          ContestScopeKey(contestId): const SyncScopeSummary(dataRevision: 1),
        },
      );
      await tester.pump(const Duration(milliseconds: 100));
      server.holdMove!.complete();
      await settle(tester);

      expect(find.text('Ann Lee moved.'), findsOneWidget);
      expect(tileOf('Ann Lee', 1), findsOneWidget);
      expect(_shownGroup(tester, pilot: 1, round: 1), 2);
      expect(tileOf('Ann Lee', 2), findsNothing);
    });

    testWidgets('a sync read before it does not undo it', (tester) async {
      final sync = FakeAppSync();
      final server = moveServer();
      await pumpMatrixPage(tester, server, sync: sync);
      final read = server.holdNextMatrixRead = Completer<void>();
      sync.state = AppSyncState(
        scopes: {
          ContestScopeKey(contestId): const SyncScopeSummary(dataRevision: 1),
        },
      );
      await settle(tester);
      expect(server.holdNextMatrixRead, isNull, reason: 'the read started');

      await openMove(tester, 'Ann Lee', 1);
      await tapAndSettle(tester, keyOf('move-group-B'));
      await enterReason(tester, 'Lane swap for the sun');
      await tapAndSettle(tester, keyOf('move-confirm'));
      expect(tileOf('Ann Lee', 1), findsOneWidget);
      expect(_shownGroup(tester, pilot: 1, round: 1), 2);
      read.complete();
      await settle(tester);
      expect(tileOf('Ann Lee', 1), findsOneWidget);
      expect(_shownGroup(tester, pilot: 1, round: 1), 2);
    });

    testWidgets('a reason is required and the dialog stays', (tester) async {
      final server = moveServer();
      await pumpMatrixPage(tester, server);
      await openMove(tester, 'Ann Lee', 1);
      await tapAndSettle(tester, keyOf('move-confirm'));
      expect(find.text('Choose a group to move the pilot to.'), findsOneWidget);
      expect(find.text('Enter a reason.'), findsOneWidget);
      await tapAndSettle(tester, keyOf('move-group-B'));
      await tapAndSettle(tester, keyOf('move-confirm'));
      expect(find.text('Choose a group to move the pilot to.'), findsNothing);
      expect(find.text('Enter a reason.'), findsOneWidget);
      expect(server.moves, isEmpty);
    });

    testWidgets('cancel leaves the matrix as it was', (tester) async {
      final server = moveServer();
      await pumpMatrixPage(tester, server);
      await openMove(tester, 'Ann Lee', 1);
      await tapAndSettle(tester, keyOf('move-cancel'));
      expect(find.byType(AlertDialog), findsNothing);
      expect(server.moves, isEmpty);
      expect(keyOf('moved-label'), findsNothing);
    });
  });

  group('when moving is off', () {
    testWidgets('a locked contest shows Move off with the reason', (
      tester,
    ) async {
      await pumpMatrixPage(
        tester,
        moveServer(
          contest: matrixContest(
            state: LifecycleState.running,
            lock: AdminLock.locked,
          ),
        ),
      );
      await tapAndSettle(tester, tileOf('Ann Lee', 1));
      await tapAndSettle(
        tester,
        find.descendant(
          of: tileOf('Ann Lee', 1),
          matching: keyOf('pilot-actions'),
        ),
      );
      expect(
        tester.widget<PopupMenuItem<void>>(keyOf('pilot-action-move')).enabled,
        isFalse,
      );
      expect(
        find.text(
          'Administration is locked. Unlock the contest to move a pilot.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('a completed contest shows Move off with the reason', (
      tester,
    ) async {
      await pumpMatrixPage(
        tester,
        moveServer(contest: matrixContest(state: LifecycleState.completed)),
      );
      await tapAndSettle(tester, tileOf('Ann Lee', 1));
      await tapAndSettle(
        tester,
        find.descendant(
          of: tileOf('Ann Lee', 1),
          matching: keyOf('pilot-actions'),
        ),
      );
      expect(
        find.text(
          'Pilots can be moved once the matrix is drawn and until the '
          'contest is complete.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('only the highlighted pilot has the menu', (tester) async {
      await pumpMatrixPage(tester, moveServer());
      expect(keyOf('pilot-actions'), findsNothing);
      await tapAndSettle(tester, tileOf('Ann Lee', 1));
      expect(keyOf('pilot-actions'), findsNWidgets(2));
    });
  });
}
