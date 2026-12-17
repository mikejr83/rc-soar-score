import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soar_score_contest/l10n/app_localizations_en.dart';

import '../support/matrix_test_support.dart';
import '../support/scoring_test_support.dart';

final _l10n = AppLocalizationsEn();

const _flight = {'time_flown': 540, 'launch_height': 120};

Finder _key(String key) => find.byKey(ValueKey(key));

void main() {
  testWidgets('Mark official on a row accepts the pilot entry', (tester) async {
    final first = scoringAssignmentId(1, 1);
    final server = ScoringServer()..seedPendingSubmission(first, _flight);
    await pumpScoringPage(tester, server, round: 1, group: 1);

    expect(find.text(_l10n.scorePilotEntryChip), findsOneWidget);
    // Only the row with a waiting entry offers it.
    expect(find.text(_l10n.scoreMarkOfficial), findsOneWidget);
    await tester.tap(_key('score-mark-official-${first.value}'));
    await tester.pumpAndSettle();

    expect(server.promoteRequests, 1);
    expect(server.entries, isEmpty);
    // Where the score came from is still true once it is official.
    expect(find.text(_l10n.scorePilotEntryChip), findsOneWidget);
    expect(find.text(_l10n.scoreMarkOfficial), findsNothing);
  });

  testWidgets('a row with typed edits says to save or revert first', (
    tester,
  ) async {
    final first = scoringAssignmentId(1, 1);
    final server = ScoringServer()..seedPendingSubmission(first, _flight);
    await pumpScoringPage(tester, server, round: 1, group: 1);

    await tester.tap(_key('score-row-${first.value}'));
    await tester.pumpAndSettle();
    await tester.enterText(_key('score-height-${first.value}'), '99');
    await tester.pumpAndSettle();

    final button = tester.widget<TextButton>(
      _key('score-mark-official-${first.value}'),
    );
    expect(button.onPressed, isNull);
    expect(find.byTooltip(_l10n.scoreMarkOfficialEdited), findsOneWidget);
    expect(find.text(_l10n.scoreMarkOfficialEdited), findsNothing);
  });

  testWidgets('a busy server shows Retry, which asks again', (tester) async {
    final first = scoringAssignmentId(1, 1);
    final server = ScoringServer()..seedPendingSubmission(first, _flight);
    server.promoteFailures[first] = (503, 'contest_busy');
    await pumpScoringPage(tester, server, round: 1, group: 1);

    await tester.tap(_key('score-mark-official-${first.value}'));
    await tester.pumpAndSettle();
    expect(_key('score-mark-official-failed'), findsOneWidget);
    expect(find.textContaining('try again'), findsOneWidget);

    server.promoteFailures.clear();
    await tester.tap(_key('score-retry'));
    await tester.pumpAndSettle();

    expect(server.entries, isEmpty);
    expect(_key('score-mark-official-failed'), findsNothing);
    expect(find.text(_l10n.scoreMarkOfficial), findsNothing);
  });

  testWidgets('Mark all marks the valid rows at once and says what it left', (
    tester,
  ) async {
    final server = ScoringServer()
      ..seedPendingSubmission(scoringAssignmentId(1, 1), _flight)
      ..seedPendingSubmission(scoringAssignmentId(1, 2), _flight);
    await pumpScoringPage(tester, server, round: 1, group: 1);

    // No confirmation: one tap sends the group request.
    await tester.tap(_key('score-mark-all-official'));
    await tester.pumpAndSettle();

    expect(server.promoteRequests, 1);
    expect(find.text(_l10n.scoreMarkAllDone(2)), findsOneWidget);
    expect(find.text(_l10n.scorePilotEntryChip), findsNWidgets(2));
    // Nothing waits any more, so the group action is gone.
    expect(_key('score-mark-all-official'), findsNothing);
  });

  testWidgets('Mark all shows a notice when the public update failed', (
    tester,
  ) async {
    final server = ScoringServer()
      ..groupPromotePublicUpdateWarning = 'The public results are behind.'
      ..seedPendingSubmission(scoringAssignmentId(1, 1), _flight)
      ..seedPendingSubmission(scoringAssignmentId(1, 2), _flight);
    await pumpScoringPage(tester, server, round: 1, group: 1);

    await tester.tap(_key('score-mark-all-official'));
    await tester.pumpAndSettle();

    expect(find.text(_l10n.scoreMarkAllDone(2)), findsOneWidget);
    expect(_key('scoring-public-update-warning'), findsOneWidget);
    expect(find.text(_l10n.reviewPublicUpdatePending), findsOneWidget);

    await tester.tap(
      find.descendant(
        of: _key('scoring-public-update-warning'),
        matching: find.text(_l10n.commonClose),
      ),
    );
    await tester.pumpAndSettle();
    expect(_key('scoring-public-update-warning'), findsNothing);
  });

  testWidgets('Mark all shows no public update notice when it went well', (
    tester,
  ) async {
    final server = ScoringServer()
      ..seedPendingSubmission(scoringAssignmentId(1, 1), _flight);
    await pumpScoringPage(tester, server, round: 1, group: 1);

    await tester.tap(_key('score-mark-all-official'));
    await tester.pumpAndSettle();

    expect(_key('scoring-public-update-warning'), findsNothing);
  });

  testWidgets('Mark all shows a notice when the public update failed', (
    tester,
  ) async {
    final server = ScoringServer()
      ..groupPromotePublicUpdateWarning = 'The public results are behind.'
      ..seedPendingSubmission(scoringAssignmentId(1, 1), _flight)
      ..seedPendingSubmission(scoringAssignmentId(1, 2), _flight);
    await pumpScoringPage(tester, server, round: 1, group: 1);

    await tester.tap(_key('score-mark-all-official'));
    await tester.pumpAndSettle();

    expect(find.text(_l10n.scoreMarkAllDone(2)), findsOneWidget);
    expect(_key('scoring-public-update-warning'), findsOneWidget);
    expect(find.text(_l10n.reviewPublicUpdatePending), findsOneWidget);

    await tester.tap(
      find.descendant(
        of: _key('scoring-public-update-warning'),
        matching: find.text(_l10n.commonClose),
      ),
    );
    await tester.pumpAndSettle();
    expect(_key('scoring-public-update-warning'), findsNothing);
  });

  testWidgets('Mark all shows no public update notice when it went well', (
    tester,
  ) async {
    final server = ScoringServer()
      ..seedPendingSubmission(scoringAssignmentId(1, 1), _flight);
    await pumpScoringPage(tester, server, round: 1, group: 1);

    await tester.tap(_key('score-mark-all-official'));
    await tester.pumpAndSettle();

    expect(_key('scoring-public-update-warning'), findsNothing);
  });

  testWidgets('Mark all with every row edited is off and says why', (
    tester,
  ) async {
    final first = scoringAssignmentId(1, 1);
    final server = ScoringServer()..seedPendingSubmission(first, _flight);
    await pumpScoringPage(tester, server, round: 1, group: 1);
    await tester.tap(_key('score-row-${first.value}'));
    await tester.pumpAndSettle();
    await tester.enterText(_key('score-height-${first.value}'), '99');
    await tester.pumpAndSettle();

    final button = tester.widget<OutlinedButton>(
      _key('score-mark-all-official'),
    );
    expect(button.onPressed, isNull);
  });
  testWidgets('no waiting entry, no Mark official', (tester) async {
    final server = ScoringServer();
    await pumpScoringPage(tester, server, round: 1, group: 1);
    expect(_key('score-mark-all-official'), findsNothing);
    expect(find.text(_l10n.scoreMarkOfficial), findsNothing);
  });

  testWidgets('a changed entry says to check the new values and mark again', (
    tester,
  ) async {
    final first = scoringAssignmentId(1, 1);
    final server = ScoringServer()..seedPendingSubmission(first, _flight);
    await pumpScoringPage(tester, server, round: 1, group: 1);
    server.seedPendingSubmission(first, {'time_flown': 500});

    await tester.tap(_key('score-mark-official-${first.value}'));
    await tester.pumpAndSettle();

    expect(find.textContaining('mark it official again'), findsOneWidget);
    expect(_key('score-mark-official-${first.value}'), findsOneWidget);
  });

  testWidgets('a locked group says entry is closed on the row', (tester) async {
    final first = scoringAssignmentId(1, 1);
    final server = ScoringServer(matrix: drawnMatrix(lockedGroups: {(1, 1)}))
      ..seedPendingSubmission(first, _flight);
    await pumpScoringPage(tester, server, round: 1, group: 1);

    final button = tester.widget<TextButton>(
      _key('score-mark-official-${first.value}'),
    );
    expect(button.onPressed, isNull);
    expect(find.byTooltip(_l10n.scoreMarkOfficialClosed), findsOneWidget);
    expect(find.text(_l10n.scoreMarkOfficialClosed), findsNothing);
  });

  testWidgets('a queued Mark official shows as waiting and blocks a repeat', (
    tester,
  ) async {
    final first = scoringAssignmentId(1, 1);
    final server = ScoringServer()
      ..seedPendingSubmission(first, _flight)
      ..queuePromotions.add(first);
    await pumpScoringPage(tester, server, round: 1, group: 1);

    await tester.tap(_key('score-mark-official-${first.value}'));
    await tester.pumpAndSettle();

    expect(server.promoteRequests, 1);
    expect(
      find.textContaining(
        'is queued and will be reviewed when this device syncs',
      ),
      findsOneWidget,
    );
    // The row is not official; it says the adoption waits.
    expect(find.text(_l10n.scoreAdoptionWaiting), findsOneWidget);
    final button = tester.widget<TextButton>(
      _key('score-mark-official-${first.value}'),
    );
    expect(button.onPressed, isNull);
    expect(
      find.byTooltip('Queued; the service decides it when this device syncs.'),
      findsOneWidget,
    );
    expect(
      find.text('Queued; the service decides it when this device syncs.'),
      findsNothing,
    );
    expect(find.text(_l10n.scorePilotEntryChip), findsOneWidget);
  });

  testWidgets('Mark all counts queued rows and leaves queued ones out', (
    tester,
  ) async {
    final first = scoringAssignmentId(1, 1);
    final second = scoringAssignmentId(1, 2);
    final server = ScoringServer()
      ..seedPendingSubmission(first, _flight)
      ..seedPendingSubmission(second, _flight)
      ..queuePromotions.addAll([first, second]);
    await pumpScoringPage(tester, server, round: 1, group: 1);

    await tester.tap(_key('score-mark-all-official'));
    await tester.pumpAndSettle();
    expect(find.textContaining('2 rows are waiting to sync.'), findsOneWidget);
    expect(find.text(_l10n.scoreMarkAllNothing), findsNothing);

    // Both are queued now, so nothing is left to send.
    final button = tester.widget<OutlinedButton>(
      _key('score-mark-all-official'),
    );
    expect(button.onPressed, isNull);
  });

  testWidgets('a queued mark stays shown when the score read fails', (
    tester,
  ) async {
    final first = scoringAssignmentId(1, 1);
    final server = ScoringServer()
      ..seedPendingSubmission(first, _flight)
      ..queuePromotions.add(first);
    await pumpScoringPage(tester, server, round: 1, group: 1);
    server.failScoreReads = true;

    await tester.tap(_key('score-mark-official-${first.value}'));
    await tester.pumpAndSettle();

    expect(find.text(_l10n.scoreAdoptionWaiting), findsOneWidget);
    expect(
      find.textContaining('is queued and will be reviewed'),
      findsOneWidget,
    );
    final button = tester.widget<TextButton>(
      _key('score-mark-official-${first.value}'),
    );
    expect(button.onPressed, isNull);
  });

  testWidgets('Mark all keeps queued rows shown when the score read fails', (
    tester,
  ) async {
    final first = scoringAssignmentId(1, 1);
    final second = scoringAssignmentId(1, 2);
    final server = ScoringServer()
      ..seedPendingSubmission(first, _flight)
      ..seedPendingSubmission(second, _flight)
      ..queuePromotions.addAll([first, second]);
    await pumpScoringPage(tester, server, round: 1, group: 1);
    server.failScoreReads = true;

    await tester.tap(_key('score-mark-all-official'));
    await tester.pumpAndSettle();

    expect(find.text(_l10n.scoreAdoptionWaiting), findsNWidgets(2));
    expect(find.textContaining('2 rows are waiting to sync.'), findsOneWidget);
    final button = tester.widget<OutlinedButton>(
      _key('score-mark-all-official'),
    );
    expect(button.onPressed, isNull);
  });
}
