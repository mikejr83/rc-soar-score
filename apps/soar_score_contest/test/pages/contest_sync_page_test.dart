import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/testing.dart';
import 'package:http/http.dart' as http;
import 'package:soar_score_api/soar_score_api.dart';
import 'package:soar_score_contest/api_client_provider.dart';
import 'package:soar_score_contest/app_sync_provider.dart';
import 'package:soar_score_contest/l10n/app_localization_delegates.dart';
import 'package:soar_score_contest/l10n/app_localizations_en.dart';
import 'package:soar_score_contest/pages/contest/sync_page.dart';
import 'package:soar_score_contest/services/sync/app_sync_state.dart';
import 'package:soar_score_contest/services/sync/conflict_answer.dart';
import 'package:soar_score_contest/services/sync/open_conflict.dart';
import 'package:soar_score_contest/services/sync/refused_change.dart';
import 'package:soar_score_contest/services/sync/sync_problem.dart';
import 'package:soar_score_contest/services/sync/sync_scope_summary.dart';
import 'package:soar_score_core/soar_score_core.dart';

import '../support/fake_app_sync.dart';
import '../support/preferences_scope.dart';

const _contestId = '019c0000-0000-7000-8000-000000000020';
final _scope = ContestScopeKey(Id.parse(_contestId));
final l10n = AppLocalizationsEn();

Future<void> _pump(
  WidgetTester tester,
  FakeAppSync sync, {
  ApiClient? client,
}) async {
  await tester.pumpWidget(
    withPreferredZone(
      ApiClientInherited(
        client: client ?? ApiClient(baseUrl: Uri.parse('http://localhost')),
        child: AppSyncInherited(
          sync: sync,
          child: MaterialApp(
            localizationsDelegates: appLocalizationDelegates,
            supportedLocales: const [Locale('en')],
            home: const ContestSyncPage(contestId: _contestId),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

AppSyncState _state(SyncScopeSummary summary, {bool syncing = false}) =>
    AppSyncState(syncing: syncing, scopes: {_scope: summary});

void main() {
  conflictTests();

  testWidgets('asks the engine to read the contest and shows its numbers', (
    tester,
  ) async {
    final sync = FakeAppSync(
      state: _state(
        SyncScopeSummary(
          pendingChanges: 3,
          rejectedChanges: 1,
          conflicts: 2,
          lastSyncedAt: DateTime.utc(2026, 10, 13, 18, 30),
        ),
      ),
    );

    await _pump(tester, sync);

    expect(sync.refreshed, [_scope]);
    expect(find.text('10/13/2026 18:30 UTC'), findsOneWidget);
    expect(find.text('3'), findsOneWidget);
    expect(find.text('1'), findsOneWidget);
    expect(find.text('2'), findsOneWidget);
  });

  testWidgets('always shows the unrecoverable-changes warning', (tester) async {
    await _pump(tester, FakeAppSync(state: _state(const SyncScopeSummary())));

    expect(
      find.byKey(const ValueKey('sync-unrecoverable-warning')),
      findsOneWidget,
    );
  });

  testWidgets('names the problem and explains it', (tester) async {
    final sync = FakeAppSync(
      state: _state(const SyncScopeSummary(problem: SyncProblem.signInExpired)),
    );

    await _pump(tester, sync);

    expect(find.text('Sign in again'), findsOneWidget);
    expect(find.textContaining('Nothing on this device was lost'), findsOne);
  });

  testWidgets('Sync now syncs the contest', (tester) async {
    final sync = FakeAppSync(state: _state(const SyncScopeSummary()));
    await _pump(tester, sync);

    await tester.tap(find.byKey(const ValueKey('sync-now')));
    await tester.pump();

    expect(sync.synced, [_scope]);
  });

  testWidgets('Sync now is off while a sync runs', (tester) async {
    final sync = FakeAppSync(
      state: _state(const SyncScopeSummary(), syncing: true),
    );
    await tester.pumpWidget(
      AppSyncInherited(
        sync: sync,
        child: MaterialApp(
          localizationsDelegates: appLocalizationDelegates,
          supportedLocales: const [Locale('en')],
          home: const ContestSyncPage(contestId: _contestId),
        ),
      ),
    );
    await tester.pump();

    final button = tester.widget<ButtonStyleButton>(
      find.byKey(const ValueKey('sync-now')),
    );
    expect(button.onPressed, isNull);
  });

  testWidgets('a local-only contest says so and cannot sync', (tester) async {
    final sync = FakeAppSync(
      state: _state(const SyncScopeSummary(localOnly: true)),
    );

    await _pump(tester, sync);

    expect(find.byKey(const ValueKey('sync-local-only')), findsOneWidget);
    final button = tester.widget<ButtonStyleButton>(
      find.byKey(const ValueKey('sync-now')),
    );
    expect(button.onPressed, isNull);
  });

  testWidgets('lists the refused changes with their reasons', (tester) async {
    final sync =
        FakeAppSync(state: _state(const SyncScopeSummary(rejectedChanges: 1)))
          ..refused = [
            RefusedChange(
              entityType: 'OfficialScore',
              entityId: Id.parse('019c0000-0000-7000-8000-000000000031'),
              madeAt: DateTime.utc(2026, 10, 13, 17),
              reasonCode: 'locked',
            ),
          ];

    await _pump(tester, sync);

    expect(find.textContaining('OfficialScore'), findsOneWidget);
    expect(find.text('Locked.'), findsOneWidget);
  });

  testWidgets('Dismiss moves a refusal to the dismissed list', (tester) async {
    final mutationId = Id.create();
    final sync =
        FakeAppSync(state: _state(const SyncScopeSummary(rejectedChanges: 1)))
          ..refused = [
            RefusedChange(
              mutationId: mutationId,
              entityType: 'OfficialScore',
              entityId: Id.create(),
              madeAt: DateTime.utc(2026, 10, 13, 17),
              reasonCode: 'locked',
            ),
          ];
    await _pump(tester, sync);

    await tester.tap(
      find.byKey(ValueKey('refused-dismiss-${mutationId.value}')),
    );
    await tester.pumpAndSettle();

    expect(sync.dismissed, [
      {mutationId},
    ]);
    expect(find.text(l10n.syncRefusedDismissedTitle(1)), findsOneWidget);
    expect(find.byKey(const ValueKey('refused-dismiss-all')), findsNothing);
  });

  testWidgets('Dismiss all dismisses every open refusal', (tester) async {
    final first = Id.create();
    final second = Id.create();
    RefusedChange change(Id id, String code) => RefusedChange(
      mutationId: id,
      entityType: 'OfficialScore',
      entityId: Id.create(),
      madeAt: DateTime.utc(2026, 10, 13, 17),
      reasonCode: code,
    );
    final sync = FakeAppSync(
      state: _state(const SyncScopeSummary(rejectedChanges: 1)),
    )..refused = [change(first, 'locked'), change(second, 'unauthorized')];
    await _pump(tester, sync);
    // The final one sits under its own calm heading.
    expect(find.text(l10n.syncRefusedFinalHeading), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('refused-dismiss-all')));
    await tester.pumpAndSettle();

    expect(sync.dismissed, [
      {first, second},
    ]);
  });

  testWidgets('dismissed and replaced refusals sit in a collapsed list', (
    tester,
  ) async {
    final sync = FakeAppSync(state: _state(const SyncScopeSummary()))
      ..refused = [
        RefusedChange(
          mutationId: Id.create(),
          entityType: 'OfficialScore',
          entityId: Id.create(),
          madeAt: DateTime.utc(2026, 10, 13, 17),
          reasonCode: 'locked',
          acknowledgedAt: DateTime.utc(2026, 10, 14),
        ),
        RefusedChange(
          mutationId: Id.create(),
          entityType: 'Contest',
          entityId: Id.create(),
          madeAt: DateTime.utc(2026, 10, 13, 18),
          reasonCode: 'locked',
          moot: true,
        ),
      ];
    await _pump(tester, sync);

    expect(find.text(l10n.syncRefusedDismissedTitle(2)), findsOneWidget);
    expect(find.text(l10n.syncRefusedReplaced), findsNothing);
    await tester.tap(find.byKey(const ValueKey('refused-dismissed')));
    await tester.pumpAndSettle();
    expect(find.text(l10n.syncRefusedReplaced), findsOneWidget);
    expect(find.byKey(const ValueKey('refused-dismiss-all')), findsNothing);
  });

  testWidgets('reloads the list when one refusal replaces another', (
    tester,
  ) async {
    RefusedChange change(Id id) => RefusedChange(
      mutationId: id,
      entityType: 'OfficialScore',
      entityId: Id.create(),
      madeAt: DateTime.utc(2026, 10, 13, 17),
      reasonCode: 'locked',
    );
    final a = Id.create();
    final b = Id.create();
    final sync = FakeAppSync(
      state: _state(
        SyncScopeSummary(
          rejectedChanges: 1,
          lastSyncedAt: DateTime.utc(2026, 10, 13, 18),
        ),
      ),
    )..refused = [change(a)];
    await _pump(tester, sync);
    expect(find.byKey(ValueKey('refused-dismiss-${a.value}')), findsOneWidget);

    // One push accepted a correction for A and refused B: same counts.
    sync.refused = [change(b)];
    sync.state = _state(
      SyncScopeSummary(
        rejectedChanges: 1,
        lastSyncedAt: DateTime.utc(2026, 10, 13, 19),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(ValueKey('refused-dismiss-${a.value}')), findsNothing);
    expect(find.byKey(ValueKey('refused-dismiss-${b.value}')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('refused-dismiss-all')));
    await tester.pumpAndSettle();
    expect(sync.dismissed, [
      {b},
    ]);
  });

  testWidgets('a dismissal that finishes after leaving the page is harmless', (
    tester,
  ) async {
    final id = Id.create();
    final gate = Completer<void>();
    final sync =
        FakeAppSync(state: _state(const SyncScopeSummary(rejectedChanges: 1)))
          ..dismissGate = gate.future
          ..refused = [
            RefusedChange(
              mutationId: id,
              entityType: 'OfficialScore',
              entityId: Id.create(),
              madeAt: DateTime.utc(2026, 10, 13, 17),
              reasonCode: 'locked',
            ),
          ];
    await _pump(tester, sync);

    await tester.tap(find.byKey(ValueKey('refused-dismiss-${id.value}')));
    await tester.pump();
    await tester.pumpWidget(const SizedBox());
    gate.complete();
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });

  testWidgets('a dismissal refused because the session changed is quiet', (
    tester,
  ) async {
    final id = Id.create();
    final sync =
        FakeAppSync(state: _state(const SyncScopeSummary(rejectedChanges: 1)))
          ..dismissError = ApiNetworkError(
            'session changed',
            requestUri: Uri.parse('http://localhost'),
          )
          ..refused = [
            RefusedChange(
              mutationId: id,
              entityType: 'OfficialScore',
              entityId: Id.create(),
              madeAt: DateTime.utc(2026, 10, 13, 17),
              reasonCode: 'locked',
            ),
          ];
    await _pump(tester, sync);

    await tester.tap(find.byKey(ValueKey('refused-dismiss-${id.value}')));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    // Nothing was dismissed, so the refusal is still listed.
    expect(find.byKey(ValueKey('refused-dismiss-${id.value}')), findsOneWidget);
  });

  testWidgets('a refused discard shows the service reason', (tester) async {
    final sync =
        FakeAppSync(state: _state(const SyncScopeSummary(rejectedChanges: 1)))
          ..refused = [
            RefusedChange(
              entityType: discardReceiptEntityType,
              entityId: Id.create(),
              madeAt: DateTime.utc(2026),
              reasonCode: 'score_locked',
              message: 'The score is locked.',
            ),
          ];
    await _pump(tester, sync);
    expect(find.text('The score is locked.'), findsOneWidget);
    expect(find.text(l10n.scoreDiscardFailed), findsNothing);
  });

  testWidgets('a build without sync says it is not used', (tester) async {
    await _pump(tester, FakeAppSync(available: false));

    expect(find.textContaining('only used in the Windows app'), findsOne);
    expect(find.byKey(const ValueKey('sync-now')), findsNothing);
  });
}

OpenConflict _conflict() => OpenConflict(
  id: Id.parse('019c0000-0000-7000-8000-000000000030'),
  entityType: 'OfficialScore',
  entityId: Id.parse('019c0000-0000-7000-8000-000000000031'),
  createdAt: DateTime.utc(2026, 10, 13, 18),
  reasonCode: 'stale_base',
  acceptedPayload: {'time_flown': 540},
  competingPayload: {'time_flown': 545},
);

void conflictTests() {
  testWidgets('a malformed discard conflict reports an error', (tester) async {
    final conflict = OpenConflict(
      id: Id.create(),
      entityType: discardReceiptEntityType,
      entityId: Id.create(),
      createdAt: DateTime.utc(2026),
      acceptedPayload: const {},
    );
    final sync = FakeAppSync(
      state: _state(const SyncScopeSummary(conflicts: 1)),
    )..conflicts = [conflict];
    await _pump(tester, sync);
    await tester.tap(find.byKey(ValueKey('conflict-review-${conflict.id}')));
    await tester.pumpAndSettle();
    expect(find.text(l10n.discardRecoveryFailed), findsOneWidget);
  });
  testWidgets('discard recovery asks before cancelling an unfinished entry', (
    tester,
  ) async {
    var calls = 0;
    final client = ApiClient(
      baseUrl: Uri.parse('http://localhost'),
      httpClient: MockClient((request) async {
        calls++;
        return http.Response('', 500);
      }),
    );
    final conflict = OpenConflict(
      id: Id.create(),
      entityType: 'ScoreDiscard',
      entityId: Id.create(),
      createdAt: DateTime.utc(2026),
      acceptedPayload: {
        'assignment_id': Id.create().value,
        'expected_score_revision': 1,
        'pending_score_write_ids': ['attempt:one'],
      },
    );
    final sync = FakeAppSync(
      state: _state(const SyncScopeSummary(conflicts: 1)),
    )..conflicts = [conflict];
    await _pump(tester, sync, client: client);
    await tester.tap(find.byKey(ValueKey('conflict-review-${conflict.id}')));
    await tester.pumpAndSettle();
    expect(find.text(l10n.discardRecoveryMessage), findsOneWidget);
    await tester.tap(find.text(l10n.syncDecideLater));
    await tester.pumpAndSettle();
    expect(calls, 0);
    expect(sync.conflicts, contains(conflict));
  });

  testWidgets('lists each open conflict and opens its comparison', (
    tester,
  ) async {
    final conflict = _conflict();
    final sync = FakeAppSync(
      state: _state(const SyncScopeSummary(conflicts: 1)),
    )..conflicts = [conflict];

    await _pump(tester, sync);

    expect(
      find.text('OfficialScore, found 10/13/2026 18:00 UTC'),
      findsOneWidget,
    );
    await tester.tap(find.byKey(ValueKey('conflict-review-${conflict.id}')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('conflict-comparison')), findsOneWidget);
  });

  testWidgets('a decision goes to the sync with the conflict and choice', (
    tester,
  ) async {
    final conflict = _conflict();
    final sync = FakeAppSync(
      state: _state(const SyncScopeSummary(conflicts: 1)),
    )..conflicts = [conflict];

    await _pump(tester, sync);
    await tester.tap(find.byKey(ValueKey('conflict-review-${conflict.id}')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('conflict-take-competing')));
    await tester.pumpAndSettle();

    expect(sync.resolutions.single.conflict, conflict);
    expect(
      sync.resolutions.single.choice,
      ConflictResolutionChoice.tookCompeting,
    );
    expect(find.byKey(const ValueKey('conflict-dialog')), findsNothing);
  });

  testWidgets('a decided conflict leaves the list even if the store still has '
      'it, and a failed follow-up sync is explained', (tester) async {
    final conflict = _conflict();
    final sync =
        FakeAppSync(state: _state(const SyncScopeSummary(conflicts: 1)))
          ..conflicts = [conflict]
          ..answer = const ConflictAnswer.resolved(
            refreshProblem: SyncProblem.offline,
          );

    await _pump(tester, sync);
    await tester.tap(find.byKey(ValueKey('conflict-review-${conflict.id}')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('conflict-keep-accepted')));
    await tester.pumpAndSettle();

    expect(
      find.byKey(ValueKey('conflict-review-${conflict.id}')),
      findsNothing,
    );
    expect(find.textContaining('The sync that follows failed'), findsOneWidget);
  });

  testWidgets('a second tap on Review does not stack another dialog', (
    tester,
  ) async {
    final conflict = _conflict();
    final sync = FakeAppSync(
      state: _state(const SyncScopeSummary(conflicts: 1)),
    )..conflicts = [conflict];

    await _pump(tester, sync);
    final review = find.byKey(ValueKey('conflict-review-${conflict.id}'));
    // The second tap lands on the button before the first dialog is built.
    await tester.tap(review);
    await tester.tap(review, warnIfMissed: false);
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('conflict-dialog')), findsOneWidget);
  });

  testWidgets('says so when nothing waits for a decision', (tester) async {
    await _pump(tester, FakeAppSync(state: _state(const SyncScopeSummary())));

    expect(find.text(l10n.syncConflictsNone), findsOneWidget);
  });
}
