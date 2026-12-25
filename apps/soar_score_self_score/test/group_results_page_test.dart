import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soar_score_self_score/data/sample_data.dart';
import 'package:soar_score_self_score/data/sample_self_score_repository.dart';
import 'package:soar_score_self_score/data/self_score_scope.dart';
import 'package:soar_score_self_score/l10n/app_localization_delegates.dart';
import 'package:soar_score_self_score/models/group_result_row.dart';
import 'package:soar_score_self_score/models/group_results.dart';
import 'package:soar_score_self_score/pages/group_results_page.dart';
import 'package:soar_score_self_score/widgets/group_result_tile.dart';

/// An F3L group in which one landing earned no bonus.
class _NoBonusRepository extends SampleSelfScoreRepository {
  const _NoBonusRepository();

  @override
  Future<GroupResults> groupResults(
    String contestId,
    String pilotId,
    int round, {
    int? flight,
  }) async => const GroupResults(
    contestName: 'F3L Open',
    round: 4,
    group: 'A',
    latestRound: 4,
    rows: [
      GroupResultRow(
        name: 'Li Wei',
        kind: GroupRowKind.scored,
        time: '6:00',
        landing: 100,
        rawScore: '820',
        score: '1000',
      ),
      GroupResultRow(
        name: 'Tom Reid',
        kind: GroupRowKind.scored,
        time: '5:55',
        noLandingBonus: true,
        rawScore: '710',
        score: '866',
      ),
    ],
  );
}

Future<void> _pump(
  WidgetTester tester,
  Size size, {
  SampleSelfScoreRepository repository = const SampleSelfScoreRepository(),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    SelfScoreScope(
      repository: repository,
      child: const MaterialApp(
        localizationsDelegates: appLocalizationDelegates,
        home: GroupResultsPage(
          contestId: SampleData.contestId,
          pilotId: '12',
          roundId: '4',
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('every component gets its own column', (tester) async {
    await _pump(tester, const Size(800, 2400));
    for (final label in [
      'Pilot and flight',
      'Time',
      'Height',
      'Landing',
      'Raw',
      'Score',
    ]) {
      expect(find.text(label), findsOneWidget);
    }
    // No flight here has the flag, so its column is left out.
    expect(find.text('No bonus'), findsNothing);
    // Raw and score come from different server fields and can differ.
    expect(find.text('876'), findsOneWidget);
    expect(find.text('863'), findsOneWidget);
    // The landing column is the points awarded, not the label.
    expect(find.text('100'), findsOneWidget);
    expect(find.text('50'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the fixed table scrolls sideways on a phone', (tester) async {
    await _pump(tester, const Size(390, 844));
    // The page padding is 16 on each side.
    expect(GroupResultColumns.all(), greaterThan(390 - 32));
    expect(find.byType(SingleChildScrollView), findsOneWidget);
    // No overflow: the table scrolls instead of spilling off the screen.
    expect(tester.takeException(), isNull);
    // The pilot name still sits with the table.
    expect(find.text('Jane Smith'), findsOneWidget);
    expect(find.text('(you)'), findsOneWidget);
  });

  testWidgets('no landing bonus has its own column, ticked for its pilot', (
    tester,
  ) async {
    for (final size in [const Size(800, 2400), const Size(360, 740)]) {
      await _pump(tester, size, repository: const _NoBonusRepository());
      expect(find.text('No bonus'), findsOneWidget);
      final tick = find.bySemanticsLabel('No landing bonus');
      expect(tick, findsOneWidget);
      expect(
        find.descendant(
          of: find.widgetWithText(GroupResultTile, 'Tom Reid'),
          matching: find.byIcon(Icons.check),
        ),
        findsOneWidget,
      );
      expect(find.byIcon(Icons.check), findsOneWidget);
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('a row with no score shows no value and says so', (tester) async {
    await _pump(tester, const Size(800, 2400));
    expect(find.text('Kate Brooks'), findsOneWidget);
    expect(find.text('No score yet'), findsOneWidget);
    expect(find.text('Not in the standings for this round.'), findsOneWidget);
    // Every value cell of the unscored row is a dash.
    expect(find.text('–'), findsWidgets);
    expect(tester.takeException(), isNull);
  });
}
