import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:soar_score_contest/l10n/app_localizations_en.dart';
import 'package:soar_score_contest/router.dart';
import 'package:soar_score_contest/services/exchange/contest_exchange.dart';
import 'package:soar_score_contest/services/sync/app_sync_state.dart';
import 'package:soar_score_contest/services/sync/sync_problem.dart';
import 'package:soar_score_contest/services/sync/sync_scope_summary.dart';
import 'package:soar_score_contest/services/workspace/attention/needs_attention.dart';
import 'package:soar_score_core/soar_score_core.dart';

import '../../../support/fake_app_sync.dart';
import '../../../support/matrix_test_support.dart';
import '../../../support/next_step_widget_support.dart';
import '../../../support/workspace_facts_support.dart';

Map<String, Object?> _review(CurrentMatrix matrix, {required int round}) => {
  'id': '019c0000-0000-7000-8000-0000000009${round.toString().padLeft(2, '0')}',
  'assignment_id': matrix.assignments.first.id.value,
  'round': round,
  'group': 1,
  'flight': 1,
  'pilot_number': 7,
  'requested_by': 'pilot',
  'requested_at': '2026-10-17T15:00:00.000Z',
  'message': null,
  'proposed_components': <String, Object?>{},
  'current_components': <String, Object?>{},
  'score_revision': 1,
  'base_score_revision': 1,
  'stale': false,
};

WorkspaceServer _server(
  Map<(int, int), DateTime> scored, {
  LifecycleState state = LifecycleState.running,
  int scoresStatus = 200,
  List<int> reviewRounds = const [],
  int reviewsStatus = 200,
}) {
  final matrix = drawnMatrix();
  return WorkspaceServer(
    state: state,
    configuration: matrixConfiguration(),
    matrix: matrix,
    scores: scoresFor(matrix, scored),
    scoresStatus: scoresStatus,
    reviews: [for (final round in reviewRounds) _review(matrix, round: round)],
    reviewsStatus: reviewsStatus,
  );
}

/// An exchange that only knows which contests are inspection copies.
class _InspectionExchange implements ContestExchange {
  _InspectionExchange(this.ids);

  final Set<String> ids;

  @override
  Future<Set<Id>> inspectionContests() async => {
    for (final id in ids) Id.parse(id),
  };

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

final _scope = ContestScopeKey(contestId);
final _syncedAt = DateTime.utc(2026, 10, 17, 15);

void main() {
  testWidgets('a running contest lists the missing scores', (tester) async {
    await pumpWorkspace(
      tester,
      _server({(1, 1): at(0), (1, 2): at(1), (2, 1): at(10)}),
    );

    expect(find.byKey(const ValueKey('attention-card')), findsOneWidget);
    expect(find.text('2 scores missing in finished round'), findsOneWidget);
    expect(find.text('Round 1: 2'), findsOneWidget);
  });

  testWidgets('the link opens Scoring at the first round with gaps', (
    tester,
  ) async {
    await pumpWorkspace(
      tester,
      _server({(1, 1): at(0), (1, 2): at(1), (2, 1): at(10)}),
    );

    await tester.tap(
      find.byKey(const ValueKey('attention-link-missingScores')),
    );
    await tester.pumpAndSettle();

    expect(find.text('Scoring stub'), findsOneWidget);
    final router = GoRouter.of(tester.element(find.text('Scoring stub')));
    expect(
      router.state.uri.toString(),
      contestScoringPath(matrixContestId, round: 1),
    );
  });

  testWidgets('a running contest with nothing missing is all clear', (
    tester,
  ) async {
    await pumpWorkspace(tester, _server({(1, 1): at(0)}));

    expect(find.text('Nothing needs attention'), findsOneWidget);
  });

  testWidgets('a known clean sync widens the empty state', (tester) async {
    final sync = FakeAppSync(
      state: AppSyncState(
        scopes: {_scope: SyncScopeSummary(lastSyncedAt: _syncedAt)},
      ),
    );
    await pumpWorkspace(tester, _server({(1, 1): at(0)}), sync: sync);

    expect(
      find.text(AppLocalizationsEn().workspaceAttentionEmptySynced),
      findsOneWidget,
    );
    expect(
      find.text(AppLocalizationsEn().workspaceAttentionEmptyText),
      findsNothing,
    );
  });

  testWidgets('an unknown sync does not claim the sync', (tester) async {
    await pumpWorkspace(tester, _server({(1, 1): at(0)}));

    expect(
      find.text(AppLocalizationsEn().workspaceAttentionEmptyText),
      findsOneWidget,
    );
    expect(
      find.text(AppLocalizationsEn().workspaceAttentionEmptySynced),
      findsNothing,
    );
  });

  testWidgets('pending changes do not claim the sync', (tester) async {
    final sync = FakeAppSync(
      state: AppSyncState(
        scopes: {
          _scope: SyncScopeSummary(lastSyncedAt: _syncedAt, pendingChanges: 2),
        },
      ),
    );
    await pumpWorkspace(tester, _server({(1, 1): at(0)}), sync: sync);

    expect(
      find.text(AppLocalizationsEn().workspaceAttentionEmptyText),
      findsOneWidget,
    );
    expect(
      find.text(AppLocalizationsEn().workspaceAttentionEmptySynced),
      findsNothing,
    );
  });

  testWidgets('an offline sync does not claim the sync', (tester) async {
    final sync = FakeAppSync(
      state: AppSyncState(
        scopes: {
          _scope: SyncScopeSummary(
            lastSyncedAt: _syncedAt,
            problem: SyncProblem.offline,
          ),
        },
      ),
    );
    await pumpWorkspace(tester, _server({(1, 1): at(0)}), sync: sync);

    expect(
      find.text(AppLocalizationsEn().workspaceAttentionEmptyText),
      findsOneWidget,
    );
    expect(
      find.text(AppLocalizationsEn().workspaceAttentionEmptySynced),
      findsNothing,
    );
  });

  testWidgets('a refused change shows as a row that opens the sync details', (
    tester,
  ) async {
    final sync = FakeAppSync(
      state: AppSyncState(
        scopes: {
          _scope: SyncScopeSummary(lastSyncedAt: _syncedAt, rejectedChanges: 1),
        },
      ),
    );
    await pumpWorkspace(tester, _server({(1, 1): at(0)}), sync: sync);

    expect(find.text('1 change was refused by the service'), findsOneWidget);
    expect(find.text('Nothing needs attention'), findsNothing);

    await tester.tap(find.byKey(const ValueKey('attention-link-rejectedSync')));
    await tester.pumpAndSettle();

    expect(find.text('Sync stub'), findsOneWidget);
    final router = GoRouter.of(tester.element(find.text('Sync stub')));
    expect(router.state.uri.toString(), contestSyncPath(matrixContestId));
  });

  testWidgets('an open review request is listed and the link opens Scoring', (
    tester,
  ) async {
    await pumpWorkspace(tester, _server({(1, 1): at(0)}, reviewRounds: [2]));

    expect(find.text('1 review request is open'), findsOneWidget);
    expect(find.text('Nothing needs attention'), findsNothing);

    await tester.tap(
      find.byKey(const ValueKey('attention-link-reviewRequests')),
    );
    await tester.pumpAndSettle();

    final router = GoRouter.of(tester.element(find.text('Scoring stub')));
    expect(
      router.state.uri.toString(),
      contestScoringPath(matrixContestId, round: 2),
    );
  });

  testWidgets('an unreadable review list does not read as all clear', (
    tester,
  ) async {
    await pumpWorkspace(tester, _server({(1, 1): at(0)}, reviewsStatus: 500));

    expect(find.text('Nothing needs attention'), findsNothing);
    expect(find.text(NeedsAttention.incompleteText), findsWidgets);
  });

  for (final (status, clear) in [
    (200, true),
    (404, true),
    (401, false),
    (500, false),
  ]) {
    testWidgets('a $status review read '
        '${clear ? 'is all clear' : 'is unavailable with Retry'}', (
      tester,
    ) async {
      await pumpWorkspace(
        tester,
        _server({(1, 1): at(0)}, reviewsStatus: status),
      );

      expect(
        find.text('Nothing needs attention'),
        clear ? findsOneWidget : findsNothing,
      );
      expect(
        find.byKey(const ValueKey('attention-retry')),
        clear ? findsNothing : findsWidgets,
      );
    });
  }

  testWidgets('Retry after a failed review read shows the pending review', (
    tester,
  ) async {
    final server = _server({(1, 1): at(0)}, reviewsStatus: 401);
    await pumpWorkspace(tester, server);
    expect(find.text('Nothing needs attention'), findsNothing);

    server.reviewsStatus = 200;
    server.reviews = [_review(drawnMatrix(), round: 2)];
    await tester.tap(find.byKey(const ValueKey('attention-retry')).first);
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(const ValueKey('attention-link-reviewRequests')),
    );
    await tester.pumpAndSettle();

    final router = GoRouter.of(tester.element(find.text('Scoring stub')));
    expect(
      router.state.uri.toString(),
      contestScoringPath(matrixContestId, round: 2),
    );
  });

  testWidgets('an inspection copy shows no live review row', (tester) async {
    ContestExchange.current = _InspectionExchange({matrixContestId});
    addTearDown(() => ContestExchange.current = null);

    await pumpWorkspace(tester, _server({(1, 1): at(0)}, reviewRounds: [2]));

    expect(
      find.byKey(const ValueKey('attention-link-reviewRequests')),
      findsNothing,
    );
  });

  testWidgets('unavailable scores do not read as all clear', (tester) async {
    await pumpWorkspace(tester, _server(const {}, scoresStatus: 500));

    expect(find.text('Nothing needs attention'), findsNothing);
    expect(
      find.text('Needs attention could not be worked out'),
      findsOneWidget,
    );
  });

  testWidgets('a completed contest hides the card when nothing is missing', (
    tester,
  ) async {
    await pumpWorkspace(
      tester,
      _server({
        for (var r = 1; r <= 2; r++)
          for (var p = 1; p <= 4; p++) (r, p): at(r * 10 + p),
      }, state: LifecycleState.completed),
    );

    expect(find.byKey(const ValueKey('attention-card')), findsNothing);
    expect(find.byKey(const ValueKey('progress-card')), findsOneWidget);
  });

  testWidgets('a completed contest shows the card when scores are missing', (
    tester,
  ) async {
    await pumpWorkspace(
      tester,
      _server({
        (1, 1): at(0),
        (1, 2): at(1),
        (1, 3): at(2),
        (1, 4): at(3),
        (2, 1): at(10),
      }, state: LifecycleState.completed),
    );

    expect(find.byKey(const ValueKey('attention-card')), findsOneWidget);
    expect(find.text('3 scores missing in finished round'), findsOneWidget);
  });

  testWidgets('before running the list is not on the page', (tester) async {
    await pumpWorkspace(tester, _server(const {}, state: LifecycleState.ready));

    expect(find.byKey(const ValueKey('attention-card')), findsNothing);
  });
}
