import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soar_score_contest/l10n/app_localization_delegates.dart';
import 'package:soar_score_contest/l10n/app_localizations.dart';
import 'package:soar_score_contest/l10n/app_localizations_en.dart';
import 'package:soar_score_contest/services/pilot_import/pilot_import.dart';
import 'package:soar_score_contest/widgets/pilot_import/pilot_import_dialog.dart';

import '../../support/pilot_import_fakes.dart';

void main() {
  final l10n = AppLocalizationsEn();
  late FakePilotImportStore store;
  late List<Uri> opened;
  bool? result;

  setUp(() {
    store = FakePilotImportStore([
      profile(first: 'Erin', last: 'Existing', email: 'e@x.test'),
      profile(first: 'Sam', last: 'Samename'),
    ]);
    opened = [];
    result = null;
  });

  Future<void> open(WidgetTester tester, String? text) async {
    final controller = PilotImportController.csv(
      store: store,
      files: CsvPilotFiles(
        choose: () async => text == null
            ? null
            : CsvPilotFile(
                name: 'pilots.csv',
                readBytes: () async => utf8.encode(text),
              ),
      ),
    );
    addTearDown(controller.dispose);
    tester.view.physicalSize = const Size(1000, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: appLocalizationDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) => TextButton(
            key: const ValueKey('open'),
            onPressed: () async => result = await showDialog<bool>(
              context: context,
              builder: (_) => PilotImportDialog(
                controller: controller,
                opener: (uri) async {
                  opened.add(uri);
                  return true;
                },
              ),
            ),
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.tap(find.byKey(const ValueKey('open')));
    await tester.pumpAndSettle();
  }

  Future<void> choose(WidgetTester tester) async {
    await tester.tap(find.byKey(const ValueKey('pilot-import-choose-file')));
    await tester.pumpAndSettle();
  }

  const file =
      'first_name,last_name,email,club,shoe\n'
      'Nina,Newcomer,n@x.test,Club,9\n'
      'Erin,Existing,e@x.test,New Club,\n'
      'Sam,Samename,,,\n'
      ',NoFirst,,,\n'
      'Bad,Email,not-an-email,,\n'
      'Nina,Newcomer,n@x.test,,\n';

  testWidgets('waits on an explanation and does not open the chooser itself', (
    tester,
  ) async {
    await open(tester, file);

    expect(find.text(l10n.pilotImportCsvTitle), findsOneWidget);
    expect(find.text(l10n.pilotImportCsvIntro), findsOneWidget);
    expect(find.byKey(const ValueKey('pilot-import-confirm')), findsNothing);

    await tester.tap(find.byKey(const ValueKey('pilot-import-schema-link')));
    await tester.tap(find.byKey(const ValueKey('pilot-import-template-link')));
    expect(opened.map((u) => u.toString()), [
      pilotCsvSchemaUrl,
      pilotCsvTemplateUrl,
    ]);
    expect(pilotCsvSchemaUrl, endsWith('docs/import-pilots-from-csv.md'));
    expect(pilotCsvTemplateUrl, endsWith('docs/pilots-template.csv'));
  });

  testWidgets('cancelling the chooser keeps the dialog open', (tester) async {
    await open(tester, null);
    await choose(tester);

    expect(find.byKey(const ValueKey('pilot-import-dialog')), findsOneWidget);
    expect(find.byKey(const ValueKey('pilot-import-choose-file')), findsOne);
  });

  testWidgets('reviews rows with CSV wording, and saves without links', (
    tester,
  ) async {
    await open(tester, file);
    await choose(tester);

    // Erin matches by email, Sam by name only, the repeat Nina by row.
    Finder total(String text) => find.descendant(
      of: find.byKey(const ValueKey('pilot-import-plan')),
      matching: find.text(text),
    );
    expect(total(l10n.importWizardTotalUpdated(1)), findsOneWidget);
    expect(find.text(l10n.importWizardMaybeHint), findsOneWidget);
    expect(total(l10n.importWizardTotalNew(2)), findsOneWidget);
    expect(find.byKey(const ValueKey('pilot-import-maybe')), findsOneWidget);
    expect(
      find.textContaining(l10n.pilotImportCsvDuplicateOfRow(2)),
      findsOneWidget,
    );
    // Notes: row 5 has no first name, row 6 has a bad email, `shoe` unused.
    expect(find.text(l10n.pilotImportCsvSkippedRows(1, '5')), findsOneWidget);
    expect(find.text(l10n.pilotImportCsvBadEmails(1, '6')), findsOneWidget);
    expect(find.text(l10n.pilotImportCsvUnusedColumns('shoe')), findsOneWidget);
    // No GliderScore-only wording.
    expect(find.textContaining('GliderScore'), findsNothing);
    expect(
      find.byKey(const ValueKey('pilot-import-row-2'), skipOffstage: false),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const ValueKey('pilot-import-confirm')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('pilot-import-result')), findsOneWidget);
    expect(store.rememberedLinks, [false]);

    await tester.tap(find.byKey(const ValueKey('pilot-import-done')));
    await tester.pumpAndSettle();
    expect(result, isTrue);
  });

  testWidgets('says why a file was refused', (tester) async {
    await open(tester, 'first_name\nNina\n');
    await choose(tester);

    expect(
      find.text(l10n.pilotImportCsvMissingColumn('last_name')),
      findsOneWidget,
    );
    final confirm = tester.widget<FilledButton>(
      find.byKey(const ValueKey('pilot-import-confirm')),
    );
    expect(confirm.onPressed, isNull);
  });

  testWidgets('names the pilot limit for a file with too many rows', (
    tester,
  ) async {
    final rows = [
      'first_name,last_name',
      for (var i = 0; i < 201; i++) 'P$i,Q$i',
    ].join('\n');
    await open(tester, rows);
    await choose(tester);

    expect(find.text(l10n.pilotImportCsvTooManyRows(201, 200)), findsOneWidget);
  });
}
