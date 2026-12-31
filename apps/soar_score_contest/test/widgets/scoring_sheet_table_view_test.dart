import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soar_score_contest/l10n/app_localizations.dart';
import 'package:soar_score_contest/services/reports/report_pilot.dart';
import 'package:soar_score_contest/services/reports/scoring_sheet/scoring_sheet_columns.dart';
import 'package:soar_score_contest/services/reports/scoring_sheet/scoring_sheet_data.dart';
import 'package:soar_score_contest/services/reports/scoring_sheet/scoring_sheet_layout.dart';
import 'package:soar_score_contest/widgets/reports/scoring_sheet/scoring_sheet_table_view.dart';
import 'package:soar_score_core/soar_score_core.dart';

import '../support/scoring_sheet_support.dart';

/// The body width of an A4 portrait page.
const _a4PortraitWidth = 762.0;

Future<void> _pump(
  WidgetTester tester,
  ReportPilot pilot, {
  String discipline = 'F5J',
  double? width,
  Set<ScoringSheetColumnId> hidden = const {},
}) async {
  final strips = ScoringSheetColumns.plan([
    for (final column in ScoringSheetColumns.forContest(
      discipline: discipline,
      lanes: true,
      restart: true,
      options: sheetOptions({'club': '1'}),
    ))
      if (!hidden.contains(column.id)) column,
  ], width ?? letterLandscapeBody.width);
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: ScoringSheetTableView(
            page: ScoringSheetPage(
              items: [
                ScoringSheetPilotRow(ScoringSheetPilot(pilot: pilot, lane: 1)),
              ],
              strip: strips.single,
              band: 1,
              stripIndex: 0,
            ),
            workingTime: '10:00',
            label: 'Page 1',
          ),
        ),
      ),
    ),
  );
}

void main() {
  for (final (working, target, heading) in [
    ('10:00', null, 'Working Time 10:00'),
    (null, '10:00', 'Target Time 10:00'),
    ('9:00', '6:00', 'Working Time 9:00 - Target Time 6:00'),
  ]) {
    testWidgets('a round row reads "$heading"', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: Scaffold(
            body: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: ScoringSheetTableView(
                page: ScoringSheetPage(
                  items: const [ScoringSheetRoundRow(ordinal: 1)],
                  strip: ScoringSheetColumns.plan(
                    ScoringSheetColumns.forContest(
                      discipline: 'F5J',
                      lanes: true,
                      restart: true,
                      options: sheetOptions(),
                    ),
                    letterLandscapeBody.width,
                  ).first,
                  band: 1,
                  stripIndex: 0,
                ),
                workingTime: working,
                targetTime: target,
                label: 'Page 1',
              ),
            ),
          ),
        ),
      );

      expect(
        find.textContaining('Round 1 · $heading', findRichText: true),
        findsOneWidget,
      );
    });
  }

  testWidgets('a very long name stays whole inside its cell', (tester) async {
    tester.view.physicalSize = const Size(1280, 400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final pilot = ReportPilot(
      participationId: Id.create(),
      firstName: 'Maximiliano Alexander Bartholomew',
      lastName: 'Vanderhoeven-Montgomery-Featherstonehaugh',
      number: 7,
    );
    await _pump(tester, pilot);

    final name = find.text(pilot.listName);
    expect(name, findsOneWidget);
    final cell = tester.getRect(
      find.ancestor(of: name, matching: find.byType(Container)).first,
    );
    final text = tester.getRect(name);
    // Drawn smaller if it has to be, never cut off or spilling out.
    expect(text.height, lessThanOrEqualTo(ScoringSheetStyle.rowHeight));
    expect(text.width, lessThanOrEqualTo(cell.width));
    expect(tester.takeException(), isNull);
  });

  testWidgets('a short name is not shrunk', (tester) async {
    tester.view.physicalSize = const Size(1280, 400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final pilot = ReportPilot(
      participationId: Id.create(),
      firstName: 'Bo',
      lastName: 'Ray',
    );
    await _pump(tester, pilot);

    final text = tester.getRect(find.text('Ray, Bo'));
    expect(text.height, closeTo(15, 1));
  });

  for (final (discipline, hidden, headings) in [
    (
      'F3L',
      {ScoringSheetColumnId.team, ScoringSheetColumnId.number},
      ['Out of', 'bounds', 'Landing', 'Penalty', 'Validated'],
    ),
    (
      'F5L',
      {ScoringSheetColumnId.team, ScoringSheetColumnId.number},
      ['Out of', 'bounds', 'Landing', 'Penalty', 'Validated'],
    ),
    (
      'F5J',
      {
        ScoringSheetColumnId.club,
        ScoringSheetColumnId.team,
        ScoringSheetColumnId.number,
      },
      ['75 m', 'Motor', 'restart', 'Height', 'Penalty'],
    ),
  ]) {
    testWidgets('$discipline: the headings stay whole on A4 portrait', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1280, 400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await _pump(
        tester,
        ReportPilot(
          participationId: Id.create(),
          firstName: 'Bo',
          lastName: 'Ray',
        ),
        discipline: discipline,
        width: _a4PortraitWidth,
        hidden: hidden,
      );

      for (final heading in headings) {
        final text = find.text(heading);
        final paragraph = tester.renderObject<RenderParagraph>(
          find.descendant(of: text, matching: find.byType(RichText)),
        );
        // Laid out at its full width, then drawn smaller to fit the cell.
        expect(
          paragraph.size.width,
          greaterThanOrEqualTo(paragraph.getMaxIntrinsicWidth(double.infinity)),
          reason: '$heading is cut off',
        );
        final cell = tester.getRect(
          find.ancestor(of: text, matching: find.byType(Container)).first,
        );
        final drawn = tester.getRect(text);
        expect(drawn.left, greaterThanOrEqualTo(cell.left), reason: heading);
        expect(drawn.right, lessThanOrEqualTo(cell.right), reason: heading);
      }
      expect(tester.takeException(), isNull);
    });
  }
}
