import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soar_score_contest/l10n/app_localizations_en.dart';
import 'package:soar_score_contest/widgets/participants/participant_source_label.dart';

import '../support/interact.dart';
import '../support/launch_app.dart';
import '../support/participant_extras.dart';
import '../support/participant_form.dart';
import '../support/pump_until_gone.dart';
import 'competition_import_step.dart';
import 'journey.dart';
import 'pilot_import_step.dart';

/// `SOAR_SCORE_API_BASE_URL` names the web test server the directory hooks
/// live on; it is empty on the native build, where these steps do not run.
const String _apiBase = String.fromEnvironment('SOAR_SCORE_API_BASE_URL');

/// The listed directory pilot the editor adds by email (web only). The E2E
/// server seeds them and their listed entry (see
/// `apps/soar_score_server/tool/e2e_directory.dart`); the
/// `POST /__e2e/directory-update` hook changes their club and city.
const _directoryPilot = (
  first: 'Wren',
  last: 'Voss',
  email: 'wren.voss@example.com',
  club: 'Summit Soaring',
  city: 'Fort Lupton',
  state: 'CO',
  fai: 'FAI-3071245',
);

String get _directoryPilotName =>
    '${_directoryPilot.first} ${_directoryPilot.last}';

/// The editor's advisory shown while the email is blank: saving goes
/// through, but the person can't be invited or matched without it.
const String _noEmailWarning =
    'Without an email, they can’t get a self-scoring invitation by '
    'email (a QR code or link works too), and the app can’t match '
    'them to their account or a participant directory entry. You '
    'can still save without one.';

/// Asks the web test server to change the seeded pilot's club and city in the
/// pilot directory, so a director who already took their details sees the
/// "newer details" offer. Web only; the step that calls it is `webOnly`.
Future<void> _directoryUpdate({
  required String club,
  required String city,
}) async {
  final response = await http.post(
    Uri.parse('$_apiBase/__e2e/directory-update'),
    headers: const {'content-type': 'application/json'},
    body: jsonEncode({'pilot': 'a', 'club': club, 'city': city}),
  );
  expect(response.statusCode, 200);
}

/// Phase 2: the participants manager and editor, ending with a roster of new
/// people the wizard uses later.
Future<void> runParticipantsPhase(Journey journey, JourneyContext data) async {
  final tester = journey.tester;
  final zoeEmail = data.roster.first.email;

  Future<void> inManager(Future<void> Function() body) async {
    await goToMainPage(tester);
    await openParticipantsManager(tester);
    await body();
  }

  await journey.step(
    'New participants are added and show their details',
    () => inManager(() => _addNewParticipants(tester, data.roster)),
  );
  await journey.step(
    'Search finds a person by email',
    () => inManager(() => _searchByEmail(tester, zoeEmail)),
  );
  await journey.step(
    'An existing participant is edited',
    () => inManager(() => _editExistingParticipant(tester)),
  );
  await journey.step(
    'A repeated email cannot be created',
    () => inManager(() => _repeatedEmailCannotBeCreated(tester, zoeEmail)),
  );
  await journey.step(
    'Leaving the editor with changes asks first',
    () => inManager(() => _leavingWithChangesAsksFirst(tester)),
  );
  await journey.step(
    'Delete asks first',
    () => inManager(() => _deleteAsksFirst(tester)),
  );
  await journey.step(
    'A participant can be saved without an email',
    () => inManager(() => _saveWithoutEmail(tester)),
  );
  await journey.step(
    'A directory pilot is added from the editor and shows Remote (web)',
    () => inManager(() => _addDirectoryPilot(tester)),
    webOnly: true,
  );
  await journey.step(
    'Newer directory details are offered in a banner (web)',
    () => _directoryUpdateBanner(
      tester,
      club: 'Highline Soaring',
      city: 'Greeley',
    ),
    webOnly: true,
  );
  await journey.step(
    'The detail pane refresh offers the next update (web)',
    () => _directoryRefreshUpdate(
      tester,
      club: 'Columbine Soaring',
      city: 'Pueblo West',
    ),
    webOnly: true,
  );
  await journey.step(
    'Pilots are imported and source changes reviewed (native)',
    () => importPilotsFromGliderScore(tester, data),
    nativeOnly: true,
  );
  await journey.step(
    'Pilots are imported from a CSV file, twice',
    () => importPilotsFromCsv(tester, data),
  );
  await journey.step(
    'Pilot accounts are found for imported pilots and linked (web)',
    () => importPilotsAndFindAccounts(tester, data),
    webOnly: true,
  );
  await journey.step(
    'Competitions are imported as contests, twice (native)',
    () => importCompetitionsFromGliderScore(tester, data),
    nativeOnly: true,
  );
}

/// New participants are added in the manager and show their details.
Future<void> _addNewParticipants(
  WidgetTester tester,
  List<Person> people,
) async {
  const club = 'E2E Soaring';
  for (final person in people) {
    await tapVisible(tester, find.byKey(const ValueKey('add-participant')));
    await pumpUntilFound(tester, find.byKey(const ValueKey('first-name')));

    await enterIn(
      tester,
      find.byKey(const ValueKey('first-name')),
      person.first,
    );
    await enterIn(tester, find.byKey(const ValueKey('last-name')), person.last);
    await enterIn(tester, find.byKey(const ValueKey('email')), person.email);
    await enterIn(tester, editorField('Club'), club);
    await enterIn(tester, editorField('City'), 'Golden');
    await enterIn(tester, editorField('State/province'), 'CO');
    await saveParticipant(tester);
  }

  for (final person in people) {
    await searchParticipants(tester, person.last);
    final row = participantRow('${person.first} ${person.last}');
    await pumpUntilFound(tester, row);
    await tapVisible(tester, row);
    await pumpUntilFound(tester, find.text(person.email));
    expect(find.text(club), findsWidgets);
  }
}

/// The search finds a person by email, by part of it, and finds nobody for
/// an unknown one.
Future<void> _searchByEmail(WidgetTester tester, String zoeEmail) async {
  await searchParticipants(tester, zoeEmail);
  await pumpUntilFound(tester, participantRow('Zoe Whitfield'));

  await searchParticipants(tester, 'zoe.whitfield');
  await pumpUntilFound(tester, participantRow('Zoe Whitfield'));

  await searchParticipants(tester, 'nobody.here@e2e.example');
  await pumpUntilFound(tester, find.text('No participants match.'));
  expect(participantRow('Zoe Whitfield'), findsNothing);
}

/// An existing participant is edited and the change is shown.
Future<void> _editExistingParticipant(WidgetTester tester) async {
  // Avery Brooks is the first person of the demo roster.
  await searchParticipants(tester, 'Avery Brooks');
  final row = participantRow('Avery Brooks');
  await pumpUntilFound(tester, row);
  await tapVisible(tester, row);
  await pumpUntilFound(tester, find.text('Front Range Soaring'));

  await tapVisible(tester, find.byKey(const ValueKey('edit-participant')));
  await pumpUntilFound(tester, find.byKey(const ValueKey('first-name')));
  // Nothing changed yet, so the action bar is not shown.
  expect(find.byKey(const ValueKey('save-participant')), findsNothing);
  expect(
    tester
        .widget<TextField>(find.byKey(const ValueKey('first-name')))
        .controller!
        .text,
    'Avery',
  );

  await enterIn(
    tester,
    find.byKey(const ValueKey('email')),
    'avery.brooks@example.com',
  );
  await enterIn(tester, editorField('Club'), 'E2E Soaring Club');
  await enterIn(tester, editorField('City'), 'Evergreen');
  await saveParticipant(tester);

  await searchParticipants(tester, 'Avery Brooks');
  await tapVisible(tester, participantRow('Avery Brooks'));
  await pumpUntilFound(tester, find.text('E2E Soaring Club'));
  expect(find.text('Evergreen'), findsWidgets);
  expect(find.text('Front Range Soaring'), findsNothing);
}

/// A second person with an existing email stops at the decision: use the
/// existing person, or change the email. No separate profile can be made.
Future<void> _repeatedEmailCannotBeCreated(
  WidgetTester tester,
  String zoeEmail,
) async {
  await fillNewParticipant(tester, first: 'E2E', last: 'Twin', email: zoeEmail);
  await tapVisible(tester, find.byKey(const ValueKey('save-participant')));
  await pumpUntilFound(tester, find.byKey(const ValueKey('duplicate-notice')));
  expect(find.text('Someone with this email already exists'), findsOneWidget);
  expect(find.byKey(const ValueKey('create-separate')), findsNothing);

  // Use existing opens the editor of the person who already has the email.
  await tapVisible(tester, find.byKey(const ValueKey('use-existing')));
  await pumpUntilFound(
    tester,
    find.byWidgetPredicate(
      (w) =>
          w is TextField &&
          w.key == const ValueKey('last-name') &&
          w.controller!.text == 'Whitfield',
      description: 'last name field with Whitfield',
    ),
  );
  expect(
    tester
        .widget<TextField>(find.byKey(const ValueKey('email')))
        .controller!
        .text,
    zoeEmail,
  );
  // Nothing changed, so there is no bar to cancel from; leave by the rail.
  await tapRail(tester, 'Participants');
  await pumpUntilFound(tester, participantSearch);
  await searchParticipants(tester, 'E2E Twin');
  await pumpUntilFound(tester, find.text('No participants match.'));

  // Change the email goes back to the form; a different email saves.
  await fillNewParticipant(tester, first: 'E2E', last: 'Twin', email: zoeEmail);
  await tapVisible(tester, find.byKey(const ValueKey('save-participant')));
  await pumpUntilFound(tester, find.byKey(const ValueKey('duplicate-notice')));
  await tapVisible(tester, find.byKey(const ValueKey('change-email')));
  await pumpUntilFound(tester, find.byKey(const ValueKey('email')));
  await enterIn(
    tester,
    find.byKey(const ValueKey('email')),
    'e2e.twin@e2e.example',
  );
  await saveParticipant(tester);
  await searchParticipants(tester, 'E2E Twin');
  await pumpUntilFound(tester, participantRow('E2E Twin'));
  await searchParticipants(tester, 'Whitfield');
  await pumpUntilFound(tester, participantRow('Zoe Whitfield'));
}

/// Leaving the editor with changes asks first; Discard creates no one.
Future<void> _leavingWithChangesAsksFirst(WidgetTester tester) async {
  await fillNewParticipant(
    tester,
    first: 'E2E',
    last: 'Discarded',
    email: 'e2e.discarded@e2e.example',
  );

  // Keep editing leaves the editor and its values as they were.
  await tapVisible(tester, find.byKey(const ValueKey('cancel-participant')));
  await pumpUntilFound(tester, find.text('Discard changes?'));
  await tapVisible(tester, find.text('Keep editing'));
  await tester.pump(const Duration(milliseconds: 500));
  expect(find.text('Discard changes?'), findsNothing);
  expect(
    tester
        .widget<TextField>(find.byKey(const ValueKey('last-name')))
        .controller!
        .text,
    'Discarded',
  );

  // Discard returns to the manager without creating the person.
  await tapVisible(tester, find.byKey(const ValueKey('cancel-participant')));
  await pumpUntilFound(tester, find.text('Discard changes?'));
  await tapVisible(tester, find.text('Discard'));
  await pumpUntilFound(tester, participantSearch);
  await searchParticipants(tester, 'Discarded');
  await pumpUntilFound(tester, find.text('No participants match.'));
}

/// Deleting asks first; Cancel keeps the person, Delete removes them.
Future<void> _deleteAsksFirst(WidgetTester tester) async {
  await addParticipant(
    tester,
    first: 'E2E',
    last: 'Deleteme',
    email: 'e2e.deleteme@e2e.example',
  );
  await selectParticipant(tester, 'E2E Deleteme');

  await tapVisible(tester, find.byTooltip('Delete E2E Deleteme'));
  await pumpUntilFound(tester, find.text('Delete participant?'));
  await tapVisible(
    tester,
    find.descendant(
      of: find.byType(AlertDialog),
      matching: find.text('Cancel'),
    ),
  );
  await tester.pump(const Duration(milliseconds: 500));
  expect(find.text('Delete participant?'), findsNothing);
  expect(participantRow('E2E Deleteme'), findsOneWidget);

  await tapVisible(tester, find.byTooltip('Delete E2E Deleteme'));
  await pumpUntilFound(tester, find.text('Delete participant?'));
  await tapVisible(
    tester,
    find.descendant(
      of: find.byType(AlertDialog),
      matching: find.text('Delete'),
    ),
  );
  await pumpUntilFound(tester, find.text('No participants match.'));
  expect(participantRow('E2E Deleteme'), findsNothing);
}

/// A participant can be saved without an email. The editor warns why an
/// email is useful, but the save goes through and the saved profile shows
/// no email.
Future<void> _saveWithoutEmail(WidgetTester tester) async {
  await tapVisible(tester, find.byKey(const ValueKey('add-participant')));
  await pumpUntilFound(tester, find.byKey(const ValueKey('first-name')));
  await enterIn(tester, find.byKey(const ValueKey('first-name')), 'E2E');
  await enterIn(tester, find.byKey(const ValueKey('last-name')), 'Noemail');

  // The blank email warns without blocking and looks for no duplicate.
  expect(find.text(_noEmailWarning), findsOneWidget);
  expect(find.text('Checking for an existing participant…'), findsNothing);

  await saveParticipant(tester);

  await searchParticipants(tester, 'E2E Noemail');
  final row = participantRow('E2E Noemail');
  await pumpUntilFound(tester, row);
  await selectParticipant(tester, 'E2E Noemail');
  // The contact section shows the label with no email value.
  expect(
    find.text(AppLocalizationsEn().participantsEmailPrivate),
    findsOneWidget,
  );
  expect(find.text('—'), findsWidgets);
}

/// The manager list pane's chip that marks a participant as a directory copy.
Finder _remoteSourceLabel() => find.byWidgetPredicate(
  (w) =>
      w is ParticipantSourceLabel &&
      w.label == AppLocalizationsEn().participantsLabelRemote,
  description: 'Remote source label',
);

/// The editor finds the listed pilot by the typed email, the director takes
/// the pilot's details, and the saved participant shows as Remote. Web only:
/// the web build signs in as a director and the directory lives on the test
/// server; the native build is signed out and has no directory.
Future<void> _addDirectoryPilot(WidgetTester tester) async {
  final words = AppLocalizationsEn();
  await fillNewParticipant(
    tester,
    first: _directoryPilot.first,
    last: _directoryPilot.last,
    email: _directoryPilot.email,
  );
  // Leaving the email field runs the directory check for the typed keys.
  await tapVisible(tester, editorField('Club'));
  await pumpUntilFound(tester, find.byKey(const ValueKey('directory-notice')));
  expect(
    find.text(words.directoryListedNotice(_directoryPilotName)),
    findsOneWidget,
  );

  // Take the pilot's details; the typed email is never changed.
  await tapVisible(
    tester,
    find.widgetWithText(FilledButton, words.directoryUsePilotDetails),
  );
  await pumpUntilFound(tester, find.text(_directoryPilot.club));
  expect(
    tester
        .widget<TextField>(find.byKey(const ValueKey('email')))
        .controller!
        .text,
    _directoryPilot.email,
  );
  await saveParticipant(tester);

  // The saved participant is a directory copy, so the list marks it Remote.
  await searchParticipants(tester, _directoryPilotName);
  await pumpUntilFound(tester, participantRow(_directoryPilotName));
  await pumpUntilFound(tester, _remoteSourceLabel());
}

/// The seeded pilot's listed entry changes, and the manager offers the newer
/// details in a banner that the director accepts. Web only.
Future<void> _directoryUpdateBanner(
  WidgetTester tester, {
  required String club,
  required String city,
}) async {
  final words = AppLocalizationsEn();
  await _directoryUpdate(club: club, city: city);

  // Coming back to the manager re-checks the linked profile against the
  // directory; the changed entry shows in the banner.
  await goToMainPage(tester);
  await openParticipantsManager(tester);
  await pumpUntilFound(
    tester,
    find.byKey(const ValueKey('directory-update-banner')),
  );
  expect(find.text(words.directoryUpdateBannerTitle), findsOneWidget);

  final use = find.widgetWithText(
    TextButton,
    words.directoryUsePilotDetailsOf(_directoryPilotName),
  );
  await pumpUntilFound(tester, use);
  await tapVisible(tester, use);

  // The update is applied: the banner leaves and the details are the new ones.
  await pumpUntilGone(
    tester,
    find.byKey(const ValueKey('directory-update-banner')),
  );
  await selectParticipant(tester, _directoryPilotName);
  expect(find.text(club), findsWidgets);
  expect(find.text(city), findsWidgets);
}

/// The seeded pilot's listed entry changes again, and the detail pane's
/// refresh offers the newer details. Web only.
Future<void> _directoryRefreshUpdate(
  WidgetTester tester, {
  required String club,
  required String city,
}) async {
  final words = AppLocalizationsEn();

  // Open the manager and the detail pane before the entry changes, so there
  // is no banner to confuse this step's own.
  await goToMainPage(tester);
  await openParticipantsManager(tester);
  await selectParticipant(tester, _directoryPilotName);

  // The entry changes while the detail pane is open.
  await _directoryUpdate(club: club, city: city);

  // The detail pane's refresh re-checks the pilot and offers the update.
  await tapVisible(tester, find.byKey(const ValueKey('participant-refresh')));
  await pumpUntilFound(
    tester,
    find.byKey(const ValueKey('directory-update-banner')),
  );
  expect(find.text(words.directoryUpdateBannerTitle), findsOneWidget);

  final use = find.widgetWithText(
    TextButton,
    words.directoryUsePilotDetailsOf(_directoryPilotName),
  );
  await pumpUntilFound(tester, use);
  await tapVisible(tester, use);
  await pumpUntilGone(
    tester,
    find.byKey(const ValueKey('directory-update-banner')),
  );
  expect(find.text(club), findsWidgets);
  expect(find.text(city), findsWidgets);
}
