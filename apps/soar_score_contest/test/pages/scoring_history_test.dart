import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soar_score_contest/l10n/app_localizations_en.dart';
import 'package:soar_score_contest/l10n/app_localization_delegates.dart';
import 'package:soar_score_contest/services/scoring/pilot_history.dart';
import 'package:soar_score_contest/services/sync/refused_change.dart';
import 'package:soar_score_contest/services/sync/app_sync_state.dart';
import 'package:soar_score_contest/services/ui_account/ui_account.dart';
import 'package:soar_score_contest/ui_account_provider.dart';
import 'package:soar_score_contest/widgets/scoring/score_history_dialog.dart';
import 'package:soar_score_core/soar_score_core.dart';

import '../support/scoring_test_support.dart';
import '../support/fake_app_sync.dart';

const _first = {'time_flown': 540, 'launch_height': 200};
final _l10n = AppLocalizationsEn();

Finder _menu(int round, int pilot) =>
    find.byKey(ValueKey('row-menu-${scoringAssignmentId(round, pilot).value}'));

Future<void> _openHistory(WidgetTester tester, int round, int pilot) async {
  await tester.tap(_menu(round, pilot));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(const ValueKey('menu-history')));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('an old discard refusal does not notify when scoring reopens', (
    tester,
  ) async {
    final sync = FakeAppSync()
      ..refused = [
        RefusedChange(
          entityType: discardReceiptEntityType,
          entityId: Id.create(),
          madeAt: DateTime.utc(2026),
        ),
      ];
    await pumpScoringPage(
      tester,
      ScoringServer(),
      round: 1,
      group: 1,
      sync: sync,
    );
    expect(find.text(_l10n.scoreDiscardFailed), findsNothing);
    await tester.pumpWidget(const SizedBox());
    await pumpScoringPage(
      tester,
      ScoringServer(),
      round: 1,
      group: 1,
      sync: sync,
    );
    expect(find.text(_l10n.scoreDiscardFailed), findsNothing);
  });

  testWidgets(
    'a discard refused while the scoring page is open is reported once',
    (tester) async {
      final sync = FakeAppSync();
      final server = ScoringServer()..queueDiscard = true;
      server.seedScore(scoringAssignmentId(1, 1), _first);
      await pumpScoringPage(tester, server, round: 1, group: 1, sync: sync);
      await tester.tap(_menu(1, 1));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('menu-discard-score')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('confirm-discard-score')));
      await tester.pumpAndSettle();
      sync.refused = [
        RefusedChange(
          entityType: discardReceiptEntityType,
          entityId: Id.parse(server.discardRequests.single['id'] as String),
          madeAt: DateTime.utc(2026),
          message: 'The score is locked.',
        ),
      ];
      sync.state = const AppSyncState();
      await tester.pumpAndSettle();
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
      expect(find.text('The score is locked.'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
      await pumpScoringPage(tester, server, round: 1, group: 1, sync: sync);
      expect(find.text('The score is locked.'), findsNothing);
    },
  );
  testWidgets('retry after a refusal uses a fresh discard operation', (
    tester,
  ) async {
    final sync = FakeAppSync();
    final server = ScoringServer()..queueDiscard = true;
    server.seedScore(scoringAssignmentId(1, 1), _first);
    await pumpScoringPage(tester, server, round: 1, group: 1, sync: sync);
    Future<void> discard() async {
      await tester.tap(_menu(1, 1));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('menu-discard-score')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('confirm-discard-score')));
      await tester.pumpAndSettle();
    }

    await discard();
    final firstId = server.discardRequests.single['id'] as String;
    sync.refused = [
      RefusedChange(
        entityType: discardReceiptEntityType,
        entityId: Id.parse(firstId),
        madeAt: DateTime.utc(2026),
        message: 'The score is locked.',
      ),
    ];
    sync.state = const AppSyncState();
    await tester.pumpAndSettle();
    await discard();
    expect(server.discardRequests.last['id'], isNot(firstId));
  });

  testWidgets('a refused recovery discard is reported on the scoring page', (
    tester,
  ) async {
    final sync = FakeAppSync();
    final server = ScoringServer()
      ..queueDiscard = true
      ..discardHasPendingWrite = true;
    server.seedScore(scoringAssignmentId(1, 1), _first);
    await pumpScoringPage(tester, server, round: 1, group: 1, sync: sync);
    await tester.tap(_menu(1, 1));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('menu-discard-score')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('confirm-discard-score')));
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(const ValueKey('confirm-cancel-pending-score')),
    );
    await tester.pumpAndSettle();
    final recoveryId = server.discardRequests.last['id'] as String;
    sync.refused = [
      RefusedChange(
        entityType: discardReceiptEntityType,
        entityId: Id.parse(recoveryId),
        madeAt: DateTime.utc(2026),
        message: 'The score changed.',
      ),
    ];
    sync.state = const AppSyncState();
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    expect(find.text('The score changed.'), findsOneWidget);
  });
  testWidgets(
    'discard history identifies the current director without an account ID',
    (tester) async {
      final director = Id.create();
      final otherDirector = Id.create();
      ScoreHistoryEntry entry(Id actor) => ScoreHistoryEntry(
        attemptId: Id.create(),
        outcome: ScoreHistoryOutcome.discarded,
        components: const {},
        actorId: actor,
        authority: Authority.director,
        discardReason: discardScoreReason,
        discardedBy: actor,
        discardedAt: DateTime.utc(2026, 1, 1),
      );
      await tester.pumpWidget(
        UiAccountInherited(
          account: FixedUiAccount(director.value),
          child: MaterialApp(
            localizationsDelegates: appLocalizationDelegates,
            supportedLocales: const [Locale('en')],
            home: ScoreHistoryDialog(
              title: 'History',
              landings: const [],
              zoneId: 'UTC',
              load: () async => [
                PilotHistory(
                  pilot: 'Pilot',
                  entries: [entry(director), entry(otherDirector)],
                ),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.textContaining('Discarded by You'), findsOneWidget);
      expect(find.textContaining('Discarded by Director'), findsOneWidget);
      expect(
        find.text(_l10n.scoreHistoryReason(_l10n.scoreDiscardAuditReason)),
        findsNWidgets(2),
      );
      expect(find.textContaining(director.value), findsNothing);
      expect(find.textContaining(otherDirector.value), findsNothing);
    },
  );
  testWidgets('a late landing names the discipline penalty in the breakdown', (
    tester,
  ) async {
    await tester.pumpWidget(
      UiAccountInherited(
        account: FixedUiAccount(Id.create().value),
        child: MaterialApp(
          localizationsDelegates: appLocalizationDelegates,
          supportedLocales: const [Locale('en')],
          home: ScoreHistoryDialog(
            title: 'History',
            landings: const [],
            zoneId: 'UTC',
            latePenaltyPoints: 30,
            load: () async => [
              PilotHistory(
                pilot: 'Pilot',
                entries: [
                  ScoreHistoryEntry(
                    attemptId: Id.create(),
                    outcome: ScoreHistoryOutcome.current,
                    components: const {'time_flown': 540, 'late_landing': true},
                    actorId: Id.create(),
                    authority: Authority.director,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      find.text('9:00 · Late landing · Late landing penalty 30'),
      findsOneWidget,
    );
  });
  testWidgets(
    'a late landing the scorer zeroed shows no penalty in the breakdown',
    (tester) async {
      await tester.pumpWidget(
        UiAccountInherited(
          account: FixedUiAccount(Id.create().value),
          child: MaterialApp(
            localizationsDelegates: appLocalizationDelegates,
            supportedLocales: const [Locale('en')],
            home: ScoreHistoryDialog(
              title: 'History',
              landings: const [],
              zoneId: 'UTC',
              latePenaltyPoints: 30,
              load: () async => [
                PilotHistory(
                  pilot: 'Pilot',
                  entries: [
                    ScoreHistoryEntry(
                      attemptId: Id.create(),
                      outcome: ScoreHistoryOutcome.current,
                      components: const {'late_landing': true},
                      actorId: Id.create(),
                      authority: Authority.director,
                    ),
                    ScoreHistoryEntry(
                      attemptId: Id.create(),
                      outcome: ScoreHistoryOutcome.current,
                      components: const {
                        'out_of_bounds': true,
                        'late_landing': true,
                        'time_flown': 599,
                      },
                      actorId: Id.create(),
                      authority: Authority.director,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.textContaining('Late landing penalty'), findsNothing);
    },
  );
  testWidgets(
    'discard asks for confirmation and identifies an official score',
    (tester) async {
      final server = ScoringServer();
      server.seedScore(scoringAssignmentId(1, 1), _first);
      await pumpScoringPage(tester, server, round: 1, group: 1);

      await tester.tap(_menu(1, 1));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('menu-discard-score')));
      await tester.pumpAndSettle();
      expect(find.text(_l10n.scoreDiscardOfficial), findsOneWidget);
      expect(
        find.text(_l10n.scoreDiscardMessage('Ann Lee', 1, 1)),
        findsOneWidget,
      );
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(find.text(_l10n.scoreDiscardTitle), findsNothing);
      expect(find.text('1 of 2 entered · 1 official'), findsOneWidget);
    },
  );

  testWidgets('discard is unavailable at and after retirement', (tester) async {
    final server = ScoringServer();
    server.matrixServer.retirements[1] = 1;
    server.seedScore(scoringAssignmentId(1, 1), _first);
    await pumpScoringPage(tester, server, round: 1, group: 1);
    await tester.tap(_menu(1, 1));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('menu-discard-score')), findsNothing);
  });

  testWidgets('shows every revision with its reason, newest first', (
    tester,
  ) async {
    final server = ScoringServer();
    final slot = scoringAssignmentId(1, 1);
    server.seedScore(slot, _first);
    server.seedCorrection(slot, {
      'time_flown': 500,
      'launch_height': 200,
      'late_landing': true,
    }, 'Timer misread');
    await pumpScoringPage(tester, server, round: 1, group: 1);

    await _openHistory(tester, 1, 1);

    expect(find.text(_l10n.scoreHistoryTitle('Ann Lee')), findsOneWidget);
    expect(find.text(_l10n.scoreHistoryRevision(2)), findsOneWidget);
    expect(find.text(_l10n.scoreHistoryRevision(1)), findsOneWidget);
    expect(find.text(_l10n.scoreHistoryCurrent), findsOneWidget);
    expect(find.text(_l10n.scoreHistoryReplaced), findsOneWidget);
    expect(
      find.text(_l10n.scoreHistoryReason('Timer misread')),
      findsOneWidget,
    );
    expect(find.text(_l10n.scoreHistoryReason('seeded')), findsOneWidget);
    expect(find.text('8:20 · 200 m · Late landing'), findsOneWidget);
    expect(find.text('9:00 · 200 m'), findsOneWidget);
    // Newest first: revision 2 sits above revision 1.
    expect(
      tester.getTopLeft(find.text(_l10n.scoreHistoryRevision(2))).dy,
      lessThan(tester.getTopLeft(find.text(_l10n.scoreHistoryRevision(1))).dy),
    );
    // Times are in the contest zone.
    expect(find.textContaining('America/Denver'), findsOneWidget);
    expect(find.textContaining('Director · Sat Oct 17'), findsWidgets);
  });

  testWidgets('lists a submission that lost to the official score', (
    tester,
  ) async {
    final server = ScoringServer();
    final slot = scoringAssignmentId(1, 1);
    server.seedScore(slot, _first);
    server.seedLostSubmission(slot, {'time_flown': 600, 'launch_height': 120});
    await pumpScoringPage(tester, server, round: 1, group: 1);

    await _openHistory(tester, 1, 1);

    expect(find.text(_l10n.scoreHistoryNotAdopted), findsOneWidget);
    expect(find.text(_l10n.scoreHistorySubmission), findsOneWidget);
    expect(find.text('10:00 · 120 m'), findsOneWidget);
    expect(find.text(_l10n.scoreHistoryAuthorityParticipant), findsOneWidget);
  });

  testWidgets('a submission awaiting the director is pending, not lost', (
    tester,
  ) async {
    final server = ScoringServer();
    server.seedPendingSubmission(scoringAssignmentId(1, 1), {
      'time_flown': 600,
      'launch_height': 120,
    });
    await pumpScoringPage(tester, server, round: 1, group: 1);

    await _openHistory(tester, 1, 1);

    expect(find.text(_l10n.scoreHistoryPending), findsOneWidget);
    expect(find.text(_l10n.scoreHistoryNotAdopted), findsNothing);
  });

  testWidgets('a waiting submission fills the form, not the row text', (
    tester,
  ) async {
    final server = ScoringServer();
    final slot = scoringAssignmentId(1, 1);
    server.seedPendingSubmission(slot, {
      'time_flown': 600,
      'launch_height': 120,
    });
    await pumpScoringPage(tester, server, round: 1, group: 1);

    // The pilot entry is marked by the chip alone; the values show in the
    // form, not as text on the row.
    expect(find.text('Pilot entry'), findsOneWidget);
    expect(find.text('time flown: 600, launch height: 120'), findsNothing);
    final slotValue = slot.value;
    expect(
      tester
          .widget<TextField>(find.byKey(ValueKey('score-time-$slotValue')))
          .controller!
          .text,
      '10:00',
    );
    expect(
      tester
          .widget<TextField>(find.byKey(ValueKey('score-height-$slotValue')))
          .controller!
          .text,
      '120',
    );
  });

  testWidgets('a submission in review fills the form too', (tester) async {
    final server = ScoringServer();
    final slot = scoringAssignmentId(1, 1);
    server.seedPendingSubmission(slot, {
      'time_flown': 600,
      'launch_height': 120,
    }, inReview: true);
    await pumpScoringPage(tester, server, round: 1, group: 1);

    expect(find.text('Pilot entry'), findsOneWidget);
    expect(find.text('time flown: 600, launch height: 120'), findsNothing);
    expect(
      tester
          .widget<TextField>(find.byKey(ValueKey('score-time-${slot.value}')))
          .controller!
          .text,
      '10:00',
    );
    expect(
      tester
          .widget<TextField>(find.byKey(ValueKey('score-height-${slot.value}')))
          .controller!
          .text,
      '120',
    );
  });

  testWidgets('an official score hides the pilot values', (tester) async {
    final server = ScoringServer();
    server.seedPendingSubmission(scoringAssignmentId(1, 1), {
      'time_flown': 600,
      'launch_height': 120,
    });
    server.seedScore(scoringAssignmentId(1, 1), {
      'time_flown': 590,
      'launch_height': 110,
    });
    await pumpScoringPage(tester, server, round: 1, group: 1);

    expect(find.text('Pilot entry'), findsNothing);
    expect(find.text('time flown: 600, launch height: 120'), findsNothing);
  });

  testWidgets('says so when nothing was entered', (tester) async {
    await pumpScoringPage(tester, ScoringServer(), round: 1, group: 1);

    await _openHistory(tester, 1, 1);

    expect(find.byKey(const ValueKey('score-history-empty')), findsOneWidget);
  });

  testWidgets('shows why the history could not be read', (tester) async {
    final server = ScoringServer()..historyStatus = 403;
    await pumpScoringPage(tester, server, round: 1, group: 1);

    await _openHistory(tester, 1, 1);

    expect(find.text('No history for you.'), findsOneWidget);
  });

  testWidgets('Close leaves the dialog', (tester) async {
    await pumpScoringPage(tester, ScoringServer(), round: 1, group: 1);
    await _openHistory(tester, 1, 1);

    await tester.tap(find.byKey(const ValueKey('score-history-close')));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('score-history-dialog')), findsNothing);
  });

  testWidgets('the group history lists each pilot with changes', (
    tester,
  ) async {
    final server = ScoringServer();
    final ann = scoringAssignmentId(1, 1);
    server.seedScore(ann, _first);
    server.seedCorrection(ann, {
      'time_flown': 500,
      'launch_height': 200,
    }, 'Timer misread');
    server.seedScore(scoringAssignmentId(1, 2), {
      'time_flown': 480,
      'launch_height': 150,
    });
    await pumpScoringPage(tester, server, round: 1, group: 1);

    await tester.tap(find.byKey(const ValueKey('group-more')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('menu-group-history')));
    await tester.pumpAndSettle();

    expect(find.text(_l10n.scoreHistoryGroupTitle), findsOneWidget);
    final dialog = find.byKey(const ValueKey('score-history-dialog'));
    expect(
      find.descendant(of: dialog, matching: find.text('Ann Lee')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: dialog, matching: find.text('Bo Ray')),
      findsOneWidget,
    );
    expect(find.text(_l10n.scoreHistoryRevision(2)), findsOneWidget);
    expect(find.text(_l10n.scoreHistoryRevision(1)), findsNWidgets(2));
    expect(
      find.text(_l10n.scoreHistoryReason('Timer misread')),
      findsOneWidget,
    );
  });

  testWidgets('names the submitter and the director who made it official', (
    tester,
  ) async {
    final server = ScoringServer();
    final slot = scoringAssignmentId(1, 1);
    server.seedAdoptedSubmission(slot, _first);
    await pumpScoringPage(tester, server, round: 1, group: 1);

    await _openHistory(tester, 1, 1);

    expect(find.text('Revision 2'), findsOneWidget);
    // The time is the promotion time, so it sits on the official line, not on
    // the submission line.
    expect(
      find.textContaining('Made official by Director · Sat Oct 17'),
      findsOneWidget,
    );
    expect(find.text('Submitted by Participant'), findsOneWidget);
  });
}
