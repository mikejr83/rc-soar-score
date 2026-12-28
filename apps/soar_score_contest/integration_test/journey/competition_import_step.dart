import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soar_score_contest/l10n/app_localizations_en.dart';
import 'package:soar_score_contest/services/pilot_import/pilot_import.dart';
import 'package:soar_score_core/soar_score_core.dart';

import '../support/interact.dart';
import '../support/launch_app.dart';
import '../support/open_demo_contest.dart';
import '../support/pump_until_gone.dart';
import '../support/sync_fixture.dart';
import 'gs_fixture_file_native.dart'
    if (dart.library.js_interop) 'gs_fixture_file_web.dart';
import 'journey.dart';

Finder _key(String key) => find.byKey(ValueKey(key));

const _spring = 'E2E GS Spring Open';
const _autumn = 'E2E GS Autumn Open';

GliderScoreImportResult _snapshot({int scoredRounds = 2}) {
  Map<String, Object?> comp(int no, String name, String cls, String date) => {
    'CompNo': no,
    'CompName': name,
    'GSCompClass': cls,
    'CompDate': date,
  };
  final tables = <String, List<Map<String, Object?>>>{
    'Comps': [
      comp(1, _spring, 'F5J', '06/14/26 00:00:00'),
      comp(2, 'E2E GS Old F3B', 'F3B', '05/01/25 00:00:00'),
      comp(3, 'E2E GS Empty Cup', 'F5J', '08/09/26 00:00:00'),
      comp(4, _autumn, 'DurALES', '04/09/24 00:00:00'),
    ],
    'CompPilots': [
      {'CompNo': 1, 'PilotNo': 101},
      {'CompNo': 1, 'PilotNo': 102},
      {'CompNo': 2, 'PilotNo': 101},
      {'CompNo': 4, 'PilotNo': 101},
      {'CompNo': 4, 'PilotNo': 102},
    ],
    'Pilots': [
      {
        'PilotNo': 101,
        'FirstName': 'Hal',
        'LastName': 'Hangtime',
        'Email': 'hal.hangtime@e2e.example',
      },
      {
        'PilotNo': 102,
        'FirstName': 'Ida',
        'LastName': 'Ironwing',
        'Email': 'ida.ironwing@e2e.example',
      },
    ],
    'Dur': [
      for (final no in [1, 3, 4]) {'CompNo': no, 'durTargetTime': 600},
    ],
    // Two rounds, one group of two, in an F5J competition (Spring) and an
    // ALES one (Autumn). The scores are what each calculator gives for these
    // flights, so the check against GliderScore's own score passes. 9:00
    // with a 50 point landing is 540 in F5J from 100 m and 590 in ALES;
    // 8:30 with a 30 point landing is 510 in F5J from 60 m and 540 in ALES.
    'Scores': [
      for (final compNo in [1, 4])
        for (var round = 1; round <= 2; round++)
          for (final pilot in [1, 2])
            {
              'CompNo': compNo,
              'TaskNo': 1,
              'RoundNo': round,
              'GroupNo': 1,
              'ReFlightNo': 0,
              'PilotNo': pilot + 100,
              'SeqNo': pilot,
              'OriginalRoundNo': round,
              if (round <= scoredRounds) ...{
                'Updated': 'True',
                'Time1Mins': pilot == 1 ? 900 : 830,
                // The F5J launch height; ALES has none.
                if (compNo == 1) 'FlightScoreDeduction': pilot == 1 ? 100 : 60,
                'Landing': pilot == 1 ? 50 : 30,
                'RawScore': compNo == 1
                    ? (pilot == 1 ? 540 : 510)
                    : (pilot == 1 ? 590 : 540),
              } else
                'Updated': 'False',
            },
    ],
  };
  return GliderScoreImportResult(
    id: Id.create(),
    sourceDbFile: 'E2E Contests.mdb',
    tables: [
      for (final e in tables.entries)
        GliderScoreTable(
          name: e.key,
          rows: e.value,
          rowCount: e.value.length,
          rowCapExceeded: false,
        ),
    ],
  );
}

/// Restores a GliderScore competition as a contest with its draw and scores,
/// goes through the same file again (nothing to import), then a later copy of it in
/// which the last round is not scored yet, which replaces the contest in
/// place. In between, a first upload without an answer blocks replacing it. Native only: the web build holds no local data.
///
/// The file chooser and the GliderScore reader are replaced, as for the pilot
/// import; the file itself is a stand-in that only gives the import something
/// to fingerprint. Everything after (review, saving, the contest) is real,
/// including the check of every score against GliderScore's.
Future<void> importCompetitionsFromGliderScore(
  WidgetTester tester,
  JourneyContext data,
) async {
  final l10n = AppLocalizationsEn();
  final path = await writeGliderScoreFixtureFile('E2E competitions 1');

  var scoredRounds = 2;
  final original = GliderScoreFiles.current;
  addTearDown(() => GliderScoreFiles.current = original);
  GliderScoreFiles.current = GliderScoreFiles(
    choose: () async => path,
    read: (client, _) async => _snapshot(scoredRounds: scoredRounds),
  );

  final next = _key('wizard-primary');

  /// Opens the wizard, reads the file and waits for its competitions.
  Future<void> openFile() async {
    await tapVisible(tester, _key('import-competitions'));
    await pumpUntilFound(tester, _key('import-choose-file'));
    await tapVisible(tester, next);
    await pumpUntilFound(tester, _key('competition-import-chosen'));
  }

  Future<void> toReview() async {
    await tapVisible(tester, next);
    await pumpUntilFound(tester, _key('pilot-import-pilot-101'));
    await tapVisible(tester, next);
    await pumpUntilFound(tester, _key('competition-import-review'));
  }

  Future<void> import() async {
    await tapVisible(tester, next);
    await pumpUntilFound(tester, _key('competition-import-summary'));
  }

  Future<void> finish() async {
    await tapVisible(tester, next);
    await pumpUntilGone(tester, _key('competition-import-summary'));
    await pumpUntilFound(tester, _key('import-competitions'));
  }

  Finder within(String key, String text) =>
      find.descendant(of: _key(key), matching: find.textContaining(text));

  String status(String id) =>
      tester.widget<Text>(_key('status-$id-value')).data!;

  // The list builds only the rows in view, so scroll to the contest.
  final row = find.descendant(
    of: find.byType(ListTile),
    matching: find.text(_spring),
  );
  Future<void> openWorkspace() async {
    await openContest(tester, _spring);
    await tapRail(tester, 'Workspace');
    await pumpUntilFound(tester, _key('status-lifecycle-value'));
  }

  await goToMainPage(tester);

  // First run: the list, one competition chosen, and two that cannot be.
  await openFile();
  expect(find.text(l10n.importWizardNoneChosen), findsOneWidget);
  // The importable ones come first, newest start first.
  double top(int no) =>
      tester.getTopLeft(_key('competition-import-comp-$no')).dy;
  expect(top(1), lessThan(top(4)));
  expect(top(4), lessThan(top(3)));
  expect(top(3), lessThan(top(2)));
  expect(
    find.textContaining(l10n.competitionImportReasonClassOutOfScope),
    findsOneWidget,
  );
  expect(
    find.textContaining(l10n.competitionImportReasonNoParticipants),
    findsOneWidget,
  );
  expect(_key('competition-import-row-3'), findsNothing);
  await tapVisible(tester, _key('competition-import-row-1'));
  expect(find.text(l10n.competitionImportChosenCount(1)), findsOneWidget);
  await toReview();
  // What will happen: one contest with its scores, ending Completed because
  // every flown round is scored.
  expect(within('competition-import-review-create', _spring), findsOneWidget);
  expect(within('import-tile-flights', '4'), findsOneWidget);
  expect(within('import-tile-completed', '1'), findsOneWidget);
  await import();
  expect(find.text(l10n.importWizardLeadImported(_spring)), findsOneWidget);
  expect(find.text(l10n.importWizardCompared(4)), findsOneWidget);
  await finish();

  // The detail pane marks the contest as imported.
  await scrollListTo(tester, row);
  await pumpUntilFound(tester, row);
  await tapVisible(tester, row);
  await pumpUntilFound(tester, _key('imported-label'));
  expect(find.text(l10n.importedChipLabel), findsOneWidget);
  // A narrow window shows the detail alone; go back to the list.
  if (_key('contest-detail-back').evaluate().isNotEmpty) {
    await tapVisible(tester, _key('contest-detail-back'));
    await pumpUntilFound(tester, row);
  }
  await openWorkspace();
  await pumpUntilFound(tester, _key('workspace-banner-imported'));
  expect(find.textContaining(l10n.importedContestNoteBody), findsOneWidget);
  // The scores came with it and the contest is closed.
  expect(status('lifecycle'), 'Completed');
  expect(status('scoring'), 'Closed');
  await goToMainPage(tester);

  // A second competition shares the same pilots. Their earlier selections
  // are remembered even though the director chose a different competition.
  await openFile();
  await tapVisible(tester, _key('competition-import-row-4'));
  await tapVisible(tester, next);
  await pumpUntilFound(tester, _key('pilot-import-pilot-101'));
  for (final (no, name) in [(101, 'Hal Hangtime'), (102, 'Ida Ironwing')]) {
    expect(
      within('pilot-import-pilot-$no', l10n.importWizardLinked),
      findsOneWidget,
    );
    expect(within('pilot-import-pilot-$no', name), findsWidgets);
  }
  await tapVisible(tester, next);
  await pumpUntilFound(tester, _key('competition-import-review'));
  await import();
  expect(find.text(l10n.importWizardLeadImported(_autumn)), findsOneWidget);
  await finish();

  // Second run of the same file: the contest is up to date, and there is
  // nothing to import.
  await openFile();
  expect(
    within('competition-import-state-1', l10n.importWizardResultUnchanged),
    findsOneWidget,
  );
  await tapVisible(tester, _key('competition-import-row-1'));
  await tapVisible(tester, next);
  await pumpUntilFound(tester, _key('pilot-import-pilot-101'));
  await tapVisible(tester, next);
  await pumpUntilFound(tester, _key('competition-import-nothing'));
  await tapVisible(tester, next);
  await pumpUntilFound(tester, _key('import-competitions'));
  await scrollListTo(tester, row);
  expect(row, findsOneWidget);

  // An upload whose answer never came: the service may hold the contest, so
  // the import does not replace it. The upload itself needs a service; the
  // sync slices of soar_score_server cover it.
  await setFirstUploadInDoubt(_spring, inDoubt: true);
  await openFile();
  expect(
    within(
      'competition-import-comp-1',
      l10n.importWizardRefusedSynced(_spring),
    ),
    findsOneWidget,
  );
  expect(_key('competition-import-row-1'), findsNothing);
  // Back to the file step, then Cancel leaves the wizard.
  await tapVisible(tester, _key('wizard-back'));
  await pumpUntilFound(tester, _key('import-choose-file'));
  await tapVisible(tester, _key('wizard-back'));
  await pumpUntilFound(tester, _key('import-competitions'));
  await setFirstUploadInDoubt(_spring, inDoubt: false);

  // Third run: a later copy of the file in which the last round is not
  // scored yet. The contest it made is replaced in place, and left open.
  scoredRounds = 1;
  await openFile();
  await tapVisible(tester, _key('competition-import-row-1'));
  await pumpUntilFound(
    tester,
    find.textContaining(l10n.importWizardWillReplace(_spring)),
  );
  // The unscored round is a trailing unflown one, not a partly flown one, so
  // every flown round is scored and Completed starts on. Untick it so the
  // contest stays open.
  await tapVisible(tester, _key('competition-import-completed-1'));
  await toReview();
  expect(within('competition-import-review-replace', _spring), findsWidgets);
  expect(_key('import-tile-completed'), findsNothing);
  await import();
  expect(
    find.textContaining(l10n.importWizardLeadReplaced(_spring)),
    findsOneWidget,
  );
  await finish();
  await scrollListTo(tester, row);
  expect(row, findsOneWidget);
  await openWorkspace();
  expect(status('lifecycle'), 'Running');
  await goToMainPage(tester);
}
