import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soar_score_contest/l10n/app_localizations_en.dart';
import 'package:soar_score_core/soar_score_core.dart';

import '../support/matrix_test_support.dart';
import '../support/scoring_test_support.dart';
import '../support/standings_fixtures.dart';

final _l10n = AppLocalizationsEn();

Finder _key(String key) => find.byKey(ValueKey(key));

const _score = {'time_flown': 540, 'launch_height': 45, 'landing': 'points_50'};

/// The group the page of round 1 group 1 re-flies, named as the page does.
final _reGroup = _l10n.scoreToolbarGroupChoice(_l10n.reFlightGroupName('A', 1));

/// Round 1 with group A flown by pilot 2, and pilot 1 granted a re-flight of
/// the whole group, which makes group 3.
(ScoringServer, ReFlight) _whole({
  CurrentMatrix? matrix,
  ReFlightStatus status = ReFlightStatus.readyToFly,
}) {
  final server = ScoringServer(matrix: matrix);
  server.seedScore(scoringAssignmentId(1, 2), _score);
  final reFlight = server.seedReFlight(
    1,
    1,
    claimants: {scoringParticipationId(1)},
    status: status,
  );
  return (server, reFlight);
}

Id _flightOf(ScoringServer server, ReFlight reFlight, int pilot) => server
    .matrixServer
    .matrix!
    .assignments
    .singleWhere(
      (a) =>
          a.reFlightId == reFlight.id &&
          a.contestParticipationId == scoringParticipationId(pilot),
    )
    .id;

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> _groupMenu(WidgetTester tester) =>
    _tap(tester, _key('group-more'));

Future<void> _rowMenu(WidgetTester tester, Id assignment) =>
    _tap(tester, _key('row-menu-${assignment.value}'));

/// Opens a row by tapping the pilot's name.
Future<void> _open(WidgetTester tester, String name) =>
    _tap(tester, find.text(name).first);

PopupMenuItem<String> _item(WidgetTester tester, String key) =>
    tester.widget<PopupMenuItem<String>>(_key(key));

String? _routeGroup(WidgetTester tester) =>
    GoRouter.of(tester.element(find.byType(Scaffold).first))
        .state
        .uri
        .queryParameters['group'];

Finder _inMenu(String key, String text) =>
    find.descendant(of: _key(key), matching: find.text(text));

void main() {
  group('a re-flight group', () {
    testWidgets('is indented in the picker with its status, and the status '
        'line says what it is', (tester) async {
      final (server, _) = _whole();
      await pumpScoringPage(tester, server, round: 1, group: 3);

      expect(find.text(_l10n.reFlyChipReady), findsOneWidget);
      expect(find.textContaining(_l10n.reFlyStripWhole('A')), findsOneWidget);
      expect(
        find.textContaining(_l10n.reFlyStripReason('Re-fly whole group')),
        findsOneWidget,
      );

      await _tap(tester, _key('group-picker'));

      final choice = _key('picker-item-3');
      expect(
        find.descendant(
          of: choice,
          matching: find.byIcon(Icons.subdirectory_arrow_right),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(of: choice, matching: find.text(_l10n.reFlyChipReady)),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: _key('picker-item-1'),
          matching: find.byIcon(Icons.subdirectory_arrow_right),
        ),
        findsNothing,
      );
    });

    testWidgets('marks who was granted it and who keeps the better score', (
      tester,
    ) async {
      final (server, _) = _whole();
      await pumpScoringPage(tester, server, round: 1, group: 3);

      expect(find.text(_l10n.reFlyMarkGranted), findsOneWidget);
      expect(find.text(_l10n.reFlyMarkAccepted), findsOneWidget);
    });

    testWidgets('is cancelled from its menu and disappears', (tester) async {
      final (server, reFlight) = _whole();
      await pumpScoringPage(tester, server, round: 1, group: 3);
      await _groupMenu(tester);
      await _tap(tester, _key('menu-cancel-reflight'));

      final name = _l10n.reFlightDetailLine('A', 1);
      expect(find.text(_l10n.reFlyCancelGroupBody(name)), findsOneWidget);
      await _tap(tester, _key('refly-cancel-confirm'));

      expect(server.cancelRequests, [reFlight.id.value]);
      expect(_routeGroup(tester), '1');
      expect(find.text(_l10n.scoreReFlightGranted), findsNothing);
      await _tap(tester, _key('group-picker'));
      expect(_key('picker-item-3'), findsNothing);
    });

    testWidgets('is kept when the director backs out', (tester) async {
      final (server, _) = _whole();
      await pumpScoringPage(tester, server, round: 1, group: 3);
      await _groupMenu(tester);
      await _tap(tester, _key('menu-cancel-reflight'));
      await _tap(tester, _key('refly-cancel-keep'));

      expect(server.cancelRequests, isEmpty);
      expect(_key('refly-cancel-dialog'), findsNothing);
    });

    testWidgets('offers only a reload when the server refuses to cancel', (
      tester,
    ) async {
      final (server, _) = _whole();
      server.cancelStatus = 409;
      await pumpScoringPage(tester, server, round: 1, group: 3);
      await _groupMenu(tester);
      await _tap(tester, _key('menu-cancel-reflight'));
      await _tap(tester, _key('refly-cancel-confirm'));

      expect(find.text(_l10n.reFlyCancelFailedTitle), findsOneWidget);
      expect(_key('refly-cancel-confirm'), findsNothing);
      await _tap(tester, _key('refly-cancel-reload'));
      expect(_key('refly-cancel-dialog'), findsNothing);
    });

    testWidgets('can be cancelled again after the server was unreachable', (
      tester,
    ) async {
      final (server, _) = _whole();
      await pumpScoringPage(tester, server, round: 1, group: 3);
      await _groupMenu(tester);
      await _tap(tester, _key('menu-cancel-reflight'));
      server.offlineOnEntry = true;
      await _tap(tester, _key('refly-cancel-confirm'));
      expect(find.text(_l10n.reFlyTryAgain), findsOneWidget);

      server.offlineOnEntry = false;
      await _tap(tester, _key('refly-cancel-confirm'));

      expect(server.cancelRequests, hasLength(2));
      expect(_routeGroup(tester), '1');
    });

    final blocked = <String, ((ScoringServer, int) Function(), String)>{
      'once finalized': (
        () => (_whole(status: ReFlightStatus.finalized).$1, 3),
        _l10n.reFlyCancelNoteFinalized,
      ),
      'with a score entered': (
        () {
          final (server, reFlight) = _whole();
          server.seedScore(_flightOf(server, reFlight, 2), _score);
          return (server, 3);
        },
        _l10n.reFlyCancelNoteScores,
      ),
      'with a locked score': (
        () {
          final (server, reFlight) = _whole();
          server.lockedScores.add(_flightOf(server, reFlight, 2));
          return (server, 3);
        },
        _l10n.reFlyRowNoteScoreLocked,
      ),
      'while a later re-flight follows': (
        () {
          final (server, _) = _whole();
          server.seedReFlight(1, 3, claimants: {scoringParticipationId(1)});
          return (server, 3);
        },
        _l10n.reFlyCancelNoteFollowUp,
      ),
      'in a locked group': (
        () => (_whole(matrix: drawnMatrix(lockedGroups: {(1, 3)})).$1, 3),
        _l10n.reFlyNoteLocked,
      ),
    };
    for (final MapEntry(key: name, value: (make, note)) in blocked.entries) {
      testWidgets('cannot be cancelled $name, and the menu says why', (
        tester,
      ) async {
        final (server, group) = make();
        if (name == 'in a locked group') {
          // The seeded group joins a matrix whose group 3 is locked.
          final matrix = server.matrixServer.matrix!;
          server.matrixServer.matrix = CurrentMatrix(
            revision: matrix.revision,
            rounds: matrix.rounds,
            groups: [
              for (final g in matrix.groups)
                if (g.groupNumber == 3 && g.roundId == matrix.rounds.first.id)
                  RoundGroup(
                    id: g.id,
                    contestId: g.contestId,
                    roundId: g.roundId,
                    groupNumber: g.groupNumber,
                    status: GroupStatus.locked,
                    lockedBy: g.contestId,
                    lockedAt: DateTime.utc(2026, 10, 17),
                  )
                else
                  g,
            ],
            assignments: matrix.assignments,
          );
        }
        await pumpScoringPage(tester, server, round: 1, group: group);
        await _groupMenu(tester);

        expect(_item(tester, 'menu-cancel-reflight').enabled, isFalse);
        expect(_inMenu('menu-cancel-reflight', note), findsOneWidget);
      });
    }

    testWidgets('a regular group offers no cancel', (tester) async {
      final (server, _) = _whole();
      await pumpScoringPage(tester, server, round: 1, group: 1);
      await _groupMenu(tester);

      expect(_key('menu-cancel-reflight'), findsNothing);
    });
  });

  group('a claimant\'s original flight', () {
    testWidgets('reads granted, is not editable and leads to the group', (
      tester,
    ) async {
      final (server, _) = _whole();
      await pumpScoringPage(tester, server, round: 1, group: 1);
      final original = scoringAssignmentId(1, 1);

      final box = _key('score-claimed-${original.value}');
      expect(
        find.descendant(
          of: box,
          matching: find.text(_l10n.scoreReFlightGranted),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: box,
          matching: find.text(_l10n.reFlyRowFliesIn(_reGroup)),
        ),
        findsOneWidget,
      );
      expect(_key('score-time-${original.value}'), findsNothing);
      // Its missing score is not waited for.
      expect(
        find.text(_l10n.scoringEnteredOfficialCount(1, 1, 1)),
        findsOneWidget,
      );
      await _rowMenu(tester, original);
      expect(_key('menu-discard-score'), findsNothing);
      expect(_key('menu-row-cancel-reflight'), findsNothing);
      await tester.tapAt(const Offset(5, 5));
      await tester.pumpAndSettle();

      await _open(tester, 'Ann Lee');
      expect(
        find.textContaining(
          _l10n.reFlyBandOriginalText('Ann Lee', _reGroup, 1, 'Group A'),
        ),
        findsOneWidget,
      );
      await _tap(tester, _key('score-refly-go-${original.value}'));
      expect(_routeGroup(tester), '3');
    });
  });

  group('a flight of a finalized re-flight', () {
    testWidgets('offers no discard, while an open one does', (tester) async {
      for (final (status, offered) in [
        (ReFlightStatus.finalized, false),
        (ReFlightStatus.readyToFly, true),
      ]) {
        final (server, reFlight) = _whole(status: status);
        final flight = _flightOf(server, reFlight, 2);
        server.seedScore(flight, _score);
        await pumpScoringPage(tester, server, round: 1, group: 3);
        await _rowMenu(tester, flight);

        expect(
          _key('menu-discard-score'),
          offered ? findsOneWidget : findsNothing,
        );
        await tester.tapAt(const Offset(5, 5));
        await tester.pumpAndSettle();
      }
    });
  });

  group('a pilot who keeps the better of two flights', () {
    /// Both flights of pilot 2 calculated; the second did better.
    ScoringServer calculated() {
      final (server, reFlight) = _whole();
      server.seedScore(_flightOf(server, reFlight, 2), _score);
      server.roundResults[1] = RoundResults(
        ordinal: 1,
        flights: [
          RoundFlightResult(
            group: 1,
            result: flight(
              2,
              1,
              800,
              placeholder: Id.create(),
              selected: false,
            ),
          ),
          RoundFlightResult(
            group: 3,
            flightSequence: 2,
            reFlightId: reFlight.id,
            result: flight(2, 1, 850, placeholder: Id.create()),
          ),
        ],
      );
      return server;
    }

    testWidgets('has the counting score checked and both compared', (
      tester,
    ) async {
      final server = calculated();
      await pumpScoringPage(tester, server, round: 1, group: 3);

      expect(find.byIcon(Icons.check_circle), findsWidgets);
      expect(
        find.bySemanticsLabel(RegExp(_l10n.reFlyCountsSemantic)),
        findsWidgets,
      );
      await _open(tester, 'Bo Ray');

      expect(
        find.textContaining(_l10n.reFlyBandBetterText('Bo Ray', _reGroup, 1)),
        findsOneWidget,
      );
      final band = find.byWidgetPredicate(
        (w) =>
            w.key is ValueKey<String> &&
            (w.key! as ValueKey<String>).value.startsWith(
              'score-refly-compare',
            ),
      );
      expect(band, findsNWidgets(2));
      expect(find.text(_l10n.reFlyBandCounts), findsOneWidget);
      expect(find.text(_l10n.reFlyBandNotCounted), findsOneWidget);
    });

    testWidgets('waits while the second flight has no score', (tester) async {
      final (server, _) = _whole();
      await pumpScoringPage(tester, server, round: 1, group: 1);
      await _open(tester, 'Bo Ray');

      expect(find.text(_l10n.reFlyBandNotFlown), findsOneWidget);
      expect(find.text(_l10n.reFlyBandCounts), findsNothing);
    });
  });

  group('a move', () {
    (ScoringServer, ReFlight) moved() {
      final server = ScoringServer();
      server.seedScore(scoringAssignmentId(1, 2), _score);
      return (server, server.seedMove(1, 1, 2));
    }

    testWidgets('is cancelled from the moved pilot\'s row', (tester) async {
      final (server, reFlight) = moved();
      await pumpScoringPage(tester, server, round: 1, group: 2);
      expect(find.textContaining(_l10n.reFlyStripIncludes(1)), findsOneWidget);
      await _rowMenu(tester, _flightOf(server, reFlight, 1));
      await _tap(tester, _key('menu-row-cancel-reflight'));

      expect(
        find.text(_l10n.reFlyCancelMoveBody('Ann Lee', 'B')),
        findsOneWidget,
      );
      await _tap(tester, _key('refly-cancel-confirm'));

      expect(server.cancelRequests, [reFlight.id.value]);
      expect(_routeGroup(tester), '2');
      expect(find.text('Ann Lee'), findsNothing);
    });

    testWidgets('is cancelled from the original row too', (tester) async {
      final (server, reFlight) = moved();
      await pumpScoringPage(tester, server, round: 1, group: 1);
      expect(find.text(_l10n.reFlyRowFliesInRound('B')), findsOneWidget);
      await _rowMenu(tester, scoringAssignmentId(1, 1));
      await _tap(tester, _key('menu-row-cancel-reflight'));
      await _tap(tester, _key('refly-cancel-confirm'));

      expect(server.cancelRequests, [reFlight.id.value]);
      expect(find.text(_l10n.scoreReFlightGranted), findsNothing);
    });

    testWidgets('with a score cannot be cancelled', (tester) async {
      final (server, reFlight) = moved();
      server.seedScore(_flightOf(server, reFlight, 1), _score);
      await pumpScoringPage(tester, server, round: 1, group: 2);
      await _rowMenu(tester, _flightOf(server, reFlight, 1));

      expect(_item(tester, 'menu-row-cancel-reflight').enabled, isFalse);
      expect(
        _inMenu('menu-row-cancel-reflight', _l10n.reFlyCancelNoteScores),
        findsOneWidget,
      );
    });
  });

  for (final (name, size, scale, dark) in [
    ('narrow', const Size(600, 1100), 1.0, false),
    ('a phone', const Size(420, 2400), 1.0, false),
    ('narrow with large text', const Size(600, 2400), 1.3, false),
    ('medium', const Size(900, 1100), 1.0, false),
    ('wide, large text and dark', const Size(1280, 1100), 1.3, true),
  ]) {
    testWidgets('lays out the claimant row, the block and the dialog: $name', (
      tester,
    ) async {
      if (dark) {
        tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
        addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
      }
      final (server, _) = _whole();
      await pumpScoringPage(
        tester,
        server,
        round: 1,
        group: 1,
        size: size,
        textScale: scale,
      );
      await _open(tester, 'Ann Lee');
      expect(tester.takeException(), isNull);
      // A fresh page, so the second row is built whatever the first one took.
      await tester.pumpWidget(const SizedBox());
      await pumpScoringPage(
        tester,
        _whole().$1,
        round: 1,
        group: 1,
        size: size,
        textScale: scale,
      );
      await _open(tester, 'Bo Ray');
      expect(tester.takeException(), isNull);

      await tester.pumpWidget(const SizedBox());

      await pumpScoringPage(
        tester,
        _whole().$1,
        round: 1,
        group: 3,
        size: size,
        textScale: scale,
      );
      await _groupMenu(tester);
      await _tap(tester, _key('menu-cancel-reflight'));
      expect(_key('refly-cancel-dialog'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
