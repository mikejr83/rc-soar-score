import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soar_score_contest/l10n/app_localizations_en.dart';
import 'package:soar_score_contest/router.dart';
import 'package:soar_score_contest/services/scoring/scoring_place.dart';
import 'package:soar_score_core/soar_score_core.dart';

import 'support/shell_test_router.dart';

final l10n = AppLocalizationsEn();

void main() {
  final workspace = contestWorkspacePath(testContestId);

  testWidgets('a contest route shows the contest destinations with the '
      'workspace selected and no Create contest FAB', (tester) async {
    final router = buildShellTestRouter(initialLocation: workspace);
    addTearDown(router.dispose);
    await pumpShellRouter(tester, router);

    expect(find.text('Contest workspace content'), findsOneWidget);
    expect(railLabels(tester), [
      l10n.shellNavWorkspace,
      l10n.shellNavConfiguration,
      l10n.shellNavParticipants,
      l10n.shellNavMatrix,
      l10n.shellNavScoring,
      l10n.shellNavReports,
    ]);
    final rail = tester.widget<NavigationRail>(find.byType(NavigationRail));
    expect(rail.selectedIndex, 0);
    expect(find.byKey(const ValueKey('create-contest')), findsNothing);
  });

  testWidgets('the Contests crumb leaves the contest and restores the system '
      'destinations', (tester) async {
    final router = buildShellTestRouter(initialLocation: workspace);
    addTearDown(router.dispose);
    await pumpShellRouter(tester, router);

    await tester.tap(find.byKey(const ValueKey('breadcrumb-contests')));
    await tester.pumpAndSettle();

    expect(find.text('Home content'), findsOneWidget);
    expect(railLabels(tester), [
      l10n.shellNavContests,
      l10n.shellNavParticipants,
      l10n.shellNavRoles,
      l10n.shellNavLandings,
    ]);
  });

  group('the crumb of the round being scored', () {
    Future<void> pump(
      WidgetTester tester, {
      required double width,
      required ScoringPlace? place,
      String? path,
    }) async {
      tester.view
        ..physicalSize = Size(width, 900)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      ScoringPlace.current.value = place;
      addTearDown(() => ScoringPlace.current.value = null);
      final router = buildShellTestRouter(
        initialLocation: path ?? contestScoringPath(testContestId),
      );
      addTearDown(router.dispose);
      await pumpShellRouter(tester, router);
    }

    final place = ScoringPlace(
      round: 3,
      task: f3kTaskForCode('G'),
      groupName: 'Group B',
    );
    final crumb = find.byKey(const ValueKey('breadcrumb-place'));

    testWidgets('names the task when wide', (tester) async {
      await pump(tester, width: 1500, place: place);
      expect(
        tester.widget<Text>(crumb).data,
        'Round 3 · G: Five longest flights · Group B',
      );
    });

    testWidgets('keeps only the letter at medium width', (tester) async {
      await pump(tester, width: 1000, place: place);
      expect(tester.widget<Text>(crumb).data, 'Round 3 · G · Group B');
    });

    testWidgets('says when there is no task', (tester) async {
      await pump(
        tester,
        width: 1500,
        place: const ScoringPlace(round: 3, task: null, groupName: 'Group B'),
      );
      expect(
        tester.widget<Text>(crumb).data,
        'Round 3 · ${l10n.scorePickerNoTask} · Group B',
      );
    });

    testWidgets('is absent for other disciplines and pages', (tester) async {
      await pump(tester, width: 1500, place: null);
      expect(crumb, findsNothing);
      await pump(tester, width: 1500, place: place, path: workspace);
      expect(crumb, findsNothing);
    });
  });
}
