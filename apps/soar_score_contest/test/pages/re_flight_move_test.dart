import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soar_score_api/soar_score_api.dart';
import 'package:soar_score_contest/l10n/app_localizations_en.dart';
import 'package:soar_score_contest/widgets/unsaved_changes_guard.dart';
import 'package:soar_score_core/soar_score_core.dart';

import '../support/matrix_test_support.dart';
import '../support/scoring_test_support.dart';

final _l10n = AppLocalizationsEn();

Finder _key(String key) => find.byKey(ValueKey(key));

const _score = {'time_flown': 540, 'launch_height': 45, 'landing': 'points_50'};

/// Round 1 with both pilots of group A scored.
ScoringServer _flown({CurrentMatrix? matrix}) {
  final server = ScoringServer(matrix: matrix);
  server.seedScore(scoringAssignmentId(1, 1), _score);
  server.seedScore(scoringAssignmentId(1, 2), _score);
  return server;
}

ReFlightMoveTargetView _target(
  int group, {
  ReFlightMoveFit fit = ReFlightMoveFit.open,
  String? code,
  int pilots = 2,
  List<int>? freeLanes,
}) => ReFlightMoveTargetView(
  group: group,
  fit: fit,
  code: code,
  pilots: pilots,
  capacity: 3,
  freeLanes: freeLanes,
);

Future<void> _openRowMenu(WidgetTester tester, {int pilot = 1}) async {
  final menu = _key('row-menu-${scoringAssignmentId(1, pilot).value}');
  await tester.ensureVisible(menu);
  await tester.pumpAndSettle();
  await tester.tap(menu);
  await tester.pumpAndSettle();
}

Future<void> _openDialog(WidgetTester tester) async {
  await _openRowMenu(tester);
  await tester.tap(_key('menu-select-reflight'));
  await tester.pumpAndSettle();
  await tester.tap(_key('refly-existing-yes'));
  await tester.pumpAndSettle();
}

PopupMenuItem<String> _item(WidgetTester tester) =>
    tester.widget<PopupMenuItem<String>>(_key('menu-select-reflight'));

void main() {
  group('the row menu', () {
    final cases = <String, (ScoringServer Function(), String)>{
      'a group that has not flown': (
        ScoringServer.new,
        _l10n.reFlyNoteNotFlown,
      ),
      'a locked group': (
        () => _flown(matrix: drawnMatrix(lockedGroups: {(1, 1)})),
        _l10n.reFlyNoteLocked,
      ),
      'a locked score': (
        () => _flown()..lockedScores.add(scoringAssignmentId(1, 1)),
        _l10n.reFlyRowNoteScoreLocked,
      ),
      'a flight already re-flown': (
        () => _flown()..seedMove(1, 1, 2),
        _l10n.reFlyRowNoteGranted,
      ),
    };
    for (final MapEntry(key: name, value: (server, note)) in cases.entries) {
      testWidgets('is off for $name and says why', (tester) async {
        await pumpScoringPage(tester, server(), round: 1, group: 1);
        await _openRowMenu(tester);

        expect(_item(tester).enabled, isFalse);
        expect(
          find.descendant(
            of: _key('menu-select-reflight'),
            matching: find.text(note),
          ),
          findsOneWidget,
        );
      });
    }
  });

  group('the move dialog', () {
    testWidgets('moves the pilot and opens the group, marking the row', (
      tester,
    ) async {
      final server = _flown();
      await pumpScoringPage(tester, server, round: 1, group: 1);
      await _openDialog(tester);

      expect(find.text(_l10n.reFlyMoveBody('Ann Lee', 1)), findsOneWidget);
      await tester.tap(_key('refly-move-confirm'));
      await tester.pumpAndSettle();

      final sent = server.moveRequests.single;
      expect(sent['source_assignment_id'], scoringAssignmentId(1, 1).value);
      expect(sent['target_group'], 2);
      expect(sent['allow_not_ideal'], isFalse);
      expect(sent['reason'], _l10n.reFlyMoveReason);
      expect(find.text(_l10n.reFlyMoveDone('Ann Lee', 'B')), findsOneWidget);
      expect(find.text(_l10n.reFlyMovedMark('A')), findsOneWidget);
    });

    testWidgets('picks an open group before one that is not ideal', (
      tester,
    ) async {
      final server = _flown()
        ..moveTargets = [
          _target(2, fit: ReFlightMoveFit.notIdeal, code: 'group_full'),
          _target(3),
          _target(4, fit: ReFlightMoveFit.blocked, code: 'group_locked'),
        ];
      await pumpScoringPage(tester, server, round: 1, group: 1);
      await _openDialog(tester);

      expect(_key('refly-move-why'), findsNothing);
      await tester.tap(_key('refly-move-group'));
      await tester.pumpAndSettle();
      expect(find.text(_l10n.reFlyMoveGroupOption('D')), findsNothing);
      await tester.tap(_key('refly-move-option-2').last);
      await tester.pumpAndSettle();

      expect(
        find.text(_l10n.reFlyMoveWhy(_l10n.reFlyMoveFull(2, 3))),
        findsOneWidget,
      );
      await tester.tap(_key('refly-move-confirm'));
      await tester.pumpAndSettle();
      expect(server.moveRequests.single['target_group'], 2);
      expect(server.moveRequests.single['allow_not_ideal'], isTrue);
    });

    testWidgets('names the teammate that makes a group not ideal', (
      tester,
    ) async {
      final server = _flown()
        ..moveTargets = [
          _target(2, fit: ReFlightMoveFit.notIdeal, code: 'team_conflict'),
        ];
      await pumpScoringPage(tester, server, round: 1, group: 1);
      await _openDialog(tester);

      expect(
        find.text(_l10n.reFlyMoveWhy(_l10n.reFlyMoveTeammate('Cy Fox'))),
        findsOneWidget,
      );
    });

    testWidgets('sends a free lane in a contest with lanes', (tester) async {
      final server = _flown(matrix: drawnMatrix(lanes: true))
        ..moveTargets = [
          _target(2, freeLanes: [3, 4]),
        ];
      await pumpScoringPage(tester, server, round: 1, group: 1);
      await _openDialog(tester);

      expect(_key('refly-move-lane-2'), findsOneWidget);
      await tester.tap(_key('refly-move-confirm'));
      await tester.pumpAndSettle();

      expect(server.moveRequests.single['lane'], 3);
    });

    testWidgets('offers only a reload when the server refuses', (tester) async {
      final server = _flown()..moveStatus = 409;
      await pumpScoringPage(tester, server, round: 1, group: 1);
      await _openDialog(tester);
      await tester.tap(_key('refly-move-confirm'));
      await tester.pumpAndSettle();

      expect(find.text(_l10n.reFlyMoveFailedTitle), findsOneWidget);
      expect(_key('refly-move-confirm'), findsNothing);
      await tester.tap(_key('refly-move-reload'));
      await tester.pumpAndSettle();
      expect(_key('refly-move-dialog'), findsNothing);
    });

    testWidgets('shows the stored move when a changed retry follows a lost '
        'response', (tester) async {
      final server = _flown()
        ..moveTargets = [_target(2), _target(3)]
        ..loseMoveResponse = true;
      await pumpScoringPage(tester, server, round: 1, group: 1);
      await _openDialog(tester);
      await tester.tap(_key('refly-move-confirm'));
      await tester.pumpAndSettle();
      expect(find.text(_l10n.reFlyTryAgain), findsOneWidget);

      await tester.tap(_key('refly-move-group'));
      await tester.pumpAndSettle();
      await tester.tap(find.text(_l10n.reFlyMoveGroupOption('C')).last);
      await tester.pumpAndSettle();
      await tester.tap(_key('refly-move-confirm'));
      await tester.pumpAndSettle();

      expect(find.text(_l10n.reFlyMoveEarlierTitle), findsOneWidget);
      expect(find.text(_l10n.reFlyEarlierBody), findsOneWidget);
      expect(_key('refly-move-confirm'), findsNothing);
      await tester.tap(_key('refly-move-open-created'));
      await tester.pumpAndSettle();
      // The group the first try moved the pilot to, not the one chosen since.
      expect(find.text(_l10n.reFlyMoveDone('Ann Lee', 'B')), findsOneWidget);
    });

    testWidgets('offers the stored move only once it has been read', (
      tester,
    ) async {
      final server = _flown()
        ..moveTargets = [_target(2), _target(3)]
        ..loseMoveResponse = true;
      await pumpScoringPage(tester, server, round: 1, group: 1);
      Future<void> tap(String key) async {
        await tester.tap(_key(key));
        await tester.pumpAndSettle();
      }

      Future<void> chooseOtherGroup() async {
        await tap('refly-move-group');
        await tester.tap(find.text(_l10n.reFlyMoveGroupOption('C')).last);
        await tester.pumpAndSettle();
      }

      await _openDialog(tester);
      await tap('refly-move-confirm');
      server.reFlightsUnreadable = true;
      await chooseOtherGroup();
      await tap('refly-move-confirm');

      expect(find.text(_l10n.reFlyEarlierUnreadBody), findsOneWidget);
      expect(_key('refly-move-open-created'), findsNothing);
      await tap('refly-move-find-created');
      expect(_key('refly-move-open-created'), findsNothing);
      expect(_key('refly-move-close-created'), findsOneWidget);

      server.reFlightsUnreadable = false;
      await tap('refly-move-find-created');
      await tap('refly-move-open-created');
      expect(find.text(_l10n.reFlyMoveDone('Ann Lee', 'B')), findsOneWidget);
    });

    testWidgets('retries an unreachable server with the same id', (
      tester,
    ) async {
      final server = _flown()..offlineOnEntry = true;
      await pumpScoringPage(tester, server, round: 1, group: 1);
      await _openDialog(tester);
      await tester.tap(_key('refly-move-confirm'));
      await tester.pumpAndSettle();
      server.offlineOnEntry = false;
      await tester.tap(find.text(_l10n.reFlyTryAgain));
      await tester.pumpAndSettle();

      expect(server.moveRequests, hasLength(2));
      expect(server.moveRequests[0]['id'], server.moveRequests[1]['id']);
      expect(_key('refly-move-dialog'), findsNothing);
    });

    testWidgets('holds the page while a move is pending', (tester) async {
      final hold = Completer<void>();
      final server = _flown()..holdMove = hold;
      await pumpScoringPage(tester, server, round: 1, group: 1);
      await _openDialog(tester);
      await tester.tap(_key('refly-move-confirm'));
      await tester.pump();

      GoRouter.of(tester.element(_key('refly-move-dialog'))).go(
        '/contest-administration/contests/${matrixContest().id.value}/matrix',
      );
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      expect(find.text(_l10n.reFlyStillMoving), findsOneWidget);
      expect(find.text('Matrix stub'), findsNothing);
      expect(await UnsavedChangesGuard.confirmCloseAll(), isFalse);
      expect(
        tester.widget<TextButton>(_key('refly-move-cancel')).onPressed,
        isNull,
      );

      hold.complete();
      await tester.pumpAndSettle();
      expect(_key('refly-move-dialog'), findsNothing);
    });

    for (final brightness in Brightness.values) {
      testWidgets(
        'fits a narrow window at the largest text, ${brightness.name}',
        (tester) async {
          tester.platformDispatcher.platformBrightnessTestValue = brightness;
          addTearDown(
            tester.platformDispatcher.clearPlatformBrightnessTestValue,
          );
          final server = _flown(matrix: drawnMatrix(lanes: true))
            ..moveTargets = [
              _target(
                2,
                fit: ReFlightMoveFit.notIdeal,
                code: 'team_conflict',
                freeLanes: [3],
              ),
            ];
          await pumpScoringPage(
            tester,
            server,
            size: const Size(360, 2000),
            textScale: 1.5,
            round: 1,
            group: 1,
          );
          await _openDialog(tester);
          await tester.tap(_key('refly-move-group'), warnIfMissed: false);
          await tester.pumpAndSettle();

          expect(tester.takeException(), isNull);
        },
      );
    }
  });
}
