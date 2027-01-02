import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soar_score_self_score/data/f3k_sample_self_score_repository.dart';
import 'package:soar_score_self_score/data/sample_data.dart';
import 'package:soar_score_self_score/data/self_score_scope.dart';
import 'package:soar_score_self_score/l10n/app_localization_delegates.dart';
import 'package:soar_score_self_score/models/group_result_row.dart';
import 'package:soar_score_self_score/models/group_results.dart';
import 'package:soar_score_self_score/models/pilot_round.dart';
import 'package:soar_score_self_score/models/round_task.dart';
import 'package:soar_score_self_score/models/team_pilot.dart';
import 'package:soar_score_self_score/pages/group_results_page.dart';
import 'package:soar_score_self_score/pages/team_page.dart';
import 'package:soar_score_self_score/session/guest_session_scope.dart';
import 'package:soar_score_self_score/session/guest_session_store.dart';
import 'package:soar_score_self_score/widgets/attempts_result_table.dart';
import 'package:soar_score_self_score/widgets/team_pilot_tile.dart';
import 'package:soar_score_ui/soar_score_ui.dart';

import 'support/brand_fonts.dart';

class _Group extends F3kSampleSelfScoreRepository {
  _Group(this.group);

  final GroupResults group;

  @override
  Future<GroupResults> groupResults(
    String contestId,
    String pilotId,
    int round, {
    int? flight,
  }) async => group;
}

Future<void> _pump(
  WidgetTester tester,
  Widget home, {
  F3kSampleSelfScoreRepository? repository,
  double textScale = 1,
  double width = 390,
  ThemeData? theme,
}) async {
  tester.view.physicalSize = Size(width, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final router = GoRouter(
    routes: [
      GoRoute(path: '/', builder: (context, state) => home),
      GoRoute(
        path: '/contests/:c/pilots/:p',
        builder: (context, state) =>
            Scaffold(body: Text('pilot ${state.pathParameters['p']}')),
        routes: [
          GoRoute(
            path: 'rounds/:r',
            builder: (context, state) =>
                Scaffold(body: Text('round ${state.pathParameters['r']}')),
          ),
        ],
      ),
    ],
  );
  await tester.pumpWidget(
    GuestSessionScope(
      store: MemoryGuestSessionStore(),
      child: SelfScoreScope(
        repository: repository ?? F3kSampleSelfScoreRepository(nextRound: 5),
        child: MaterialApp.router(
          key: UniqueKey(),
          theme: theme ?? SelfScoreAppTheme.lightTheme,
          localizationsDelegates: appLocalizationDelegates,
          builder: (context, child) => MediaQuery.withClampedTextScaling(
            minScaleFactor: textScale,
            maxScaleFactor: textScale,
            child: child!,
          ),
          routerConfig: router,
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

const _groupPage = GroupResultsPage(
  contestId: SampleData.contestId,
  pilotId: '12',
  roundId: '4',
);
const _teamPage = TeamPage(contestId: SampleData.contestId);

Finder _row(String name) => find.widgetWithText(AttemptsResultTile, name);
Finder _tile(String name) => find.widgetWithText(TeamPilotTile, name);
Finder _in(Finder parent, Finder child) =>
    find.descendant(of: parent, matching: child);

void main() {
  setUpAll(loadBrandFonts);

  group('group results', () {
    testWidgets('the attempts are under the name, and nothing scrolls '
        'sideways', (tester) async {
      await _pump(tester, _groupPage);
      expect(find.text('G: Five longest flights'), findsOneWidget);
      expect(find.text('Pilot and attempts'), findsOneWidget);
      expect(find.textContaining('height and landing'), findsNothing);
      for (final scrollable in tester.widgetList<Scrollable>(
        find.byType(Scrollable),
      )) {
        expect(scrollable.axisDirection, isNot(AxisDirection.right));
      }
      // Always the contest's decimals, and what the working time took off.
      final tom = _row('Tom Reid');
      expect(_in(tom, find.text('595.0')), findsOneWidget);
      expect(_in(tom, find.text('from 598.5')), findsOneWidget);
      expect(_in(tom, find.text('1000.0')), findsOneWidget);
      expect(_in(tom, find.text('2:00.0')), findsOneWidget);
      expect(
        tester.getTopLeft(_in(tom, find.text('2:00.0'))).dy,
        greaterThan(tester.getBottomLeft(find.text('Tom Reid')).dy),
      );
    });

    testWidgets('capped, zero and not flown differ without colour', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await _pump(tester, _groupPage);
      final li = _row('Li Wei');
      expect(_in(li, find.byIcon(Icons.arrow_downward)), findsNWidgets(2));
      expect(_in(li, find.text('2:00')), findsNWidgets(2));
      expect(
        find.bySemanticsLabel('Attempt 1, 2:01.4, counts 2:00'),
        findsOneWidget,
      );
      final sam = _row('Sam Park');
      expect(_in(sam, find.text('0')), findsOneWidget);
      expect(_in(sam, find.text('Pending review')), findsOneWidget);
      expect(
        find.bySemanticsLabel(RegExp(r'^Attempt \d, scored zero$')),
        findsOneWidget,
      );
      final ana = _row('Ana Lopez');
      expect(_in(ana, find.text('Zero recorded')), findsOneWidget);
      expect(_in(ana, find.text('No attempts entered')), findsOneWidget);
      expect(_in(ana, find.text('0.0')), findsNWidgets(2));
      expect(
        _in(_row('Kate Brooks'), find.text('No score yet')),
        findsOneWidget,
      );
      expect(find.text('Flown, scored zero'), findsOneWidget);
      expect(find.text('Not flown'), findsOneWidget);
      expect(find.text('(you)'), findsOneWidget);
      handle.dispose();
    });

    testWidgets('keeps retired, re-flight, not counted and indicator marks', (
      tester,
    ) async {
      final attempts = [
        for (final (i, time) in [70.0, 61.5].indexed)
          AttemptResult(
            number: i + 1,
            enteredSeconds: time,
            countedSeconds: time,
          ),
      ];
      GroupResultRow row(
        String name, {
        bool counts = true,
        bool granted = false,
        RoundIndicator? indicator,
      }) => GroupResultRow(
        name: name,
        kind: GroupRowKind.scored,
        rawValue: 131.5,
        rawScore: '131.5',
        scoreValue: 1000,
        score: '1,000',
        attempts: attempts,
        counts: counts,
        reFlightGranted: granted,
        indicator: indicator,
      );
      await _pump(
        tester,
        _groupPage,
        repository: _Group(
          GroupResults(
            contestName: 'F3K',
            round: 4,
            group: 'B',
            latestRound: 4,
            task: RoundTask.ofCode('B10'),
            rows: [
              row('Ind', indicator: RoundIndicator.claimed),
              row('Other', counts: false),
              row('Claim', granted: true),
              const GroupResultRow(name: 'Gone', kind: GroupRowKind.retired),
            ],
          ),
        ),
      );
      // Without the contest's decimals the scores read as elsewhere.
      expect(
        _in(_row('Ind'), find.text('1,000 ${RoundIndicator.claimed.symbol}')),
        findsOneWidget,
      );
      expect(
        tester.widget<Text>(find.text('Other')).style!.decoration,
        TextDecoration.lineThrough,
      );
      expect(_in(_row('Claim'), find.text('1:10.0')), findsNothing);
      expect(_in(_row('Gone'), find.text('Retired')), findsOneWidget);
    });

    for (final (width, textScale, columns, isStacked) in [
      (390.0, 1.0, 5, false),
      (390.0, 1.3, 5, false),
      (390.0, 2.0, 3, true),
      (320.0, 1.0, 5, false),
      (320.0, 1.3, 3, true),
      (320.0, 1.5, 3, true),
      (320.0, 2.0, 2, true),
    ]) {
      testWidgets('at ${width.round()} px and ${(textScale * 100).round()}% '
          'text no name or time is broken or cut off', (tester) async {
        final results = await F3kSampleSelfScoreRepository(nextRound: 5)
            .groupResults(SampleData.contestId, '12', 4);
        await _pump(
          tester,
          // As on the page, whose app bar has its own limits.
          Scaffold(
            body: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                AttemptsResultTable(results: results, task: results.task!),
              ],
            ),
          ),
          width: width,
          textScale: textScale,
        );
        expect(tester.takeException(), isNull);

        RenderParagraph paragraph(Finder text) =>
            tester.renderObject(_in(text, find.byType(RichText)));
        for (final text in [
          'Pilot and attempts',
          for (final row in results.rows) row.name,
        ]) {
          final name = paragraph(find.text(text));
          expect(
            name.size.width,
            greaterThanOrEqualTo(name.getMinIntrinsicWidth(double.infinity)),
            reason: 'a word of "$text" is broken',
          );
        }
        // The heading and the pilots change together, and the scores stay
        // under their headings.
        for (final (name, score) in [
          ('Pilot and attempts', 'Score'),
          ('Tom Reid', '1000.0'),
          ('Jane Smith', '974.6'),
        ]) {
          expect(
            tester.getTopLeft(find.text(score)).dy >=
                tester.getBottomLeft(find.text(name)).dy,
            isStacked,
          );
          expect(
            tester.getTopRight(find.text(score)).dx,
            moreOrLessEquals(tester.getTopRight(find.text('Score')).dx),
          );
        }

        final li = _row('Li Wei');
        final times = _in(li, find.textContaining(RegExp(r'^\d:\d\d')));
        // Five as flown, and two of them as counted.
        expect(times, findsNWidgets(7));
        final flown = _in(li, find.textContaining(RegExp(r'^\d:\d\d\.\d')));
        final top = tester.getTopLeft(flown.first).dy;
        expect(
          [for (var i = 0; i < 5; i++) tester.getTopLeft(flown.at(i)).dy]
              .where((y) => y == top),
          hasLength(columns),
        );
        final paragraphs = [
          for (final text in _in(times, find.byType(RichText)).evaluate())
            text.renderObject! as RenderParagraph,
        ];
        final boxes = [
          for (final p in paragraphs) p.localToGlobal(Offset.zero) & p.size,
        ];
        for (final (i, p) in paragraphs.indexed) {
          // On one line, and clear of the others.
          expect(
            p.size.width,
            greaterThanOrEqualTo(p.getMaxIntrinsicWidth(double.infinity)),
          );
          for (final other in boxes.skip(i + 1)) {
            expect(boxes[i].overlaps(other), isFalse);
          }
        }
      });
    }

    testWidgets('other disciplines keep their columns', (tester) async {
      await _pump(
        tester,
        _groupPage,
        repository: _Group(
          const GroupResults(
            contestName: 'F5J',
            round: 4,
            group: 'B',
            latestRound: 4,
            rows: [],
          ),
        ),
      );
      expect(find.text('Landing'), findsOneWidget);
      expect(find.byType(AttemptsResultTable), findsNothing);
    });
  });

  group('team overview', () {
    testWidgets('opening a pilot and the task are two buttons', (tester) async {
      final handle = tester.ensureSemantics();
      await _pump(tester, _teamPage);
      final jane = _tile('Jane Smith');
      final task = _in(jane, find.text('G: Five longest flights'));
      expect(task, findsOneWidget);
      // Neither is inside the other.
      final opens = find.ancestor(
        of: find.text('Jane Smith'),
        matching: find.byType(InkWell),
      );
      expect(opens, findsOneWidget);
      expect(_in(opens, find.text('G: Five longest flights')), findsNothing);
      expect(
        find.bySemanticsLabel(RegExp(r'^Jane Smith, Pilot 12.*Open rounds\.$')),
        findsOneWidget,
      );
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await tester.tap(task);
      await tester.pumpAndSettle();
      expect(find.textContaining('The five longest attempts'), findsOneWidget);
      await tester.tap(find.byTooltip('Close'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Jane Smith'));
      await tester.pumpAndSettle();
      expect(find.text('pilot 12'), findsOneWidget);
      handle.dispose();
    });

    testWidgets('a round with no task says so and names no task', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await _pump(tester, _teamPage);
      final waiting = find.ancestor(
        of: find.text('Task not set yet'),
        matching: find.byType(TeamPilotTile),
      );
      expect(waiting, findsOneWidget);
      expect(_in(waiting, find.byIcon(Icons.info_outline)), findsNothing);
      expect(
        find.bySemanticsLabel(RegExp('Task not set yet. Open rounds')),
        findsOneWidget,
      );
      handle.dispose();
    });

    testWidgets('a just-flown pilot still has the score button', (
      tester,
    ) async {
      await _pump(tester, _teamPage);
      await tester.tap(find.textContaining('Enter score for'));
      await tester.pumpAndSettle();
      expect(find.textContaining('round '), findsOneWidget);
    });

    testWidgets('a retired pilot is not flying, whatever the task', (
      tester,
    ) async {
      await _pump(
        tester,
        Scaffold(
          body: TeamPilotTile(
            name: 'Sam Park',
            pilotNumber: 21,
            flight: TeamFlight(
              round: 4,
              group: 'B',
              task: RoundTask.ofCode('G'),
            ),
            state: TeamPilotState.retired,
          ),
        ),
      );
      expect(find.textContaining('Not flying'), findsOneWidget);
      expect(find.text('G: Five longest flights'), findsNothing);
    });

    testWidgets('a flight without a task looks as before', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: appLocalizationDelegates,
          home: Scaffold(
            body: TeamPilotTile(
              name: 'Jane Smith',
              pilotNumber: 12,
              flight: const TeamFlight(round: 4, group: 'B', lane: 1),
              state: TeamPilotState.scheduled,
              onTap: () {},
            ),
          ),
        ),
      );
      expect(find.byType(Divider), findsNothing);
      expect(
        find.ancestor(
          of: find.text('Round 4 · Group B · Lane 1'),
          matching: find.byType(InkWell),
        ),
        findsOneWidget,
      );
    });
  });

  for (final (name, theme) in [
    ('light', SelfScoreAppTheme.lightTheme),
    ('dark', SelfScoreAppTheme.darkTheme),
  ]) {
    testWidgets('$name theme at 130% text fits 390 px', (tester) async {
      final handle = tester.ensureSemantics();
      for (final page in [_groupPage, _teamPage]) {
        await _pump(tester, page, textScale: 1.3, theme: theme);
        expect(tester.takeException(), isNull);
        // The team page's app bar has the Online label, which fails on its own
        // small print; the pilot cards are checked below.
        if (page == _groupPage) {
          await expectLater(tester, meetsGuideline(textContrastGuideline));
        }
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      }
      handle.dispose();
    });
    testWidgets('$name theme: two marks on a pilot fit at 130% text', (
      tester,
    ) async {
      await _pump(
        tester,
        Scaffold(
          body: TeamPilotTile(
            name: 'Maximiliana Featherstone',
            pilotNumber: 12,
            flight: TeamFlight(
              round: 4,
              group: 'B',
              lane: 1,
              task: RoundTask.ofCode('M'),
            ),
            justFlown: true,
            state: TeamPilotState.upNext,
            onTap: () {},
          ),
        ),
        textScale: 1.3,
        theme: theme,
      );
      expect(tester.takeException(), isNull);
      await expectLater(tester, meetsGuideline(textContrastGuideline));
    });
  }
}
