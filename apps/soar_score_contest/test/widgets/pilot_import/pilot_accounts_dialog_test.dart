import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soar_score_api/soar_score_api.dart';
import 'package:soar_score_contest/l10n/app_localization_delegates.dart';
import 'package:soar_score_contest/l10n/app_localizations.dart';
import 'package:soar_score_contest/l10n/app_localizations_en.dart';
import 'package:soar_score_contest/services/participants/directory_updates.dart';
import 'package:soar_score_contest/services/pilot_import/pilot_account_finder.dart';
import 'package:soar_score_contest/services/pilot_import/pilot_import.dart';
import 'package:soar_score_contest/widgets/pilot_import/pilot_import_dialog.dart';
import 'package:soar_score_ui_storage/soar_score_ui_storage.dart';

import '../../support/pilot_import_fakes.dart';

/// The "Find pilot accounts" step on the done screen of a CSV import (#1154).
void main() {
  final l10n = AppLocalizationsEn();
  late FakePilotImportStore store;
  late List<String> lookedUp;
  late List<String> copied;
  late bool directoryDown;
  late int answerLookups; // lookups answered before a 429; -1 = all

  const file =
      'first_name,last_name,email\n'
      'Pat,Pilot,pat@example.com\n'
      'Bea,Bystander,bea@example.com\n';

  http.Response json(Object body, int status) => http.Response(
    jsonEncode(body),
    status,
    headers: {'content-type': 'application/json'},
  );

  PilotAccountFinder? finder() => PilotAccountFinder(
    DirectoryUpdates(
      hosted: ApiClient(
        baseUrl: Uri.parse('http://hosted.invalid'),
        tokenProvider: () async => 'token',
        httpClient: MockClient((request) async {
          final body = jsonDecode(request.body) as Map<String, Object?>;
          if (request.url.path.endsWith('/directory/lookups')) {
            lookedUp.add(body['value']! as String);
            if (answerLookups >= 0 && lookedUp.length > answerLookups) {
              return json({
                'error': {'code': 'rate_limited', 'message': 'slow'},
              }, 429);
            }
            if (directoryDown) {
              return json({
                'error': {'code': 'x', 'message': 'x'},
              }, 503);
            }
            final listed = body['value'] == 'pat@example.com';
            return json({
              'results': [
                if (listed)
                  {
                    'entry_id': '019c0000-0000-7000-8000-0000000000e1',
                    'first_name': 'Pat',
                    'last_name': 'Pilot',
                    'club': 'Listed Club',
                    'fai_number': null,
                    'national_org_id': null,
                    'city': null,
                    'state': null,
                    'country': null,
                    'email': null,
                    'email_available': false,
                  },
              ],
            }, 200);
          }
          copied.add(body['profile_id']! as String);
          return json({
            'entry_id': body['entry_id'],
            'first_name': 'Pat',
            'last_name': 'Pilot',
            'email_available': false,
          }, 200);
        }),
      ),
      local: ApiClient(
        baseUrl: Uri.parse('http://local.invalid'),
        tokenProvider: () async => 'token',
        httpClient: MockClient((_) async => http.Response('{}', 500)),
      ),
      store: BackendLocalUiStore(MemoryLocalUiBackend()),
      accountId: 'dana',
    ),
  );

  setUp(() {
    store = FakePilotImportStore([]);
    lookedUp = [];
    copied = [];
    directoryDown = false;
    answerLookups = -1;
  });

  Future<void> importFile(
    WidgetTester tester, {
    PilotAccountFinder? accountFinder,
  }) async {
    final controller = PilotImportController.csv(
      store: store,
      files: CsvPilotFiles(
        choose: () async => CsvPilotFile(
          name: 'pilots.csv',
          readBytes: () async => utf8.encode(file),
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
        home: PilotImportDialog(
          controller: controller,
          accountFinder: accountFinder,
        ),
      ),
    );
    await tester.tap(find.byKey(const ValueKey('pilot-import-choose-file')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('pilot-import-confirm')));
    await tester.pumpAndSettle();
  }

  Finder key(String k) => find.byKey(ValueKey(k));

  testWidgets('no offer without a directory', (tester) async {
    await importFile(tester);
    expect(key('pilot-import-result'), findsOneWidget);
    expect(key('pilot-accounts'), findsNothing);
  });

  testWidgets('nothing is asked until the director taps Find', (tester) async {
    await importFile(tester, accountFinder: finder());
    expect(find.text(l10n.pilotAccountsOffer), findsOneWidget);
    expect(lookedUp, isEmpty);
  });

  testWidgets('finds an account, links the chosen one and reports it', (
    tester,
  ) async {
    await importFile(tester, accountFinder: finder());
    await tester.tap(key('pilot-accounts-find'));
    await tester.pumpAndSettle();

    expect(lookedUp, ['pat@example.com', 'bea@example.com']);
    expect(find.text(l10n.pilotAccountsFoundHeading(1)), findsOneWidget);
    expect(find.text('Pat Pilot'), findsOneWidget);
    expect(find.text('Bea Bystander'), findsNothing);
    expect(find.text(l10n.pilotAccountsLinkButton(1)), findsOneWidget);

    await tester.tap(key('pilot-accounts-link'));
    await tester.pumpAndSettle();
    expect(copied, hasLength(1));
    expect(find.text(l10n.pilotAccountsLinked(1)), findsOneWidget);
    expect(key('pilot-accounts-link'), findsNothing);
  });

  testWidgets('an unticked account is not linked', (tester) async {
    await importFile(tester, accountFinder: finder());
    await tester.tap(key('pilot-accounts-find'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(CheckboxListTile).last);
    await tester.pump();
    final link = tester.widget<FilledButton>(key('pilot-accounts-link'));
    expect(link.onPressed, isNull);
    expect(copied, isEmpty);
  });

  testWidgets('linking waits until every pilot has been checked', (
    tester,
  ) async {
    answerLookups = 1;
    await importFile(tester, accountFinder: finder());
    await tester.tap(key('pilot-accounts-find'));
    await tester.pumpAndSettle();
    expect(find.text('Pat Pilot'), findsOneWidget);
    expect(key('pilot-accounts-not-checked'), findsOneWidget);
    expect(
      tester.widget<FilledButton>(key('pilot-accounts-link')).onPressed,
      isNull,
    );

    answerLookups = -1;
    await tester.tap(key('pilot-accounts-check-rest'));
    await tester.pumpAndSettle();
    expect(key('pilot-accounts-not-checked'), findsNothing);
    expect(
      tester.widget<FilledButton>(key('pilot-accounts-link')).onPressed,
      isNotNull,
    );
  });

  testWidgets('says when the directory cannot be reached', (tester) async {
    directoryDown = true;
    await importFile(tester, accountFinder: finder());
    await tester.tap(key('pilot-accounts-find'));
    await tester.pumpAndSettle();
    expect(find.text(l10n.pilotAccountsUnavailable), findsOneWidget);
  });
}
