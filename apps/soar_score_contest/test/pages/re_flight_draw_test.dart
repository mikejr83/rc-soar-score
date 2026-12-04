import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soar_score_api/soar_score_api.dart';
import 'package:soar_score_contest/l10n/app_localizations_en.dart';
import 'package:soar_score_contest/router.dart';
import 'package:soar_score_contest/services/sync/app_sync_state.dart';
import 'package:soar_score_contest/services/sync/sync_problem.dart';
import 'package:soar_score_contest/services/sync/sync_scope_summary.dart';
import 'package:soar_score_contest/widgets/unsaved_changes_guard.dart';
import 'package:soar_score_core/soar_score_core.dart';

import '../support/fake_app_sync.dart';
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

ReFlightDrawContextView _context({
  int recommended = 2,
  int maximum = 4,
  Map<int, String> claimBlocks = const {},
  Set<int> retired = const {},
}) => ReFlightDrawContextView(
  recommendedSize: recommended,
  maximumSize: maximum,
  pilots: [
    for (var n = 1; n <= 4; n++)
      ReFlightDrawPilotView(
        participationId: scoringParticipationId(n),
        group: n <= 2 ? 1 : 2,
        claimBlock: claimBlocks[n],
        exclusion: retired.contains(n) ? ExcludedReason.retired : null,
      ),
  ],
);

Future<void> _tap(WidgetTester tester, String key) async {
  await tester.ensureVisible(_key(key));
  await tester.pumpAndSettle();
  await tester.tap(_key(key));
  await tester.pumpAndSettle();
}

/// Opens the draw page from the group menu's "No".
Future<void> _openFromGroup(WidgetTester tester) async {
  await _tap(tester, 'group-more');
  await _tap(tester, 'menu-refly-group');
  await _tap(tester, 'refly-group-no');
}

/// Opens "Re-fly in existing group?" from Ann Lee's row.
Future<void> _selectAnn(WidgetTester tester) async {
  await _tap(tester, 'row-menu-${scoringAssignmentId(1, 1).value}');
  await _tap(tester, 'menu-select-reflight');
}

Future<void> _openFromRow(WidgetTester tester) async {
  await _selectAnn(tester);
  await _tap(tester, 'refly-existing-no');
}

Future<void> _search(WidgetTester tester, String query) async {
  await tester.ensureVisible(_key('draw-search'));
  await tester.enterText(_key('draw-search'), query);
  await tester.pumpAndSettle();
}

Future<void> _add(WidgetTester tester, String name) async {
  await _search(tester, name);
  await _tap(tester, 'draw-result-$name');
}

bool _blockedBy(String text) => find.text(text).evaluate().isNotEmpty;

/// The name of the one pilot listed as added at random.
String _drawnName(WidgetTester tester) {
  const names = ['Ann Lee', 'Bo Ray', 'Cy Fox', 'Di Park'];
  return names.singleWhere(
    (name) => find
        .descendant(
          of: _key('draw-pilot-$name'),
          matching: find.textContaining(_l10n.reFlyDrawHowRandom),
        )
        .evaluate()
        .isNotEmpty,
  );
}

void main() {
  group('the way in', () {
    testWidgets('No on the group question opens an empty draw', (tester) async {
      await pumpScoringPage(tester, _flown(), round: 1, group: 1);
      await _openFromGroup(tester);

      expect(_key('draw-empty'), findsOneWidget);
      expect(find.text(_l10n.reFlyDrawMinNone), findsOneWidget);
      expect(_blockedBy(_l10n.reFlyDrawBlockedTwo), isTrue);
      expect(_key('draw-deviation'), findsNothing);
    });

    testWidgets('No on the row question lists the pilot and warns a move was '
        'possible', (tester) async {
      await pumpScoringPage(tester, _flown(), round: 1, group: 1);
      await _selectAnn(tester);
      expect(find.text(_l10n.reFlyExistingBody), findsOneWidget);
      await _tap(tester, 'refly-existing-no');

      expect(
        find.descendant(
          of: _key('draw-pilot-Ann Lee'),
          matching: find.textContaining(_l10n.reFlyDrawHowRow),
        ),
        findsOneWidget,
      );
      expect(_key('draw-deviation'), findsOneWidget);
      expect(find.text(_l10n.reFlyDrawDevBody('Ann Lee', 'B')), findsOneWidget);
    });

    testWidgets('goes straight to the draw when no group can take the pilot', (
      tester,
    ) async {
      final server = _flown()
        ..moveTargets = const [
          ReFlightMoveTargetView(
            group: 2,
            fit: ReFlightMoveFit.blocked,
            code: 'group_already_flown',
            pilots: 2,
            capacity: 3,
          ),
        ];
      await pumpScoringPage(tester, server, round: 1, group: 1);
      await _selectAnn(tester);

      expect(_key('refly-existing-dialog'), findsNothing);
      expect(_key('draw-pilot-Ann Lee'), findsOneWidget);
      expect(_key('draw-deviation'), findsNothing);
    });

    testWidgets('says why a pilot who cannot be granted gets no draw', (
      tester,
    ) async {
      final server = _flown()
        ..drawContext = _context(claimBlocks: {1: 'draw_in_progress'});
      await pumpScoringPage(tester, server, round: 1, group: 1);
      await _openFromRow(tester);

      expect(find.text(_l10n.reFlyDrawOtherDraw), findsOneWidget);
      expect(_key('draw-random'), findsNothing);
    });
  });

  group('putting the group together', () {
    testWidgets('draws, chooses and creates, sending every draw', (
      tester,
    ) async {
      final server = _flown();
      await pumpScoringPage(tester, server, round: 1, group: 1);
      await _openFromRow(tester);
      await _tap(tester, 'draw-random');
      final name = _drawnName(tester);
      expect(find.text(_l10n.reFlyDrawNoteChoose), findsOneWidget);
      expect(_blockedBy(_l10n.reFlyDrawBlockedChoice(1)), isTrue);
      await _tap(tester, 'draw-choice-$name-accepts');
      expect(_blockedBy(_l10n.reFlyDrawBlockedDeviation), isTrue);
      await _tap(tester, 'draw-deviation-accept');
      await _tap(tester, 'wizard-primary');

      final sent = server.drawRequests.single;
      expect(sent['seed'], 7);
      expect(sent['requested_group_size'], 2);
      expect(sent['deviation_acknowledged'], isTrue);
      expect(sent['size_exception_confirmed'], isFalse);
      expect(sent['reason'], _l10n.reFlyMoveReason);
      expect((sent['history'] as List).map((a) => (a as Map)['action']), [
        'added',
        'drawn',
        'chose',
      ]);
      expect((sent['history'] as List).last, containsPair('choice', 'accepts'));
      expect(
        find.text(_l10n.reFlyCreated(_l10n.reFlightDetailLine('A', 1))),
        findsOneWidget,
      );
    });

    testWidgets('a declined pilot stays listed and is not counted', (
      tester,
    ) async {
      await pumpScoringPage(tester, _flown(), round: 1, group: 1);
      await _openFromGroup(tester);
      await _add(tester, 'Ann Lee');
      await _tap(tester, 'draw-random');
      final name = _drawnName(tester);
      await _tap(tester, 'draw-choice-$name-declines');

      expect(find.text(_l10n.reFlyDrawNoteDeclined), findsOneWidget);
      expect(
        find.text(
          '${_l10n.reFlyDrawCount(1, 2)} · ${_l10n.reFlyDrawDeclinedCount(1)}',
        ),
        findsOneWidget,
      );
      await _tap(tester, 'draw-random');
      expect(_drawnNames(tester), hasLength(2));
    });

    testWidgets('a declined pilot cannot be removed or drawn again', (
      tester,
    ) async {
      final server = _flown()..drawContext = _context(recommended: 4);
      await pumpScoringPage(tester, server, round: 1, group: 1);
      await _openFromGroup(tester);
      await _add(tester, 'Ann Lee');
      await _tap(tester, 'draw-random');
      final name = _drawnName(tester);
      IconButton remove() =>
          tester.widget<IconButton>(_key('draw-remove-$name'));
      await _tap(tester, 'draw-choice-$name-declines');

      expect(remove().onPressed, isNull);

      // A choice made by mistake can be corrected, and the pilot removed, but
      // Add Random leaves them out from then on.
      await _tap(tester, 'draw-choice-$name-accepts');
      await _tap(tester, 'draw-remove-$name');
      await _tap(tester, 'draw-random');
      await _tap(tester, 'draw-random');

      expect(_key('draw-pilot-$name'), findsNothing);
      expect(_drawnNames(tester), hasLength(2));
      expect(find.text(_l10n.reFlyDrawRandomNone), findsOneWidget);
    });

    testWidgets('a full group takes no more pilots until it grows', (
      tester,
    ) async {
      await pumpScoringPage(tester, _flown(), round: 1, group: 1);
      await _openFromGroup(tester);
      await _add(tester, 'Ann Lee');
      await _add(tester, 'Bo Ray');

      expect(find.text(_l10n.reFlyDrawRandomFull), findsOneWidget);
      await _search(tester, 'Cy');
      expect(find.textContaining(_l10n.reFlyDrawFull), findsOneWidget);
      await _tap(tester, 'draw-size-up');
      await _tap(tester, 'draw-result-Cy Fox');
      expect(_key('draw-pilot-Cy Fox'), findsOneWidget);
    });

    testWidgets('search marks who is listed and who cannot be granted', (
      tester,
    ) async {
      final server = _flown()
        ..drawContext = _context(claimBlocks: {2: 'score_locked'});
      await pumpScoringPage(tester, server, round: 1, group: 1);
      await _openFromGroup(tester);
      await _add(tester, 'Ann Lee');
      await _search(tester, 'Ann');
      expect(find.textContaining(_l10n.reFlyDrawListed), findsOneWidget);
      await _search(tester, 'Bo');
      expect(find.textContaining(_l10n.reFlyScoreLockedNote), findsOneWidget);
      expect(
        tester.widget<ListTile>(_key('draw-result-Bo Ray')).enabled,
        isFalse,
      );
      await _search(tester, 'zzz');
      expect(find.text(_l10n.reFlyDrawNoMatch('zzz')), findsOneWidget);
    });

    testWidgets('asks to confirm a group below the usual size', (tester) async {
      final server = _flown()..drawContext = _context(recommended: 3);
      await pumpScoringPage(tester, server, round: 1, group: 1);
      await _openFromGroup(tester);
      await _add(tester, 'Ann Lee');
      await _add(tester, 'Bo Ray');
      // Asking for two places fills the group, still below the usual three.
      await _tap(tester, 'draw-size-down');

      expect(_blockedBy(_l10n.reFlyDrawBlockedSmall), isTrue);
      expect(find.text(_l10n.reFlyDrawSmallTitle(2, 3)), findsOneWidget);
      await _tap(tester, 'draw-exception-accept');
      await _tap(tester, 'wizard-primary');

      expect(server.drawRequests.single['size_exception_confirmed'], isTrue);
    });

    testWidgets('asks to confirm a group with places left empty', (
      tester,
    ) async {
      final server = _flown();
      await pumpScoringPage(tester, server, round: 1, group: 1);
      await _openFromGroup(tester);
      await _tap(tester, 'draw-size-up');
      await _add(tester, 'Ann Lee');
      await _add(tester, 'Bo Ray');

      // Two meets the usual size, but three places were asked for.
      expect(_blockedBy(_l10n.reFlyDrawBlockedSmall), isTrue);
      expect(find.text(_l10n.reFlyDrawShortTitle(2, 3)), findsOneWidget);
      expect(find.text(_l10n.reFlyDrawSmallConfirm(2, 3)), findsOneWidget);
      await _tap(tester, 'draw-exception-accept');
      await _tap(tester, 'wizard-primary');

      final sent = server.drawRequests.single;
      expect(sent['requested_group_size'], 3);
      expect(sent['size_exception_confirmed'], isTrue);
    });

    testWidgets('says when the places cannot be filled', (tester) async {
      final server = _flown()..drawContext = _context(retired: {3, 4});
      await pumpScoringPage(tester, server, round: 1, group: 1);
      await _openFromGroup(tester);
      await _tap(tester, 'draw-size-up');

      expect(find.text(_l10n.reFlyDrawOverTitle(2)), findsOneWidget);
      // There is nothing to confirm until the group has pilots.
      expect(_key('draw-exception-accept'), findsNothing);
      await _add(tester, 'Ann Lee');
      await _add(tester, 'Bo Ray');
      expect(find.text(_l10n.reFlyDrawSmallConfirm(2, 3)), findsOneWidget);
    });
  });

  group('leaving and failing', () {
    testWidgets('leaves at once when nothing changed', (tester) async {
      await pumpScoringPage(tester, _flown(), round: 1, group: 1);
      await _openFromRow(tester);
      await _tap(tester, 'wizard-back');

      expect(find.text(_l10n.reFlyLeaveTitle), findsNothing);
      expect(find.text(_l10n.reFlySelectionTitle), findsNothing);
    });

    testWidgets('asks before leaving with pilots listed', (tester) async {
      await pumpScoringPage(tester, _flown(), round: 1, group: 1);
      await _openFromGroup(tester);
      await _add(tester, 'Ann Lee');
      await _tap(tester, 'wizard-back');

      expect(find.text(_l10n.reFlyLeaveTitle), findsOneWidget);
    });

    testWidgets('asks before leaving after the claimant is swapped', (
      tester,
    ) async {
      await pumpScoringPage(tester, _flown(), round: 1, group: 1);
      await _openFromRow(tester);
      await _tap(tester, 'draw-remove-Ann Lee');
      await _add(tester, 'Bo Ray');
      // The pilot who could have been moved is no longer granted.
      expect(_key('draw-deviation'), findsNothing);
      await _tap(tester, 'wizard-back');

      expect(find.text(_l10n.reFlyLeaveTitle), findsOneWidget);
    });

    testWidgets('leaves at once when the list is back as it opened', (
      tester,
    ) async {
      await pumpScoringPage(tester, _flown(), round: 1, group: 1);
      await _openFromRow(tester);
      await _tap(tester, 'draw-remove-Ann Lee');
      await _add(tester, 'Ann Lee');
      await _tap(tester, 'wizard-back');

      expect(find.text(_l10n.reFlyLeaveTitle), findsNothing);
      expect(find.text(_l10n.reFlySelectionTitle), findsNothing);
    });

    testWidgets('keeps the group when the server refuses', (tester) async {
      final server = _flown()..drawStatus = 409;
      await pumpScoringPage(tester, server, round: 1, group: 1);
      await _openFromGroup(tester);
      await _add(tester, 'Ann Lee');
      await _add(tester, 'Bo Ray');
      await _tap(tester, 'wizard-primary');

      expect(find.text(_l10n.reFlyFailedTitle), findsOneWidget);
      expect(_key('draw-pilot-Ann Lee'), findsOneWidget);
      expect(_key('draw-pilot-Bo Ray'), findsOneWidget);
      // Going back to scoring asks, like any other way of leaving.
      await tester.ensureVisible(find.text(_l10n.reFlyReload));
      await tester.tap(find.text(_l10n.reFlyReload));
      await tester.pumpAndSettle();
      expect(find.text(_l10n.reFlyLeaveTitle), findsOneWidget);
      await tester.tap(find.text(_l10n.reFlyKeepEditing));
      await tester.pumpAndSettle();
      expect(_key('draw-pilot-Bo Ray'), findsOneWidget);

      server.drawStatus = 201;
      await _tap(tester, 'wizard-primary');
      expect(server.drawRequests, hasLength(2));
      expect(find.text(_l10n.reFlySelectionTitle), findsNothing);
    });

    testWidgets('shows the stored group when a changed retry follows a lost '
        'response', (tester) async {
      final server = _flown()..loseDrawResponse = true;
      await pumpScoringPage(tester, server, round: 1, group: 1);
      await _openFromGroup(tester);
      await _add(tester, 'Ann Lee');
      await _add(tester, 'Bo Ray');
      await _tap(tester, 'wizard-primary');
      expect(find.text(_l10n.reFlyTryAgain), findsOneWidget);

      await _tap(tester, 'draw-choice-Bo Ray-accepts');
      await _tap(tester, 'wizard-primary');

      expect(find.text(_l10n.reFlyEarlierTitle), findsOneWidget);
      expect(find.text(_l10n.reFlyEarlierBody), findsOneWidget);
      expect(_key('wizard-primary'), findsNothing);
      // Nothing here can be saved any more, so leaving does not ask.
      await _tap(tester, 'draw-open-created');
      expect(find.text(_l10n.reFlyLeaveTitle), findsNothing);
      expect(
        GoRouter.of(tester.element(find.byType(Scaffold).first))
            .state
            .uri
            .queryParameters['group'],
        '${server.matrixServer.reFlights.single.flownGroup}',
      );
    });

    testWidgets('offers the stored group only once it has been read', (
      tester,
    ) async {
      final server = _flown()..loseDrawResponse = true;
      await pumpScoringPage(tester, server, round: 1, group: 1);
      await _openFromGroup(tester);
      await _add(tester, 'Ann Lee');
      await _add(tester, 'Bo Ray');
      await _tap(tester, 'wizard-primary');
      server.reFlightsUnreadable = true;
      await _tap(tester, 'draw-choice-Bo Ray-accepts');
      await _tap(tester, 'wizard-primary');

      expect(find.text(_l10n.reFlyEarlierUnreadBody), findsOneWidget);
      expect(_key('draw-open-created'), findsNothing);
      await _tap(tester, 'draw-find-created');
      expect(_key('draw-open-created'), findsNothing);

      server.reFlightsUnreadable = false;
      await _tap(tester, 'draw-find-created');
      expect(find.text(_l10n.reFlyEarlierBody), findsOneWidget);
      await _tap(tester, 'draw-open-created');
      expect(
        GoRouter.of(tester.element(find.byType(Scaffold).first))
            .state
            .uri
            .queryParameters['group'],
        '${server.matrixServer.reFlights.single.flownGroup}',
      );
    });

    testWidgets('says which pilot can no longer be granted after a refusal', (
      tester,
    ) async {
      final server = _flown()..drawStatus = 409;
      await pumpScoringPage(tester, server, round: 1, group: 1);
      await _openFromGroup(tester);
      await _add(tester, 'Ann Lee');
      await _add(tester, 'Bo Ray');
      server.drawContext = _context(claimBlocks: {2: 'score_locked'});
      await _tap(tester, 'wizard-primary');

      expect(
        find.text(
          _l10n.reFlyDrawBlockedPilot('Bo Ray', _l10n.reFlyScoreLockedNote),
        ),
        findsOneWidget,
      );
      await _tap(tester, 'draw-choice-Bo Ray-accepts');
      expect(
        find.text(
          _l10n.reFlyDrawBlockedPilot('Bo Ray', _l10n.reFlyScoreLockedNote),
        ),
        findsNothing,
      );
    });

    testWidgets('replaces drawn pilots whose pick can no longer be repeated', (
      tester,
    ) async {
      final server = _flown()..drawStatus = 409;
      await pumpScoringPage(tester, server, round: 1, group: 1);
      await _openFromGroup(tester);
      await _add(tester, 'Ann Lee');
      await _tap(tester, 'draw-random');
      final drawn = _drawnName(tester);
      await _tap(tester, 'draw-choice-$drawn-accepts');
      const names = ['Ann Lee', 'Bo Ray', 'Cy Fox', 'Di Park'];
      server.drawContext = _context(retired: {names.indexOf(drawn) + 1});
      await _tap(tester, 'wizard-primary');

      expect(_key('draw-redraw'), findsOneWidget);
      expect(_key('draw-pilot-$drawn'), findsNothing);
      expect(_key('draw-pilot-Ann Lee'), findsOneWidget);

      server.drawStatus = 201;
      await _tap(tester, 'draw-random');
      expect(_key('draw-redraw'), findsNothing);
      final again = _drawnName(tester);
      await _tap(tester, 'draw-choice-$again-accepts');
      await _tap(tester, 'wizard-primary');

      // The history starts again from the pilots still listed.
      expect(
        (server.drawRequests.last['history'] as List).map(
          (a) => (a as Map)['action'],
        ),
        ['added', 'drawn', 'chose'],
      );
    });

    testWidgets('retries an unreachable server with the same id', (
      tester,
    ) async {
      final server = _flown()..offlineOnEntry = true;
      await pumpScoringPage(tester, server, round: 1, group: 1);
      await _openFromGroup(tester);
      await _add(tester, 'Ann Lee');
      await _add(tester, 'Bo Ray');
      await _tap(tester, 'wizard-primary');
      server.offlineOnEntry = false;
      await tester.ensureVisible(find.text(_l10n.reFlyTryAgain));
      await tester.tap(find.text(_l10n.reFlyTryAgain));
      await tester.pumpAndSettle();

      expect(server.drawRequests, hasLength(2));
      expect(server.drawRequests[0]['id'], server.drawRequests[1]['id']);
    });

    testWidgets('holds the page while Create is pending', (tester) async {
      final hold = Completer<void>();
      final server = _flown()..holdDraw = hold;
      await pumpScoringPage(tester, server, round: 1, group: 1);
      await _openFromGroup(tester);
      await _add(tester, 'Ann Lee');
      await _add(tester, 'Bo Ray');
      await tester.tap(_key('wizard-primary'));
      await tester.pump();

      GoRouter.of(tester.element(find.text(_l10n.reFlySelectionTitle)))
          .go(contestScoringPath(matrixContest().id.value));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      expect(find.text(_l10n.reFlyStillCreating), findsOneWidget);
      expect(await UnsavedChangesGuard.confirmCloseAll(), isFalse);
      hold.complete();
      await tester.pumpAndSettle();
      expect(find.text(_l10n.reFlySelectionTitle), findsNothing);
    });

    testWidgets('says a group can be created without a connection', (
      tester,
    ) async {
      final sync = FakeAppSync(
        state: AppSyncState(
          scopes: {
            ContestScopeKey(matrixContest().id): const SyncScopeSummary(
              problem: SyncProblem.offline,
            ),
          },
        ),
      );
      await pumpScoringPage(tester, _flown(), round: 1, group: 1, sync: sync);
      await _openFromGroup(tester);

      expect(_key('draw-offline'), findsOneWidget);
    });
  });

  for (final brightness in Brightness.values) {
    testWidgets(
      'fits a narrow window at the largest text, ${brightness.name}',
      (tester) async {
        tester.platformDispatcher.platformBrightnessTestValue = brightness;
        addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
        final server = _flown()..drawContext = _context(recommended: 4);
        await pumpScoringPage(
          tester,
          server,
          size: const Size(360, 2000),
          textScale: 1.5,
          round: 1,
          group: 1,
        );
        await _openFromRow(tester);
        await _tap(tester, 'draw-random');
        await _search(tester, 'a');

        expect(tester.takeException(), isNull);
      },
    );
  }
}

/// The pilots listed as added at random.
List<String> _drawnNames(WidgetTester tester) => [
  for (final name in const ['Ann Lee', 'Bo Ray', 'Cy Fox', 'Di Park'])
    if (find
        .descendant(
          of: _key('draw-pilot-$name'),
          matching: find.textContaining(_l10n.reFlyDrawHowRandom),
        )
        .evaluate()
        .isNotEmpty)
      name,
];
