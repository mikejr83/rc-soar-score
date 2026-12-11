import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'support/fail_next_write.dart';
import 'support/interact.dart';
import 'support/launch_app.dart';

/// The landings manager's list row of the table called [name].
Finder _landingRow(String name) =>
    find.descendant(of: find.byType(ListTile), matching: find.text(name));

Finder _key(String key) => find.byKey(ValueKey(key));

/// A save fails once, keeps everything entered, and Retry saves it. Only how
/// the failure is armed differs by target (`support/fail_next_write.dart`):
/// the web run asks its test server, the Windows run arms its own embedded
/// server and needs `--dart-define=SOAR_SCORE_E2E_FAULTS=true`, which the
/// `scripts/e2e-contest` scripts pass. The Retry and Dismiss paths are also
/// covered by the landing editor widget tests.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('a failed save keeps the values and Retry saves once', (
    tester,
  ) async {
    await openMainPage(tester);
    await tapRail(tester, 'Landings');
    await pumpUntilFound(tester, _key('new-landing'));
    await tapVisible(tester, _key('new-landing'));
    await pumpUntilFound(tester, _key('landing-name'));
    await enterIn(tester, _key('landing-name'), 'E2E Retried Table');
    await enterIn(tester, _key('entry-label-0'), 'Inside 2 m');
    await enterIn(tester, _key('entry-points-0'), '20');

    // The next write fails once.
    await armFailNextWrite();

    await tapVisible(tester, _key('save-landing'));
    await pumpUntilFound(tester, _key('save-error'));
    expect(
      (_key('save-error').evaluate().single.widget as Text).data,
      contains('Everything you entered is kept'),
    );
    // Still on the editor with every value.
    expect(
      tester.widget<TextFormField>(_key('landing-name')).controller!.text,
      'E2E Retried Table',
    );

    // Retry sends the same table and returns to the list, once.
    await tapVisible(tester, find.text('Retry'));
    await pumpUntilFound(tester, _landingRow('E2E Retried Table'));
    expect(_landingRow('E2E Retried Table'), findsOneWidget);
  });
}
