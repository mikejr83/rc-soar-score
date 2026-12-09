import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'support/interact.dart';
import 'support/launch_app.dart';
import 'support/open_demo_contest.dart';
import 'support/pump_until_gone.dart';

/// A ready demo contest: a drawn matrix, nothing scored yet.
const _contest = 'Front Range F5J Open';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  // The Scoring Sheet's options are a local setting that must start from a
  // clean install, and this must not extend the lifecycle journey (which
  // already covers the Draw Matrix's remembered option), so it is a
  // standalone file rather than a journey step.
  testWidgets('the Scoring Sheet remembers its options across reopenings', (
    tester,
  ) async {
    await openMainPage(tester);
    await openContest(tester, _contest);
    await tapRail(tester, 'Reports');
    await pumpUntilFound(tester, find.text('Reports are built from'));
    await tapVisible(tester, find.byKey(const ValueKey('report-open-sheet')));
    await pumpUntilFound(tester, find.byKey(const ValueKey('viewer-title')));

    final club = _checkbox('sheet-club');
    // Start from a known value, whatever an earlier run left stored.
    if (tester.widget<CheckboxListTile>(club).value == true) {
      await tapVisible(tester, club);
      await tester.pump(const Duration(milliseconds: 300));
    }
    expect(tester.widget<CheckboxListTile>(club).value, isFalse);

    // Change the option; it is written to the account's stored options.
    await tapVisible(tester, club);
    await tester.pump(const Duration(milliseconds: 300));
    expect(tester.widget<CheckboxListTile>(club).value, isTrue);

    // Back to Reports, then reopen: the option comes back on.
    await tapVisible(tester, find.byKey(viewerLeadKey()));
    await pumpUntilGone(tester, find.byKey(viewerLeadKey()));
    await pumpUntilFound(tester, find.text('Reports are built from'));
    await tapVisible(tester, find.byKey(const ValueKey('report-open-sheet')));
    await pumpUntilFound(tester, find.byKey(const ValueKey('viewer-title')));
    expect(tester.widget<CheckboxListTile>(club).value, isTrue);
  });
}

/// The checkbox inside the report option keyed [key].
Finder _checkbox(String key) => find.descendant(
  of: find.byKey(ValueKey(key)),
  matching: find.byType(CheckboxListTile),
);
