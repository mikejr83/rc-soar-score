import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soar_score_contest/l10n/app_localizations_en.dart';
import 'package:soar_score_contest/services/pilot_import/pilot_import.dart';
import 'package:soar_score_contest/widgets/participants/participant_source_label.dart';
import 'package:soar_score_core/soar_score_core.dart';

import '../support/interact.dart';
import '../support/launch_app.dart';
import '../support/participant_extras.dart';
import '../support/participant_form.dart';
import '../support/pump_until_gone.dart';
import 'journey.dart';

Finder _key(String key) => find.byKey(ValueKey(key));

/// Imports pilots from a GliderScore file into the participants manager,
/// repeatedly, including a changed pilot. Native only: the web build holds no local participants.
///
/// The file chooser and the GliderScore reader are replaced because a journey
/// cannot drive the system dialog or has an `.mdb` to read; everything after
/// that (review, saving, the list) is the real thing.
Future<void> importPilotsFromGliderScore(
  WidgetTester tester,
  JourneyContext data,
) async {
  final l10n = AppLocalizationsEn();
  final zoe = data.roster.first;
  final milo = data.roster[1];
  const newPilot = (first: 'Gina', last: 'Glidertest');
  const gsEmail = 'gina.glidertest@e2e.example';
  var sourceClub = 'E2E GS Club';

  final original = GliderScoreFiles.current;
  addTearDown(() => GliderScoreFiles.current = original);
  GliderScoreFiles.current = GliderScoreFiles(
    choose: () async => r'C:\E2E\Contest.mdb',
    read: (client, path) async => GliderScoreImportResult(
      id: Id.create(),
      sourceDbFile: 'Contest.mdb',
      tables: [
        GliderScoreTable(
          name: 'Pilots',
          rowCount: 4,
          rowCapExceeded: false,
          rows: [
            {
              'PilotNo': 1,
              'FirstName': newPilot.first,
              'LastName': newPilot.last,
              'Email': gsEmail,
              'Club': sourceClub,
              'Country': 'USA',
            },
            // The same person as a participant the journey made, found by email.
            {
              'PilotNo': 2,
              'FirstName': zoe.first,
              'LastName': zoe.last,
              'Email': zoe.email,
              'Club': 'E2E GS Club',
            },
            // Only the name matches, so a person decides.
            {'PilotNo': 3, 'FirstName': milo.first, 'LastName': milo.last},
            // GliderScore's own test pilot.
            {'PilotNo': 4, 'FirstName': 'Test', 'LastName': 'ZZPilot'},
          ],
        ),
      ],
    ),
  );

  await goToMainPage(tester);
  await openParticipantsManager(tester);

  // First import: one new, one updated, one left for a decision (skipped).
  await tapVisible(tester, _key('import-pilots'));
  await pumpUntilFound(tester, _key('pilot-import-confirm'));
  expect(find.text(l10n.pilotImportNewHeading(1)), findsOneWidget);
  expect(find.text(l10n.pilotImportUpdateHeading(1)), findsOneWidget);
  expect(find.text(l10n.pilotImportMaybeHeading(1)), findsOneWidget);
  expect(find.textContaining('1 GliderScore test pilot'), findsOneWidget);
  // The maybe pilot's dropdown shows each choice once picked, and ends back
  // on Skip so the counts below hold.
  expect(find.text(l10n.pilotImportMaybeHint), findsOneWidget);
  Future<void> pickChoice(int pilotNo, String label) async {
    await tapVisible(tester, _key('pilot-import-choice-$pilotNo'));
    await pumpUntilFound(tester, find.text(label).last);
    await tester.tap(find.text(label).last);
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: _key('pilot-import-choice-$pilotNo'),
        matching: find.text(label),
      ),
      findsOneWidget,
    );
  }

  await pickChoice(3, l10n.pilotImportChoiceAdd);
  await pickChoice(
    3,
    l10n.pilotImportChoiceUpdate('${milo.first} ${milo.last}'),
  );
  await tapVisible(tester, _key('pilot-import-confirm'));
  await pumpUntilFound(tester, _key('pilot-import-result'));
  expect(find.text(l10n.pilotImportDone(1, 1, 1, 0)), findsOneWidget);
  await tapVisible(tester, _key('pilot-import-done'));
  await pumpUntilGone(tester, _key('pilot-import-dialog'));

  final name = '${newPilot.first} ${newPilot.last}';
  await searchParticipants(tester, name);
  final row = participantRow(name);
  await pumpUntilFound(tester, row);
  await tapVisible(tester, row);
  await pumpUntilFound(tester, find.text(gsEmail));
  expect(find.text('E2E GS Club'), findsWidgets);

  // Second import of the same file: nobody is added twice.
  await tapVisible(tester, _key('import-pilots'));
  await pumpUntilFound(tester, _key('pilot-import-confirm'));
  expect(find.text(l10n.pilotImportNewHeading(1)), findsNothing);
  expect(find.text(l10n.pilotImportUpdateHeading(3)), findsOneWidget);
  expect(
    find.textContaining(l10n.pilotImportLinkedTo('${milo.first} ${milo.last}')),
    findsOneWidget,
  );
  await tapVisible(tester, _key('pilot-import-confirm'));
  await pumpUntilFound(tester, _key('pilot-import-result'));
  expect(find.text(l10n.pilotImportDone(0, 0, 3, 0)), findsOneWidget);
  await tapVisible(tester, _key('pilot-import-done'));
  await pumpUntilGone(tester, _key('pilot-import-dialog'));

  // A source change is shown and requires an explicit choice before saving.
  // The pilot is a remembered link, so its row is a dropdown (as for any
  // remembered pilot), and it waits on Skip until the director picks.
  sourceClub = 'Updated GS Club';
  await tapVisible(tester, _key('import-pilots'));
  await pumpUntilFound(tester, _key('pilot-import-row-1'));
  expect(find.textContaining(l10n.pilotImportSourceChanged), findsOneWidget);
  expect(
    find.descendant(
      of: _key('pilot-import-choice-1'),
      matching: find.text(l10n.pilotImportChoiceSkip),
    ),
    findsOneWidget,
  );
  await pickChoice(1, l10n.pilotImportChoiceUpdate(name));
  await tapVisible(tester, _key('pilot-import-confirm'));
  await pumpUntilFound(tester, _key('pilot-import-result'));
  await tapVisible(tester, _key('pilot-import-done'));
  await pumpUntilGone(tester, _key('pilot-import-dialog'));
}

/// Imports pilots from a CSV file into the participants manager, twice.
/// Runs on both builds: native saves locally, web through the API.
///
/// The file chooser is replaced because a journey cannot drive the system
/// dialog; reading, the review, saving and the list are the real thing.
Future<void> importPilotsFromCsv(
  WidgetTester tester,
  JourneyContext data,
) async {
  final l10n = AppLocalizationsEn();
  final zoe = data.roster.first;
  const newPilot = (first: 'Cora', last: 'Csvtest');
  const csvEmail = 'cora.csvtest@e2e.example';

  final original = CsvPilotFiles.current;
  addTearDown(() => CsvPilotFiles.current = original);
  CsvPilotFiles.current = CsvPilotFiles(
    choose: () async => CsvPilotFile(
      name: 'pilots.csv',
      readBytes: () async => utf8.encode(
        'first_name,last_name,email,club,country\n'
        '${newPilot.first},${newPilot.last},$csvEmail,E2E CSV Club,USA\n'
        // The same person as a participant the journey made, found by email.
        '${zoe.first},${zoe.last},${zoe.email},,\n'
        // No first name: left out, and the review says which row.
        ',Nameless,,,\n',
      ),
    ),
  );

  await goToMainPage(tester);
  await openParticipantsManager(tester);

  // First import: one new pilot, one already there with nothing new.
  await tapVisible(tester, _key('import-pilots-csv'));
  await pumpUntilFound(tester, _key('pilot-import-choose-file'));
  expect(find.text(l10n.pilotImportCsvIntro), findsOneWidget);
  await tapVisible(tester, _key('pilot-import-choose-file'));
  await pumpUntilFound(tester, _key('pilot-import-confirm'));
  expect(find.text(l10n.pilotImportNewHeading(1)), findsOneWidget);
  expect(find.text(l10n.pilotImportUpdateHeading(1)), findsOneWidget);
  expect(find.text(l10n.pilotImportCsvSkippedRows(1, '4')), findsOneWidget);
  await tapVisible(tester, _key('pilot-import-confirm'));
  await pumpUntilFound(tester, _key('pilot-import-result'));
  expect(find.text(l10n.pilotImportDone(1, 0, 1, 0)), findsOneWidget);
  await tapVisible(tester, _key('pilot-import-done'));
  await pumpUntilGone(tester, _key('pilot-import-dialog'));

  final name = '${newPilot.first} ${newPilot.last}';
  await searchParticipants(tester, name);
  final row = participantRow(name);
  await pumpUntilFound(tester, row);
  await tapVisible(tester, row);
  await pumpUntilFound(tester, find.text(csvEmail));
  expect(find.text('E2E CSV Club'), findsWidgets);

  // Second import of the same file: nobody is added twice.
  await tapVisible(tester, _key('import-pilots-csv'));
  await pumpUntilFound(tester, _key('pilot-import-choose-file'));
  await tapVisible(tester, _key('pilot-import-choose-file'));
  await pumpUntilFound(tester, _key('pilot-import-confirm'));
  expect(find.text(l10n.pilotImportNewHeading(1)), findsNothing);
  expect(find.text(l10n.pilotImportUpdateHeading(2)), findsOneWidget);
  await tapVisible(tester, _key('pilot-import-confirm'));
  await pumpUntilFound(tester, _key('pilot-import-result'));
  expect(find.text(l10n.pilotImportDone(0, 0, 2, 0)), findsOneWidget);
  await tapVisible(tester, _key('pilot-import-done'));
  await pumpUntilGone(tester, _key('pilot-import-dialog'));
}

/// Imports pilots from a CSV file, then finds the pilot account of one of
/// them in the pilot directory and links it. Web only: the web build signs in
/// as a director and the test server lists the directory pilot (see
/// `apps/soar_score_server/tool/e2e_directory.dart`); the native build is
/// signed out and has no directory.
Future<void> importPilotsAndFindAccounts(
  WidgetTester tester,
  JourneyContext data,
) async {
  final l10n = AppLocalizationsEn();
  const listed = (first: 'Iris', last: 'Lund', email: 'iris.lund@example.com');
  const unlisted = (first: 'Nora', last: 'Notlisted');

  final original = CsvPilotFiles.current;
  addTearDown(() => CsvPilotFiles.current = original);
  CsvPilotFiles.current = CsvPilotFiles(
    choose: () async => CsvPilotFile(
      name: 'pilots-with-accounts.csv',
      readBytes: () async => utf8.encode(
        'first_name,last_name,email\n'
        '${listed.first},${listed.last},${listed.email}\n'
        // Has an email, but no listed pilot account holds it.
        '${unlisted.first},${unlisted.last},nora.notlisted@e2e.example\n',
      ),
    ),
  );

  await goToMainPage(tester);
  await openParticipantsManager(tester);
  await tapVisible(tester, _key('import-pilots-csv'));
  await pumpUntilFound(tester, _key('pilot-import-choose-file'));
  await tapVisible(tester, _key('pilot-import-choose-file'));
  await pumpUntilFound(tester, _key('pilot-import-confirm'));
  await tapVisible(tester, _key('pilot-import-confirm'));
  await pumpUntilFound(tester, _key('pilot-import-result'));
  expect(find.text(l10n.pilotImportDone(2, 0, 0, 0)), findsOneWidget);

  // The step is an offer: nothing is looked up until the director asks.
  expect(find.text(l10n.pilotAccountsOffer), findsOneWidget);
  await tapVisible(tester, _key('pilot-accounts-find'));
  await pumpUntilFound(tester, _key('pilot-accounts-link'));
  expect(find.text(l10n.pilotAccountsFoundHeading(1)), findsOneWidget);
  expect(find.text('${listed.first} ${listed.last}'), findsWidgets);
  expect(find.text('${unlisted.first} ${unlisted.last}'), findsNothing);

  await tapVisible(tester, _key('pilot-accounts-link'));
  await pumpUntilFound(tester, _key('pilot-accounts-linked'));
  expect(find.text(l10n.pilotAccountsLinked(1)), findsOneWidget);
  await tapVisible(tester, _key('pilot-import-done'));
  await pumpUntilGone(tester, _key('pilot-import-dialog'));

  // The linked pilot is a directory copy, so the list marks them Remote; the
  // other stays Local.
  final name = '${listed.first} ${listed.last}';
  await searchParticipants(tester, name);
  await pumpUntilFound(tester, participantRow(name));
  await pumpUntilFound(
    tester,
    find.byWidgetPredicate(
      (w) =>
          w is ParticipantSourceLabel &&
          w.label == l10n.participantsLabelRemote,
      description: 'Remote source label',
    ),
  );
}
