import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soar_score_contest/l10n/app_localizations_en.dart';
import 'package:soar_score_contest/router.dart';
import 'package:soar_score_contest/widgets/unsaved_changes_guard.dart';
import 'package:soar_score_core/soar_score_core.dart';

import '../support/matrix_test_support.dart';
import '../support/scoring_test_support.dart';

final _l10n = AppLocalizationsEn();

Finder _key(String key) => find.byKey(ValueKey(key));

const _score = {'time_flown': 540, 'launch_height': 45, 'landing': 'points_50'};

/// Round 1 with both pilots of group A scored.
ScoringServer _flown({CurrentMatrix? matrix, LifecycleState? state}) {
  final server = ScoringServer(
    matrix: matrix,
    contest: state == null ? null : matrixContest(state: state),
  );
  server.seedScore(scoringAssignmentId(1, 1), _score);
  server.seedScore(scoringAssignmentId(1, 2), _score);
  return server;
}

Future<void> _openMenu(WidgetTester tester) async {
  await tester.tap(_key('group-more'));
  await tester.pumpAndSettle();
}

Future<void> _openPage(WidgetTester tester) async {
  await _openMenu(tester);
  await tester.tap(_key('menu-refly-group'));
  await tester.pumpAndSettle();
  await tester.tap(_key('refly-group-yes'));
  await tester.pumpAndSettle();
}

PopupMenuItem<String> _item(WidgetTester tester) =>
    tester.widget<PopupMenuItem<String>>(_key('menu-refly-group'));

void main() {
  testWidgets('offers the stored group only once it has been read', (
    tester,
  ) async {
    final server = _flown()..loseReFlyResponse = true;
    await pumpScoringPage(tester, server, round: 1, group: 1);
    await _openPage(tester);
    Future<void> tap(String key) async {
      await tester.ensureVisible(_key(key));
      await tester.pumpAndSettle();
      await tester.tap(_key(key));
      await tester.pumpAndSettle();
    }

    await tap('refly-grant-Ann Lee');
    await tap('wizard-primary');
    server.reFlightsUnreadable = true;
    await tap('refly-grant-Bo Ray');
    await tap('wizard-primary');

    expect(find.text(_l10n.reFlyEarlierUnreadBody), findsOneWidget);
    expect(_key('refly-open-created'), findsNothing);
    await tap('refly-find-created');
    expect(_key('refly-open-created'), findsNothing);

    server.reFlightsUnreadable = false;
    await tap('refly-find-created');
    await tap('refly-open-created');
    expect(
      GoRouter.of(tester.element(find.byType(Scaffold).first))
          .state
          .uri
          .queryParameters['group'],
      '${server.matrixServer.reFlights.single.flownGroup}',
    );
  });

  testWidgets('shows the stored group when a changed retry follows a lost '
      'response', (tester) async {
    final server = _flown()..loseReFlyResponse = true;
    await pumpScoringPage(tester, server, round: 1, group: 1);
    await _openPage(tester);
    Future<void> tap(String key) async {
      await tester.ensureVisible(_key(key));
      await tester.pumpAndSettle();
      await tester.tap(_key(key));
      await tester.pumpAndSettle();
    }

    await tap('refly-grant-Ann Lee');
    await tap('wizard-primary');
    expect(find.text(_l10n.reFlyTryAgain), findsOneWidget);
    await tap('refly-grant-Bo Ray');
    await tap('wizard-primary');

    expect(find.text(_l10n.reFlyEarlierTitle), findsOneWidget);
    expect(find.text(_l10n.reFlyEarlierBody), findsOneWidget);
    expect(_key('wizard-primary'), findsNothing);
    await tap('refly-open-created');
    expect(find.text(_l10n.reFlyLeaveTitle), findsNothing);
    expect(
      GoRouter.of(tester.element(find.byType(Scaffold).first))
          .state
          .uri
          .queryParameters['group'],
      '${server.matrixServer.reFlights.single.flownGroup}',
    );
  });

  group('the group menu', () {
    testWidgets('is off for a group that has not flown', (tester) async {
      await pumpScoringPage(tester, ScoringServer(), round: 1, group: 1);
      await _openMenu(tester);

      expect(_item(tester).enabled, isFalse);
      expect(find.text(_l10n.reFlyNoteNotFlown), findsOneWidget);
    });

    testWidgets('is off for a locked group', (tester) async {
      await pumpScoringPage(
        tester,
        _flown(matrix: drawnMatrix(lockedGroups: {(1, 1)})),
        round: 1,
        group: 1,
      );
      await _openMenu(tester);

      expect(_item(tester).enabled, isFalse);
      expect(find.text(_l10n.reFlyNoteLocked), findsOneWidget);
    });

    testWidgets('is off once every pilot has been re-flown from the group', (
      tester,
    ) async {
      final server = _flown()..seedReFlight(1, 1);
      await pumpScoringPage(tester, server, round: 1, group: 1);
      await _openMenu(tester);

      expect(_item(tester).enabled, isFalse);
      expect(find.text(_l10n.reFlyNoteAllReFlown), findsOneWidget);
    });

    testWidgets('is off when every score left to claim is locked', (
      tester,
    ) async {
      final server = _flown()
        ..lockedScores.addAll([
          scoringAssignmentId(1, 1),
          scoringAssignmentId(1, 2),
        ]);
      await pumpScoringPage(tester, server, round: 1, group: 1);
      await _openMenu(tester);

      expect(_item(tester).enabled, isFalse);
      expect(find.text(_l10n.reFlyNoteScoresLocked), findsOneWidget);
    });

    testWidgets('asks first, and Cancel stays on the group', (tester) async {
      await pumpScoringPage(tester, _flown(), round: 1, group: 1);
      await _openMenu(tester);
      await tester.tap(_key('menu-refly-group'));
      await tester.pumpAndSettle();

      expect(find.text(_l10n.reFlyDialogTitle), findsOneWidget);
      expect(find.text(_l10n.reFlyDialogBody), findsOneWidget);
      await tester.tap(_key('refly-group-cancel'));
      await tester.pumpAndSettle();
      expect(find.text(_l10n.reFlySelectionTitle), findsNothing);
    });
  });

  group('the selection page', () {
    testWidgets('creates the group with the pilots granted and opens it', (
      tester,
    ) async {
      final server = _flown();
      await pumpScoringPage(tester, server, round: 1, group: 1);
      await _openPage(tester);

      expect(find.text(_l10n.reFlySelectionTitle), findsOneWidget);
      expect(find.text(_l10n.reFlyBlockedNoGrant), findsOneWidget);
      expect(find.text(_l10n.reFlyGrantedCount(0, 2)), findsOneWidget);
      // A blocked Create does nothing.
      await tester.tap(_key('wizard-primary'));
      await tester.pumpAndSettle();
      expect(server.reFlyRequests, isEmpty);

      await tester.tap(_key('refly-grant-Ann Lee'));
      await tester.pumpAndSettle();
      expect(find.text(_l10n.reFlyGrantedCount(1, 2)), findsOneWidget);
      await tester.tap(_key('wizard-primary'));
      await tester.pumpAndSettle();

      final body = server.reFlyRequests.single;
      expect(body['group'], 1);
      expect(body['reason'], _l10n.reFlyWholeReason);
      expect(body['awarded_participation_ids'], hasLength(1));
      final name = _l10n.reFlightDetailLine('A', 1);
      expect(find.text(_l10n.reFlyCreated(name)), findsOneWidget);
      expect(find.text(_l10n.reFlySelectionTitle), findsNothing);
      expect(
        find.text(
          _l10n.scoreToolbarGroupChoice(_l10n.reFlightGroupName('A', 1)),
        ),
        findsOneWidget,
      );
    });

    testWidgets('grants no re-flight for a pilot whose score is locked', (
      tester,
    ) async {
      final server = _flown()..lockedScores.add(scoringAssignmentId(1, 1));
      await pumpScoringPage(tester, server, round: 1, group: 1);
      await _openPage(tester);

      Switch grant(String pilot) =>
          tester.widget<Switch>(_key('refly-grant-$pilot'));
      expect(grant('Ann Lee').onChanged, isNull);
      expect(grant('Bo Ray').onChanged, isNotNull);
      expect(find.text(_l10n.reFlyScoreLockedNote), findsOneWidget);

      await tester.tap(_key('refly-grant-Bo Ray'));
      await tester.pumpAndSettle();
      await tester.tap(_key('wizard-primary'));
      await tester.pumpAndSettle();
      expect(
        server.reFlyRequests.single['awarded_participation_ids'],
        hasLength(1),
      );
    });

    testWidgets('asks before leaving with a pilot granted', (tester) async {
      await pumpScoringPage(tester, _flown(), round: 1, group: 1);
      await _openPage(tester);
      await tester.tap(_key('refly-grant-Ann Lee'));
      await tester.pumpAndSettle();

      await tester.tap(_key('wizard-back'));
      await tester.pumpAndSettle();
      expect(find.text(_l10n.reFlyLeaveTitle), findsOneWidget);
      await tester.tap(find.text(_l10n.reFlyKeepEditing));
      await tester.pumpAndSettle();
      expect(find.text(_l10n.reFlySelectionTitle), findsOneWidget);

      await tester.tap(_key('wizard-back'));
      await tester.pumpAndSettle();
      await tester.tap(find.text(_l10n.reFlyLeave));
      await tester.pumpAndSettle();
      expect(find.text(_l10n.reFlySelectionTitle), findsNothing);
    });

    for (final status in [201, 409]) {
      testWidgets('stays while a create answered $status is pending', (
        tester,
      ) async {
        final hold = Completer<void>();
        final server = _flown()
          ..reFlyStatus = status
          ..holdReFly = hold;
        await pumpScoringPage(tester, server, round: 1, group: 1);
        await _openPage(tester);
        await tester.tap(_key('refly-grant-Ann Lee'));
        await tester.pumpAndSettle();
        await tester.tap(_key('wizard-primary'));
        await tester.pump();

        GoRouter.of(tester.element(find.text(_l10n.reFlySelectionTitle)))
            .go(contestScoringPath(matrixContest().id.value));
        await tester.pump();
        await tester.pump(const Duration(seconds: 1));

        expect(find.text(_l10n.reFlyStillCreating), findsOneWidget);
        expect(find.text(_l10n.reFlyLeaveTitle), findsNothing);
        expect(find.text(_l10n.reFlySelectionTitle), findsOneWidget);
        expect(await UnsavedChangesGuard.confirmCloseAll(), isFalse);

        hold.complete();
        await tester.pumpAndSettle();

        expect(find.text(_l10n.reFlyStillCreating), findsNothing);
        expect(
          find.text(_l10n.reFlySelectionTitle),
          status == 201 ? findsNothing : findsOneWidget,
        );
        expect(
          find.text(_l10n.reFlyFailedTitle),
          status == 201 ? findsNothing : findsOneWidget,
        );
      });
    }

    testWidgets('leaves at once when nothing was chosen', (tester) async {
      await pumpScoringPage(tester, _flown(), round: 1, group: 1);
      await _openPage(tester);
      await tester.tap(_key('wizard-back'));
      await tester.pumpAndSettle();

      expect(find.text(_l10n.reFlyLeaveTitle), findsNothing);
      expect(find.text(_l10n.reFlySelectionTitle), findsNothing);
    });

    testWidgets('keeps the choices when the server refuses', (tester) async {
      final server = _flown()..reFlyStatus = 409;
      await pumpScoringPage(tester, server, round: 1, group: 1);
      await _openPage(tester);
      await tester.tap(_key('refly-grant-Ann Lee'));
      await tester.pumpAndSettle();
      await tester.tap(_key('wizard-primary'));
      await tester.pumpAndSettle();

      expect(find.text(_l10n.reFlyFailedTitle), findsOneWidget);
      expect(find.text(_l10n.reFlyGrantedCount(1, 2)), findsOneWidget);
      // Going back to scoring asks, like any other way of leaving.
      await tester.tap(find.text(_l10n.reFlyReload));
      await tester.pumpAndSettle();
      expect(find.text(_l10n.reFlyLeaveTitle), findsOneWidget);
      await tester.tap(find.text(_l10n.reFlyKeepEditing));
      await tester.pumpAndSettle();
      expect(find.text(_l10n.reFlyGrantedCount(1, 2)), findsOneWidget);

      await tester.tap(find.text(_l10n.reFlyReload));
      await tester.pumpAndSettle();
      await tester.tap(find.text(_l10n.reFlyLeave));
      await tester.pumpAndSettle();
      expect(find.text(_l10n.reFlySelectionTitle), findsNothing);
    });

    testWidgets('retries an unreachable server with the same id', (
      tester,
    ) async {
      final server = _flown()..offlineOnEntry = true;
      await pumpScoringPage(tester, server, round: 1, group: 1);
      await _openPage(tester);
      await tester.tap(_key('refly-grant-Ann Lee'));
      await tester.pumpAndSettle();
      await tester.tap(_key('wizard-primary'));
      await tester.pumpAndSettle();
      server.offlineOnEntry = false;
      await tester.tap(find.text(_l10n.reFlyTryAgain));
      await tester.pumpAndSettle();

      expect(server.reFlyRequests, hasLength(2));
      expect(server.reFlyRequests[0]['id'], server.reFlyRequests[1]['id']);
      expect(find.text(_l10n.reFlySelectionTitle), findsNothing);
    });

    testWidgets('fits a narrow window at the largest text', (tester) async {
      await pumpScoringPage(
        tester,
        _flown(),
        size: const Size(600, 1200),
        textScale: 1.5,
        round: 1,
        group: 1,
      );
      await _openPage(tester);
      await tester.tap(_key('refly-grant-Ann Lee'));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
    });
  });

  testWidgets('the group picker steps through the re-flight group after its '
      'source', (tester) async {
    final server = _flown()..seedReFlight(1, 1);
    await pumpScoringPage(tester, server, round: 1, group: 1);

    await tester.tap(_key('group-next'));
    await tester.pumpAndSettle();
    expect(
      find.text(_l10n.scoreToolbarGroupChoice(_l10n.reFlightGroupName('A', 1))),
      findsOneWidget,
    );
    await tester.tap(_key('group-next'));
    await tester.pumpAndSettle();
    expect(find.text(_l10n.scoreToolbarGroupTitle('B', 2)), findsOneWidget);
  });

  testWidgets('a cancelled re-flight leaves no group', (tester) async {
    final server = _flown()
      ..seedReFlight(1, 1, status: ReFlightStatus.cancelled);
    await pumpScoringPage(tester, server, round: 1, group: 1);

    await tester.tap(_key('group-next'));
    await tester.pumpAndSettle();
    expect(find.text(_l10n.scoreToolbarGroupTitle('B', 2)), findsOneWidget);
  });
}
