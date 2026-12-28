import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soar_score_contest/l10n/app_localizations_en.dart';
import 'package:soar_score_contest/router.dart';
import 'package:soar_score_contest/services/new_contest/contest_draft_store.dart';
import 'package:soar_score_contest/services/new_contest/draw_settings.dart';

import '../support/matrix_test_support.dart';
import '../support/new_contest_test_support.dart';

/// The draw that `Create contest and draw matrix` starts on the matrix page.
void main() {
  final l10n = AppLocalizationsEn();
  const banner = ValueKey('banner-contest-saved');

  ContestDraftStore store() => ContestDraftStore()
    ..drawSuggestions[contestId] = const DrawSettings(groups: '2', rounds: '3')
    ..pendingDraws.add(contestId);

  MatrixServer server({int status = 200}) => MatrixServer(
    configuration: matrixConfiguration(),
    drawStatus: status,
    drawError: 'rejected',
  );

  testWidgets('draws without asking, then opens the workspace', (tester) async {
    final api = server();
    final drafts = store();
    final pumped = await pumpWizard(
      tester,
      respond: api.handle,
      store: drafts,
      initial: contestMatrixPath(matrixContestId),
    );

    expect(api.draws, hasLength(1));
    expect(api.draws.single['rounds'], 3);
    expect(api.draws.single['groups_per_round'], 2);
    expect(find.text('Draw the matrix?'), findsNothing);
    expect(pumped.router.state.uri.path, contestWorkspacePath(matrixContestId));
    expect(drafts.pendingDraws, isEmpty);
  });

  testWidgets('a failed draw stays on the matrix page and says the contest '
      'is saved', (tester) async {
    final api = server(status: 422);
    final pumped = await pumpWizard(
      tester,
      respond: api.handle,
      store: store(),
      initial: contestMatrixPath(matrixContestId),
    );

    expect(api.draws, hasLength(1));
    expect(pumped.router.state.uri.path, contestMatrixPath(matrixContestId));
    expect(find.byKey(banner), findsOneWidget);
    expect(find.text(l10n.matrixContestSavedBody), findsOneWidget);
    expect(
      tester
          .widget<TextField>(find.byKey(const ValueKey('draw-rounds')))
          .controller
          ?.text,
      '3',
    );
  });

  testWidgets('a matrix page opened without the wizard does not draw', (
    tester,
  ) async {
    final api = server();
    await pumpMatrixPage(tester, api);

    expect(api.draws, isEmpty);
    expect(find.byKey(banner), findsNothing);
  });
}
