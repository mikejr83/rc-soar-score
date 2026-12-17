import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soar_score_contest/l10n/app_localizations_en.dart';
import 'package:soar_score_core/soar_score_core.dart';

import '../support/matrix_test_support.dart';
import '../support/scoring_test_support.dart';

final _l10n = AppLocalizationsEn();

Finder _key(String key) => find.byKey(ValueKey(key));

Future<void> _openRowMenu(WidgetTester tester, int pilot) async {
  await tester.tap(_key('row-menu-${scoringAssignmentId(1, pilot).value}'));
  await tester.pumpAndSettle();
}

Future<void> _openGroupMenu(WidgetTester tester) async {
  await tester.tap(_key('group-more'));
  await tester.pumpAndSettle();
}

Future<void> _confirm(WidgetTester tester) async {
  await tester.tap(_key('score-lock-confirm'));
  await tester.pumpAndSettle();
}

List<Map<String, dynamic>> _real(ScoringServer server) => [
  for (final r in server.lockRequests)
    if (r['dry_run'] != true) r,
];

void main() {
  group('lock a score', () {
    testWidgets('asks first, then locks with the note and the read revision', (
      tester,
    ) async {
      final server = ScoringServer();
      await pumpScoringPage(tester, server, round: 1, group: 1);
      await _openRowMenu(tester, 1);
      await tester.tap(_key('menu-lock-score'));
      await tester.pumpAndSettle();

      expect(find.text(_l10n.scoreLockTitleScore('Ann Lee')), findsOneWidget);
      expect(find.text(_l10n.scoreLockBodyScore(1, 'A')), findsOneWidget);
      // The dry run is the only request so far.
      expect(server.lockRequests, hasLength(1));
      expect(server.lockRequests.single['dry_run'], isTrue);

      await tester.enterText(_key('score-lock-note'), '  Protest filed  ');
      await _confirm(tester);

      final sent = _real(server).single;
      expect(sent['action'], 'lock');
      expect(sent['scope'], 'score');
      expect(sent['assignment_id'], scoringAssignmentId(1, 1).value);
      expect(sent['reason'], 'Protest filed');
      expect(sent['expected_revision'], 3);
      expect(find.byKey(const ValueKey('score-lock-dialog')), findsNothing);
      expect(find.text(_l10n.scoreLockDoneScore), findsOneWidget);
      expect(find.text(_l10n.scoreLockedScoresChip(1)), findsOneWidget);
    });

    testWidgets('cancel stores nothing', (tester) async {
      final server = ScoringServer();
      await pumpScoringPage(tester, server, round: 1, group: 1);
      await _openRowMenu(tester, 1);
      await tester.tap(_key('menu-lock-score'));
      await tester.pumpAndSettle();
      await tester.tap(_key('score-lock-cancel'));
      await tester.pumpAndSettle();

      expect(_real(server), isEmpty);
      expect(find.text(_l10n.scoreLockedScoresChip(1)), findsNothing);
    });

    testWidgets('a locked score offers Unlock and sends it', (tester) async {
      final server = ScoringServer()
        ..lockedScores.add(scoringAssignmentId(1, 1));
      await pumpScoringPage(tester, server, round: 1, group: 1);
      expect(find.text(_l10n.scoreLockedScoresChip(1)), findsOneWidget);

      await _openRowMenu(tester, 1);
      expect(find.text(_l10n.scoreUnlockMenuScore), findsOneWidget);
      await tester.tap(_key('menu-lock-score'));
      await tester.pumpAndSettle();
      expect(find.text(_l10n.scoreUnlockTitleScore('Ann Lee')), findsOneWidget);
      await _confirm(tester);

      expect(_real(server).single['action'], 'unlock');
      expect(find.text(_l10n.scoreLockedScoresChip(1)), findsNothing);
      expect(find.text(_l10n.scoreUnlockDoneScore), findsOneWidget);
    });

    testWidgets('an unlock whose follow-up failed can be tried again', (
      tester,
    ) async {
      final server = ScoringServer()
        ..lockedScores.add(scoringAssignmentId(1, 1))
        ..lockFollowUpFailsOnce = true;
      await pumpScoringPage(tester, server, round: 1, group: 1);
      await _openRowMenu(tester, 1);
      await tester.tap(_key('menu-lock-score'));
      await tester.pumpAndSettle();
      await _confirm(tester);

      expect(find.text(_l10n.scoreLockFollowUpFailed), findsOneWidget);
      expect(_key('score-lock-dialog'), findsOneWidget);

      await tester.tap(_key('score-lock-retry'));
      await tester.pumpAndSettle();
      expect(_key('score-lock-dialog'), findsNothing);
      expect(_real(server), hasLength(2));
      expect(_real(server).last['expected_revision'], 3);
    });

    testWidgets('a refusal as stale says so and keeps the dialog', (
      tester,
    ) async {
      final server = ScoringServer();
      await pumpScoringPage(tester, server, round: 1, group: 1);
      await _openRowMenu(tester, 1);
      await tester.tap(_key('menu-lock-score'));
      await tester.pumpAndSettle();
      server
        ..lockStatus = 409
        ..lockCode = 'stale_revision';
      await tester.tap(_key('score-lock-confirm'));
      await tester.pumpAndSettle();
      server.lockStatus = 200;

      expect(find.text(_l10n.scoreLockStale), findsOneWidget);
      expect(_key('score-lock-dialog'), findsOneWidget);
    });

    testWidgets('administration lock disables it and says why', (tester) async {
      final server = ScoringServer(
        contest: matrixContest(
          state: LifecycleState.running,
          lock: AdminLock.locked,
        ),
      );
      await pumpScoringPage(tester, server, round: 1, group: 1);
      await _openRowMenu(tester, 1);
      expect(find.text(_l10n.scoreLockNoteAdmin), findsOneWidget);
      await tester.tap(_key('menu-lock-score'), warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(_key('score-lock-dialog'), findsNothing);
      expect(server.lockRequests, isEmpty);
    });
  });

  group('lock a group or a round', () {
    testWidgets('the group menu locks the group in view', (tester) async {
      final server = ScoringServer();
      await pumpScoringPage(tester, server, round: 1, group: 2);
      await _openGroupMenu(tester);
      expect(find.text(_l10n.scoreLockMenuGroup), findsOneWidget);
      await tester.tap(_key('menu-lock-group'));
      await tester.pumpAndSettle();

      expect(find.text(_l10n.scoreLockTitleGroup('B', 1)), findsOneWidget);
      expect(find.text(_l10n.scoreLockBodyGroup(2)), findsOneWidget);
      await _confirm(tester);

      final sent = _real(server).single;
      expect(sent['scope'], 'group');
      expect(sent['group'], 2);
      expect(sent['round_id'], isNotNull);
      expect(sent.containsKey('reason'), isFalse);
    });

    testWidgets('the Lock button of the toolbar locks the group', (
      tester,
    ) async {
      final server = ScoringServer();
      await pumpScoringPage(tester, server, round: 1, group: 1);
      await tester.tap(_key('score-save-all'));
      await tester.pumpAndSettle();
      expect(find.text(_l10n.scoreLockTitleGroup('A', 1)), findsOneWidget);
    });

    testWidgets('the group menu locks the round and names its size', (
      tester,
    ) async {
      final server = ScoringServer();
      await pumpScoringPage(tester, server, round: 1, group: 1);
      await _openGroupMenu(tester);
      await tester.tap(_key('menu-lock-round'));
      await tester.pumpAndSettle();

      expect(find.text(_l10n.scoreLockTitleRound(1)), findsOneWidget);
      expect(find.text(_l10n.scoreLockBodyRound(2, 4)), findsOneWidget);
      await _confirm(tester);
      expect(_real(server).single['scope'], 'round');
    });

    testWidgets('a locked round says why and offers Unlock round', (
      tester,
    ) async {
      final server = ScoringServer(
        matrix: drawnMatrix(round2Status: RoundStatus.locked),
      );
      await pumpScoringPage(tester, server, round: 2, group: 1);
      expect(_key('score-unlock-round'), findsOneWidget);
      await tester.tap(_key('score-unlock-round'));
      await tester.pumpAndSettle();
      expect(find.text(_l10n.scoreUnlockTitleRound(2)), findsOneWidget);
      await _confirm(tester);

      final sent = _real(server).single;
      expect(sent['action'], 'unlock');
      expect(sent['scope'], 'round');
    });

    testWidgets('a locked group offers Unlock group', (tester) async {
      final server = ScoringServer(matrix: drawnMatrix(lockedGroups: {(1, 1)}));
      await pumpScoringPage(tester, server, round: 1, group: 1);
      expect(_key('score-unlock-group'), findsOneWidget);
      await tester.tap(_key('score-unlock-group'));
      await tester.pumpAndSettle();
      expect(find.text(_l10n.scoreUnlockTitleGroup('A', 1)), findsOneWidget);
      expect(find.text(_l10n.scoreUnlockBodyGroup(2)), findsOneWidget);
      await _confirm(tester);
      expect(_real(server).single['scope'], 'group');
    });

    testWidgets('unsaved rows disable group and round locks', (tester) async {
      final server = ScoringServer();
      await pumpScoringPage(tester, server, round: 1, group: 1);
      await tester.tap(_key('score-row-${scoringAssignmentId(1, 1).value}'));
      await tester.pumpAndSettle();
      await tester.enterText(
        _key('score-time-${scoringAssignmentId(1, 1).value}'),
        '630',
      );
      await tester.pump();
      await _openGroupMenu(tester);
      expect(find.text(_l10n.scoreLockNoteUnsavedRows), findsNWidgets(2));
    });
  });
  group('review fixes', () {
    testWidgets('an unlock retry is not sent when the target was relocked', (
      tester,
    ) async {
      final server = ScoringServer()
        ..lockedScores.add(scoringAssignmentId(1, 1))
        ..lockFollowUpFailsOnce = true;
      await pumpScoringPage(tester, server, round: 1, group: 1);
      await _openRowMenu(tester, 1);
      await tester.tap(_key('menu-lock-score'));
      await tester.pumpAndSettle();
      await _confirm(tester);
      expect(_key('score-lock-retry'), findsOneWidget);

      // Another session locks it again before Try again.
      server.lockedScores.add(scoringAssignmentId(1, 1));
      await tester.tap(_key('score-lock-retry'));
      await tester.pumpAndSettle();

      expect(_real(server), hasLength(1), reason: 'no second unlock sent');
      expect(find.text(_l10n.scoreLockStale), findsOneWidget);
      expect(_key('score-lock-confirm'), findsOneWidget);
    });

    testWidgets('a pending request cannot be dismissed and keeps its warning', (
      tester,
    ) async {
      final hold = Completer<void>();
      final server = ScoringServer()
        ..lockedScores.add(scoringAssignmentId(1, 1))
        ..lockFollowUpFailsOnce = true
        ..holdLock = hold;
      await pumpScoringPage(tester, server, round: 1, group: 1);
      await _openRowMenu(tester, 1);
      await tester.tap(_key('menu-lock-score'));
      await tester.pumpAndSettle();
      await tester.tap(_key('score-lock-confirm'));
      await tester.pump();

      await tester.tapAt(const Offset(5, 5));
      await tester.pump();
      await tester.binding.handlePopRoute();
      await tester.pump();
      expect(_key('score-lock-dialog'), findsOneWidget);

      hold.complete();
      await tester.pumpAndSettle();
      expect(find.text(_l10n.scoreLockFollowUpFailed), findsOneWidget);
      expect(_key('score-lock-retry'), findsOneWidget);
    });

    testWidgets('a changed coverage is refused and the counts are read again', (
      tester,
    ) async {
      final server = ScoringServer();
      await pumpScoringPage(tester, server, round: 1, group: 1);
      await _openGroupMenu(tester);
      await tester.tap(_key('menu-lock-round'));
      await tester.pumpAndSettle();
      server.lockCoverageChangesOnce = true;
      await _confirm(tester);

      expect(find.text(_l10n.scoreLockCoverageChanged), findsOneWidget);
      expect(_key('score-lock-dialog'), findsOneWidget);
      final firstReal = _real(server);
      expect(firstReal.single['expected_coverage'], 'c1');

      await _confirm(tester);
      expect(_real(server).last['expected_coverage'], 'c2');
      expect(_key('score-lock-dialog'), findsNothing);
    });

    testWidgets('a re-flight group is named as the scoring page names it', (
      tester,
    ) async {
      final server = ScoringServer();
      server.seedReFlight(
        1,
        1,
        claimants: {scoringParticipationId(1)},
        status: ReFlightStatus.readyToFly,
      );
      await pumpScoringPage(tester, server, round: 1, group: 3);
      await _openGroupMenu(tester);
      await tester.tap(_key('menu-lock-group'));
      await tester.pumpAndSettle();
      expect(
        find.text(
          _l10n.scoreLockTitleGroup(_l10n.reFlightGroupName('A', 1), 1),
        ),
        findsOneWidget,
      );
      await tester.tap(_key('score-lock-cancel'));
      await tester.pumpAndSettle();

      final flight = server.matrixServer.matrix!.assignments.firstWhere(
        (a) =>
            a.group == 3 &&
            a.contestParticipationId == scoringParticipationId(1),
      );
      await tester.tap(_key('row-menu-${flight.id.value}'));
      await tester.pumpAndSettle();
      await tester.tap(_key('menu-lock-score'));
      await tester.pumpAndSettle();
      expect(
        find.text(_l10n.scoreLockBodyScore(1, _l10n.reFlightGroupName('A', 1))),
        findsOneWidget,
      );
    });
  });
  testWidgets('unlocking a group under a locked round promises no entry', (
    tester,
  ) async {
    final server = ScoringServer(
      matrix: drawnMatrix(
        round2Status: RoundStatus.locked,
        lockedGroups: {(2, 1)},
      ),
    );
    await pumpScoringPage(tester, server, round: 2, group: 1);
    await _openGroupMenu(tester);
    expect(find.text(_l10n.scoreUnlockMenuGroup), findsOneWidget);
    await tester.tap(_key('menu-lock-group'));
    await tester.pumpAndSettle();

    // The copy says what the unlock does, not that entry opens.
    expect(find.text(_l10n.scoreUnlockBodyGroup(2)), findsOneWidget);
    await _confirm(tester);
    // The round lock is still on, so entry stays closed.
    expect(find.text('This round is locked.'), findsWidgets);
    expect(_real(server).single['scope'], 'group');
  });
  testWidgets('unlocking a group of a completed contest promises no entry', (
    tester,
  ) async {
    final server = ScoringServer(
      contest: matrixContest(state: LifecycleState.completed),
      matrix: drawnMatrix(lockedGroups: {(1, 1)}),
    );
    await pumpScoringPage(tester, server, round: 1, group: 1);
    await _openGroupMenu(tester);
    await tester.tap(_key('menu-lock-group'));
    await tester.pumpAndSettle();

    expect(find.text(_l10n.scoreUnlockBodyGroup(2)), findsOneWidget);
    await _confirm(tester);
    expect(_real(server).single['scope'], 'group');
    expect(find.textContaining('This contest is completed'), findsWidgets);
  });
  for (final scope in ['group', 'round']) {
    testWidgets('an unlock preview that finds the $scope open reads the page', (
      tester,
    ) async {
      final server = ScoringServer(
        matrix: scope == 'group'
            ? drawnMatrix(lockedGroups: {(1, 1)})
            : drawnMatrix(round2Status: RoundStatus.locked),
      );
      final round = scope == 'group' ? 1 : 2;
      await pumpScoringPage(tester, server, round: round, group: 1);
      final time = find.byKey(
        ValueKey('score-time-${scoringAssignmentId(round, 1).value}'),
      );
      expect(tester.widget<TextField>(time).enabled, isFalse);

      // Another session unlocks it; this page still shows the old state.
      server.matrixServer.matrix = drawnMatrix();
      server.lockUnchanged = true;
      await tester.tap(_key('score-unlock-$scope'));
      await tester.pumpAndSettle();
      expect(
        tester.widget<FilledButton>(_key('score-lock-confirm')).onPressed,
        isNull,
      );
      await tester.tap(_key('score-lock-cancel'));
      await tester.pumpAndSettle();

      expect(_key('score-unlock-$scope'), findsNothing);
      expect(tester.widget<TextField>(time).enabled, isTrue);
      expect(_real(server), isEmpty);
    });
  }
}
