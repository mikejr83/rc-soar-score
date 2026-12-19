import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soar_score_self_score/router.dart';

import '../support/director_api.dart';
import '../support/entry_form.dart';
import '../support/launch_app.dart';
import '../support/pilot_session.dart';
import 'journey.dart';
import 'phase_2_invitation.dart';

/// Phase 5: the director's official score wins over a pilot's own, whether
/// the pilot had already submitted or was still typing.
///
/// Leaves the first pilot signed in and returns their pilot id.
Future<String> phase5Director(
  WidgetTester tester,
  Journey journey,
  SeededContest contest,
  String secondPilotId,
) async {
  final first = contest.pilotNames[0];
  final second = contest.pilotNames[1];
  var firstPilotId = '';
  await journey.phase(5, 'The director scores too', () async {
    await journey.step('A score is entered while the form is open', () async {
      await openPath(tester, scoreEntryPath(contest.id, secondPilotId, '1'));
      await pumpUntilFound(tester, find.text('Time flown'));
      await fillEntry(tester);
      // The director's 8:20 lands before the pilot sends their 9:00.
      await contest.scoreAsDirector(second, 1, timeFlown: 500);
    });
    await journey.step(
      'The pilot\'s late submit does not replace it',
      () async {
        await tapVisible(tester, find.text('Submit score'));
        await pumpUntilFound(
          tester,
          find.textContaining('already has a score'),
        );
        expect(find.textContaining('stored score stands'), findsOneWidget);
        // The stored score is still the director's 8:20, read fresh.
        await openPath(
          tester,
          groupResultsPath(contest.id, secondPilotId, '1'),
        );
        await pumpUntilFound(tester, find.text('(you)'));
        expect(find.textContaining('8:20'), findsWidgets);
        expect(find.textContaining('9:00'), findsNothing);
      },
    );
    await journey.step('The overview shows the director\'s entry', () async {
      await openPath(tester, pilotPath(contest.id, secondPilotId));
      await pumpUntilFound(tester, find.text('2 rounds'));
      expect(find.textContaining('Entered by Director'), findsOneWidget);
    });
    await journey.step('A pilot asks the director to review a score', () async {
      firstPilotId = await signInAs(tester, contest, first);
      // The director locks the score first (#1213): the pilot can still ask,
      // and the page says the director will see the request.
      await contest.scoreLock(first, 1, lock: true);
      await openPath(tester, scoreEntryPath(contest.id, firstPilotId, '1'));
      await pumpUntilFound(tester, find.text('Time flown'));
      // The form builds its rows lazily, so the review card below the score
      // exists only once it is scrolled to.
      await _scrollToCard(tester, find.text('Request review'));
      expect(
        find.textContaining('This score is locked. You can still ask'),
        findsOneWidget,
      );
      await tapVisible(tester, find.text('Request review'));
      await pumpUntilFound(tester, find.text('Request a review'));
      expect(
        find.textContaining('This score is locked. You can still ask'),
        findsOneWidget,
      );
      // The form starts from the stored 9:00, and sending waits for a change.
      expect(
        tester
            .widget<TextField>(await fieldFor(tester, 'Time flown'))
            .controller!
            .text,
        '900',
      );
      expect(find.text('Changed'), findsNothing);
      await scrollTo(tester, find.text('Send review request'));
      expect(
        tester
            .widget<FilledButton>(
              find.widgetWithText(FilledButton, 'Send review request'),
            )
            .onPressed,
        isNull,
      );
      await tester.enterText(await fieldFor(tester, 'Time flown'), '930');
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('Changed'), findsOneWidget);
      await scrollTo(tester, find.text('Message to the director (optional)'));
      await tester.enterText(
        find.byType(TextField).last,
        'The timer started late',
      );
      await tester.pump(const Duration(milliseconds: 300));
      await scrollTo(tester, find.text('Send review request'));
      await tapVisible(tester, find.text('Send review request'));
      // Read-only again, with the request waiting and the change marked.
      await pumpUntilFound(tester, find.text('Review requested'));
      expect(find.text('Changed'), findsOneWidget);
      expect(find.text('Send review request'), findsNothing);
      await scrollTo(tester, find.text('Message to the director (optional)'));
      expect(
        tester.widget<TextField>(find.byType(TextField).last).controller!.text,
        'The timer started late',
      );
    });
    await journey.step(
      'The pending review shows on the score and group',
      () async {
        await openPath(tester, scoreEntryPath(contest.id, firstPilotId, '1'));
        await pumpUntilFound(tester, find.text('Time flown'));
        await _scrollToCard(tester, find.text('View review request'));
        expect(find.text('Review requested'), findsOneWidget);
        expect(find.text('Request review'), findsNothing);
        // The group still lists the score as entered, held by the review.
        await openPath(tester, groupResultsPath(contest.id, firstPilotId, '1'));
        await pumpUntilFound(tester, find.text('(you)'));
        expect(find.text('Pending review'), findsWidgets);
        expect(find.textContaining('9:00'), findsWidgets);
        await openPath(tester, resultsPath(contest.id));
        await pumpUntilFound(tester, find.text('Review pending'));
      },
    );
    await journey.step('An official score replaces a submitted one', () async {
      // The director unlocks the score to enter over it.
      await contest.scoreLock(first, 1, lock: false);
      await contest.scoreAsDirector(
        first,
        1,
        timeFlown: 500,
        baseRevision: 1,
        mutation: 'director-over',
      );
      await openPath(tester, groupResultsPath(contest.id, firstPilotId, '1'));
      await pumpUntilFound(tester, find.text('(you)'));
      expect(find.textContaining('8:20'), findsWidgets);
      expect(find.textContaining('9:00'), findsNothing);
    });
    await journey.step(
      'The director\'s score closes the open review',
      () async {
        await openPath(tester, reviewPath(contest.id, firstPilotId, '1'));
        await pumpUntilFound(tester, find.text('Review closed'));
        expect(find.text('Send review request'), findsNothing);
        await openPath(tester, scoreEntryPath(contest.id, firstPilotId, '1'));
        await pumpUntilFound(tester, find.text('Time flown'));
        await _scrollToCard(tester, find.text('View review request'));
        expect(find.text('Review closed'), findsOneWidget);
        expect(find.text('Request review'), findsNothing);
      },
    );
  });
  return firstPilotId;
}

/// Scrolls the score page down to the review card. The page builds its rows
/// lazily, and the card loads its state only once built, so it appears after
/// the scroll reaches it.
Future<void> _scrollToCard(WidgetTester tester, Finder card) async {
  await tester.dragUntilVisible(
    card,
    find.byType(ListView).first,
    const Offset(0, -300),
    maxIteration: 40,
    duration: const Duration(milliseconds: 100),
  );
  await tester.pump(const Duration(milliseconds: 200));
}
