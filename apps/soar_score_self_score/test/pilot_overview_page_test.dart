import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soar_score_self_score/data/sample_data.dart';
import 'package:soar_score_self_score/data/sample_self_score_repository.dart';
import 'package:soar_score_self_score/data/score_changes.dart';
import 'package:soar_score_self_score/data/self_score_repository.dart';
import 'package:soar_score_self_score/data/self_score_scope.dart';
import 'package:soar_score_self_score/l10n/app_localization_delegates.dart';
import 'package:soar_score_self_score/models/guest_session.dart';
import 'package:soar_score_self_score/models/pilot_overview.dart';
import 'package:soar_score_self_score/models/pilot_retirement.dart';
import 'package:soar_score_self_score/models/pilot_round.dart';
import 'package:soar_score_self_score/pages/pilot_overview_page.dart';
import 'package:soar_score_self_score/session/guest_session_scope.dart';
import 'package:soar_score_self_score/session/guest_session_store.dart';

/// Counts loads and can drop the team.
class _CountingRepository extends SampleSelfScoreRepository {
  _CountingRepository({this.team = true});

  final bool team;
  int loads = 0;
  bool linkFails = false;
  PilotRetirement preview = const PilotRetirement(round: 4, roundCount: 8);
  Object? previewFails;
  Object? retireFails;
  int retired = 0;

  @override
  Future<PilotRetirement> retirementPreview() async {
    if (previewFails != null) throw previewFails!;
    return preview;
  }

  /// When set, `retire()` waits for it.
  Completer<void>? retireGate;

  @override
  Future<PilotRetirement> retire() async {
    await retireGate?.future;
    if (retireFails != null) throw retireFails!;
    retired++;
    return preview;
  }

  @override
  Future<String> invitationLink() async {
    if (linkFails) throw const SelfScoreLoadException('offline');
    return 'https://score.example/invitations/abc';
  }

  @override
  Future<PilotOverview> pilotOverview(String contestId, String pilotId) async {
    loads++;
    final base = await super.pilotOverview(contestId, pilotId);
    return PilotOverview(
      contestName: base.contestName,
      teamName: team ? base.teamName : null,
      pilotName: base.pilotName,
      pilotNumber: base.pilotNumber,
      rounds: base.rounds,
    );
  }
}

Future<void> _pump(
  WidgetTester tester,
  _CountingRepository repository, {
  String? role,
}) async {
  tester.view.physicalSize = const Size(800, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final store = MemoryGuestSessionStore();
  if (role != null) {
    store.write(
      GuestSession(
        contestId: SampleData.contestId,
        contestName: 'Spring Open',
        pilotId: '99',
        pilotName: 'Helper',
        token: 't',
        role: role,
        expiresAt: DateTime.utc(2099),
      ),
    );
  }
  await tester.pumpWidget(
    GuestSessionScope(
      store: store,
      child: SelfScoreScope(
        repository: repository,
        child: const MaterialApp(
          localizationsDelegates: appLocalizationDelegates,
          home: PilotOverviewPage(
            contestId: SampleData.contestId,
            pilotId: '12',
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  setUp(() => scoreChanges.value = 0);

  testWidgets('a pilot on a team can go back to the team', (tester) async {
    await _pump(tester, _CountingRepository());
    expect(find.byTooltip('Back to pilots'), findsOneWidget);
  });

  testWidgets('a helper can go back to the pilots, even for a pilot with no '
      'team', (tester) async {
    await _pump(tester, _CountingRepository(team: false), role: 'helper');
    expect(find.byTooltip('Back to pilots'), findsOneWidget);
  });

  testWidgets('a helper cannot retire the pilot or copy their link', (
    tester,
  ) async {
    await _pump(tester, _CountingRepository(), role: 'helper');
    expect(find.text('Retire pilot'), findsNothing);
    expect(find.widgetWithText(FilledButton, 'Results'), findsOneWidget);
    expect(find.textContaining('You are entering scores for'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.more_vert));
    await tester.pumpAndSettle();
    expect(find.text('Copy invitation link'), findsNothing);
  });

  testWidgets('a pilot without a team has no way back to a team', (
    tester,
  ) async {
    await _pump(tester, _CountingRepository(team: false));
    expect(find.byTooltip('Back to pilots'), findsNothing);
  });

  testWidgets('an accepted score reloads the overview', (tester) async {
    final repository = _CountingRepository();
    await _pump(tester, repository);
    expect(repository.loads, 1);

    scoreChanges.value++;
    await tester.pumpAndSettle();

    expect(repository.loads, 2);
  });

  testWidgets('the bottom actions are buttons, results first', (tester) async {
    await _pump(tester, _CountingRepository());
    final results = find.widgetWithText(FilledButton, 'Results');
    final retire = find.widgetWithText(OutlinedButton, 'Retire pilot');
    expect(results, findsOneWidget);
    expect(retire, findsOneWidget);
    expect(
      find.descendant(of: results, matching: find.byType(Icon)),
      findsOneWidget,
    );
    expect(
      tester.getTopLeft(results).dy < tester.getTopLeft(retire).dy,
      isTrue,
    );
    expect(find.text('Copy invitation link'), findsNothing);
  });

  testWidgets('Copy invitation link is in the More menu', (tester) async {
    await _pump(tester, _CountingRepository());
    await tester.tap(find.byIcon(Icons.more_vert));
    await tester.pumpAndSettle();
    expect(find.text('Copy invitation link'), findsOneWidget);
  });

  testWidgets('the invitation link button copies the pilot\'s link', (
    tester,
  ) async {
    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copied = (call.arguments as Map)['text'] as String?;
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    await _pump(tester, _CountingRepository());

    await tester.tap(find.byIcon(Icons.more_vert));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Copy invitation link'));
    await tester.pumpAndSettle();

    expect(copied, 'https://score.example/invitations/abc');
    expect(find.text('Invitation link copied'), findsOneWidget);
  });

  testWidgets('a failed fetch says so and copies nothing', (tester) async {
    final repository = _CountingRepository()..linkFails = true;
    await _pump(tester, repository);

    await tester.tap(find.byIcon(Icons.more_vert));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Copy invitation link'));
    await tester.pumpAndSettle();

    expect(
      find.textContaining("Couldn't copy the invitation link"),
      findsOneWidget,
    );
    expect(find.text('Invitation link copied'), findsNothing);
  });

  testWidgets('a browser that refuses the clipboard shows the link', (
    tester,
  ) async {
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          throw PlatformException(code: 'copy_fail', message: 'refused');
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    await _pump(tester, _CountingRepository());

    await tester.tap(find.byIcon(Icons.more_vert));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Copy invitation link'));
    await tester.pumpAndSettle();

    expect(find.text('Your invitation link'), findsOneWidget);
    expect(find.text('https://score.example/invitations/abc'), findsOneWidget);
    expect(find.text('Invitation link copied'), findsNothing);
  });

  group('retiring', () {
    Future<void> openDialog(WidgetTester tester) async {
      await tester.tap(find.widgetWithText(OutlinedButton, 'Retire pilot'));
      await tester.pumpAndSettle();
    }

    testWidgets('the dialog names the round before anything is sent', (
      tester,
    ) async {
      final repository = _CountingRepository();
      await _pump(tester, repository);
      await openDialog(tester);

      expect(
        find.textContaining('Your retirement starts at round 4.'),
        findsOneWidget,
      );
      expect(
        find.textContaining('scores up to round 3 stay and count'),
        findsOneWidget,
      );
      expect(find.textContaining('Entry will be locked'), findsOneWidget);
      expect(repository.retired, 0);
    });

    testWidgets('confirming retires and reloads the overview', (tester) async {
      final repository = _CountingRepository();
      await _pump(tester, repository);
      await openDialog(tester);
      await tester.tap(find.widgetWithText(FilledButton, 'Retire'));
      await tester.pumpAndSettle();

      expect(repository.retired, 1);
      expect(find.text('Retire from this contest?'), findsNothing);
      expect(repository.loads, 2);
    });

    testWidgets('the dialog stays while the request is out, then reloads', (
      tester,
    ) async {
      final repository = _CountingRepository()..retireGate = Completer();
      await _pump(tester, repository);
      await openDialog(tester);
      await tester.tap(find.widgetWithText(FilledButton, 'Retire'));
      await tester.pump();

      // Tap on the barrier.
      await tester.tapAt(const Offset(5, 5));
      await tester.pumpAndSettle();
      expect(find.text('Retire from this contest?'), findsOneWidget);
      // System back.
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('Retire from this contest?'), findsOneWidget);

      repository.retireGate!.complete();
      await tester.pumpAndSettle();
      expect(find.text('Retire from this contest?'), findsNothing);
      expect(repository.retired, 1);
      expect(repository.loads, 2);
    });

    testWidgets('a failed request can be dismissed again', (tester) async {
      final repository = _CountingRepository()
        ..retireGate = Completer()
        ..retireFails = const SelfScoreLoadException('Offline.');
      await _pump(tester, repository);
      await openDialog(tester);
      await tester.tap(find.widgetWithText(FilledButton, 'Retire'));
      await tester.pump();
      repository.retireGate!.complete();
      await tester.pumpAndSettle();
      expect(find.text('Offline.'), findsOneWidget);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('Retire from this contest?'), findsNothing);
      expect(repository.loads, 1);
    });

    testWidgets('cancelling retires nobody', (tester) async {
      final repository = _CountingRepository();
      await _pump(tester, repository);
      await openDialog(tester);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();

      expect(repository.retired, 0);
      expect(find.text('Retire from this contest?'), findsNothing);
    });

    testWidgets('a pilot with no scores sees every round retired', (
      tester,
    ) async {
      final repository = _CountingRepository()
        ..preview = const PilotRetirement(round: 1, roundCount: 8);
      await _pump(tester, repository);
      await openDialog(tester);

      expect(find.textContaining('You have no scores yet'), findsOneWidget);
    });

    testWidgets('when retiring is not possible there is no confirm', (
      tester,
    ) async {
      final repository = _CountingRepository()
        ..preview = const PilotRetirement(
          round: 8,
          roundCount: 8,
          unavailable: RetirementUnavailable.noRoundsLeft,
        );
      await _pump(tester, repository);
      await openDialog(tester);

      expect(find.textContaining('nothing left to retire'), findsOneWidget);
      expect(find.widgetWithText(FilledButton, 'Retire'), findsNothing);
      expect(find.text('Close'), findsOneWidget);
    });

    testWidgets('a failed preview can be tried again', (tester) async {
      final repository = _CountingRepository()
        ..previewFails = const SelfScoreLoadException('Offline.');
      await _pump(tester, repository);
      await openDialog(tester);
      expect(find.text('Offline.'), findsOneWidget);

      repository.previewFails = null;
      await tester.tap(find.text('Try again'));
      await tester.pumpAndSettle();
      expect(find.textContaining('starts at round 4'), findsOneWidget);
      expect(find.widgetWithText(FilledButton, 'Retire'), findsOneWidget);
    });

    testWidgets('a refusal on confirm replaces the confirmation', (
      tester,
    ) async {
      final repository = _CountingRepository()
        ..retireFails = const RetirementRefusedException(
          RetirementUnavailable.scoringClosed,
          'closed',
        );
      await _pump(tester, repository);
      await openDialog(tester);
      await tester.tap(find.widgetWithText(FilledButton, 'Retire'));
      await tester.pumpAndSettle();

      expect(find.textContaining('Scoring is closed'), findsOneWidget);
      expect(find.widgetWithText(FilledButton, 'Retire'), findsNothing);
    });

    testWidgets('a retired pilot sees the state and no Retire button', (
      tester,
    ) async {
      await _pump(tester, _RetiredRepository());
      expect(find.text('Retired from round 3'), findsOneWidget);
      expect(find.widgetWithText(OutlinedButton, 'Retire pilot'), findsNothing);
      expect(find.widgetWithText(FilledButton, 'Results'), findsOneWidget);
    });
  });
}

/// A pilot who retired from round 3.
class _RetiredRepository extends _CountingRepository {
  @override
  Future<PilotOverview> pilotOverview(String contestId, String pilotId) async {
    final base = await super.pilotOverview(contestId, pilotId);
    return PilotOverview(
      contestName: base.contestName,
      teamName: base.teamName,
      pilotName: base.pilotName,
      pilotNumber: base.pilotNumber,
      access: ScoringAccess.retired,
      rounds: [
        for (final round in base.rounds)
          if (round.number >= 3)
            PilotRound(
              number: round.number,
              group: round.group,
              lane: round.lane,
              status: PilotRoundStatus.retired,
            )
          else
            round,
      ],
    );
  }
}
