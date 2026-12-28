import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soar_score_contest/l10n/app_localizations_en.dart';
import 'package:soar_score_contest/router.dart';
import 'package:soar_score_contest/services/pilot_import/pilot_import.dart';
import 'package:soar_score_core/soar_score_core.dart';

import '../support/competition_import_fakes.dart';
import '../support/import_wizard_harness.dart';
import '../support/pilot_import_fakes.dart' show profile;

void main() {
  final l10n = AppLocalizationsEn();
  late FakeCompetitionImportStore store;

  setUp(() => store = FakeCompetitionImportStore([]));

  Future<ImportWizardHarness> open(
    WidgetTester tester, {
    Future<GliderScoreImportResult> Function(String)? read,
    Size size = const Size(1500, 1400),
    double textScale = 1,
    Brightness brightness = Brightness.light,
  }) async {
    final h = ImportWizardHarness(tester, store: store, read: read);
    await h.pump(size: size, textScale: textScale, brightness: brightness);
    return h;
  }

  // A blocked primary action stays focusable and gives its reason.
  final blocked = importKey('wizard-blocked-reason');

  Finder rich(String text) => find.textContaining(text, findRichText: true);

  Finder within(String key, String text) => find.descendant(
    of: importKey(key),
    matching: find.textContaining(text, findRichText: true),
  );

  RestoreMismatch mismatch(int round, int pilot) => RestoreMismatch(
    roundNo: round,
    groupNo: 1,
    sourcePilotNo: pilot,
    reflightNo: 0,
    expected: 590,
    actual: 580,
  );

  group('choosing the file', () {
    testWidgets('opens on the first step, with nothing chosen for you', (
      tester,
    ) async {
      final h = await open(tester);
      expect(h.location, competitionImportPath);
      expect(find.text(l10n.importWizardIntroFile), findsOneWidget);
      expect(find.text(l10n.importWizardNoFileCard), findsOneWidget);
      expect(find.text(l10n.importWizardTrust), findsOneWidget);
      // Contests stays selected, and nothing invites to start a contest.
      expect(
        tester
            .widget<NavigationRail>(find.byType(NavigationRail))
            .selectedIndex,
        0,
      );
      expect(importKey('create-contest'), findsNothing);
    });

    testWidgets('cancelling the chooser goes back to Contests', (tester) async {
      final h = await open(tester);
      h.chosen = null;
      await h.next();
      expect(h.location, homePath);
    });

    testWidgets('says what it is reading, and can be stopped', (tester) async {
      final gate = Completer<GliderScoreImportResult>();
      final h = await open(tester, read: (_) => gate.future);
      await h.next(settle: false);
      expect(find.text(l10n.importWizardReadOpening), findsOneWidget);
      expect(blocked, findsOneWidget);

      await h.tap('import-cancel-reading');
      expect(h.location, homePath);
      expect(find.text(l10n.importWizardReadStopped), findsOneWidget);
      gate.complete(competitionsSnapshot());
      await tester.pumpAndSettle();
      expect(h.location, homePath);
    });

    testWidgets('a file that cannot be read says so and offers another', (
      tester,
    ) async {
      var broken = true;
      final h = await open(
        tester,
        read: (_) async =>
            broken ? throw StateError('broken') : competitionsSnapshot(),
      );
      await h.next();
      expect(importKey('import-file-error'), findsOneWidget);
      expect(
        find.text(l10n.importWizardFileErrorTitle('Contest.mdb')),
        findsOneWidget,
      );
      broken = false;
      await h.next();
      expect(importKey('competition-import-row-1'), findsOneWidget);
    });

    testWidgets('without a reader nothing can be chosen', (tester) async {
      store = _NoReaderStore();
      await open(tester);
      expect(importKey('import-reader-missing'), findsOneWidget);
      expect(blocked, findsOneWidget);
      expect(find.text(l10n.importWizardReaderMissingReason), findsOneWidget);
    });

    testWidgets('going back keeps the file and the choices', (tester) async {
      final h = await open(tester);
      await h.next();
      await h.tap('competition-import-row-1');
      await h.tap('wizard-back');
      expect(importKey('import-file-title'), findsOneWidget);
      expect(find.text(l10n.competitionImportContinue), findsOneWidget);
      await h.next();
      expect(within('competition-import-chosen', '1'), findsOneWidget);
    });
  });

  group('choosing competitions', () {
    testWidgets('groups them, chooses none, and gives the reasons', (
      tester,
    ) async {
      store.targets[2] = earlierImport(name: 'Autumn Open');
      final h = await open(tester);
      await h.next();
      expect(importKey('competition-import-group-ready'), findsOneWidget);
      expect(within('competition-import-group-ready', 'Spring Open'), findsOne);
      expect(rich(l10n.importWizardGroupBefore), findsOneWidget);
      expect(rich(l10n.importWizardGroupCant), findsOneWidget);
      expect(find.text(l10n.importWizardNoneChosen), findsOneWidget);
      expect(
        find.textContaining(l10n.competitionImportReasonClassOutOfScope),
        findsOneWidget,
      );
      expect(
        find.textContaining(l10n.competitionImportReasonNoParticipants),
        findsOneWidget,
      );
      // What cannot be imported has no box to tick.
      expect(importKey('competition-import-row-3'), findsNothing);
      expect(importKey('competition-import-row-4'), findsNothing);
      expect(blocked, findsOneWidget);
      expect(find.text(l10n.importWizardChooseOne), findsOneWidget);
    });

    testWidgets('selects all that can be imported, and none', (tester) async {
      final h = await open(tester);
      await h.next();
      await h.tap('competition-import-select-all');
      expect(within('competition-import-chosen', '2'), findsOneWidget);
      expect(find.text(l10n.importWizardFooterNew(2)), findsOneWidget);
      await h.tap('competition-import-select-none');
      expect(find.text(l10n.importWizardNoneChosen), findsOneWidget);
    });

    testWidgets('shows the date with its year', (tester) async {
      final h = await open(tester);
      await h.next();
      expect(find.textContaining('Jun 14, 2026'), findsWidgets);
    });

    testWidgets('a synced contest cannot be replaced, and says why', (
      tester,
    ) async {
      store.targets[1] = earlierImport(synced: true);
      final h = await open(tester);
      await h.next();
      expect(
        find.textContaining(l10n.importWizardRefusedSynced('Spring Open')),
        findsOneWidget,
      );
      expect(importKey('competition-import-row-1'), findsNothing);
    });

    testWidgets('a published contest cannot be replaced, and says why', (
      tester,
    ) async {
      store.targets[1] = earlierImport(published: true);
      final h = await open(tester);
      await h.next();
      expect(
        find.textContaining(l10n.importWizardRefusedPublished('Spring Open')),
        findsOneWidget,
      );
    });

    testWidgets('a number match asks whether it is the same competition', (
      tester,
    ) async {
      store.targets[1] = earlierImport(kind: RestoreTargetKind.numberMatch);
      final h = await open(tester);
      await h.next();
      await h.tap('competition-import-row-1');
      expect(find.text(l10n.importWizardFooterNew(1)), findsOneWidget);
      await h.tap('competition-import-same-1');
      expect(find.text(l10n.importWizardFooterReplace(1)), findsOneWidget);
    });

    testWidgets('the notes of a competition open and close', (tester) async {
      final h = await open(tester);
      await h.next();
      await h.tap('competition-import-row-1');
      final body = rich(l10n.importWizardNoteOther);
      expect(body, findsNothing);
      await h.tap('competition-import-notes-1');
      expect(body, findsOneWidget);
      await h.tap('competition-import-notes-1');
      expect(body, findsNothing);
    });

    testWidgets('an F3L competition says what was assumed', (tester) async {
      GliderScoreTable table(String name, Map<String, Object?> row) =>
          GliderScoreTable(
            name: name,
            rows: [row],
            rowCount: 1,
            rowCapExceeded: false,
          );
      final h = await open(
        tester,
        read: (_) async => GliderScoreImportResult(
          id: Id.create(),
          sourceDbFile: 'Contest.mdb',
          tables: [
            table('Comps', {
              'CompNo': 1,
              'CompName': 'Hi-start Open',
              'GSCompClass': 'F3L',
              'CompDate': '06/14/26 00:00:00',
              'Drop1AtRound': 99,
            }),
            table('CompPilots', {'CompNo': 1, 'PilotNo': 1}),
            table('Pilots', {
              'PilotNo': 1,
              'FirstName': 'Ada',
              'LastName': 'Lovelace',
            }),
            table('Dur', {
              'CompNo': 1,
              'durTargetTime': 360,
              'DurPointsPerSecond': 2,
            }),
            table('Scores', {
              'CompNo': 1,
              'TaskNo': 1,
              'RoundNo': 1,
              'GroupNo': 1,
              'ReFlightNo': 0,
              'PilotNo': 1,
              'SeqNo': 1,
              'OriginalRoundNo': 1,
              'Updated': 'True',
              'Time1Mins': 555,
              'Landing': 96,
              'RawScore': 806,
            }),
          ],
        ),
      );
      await h.next();
      await h.tap('competition-import-notes-1');
      expect(rich(l10n.importWizardNoteWorkingTime), findsOneWidget);
      expect(rich(l10n.importWizardNoteDrops), findsOneWidget);
    });

    testWidgets('a file with nothing to import says so', (tester) async {
      final all = competitionsSnapshot();
      final h = await open(
        tester,
        read: (_) async => GliderScoreImportResult(
          id: Id.create(),
          sourceDbFile: 'Contest.mdb',
          tables: [
            for (final t in all.tables)
              GliderScoreTable(
                name: t.name,
                rows: t.name == 'Comps' ? t.rows.sublist(2) : t.rows,
                rowCount: t.rowCount,
                rowCapExceeded: false,
              ),
          ],
        ),
      );
      await h.next();
      expect(find.text(l10n.importWizardNothingTitle), findsOneWidget);
      expect(blocked, findsOneWidget);
    });
  });

  group('reviewing pilots', () {
    // Ada matches by name only, so the director decides.
    setUp(
      () => store = FakeCompetitionImportStore([
        profile(first: 'Ada', last: 'Lovelace', email: 'ada@x.test'),
      ]),
    );

    testWidgets('only the pilots of the chosen competitions are shown', (
      tester,
    ) async {
      final h = await open(tester);
      await h.toPilots([1]);
      expect(importKey('pilot-import-pilot-1'), findsOneWidget);
      expect(importKey('pilot-import-pilot-2'), findsOneWidget);
      expect(importKey('pilot-import-pilot-3'), findsNothing);
      expect(find.text(l10n.importWizardFlewIn('Spring Open')), findsWidgets);
    });

    testWidgets('a skipped pilot drops the competition until answered', (
      tester,
    ) async {
      final h = await open(tester);
      await h.toPilots([1]);
      expect(importKey('competition-import-dropped'), findsOneWidget);
      expect(importKey('pilot-import-drops-1'), findsOneWidget);
      expect(find.text(l10n.importWizardAllDropped), findsOneWidget);
      expect(blocked, findsOneWidget);

      await h.tap('pilot-import-choice-1-add');
      expect(importKey('competition-import-dropped'), findsNothing);
      expect(importKey('pilot-import-drops-1'), findsNothing);
      expect(blocked, findsNothing);
    });

    testWidgets('Show moves the focus to the pilot that needs an answer', (
      tester,
    ) async {
      final h = await open(tester);
      await h.toPilots([1]);
      await h.tap('wizard-fix');
      final node = FocusManager.instance.primaryFocus!;
      expect(node.debugLabel, 'import-1');
      expect(
        find.descendant(
          of: find.byElementPredicate((e) => e == node.context),
          matching: find.text('Ada Lovelace'),
        ),
        findsWidgets,
      );
    });

    testWidgets('leaving one out keeps the competition it did not fly in', (
      tester,
    ) async {
      final h = await open(tester);
      await h.toPilots([1, 2]);
      await h.tap('pilot-import-choice-1-add');
      // Bo flew only in the first.
      await h.tap('pilot-import-row-2');
      expect(find.text(l10n.importWizardDroppedTitle(1)), findsOneWidget);
      await h.next();
      expect(within('competition-import-review-create', 'Autumn'), findsOne);
      expect(within('competition-import-review-wont', 'Spring'), findsOne);
      await h.next();
      expect(store.restored.map((r) => r.compNo), [2]);
      final saved = store.applied.single;
      expect(
        {for (final s in saved) s.match.draft.sourcePilotNo: s.choice},
        {1: PilotImportChoice.add, 2: PilotImportChoice.skip},
      );
    });

    testWidgets('links managed elsewhere ask for a one-time import', (
      tester,
    ) async {
      store = FakeCompetitionImportStore([])..managedElsewhere = true;
      final h = await open(tester);
      await h.toPilots([1]);
      expect(importKey('pilot-import-managed-elsewhere'), findsOneWidget);
      expect(blocked, findsOneWidget);
      await h.tap('pilot-import-without-links');
      await h.next();
      await h.next();
      expect(store.rememberedLinks, [false]);
    });
  });

  group('review and import', () {
    testWidgets('says what will happen, then imports and reports it', (
      tester,
    ) async {
      final h = await open(tester);
      await h.toReview([1]);
      expect(store.restored, isEmpty);
      expect(within('competition-import-review-create', 'Spring'), findsOne);
      expect(within('import-tile-created', '1'), findsOneWidget);
      expect(importKey('competition-import-confirm-replace'), findsNothing);

      await h.next();
      expect(store.restored.single.compNo, 1);
      // The Completed box starts on, because every flown round is scored.
      expect(store.restored.single.completed, isTrue);
      expect(importKey('competition-import-summary'), findsOneWidget);
      expect(
        find.text(l10n.importWizardLeadImported('Spring Open')),
        findsOneWidget,
      );
      expect(find.text(l10n.importWizardCompared(4)), findsOneWidget);
      expect(find.textContaining('Import finished ·'), findsOneWidget);
      // Finish is the only way on.
      expect(importKey('wizard-back'), findsNothing);
      await h.next();
      expect(h.location, homePath);
      expect(find.text(l10n.importWizardFinished), findsOneWidget);
    });

    testWidgets('the contest can be left open for scoring', (tester) async {
      final h = await open(tester);
      await h.next();
      await h.tap('competition-import-row-1');
      await h.tap('competition-import-completed-1');
      await h.next();
      await h.next();
      await h.next();
      expect(store.restored.single.completed, isFalse);
    });

    testWidgets('replacing a changed contest needs the confirmation', (
      tester,
    ) async {
      store.targets[1] = earlierImport(
        changes: const ContestChanges(scoresEntered: 2),
      );
      final h = await open(tester);
      await h.toReview([1]);
      expect(
        within('competition-import-review-replace', 'Spring'),
        findsWidgets,
      );
      expect(blocked, findsOneWidget);
      expect(find.text(l10n.importWizardConfirmReason), findsOneWidget);
      await h.tap('competition-import-confirm-replace');
      await h.next();
      expect(store.restored.single.confirmedReplace, isTrue);
      expect(
        find.textContaining(l10n.importWizardLeadReplaced('Spring Open')),
        findsOneWidget,
      );
    });

    testWidgets('replacing an untouched contest needs none', (tester) async {
      store.targets[1] = earlierImport();
      final h = await open(tester);
      await h.toReview([1]);
      expect(importKey('competition-import-confirm-replace'), findsNothing);
      expect(blocked, findsNothing);
    });

    testWidgets('shows each competition while it writes, and stays', (
      tester,
    ) async {
      final gate = Completer<void>();
      store = _SlowStore(gate.future);
      final h = await open(tester);
      await h.toReview([1, 2]);
      await h.next(settle: false);
      await tester.pump();
      expect(importKey('import-progress'), findsOneWidget);
      expect(
        within('competition-import-progress-2', l10n.importWizardWaiting),
        findsOneWidget,
      );
      h.router.go(homePath);
      await tester.pump();
      await tester.pump();
      expect(h.location, competitionImportPath);
      expect(find.text(l10n.importWizardBusy), findsOneWidget);

      gate.complete();
      await tester.pumpAndSettle();
      expect(importKey('competition-import-summary'), findsOneWidget);
    });

    testWidgets('names every flight that differed, and keeps the others', (
      tester,
    ) async {
      store.answers[2] = CompetitionRestoreFailed(
        2,
        RestoreFailure.comparisonFailed,
        mismatchCount: 7,
        mismatches: [for (var i = 1; i <= 7; i++) mismatch(i, 1)],
      );
      final h = await open(tester);
      await h.toReview([1, 2]);
      await h.next();
      expect(find.text(l10n.importWizardDoneFailed(1)), findsOneWidget);
      final table = tester.widget<DataTable>(
        find.descendant(
          of: importKey('import-mismatches'),
          matching: find.byType(DataTable),
        ),
      );
      expect(table.rows, hasLength(7));
      expect(
        within('competition-import-result-1', 'Spring Open'),
        findsWidgets,
      );
      expect(within('import-tile-failed', '1'), findsOneWidget);
    });

    testWidgets('participants changed meanwhile go back to the pilots', (
      tester,
    ) async {
      store.applyError = PilotImportReviewChangedError(const []);
      final h = await open(tester);
      await h.toReview([1]);
      await h.next();
      expect(importKey('pilot-import-changed'), findsOneWidget);
      expect(store.restored, isEmpty);
      store.applyError = null;
      await h.tap('pilot-import-review-again');
      await h.next();
      await h.next();
      expect(store.restored, hasLength(1));
    });

    testWidgets('a failed save says that nothing was written', (tester) async {
      store.applyError = StateError('disk full');
      final h = await open(tester);
      await h.toReview([1]);
      await h.next();
      expect(importKey('competition-import-error'), findsOneWidget);
      expect(
        find.textContaining(l10n.importWizardSaveFailedBody),
        findsOneWidget,
      );
    });
  });

  testWidgets('an unchanged competition writes nothing, and closes', (
    tester,
  ) async {
    final plan = const GliderScoreRestoreMapper()
        .map(competitionsSnapshot())
        .firstWhere((p) => p.sourceCompNo == 1);
    store.targets[1] = earlierImport(
      storedHash: plan.contentHash,
      storedCompleted: true,
    );
    // Both pilots are remembered, with the same details.
    for (final (no, first, last) in [
      (1, 'Ada', 'Lovelace'),
      (2, 'Bo', 'Nilsson'),
    ]) {
      final known = profile(first: first, last: last);
      store.profiles = [...store.profiles, known];
      store.links.add(
        PilotImportLink(
          id: Id.create(),
          ownerAccountId: known.ownerAccountId,
          sourcePilotNo: no,
          participantProfileId: known.id,
          sourceValues: PilotImportMatcher.sourceValues(
            PilotDraft(sourcePilotNo: no, firstName: first, lastName: last),
          ),
          createdAt: DateTime.utc(2026),
          updatedAt: DateTime.utc(2026),
        ),
      );
    }
    final h = await open(tester);
    await h.next();
    expect(
      within('competition-import-state-1', l10n.importWizardResultUnchanged),
      findsOneWidget,
    );
    await h.tap('competition-import-row-1');
    await h.next();
    await h.next();
    expect(importKey('competition-import-nothing'), findsOneWidget);
    // Nothing is lost, so closing does not ask.
    await h.next();
    expect(h.location, homePath);
    expect(store.restored, isEmpty);
  });

  testWidgets('only a corrected link to save is still saved, and said so', (
    tester,
  ) async {
    final plan = const GliderScoreRestoreMapper()
        .map(competitionsSnapshot())
        .firstWhere((p) => p.sourceCompNo == 1);
    store.targets[1] = earlierImport(
      storedHash: plan.contentHash,
      storedCompleted: true,
    );
    for (final (no, first, last) in [
      (1, 'Ada', 'Lovelace'),
      (2, 'Bo', 'Nilsson'),
    ]) {
      final known = profile(first: first, last: last);
      store.profiles = [...store.profiles, known];
      store.links.add(
        PilotImportLink(
          id: Id.create(),
          ownerAccountId: known.ownerAccountId,
          sourcePilotNo: no,
          participantProfileId: known.id,
          sourceValues: PilotImportMatcher.sourceValues(
            PilotDraft(sourcePilotNo: no, firstName: first, lastName: last),
          ),
          createdAt: DateTime.utc(2026),
          updatedAt: DateTime.utc(2026),
        ),
      );
    }
    final other = profile(first: 'Other', last: 'Person');
    store.profiles = [...store.profiles, other];
    final h = await open(tester);
    await h.next();
    await h.tap('competition-import-row-1');
    await h.next();
    await h.tap('pilot-import-choice-1-other');
    await tester.tap(importKey('pilot-picker-${other.id.value}'));
    await tester.pumpAndSettle();
    await h.next();
    expect(importKey('competition-import-nothing'), findsNothing);
    expect(importKey('import-links-only'), findsOneWidget);
    await h.next();
    expect(
      store.links.singleWhere((l) => l.sourcePilotNo == 1).participantProfileId,
      other.id,
    );
  });

  group('leaving', () {
    testWidgets('asks only when there are choices to lose', (tester) async {
      final h = await open(tester);
      await h.next();
      h.router.go(homePath);
      await tester.pumpAndSettle();
      expect(h.location, homePath);
    });

    testWidgets('keeps the choices, or drops them', (tester) async {
      final h = await open(tester);
      await h.next();
      await h.tap('competition-import-row-1');
      h.router.go(homePath);
      await tester.pumpAndSettle();
      expect(find.text(l10n.importWizardLeaveTitle), findsOneWidget);
      expect(find.text(l10n.importWizardLeaveCompetitions(1)), findsOneWidget);
      await tester.tap(find.text(l10n.importWizardKeepReviewing));
      await tester.pumpAndSettle();
      expect(h.location, competitionImportPath);

      h.router.go(homePath);
      await tester.pumpAndSettle();
      await tester.tap(find.text(l10n.wizardLeave));
      await tester.pumpAndSettle();
      expect(h.location, homePath);
    });
  });

  group('access', () {
    testWidgets('a new step moves the focus to its title', (tester) async {
      final h = await open(tester);
      await h.next();
      expect(FocusManager.instance.primaryFocus!.debugLabel, 'import-heading');
    });

    testWidgets('the choices of a pilot are one group of radios', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      store = FakeCompetitionImportStore([
        profile(first: 'Ada', last: 'Lovelace', email: 'ada@x.test'),
      ]);
      final h = await open(tester);
      await h.toPilots([1]);
      expect(
        tester.getSemantics(importKey('pilot-import-choice-1-skip')),
        isSemantics(
          isInMutuallyExclusiveGroup: true,
          isEnabled: true,
          hasTapAction: true,
        ),
      );
      semantics.dispose();
    });

    testWidgets('a competition can be chosen with the keyboard', (
      tester,
    ) async {
      final h = await open(tester);
      await h.next();
      for (var i = 0; i < 40; i++) {
        final at = FocusManager.instance.primaryFocus?.context;
        if (at != null &&
            find
                .descendant(
                  of: importKey('competition-import-comp-1'),
                  matching: find.byElementPredicate((e) => e == at),
                )
                .evaluate()
                .isNotEmpty) {
          break;
        }
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
      }
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pumpAndSettle();
      expect(within('competition-import-chosen', '1'), findsOneWidget);
    });

    for (final (name, size, scale, brightness) in [
      ('narrow', const Size(640, 900), 1.0, Brightness.light),
      ('narrow, large text', const Size(640, 900), 1.3, Brightness.light),
      ('medium, large text, dark', const Size(1000, 900), 1.3, Brightness.dark),
    ]) {
      testWidgets('every step fits: $name', (tester) async {
        store
          ..targets[1] = earlierImport(
            changes: const ContestChanges(scoresEntered: 2),
          )
          ..answers[2] = CompetitionRestoreFailed(
            2,
            RestoreFailure.comparisonFailed,
            mismatchCount: 1,
            mismatches: [mismatch(1, 1)],
          );
        // An overflow fails the test on its own.
        final h = await open(
          tester,
          size: size,
          textScale: scale,
          brightness: brightness,
        );
        expect(importKey('wizard-dot-1'), findsOneWidget);
        await h.toReview([1, 2]);
        await h.tap('competition-import-confirm-replace');
        await h.next();
        expect(importKey('competition-import-summary'), findsOneWidget);
      });
    }
  });
}

/// A computer without the program that reads GliderScore files.
class _NoReaderStore extends FakeCompetitionImportStore
    implements GliderScoreFileAccess {
  _NoReaderStore() : super([]);

  @override
  Future<bool> readerAvailable() async => false;

  @override
  Future<GliderScoreFileFacts?> factsOf(String path) async => null;
}

/// Writes the first competition only when told to.
class _SlowStore extends FakeCompetitionImportStore {
  _SlowStore(this.gate) : super([]);

  final Future<void> gate;

  @override
  Future<RestoreImportResult> importRestore({
    required RestorePlan plan,
    required Map<int, Id> profileIds,
    required Id operationId,
    required String fingerprint,
    required bool completed,
    required bool confirmedReplace,
    Id? updateContestId,
  }) async {
    await gate;
    return super.importRestore(
      plan: plan,
      profileIds: profileIds,
      operationId: operationId,
      fingerprint: fingerprint,
      completed: completed,
      confirmedReplace: confirmedReplace,
      updateContestId: updateContestId,
    );
  }
}
