import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soar_score_self_score/router.dart';

import '../support/director_api.dart';
import '../support/entry_form.dart';
import '../support/launch_app.dart';
import '../support/pilot_session.dart';
import 'journey.dart';
import 'phase_2_invitation.dart';

/// Phase 8: a helper acts for a pilot of their team. The helper opens their
/// own link (a guest link, no account), lands on the team page, opens a
/// pilot, enters a score for them, and the pilot sees who entered it.
Future<void> phase8Helper(
  WidgetTester tester,
  Journey journey,
  SeededContest contest,
) async {
  // The last two pilots are the helper's team. The one before the last
  // retired in phase 7 (entry is locked), so the last pilot is entered for:
  // the pilot's round 1 is already scored, so the helper enters their re-flight
  // (phase 6).
  final pilot = contest.pilotNames.last;
  final pilotId = contest.participations[pilot]!;
  await journey.phase(8, 'A helper enters a score for a pilot', () async {
    await journey.step('The helper link has no account to claim it', () async {
      await openPath(tester, invitationPath(contest.helperCredential));
      await pumpUntilFound(tester, find.text('Hello, $helperName'));
      expect(find.textContaining('helping your team'), findsOneWidget);
      expect(find.text('Sign in'), findsNothing);
      expect(find.text('Create account'), findsNothing);
    });
    await journey.step('Continue lands on the team page', () async {
      await tapVisible(tester, find.byKey(const Key('helper-continue')));
      final end = DateTime.now().add(const Duration(seconds: 30));
      while (!router.routeInformationProvider.value.uri.path.endsWith(
        '/team',
      )) {
        if (DateTime.now().isAfter(end)) fail('No team page: ${screenTexts()}');
        await tester.pump(const Duration(milliseconds: 200));
      }
    });
    await journey.step(
      'The team page lists the helper\'s team (#548)',
      () async {
        await pumpUntilFound(tester, find.text('Team overview'));
        // Nadia and Owen are Team B, the helper's team: only they are listed.
        final mate = contest.pilotNames[contest.pilotNames.length - 2];
        await pumpUntilFound(tester, find.text(pilot));
        expect(find.text(mate), findsOneWidget);
        expect(find.text(contest.pilotNames.first), findsNothing);
        expect(find.text('Team B'), findsWidgets);
        expect(find.textContaining('use entered scores'), findsOneWidget);
        // Standings of every team, the helper's own marked.
        await scrollTo(tester, find.text('Team standings'));
        expect(find.text('Team standings'), findsOneWidget);
      },
    );
    await journey.step(
      'A team pilot opens from the team page (#548)',
      () async {
        await tapVisible(tester, find.text(pilot));
        await pumpUntilFound(tester, find.text('2 rounds'));
        expect(
          find.textContaining('You are entering scores for $pilot'),
          findsOneWidget,
        );
      },
    );
    await journey.step(
      'A pilot of the team opens as the pilot\'s page',
      () async {
        await openPath(tester, pilotPath(contest.id, pilotId));
        await pumpUntilFound(tester, find.text('2 rounds'));
        expect(
          find.textContaining('You are entering scores for $pilot'),
          findsOneWidget,
        );
        expect(find.byTooltip('Back to pilots'), findsOneWidget);
        // A helper does not retire a pilot or copy the pilot's own link.
        expect(find.text('Retire pilot'), findsNothing);
        expect(find.widgetWithText(FilledButton, 'Results'), findsOneWidget);
      },
    );
    await journey.step(
      'The helper enters the open re-flight for the pilot',
      () async {
        await tapVisible(tester, find.text('Enter'));
        await pumpUntilFound(tester, find.text('Time flown'));
        // The entry is for the pilot, not for the helper.
        expect(find.textContaining(pilot), findsWidgets);
        await fillEntry(tester);
        await tapVisible(tester, find.text('Submit score'));
        await pumpUntilFound(tester, find.textContaining('Score: '));
        expect(find.textContaining('Entered by Helper'), findsOneWidget);
      },
    );
    await journey.step('The overview says the helper entered it', () async {
      await openPath(tester, pilotPath(contest.id, pilotId));
      await pumpUntilFound(tester, find.text('2 rounds'));
      // Round 1 (entered by the director) and the re-flight the helper entered.
      expect(find.text('Submitted'), findsNWidgets(2));
      expect(find.textContaining('Entered by Helper'), findsOneWidget);
    });
    await journey.step(
      'A pilot outside the helper\'s team is not found',
      () async {
        final outside = contest.participations[contest.pilotNames.first]!;
        await openPath(tester, pilotPath(contest.id, outside));
        await pumpUntilFound(
          tester,
          find.text('This page could not be found.'),
        );
        expect(find.text('2 rounds'), findsNothing);
      },
    );
    await journey.step('The pilot sees the helper\'s entry on their link', () async {
      await signInAs(tester, contest, pilot);
      // Round 1 (entered by the director) and the re-flight the helper entered.
      expect(find.text('Submitted'), findsNWidgets(2));
      expect(find.textContaining('Entered by Helper'), findsOneWidget);
    });
    await journey.step(
      'The first pilot is signed in again for phase 9',
      () async {
        await signInAs(tester, contest, contest.pilotNames[0]);
      },
    );
  });
}
