import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soar_score_contest/l10n/app_localization_delegates.dart';
import 'package:soar_score_contest/l10n/app_localizations.dart';
import 'package:soar_score_contest/services/storage/storage_monitor.dart';
import 'package:soar_score_contest/widgets/storage_indicator.dart';

Future<StorageMonitor> _pump(
  WidgetTester tester,
  Future<void> Function() probe,
) async {
  final monitor = StorageMonitor(probe: probe, pollInterval: null);
  addTearDown(monitor.dispose);
  await tester.pumpWidget(
    MaterialApp(
      localizationsDelegates: appLocalizationDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: StorageIndicator(monitor)),
    ),
  );
  await tester.pump();
  return monitor;
}

void main() {
  testWidgets('shows an icon and text when the storage is available', (
    tester,
  ) async {
    await _pump(tester, () async {});

    expect(find.text('Local storage · Available'), findsOneWidget);
    expect(find.byIcon(Icons.storage), findsOneWidget);
  });

  testWidgets('says so when the storage is unavailable, with the reason and '
      'a retry in the detail view', (tester) async {
    var broken = true;
    await _pump(tester, () async {
      if (broken) throw StateError('disk is gone');
    });
    expect(find.text('Local storage · Unavailable'), findsOneWidget);
    expect(find.byIcon(Icons.error_outline), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('storage-chip')));
    await tester.pumpAndSettle();
    expect(find.text('Status: Unavailable'), findsOneWidget);
    expect(find.textContaining('disk is gone'), findsOneWidget);
    expect(find.textContaining('Last observed: '), findsOneWidget);
    expect(find.text('Last observed: Never'), findsNothing);

    broken = false;
    await tester.tap(find.byKey(const ValueKey('storage-retry')));
    await tester.pumpAndSettle();
    expect(find.text('Status: Available'), findsOneWidget);
    expect(find.byKey(const ValueKey('storage-error')), findsNothing);
  });

  testWidgets('says Checking before the first answer, and the detail view '
      'says the storage was never observed', (tester) async {
    final gate = Completer<void>();
    await _pump(tester, () => gate.future);

    expect(find.text('Local storage · Checking'), findsOneWidget);
    expect(find.byIcon(Icons.sync), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('storage-chip')));
    await tester.pumpAndSettle();
    expect(find.text('Status: Checking'), findsOneWidget);
    expect(find.text('Last observed: Never'), findsOneWidget);

    gate.complete();
    await tester.pumpAndSettle();
    expect(find.text('Local storage · Available'), findsOneWidget);
    expect(find.text('Status: Available'), findsOneWidget);
    expect(find.text('Last observed: Never'), findsNothing);
  });

  testWidgets('the detail view of available storage shows when it last '
      'answered, offers a retry, and closes', (tester) async {
    await _pump(tester, () async {});

    await tester.tap(find.byKey(const ValueKey('storage-chip')));
    await tester.pumpAndSettle();

    expect(find.text('Status: Available'), findsOneWidget);
    expect(find.textContaining('Last observed: '), findsOneWidget);
    expect(find.text('Last observed: Never'), findsNothing);
    expect(find.byKey(const ValueKey('storage-error')), findsNothing);

    // Retry now re-checks and leaves the dialog open showing the state.
    await tester.tap(find.byKey(const ValueKey('storage-retry')));
    await tester.pumpAndSettle();
    expect(find.text('Status: Available'), findsOneWidget);
    expect(find.byType(AlertDialog), findsOneWidget);

    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('storage-dialog')), findsNothing);
  });
}
