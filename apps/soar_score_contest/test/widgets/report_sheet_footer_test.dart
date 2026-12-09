import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soar_score_contest/services/reports/result_status.dart';
import 'package:soar_score_contest/services/reports/viewer/page_setup.dart';
import 'package:soar_score_contest/widgets/reports/viewer/report_sheet_page.dart';

Future<void> _pump(WidgetTester tester, {ResultStatus? status}) async {
  const setup = PageSetup(PaperSize.letter, PageOrientation.portrait);
  tester.view.physicalSize = const Size(900, 1200);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: Center(
          child: ReportSheetPage(
            setup: setup,
            title: 'Flight Matrix - Gator Cup',
            subtitle: 'Lake Wales, Florida',
            detail: null,
            reportName: 'Draw Matrix',
            pageNumber: 1,
            pageCount: 12,
            generated: 'Generated 23 Oct 2026, 17:40',
            status: status,
            body: const SizedBox.shrink(),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  for (final status in [
    null,
    ResultStatus.preliminary,
    ResultStatus.official,
  ]) {
    testWidgets('the generated time is centred on the page ($status)', (
      tester,
    ) async {
      await _pump(tester, status: status);
      final page = tester.getRect(find.byType(ReportSheetPage));
      final generated = tester.getRect(
        find.text('Generated 23 Oct 2026, 17:40'),
      );
      expect(generated.center.dx, closeTo(page.center.dx, 0.5));
    });
  }

  // The left, generated and status texts must sit on the same line: the
  // generated time used to float above the other two columns.
  for (final status in [
    ResultStatus.preliminary,
    ResultStatus.official,
  ]) {
    testWidgets('the footer columns sit on the same line ($status)', (
      tester,
    ) async {
      await _pump(tester, status: status);
      final left = tester.getRect(find.text('Draw Matrix · Page 1 of 12'));
      final generated = tester.getRect(
        find.text('Generated 23 Oct 2026, 17:40'),
      );
      // "PRELIMINARY" also appears in the header stamp (size 18); the footer
      // status word is the size-10 one.
      final statusWord =
          status == ResultStatus.official ? 'OFFICIAL' : 'PRELIMINARY';
      final statusText = tester.getRect(
        find.byWidgetPredicate(
          (w) => w is Text && w.data == statusWord && w.style?.fontSize == 10,
        ),
      );
      expect(generated.top, closeTo(left.top, 0.5));
      expect(statusText.top, closeTo(left.top, 0.5));
    });
  }
}
