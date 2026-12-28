import 'dart:math' show min;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:soar_score_contest/app_sync_provider.dart';
import 'package:soar_score_contest/l10n/app_localizations_en.dart';
import 'package:soar_score_contest/router.dart' show contestSyncPath;
import 'package:soar_score_contest/services/reports/pilot_cards/pilot_invitations.dart';
import 'package:soar_score_contest/services/scoring/scoring_row.dart';
import 'package:soar_score_core/soar_score_core.dart'
    show ContestScopeKey, Id, ScorePlaceholderState;

import '../support/configuration_fields.dart';
import '../support/interact.dart';
import '../support/launch_app.dart';
import '../support/open_demo_contest.dart';
import '../support/pilot_submission.dart';
import '../support/stub_invitations.dart';
import '../support/sync_fixture.dart';
import '../support/pump_until_gone.dart';
import 'journey.dart';
import 'scoring_steps.dart';

Finder _key(String key) => find.byKey(ValueKey(key));

/// The text of the status summary value [id].
String _status(WidgetTester tester, String id) =>
    tester.widget<Text>(_key('status-$id-value')).data!;

Finder _inTile(int ordinal, String text) => find.descendant(
  of: _key('progress-tile-$ordinal'),
  matching: find.text(text),
);

const _longStep = Duration(minutes: 8);

/// Pilots who get a cumulative penalty in round 2, one removed from the row
/// and one from the group's Save, so both reasons paths run.
const _penalised = {'Owen Quinn': 30, 'Priya Raman': 30};

/// Phase 5: run the contest as a director would: scoring round by round with
/// the workspace, the round status and the state controls checked on the way,
/// a correction, penalties with reasons, a retirement and the controls
/// participants and the lock.
Future<void> runRunPhase(Journey journey, JourneyContext data) async {
  final tester = journey.tester;
  late String firstScoredPilot;

  Future<void> inContest(Future<void> Function() body) async {
    await goToMainPage(tester);
    await openContest(tester, data.contestName);
    await body();
  }

  await journey.step(
    'Workspace of the ready contest: checklist, next step and round status',
    () async {
      await goToMainPage(tester);
      // Outside a contest there is no status panel.
      expect(_key('shell-status-panel'), findsNothing);
      await openContest(tester, data.contestName);
      await pumpUntilFound(tester, _key('next-step-card'));
      await pumpUntilFound(tester, _key('setup-checklist-card'));
      expect(
        tester.widget<Text>(_key('next-step-title')).data,
        isNot(contains('Continue scoring')),
      );
      expect(_key('attention-card'), findsNothing);
      // The activity card is on every workspace, empty or not. The ready
      // contest already drew its matrix and saved its configuration (twice:
      // once in the wizard, once in the setup phase), so the card lists the
      // newest of each, newest first. Only the native app knows which account
      // it acts as, so only it can say "you".
      await pumpUntilFound(tester, _key('activity-card'));
      await pumpUntilFound(
        tester,
        _either('The matrix was drawn', 'You drew the matrix'),
      );
      expect(
        _either(
          'The contest configuration was saved',
          'You saved the contest configuration',
        ),
        findsWidgets,
      );

      // The checklist rows open the pages that fix them.
      await tapVisible(tester, _key('checklist-row-pilots'));
      await pumpUntilFound(tester, _key('participants-count'));
      await tapRail(tester, 'Workspace');
      await pumpUntilFound(tester, _key('checklist-row-matrix'));
      await tapVisible(tester, _key('checklist-row-matrix'));
      await pumpUntilFound(tester, _key('fairness-score'));
      await tapRail(tester, 'Workspace');

      // A contest that is not running yet explains why it cannot complete.
      await pumpUntilFound(tester, _key('status-summary'));
      expect(
        tester.widget<FilledButton>(_key('control-complete')).onPressed,
        isNull,
      );
      expect(
        tester.widget<Text>(_key('control-lifecycle-reason')).data,
        contains('Only a running contest can be completed'),
      );

      // The header names the round to be scored; choosing it opens Scoring.
      final round = _key('shell-round-status');
      await pumpUntilFound(tester, round);
      expect(
        find.descendant(of: round, matching: find.text('Not started')),
        findsOneWidget,
      );
      await tapVisible(tester, round);
      await pumpUntilFound(tester, find.textContaining('Round 1 of'));
    },
  );

  await journey.step(
    'Workspace: once scoring is open the next step offers to send invitations',
    () async {
      // The stand-in goes in before the contest opens: the invitations are
      // read when the workspace is built.
      final original = PilotInvitationSources.current;
      final stub = StubPilotInvitationSource();
      PilotInvitationSources.current = stub;
      try {
        await inContest(() async {
          await pumpUntilFound(tester, _key('control-openScoring'));
          expect(_key('next-step-invitations'), findsNothing);
          await tapVisible(tester, _key('control-openScoring'));

          await pumpUntilFound(tester, _key('next-step-invitations'));
          await tapVisible(tester, _key('next-step-invitations'));
          await pumpUntilFound(tester, _key('cards-send-dialog'));
          await tapVisible(tester, _key('cards-send-confirm'));
          await pumpUntilFound(tester, _key('invitations-result-dialog'));
          await tapVisible(tester, _key('invitations-result-close'));
          await pumpUntilGone(tester, _key('next-step-invitations'));
          expect(stub.issuingSends, 1);

          // Closed again for the steps that follow.
          await tapVisible(tester, _key('control-closeScoring'));
          await pumpUntilFound(tester, _key('control-openScoring'));
        });
      } finally {
        PilotInvitationSources.current = original;
      }
    },
  );

  await journey.step(
    'Round 1: the first saved score moves the workspace on',
    () => inContest(() async {
      await pumpUntilFound(tester, _key('next-step-card'));
      final secondary = _key('next-step-secondary');
      await tapVisible(
        tester,
        secondary.evaluate().isNotEmpty ? secondary : _key('next-step-primary'),
      );
      await pumpUntilFound(tester, find.textContaining('Round 1 of'));
      await pumpUntilFound(tester, _key('scoring-context-strip'));

      final scored = await scoreOpenRows(tester, data, only: 1);
      expect(scored, hasLength(1));
      firstScoredPilot = scored.single;
      await pumpUntilFound(tester, find.textContaining('1 official'));
      await pumpUntilFound(tester, find.text('Lock…'));

      final scoredRow = (await rowOf(tester, scored.single))!;
      await tapVisible(tester, _key('row-menu-${scoredRow.id.value}'));
      await tapVisible(tester, _key('menu-discard-score'));
      await pumpUntilFound(
        tester,
        find.text('This score has been marked official.'),
      );
      await tapVisible(tester, find.text('Cancel'));
      expect(find.textContaining('1 official'), findsWidgets);

      await tapVisible(tester, _key('row-menu-${scoredRow.id.value}'));
      await tapVisible(tester, _key('menu-discard-score'));
      await tapVisible(tester, _key('confirm-discard-score'));
      await pumpUntilFound(
        tester,
        find.text('Score discarded for ${scored.single}.'),
      );
      final cleared = (await rowOf(tester, scored.single))!;
      expect(cleared.isEntered, isFalse);
      await openRowHistory(tester, cleared);
      await pumpUntilFound(
        tester,
        find.textContaining('Discarded by the contest director.'),
      );
      await closeHistory(tester);
      await saveFlightOf(tester, data, cleared);

      if (kIsWeb) {
        final saved = (await rowOf(tester, scored.single))!;
        await createUnfinishedScoreWrite(saved.id.value);
        await tapVisible(tester, _key('row-menu-${saved.id.value}'));
        await tapVisible(tester, _key('menu-discard-score'));
        await tapVisible(tester, _key('confirm-discard-score'));
        await pumpUntilFound(tester, find.text('Unfinished score entry'));
        await tapVisible(tester, find.text('Decide later'));
        expect((await rowOf(tester, scored.single))!.isEntered, isTrue);
        await tapVisible(tester, _key('row-menu-${saved.id.value}'));
        await tapVisible(tester, _key('menu-discard-score'));
        await tapVisible(tester, _key('confirm-discard-score'));
        await pumpUntilFound(tester, _key('confirm-cancel-pending-score'));
        await tapVisible(tester, _key('confirm-cancel-pending-score'));
        await pumpUntilFound(
          tester,
          find.text('Score discarded for ${scored.single}.'),
        );
        final recovered = (await rowOf(tester, scored.single))!;
        expect(recovered.isEntered, isFalse);
        await saveFlightOf(tester, data, recovered);
      }

      // Back on the workspace the contest is running: no checklist, the next
      // step continues scoring, and the header names where scoring stands.
      await tapRail(tester, 'Workspace');
      await pumpUntilFound(tester, _key('next-step-card'));
      await pumpUntilFound(tester, find.textContaining('Continue scoring'));
      expect(_key('setup-checklist-card'), findsNothing);
      expect(find.text('Running'), findsWidgets);
      final round = _key('shell-round-status');
      await pumpUntilFound(
        tester,
        find.descendant(of: round, matching: find.textContaining(', group A')),
      );
      expect(
        find.descendant(of: round, matching: find.textContaining('1 of ')),
        findsOneWidget,
      );
      await tapVisible(tester, round);
      await pumpUntilFound(tester, find.textContaining('Round 1 of'));
    }),
  );

  await journey.step(
    'Sync: review a discard conflict and see a refused discard',
    () => inContest(() async {
      final pilot = firstScoredPilot;
      await openGroupOf(tester, data, 1, pilot);
      final row = (await rowOf(tester, pilot))!;
      final contestId = row.assignment.contestId.value;
      final fixture = await createDiscardSyncFixture(
        contestId: contestId,
        assignmentId: row.id.value,
        scoreRevision: row.baseRevision,
      );
      try {
        GoRouter.of(tester.element(_key('scoring-context-strip')))
            .go(contestSyncPath(contestId));
        await pumpUntilFound(tester, _key('conflicts-card'));
        await pumpUntilFound(tester, find.text('E2E unfinished score entry'));
        await tapVisible(tester, _key('conflict-review-${fixture.conflictId}'));
        await pumpUntilFound(tester, find.text('Unfinished score entry'));
        await tapVisible(tester, find.text('Decide later'));
        await tester.drag(find.byType(ListView).last, const Offset(0, -500));
        await tester.pump(const Duration(milliseconds: 300));
        await pumpUntilFound(tester, _key('refused-changes-card'));
        expect(find.text('E2E score discard refusal'), findsOneWidget);
      } finally {
        await removeDiscardSyncFixture(fixture.conflictId, fixture.mutationId);
        final card = _key('conflicts-card');
        if (card.evaluate().isNotEmpty) {
          await appSyncOf(tester.element(card))
              .refresh(ContestScopeKey(Id.parse(contestId)));
        }
      }
    }),
    nativeOnly: true,
  );

  await journey.step(
    'Round 1: every group is scored, found through the group picker',
    () => inContest(() async {
      await openRoundGroup(tester, 1, 1);
      await scoreOpenRows(tester, data);
      expectGroupScored(tester);

      // The picker lists every group of the round and nothing more.
      await tapVisible(tester, _key('group-picker'));
      await pumpUntilFound(tester, _key('picker-item-2'));
      expect(_key('picker-item-1'), findsOneWidget);
      expect(_key('picker-item-${data.groupsPerRound + 1}'), findsNothing);
      await tapVisible(tester, _key('picker-item-2'));
      await pumpUntilFound(tester, find.textContaining('Group B of'));

      await scoreOpenRows(tester, data);
      expectGroupScored(tester);
      await pumpUntilFound(tester, find.text('Round scored'));
    }),
    timeout: _longStep,
  );

  await journey.step(
    'Round 1: a correction is a new revision in the history',
    () => inContest(() async {
      await openRoundGroup(tester, 1, 1);
      final row = anyRow(tester);
      final id = row.id.value;
      final corrected = flightOf(data, row.pilot.name, bonusSeconds: 5);
      final time = fieldWithKey('score-time-$id');
      // A saved row shows its values until it is opened again.
      await tapVisible(tester, _key('score-row-$id'));
      await pumpUntilFound(tester, time);
      await tapVisible(tester, time);
      await enterIn(tester, time, corrected.time);
      await pumpUntilFound(tester, find.text('1 unsaved row'));
      await tapVisible(tester, _key('score-save-$id'));
      await pumpUntilGone(tester, find.text('1 unsaved row'));

      // The history lists both revisions and the reason of the correction.
      await openRowHistory(tester, row);
      await pumpUntilFound(tester, find.text('Revision 2'));
      // Discarded assignments retain their own revision 1 in the history.
      final revisionOnes = row.pilot.name == firstScoredPilot
          ? (kIsWeb ? 3 : 2)
          : 1;
      expect(find.text('Revision 1'), findsNWidgets(revisionOnes));
      expect(find.text('Current'), findsOneWidget);
      expect(find.text('Replaced'), findsOneWidget);
      expect(
        find.text('Reason: Corrected on the scoring page'),
        findsOneWidget,
      );
      await closeHistory(tester);

      // The group history shows the same pilot.
      await tapVisible(tester, _key('group-more'));
      await pumpUntilFound(tester, _key('menu-group-history'));
      await tapVisible(tester, _key('menu-group-history'));
      await pumpUntilFound(tester, find.text('Group history'));
      expect(find.text('Revision 2'), findsOneWidget);
      await closeHistory(tester);

      // The correction, not the routine first entries before it, is on the
      // Recent activity card of the workspace.
      await tapRail(tester, 'Workspace');
      await pumpUntilFound(
        tester,
        _either('A score was corrected for pilot', 'You corrected a score'),
      );
      expect(
        _either('A score was corrected', 'You corrected a score'),
        findsOneWidget,
      );
      expect(find.textContaining('in round 1'), findsOneWidget);

      // View all opens the full activity page, which lists the correction too
      // and narrows to one kind of event.
      await tapVisible(tester, _key('activity-view-all'));
      await pumpUntilFound(tester, _key('activity-list'));
      expect(find.textContaining('in round 1'), findsOneWidget);
      await tapVisible(tester, _key('activity-filter-matrix'));
      await pumpUntilFound(tester, find.textContaining('matrix'));
      expect(find.textContaining('in round 1'), findsNothing);
      await tapVisible(tester, _key('activity-filter-scores'));
      await pumpUntilFound(tester, find.textContaining('in round 1'));
      await tapRail(tester, 'Workspace');
      await pumpUntilFound(tester, _key('activity-card'));
    }),
  );

  await journey.step(
    'Round 1: a score, a group and a round are locked and unlocked, each after asking',
    () => inContest(() async {
      await openRoundGroup(tester, 1, 1);
      final id = anyRow(tester).id.value;
      final lockedScores = find.text('1 score locked');
      Future<void> confirm() async {
        await pumpUntilFound(tester, _key('score-lock-dialog'));
        await tapVisible(tester, _key('score-lock-confirm'));
        await pumpUntilGone(tester, _key('score-lock-dialog'));
      }

      // A score: cancel changes nothing; lock with a note; unlock.
      await tapVisible(tester, _key('row-menu-$id'));
      await tapVisible(tester, _key('menu-lock-score'));
      await pumpUntilFound(tester, _key('score-lock-note'));
      await tapVisible(tester, _key('score-lock-cancel'));
      await pumpUntilGone(tester, _key('score-lock-dialog'));
      expect(lockedScores, findsNothing);

      await tapVisible(tester, _key('row-menu-$id'));
      await tapVisible(tester, _key('menu-lock-score'));
      await pumpUntilFound(tester, _key('score-lock-note'));
      await enterIn(tester, fieldWithKey('score-lock-note'), 'Protest filed');
      await confirm();
      await pumpUntilFound(tester, lockedScores);
      await tapVisible(tester, _key('row-menu-$id'));
      await pumpUntilFound(tester, find.text('Unlock score'));
      await tapVisible(tester, _key('menu-lock-score'));
      await pumpUntilFound(tester, _key('score-lock-note'));
      await confirm();
      await pumpUntilGone(tester, lockedScores);

      // A group: entry closes with the reason, and Unlock group opens it.
      await tapVisible(tester, _key('group-more'));
      await tapVisible(tester, _key('menu-lock-group'));
      await pumpUntilFound(tester, _key('score-lock-note'));
      await confirm();
      await pumpUntilFound(tester, find.text('This group is locked.'));
      await tapVisible(tester, _key('score-unlock-group'));
      await pumpUntilFound(tester, _key('score-lock-note'));
      await confirm();
      await pumpUntilGone(tester, find.text('This group is locked.'));

      // A round, the same way.
      await tapVisible(tester, _key('group-more'));
      await tapVisible(tester, _key('menu-lock-round'));
      await pumpUntilFound(tester, _key('score-lock-note'));
      await confirm();
      await pumpUntilFound(tester, find.text('This round is locked.'));
      await tapVisible(tester, _key('score-unlock-round'));
      await pumpUntilFound(tester, _key('score-lock-note'));
      await confirm();
      await pumpUntilGone(tester, find.text('This round is locked.'));
    }),
  );

  await journey.step(
    'Round 2: the first group is scored, two pilots with a penalty',
    () => inContest(() async {
      await openRoundGroup(tester, 2, 1);
      // Tess retires from round 3 later and, on the web run, has a pilot's
      // waiting entry in round 2 (see the step that scores the rest), so she
      // is left for it.
      await scoreOpenRows(
        tester,
        data,
        penalties: _penalised,
        skip: {'Tess Valdez'},
      );
      expectGroupScored(
        tester,
        open: await rowOf(tester, 'Tess Valdez') == null ? 0 : 1,
      );
    }),
    timeout: _longStep,
  );

  // Nothing is stored: the whole-group re-fly below creates and cancels one.
  await journey.step(
    'Round 2: a pilot is selected for a re-flight and the move is left',
    () => inContest(() async {
      await openRoundGroup(tester, 2, 1);
      await tapVisible(
        tester,
        find.byWidgetPredicate((widget) {
          final key = widget.key;
          return key is ValueKey<String> && key.value.startsWith('row-menu-');
        }).first,
      );
      await pumpUntilFound(tester, _key('menu-select-reflight'));
      await tapVisible(tester, _key('menu-select-reflight'));
      await pumpUntilFound(tester, _key('refly-existing-yes'));
      await tapVisible(tester, _key('refly-existing-yes'));
      await pumpUntilFound(tester, _key('refly-move-group'));
      expect(find.text(AppLocalizationsEn().reFlyMoveHelp), findsOneWidget);
      await tapVisible(tester, _key('refly-move-cancel'));
      await pumpUntilGone(tester, _key('refly-move-dialog'));
    }),
    timeout: _longStep,
  );

  await journey.step(
    'Round 2: a drawn re-flight is put together and left without creating it',
    () => inContest(() async {
      await openRoundGroup(tester, 2, 1);
      await tapVisible(
        tester,
        find.byWidgetPredicate((widget) {
          final key = widget.key;
          return key is ValueKey<String> && key.value.startsWith('row-menu-');
        }).first,
      );
      await pumpUntilFound(tester, _key('menu-select-reflight'));
      await tapVisible(tester, _key('menu-select-reflight'));
      await pumpUntilFound(tester, _key('refly-existing-no'));
      await tapVisible(tester, _key('refly-existing-no'));
      await pumpUntilFound(tester, _key('draw-random'));
      final words = AppLocalizationsEn();
      // The pilot of the row is listed, and a move was possible.
      expect(find.textContaining(words.reFlyDrawHowRow), findsOneWidget);
      expect(_key('draw-deviation'), findsOneWidget);
      await tapVisible(tester, _key('draw-random'));
      await pumpUntilFound(tester, find.text(words.reFlyDrawNoteChoose));
      await tapVisible(
        tester,
        find.byWidgetPredicate((widget) {
          final key = widget.key;
          return key is ValueKey<String> &&
              key.value.startsWith('draw-choice-') &&
              key.value.endsWith('-accepts');
        }).last,
      );
      await pumpUntilGone(tester, find.text(words.reFlyDrawNoteChoose));
      await tapVisible(tester, _key('wizard-back'));
      await pumpUntilFound(tester, find.text(words.reFlyLeaveTitle));
      await tapVisible(tester, find.text(words.reFlyLeave));
      await pumpUntilGone(tester, _key('draw-random'));
    }),
    timeout: _longStep,
  );

  await journey.step(
    'Workspace mid-run: progress tiles, attention and the links to Scoring',
    () => inContest(() async {
      await pumpUntilFound(tester, _key('progress-card'));
      await pumpUntilFound(tester, _key('progress-where'));
      for (var round = 1; round <= data.rounds; round++) {
        expect(_key('progress-tile-$round'), findsOneWidget);
      }
      final pilots = data.pilotNames.length;
      expect(_inTile(1, 'Scored'), findsOneWidget);
      expect(_inTile(1, '$pilots/$pilots'), findsOneWidget);
      expect(_inTile(2, 'In progress'), findsOneWidget);
      expect(_inTile(3, 'Not flown'), findsOneWidget);

      // A running contest shows what needs attention and no checklist.
      expect(_key('attention-card'), findsOneWidget);
      // No pilot has asked for a review yet: no row, and the list still read.
      // The row with a request needs a participant who can ask (#1174, #1175).
      expect(_key('attention-link-reviewRequests'), findsNothing);
      expect(_key('setup-checklist-card'), findsNothing);
      expect(_key('activity-card'), findsOneWidget);

      // The next step and a progress tile open Scoring at their round.
      await tapVisible(tester, _key('next-step-primary'));
      await pumpUntilFound(tester, find.textContaining('Round 2 of'));
      await tapRail(tester, 'Workspace');
      await pumpUntilFound(tester, _key('progress-tile-1'));
      await tapVisible(tester, _key('progress-tile-1'));
      await pumpUntilFound(tester, find.textContaining('Round 1 of'));
    }),
  );

  await journey.step(
    'Contest state controls: scoring access, the lock and a cancelled Complete',
    () => inContest(() async {
      await pumpUntilFound(tester, _key('status-summary'));

      // The status summary labels each state on its own.
      expect(_status(tester, 'lifecycle'), 'Running');
      expect(_key('status-deletion'), findsNothing);
      for (final id in [
        'scoring',
        'administration',
        'publication',
        'results',
        'archive',
      ]) {
        expect(_key('status-$id-value'), findsOneWidget);
      }

      // Participant scoring: whichever way it is now, the other control flips
      // it.
      final opening = _key('control-openScoring').evaluate().isNotEmpty;
      final wasOpen = _status(tester, 'scoring');
      await tapVisible(
        tester,
        _key(opening ? 'control-openScoring' : 'control-closeScoring'),
      );
      await pumpUntilFound(
        tester,
        _key(opening ? 'control-closeScoring' : 'control-openScoring'),
      );
      expect(_status(tester, 'scoring'), isNot(wasOpen));

      // Locking asks first, and cancel changes nothing.
      expect(_status(tester, 'administration'), 'Unlocked');
      await tapVisible(tester, _key('control-lock'));
      await pumpUntilFound(tester, _key('lock-dialog'));
      expect(find.text('• Contest configuration'), findsOneWidget);
      await tester.tap(_key('lock-dialog-cancel'));
      await tester.pump(const Duration(milliseconds: 500));
      expect(_status(tester, 'administration'), 'Unlocked');

      await tapVisible(tester, _key('control-lock'));
      await pumpUntilFound(tester, _key('lock-dialog'));
      await tester.tap(_key('lock-dialog-confirm'));
      await pumpUntilFound(tester, _key('control-unlock'));
      expect(_status(tester, 'administration'), 'Locked');
      // The next-step card names who locked and when, from the audit trail.
      final blocked = find.textContaining(
        'administration locked',
        findRichText: true,
      );
      await pumpUntilFound(tester, blocked);
      final reason = tester
          .widgetList<RichText>(blocked)
          .map((w) => w.text.toPlainText())
          .join(' | ');
      // The wording depends on whether the app knows its own account ("by
      // you") or only names the time.
      expect(
        RegExp(r'administration locked (by you )?at').hasMatch(reason),
        isTrue,
        reason: reason,
      );
      await tapVisible(tester, _key('control-unlock'));
      await pumpUntilFound(tester, _key('control-lock'));
      expect(_status(tester, 'administration'), 'Unlocked');

      // Completing now lists what is still open: unscored flights and a round
      // not flown. Cancelling leaves the contest running.
      await tapVisible(tester, _key('control-complete'));
      await pumpUntilFound(tester, _key('complete-dialog'));
      await pumpUntilFound(tester, _key('complete-dialog-missing'));
      expect(_key('complete-dialog-unflown'), findsOneWidget);
      await tapVisible(tester, _key('complete-dialog-cancel'));
      await pumpUntilGone(tester, _key('complete-dialog'));
      expect(_status(tester, 'lifecycle'), 'Running');
    }),
  );

  await journey.step(
    'Overall results card: hide, show and undo, with the status in step',
    () => inContest(() async {
      await pumpUntilFound(tester, _key('workspace-control-results'));
      expect(find.textContaining('goes here'), findsNothing);
      expect(_status(tester, 'results'), 'Off');
      expect(
        tester
            .widget<Text>(_key('control-results-current'))
            .textSpan!
            .toPlainText(),
        'Now: Visible',
      );

      // Hiding takes effect at once; the card names the round and the end of
      // the 24 hours, and the status summary follows.
      await tapVisible(tester, _key('control-hideResults'));
      await pumpUntilFound(tester, _key('control-showResults'));
      expect(_status(tester, 'results'), startsWith('Hidden through round'));
      expect(
        tester
            .widget<Text>(_key('control-results-current'))
            .textSpan!
            .toPlainText(),
        contains('ends at'),
      );
      expect(
        find.textContaining('24 hours after it was turned on'),
        findsOneWidget,
      );

      // Undo in the snackbar puts it back.
      await tapVisible(tester, find.text('Undo'));
      await pumpUntilFound(tester, _key('control-hideResults'));
      expect(_status(tester, 'results'), 'Off');

      // Hide again and show with the card's own button.
      await tapVisible(tester, _key('control-hideResults'));
      await pumpUntilFound(tester, _key('control-showResults'));
      await tapVisible(tester, _key('control-showResults'));
      await pumpUntilFound(tester, _key('control-hideResults'));
      expect(_status(tester, 'results'), 'Off');
    }),
  );

  // Tess retires from round 3 later. On the web run her round 2 entry is a
  // pilot's waiting entry, which the director decides after the retirement
  // (the native run has no pilot submissions and scores her like the rest).
  var tessWaiting = false;
  await journey.step(
    'Round 2: the rest of the round is scored',
    () => inContest(() async {
      if (kIsWeb) {
        await submitAsPilot(
          contestName: data.contestName,
          candidates: const ['Tess Valdez'],
          round: 2,
          timeFlown: 460,
        );
        tessWaiting = true;
      }
      await scoreRound(
        tester,
        data,
        2,
        penalties: _penalised,
        waiting: tessWaiting ? const {'Tess Valdez'} : const {},
      );
    }),
    timeout: _longStep,
  );

  await journey.step(
    'Round 2: removing a penalty needs a reason, from the row and from Save',
    () => inContest(() async {
      const rowReason = 'Timer slip misread on the timekeeper board';
      const groupReason = 'GliderScore import: the slip was a timer misread';

      // From the row's own Save.
      await openGroupOf(tester, data, 2, 'Owen Quinn');
      final owen = (await rowOf(tester, 'Owen Quinn'))!;
      await openRowHistory(tester, owen);
      await pumpUntilFound(
        tester,
        find.textContaining('Cumulative penalty 30'),
      );
      await closeHistory(tester);
      await tapVisible(tester, _key('score-row-${owen.id.value}'));
      await pumpUntilFound(tester, _key('cumulative-penalty'));
      await enterIn(tester, _key('cumulative-penalty'), '0');
      await pumpUntilFound(
        tester,
        find.text('Removed. Removing is recorded as an official correction.'),
      );
      await tapVisible(tester, _key('score-save-${owen.id.value}'));
      await pumpUntilFound(tester, _key('penalty-removal-dialog'));
      await enterIn(tester, _key('penalty-removal-reason'), rowReason);
      await tapVisible(tester, _key('penalty-removal-confirm'));
      await pumpUntilFound(tester, _key('scoring-context-strip'));
      await openRowHistory(tester, owen);
      await pumpUntilFound(
        tester,
        find.textContaining('Cumulative penalty removed'),
      );
      await pumpUntilFound(tester, find.text('Reason: $rowReason'));
      await closeHistory(tester);

      // From the group's Save, which asks once for the pending removals.
      await openGroupOf(tester, data, 2, 'Priya Raman');
      final priya = (await rowOf(tester, 'Priya Raman'))!;
      await tapVisible(tester, _key('score-row-${priya.id.value}'));
      await pumpUntilFound(tester, _key('cumulative-penalty'));
      await enterIn(tester, _key('cumulative-penalty'), '0');
      await pumpUntilFound(
        tester,
        find.text('Removed. Removing is recorded as an official correction.'),
      );
      await tapVisible(tester, _key('score-save-all'));
      await pumpUntilFound(tester, _key('penalty-removal-dialog'));
      // One pending removal asks about that pilot, not a count.
      expect(
        find.descendant(
          of: _key('penalty-removal-dialog'),
          matching: find.byWidgetPredicate(
            (w) =>
                w is Text &&
                (w.data?.startsWith('Remove ') ?? false) &&
                (w.data?.endsWith("'s penalty?") ?? false),
          ),
        ),
        findsOneWidget,
      );
      await enterIn(tester, _key('penalty-removal-reason'), groupReason);
      await tapVisible(tester, _key('penalty-removal-confirm'));
      await pumpUntilFound(tester, _key('scoring-context-strip'));
      await openRowHistory(tester, priya);
      await pumpUntilFound(
        tester,
        find.textContaining('Cumulative penalty removed'),
      );
      await pumpUntilFound(tester, find.text('Reason: $groupReason'));
      await closeHistory(tester);
    }),
    timeout: _longStep,
  );

  await journey.step(
    'Round 3: several rows are saved together with the group Save',
    () => inContest(() async {
      await openRoundGroup(tester, 3, 1);
      // Tess retires in the next step, so she stays unscored here.
      final scored = await scoreOpenRowsTogether(
        tester,
        data,
        2,
        skip: {'Tess Valdez'},
      );
      expect(scored, hasLength(2));
      await pumpUntilFound(tester, find.text('Saved 2 rows.'));
      // The saving indicator is gone once the rows are saved.
      expect(find.byKey(const ValueKey('score-saving-progress')), findsNothing);
    }),
    timeout: _longStep,
  );

  // A pilot's submission arrives through the hosted server's invitations,
  // which only the web run's E2E server has; the Windows build's embedded
  // server gets one by sync, which this signed-out journey cannot show.
  await journey.step(
    'Round 3: a pilot\'s own entry shows as Pilot entry until the director types over it',
    () => inContest(() async {
      // Tess retires in the next step, and the draw decides who the group
      // Save above took, so the first pilot without a score submits. The
      // pilots of group 1, where that Save was, go first: the later steps
      // need a group with three open rows, so the other group is left alone.
      final pilot = await submitAsPilot(
        contestName: data.contestName,
        candidates: await pilotsStartingIn(
          tester,
          data,
          3,
          1,
          skip: {'Tess Valdez'},
        ),
        round: 3,
        timeFlown: 480,
      );
      await openGroupOf(tester, data, 3, pilot);
      final row = (await rowOf(tester, pilot))!;
      final chip = find.descendant(
        of: _key('score-row-${row.id.value}'),
        matching: find.text('Pilot entry'),
      );
      await pumpUntilFound(tester, chip);
      expect(row.hasPendingSubmission, isTrue);
      expect(find.text('Pilot entry'), findsOneWidget);

      // The director checks the values and saves their own: the director is
      // then the source, so the chip goes.
      await tapVisible(tester, _key('score-row-${row.id.value}'));
      final time = fieldWithKey('score-time-${row.id.value}');
      await pumpUntilFound(tester, time);
      expect(tester.widget<TextField>(time).controller!.text, isNotEmpty);
      await saveFlightOf(tester, data, row);
      // The list builds only the rows near the screen and saving moves on
      // to the next pilot, so the saved row may be gone from the tree: bring
      // it back and check that row itself.
      await pumpUntilGone(tester, chip);
      final saved = await rowOf(tester, pilot);
      expect(saved, isNotNull, reason: 'the saved row is built again');
      expect(saved!.hasPendingSubmission, isFalse);
      expect(saved.status, RowStatus.official);
      expect(_key('score-row-${row.id.value}'), findsOneWidget);
      expect(chip, findsNothing);
    }),
    webOnly: true,
  );

  // Same web-only hook: the pilot's own entry, accepted without retyping it.
  await journey.step(
    'Round 3: Mark official accepts a pilot\'s entry as it is',
    () => inContest(() async {
      final pilot = await submitAsPilot(
        contestName: data.contestName,
        candidates: await pilotsStartingIn(
          tester,
          data,
          3,
          1,
          skip: {'Tess Valdez'},
        ),
        round: 3,
        timeFlown: 470,
      );
      await openGroupOf(tester, data, 3, pilot);
      final row = (await rowOf(tester, pilot))!;
      final mark = _key('score-mark-official-${row.id.value}');
      await pumpUntilFound(tester, mark);
      expect(row.hasPendingSubmission, isTrue);

      // Typing over the pilot's values turns it off and says what to do;
      // reverting brings it back.
      await tapVisible(tester, _key('score-row-${row.id.value}'));
      final height = fieldWithKey('score-height-${row.id.value}');
      await pumpUntilFound(tester, height);
      final submitted = tester.widget<TextField>(height).controller!.text;
      expect(submitted, isNotEmpty, reason: "the pilot's height is shown");
      await enterIn(tester, height, '99');
      // The reason it is off is the button's tooltip, not a line of text.
      await pumpUntilFound(
        tester,
        find.byTooltip('Save or revert your edits first.'),
      );
      expect(tester.widget<TextButton>(mark).onPressed, isNull);
      await tapVisible(tester, _key('score-revert-${row.id.value}'));
      await pumpUntilGone(
        tester,
        find.byTooltip('Save or revert your edits first.'),
      );
      // Revert goes back to what the row held before the edit: the pilot's
      // values, not an empty form.
      expect(tester.widget<TextField>(height).controller!.text, submitted);

      await tapVisible(tester, mark);
      await pumpUntilGone(tester, mark);
      final saved = await rowOf(tester, pilot);
      expect(saved, isNotNull);
      expect(saved!.hasPendingSubmission, isFalse);
      expect(saved.status, RowStatus.official);
      // Where the score came from is still true once it is official, so the
      // Pilot entry indicator stays on the row.
      expect(saved.isPilotEntry, isTrue);
      expect(
        _key('score-indicator-pilot-entry-${row.id.value}'),
        findsOneWidget,
      );
    }),
    webOnly: true,
  );

  // The helpers the UI PRs for counts, the row action, the group action and
  // automatic officialization use: several pending submissions and a review.
  // The journey's contest is not seeded: the E2E server's hooks store what a
  // pilot's invitation page would, through the real service, at this point of
  // the same contest. Web run only, like the step above. The contest has three
  // rounds, so this runs in round 3 before the rest of it is scored. The
  // pilots are in one group and wait in [waiting] (the last one is under
  // review) for the steps that follow, which decide them; the step after those
  // adopts what is still pending so the round can be completed.
  var waiting = <String>[];
  await journey.step(
    'Round 3: several pilot entries and a review wait for the director',
    () => inContest(() async {
      // All of them fly in one group, so the page never asks about unsaved
      // rows of another one. Tess retires in the next step, so she stays out.
      // The draw decides who flies where, so the group with the most open
      // rows is used (the next steps need three).
      var group = 0;
      var inGroup = <String>[];
      final seen = <String>[];
      for (var g = 1; g <= data.groupsPerRound; g++) {
        await openRoundGroup(tester, 3, g);
        final open = await openRowNames(tester, skip: {'Tess Valdez'});
        seen.add('group $g: built ${builtRowNames(tester)}, open $open');
        if (open.length > inGroup.length) {
          inGroup = open;
          group = g;
        }
      }
      await openRoundGroup(tester, 3, group);
      // Mark official, Mark all and the review need a plain, a second plain
      // and a reviewed entry in one group.
      expect(
        inGroup.length,
        greaterThanOrEqualTo(3),
        reason: 'rows to fill; ${seen.join(' | ')}',
      );
      final pilots = waiting = await submitAsPilots(
        contestName: data.contestName,
        candidates: inGroup,
        round: 3,
        count: min(3, inGroup.length),
        timeFlown: 470,
      );
      await requestReviewAsPilot(
        contestName: data.contestName,
        pilot: pilots.last,
        round: 3,
        timeFlown: 495,
      );
      // A snackbar left by an earlier step can still cover the status bar's
      // Refresh on the web run.
      await pumpUntilGone(tester, find.byType(SnackBar));
      // The status bar's Refresh loads the page again, as the poll does when
      // pilots' scores arrive: an untouched form follows the reload.
      await tapVisible(tester, find.text('Refresh'));
      await tester.pump(const Duration(seconds: 2));
      await openRoundGroup(tester, 3, group);
      for (final name in pilots) {
        final row = (await rowOf(tester, name))!;
        expect(row.hasPendingSubmission, isTrue, reason: name);
        expect(row.status, RowStatus.submitted, reason: name);
        expect(row.slot!.officialScore, isNull, reason: name);
        expect(
          row.slot!.placeholder.state,
          name == pilots.last
              ? ScorePlaceholderState.inReview
              : ScorePlaceholderState.submitted,
          reason: name,
        );
      }
      // #929: the strip counts the waiting entries as entered, apart from the
      // official scores the group already has.
      final (entered, total, official) = groupStripCounts(tester);
      expect(entered - official, pilots.length, reason: 'waiting entries');
      expect(entered, lessThanOrEqualTo(total));
      // A group opens with its pending rows filled in for the director, so
      // leaving it asks about the unsaved rows. Discarding keeps the
      // submissions: they stay pending on the server.
      await tapRail(tester, 'Workspace');
      await tester.pump(const Duration(seconds: 1));
      if (find.text('Unsaved scores').evaluate().isNotEmpty) {
        await tapVisible(tester, find.text('Discard'));
      }
      await pumpUntilFound(tester, _key('activity-card'));
    }),
    webOnly: true,
    timeout: _longStep,
  );

  // #1129: a waiting entry says when it was entered. The E2E hook's guest is
  // not a person the service can name, so the line is the time only; the
  // naming and the conflict card are covered by the widget tests, since this
  // installation profile keeps no conflict records to make one from.
  await journey.step(
    'Round 3: a waiting pilot entry says when it was entered',
    () => inContest(() async {
      final pilot = waiting.first;
      await openGroupOf(tester, data, 3, pilot);
      final row = (await rowOf(tester, pilot))!;
      final line = _key('score-entered-by-${row.id.value}');
      await pumpUntilFound(tester, line);
      expect(tester.widget<Text>(line).data, startsWith('Entered '));
      // No conflict record exists, so no card and no badge.
      expect(_key('submission-conflicts-panel'), findsNothing);
      expect(_key('score-indicator-conflict-${row.id.value}'), findsNothing);
      // The row opens filled in, so leaving asks about it: discard, as above.
      await tapRail(tester, 'Workspace');
      await tester.pump(const Duration(seconds: 1));
      if (find.text('Unsaved scores').evaluate().isNotEmpty) {
        await tapVisible(tester, find.text('Discard'));
      }
      await pumpUntilFound(tester, _key('activity-card'));
    }),
    webOnly: true,
  );

  await journey.step(
    'Round 3: Mark official accepts a waiting pilot entry from its row',
    () => inContest(() async {
      final pilot = waiting.first;
      await openGroupOf(tester, data, 3, pilot);
      final row = (await rowOf(tester, pilot))!;
      final mark = _key('score-mark-official-${row.id.value}');
      await pumpUntilFound(tester, mark);

      // Typing over the pilot's values turns it off and says what to do;
      // reverting brings it back.
      await tapVisible(tester, _key('score-row-${row.id.value}'));
      final height = fieldWithKey('score-height-${row.id.value}');
      await pumpUntilFound(tester, height);
      final submitted = tester.widget<TextField>(height).controller!.text;
      expect(submitted, isNotEmpty, reason: "the pilot's height is shown");
      await enterIn(tester, height, '99');
      // The reason it is off is the button's tooltip, not a line of text.
      await pumpUntilFound(
        tester,
        find.byTooltip('Save or revert your edits first.'),
      );
      expect(tester.widget<TextButton>(mark).onPressed, isNull);
      await tapVisible(tester, _key('score-revert-${row.id.value}'));
      await pumpUntilGone(
        tester,
        find.byTooltip('Save or revert your edits first.'),
      );
      // Revert goes back to what the row held before the edit: the pilot's
      // values, not an empty form.
      expect(tester.widget<TextField>(height).controller!.text, submitted);

      await tapVisible(tester, mark);
      await pumpUntilGone(tester, mark);
      final saved = await rowOf(tester, pilot);
      expect(saved, isNotNull);
      expect(saved!.hasPendingSubmission, isFalse);
      expect(saved.status, RowStatus.official);

      // The history keeps the pilot's submission as the official revision and
      // names who sent it and who made it official.
      await openRowHistory(tester, saved);
      // The history loads after the dialog opens. A pilot's submission takes
      // the slot to revision 1, so promoting it makes official revision 2.
      await pumpUntilFound(
        tester,
        find.text('Revision ${saved.slot!.placeholder.scoreRevision}'),
      );
      expect(find.textContaining('Made official by Director'), findsOneWidget);
      expect(find.text('Submitted by Participant'), findsOneWidget);
      await closeHistory(tester);
      await leaveGroupDiscardingPending(tester);
    }),
    webOnly: true,
  );

  await journey.step(
    'Round 3: Mark all valid rows official leaves the review for the director',
    () => inContest(() async {
      expect(waiting.length, 3, reason: 'a plain, a second plain, a review');
      final plain = waiting[1];
      final reviewed = waiting.last;
      await openGroupOf(tester, data, 3, plain);
      final row = (await rowOf(tester, plain))!;
      await pumpUntilFound(tester, _key('score-mark-official-${row.id.value}'));

      // One tap, no confirmation: the group request goes out.
      await tapVisible(tester, _key('score-mark-all-official'));
      await pumpUntilFound(tester, find.textContaining('Marked '));
      final saved = await rowOf(tester, plain);
      expect(saved!.status, RowStatus.official);

      // A pilot under review is held back from the group action.
      final held = (await rowOf(tester, reviewed))!;
      expect(held.slot!.placeholder.state, ScorePlaceholderState.inReview);
      expect(held.slot!.officialScore, isNull);
      await leaveGroupDiscardingPending(tester);
    }),
    webOnly: true,
  );

  // #1173: the Review chip of the held-back row opens the request; approving
  // it makes the pilot's proposed score official. The E2E server runs with
  // publishing on in this journey, so the hosted-only decision route answers.
  await journey.step(
    'Round 3: the director approves the pilot review from its row',
    () => inContest(() async {
      final reviewed = waiting.last;
      await openGroupOf(tester, data, 3, reviewed);
      final row = (await rowOf(tester, reviewed))!;
      final chip = _key('score-indicator-review-${row.id.value}');
      await pumpUntilFound(tester, chip);
      final id = row.id.value;
      final openRequest = _key('score-indicator-review-open-$id');

      // #1213: the director locks the score; the request stays, and the
      // dialog allows Reject and Close request but not Approve.
      Future<void> toggleLock() async {
        await tapVisible(tester, _key('row-menu-$id'));
        await tapVisible(tester, _key('menu-lock-score'));
        await pumpUntilFound(tester, _key('score-lock-dialog'));
        await tapVisible(tester, _key('score-lock-confirm'));
        await pumpUntilGone(tester, _key('score-lock-dialog'));
      }

      await toggleLock();
      await pumpUntilFound(tester, find.text('1 score locked'));
      expect(find.text(AppLocalizationsEn().scoreReviewChipLocked), findsOne);
      await tapVisible(tester, openRequest);
      await pumpUntilFound(tester, _key('review-dialog'));
      expect(_key('review-locked-note'), findsOneWidget);
      expect(
        tester.widget<FilledButton>(_key('review-approve')).onPressed,
        isNull,
      );
      expect(
        tester.widget<OutlinedButton>(_key('review-reject')).onPressed,
        isNotNull,
      );
      await tapVisible(tester, _key('review-cancel'));
      await pumpUntilGone(tester, _key('review-dialog'));

      // Unlock, approve below, then lock it again.
      await toggleLock();
      await pumpUntilGone(tester, find.text('1 score locked'));

      await tapVisible(tester, openRequest);
      await pumpUntilFound(tester, _key('review-dialog'));
      expect(_key('review-locked-note'), findsNothing);
      // The request names what the pilot asked for (8:15) and its message.
      expect(
        tester.widget<Text>(_key('review-proposed')).data,
        contains('8:15'),
      );
      expect(find.text('My timer read longer.'), findsOneWidget);
      expect(_key('review-stale-note'), findsNothing);

      await tapVisible(tester, _key('review-approve'));
      await pumpUntilGone(tester, _key('review-dialog'));
      await pumpUntilFound(
        tester,
        find.text(AppLocalizationsEn().reviewApproved),
      );

      // The proposed score is official and the held-back chip is gone.
      var saved = (await rowOf(tester, reviewed))!;
      for (var i = 0; i < 30 && saved.status != RowStatus.official; i++) {
        await tester.pump(const Duration(seconds: 1));
        saved = (await rowOf(tester, reviewed))!;
      }
      expect(saved.status, RowStatus.official);
      expect(saved.slot!.officialScore!.components['time_flown'], 495);
      expect(saved.hasOpenReview, isFalse);
      expect(chip, findsNothing);
      await toggleLock();
      await pumpUntilFound(tester, find.text('1 score locked'));
      await toggleLock();
      await pumpUntilGone(tester, find.text('1 score locked'));
      await leaveGroupDiscardingPending(tester);
    }),
    webOnly: true,
  );

  await journey.step(
    'Round 3: what is still pending is adopted so the round can be completed',
    () => inContest(() async {
      // The director's "mark official" for everything left; the page follows
      // the next Refresh.
      await adoptPendingAsDirector(contestName: data.contestName, round: 3);
      // A snackbar left by an earlier step can still cover the status bar's
      // Refresh on the web run.
      await pumpUntilGone(tester, find.byType(SnackBar));
      for (final name in waiting) {
        await openGroupOf(tester, data, 3, name);
        for (var i = 0; i < 30; i++) {
          if ((await rowOf(tester, name))?.status == RowStatus.official) break;
          await tapVisible(tester, find.text('Refresh'));
          await tester.pump(const Duration(seconds: 1));
        }
        final saved = (await rowOf(tester, name))!;
        expect(saved.status, RowStatus.official, reason: name);
        expect(saved.hasPendingSubmission, isFalse, reason: name);
      }
    }),
    webOnly: true,
    timeout: _longStep,
  );

  var automatic = <String>[];

  await journey.step(
    'Round 3: a pilot retires, the rest of the round is scored',
    () => inContest(() async {
      const retiring = 'Tess Valdez';
      await openGroupOf(tester, data, 3, retiring);
      final row = (await rowOf(tester, retiring))!;
      await tapVisible(tester, _key('row-menu-${row.id.value}'));
      await pumpUntilFound(tester, _key('menu-retire'));
      await tapVisible(tester, _key('menu-retire'));
      await pumpUntilFound(tester, _key('retire-dialog'));
      expect(find.textContaining('flights instead of'), findsWidgets);
      await tapVisible(tester, _key('retire-confirm'));
      await pumpUntilFound(tester, find.text('Retired'));
      expect(find.text('Retired from round 3'), findsOneWidget);
      // The retired row's disabled fields carry no entry hint.
      expect(find.text('Required'), findsNothing);

      // The retirement is on the Recent activity card too. On the web run the
      // pilots' waiting entries filled the group's rows, so leaving can ask
      // about them.
      await tapRail(tester, 'Workspace');
      await tester.pump(const Duration(seconds: 1));
      if (find.text('Unsaved scores').evaluate().isNotEmpty) {
        await tapVisible(tester, find.text('Discard'));
      }
      // The Scoring page's snackbar can still be up, and it says the same, so
      // count only the activity entry's own wording.
      final retired = _either('was retired from round 3', 'You retired pilot');
      await pumpUntilFound(tester, retired);
      expect(retired, findsOneWidget);

      // On the web run the pilots enter the rest of the round next, and the
      // contest accepts their entries; the native run scores it here.
      if (!kIsWeb) await scoreRound(tester, data, 3);
    }),
    timeout: _longStep,
  );
  await journey.step(
    'Round 3: the Participants list marks the retired pilot and still offers '
    'their invitation',
    () => inContest(() async {
      const retired = 'Tess Valdez';
      // The hosted server issues invitations; the journey runs without it, so
      // a stand-in with the same behavior takes its place for this step.
      final original = PilotInvitationSources.current;
      final stub = StubPilotInvitationSource()
        ..defaultAddress = 'tess.valdez@e2e.example';
      PilotInvitationSources.current = stub;
      try {
        await tapRail(tester, 'Participants');
        await pumpUntilFound(tester, _key('participants-table'));
        await pumpUntilFound(tester, find.text(retired));
        expect(find.text('Retired from round 3'), findsOneWidget);
        // A retired pilot is still a pilot: Send issues their invitation, and
        // Copy link then copies it.
        await tapVisible(
          tester,
          find.byWidgetPredicate(
            (w) => w is Checkbox && w.semanticLabel == 'Select $retired',
          ),
        );
        await tapVisible(tester, _key('invitations-menu'));
        await pumpUntilFound(tester, _key('invitations-send'));
        expect(
          tester.widget<MenuItemButton>(_key('invitations-send')).onPressed,
          isNotNull,
        );
        await tapVisible(tester, _key('invitations-send'));
        await pumpUntilFound(tester, _key('cards-send-dialog'));
        await tapVisible(tester, _key('cards-send-confirm'));
        await pumpUntilFound(tester, _key('invitations-snackbar'));
        expect(stub.issuingSends, 1);
        // The retirement stays on the row after the send.
        expect(find.text('Retired from round 3'), findsOneWidget);

        await tapVisible(tester, _key('invitations-menu'));
        await pumpUntilFound(tester, _key('invitations-copy'));
        expect(
          tester.widget<MenuItemButton>(_key('invitations-copy')).onPressed,
          isNotNull,
        );
        await tapVisible(tester, _key('invitations-copy'));
        // A headless browser may refuse clipboard access; the app then says
        // so instead of failing silently.
        await pumpUntilFound(tester, find.textContaining('copied'));
        expect(stub.issuingSends, 1);
      } finally {
        PilotInvitationSources.current = original;
      }
    }),
  );
  await journey.step(
    'Round 2: the retire dialog names entries a retirement would leave behind, '
    'and a waiting entry before a retirement round is marked official',
    () => inContest(() async {
      // The first pilot has entries in every round, so retiring them from
      // round 2 would leave the round 2 and 3 entries in rounds they are
      // retired from: the dialog says so. Nothing is changed here.
      final pilot = data.pilotNames.first;
      await openGroupOf(tester, data, 2, pilot);
      final row = (await rowOf(tester, pilot))!;
      await tapVisible(tester, _key('row-menu-${row.id.value}'));
      await pumpUntilFound(tester, _key('menu-retire'));
      await tapVisible(tester, _key('menu-retire'));
      await pumpUntilFound(tester, _key('retire-dialog'));
      expect(find.byKey(const ValueKey('retire-stranded')), findsOneWidget);
      await tapVisible(tester, _key('retire-cancel'));
      await pumpUntilGone(tester, _key('retire-dialog'));

      // Tess retired from round 3 with a waiting round 2 entry (web run):
      // Mark official still adopts it, as it is before the retirement. The
      // native run scored her round 2 with the rest, so it only checks that.
      const retired = 'Tess Valdez';
      await openGroupOf(tester, data, 2, retired);
      final hers = (await rowOf(tester, retired))!;
      expect(hers.retired, isFalse);
      if (tessWaiting) {
        expect(hers.status, RowStatus.submitted);
        await tapVisible(tester, _key('score-mark-official-${hers.id.value}'));
        for (var i = 0; i < 30; i++) {
          if ((await rowOf(tester, retired))?.status == RowStatus.official) {
            break;
          }
          await tester.pump(const Duration(seconds: 1));
        }
      }
      expect((await rowOf(tester, retired))!.status, RowStatus.official);
    }),
    timeout: _longStep,
  );
  // The re-flight is cancelled again: while it stands its group would hold the
  // contest open until its flights are scored.
  await journey.step(
    'Round 1: a group is re-flown, followed from the claimant and cancelled',
    () => inContest(() async {
      await openRoundGroup(tester, 1, 1);
      await reflyOpenGroup(tester);
      final words = AppLocalizationsEn();
      // The new group opens: ready to fly, with its claimant marked. The
      // selection page, whose switches read the same, has to be gone first.
      await pumpUntilGone(tester, _key('refly-reason'));
      await pumpUntilFound(tester, find.text(words.reFlyChipReady));
      expect(find.textContaining(words.reFlyStripWhole('A')), findsOneWidget);
      expect(find.text(words.reFlyMarkGranted), findsOneWidget);

      // The claimant's original row leads back to it.
      await openRoundGroup(tester, 1, 1);
      final claimed = find.text(words.scoreReFlightGranted);
      await pumpUntilFound(tester, claimed);
      await tapVisible(tester, claimed);
      final go = find.byWidgetPredicate((widget) {
        final key = widget.key;
        return key is ValueKey<String> &&
            key.value.startsWith('score-refly-go-');
      });
      await pumpUntilFound(tester, go);
      await tapVisible(tester, go);
      await pumpUntilFound(tester, find.text(words.reFlyChipReady));

      await tapVisible(tester, _key('group-more'));
      await pumpUntilFound(tester, _key('menu-cancel-reflight'));
      await tapVisible(tester, _key('menu-cancel-reflight'));
      await pumpUntilFound(tester, _key('refly-cancel-dialog'));
      await tapVisible(tester, _key('refly-cancel-confirm'));
      await pumpUntilGone(tester, _key('refly-cancel-dialog'));
      // The group is gone and the source group reads as before.
      await pumpUntilGone(tester, find.text(words.reFlyChipReady));
      await pumpUntilGone(tester, claimed);
      await leaveGroupDiscardingPending(tester);
    }),
    timeout: _longStep,
  );

  // The same group is re-flown again and this time flown: its flights are
  // scored like any others, and the contest finalizes the re-flight itself.
  await journey.step(
    'Round 1: a re-flown group is flown and finalizes itself, the claimant '
    'is marked',
    () => inContest(() async {
      final words = AppLocalizationsEn();
      await openRoundGroup(tester, 1, 1);
      await reflyOpenGroup(tester);
      await pumpUntilFound(tester, find.text(words.reFlyChipReady));
      final flown = await scoreOpenRows(tester, data);
      expect(flown, isNotEmpty);
      expectGroupScored(tester);
      // Every flight is official, so no director action finalizes it.
      await pumpUntilFound(tester, find.text(words.reFlyChipFinalized));
      expect(find.text(words.reFlyChipReady), findsNothing);
      await leaveGroupDiscardingPending(tester);
    }),
    timeout: _longStep,
  );

  // A pilot who flew a re-flight still has one row for the round on a card.
  await journey.step(
    'Reports: a Pilot Scoring Card has one row per round, re-flights included',
    () => inContest(() async {
      await tapRail(tester, 'Reports');
      await pumpUntilFound(tester, find.text('Reports are built from'));
      await tapVisible(tester, _key('report-open-cards'));
      await pumpUntilFound(tester, _key('cards-summary'));
      final rows = <String>[
        for (final element
            in find
                .byWidgetPredicate(
                  (w) =>
                      w.key is ValueKey<String> &&
                      (w.key! as ValueKey<String>).value.startsWith(
                        'card-row-',
                      ),
                )
                .evaluate())
          (element.widget.key! as ValueKey<String>).value,
      ];
      expect(rows, isNotEmpty);
      // The key is the pilot and the round: a re-flown round would show twice.
      expect(rows.toSet(), hasLength(rows.length));
      // No pilot has more rows than the contest has rounds.
      final perPilot = <String, int>{};
      for (final row in rows) {
        final pilot = row.substring(0, row.lastIndexOf('-'));
        perPilot[pilot] = (perPilot[pilot] ?? 0) + 1;
      }
      expect(perPilot.values, everyElement(lessThanOrEqualTo(data.rounds)));
      await tapVisible(tester, find.byKey(viewerLeadKey()));
      await pumpUntilGone(tester, find.byKey(viewerLeadKey()));
      await pumpUntilFound(tester, find.text('Reports are built from'));
    }),
  );

  await journey.step(
    'Round 3: the contest accepts the last entries itself, the director '
    'confirms one',
    () => inContest(() async {
      // The set-up phase left scores to become official manually; the
      // director switches back to the end of the round for these last flights.
      await openConfiguration(tester);
      await tapRadio(tester, 'scores_become_official', 'At end of round');
      // The page cannot save while the first drop lies after the last round,
      // so a stored value past round 3 is brought back to it.
      final drop = find.descendant(
        of: settingField('drop1'),
        matching: find.byType(TextField),
      );
      if (drop.evaluate().isNotEmpty &&
          find.textContaining('the last round drawn').evaluate().isNotEmpty) {
        await enterIn(tester, drop, '${data.rounds}');
      }
      await tapVisible(
        tester,
        find.widgetWithText(FilledButton, 'Save configuration'),
      );
      // Changing a drop recalculates the results, which asks first.
      await tester.pump(const Duration(seconds: 1));
      if (_key('confirm-save').evaluate().isNotEmpty) {
        await tapVisible(tester, _key('confirm-save'));
      }
      await pumpUntilFound(
        tester,
        find.textContaining('Configuration saved as revision'),
      );
      // Every flight but the last waits: scores become official at the end
      // of the round. The last pilot's entry completes it, and the contest
      // accepts them all without a director.
      final all = <String>[];
      for (var g = 1; g <= data.groupsPerRound; g++) {
        await openRoundGroup(tester, 3, g);
        all.addAll(await openRowNames(tester));
      }
      expect(all, isNotEmpty, reason: 'rows still open in round 3');
      final early = all.take(all.length - 1).toList();
      if (early.isNotEmpty) {
        await submitAsPilots(
          contestName: data.contestName,
          candidates: early,
          round: 3,
          count: early.length,
          timeFlown: 430,
        );
        // Leave the page so the row reads the submission fresh: an open page
        // would not know about it.
        await goToMainPage(tester);
        await openContest(tester, data.contestName);
      }
      // Before the last flight arrives nothing may be official: an early
      // entry still waits.
      if (early.isNotEmpty) {
        await openGroupOf(tester, data, 3, early.first);
        final entry = (await rowOf(tester, early.first))!;
        expect(entry.hasPendingSubmission, isTrue, reason: early.first);
        expect(entry.status, RowStatus.submitted, reason: early.first);
        expect(entry.isAutomaticUnconfirmed, isFalse, reason: early.first);
      }
      await submitAsPilots(
        contestName: data.contestName,
        candidates: [all.last],
        round: 3,
        count: 1,
        timeFlown: 440,
      );
      automatic = all;
      await leaveGroupDiscardingPending(tester);
      for (final name in automatic) {
        await openGroupOf(tester, data, 3, name);
        final row = (await rowOf(tester, name))!;
        expect(row.hasPendingSubmission, isFalse, reason: name);
        expect(row.status, RowStatus.official, reason: name);
        expect(row.isAutomaticUnconfirmed, isTrue, reason: name);
        expect(
          find.descendant(
            of: _key('score-row-${row.id.value}'),
            matching: find.text(
              AppLocalizationsEn().scoreAcceptedAutomatically,
            ),
          ),
          findsOneWidget,
        );
        expect(_key('score-confirm-automatic-${row.id.value}'), findsOneWidget);
        // The submission it came from is still the row's source.
        expect(
          _key('score-indicator-pilot-entry-${row.id.value}'),
          findsOneWidget,
        );
      }

      // The history names the system, not a director.
      final pilot = automatic.first;
      await openGroupOf(tester, data, 3, pilot);
      var row = (await rowOf(tester, pilot))!;
      await openRowHistory(tester, row);
      expect(find.text('Made official by System (automatic)'), findsOneWidget);
      expect(find.text('Confirmed by the director'), findsNothing);
      await closeHistory(tester);

      // Confirming records the decision without a second version.
      final revision = row.slot!.placeholder.scoreRevision;
      final confirm = _key('score-confirm-automatic-${row.id.value}');
      await tapVisible(tester, confirm);
      await pumpUntilGone(tester, confirm);
      row = (await rowOf(tester, pilot))!;
      expect(row.isAutomaticUnconfirmed, isFalse);
      expect(row.status, RowStatus.official);
      expect(row.slot!.placeholder.scoreRevision, revision);
      await openRowHistory(tester, row);
      expect(find.text('Made official by System (automatic)'), findsOneWidget);
      expect(find.text('Confirmed by the director'), findsOneWidget);
      await closeHistory(tester);
    }),
    webOnly: true,
    timeout: _longStep,
  );
}

/// Text that contains either wording: the activity card and the lock status
/// say "You ..." where the app knows which account it acts as and name the
/// event alone where it does not, and which one a run gets depends on the
/// sign-in of that run.
Finder _either(String anonymous, String you) => find.textContaining(
  RegExp('${RegExp.escape(anonymous)}|${RegExp.escape(you)}'),
);

/// Leaves the scoring page for the workspace. A group opens with its pending
/// rows filled in for the director, so leaving asks about the unsaved rows;
/// discarding keeps the submissions pending on the server.
Future<void> leaveGroupDiscardingPending(WidgetTester tester) async {
  await tapRail(tester, 'Workspace');
  await tester.pump(const Duration(seconds: 1));
  if (find.text('Unsaved scores').evaluate().isNotEmpty) {
    await tapVisible(tester, find.text('Discard'));
  }
  await pumpUntilFound(tester, _key('activity-card'));
}

/// Starts a re-fly of the group that is open: the dialog is confirmed, one
/// claimant is chosen (the page's first switch) and the new group opens.
Future<void> reflyOpenGroup(WidgetTester tester) async {
  final words = AppLocalizationsEn();
  await tapVisible(tester, _key('group-more'));
  await pumpUntilFound(tester, _key('menu-refly-group'));
  await tapVisible(tester, _key('menu-refly-group'));
  await pumpUntilFound(tester, _key('refly-group-dialog'));
  await tapVisible(tester, _key('refly-group-yes'));
  await pumpUntilFound(tester, _key('refly-reason'));
  expect(find.text(words.reFlyBlockedNoGrant), findsOneWidget);
  await tapVisible(tester, find.byType(Switch).first);
  await pumpUntilGone(tester, find.text(words.reFlyBlockedNoGrant));
  await tapVisible(tester, _key('wizard-primary'));
  await pumpUntilGone(tester, _key('refly-reason'));
}
