import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:soar_score_self_score/data/sample_data.dart';
import 'package:soar_score_self_score/data/sample_self_score_repository.dart';
import 'package:soar_score_self_score/data/score_changes.dart';
import 'package:soar_score_self_score/data/self_score_scope.dart';
import 'package:soar_score_self_score/l10n/app_localization_delegates.dart';
import 'package:soar_score_self_score/models/entry_context.dart';
import 'package:soar_score_self_score/models/pilot_overview.dart';
import 'package:soar_score_self_score/models/pilot_round.dart';
import 'package:soar_score_self_score/models/score_review.dart';
import 'package:soar_score_self_score/models/score_submission.dart';
import 'package:soar_score_self_score/pages/group_results_page.dart';
import 'package:soar_score_self_score/pages/pilot_overview_page.dart';
import 'package:soar_score_self_score/pages/score_entry_page.dart';
import 'package:soar_score_self_score/router.dart';
import 'package:soar_score_self_score/session/guest_session_scope.dart';
import 'package:soar_score_self_score/session/key_value_store.dart';
import 'package:soar_score_self_score/session/score_draft_store.dart';

/// Accepts the score, and from then on reports round 4 as submitted.
class _Repository extends SampleSelfScoreRepository {
  bool accepted = false;
  int overviewLoads = 0;

  /// How long the review card takes to load.
  Duration reviewDelay = Duration.zero;

  @override
  Future<ScoreReview> scoreReview(
    String contestId,
    String pilotId,
    int round, {
    int flight = 1,
  }) async {
    if (reviewDelay > Duration.zero) await Future<void>.delayed(reviewDelay);
    return const ScoreReview(scoreRevision: 1, components: {}, available: true);
  }

  @override
  Future<SubmitResult> submitScore(ScoreSubmission submission) async {
    accepted = true;
    return const ScoreAccepted(flightScore: '962.5');
  }

  /// Like the server: once the score is in, the flight opens read-only.
  @override
  Future<EntryContext> entryContext(
    String contestId,
    String pilotId,
    int round, {
    int? flight,
  }) async {
    final base = await super.entryContext(
      contestId,
      pilotId,
      round,
      flight: flight,
    );
    return EntryContext(
      pilotName: base.pilotName,
      pilotNumber: base.pilotNumber,
      round: base.round,
      roundCount: base.roundCount,
      group: base.group,
      lane: base.lane,
      landingTable: base.landingTable,
      matrixRevision: base.matrixRevision,
      alreadySubmitted: accepted && round == 4,
    );
  }

  @override
  Future<PilotOverview> pilotOverview(String contestId, String pilotId) async {
    overviewLoads++;
    final base = await super.pilotOverview(contestId, pilotId);
    return PilotOverview(
      contestName: base.contestName,
      teamName: base.teamName,
      pilotName: base.pilotName,
      pilotNumber: base.pilotNumber,
      rounds: [
        for (final round in base.rounds)
          if (accepted && round.number == 4)
            PilotRound(
              number: 4,
              group: round.group,
              lane: round.lane,
              status: PilotRoundStatus.submitted,
              enteredBy: 'you',
            )
          else
            round,
      ],
    );
  }
}

/// The app's nested routes, as in `router.dart`.
GoRouter _router() => GoRouter(
  initialLocation: pilotPath(SampleData.contestId, '12'),
  routes: [
    GoRoute(
      path: '/contests/:contestId/pilots/:pilotId',
      builder: (context, state) => PilotOverviewPage(
        contestId: state.pathParameters['contestId']!,
        pilotId: state.pathParameters['pilotId']!,
      ),
      routes: [
        GoRoute(
          path: 'rounds/:roundId',
          builder: (context, state) => ScoreEntryPage(
            contestId: state.pathParameters['contestId']!,
            pilotId: state.pathParameters['pilotId']!,
            roundId: state.pathParameters['roundId']!,
          ),
          routes: [
            GoRoute(
              path: 'group',
              builder: (context, state) => GroupResultsPage(
                contestId: state.pathParameters['contestId']!,
                pilotId: state.pathParameters['pilotId']!,
                roundId: state.pathParameters['roundId']!,
              ),
            ),
          ],
        ),
      ],
    ),
  ],
);

/// Opens round 4 and fills it in.
Future<_Repository> _fillRoundFour(WidgetTester tester) async {
  tester.view.physicalSize = const Size(800, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final repository = _Repository();
  await tester.pumpWidget(
    ScoreDraftScope(
      store: ScoreDraftStore(MemoryKeyValueStore()),
      child: SelfScoreScope(
        repository: repository,
        child: MaterialApp.router(
          localizationsDelegates: appLocalizationDelegates,
          routerConfig: _router(),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  expect(repository.overviewLoads, 1);

  await tester.tap(find.text('Enter'));
  await tester.pumpAndSettle();
  await tester.enterText(find.byType(TextField).at(0), '630.4');
  await tester.enterText(find.byType(TextField).at(1), '45');
  await tester.tap(find.text('Choose landing'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Good'));
  await tester.pumpAndSettle();
  return repository;
}

Future<_Repository> _submitRoundFour(WidgetTester tester) async {
  final repository = await _fillRoundFour(tester);
  await tester.tap(find.text('Submit score'));
  await tester.pumpAndSettle();
  expect(find.text('See group results'), findsOneWidget);
  return repository;
}

void main() {
  setUp(() => scoreChanges.value = 0);

  testWidgets(
    'See group results, back, and back again shows the round submitted',
    (tester) async {
      final repository = await _submitRoundFour(tester);

      await tester.tap(find.text('See group results'));
      await tester.pumpAndSettle();
      expect(find.byType(GroupResultsPage), findsOneWidget);

      // The group page's own back returns to the submitted entry form.
      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();
      expect(find.text('See group results'), findsOneWidget);

      await tester.tap(find.byTooltip('Back to pilot overview'));
      await tester.pumpAndSettle();
      expect(find.text('Enter'), findsNothing);
      expect(find.text('Submitted'), findsWidgets);
      // The first load, and one reload when the score was accepted.
      expect(repository.overviewLoads, 2);
    },
  );

  testWidgets('All rounds from the entry page shows the round submitted', (
    tester,
  ) async {
    final repository = await _submitRoundFour(tester);

    await tester.tap(find.textContaining('All rounds for'));
    await tester.pumpAndSettle();

    expect(find.text('Enter'), findsNothing);
    expect(repository.overviewLoads, 2);
  });

  testWidgets('the app bar back returns to an up-to-date overview', (
    tester,
  ) async {
    final repository = await _submitRoundFour(tester);

    await tester.tap(find.byTooltip('Back to pilot overview'));
    await tester.pumpAndSettle();

    expect(find.text('Enter'), findsNothing);
    expect(repository.overviewLoads, 2);
  });

  group('on a phone, when the review card loads late', () {
    final page = find.byType(Scrollable).first;
    Future<void> submit(WidgetTester tester) async {
      final repository = await _fillRoundFour(tester);
      repository.reviewDelay = const Duration(seconds: 2);
      tester.view.physicalSize = const Size(390, 700);
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('Submit score'),
        100,
        scrollable: page,
      );
      await tester.ensureVisible(find.text('Submit score'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Submit score'));
      // The page moves to the button while the card is still loading.
      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(find.text('See group results').hitTestable(), findsOneWidget);
      expect(find.text('Request review'), findsNothing);
    }

    testWidgets('See group results stays in view', (tester) async {
      await submit(tester);
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();
      expect(find.text('Request review'), findsOneWidget);
      expect(find.text('See group results').hitTestable(), findsOneWidget);
    });

    testWidgets('the page stays where the pilot scrolled to', (tester) async {
      await submit(tester);
      double offset() => tester.state<ScrollableState>(page).position.pixels;
      await tester.drag(page, const Offset(0, 60));
      await tester.pump();
      final before = offset();
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();
      expect(find.text('Request review'), findsOneWidget);
      expect(offset(), before);
    });
  });
}
