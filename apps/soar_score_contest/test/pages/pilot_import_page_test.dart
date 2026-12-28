import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soar_score_contest/l10n/app_localizations_en.dart';
import 'package:soar_score_contest/router.dart';
import 'package:soar_score_core/soar_score_core.dart';

import '../support/competition_import_fakes.dart';
import '../support/import_wizard_harness.dart';
import '../support/pilot_import_fakes.dart';

void main() {
  final l10n = AppLocalizationsEn();
  final rows = <Map<String, Object?>>[
    {
      'PilotNo': 1,
      'FirstName': 'Nina',
      'LastName': 'Newcomer',
      'Country': 'USA',
      'Street': '1 Road',
    },
    {
      'PilotNo': 2,
      'FirstName': 'Erin',
      'LastName': 'Existing',
      'Email': 'e@x.test',
      'Club': 'New Club',
    },
    {'PilotNo': 3, 'FirstName': 'Sam', 'LastName': 'Samename'},
    {'PilotNo': 4, 'FirstName': 'Test', 'LastName': 'ZZUser'},
    {'PilotNo': 5, 'FirstName': 'Zed', 'LastName': 'ZZOther'},
  ];
  late FakeCompetitionImportStore store;

  setUp(
    () => store = FakeCompetitionImportStore([
      profile(first: 'Erin', last: 'Existing', email: 'e@x.test'),
      profile(first: 'Sam', last: 'Samename'),
    ]),
  );

  Future<ImportWizardHarness> open(
    WidgetTester tester, {
    List<Map<String, Object?>>? pilots,
    bool toPilots = true,
    Size size = const Size(1500, 1400),
    double textScale = 1,
  }) async {
    final h = ImportWizardHarness(
      tester,
      store: store,
      read: (_) async => pilotsSnapshot(pilots ?? rows),
    );
    await h.pump(pilotsOnly: true, size: size, textScale: textScale);
    if (toPilots) await h.next();
    return h;
  }

  Finder within(String key, String text) =>
      find.descendant(of: importKey(key), matching: find.textContaining(text));

  // A blocked primary action stays focusable and gives its reason.
  final blocked = importKey('wizard-blocked-reason');

  /// Remembers that GliderScore pilot 3 is Sam, with [club] when it was saved.
  void rememberSam({String? club}) {
    final sam = store.profiles[1];
    final now = DateTime.utc(2026);
    store.links.add(
      PilotImportLink(
        id: Id.create(),
        ownerAccountId: sam.ownerAccountId,
        sourcePilotNo: 3,
        participantProfileId: sam.id,
        sourceValues: PilotImportMatcher.sourceValues(
          PilotDraft(
            sourcePilotNo: 3,
            firstName: 'Sam',
            lastName: 'Samename',
            club: club,
          ),
        ),
        createdAt: now,
        updatedAt: now,
      ),
    );
  }

  PilotImportSelection saved(int no) => store.applied.single.singleWhere(
    (s) => s.match.draft.sourcePilotNo == no,
  );

  testWidgets('cancelling the chooser goes back to Participants', (
    tester,
  ) async {
    final h = await open(tester, toPilots: false);
    expect(h.location, pilotImportPath);
    h.chosen = null;
    await h.next();
    expect(h.location, participantsPath);
  });

  testWidgets('groups the pilots, with totals and notes', (tester) async {
    await open(tester);
    expect(find.text(l10n.importWizardNewHint), findsOneWidget);
    expect(find.text(l10n.importWizardKnownHint), findsOneWidget);
    expect(find.text(l10n.importWizardMaybeHint), findsOneWidget);
    expect(
      within('pilot-import-plan', l10n.importWizardTotalNew(1)),
      findsOneWidget,
    );
    expect(
      within('pilot-import-plan', l10n.importWizardTotalUpdated(1)),
      findsOneWidget,
    );
    expect(within('pilot-import-notes', '2 GliderScore test pilots'), findsOne);
    expect(within('pilot-import-notes', 'Street'), findsOneWidget);
    // Only a country that isn't recognised is worth a note.
    expect(find.text(l10n.importWizardCountryBlank), findsNothing);
  });

  testWidgets('choices change what is saved, then the summary reports it', (
    tester,
  ) async {
    final h = await open(tester);
    await h.tap('pilot-import-row-1');
    await h.tap('pilot-import-choice-3-add');
    await h.next();
    expect(importKey('pilot-import-review'), findsOneWidget);
    expect(store.applied, isEmpty);
    await h.next();
    expect(saved(1).choice, PilotImportChoice.skip);
    expect(saved(2).choice, PilotImportChoice.update);
    expect(saved(3).choice, PilotImportChoice.add);
    expect(importKey('pilot-import-summary'), findsOneWidget);
    await h.next();
    expect(h.location, participantsPath);
    expect(find.text(l10n.importWizardFinishedPilots), findsOneWidget);
  });

  testWidgets('a pilot whose link waits for a decision cannot be imported', (
    tester,
  ) async {
    store.underReview = {3};
    await open(tester);
    expect(importKey('pilot-import-held-3'), findsOneWidget);
    expect(importKey('pilot-import-choice-3'), findsNothing);
  });

  testWidgets('links managed elsewhere ask for a one-time import', (
    tester,
  ) async {
    store.managedElsewhere = true;
    final h = await open(tester);
    expect(blocked, findsOneWidget);
    await h.tap('pilot-import-without-links');
    expect(importKey('pilot-import-without-links-active'), findsOneWidget);
    await h.next();
    await h.next();
    expect(store.rememberedLinks, [false]);
  });

  testWidgets('changed GliderScore details wait for an answer', (tester) async {
    rememberSam(club: 'Old Club');
    final h = await open(tester);
    final sam = store.profiles[1].id.value;
    expect(find.textContaining('club: old club → —'), findsOneWidget);
    bool chosen(String key) =>
        tester.widget<ChoiceChip>(importKey(key)).selected;
    expect(chosen('pilot-import-choice-3-skip'), isTrue);
    await h.tap('pilot-import-choice-3-update-$sam');
    expect(chosen('pilot-import-choice-3-update-$sam'), isTrue);
  });

  testWidgets('a remembered match can be pointed at someone else', (
    tester,
  ) async {
    rememberSam();
    final erin = store.profiles[0].id;
    final h = await open(tester);
    await h.tap('pilot-import-choice-3-other');
    await tester.enterText(importKey('pilot-picker-search'), 'nobody');
    await tester.pumpAndSettle();
    expect(find.text(l10n.importWizardPickerNone), findsOneWidget);
    await tester.enterText(importKey('pilot-picker-search'), 'erin');
    await tester.pumpAndSettle();
    await tester.tap(importKey('pilot-picker-${erin.value}'));
    await tester.pumpAndSettle();
    await h.next();
    await h.next();
    expect(saved(3).choice, PilotImportChoice.update);
    expect(saved(3).targetProfileId, erin);
  });

  testWidgets('a corrected link is saved when nothing else is new', (
    tester,
  ) async {
    rememberSam();
    final erin = store.profiles[0].id;
    final h = await open(tester, pilots: [rows[2]]);
    await h.tap('pilot-import-choice-3-other');
    await tester.tap(importKey('pilot-picker-${erin.value}'));
    await tester.pumpAndSettle();
    await h.next();
    expect(importKey('pilot-import-nothing'), findsNothing);
    await h.next();
    expect(saved(3).targetProfileId, erin);
  });

  const erinUnchanged = {
    'PilotNo': 2,
    'FirstName': 'Erin',
    'LastName': 'Existing',
    'Email': 'e@x.test',
  };

  testWidgets('first links are saved when no participant changes', (
    tester,
  ) async {
    final before = store.profiles;
    var h = await open(tester, pilots: [erinUnchanged]);
    expect(importKey('pilot-import-nothing-new'), findsNothing);
    await h.next();
    expect(importKey('pilot-import-nothing'), findsNothing);
    expect(importKey('import-links-only'), findsOneWidget);
    await h.next();
    expect(importKey('pilot-import-summary'), findsOneWidget);
    expect(saved(2).choice, PilotImportChoice.update);
    expect(store.rememberedLinks, [true]);
    expect(store.links.single.sourcePilotNo, 2);
    expect(store.links.single.participantProfileId, before[0].id);
    expect(store.profiles, before);
    await h.next();
    expect(h.location, participantsPath);

    // The same file again knows the pilot, so nothing is left to save.
    await tester.pumpWidget(const SizedBox());
    h = await open(tester, pilots: [erinUnchanged]);
    expect(importKey('pilot-import-nothing-new'), findsOneWidget);
    await h.next();
    expect(importKey('pilot-import-nothing'), findsOneWidget);
    expect(store.applied, hasLength(1));
  });

  testWidgets('without remembered links an unchanged pilot saves nothing', (
    tester,
  ) async {
    store.managedElsewhere = true;
    final h = await open(tester, pilots: [erinUnchanged]);
    await h.tap('pilot-import-without-links');
    await h.tap('pilot-import-row-2');
    await h.next();
    expect(importKey('pilot-import-nothing'), findsOneWidget);
  });

  testWidgets('nothing new writes nothing, and closes', (tester) async {
    final erin = store.profiles[0];
    final now = DateTime.utc(2026);
    store.links.add(
      PilotImportLink(
        id: Id.create(),
        ownerAccountId: erin.ownerAccountId,
        sourcePilotNo: 2,
        participantProfileId: erin.id,
        sourceValues: PilotImportMatcher.sourceValues(
          const PilotDraft(
            sourcePilotNo: 2,
            firstName: 'Erin',
            lastName: 'Existing',
            email: 'e@x.test',
          ),
        ),
        createdAt: now,
        updatedAt: now,
      ),
    );
    final h = await open(tester, pilots: [erinUnchanged]);
    expect(importKey('pilot-import-nothing-new'), findsOneWidget);
    await h.next();
    expect(importKey('pilot-import-nothing'), findsOneWidget);
    await h.next();
    expect(h.location, participantsPath);
    expect(store.applied, isEmpty);
  });

  testWidgets('with every pilot left out it cannot go on', (tester) async {
    final h = await open(tester);
    await h.tap('pilot-import-row-1');
    await h.tap('pilot-import-row-2');
    expect(blocked, findsOneWidget);
    expect(find.text(l10n.importWizardNoPilotChosen), findsOneWidget);
  });

  testWidgets('a file with no usable pilots says so', (tester) async {
    await open(tester, pilots: [rows[3]]);
    expect(importKey('pilot-import-empty'), findsOneWidget);
    expect(blocked, findsOneWidget);
  });

  for (final (name, error) in [
    ('edited', PilotImportReviewChangedError(const [])),
    (
      'saved by someone else',
      StaleRevisionError(
        entityType: 'ParticipantProfile',
        entityId: Id.create(),
        expectedRevision: 0,
        storedRevision: 1,
      ),
    ),
  ]) {
    testWidgets('participants $name meanwhile are reviewed again', (
      tester,
    ) async {
      store.applyError = error;
      final h = await open(tester);
      await h.next();
      await h.next();
      expect(importKey('pilot-import-changed'), findsOneWidget);
      expect(blocked, findsOneWidget);
      store.applyError = null;
      await h.tap('pilot-import-review-again');
      expect(importKey('pilot-import-changed'), findsNothing);
      await h.next();
      await h.next();
      expect(importKey('pilot-import-summary'), findsOneWidget);
    });
  }

  testWidgets('leaving asks only after an answer was changed', (tester) async {
    final h = await open(tester);
    await h.tap('pilot-import-choice-3-add');
    h.router.go(participantsPath);
    await tester.pumpAndSettle();
    expect(find.text(l10n.importWizardLeaveAnswers), findsOneWidget);
    await tester.tap(find.text(l10n.wizardLeave));
    await tester.pumpAndSettle();
    expect(h.location, participantsPath);
  });

  testWidgets('every step fits a narrow window with large text', (
    tester,
  ) async {
    final h = await open(tester, size: const Size(640, 900), textScale: 1.3);
    await h.next();
    await h.next();
    expect(importKey('pilot-import-summary'), findsOneWidget);
  });
}
