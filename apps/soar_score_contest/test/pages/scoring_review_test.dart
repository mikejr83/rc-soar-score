import 'dart:async';

import 'package:flutter/services.dart' show LogicalKeyboardKey;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soar_score_api/soar_score_api.dart';
import 'package:soar_score_contest/l10n/app_localizations_en.dart';
import 'package:soar_score_core/soar_score_core.dart';

import '../support/fake_app_sync.dart';
import '../support/matrix_test_support.dart' show drawnMatrix;
import '../support/scoring_test_support.dart';

final _l10n = AppLocalizationsEn();

const _current = {'time_flown': 540, 'launch_height': 120};
const _proposed = {'time_flown': 600, 'launch_height': 120};

Id _id(int n) =>
    Id.parse('019c0000-0000-7000-8000-000e${n.toString().padLeft(8, '0')}');

Finder _key(String key) => find.byKey(ValueKey(key));

DirectorReviewDto _review(
  int pilot, {
  bool stale = false,
  String? message = 'My timer read longer.',
  String requestedBy = 'pilot',
  int? idNumber,
}) => DirectorReviewDto(
  id: _id(idNumber ?? pilot),
  assignmentId: scoringAssignmentId(1, pilot),
  round: 1,
  group: 1,
  flight: 1,
  pilotNumber: pilot,
  requestedBy: requestedBy,
  requestedAt: DateTime.utc(2026, 10, 17, 15, 30),
  message: message,
  proposedComponents: _proposed,
  currentComponents: _current,
  scoreRevision: stale ? 2 : 1,
  baseScoreRevision: 1,
  stale: stale,
);

/// A server with pilot 1's score official and a review open on it.
ScoringServer _server({
  DirectorReviewDto? review,
  Set<(int, int)> lockedGroups = const {},
}) {
  final first = scoringAssignmentId(1, 1);
  return ScoringServer(matrix: drawnMatrix(lockedGroups: lockedGroups))
    ..seedScore(first, _current)
    ..seedReviewOverScore(first)
    ..openReviews = [review ?? _review(1)];
}

Future<void> _openDialog(WidgetTester tester) async {
  final first = scoringAssignmentId(1, 1);
  await tester.tap(_key('score-indicator-review-open-${first.value}'));
  await tester.pumpAndSettle();
}

class _PopCounter extends NavigatorObserver {
  int pops = 0;

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) => pops++;
}

void main() {
  testWidgets('the Review chip opens the request with both scores', (
    tester,
  ) async {
    final server = _server();
    await pumpScoringPage(tester, server, round: 1, group: 1);
    await _openDialog(tester);

    expect(_key('review-dialog'), findsOneWidget);
    expect(find.text(_l10n.reviewDialogTitle('Ann Lee')), findsOneWidget);
    expect(tester.widget<Text>(_key('review-current')).data, contains('9:00'));
    expect(
      tester.widget<Text>(_key('review-proposed')).data,
      contains('10:00'),
    );
    expect(find.text('My timer read longer.'), findsOneWidget);
    expect(
      tester.widget<Text>(_key('review-requested-by')).data,
      startsWith('Requested by the pilot · '),
    );
    expect(_key('review-stale-note'), findsNothing);
    expect(_key('review-approve'), findsOneWidget);
    expect(_key('review-reject'), findsOneWidget);
  });

  testWidgets('a late landing shows the F3J penalty in both scores', (
    tester,
  ) async {
    final first = scoringAssignmentId(1, 1);
    const late = {'time_flown': 540, 'late_landing': true};
    final server =
        ScoringServer(disciplineProfileId: SystemDisciplineProfiles.f3jId)
          ..seedScore(first, late)
          ..seedReviewOverScore(first)
          ..openReviews = [
            DirectorReviewDto(
              id: _id(1),
              assignmentId: first,
              round: 1,
              group: 1,
              flight: 1,
              pilotNumber: 1,
              requestedBy: 'pilot',
              requestedAt: DateTime.utc(2026, 10, 17, 15, 30),
              message: 'My timer read longer.',
              proposedComponents: const {
                'time_flown': 600,
                'late_landing': true,
              },
              currentComponents: late,
              scoreRevision: 1,
              baseScoreRevision: 1,
              stale: false,
            ),
          ];
    await pumpScoringPage(tester, server, round: 1, group: 1);
    await _openDialog(tester);

    expect(
      tester.widget<Text>(_key('review-current')).data,
      contains('Late landing penalty 30'),
    );
    expect(
      tester.widget<Text>(_key('review-proposed')).data,
      contains('Late landing penalty 30'),
    );
  });

  testWidgets(
    'a late landing the scorer zeroed shows no penalty in either score',
    (tester) async {
      final first = scoringAssignmentId(1, 1);
      const noTime = {'late_landing': true};
      const oob = {
        'out_of_bounds': true,
        'late_landing': true,
        'time_flown': 599,
      };
      final server =
          ScoringServer(disciplineProfileId: SystemDisciplineProfiles.f3jId)
            ..seedScore(first, noTime)
            ..seedReviewOverScore(first)
            ..openReviews = [
              DirectorReviewDto(
                id: _id(1),
                assignmentId: first,
                round: 1,
                group: 1,
                flight: 1,
                pilotNumber: 1,
                requestedBy: 'pilot',
                requestedAt: DateTime.utc(2026, 10, 17, 15, 30),
                message: 'My timer read longer.',
                proposedComponents: oob,
                currentComponents: noTime,
                scoreRevision: 1,
                baseScoreRevision: 1,
                stale: false,
              ),
            ];
      await pumpScoringPage(tester, server, round: 1, group: 1);
      await _openDialog(tester);

      expect(
        tester.widget<Text>(_key('review-current')).data,
        isNot(contains('Late landing penalty')),
      );
      expect(
        tester.widget<Text>(_key('review-proposed')).data,
        isNot(contains('Late landing penalty')),
      );
    },
  );

  testWidgets('approving sends the decision and says so', (tester) async {
    final server = _server();
    await pumpScoringPage(tester, server, round: 1, group: 1);
    await _openDialog(tester);

    await tester.tap(_key('review-approve'));
    await tester.pumpAndSettle();

    expect(server.reviewDecisions, hasLength(1));
    expect(server.reviewDecisions.single['decision'], 'approve');
    expect(_key('review-dialog'), findsNothing);
    expect(find.text(_l10n.reviewApproved), findsOneWidget);
    // The chip is gone: the slot left InReview and shows the new score.
    expect(
      _key('score-indicator-review-${scoringAssignmentId(1, 1).value}'),
      findsNothing,
    );
  });

  testWidgets('typed edits do not undo an approved score on Save', (
    tester,
  ) async {
    final first = scoringAssignmentId(1, 1);
    final server = _server();
    await pumpScoringPage(tester, server, round: 1, group: 1);

    // The director types over the score the pilot asks to replace.
    await tester.tap(_key('score-row-${first.value}'));
    await tester.pumpAndSettle();
    await tester.enterText(_key('score-height-${first.value}'), '99');
    await tester.pump();

    await tester.tap(_key('score-indicator-review-open-${first.value}'));
    await tester.pumpAndSettle();
    await tester.tap(_key('review-approve'));
    await tester.pumpAndSettle();

    // The row is not silently rebased onto the approved score: it is marked
    // changed, with the typed value kept for the director to resolve.
    expect(find.textContaining('changed since you opened'), findsWidgets);
    expect(
      tester
          .widget<TextField>(_key('score-height-${first.value}'))
          .controller!
          .text,
      '99',
    );
    expect(server.entries, isEmpty);
  });

  testWidgets('the dialog stays open while a decision is out', (tester) async {
    final server = _server()..holdReviewDecision = Completer<void>();
    await pumpScoringPage(tester, server, round: 1, group: 1);
    await _openDialog(tester);

    // Two taps reach the handler before a frame rebuilds the disabled button.
    final approve = tester.widget<FilledButton>(_key('review-approve'));
    final cancel = tester.widget<TextButton>(_key('review-cancel'));
    approve.onPressed!();
    approve.onPressed!();
    // Cancel from the same build, before a frame disables it.
    cancel.onPressed!();
    await tester.pump();
    // The second callback must not free the dialog while the request is out.
    expect(tester.widget<TextButton>(_key('review-cancel')).onPressed, isNull);
    expect(_key('review-error'), findsNothing);
    // A click outside the dialog is ignored while the request is out.
    await tester.tapAt(const Offset(2, 2));
    await tester.pumpAndSettle();
    expect(_key('review-dialog'), findsOneWidget);

    server.holdReviewDecision!.complete();
    await tester.pumpAndSettle();

    expect(server.reviewDecisions, hasLength(1));
    expect(_key('review-dialog'), findsNothing);
    expect(find.text(_l10n.reviewApproved), findsOneWidget);
  });

  for (final dismissal in ['tap outside', 'Escape']) {
    testWidgets('$dismissal cannot close the dialog before it rebuilds', (
      tester,
    ) async {
      final server = _server()..holdReviewDecision = Completer<void>();
      final pops = _PopCounter();
      await pumpScoringPage(
        tester,
        server,
        round: 1,
        group: 1,
        observers: [pops],
      );
      await _openDialog(tester);
      final before = pops.pops;

      // Approve starts the request; no frame runs before the dismissal.
      tester.widget<FilledButton>(_key('review-approve')).onPressed!();
      if (dismissal == 'Escape') {
        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      } else {
        await tester.tapAt(const Offset(2, 2));
      }
      // Let a route that wrongly started to pop finish its animation.
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(pops.pops, before, reason: 'the dialog route was popped');
      expect(_key('review-dialog'), findsOneWidget);

      server.holdReviewDecision!.complete();
      await tester.pumpAndSettle();

      expect(pops.pops, before + 1);
      expect(server.reviewDecisions, hasLength(1));
      expect(_key('review-dialog'), findsNothing);
      expect(find.text(_l10n.reviewApproved), findsOneWidget);
    });
  }

  testWidgets('a stale answer reloads the review before offering Close', (
    tester,
  ) async {
    final server = _server();
    await pumpScoringPage(tester, server, round: 1, group: 1);
    await _openDialog(tester);
    expect(_key('review-approve'), findsOneWidget);

    // The score moved after the dialog opened: the service now lists the
    // request as stale, with the new score, and refuses the decision.
    server.openReviews![0] = DirectorReviewDto(
      id: _id(1),
      assignmentId: scoringAssignmentId(1, 1),
      round: 1,
      group: 1,
      flight: 1,
      pilotNumber: 1,
      requestedBy: 'pilot',
      requestedAt: DateTime.utc(2026, 10, 17, 15, 30),
      proposedComponents: _proposed,
      currentComponents: const {'time_flown': 570, 'launch_height': 120},
      scoreRevision: 3,
      baseScoreRevision: 1,
      stale: true,
    );
    server
      ..reviewDecisionStatus = 409
      ..reviewDecisionCode = 'review_stale';
    await tester.tap(_key('review-approve'));
    await tester.pumpAndSettle();

    expect(_key('review-supersede'), findsOneWidget);
    expect(tester.widget<Text>(_key('review-current')).data, contains('9:30'));
    expect(
      tester.widget<Text>(_key('review-base-revision')).data,
      _l10n.reviewBaseRevision(1, 3),
    );
  });

  testWidgets('Close request stays off until the stale review is read again', (
    tester,
  ) async {
    final server = _server()
      ..reviewDecisionStatus = 409
      ..reviewDecisionCode = 'review_stale';
    await pumpScoringPage(tester, server, round: 1, group: 1);
    await _openDialog(tester);

    server.failNextReads = 1;
    await tester.tap(_key('review-approve'));
    await tester.pumpAndSettle();

    expect(find.text(_l10n.reviewLoadFailed), findsOneWidget);
    expect(
      tester.widget<FilledButton>(_key('review-supersede')).onPressed,
      isNull,
    );

    server.openReviews![0] = DirectorReviewDto(
      id: _id(1),
      assignmentId: scoringAssignmentId(1, 1),
      round: 1,
      group: 1,
      flight: 1,
      pilotNumber: 1,
      requestedBy: 'pilot',
      requestedAt: DateTime.utc(2026, 10, 17, 15, 30),
      proposedComponents: _proposed,
      currentComponents: const {'time_flown': 570, 'launch_height': 120},
      scoreRevision: 3,
      baseScoreRevision: 1,
      stale: true,
    );
    await tester.tap(_key('review-reload'));
    await tester.pumpAndSettle();

    expect(_key('review-reload'), findsNothing);
    expect(tester.widget<Text>(_key('review-current')).data, contains('9:30'));
    expect(
      tester.widget<FilledButton>(_key('review-supersede')).onPressed,
      isNotNull,
    );
  });

  testWidgets('a review the service lists as current can be decided again', (
    tester,
  ) async {
    final server = _server()
      ..reviewDecisionStatus = 409
      ..reviewDecisionCode = 'review_stale';
    await pumpScoringPage(tester, server, round: 1, group: 1);
    await _openDialog(tester);

    // The re-read answers the request as current (stale false).
    await tester.tap(_key('review-approve'));
    await tester.pumpAndSettle();

    expect(_key('review-approve'), findsOneWidget);
    expect(_key('review-supersede'), findsNothing);
    expect(_key('review-error'), findsNothing);
  });

  testWidgets('a replacement request is not closed from the old dialog', (
    tester,
  ) async {
    final server = _server();
    await pumpScoringPage(tester, server, round: 1, group: 1);
    await _openDialog(tester);

    // Another director closed the request and the pilot filed a new one.
    server.openReviews![0] = _review(1, idNumber: 9);
    server
      ..reviewDecisionStatus = 409
      ..reviewDecisionCode = 'review_stale';
    await tester.tap(_key('review-approve'));
    await tester.pumpAndSettle();

    expect(_key('review-dialog'), findsNothing);
    expect(find.text(_l10n.reviewAlreadyDecided), findsOneWidget);
    expect(server.reviewDecisions, hasLength(1));
  });

  testWidgets('two taps on the chip while the list is read open one dialog', (
    tester,
  ) async {
    final first = scoringAssignmentId(1, 1);
    final server = _server()..holdReviewList = Completer<void>();
    final release = server.holdReviewList!;
    await pumpScoringPage(tester, server, round: 1, group: 1);

    final chip = _key('score-indicator-review-open-${first.value}');
    await tester.tap(chip);
    await tester.pump();
    await tester.tap(chip, warnIfMissed: false);
    await tester.pump();
    release.complete();
    await tester.pumpAndSettle();

    expect(
      find.byKey(const ValueKey('review-dialog'), skipOffstage: false),
      findsOneWidget,
    );

    await tester.tap(_key('review-approve'));
    await tester.pumpAndSettle();

    expect(server.reviewDecisions, hasLength(1));
    expect(
      find.byKey(const ValueKey('review-dialog'), skipOffstage: false),
      findsNothing,
    );
  });

  testWidgets('a failed read and a cancelled dialog leave the chip usable', (
    tester,
  ) async {
    final first = scoringAssignmentId(1, 1);
    // The first read fails, so the cache is empty when the chip is tapped.
    final server = _server()..openReviews = null;
    await pumpScoringPage(tester, server, round: 1, group: 1);
    await _openDialog(tester);
    expect(_key('review-dialog'), findsNothing);

    server.openReviews = [_review(1)];
    await _openDialog(tester);
    expect(_key('review-dialog'), findsOneWidget);
    await tester.tap(_key('review-cancel'));
    await tester.pumpAndSettle();
    expect(_key('review-dialog'), findsNothing);

    await tester.tap(_key('score-indicator-review-open-${first.value}'));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('review-dialog'), skipOffstage: false),
      findsOneWidget,
    );
  });

  testWidgets('the dialog names the ALES overflight zero on the flagged side', (
    tester,
  ) async {
    const reason = 'Overflight by more than one minute (zero score)';
    for (final flaggedProposed in [true, false]) {
      final flagged = {'time_flown': 661, 'overflight_gt_one_min': true};
      const plain = {'time_flown': 600};
      final review = DirectorReviewDto(
        id: _id(1),
        assignmentId: scoringAssignmentId(1, 1),
        round: 1,
        group: 1,
        flight: 1,
        pilotNumber: 1,
        requestedBy: 'pilot',
        requestedAt: DateTime.utc(2026, 10, 17, 15, 30),
        proposedComponents: flaggedProposed ? flagged : plain,
        currentComponents: flaggedProposed ? plain : flagged,
        scoreRevision: 1,
        baseScoreRevision: 1,
        stale: false,
      );
      final server = _server(review: review);
      await pumpScoringPage(tester, server, round: 1, group: 1);
      await _openDialog(tester);

      expect(
        tester.widget<Text>(_key('review-proposed')).data!.contains(reason),
        flaggedProposed,
      );
      expect(
        tester.widget<Text>(_key('review-current')).data!.contains(reason),
        !flaggedProposed,
      );
      await tester.tap(_key('review-cancel'));
      await tester.pumpAndSettle();
    }
  });

  testWidgets('two Refresh taps pop the dialog once', (tester) async {
    final first = scoringAssignmentId(1, 1);
    final server = _server()
      ..reviewDecisionStatus = 409
      ..reviewDecisionCode = 'review_stale';
    await pumpScoringPage(tester, server, round: 1, group: 1);
    await _openDialog(tester);

    // A stale answer, and the re-read fails: Refresh is offered.
    server.failNextReads = 1;
    await tester.tap(_key('review-approve'));
    await tester.pumpAndSettle();
    expect(_key('review-reload'), findsOneWidget);

    // The retry is held; both taps come from the same build. When it answers
    // the request is gone, so the dialog pops once, not the page under it.
    server.holdReviewList = Completer<void>();
    final release = server.holdReviewList!;
    server.openReviews!.clear();
    final reload = tester.widget<TextButton>(_key('review-reload'));
    reload.onPressed!();
    reload.onPressed!();
    await tester.pump();
    release.complete();
    await tester.pumpAndSettle();

    expect(_key('review-dialog'), findsNothing);
    expect(_key('score-row-${first.value}'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a failed public update is said after the decision', (
    tester,
  ) async {
    final server = _server()..reviewPublicUpdateWarning = 'publish failed';
    await pumpScoringPage(tester, server, round: 1, group: 1);
    await _openDialog(tester);

    await tester.tap(_key('review-approve'));
    await tester.pumpAndSettle();

    expect(
      find.text('${_l10n.reviewApproved} ${_l10n.reviewPublicUpdatePending}'),
      findsOneWidget,
    );
  });

  testWidgets('rejecting sends the message for the pilot', (tester) async {
    final server = _server();
    await pumpScoringPage(tester, server, round: 1, group: 1);
    await _openDialog(tester);

    await tester.enterText(
      _key('review-decision-message'),
      '  Timer checked. ',
    );
    await tester.tap(_key('review-reject'));
    await tester.pumpAndSettle();

    expect(server.reviewDecisions.single['decision'], 'reject');
    expect(server.reviewDecisions.single['message'], 'Timer checked.');
    expect(find.text(_l10n.reviewRejected), findsOneWidget);
  });

  testWidgets('a stale request can only be closed', (tester) async {
    final server = _server(review: _review(1, stale: true));
    await pumpScoringPage(tester, server, round: 1, group: 1);
    await _openDialog(tester);

    expect(_key('review-stale-note'), findsOneWidget);
    expect(_key('review-base-revision'), findsOneWidget);
    expect(_key('review-approve'), findsNothing);
    expect(_key('review-reject'), findsNothing);

    await tester.tap(_key('review-supersede'));
    await tester.pumpAndSettle();

    expect(server.reviewDecisions.single['decision'], 'supersede');
    expect(find.text(_l10n.reviewClosedSnack), findsOneWidget);
  });

  testWidgets('a score that moved while deciding turns into close only', (
    tester,
  ) async {
    final server = _server()
      ..reviewDecisionStatus = 409
      ..reviewDecisionCode = 'review_stale';
    await pumpScoringPage(tester, server, round: 1, group: 1);
    await _openDialog(tester);
    server.openReviews![0] = _review(1, stale: true);

    await tester.tap(_key('review-approve'));
    await tester.pumpAndSettle();

    expect(_key('review-dialog'), findsOneWidget);
    expect(find.text(_l10n.reviewNowStale), findsOneWidget);
    expect(_key('review-approve'), findsNothing);
    expect(_key('review-supersede'), findsOneWidget);
  });

  testWidgets('a locked score cannot be approved, only rejected or closed', (
    tester,
  ) async {
    final server = _server();
    server.lockedScores.add(scoringAssignmentId(1, 1));
    await pumpScoringPage(tester, server, round: 1, group: 1);
    // The chip says the score is locked.
    expect(find.text(_l10n.scoreReviewChipLocked), findsOneWidget);
    // The tooltip stays neutral: the dialog says what can be done.
    expect(find.byTooltip(_l10n.reviewChipTooltipLocked), findsOneWidget);
    expect(_l10n.reviewChipTooltipLocked, isNot(contains('Unlock')));
    expect(find.text(_l10n.scoreReviewChip), findsNothing);
    await _openDialog(tester);

    expect(_key('review-locked-note'), findsOneWidget);
    expect(find.text(_l10n.reviewLockedNote), findsOneWidget);
    expect(
      tester.widget<FilledButton>(_key('review-approve')).onPressed,
      isNull,
    );
    expect(
      tester.widget<OutlinedButton>(_key('review-reject')).onPressed,
      isNotNull,
    );
  });

  testWidgets('a locked group points to the group menu, not the row menu', (
    tester,
  ) async {
    final server = _server(lockedGroups: {(1, 1)});
    await pumpScoringPage(tester, server, round: 1, group: 1);
    expect(find.text(_l10n.scoreReviewChipLocked), findsOneWidget);
    await _openDialog(tester);

    expect(find.text(_l10n.reviewLockedNoteGroup), findsOneWidget);
    expect(find.textContaining('Unlock score'), findsNothing);
    expect(
      tester.widget<FilledButton>(_key('review-approve')).onPressed,
      isNull,
    );
    expect(
      tester.widget<OutlinedButton>(_key('review-reject')).onPressed,
      isNotNull,
    );
  });

  testWidgets('a score and its group both locked name both menus', (
    tester,
  ) async {
    final server = _server(lockedGroups: {(1, 1)});
    server.lockedScores.add(scoringAssignmentId(1, 1));
    await pumpScoringPage(tester, server, round: 1, group: 1);
    await _openDialog(tester);

    expect(find.text(_l10n.reviewLockedNoteBoth), findsOneWidget);
  });

  testWidgets('a locked stale request only mentions closing it', (
    tester,
  ) async {
    final server = _server(review: _review(1, stale: true));
    server.lockedScores.add(scoringAssignmentId(1, 1));
    await pumpScoringPage(tester, server, round: 1, group: 1);
    await _openDialog(tester);

    expect(find.text(_l10n.reviewLockedNoteStale), findsOneWidget);
    expect(_l10n.reviewLockedNoteStale, isNot(contains('reject')));
    expect(_key('review-reject'), findsNothing);
  });

  testWidgets('a locked score can still be rejected', (tester) async {
    final server = _server();
    server.lockedScores.add(scoringAssignmentId(1, 1));
    await pumpScoringPage(tester, server, round: 1, group: 1);
    await _openDialog(tester);

    await tester.tap(_key('review-reject'));
    await tester.pumpAndSettle();

    expect(server.reviewDecisions.single['decision'], 'reject');
    expect(_key('review-dialog'), findsNothing);
  });

  testWidgets('a locked score can still have its request closed', (
    tester,
  ) async {
    final server = _server(review: _review(1, stale: true));
    server.lockedScores.add(scoringAssignmentId(1, 1));
    await pumpScoringPage(tester, server, round: 1, group: 1);
    await _openDialog(tester);

    expect(
      tester.widget<FilledButton>(_key('review-supersede')).onPressed,
      isNotNull,
    );
    await tester.tap(_key('review-supersede'));
    await tester.pumpAndSettle();
    expect(server.reviewDecisions.single['decision'], 'supersede');
  });

  testWidgets('a refusal is shown and the dialog stays open', (tester) async {
    final server = _server()
      ..reviewDecisionStatus = 409
      ..reviewDecisionCode = 'group_locked';
    await pumpScoringPage(tester, server, round: 1, group: 1);
    await _openDialog(tester);

    await tester.tap(_key('review-approve'));
    await tester.pumpAndSettle();

    expect(_key('review-error'), findsOneWidget);
    expect(_key('review-dialog'), findsOneWidget);
    expect(
      tester.widget<FilledButton>(_key('review-approve')).onPressed,
      isNotNull,
    );
  });

  testWidgets('a request decided another way closes the dialog and says so', (
    tester,
  ) async {
    final server = _server()
      ..reviewDecisionStatus = 409
      ..reviewDecisionCode = 'review_decided';
    await pumpScoringPage(tester, server, round: 1, group: 1);
    await _openDialog(tester);

    await tester.tap(_key('review-reject'));
    await tester.pumpAndSettle();

    expect(_key('review-dialog'), findsNothing);
    expect(find.text(_l10n.reviewAlreadyDecided), findsOneWidget);
  });

  testWidgets(
    'an installation says reviews are decided on the hosted service',
    (tester) async {
      final server = _server();
      server.reviewDecisionStatus = 409;
      server.reviewDecisionCode = 'backend_only';
      await pumpScoringPage(tester, server, round: 1, group: 1);
      await _openDialog(tester);

      await tester.tap(_key('review-approve'));
      await tester.pumpAndSettle();

      expect(find.text(_l10n.reviewNeedsHostedService), findsOneWidget);
      expect(_key('review-dialog'), findsOneWidget);
    },
  );

  testWidgets(
    'the native app decides on the hosted service, then syncs the result',
    (tester) async {
      final first = scoringAssignmentId(1, 1);
      // The embedded server holds the local rows and has no reviews; the
      // hosted one lists and decides them.
      final embedded = ScoringServer(matrix: drawnMatrix())
        ..seedScore(first, _current)
        ..seedReviewOverScore(first);
      final hosted = _server();
      final sync = FakeAppSync()
        ..onSyncNow = (_) => embedded.pullApprovedReview(first, _proposed);
      await pumpScoringPage(
        tester,
        embedded,
        hostedServer: hosted,
        sync: sync,
        round: 1,
        group: 1,
      );
      await _openDialog(tester);

      await tester.tap(_key('review-approve'));
      await tester.pumpAndSettle();

      expect(find.text(_l10n.reviewNeedsHostedService), findsNothing);
      expect(_key('review-dialog'), findsNothing);
      expect(hosted.reviewDecisions, hasLength(1));
      // The decision reached the local rows: the chip is gone and the row
      // shows the approved time.
      expect(sync.synced, hasLength(1));
      expect(_key('score-indicator-review-open-${first.value}'), findsNothing);
      expect(find.text('10:00'), findsWidgets);
    },
  );

  testWidgets('a helper request says so', (tester) async {
    final server = _server(review: _review(1, requestedBy: 'helper'));
    await pumpScoringPage(tester, server, round: 1, group: 1);
    await _openDialog(tester);

    expect(
      tester.widget<Text>(_key('review-requested-by')).data,
      startsWith("Requested by the pilot's helper · "),
    );
  });

  testWidgets('Cancel closes the dialog without a decision', (tester) async {
    final server = _server();
    await pumpScoringPage(tester, server, round: 1, group: 1);
    await _openDialog(tester);

    await tester.tap(_key('review-cancel'));
    await tester.pumpAndSettle();

    expect(_key('review-dialog'), findsNothing);
    expect(server.reviewDecisions, isEmpty);
  });

  testWidgets('a service without reviews leaves the chip inert', (
    tester,
  ) async {
    final first = scoringAssignmentId(1, 1);
    final server = ScoringServer()
      ..seedScore(first, _current)
      ..seedReviewOverScore(first);
    await pumpScoringPage(tester, server, round: 1, group: 1);

    expect(_key('score-indicator-review-${first.value}'), findsOneWidget);
    await _openDialog(tester);

    expect(_key('review-dialog'), findsNothing);
    expect(find.text(_l10n.reviewLoadFailed), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
