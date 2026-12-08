import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soar_score_self_score/router.dart';

import '../support/director_api.dart';
import '../support/entry_form.dart';
import '../support/launch_app.dart';
import '../support/pilot_session.dart';
import 'journey.dart';
import 'phase_2_invitation.dart';

/// Phase 7: a pilot with an entry retires. The dialog names the round the
/// retirement starts at before anything is sent, and afterwards entry is
/// locked while the earlier score and the results still read.
///
/// Uses the third pilot, so the other phases keep their pilots, and leaves
/// the first pilot signed in as phase 6 did.
Future<void> phase7Retirement(
  WidgetTester tester,
  Journey journey,
  SeededContest contest,
) async {
  final pilot = contest.pilotNames[2];
  var pilotId = '';
  await journey.phase(7, 'A pilot retires', () async {
    await journey.step('The pilot enters round 1', () async {
      pilotId = await signInAs(tester, contest, pilot);
      await tapVisible(tester, find.text('Enter'));
      await pumpUntilFound(tester, find.text('Time flown'));
      await fillEntry(tester);
      await tapVisible(tester, find.text('Submit score'));
      await pumpUntilFound(tester, find.textContaining('Score: '));
    });
    await journey.step(
      'The dialog names the round before confirming',
      () async {
        await openPath(tester, pilotPath(contest.id, pilotId));
        await pumpUntilFound(tester, find.text('2 rounds'));
        await tapVisible(
          tester,
          find.widgetWithText(OutlinedButton, 'Retire pilot'),
        );
        await pumpUntilFound(
          tester,
          find.textContaining('Your retirement starts at round 2.'),
        );
        expect(
          find.textContaining('scores up to round 1 stay and count'),
          findsOneWidget,
        );
        expect(find.textContaining('Entry will be locked'), findsOneWidget);
      },
    );
    await journey.step('Cancel leaves the pilot as they were', () async {
      await tapVisible(tester, find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(find.text('Retire from this contest?'), findsNothing);
      expect(find.textContaining('Retired from round'), findsNothing);
      expect(find.widgetWithText(OutlinedButton, 'Retire pilot'), findsOne);
    });
    await journey.step('Confirming retires from that round', () async {
      await tapVisible(
        tester,
        find.widgetWithText(OutlinedButton, 'Retire pilot'),
      );
      await pumpUntilFound(
        tester,
        find.textContaining('Your retirement starts at round 2.'),
      );
      await tapVisible(tester, find.widgetWithText(FilledButton, 'Retire'));
      await pumpUntilFound(tester, find.text('Retired from round 2'));
      expect(find.widgetWithText(OutlinedButton, 'Retire pilot'), findsNothing);
    });
    await journey.step('Entry is locked and the earlier score stays', () async {
      // Leave and come back, so the overview asks the API again.
      await openPath(tester, resultsPath(contest.id, asOfRound: 1));
      await pumpUntilFound(tester, find.text('Place'));
      await openPath(tester, pilotPath(contest.id, pilotId));
      await pumpUntilFound(tester, find.text('Retired from round 2'));
      expect(find.text('Enter'), findsNothing);
      expect(find.text('You retired from this round.'), findsOneWidget);
      expect(find.text('Submitted'), findsOneWidget);
    });
    await journey.step('Results still read', () async {
      await openPath(tester, groupResultsPath(contest.id, pilotId, '1'));
      await pumpUntilFound(tester, find.text('(you)'));
    });
    await journey.step('The retired state survives a new session', () async {
      // A fresh session from the link still reads as retired.
      await signInAs(tester, contest, pilot);
      expect(find.text('Retired from round 2'), findsOneWidget);
    });
    await journey.step('The first pilot is signed in again', () async {
      // The completion phase goes on as the first pilot.
      await signInAs(tester, contest, contest.pilotNames[0]);
    });
  });
}
