import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soar_score_self_score/data/sample_data.dart';
import 'package:soar_score_self_score/data/sample_self_score_repository.dart';
import 'package:soar_score_self_score/data/self_score_scope.dart';
import 'package:soar_score_self_score/l10n/app_localization_delegates.dart';
import 'package:soar_score_self_score/models/results_snapshot.dart';
import 'package:soar_score_self_score/models/results_view.dart';
import 'package:soar_score_self_score/pages/results_page.dart';

class _Repository extends SampleSelfScoreRepository {
  const _Repository({required this.pending});

  final bool pending;

  @override
  Future<ResultsView> results(String contestId, {int? asOfRound}) async {
    final data = await super.results(contestId, asOfRound: asOfRound);
    return ResultsView(
      contestName: data.contestName,
      latestRound: data.latestRound,
      heldRound: data.heldRound,
      preliminary: data.preliminary,
      policy: data.policy,
      snapshot: ResultsSnapshot(
        round: data.snapshot.round,
        ordinal: data.snapshot.ordinal,
        score: data.snapshot.score,
        teams: data.snapshot.teams,
        pilots: [
          for (final (i, line) in data.snapshot.pilots.indexed)
            StandingLine(
              place: line.place,
              name: line.name,
              score: line.score,
              isYou: line.isYou,
              tied: line.tied,
              reviewPending: pending && i == 1,
            ),
        ],
      ),
    );
  }
}

Future<void> _pump(WidgetTester tester, {required bool pending}) async {
  tester.view.physicalSize = const Size(800, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    SelfScoreScope(
      repository: _Repository(pending: pending),
      child: const MaterialApp(
        localizationsDelegates: appLocalizationDelegates,
        home: ResultsPage(contestId: SampleData.contestId),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('a pilot with a score under review is marked in the standings', (
    tester,
  ) async {
    await _pump(tester, pending: true);
    expect(find.text('Review pending'), findsOneWidget);
    expect(
      find.textContaining('A pilot marked Review pending'),
      findsOneWidget,
    );
  });

  testWidgets('no marker or legend without a pending review', (tester) async {
    await _pump(tester, pending: false);
    expect(find.text('Review pending'), findsNothing);
    expect(find.textContaining('A pilot marked Review pending'), findsNothing);
  });
}
