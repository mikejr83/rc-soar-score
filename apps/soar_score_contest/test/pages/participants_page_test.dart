import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:soar_score_contest/l10n/app_localizations_en.dart';
import 'package:soar_score_core/soar_score_core.dart';

import 'package:soar_score_contest/services/pilot_import/pilot_import.dart';

import '../support/participant_test_support.dart';
import '../support/pilot_import_fakes.dart' show FakePilotImportStore;

/// The list row for [name]. The detail pane repeats the selected
/// participant's name, so look inside the list tiles only.
Finder _row(String name) => find.widgetWithText(ListTile, name);

void main() {
  final l10n = AppLocalizationsEn();

  group('GliderScore pilot import', () {
    tearDown(() => PilotImportStore.current = null);

    testWidgets('has no import button when the build has no store', (
      tester,
    ) async {
      final client = clientFor(
        (_) async => json({
          'participants': [profile('Ada', 'Lovelace').toJson()],
        }),
      );
      await tester.pumpWidget(participantsApp(client));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('import-pilots')), findsNothing);
    });

    testWidgets('offers the import with participants and with none', (
      tester,
    ) async {
      PilotImportStore.current = FakePilotImportStore(const []);
      for (final list in [
        <Object?>[],
        [profile('Ada', 'Lovelace').toJson()],
      ]) {
        final client = clientFor((_) async => json({'participants': list}));
        await tester.pumpWidget(participantsApp(client));
        await tester.pumpAndSettle();
        expect(find.byKey(const ValueKey('import-pilots')), findsOneWidget);
        expect(find.text('Import pilots from GliderScore…'), findsOneWidget);
      }
    });
  });

  group('CSV pilot import', () {
    tearDown(() => PilotImportStore.current = null);

    testWidgets('is offered beside GliderScore, with a hint when empty', (
      tester,
    ) async {
      PilotImportStore.current = FakePilotImportStore(const []);
      final client = clientFor(
        (_) async => json({'participants': <Object?>[]}),
      );
      await tester.pumpWidget(participantsApp(client));
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('import-pilots')), findsOneWidget);
      expect(find.byKey(const ValueKey('import-pilots-csv')), findsOneWidget);
      expect(find.text(l10n.pilotImportCsvButton), findsOneWidget);
      expect(find.text(l10n.participantsEmptyImportHint), findsOneWidget);
    });

    testWidgets('is the only import where the store reads CSV only', (
      tester,
    ) async {
      PilotImportStore.current = FakePilotImportStore(const [])
        ..sources = {PilotImportSource.csv};
      final client = clientFor(
        (_) async => json({
          'participants': [profile('Ada', 'Lovelace').toJson()],
        }),
      );
      await tester.pumpWidget(participantsApp(client));
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('import-pilots')), findsNothing);
      expect(find.byKey(const ValueKey('import-pilots-csv')), findsOneWidget);
    });

    testWidgets('has no CSV button or hint without a store', (tester) async {
      final client = clientFor(
        (_) async => json({'participants': <Object?>[]}),
      );
      await tester.pumpWidget(participantsApp(client));
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('import-pilots-csv')), findsNothing);
      expect(find.text(l10n.participantsEmptyImportHint), findsNothing);
    });
  });

  testWidgets('lists the participants the API returns', (tester) async {
    final client = clientFor(
      (_) async => json({
        'participants': [
          profile('Ada', 'Lovelace', club: 'Front Range').toJson(),
          profile('Bo', 'Peep', n: 11).toJson(),
        ],
      }),
    );

    await tester.pumpWidget(participantsApp(client));
    await tester.pumpAndSettle();

    expect(_row('Ada Lovelace'), findsOneWidget);
    expect(_row('Bo Peep'), findsOneWidget);
    // The row shows the full name with the email below; no club, no email in
    // the title.
    expect(_row('ada@example.com'), findsOneWidget);
    expect(_row('Front Range'), findsNothing);
    expect(find.textContaining('Ada Lovelace ada@'), findsNothing);
    // The first participant is selected and shown in the detail pane.
    expect(find.text('Front Range'), findsNWidgets(2));
  });

  testWidgets('sorts by last name, then first name, ignoring case', (
    tester,
  ) async {
    final client = clientFor(
      (_) async => json({
        'participants': [
          profile('Zed', 'smith', n: 10).toJson(),
          profile('Ann', 'Walker', n: 11).toJson(),
          profile('Bea', 'Smith', n: 12).toJson(),
          profile('Cal', 'Adams', n: 13).toJson(),
        ],
      }),
    );

    await tester.pumpWidget(participantsApp(client));
    await tester.pumpAndSettle();

    final names = tester
        .widgetList<ListTile>(find.byType(ListTile))
        .map((tile) => (tile.title! as Text).data)
        .toList();
    expect(names, ['Cal Adams', 'Bea Smith', 'Zed smith', 'Ann Walker']);
  });

  testWidgets('the search box filters on name, email, FAI and national ID', (
    tester,
  ) async {
    ParticipantProfile withIds(
      String first,
      String last,
      int n, {
      String? fai,
      String? national,
    }) {
      final base = profile(first, last, n: n);
      return ParticipantProfile(
        id: base.id,
        ownerAccountId: base.ownerAccountId,
        firstName: first,
        lastName: last,
        email: base.email,
        faiNumber: fai,
        nationalOrgId: national,
        createdAt: base.createdAt,
        updatedAt: base.updatedAt,
      );
    }

    final client = clientFor(
      (_) async => json({
        'participants': [
          withIds('Ada', 'Lovelace', 10, fai: 'FAI-1001', national: 'AMA 555'),
          withIds('Bo', 'Peep', 11, fai: 'FAI-2002', national: 'AMA 777'),
          withIds('Cy', 'Young', 12),
        ],
      }),
    );
    Future<void> search(String text) async {
      await tester.enterText(
        find.byKey(const ValueKey('participant-search')),
        text,
      );
      await tester.pumpAndSettle();
    }

    await tester.pumpWidget(participantsApp(client));
    await tester.pumpAndSettle();
    expect(find.byType(ListTile), findsNWidgets(3));

    await search('lovelace ada');
    expect(_row('Ada Lovelace'), findsOneWidget);
    expect(find.byType(ListTile), findsOneWidget);

    await search('BO@EXAMPLE');
    expect(_row('Bo Peep'), findsOneWidget);
    expect(find.byType(ListTile), findsOneWidget);

    await search('fai-2002');
    expect(_row('Bo Peep'), findsOneWidget);
    expect(find.byType(ListTile), findsOneWidget);

    await search('ama 555');
    expect(_row('Ada Lovelace'), findsOneWidget);
    expect(find.byType(ListTile), findsOneWidget);

    await search('zzz');
    expect(find.text(l10n.participantsNoMatch), findsOneWidget);

    await search('');
    expect(find.byType(ListTile), findsNWidgets(3));
  });

  testWidgets('shows the email as the subtitle, IDs and club in the detail, '
      'and copes with no email', (tester) async {
    final base = profile('Ada', 'Lovelace');
    final noEmail = ParticipantProfile(
      id: base.id,
      ownerAccountId: base.ownerAccountId,
      firstName: 'Ada',
      lastName: 'Lovelace',
      club: 'Front Range',
      faiNumber: 'FAI-1001',
      nationalOrgId: 'AMA 555',
      createdAt: base.createdAt,
      updatedAt: base.updatedAt,
    );
    final client = clientFor(
      (_) async => json({
        'participants': [noEmail.toJson()],
      }),
    );

    await tester.pumpWidget(participantsApp(client));
    await tester.pumpAndSettle();

    final tile = tester.widget<ListTile>(_row('Ada Lovelace'));
    expect(tile.subtitle, isNull);
    expect(find.text('FAI-1001'), findsOneWidget);
    expect(find.text('AMA 555'), findsOneWidget);
    // Under the name and in the Identification card.
    expect(find.text('Front Range'), findsNWidgets(2));
  });

  testWidgets('shows an empty state', (tester) async {
    final client = clientFor((_) async => json({'participants': []}));

    await tester.pumpWidget(participantsApp(client));
    await tester.pumpAndSettle();

    expect(find.text(l10n.participantsEmpty), findsOneWidget);
  });

  testWidgets('shows the failure and retries', (tester) async {
    var calls = 0;
    final client = clientFor((_) async {
      calls++;
      return calls == 1
          ? errorResponse(500, 'internal', 'Something broke.')
          : json({
              'participants': [profile('Ada', 'Lovelace').toJson()],
            });
    });

    await tester.pumpWidget(participantsApp(client));
    await tester.pumpAndSettle();
    expect(find.text(l10n.participantsLoadFailed), findsOneWidget);
    expect(find.text('Something broke.'), findsOneWidget);

    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(_row('Ada Lovelace'), findsOneWidget);
  });

  testWidgets('selecting a row shows that participant, and Edit opens the '
      'editor', (tester) async {
    final client = clientFor(
      (request) async => request.url.path.endsWith('/participants')
          ? json({
              'participants': [
                profile('Ada', 'Lovelace', club: 'Front Range').toJson(),
                profile('Bo', 'Peep', n: 11, club: 'Back Range').toJson(),
              ],
            })
          : json(profile('Bo', 'Peep', n: 11).toJson()),
    );
    useTallWindow(tester);

    await tester.pumpWidget(participantsApp(client));
    await tester.pumpAndSettle();
    expect(find.text('Front Range'), findsNWidgets(2));

    await tester.tap(_row('Bo Peep'));
    await tester.pumpAndSettle();
    expect(find.text('Back Range'), findsNWidgets(2));
    expect(find.text('Front Range'), findsNothing);

    await tester.tap(find.byKey(const ValueKey('edit-participant')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('first-name')), findsOneWidget);
  });

  testWidgets('a narrow window shows the list, then the detail with a back '
      'button', (tester) async {
    tester.view.physicalSize = const Size(600, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final client = clientFor(
      (_) async => json({
        'participants': [profile('Ada', 'Lovelace').toJson()],
      }),
    );

    await tester.pumpWidget(participantsApp(client));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('edit-participant')), findsNothing);

    await tester.tap(_row('Ada Lovelace'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('edit-participant')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('participant-detail-back')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('edit-participant')), findsNothing);
    expect(_row('Ada Lovelace'), findsOneWidget);
  });

  testWidgets('delete asks first, then removes the participant', (
    tester,
  ) async {
    final requests = <http.Request>[];
    final client = clientFor((request) async {
      if (request.method == 'DELETE') {
        return http.Response('', 204);
      }
      return json({
        'participants': [profile('Ada', 'Lovelace').toJson()],
      });
    }, requests: requests);

    await tester.pumpWidget(participantsApp(client));
    await tester.pumpAndSettle();
    await tester.tap(
      find.byTooltip(l10n.participantsDeleteTooltip('Ada Lovelace')),
    );
    await tester.pumpAndSettle();
    expect(find.text(l10n.participantsDeleteTitle), findsOneWidget);
    expect(requests.where((r) => r.method == 'DELETE'), isEmpty);

    await tester.tap(find.text(l10n.participantsDeleteConfirm));
    await tester.pumpAndSettle();
    expect(requests.where((r) => r.method == 'DELETE'), hasLength(1));
  });

  testWidgets('delete shows the server reason when it is refused', (
    tester,
  ) async {
    final client = clientFor((request) async {
      if (request.method == 'DELETE') {
        return errorResponse(
          409,
          'participant_in_use',
          'The participant is in a contest.',
        );
      }
      return json({
        'participants': [profile('Ada', 'Lovelace').toJson()],
      });
    });

    await tester.pumpWidget(participantsApp(client));
    await tester.pumpAndSettle();
    await tester.tap(
      find.byTooltip(l10n.participantsDeleteTooltip('Ada Lovelace')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.participantsDeleteConfirm));
    await tester.pumpAndSettle();

    expect(find.text('The participant is in a contest.'), findsOneWidget);
    expect(_row('Ada Lovelace'), findsOneWidget);
  });
}
