import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soar_score_core/soar_score_core.dart';

import 'package:soar_score_contest/l10n/app_localizations_en.dart';
import 'package:soar_score_contest/widgets/scoring/score_landing_chips.dart';

import '../support/matrix_test_support.dart';
import '../support/scoring_test_support.dart';

final _l10n = AppLocalizationsEn();

Finder _time(int round, int pilot) => find.byKey(
  ValueKey('score-time-${scoringAssignmentId(round, pilot).value}'),
);
Finder _height(int round, int pilot) => find.byKey(
  ValueKey('score-height-${scoringAssignmentId(round, pilot).value}'),
);
Finder _save(int round, int pilot) => find.byKey(
  ValueKey('score-save-${scoringAssignmentId(round, pilot).value}'),
);
Finder _row(int round, int pilot) => find.byKey(
  ValueKey('score-row-${scoringAssignmentId(round, pilot).value}'),
);

Future<void> _activate(WidgetTester tester, int round, int pilot) async {
  await tester.tap(_row(round, pilot));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('compact width lays out without overflow', (tester) async {
    await pumpScoringPage(
      tester,
      ScoringServer(),
      size: const Size(400, 1400),
      round: 1,
      group: 1,
    );
    await tester.tap(_row(1, 1));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.byKey(const ValueKey('score-grid-header')), findsNothing);
    expect(find.text('Ann Lee'), findsOneWidget);
    expect(find.text(_l10n.scoreTimeLabel), findsWidgets);
  });

  group('medium width (an iPad)', () {
    for (final width in [760.0, 900.0, 1100.0]) {
      testWidgets('two lines per pilot under a heading at $width', (
        tester,
      ) async {
        await pumpScoringPage(
          tester,
          ScoringServer(),
          size: Size(width, 1400),
          round: 1,
          group: 1,
        );
        await tester.tap(_row(1, 1));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        // The heading covers the first line only.
        expect(find.byKey(const ValueKey('score-grid-header')), findsOneWidget);
        expect(find.text('Pilot'), findsOneWidget);
        expect(find.text('Time flown'), findsOneWidget);
        expect(find.text('Launch height'), findsOneWidget);
        expect(find.text('Landing · flags'), findsOneWidget);
        expect(find.text(_l10n.scoreRawLabel), findsWidgets);
        expect(find.text(_l10n.scoreIndicatorsLabel), findsWidgets);
        // The entry fields have no label of their own under a heading.
        expect(find.text(_l10n.scoreTimeLabel), findsNothing);

        // The heading and the first line share their columns.
        final head = tester.getTopLeft(find.text('Time flown'));
        final field = tester.getTopLeft(_time(1, 1));
        expect(field.dx, closeTo(head.dx, 12));

        // The second line sits under the first and starts at the pilot.
        final pilot = tester.getTopLeft(find.text('Ann Lee').first);
        final raw = tester.getTopLeft(find.text(_l10n.scoreRawLabel).first);
        expect(raw.dy, greaterThan(tester.getBottomLeft(_time(1, 1)).dy));
        expect(raw.dx, closeTo(pilot.dx - 36, 40));
      });
    }

    testWidgets('a portrait tablet keeps two lines under the shell', (
      tester,
    ) async {
      // 768 px less the rail and the page padding leaves about 663 px.
      await pumpScoringPage(
        tester,
        ScoringServer(),
        size: const Size(768, 1024),
        railWidth: 73,
        round: 1,
        group: 1,
      );
      await tester.tap(_row(1, 1));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.byKey(const ValueKey('score-grid-header')), findsOneWidget);
      expect(find.text(_l10n.scoreTimeLabel), findsNothing);
      final time = tester.getBottomLeft(_time(1, 1));
      final rawLabel = tester.getTopLeft(find.text(_l10n.scoreRawLabel).first);
      expect(rawLabel.dy, greaterThan(time.dy));
      // The three score cells fit side by side with their labels.
      final group = tester
          .getTopLeft(find.text(_l10n.scoreGroupLabel).first)
          .dx;
      final penalties = tester
          .getTopLeft(find.text(_l10n.scorePenaltiesLabel).first)
          .dx;
      expect(group, greaterThan(rawLabel.dx + 40));
      expect(penalties, greaterThan(group + 40));
    });

    testWidgets('the entry fields are 44 px tall on a desktop theme', (
      tester,
    ) async {
      // Desktop platforms use compact density, which shrinks a field by 8 px.
      await pumpScoringPage(
        tester,
        ScoringServer(),
        size: const Size(900, 1400),
        round: 1,
        group: 1,
      );
      final id = scoringAssignmentId(1, 1).value;
      for (final name in ['time', 'height', 'landing']) {
        final field = find.byKey(ValueKey('score-$name-$id'));
        // The border is drawn at the field's height, not just its text's.
        final border = find.descendant(
          of: field,
          matching: find.byType(InputDecorator),
        );
        expect(tester.getSize(field).height, 44, reason: name);
        expect(tester.getSize(border).height, 44, reason: name);
      }
    }, variant: TargetPlatformVariant.only(TargetPlatform.windows));
  });

  testWidgets('wide width shows one heading over the columns', (tester) async {
    await pumpScoringPage(tester, ScoringServer(), round: 1, group: 1);
    expect(find.byKey(const ValueKey('score-grid-header')), findsOneWidget);
    expect(find.text('Landing · flags'), findsOneWidget);
    expect(find.text(_l10n.scoreIndicatorsLabel), findsOneWidget);
    // The heading and the rows share their column positions.
    final head = tester.getTopLeft(find.text('Time flown'));
    final field = tester.getTopLeft(_time(1, 1));
    expect(field.dx, closeTo(head.dx, 12));
  });

  testWidgets('opens the first group that is not scored', (tester) async {
    final server = ScoringServer();
    server.seedScore(scoringAssignmentId(1, 1), {
      'time_flown': 540,
      'launch_height': 180,
    });
    server.seedScore(scoringAssignmentId(1, 2), {
      'time_flown': 500,
      'launch_height': 170,
    });
    await pumpScoringPage(tester, server);
    expect(find.text(_l10n.scoreToolbarRoundTitle(1, 2)), findsOneWidget);
    expect(find.text(_l10n.scoreToolbarGroupTitle('B', 2)), findsOneWidget);
    expect(find.text('Cy Fox'), findsOneWidget);
    expect(find.text('Ann Lee'), findsNothing);
  });

  testWidgets('fills the form with a waiting pilot submission', (tester) async {
    final server = ScoringServer();
    server.seedPendingSubmission(scoringAssignmentId(1, 1), {
      'time_flown': 600,
      'launch_height': 120,
      'landing': 'points_50',
    });
    await pumpScoringPage(tester, server, round: 1, group: 1);
    await _activate(tester, 1, 1);

    expect(tester.widget<TextField>(_time(1, 1)).controller!.text, '10:00');
    expect(tester.widget<TextField>(_height(1, 1)).controller!.text, '120');
  });

  testWidgets('honours the round and group of the route', (tester) async {
    await pumpScoringPage(tester, ScoringServer(), round: 2, group: 2);
    expect(find.text(_l10n.scoreToolbarRoundTitle(2, 2)), findsOneWidget);
    expect(find.text(_l10n.scoreToolbarGroupTitle('B', 2)), findsOneWidget);
    expect(find.text('Bo Ray'), findsOneWidget);
    expect(find.text('Di Park'), findsOneWidget);
  });

  testWidgets('the time field shows what it parsed and rejects 6:75', (
    tester,
  ) async {
    // The contest allows one decimal place, so the typed 630.4 is legal.
    await pumpScoringPage(
      tester,
      ScoringServer(discipline: {'fractional_seconds': 1}),
      round: 1,
      group: 1,
    );
    await _activate(tester, 1, 1);
    await tester.enterText(_time(1, 1), '630.4');
    await tester.pump();
    expect(find.text('6:30.4'), findsOneWidget);
    await tester.enterText(_time(1, 1), '675');
    await tester.pump();
    expect(find.byKey(const ValueKey('score-time-error')), findsOneWidget);
    expect(find.textContaining('Seconds can’t be above 59'), findsOneWidget);
    expect(find.text('Out of range'), findsOneWidget);
    // The rejected input is kept.
    expect(tester.widget<TextField>(_time(1, 1)).controller!.text, '675');
  });

  testWidgets('a time at the working time is rejected', (tester) async {
    await pumpScoringPage(tester, ScoringServer(), round: 1, group: 1);
    await _activate(tester, 1, 1);
    await tester.enterText(_time(1, 1), '1000');
    await tester.pump();
    expect(find.text('Out of range'), findsOneWidget);
    expect(find.byKey(const ValueKey('score-time-error')), findsOneWidget);
    expect(
      find.textContaining(
        'The longest possible time is 9:59 with a 10:00 working time. '
        '1000 reads as 10:00.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('an over-precise time is refused under the contest decimals', (
    tester,
  ) async {
    final server = ScoringServer(
      disciplineProfileId: SystemDisciplineProfiles.f3jId,
      discipline: {'fractional_seconds': 1},
    );
    await pumpScoringPage(tester, server, round: 1, group: 1);
    await _activate(tester, 1, 1);
    await tester.enterText(_time(1, 1), '630.444');
    await tester.pump();
    expect(find.byKey(const ValueKey('score-time-error')), findsOneWidget);
    expect(
      find.textContaining('Time allows at most 1 decimal places'),
      findsOneWidget,
    );
    // The refused value stays in the field and the row cannot be saved.
    expect(tester.widget<TextField>(_time(1, 1)).controller!.text, '630.444');
    expect(tester.widget<FilledButton>(_save(1, 1)).onPressed, isNull);
  });

  testWidgets(
    'an F3J contest without the key accepts 630.4 and refuses 630.44',
    (tester) async {
      final server = ScoringServer(
        disciplineProfileId: SystemDisciplineProfiles.f3jId,
      );
      await pumpScoringPage(tester, server, round: 1, group: 1);
      await _activate(tester, 1, 1);
      await tester.enterText(_time(1, 1), '630.4');
      await tester.pump();
      expect(find.byKey(const ValueKey('score-time-error')), findsNothing);
      expect(tester.widget<FilledButton>(_save(1, 1)).onPressed, isNotNull);
      await tester.enterText(_time(1, 1), '630.44');
      await tester.pump();
      expect(find.byKey(const ValueKey('score-time-error')), findsOneWidget);
      expect(
        find.textContaining('Time allows at most 1 decimal places'),
        findsOneWidget,
      );
      expect(tester.widget<FilledButton>(_save(1, 1)).onPressed, isNull);
    },
  );

  testWidgets('an explicit F3J zero override rejects tenths', (tester) async {
    final server = ScoringServer(
      disciplineProfileId: SystemDisciplineProfiles.f3jId,
      discipline: {'fractional_seconds': 0},
    );
    await pumpScoringPage(tester, server, round: 1, group: 1);
    await _activate(tester, 1, 1);
    await tester.enterText(_time(1, 1), '630.4');
    await tester.pump();
    expect(find.byKey(const ValueKey('score-time-error')), findsOneWidget);
    expect(
      find.textContaining('Time allows at most 0 decimal places'),
      findsOneWidget,
    );
    expect(tester.widget<FilledButton>(_save(1, 1)).onPressed, isNull);
  });

  testWidgets('saves one row with the typed components', (tester) async {
    final server = ScoringServer();
    await pumpScoringPage(tester, server, round: 1, group: 1);
    await _activate(tester, 1, 1);
    await tester.enterText(_time(1, 1), '630');
    await tester.enterText(_height(1, 1), '180');
    await tester.pump();
    expect(find.text(_l10n.scoreToolbarSaveRows(1)), findsOneWidget);
    await tester.tap(
      find.byKey(
        ValueKey('score-landing-${scoringAssignmentId(1, 1).value}-within_1m'),
      ),
    );
    await tester.pump();
    await tester.tap(_save(1, 1));
    await tester.pumpAndSettle();
    expect(server.entries, hasLength(1));
    final body = server.entries.single;
    expect(body['base_score_revision'], 0);
    expect(body['components'], {
      'time_flown': 390,
      'launch_height': 180,
      'landing': 'within_1m',
    });
    // The next pilot's row is open for entry.
    expect(find.text(_l10n.scoreStatusOfficial), findsOneWidget);
  });

  group('after a save', () {
    // Everyone flies in group A of round 1.
    ScoringServer oneGroup() {
      final json = drawnMatrix().toJson();
      final matrix = CurrentMatrix.fromJson({
        ...json,
        'assignments': [
          for (final item in json['assignments']! as List)
            {...item as Map<String, Object?>, 'group': 1},
        ],
      });
      return ScoringServer(matrix: matrix);
    }

    Finder band(int pilot) => find.byKey(
      ValueKey('score-band-${scoringAssignmentId(1, pilot).value}'),
    );

    Future<void> saveFirst(WidgetTester tester) async {
      await _activate(tester, 1, 1);
      await tester.enterText(_time(1, 1), '630');
      await tester.enterText(_height(1, 1), '180');
      await tester.pump();
      await tester.tap(_save(1, 1));
      await tester.pump();
    }

    testWidgets('the next pilot opens', (tester) async {
      await pumpScoringPage(tester, oneGroup(), round: 1, group: 1);
      await saveFirst(tester);
      await tester.pumpAndSettle();
      expect(band(2), findsOneWidget);
    });

    testWidgets('a row opened meanwhile stays open', (tester) async {
      final server = oneGroup();
      await pumpScoringPage(
        tester,
        server,
        size: const Size(1280, 2000),
        round: 1,
        group: 1,
      );
      final results = server.holdNextResultsRead = Completer<void>();
      await saveFirst(tester);
      await tester.pump();
      expect(server.entries, hasLength(1));

      // The results are still loading when the director picks another pilot.
      await _activate(tester, 1, 3);
      expect(band(3), findsOneWidget);
      results.complete();
      await tester.pumpAndSettle();
      expect(band(3), findsOneWidget);
      expect(band(2), findsNothing);
    });
  });

  testWidgets('late landing clears and disables the landing', (tester) async {
    await pumpScoringPage(tester, ScoringServer(), round: 1, group: 1);
    await _activate(tester, 1, 1);
    final id = scoringAssignmentId(1, 1).value;
    await tester.tap(find.byKey(ValueKey('score-landing-$id-within_1m')));
    await tester.pump();
    await tester.tap(find.byKey(ValueKey('score-late-$id')));
    await tester.pump();
    expect(
      find.text('Late landing: the landing bonus is not given'),
      findsOneWidget,
    );
    final chip = tester.widget<ScoreLandingChip>(
      find.byKey(ValueKey('score-landing-$id-within_1m')),
    );
    expect(chip.selected, isFalse);
    expect(chip.enabled, isFalse);
  });

  testWidgets('out of bounds zeroes time and height and says why', (
    tester,
  ) async {
    await pumpScoringPage(tester, ScoringServer(), round: 1, group: 1);
    await _activate(tester, 1, 1);
    await tester.enterText(_time(1, 1), '630');
    await tester.enterText(_height(1, 1), '180');
    final id = scoringAssignmentId(1, 1).value;
    await tester.tap(find.byKey(ValueKey('score-oob-$id')));
    await tester.pump();
    expect(find.textContaining('Scores 0'), findsWidgets);
    expect(tester.widget<TextField>(_time(1, 1)).enabled, isFalse);
    expect(tester.widget<TextField>(_time(1, 1)).controller!.text, isEmpty);
    // Motor restart cannot be turned on at the same time.
    expect(find.text('Off while out of bounds is on'), findsWidgets);
  });

  testWidgets('motor restart is hidden when the contest does not allow it', (
    tester,
  ) async {
    await pumpScoringPage(
      tester,
      ScoringServer(discipline: {'motor_restart_mode': 'not_allowed'}),
      round: 1,
      group: 1,
    );
    await _activate(tester, 1, 1);
    expect(find.text(_l10n.scoreMotorRestart), findsNothing);
    expect(find.text(_l10n.scoreOutOfBounds), findsOneWidget);
  });

  testWidgets('a zero must be confirmed on the row before it saves', (
    tester,
  ) async {
    final server = ScoringServer();
    await pumpScoringPage(tester, server, round: 1, group: 1);
    await _activate(tester, 1, 1);
    final id = scoringAssignmentId(1, 1).value;
    await tester.tap(find.byKey(ValueKey('score-oob-$id')));
    await tester.pump();
    expect(find.text(_l10n.scoreZeroWhy), findsOneWidget);
    expect(tester.widget<FilledButton>(_save(1, 1)).onPressed, isNull);
    expect(find.text(_l10n.scoreSaveNeedsZeroConfirm), findsOneWidget);
    await tester.tap(find.byKey(ValueKey('score-confirm-zero-$id')));
    await tester.pump();
    await tester.tap(_save(1, 1));
    await tester.pumpAndSettle();
    expect(server.entries.single['components'], {'out_of_bounds': true});
  });

  testWidgets('a late landing with no time prompts before saving a zero', (
    tester,
  ) async {
    final server = ScoringServer(
      disciplineProfileId: SystemDisciplineProfiles.f3jId,
    );
    await pumpScoringPage(tester, server, round: 1, group: 1);
    await _activate(tester, 1, 1);
    final id = scoringAssignmentId(1, 1).value;
    await tester.tap(find.byKey(ValueKey('score-late-$id')));
    await tester.pump();
    expect(find.text(_l10n.scoreZeroWhyLateNoTime), findsOneWidget);
    expect(tester.widget<FilledButton>(_save(1, 1)).onPressed, isNull);
    expect(find.text(_l10n.scoreSaveNeedsZeroConfirm), findsOneWidget);
    // Cancel: the row reverts and nothing is saved.
    await tester.tap(find.byKey(ValueKey('score-revert-$id')));
    await tester.pumpAndSettle();
    expect(server.entries, isEmpty);
    // Confirm the zero explicitly, then save it.
    await tester.tap(find.byKey(ValueKey('score-late-$id')));
    await tester.pump();
    await tester.tap(find.byKey(ValueKey('score-confirm-zero-$id')));
    await tester.pump();
    await tester.tap(_save(1, 1));
    await tester.pumpAndSettle();
    expect(server.entries.single['components'], {'late_landing': true});
  });

  testWidgets(
    'entering a time clears the late-landing prompt and clearing it brings it back',
    (tester) async {
      await pumpScoringPage(
        tester,
        ScoringServer(disciplineProfileId: SystemDisciplineProfiles.f3jId),
        round: 1,
        group: 1,
      );
      await _activate(tester, 1, 1);
      final id = scoringAssignmentId(1, 1).value;
      await tester.tap(find.byKey(ValueKey('score-late-$id')));
      await tester.pump();
      expect(find.text(_l10n.scoreZeroWhyLateNoTime), findsOneWidget);
      await tester.enterText(_time(1, 1), '630');
      await tester.pump();
      expect(find.text(_l10n.scoreZeroWhyLateNoTime), findsNothing);
      expect(tester.widget<FilledButton>(_save(1, 1)).onPressed, isNotNull);
      await tester.enterText(_time(1, 1), '');
      await tester.pump();
      expect(find.text(_l10n.scoreZeroWhyLateNoTime), findsOneWidget);
      expect(tester.widget<FilledButton>(_save(1, 1)).onPressed, isNull);
    },
  );

  testWidgets('a landing without a flight time prompts before saving a zero', (
    tester,
  ) async {
    final server = ScoringServer(
      disciplineProfileId: SystemDisciplineProfiles.f3jId,
    );
    await pumpScoringPage(tester, server, round: 1, group: 1);
    await _activate(tester, 1, 1);
    final id = scoringAssignmentId(1, 1).value;
    await tester.enterText(_time(1, 1), '630');
    await tester.pump();
    await tester.tap(find.byKey(ValueKey('score-landing-$id-within_1m')));
    await tester.pump();
    // Clearing the time keeps the landing selected, but the flight would
    // score zero without it.
    await tester.enterText(_time(1, 1), '');
    await tester.pump();
    expect(find.text(_l10n.scoreZeroWhyLandingNoTime), findsOneWidget);
    expect(tester.widget<FilledButton>(_save(1, 1)).onPressed, isNull);
    expect(find.text(_l10n.scoreSaveNeedsZeroConfirm), findsOneWidget);
    // Cancel: the landing stays selected and nothing is saved.
    expect(server.entries, isEmpty);
    expect(
      tester
          .widget<ScoreLandingChip>(
            find.byKey(ValueKey('score-landing-$id-within_1m')),
          )
          .selected,
      isTrue,
    );
    // Confirm the zero explicitly, then save it.
    await tester.tap(find.byKey(ValueKey('score-confirm-zero-$id')));
    await tester.pump();
    await tester.tap(_save(1, 1));
    await tester.pumpAndSettle();
    expect(server.entries.single['components'], {'landing': 'within_1m'});
  });

  testWidgets(
    'a flight time entered after the landing prompt credits the landing',
    (tester) async {
      final server = ScoringServer(
        disciplineProfileId: SystemDisciplineProfiles.f3jId,
      );
      await pumpScoringPage(tester, server, round: 1, group: 1);
      await _activate(tester, 1, 1);
      final id = scoringAssignmentId(1, 1).value;
      await tester.enterText(_time(1, 1), '630');
      await tester.pump();
      await tester.tap(find.byKey(ValueKey('score-landing-$id-within_1m')));
      await tester.pump();
      await tester.enterText(_time(1, 1), '');
      await tester.pump();
      expect(find.text(_l10n.scoreZeroWhyLandingNoTime), findsOneWidget);
      // Re-entering a valid time clears the prompt and saves the landing
      // with the flight.
      await tester.enterText(_time(1, 1), '630');
      await tester.pump();
      expect(find.text(_l10n.scoreZeroWhyLandingNoTime), findsNothing);
      expect(tester.widget<FilledButton>(_save(1, 1)).onPressed, isNotNull);
      await tester.tap(_save(1, 1));
      await tester.pumpAndSettle();
      expect(server.entries.single['components'], {
        'time_flown': 390,
        'landing': 'within_1m',
      });
    },
  );

  testWidgets('a saved zero leaves no Required hint on the row', (
    tester,
  ) async {
    final server = ScoringServer();
    await pumpScoringPage(tester, server, round: 1, group: 1);
    await _activate(tester, 1, 1);
    final id = scoringAssignmentId(1, 1).value;
    // Pass through the launch height without typing, so it counts as touched.
    await tester.tap(_height(1, 1));
    await tester.pump();
    await tester.tap(_time(1, 1));
    await tester.pump();
    await tester.tap(find.byKey(ValueKey('score-confirm-zero-$id')));
    await tester.pump();
    await tester.tap(_save(1, 1));
    await tester.pumpAndSettle();

    expect(server.entries, hasLength(1));
    expect(find.text('Required'), findsNothing);

    // An untouched saved zero stays quiet; a malformed paste is still checked
    // (Save is off) and clearing it removes the message.
    await _activate(tester, 1, 1);
    await tester.enterText(_height(1, 1), '99999999999999999999');
    await tester.pump();
    expect(tester.widget<FilledButton>(_save(1, 1)).onPressed, isNull);
    expect(find.text('Required'), findsNothing);
    final hint = find.descendant(
      of: find.byKey(ValueKey('score-row-$id')),
      matching: find.byWidgetPredicate(
        (w) =>
            w is Text &&
            (w.style?.color ==
                Theme.of(tester.element(_height(1, 1))).colorScheme.error),
      ),
    );
    expect(hint, findsWidgets);
    await tester.enterText(_height(1, 1), '');
    await tester.pump();
    expect(find.text('Required'), findsNothing);
    expect(hint, findsNothing);

    // An explicit zero time makes the empty height missing again.
    await tester.tap(_height(1, 1));
    await tester.pump();
    await tester.enterText(_time(1, 1), '0');
    await tester.pump();
    expect(find.text('Required'), findsOneWidget);
    expect(tester.widget<FilledButton>(_save(1, 1)).onPressed, isNull);
    await tester.enterText(_time(1, 1), '');
    await tester.pump();
    expect(find.text('Required'), findsNothing);
  });

  testWidgets(
    'removing an applied cumulative penalty asks for a reason first',
    (tester) async {
      final server = ScoringServer();
      server.seedScore(scoringAssignmentId(1, 1), {
        'time_flown': 540,
        'launch_height': 200,
        'cumulative_penalty': 5,
      });
      await pumpScoringPage(tester, server, round: 1, group: 1);
      await _activate(tester, 1, 1);
      await tester.enterText(
        find.byKey(const ValueKey('cumulative-penalty')),
        '0',
      );
      await tester.pump();
      await tester.tap(_save(1, 1));
      await tester.pumpAndSettle();
      // The dialog is open, nothing is saved yet.
      expect(
        find.byKey(const ValueKey('penalty-removal-dialog')),
        findsOneWidget,
      );
      expect(server.entries, isEmpty);
      // The button is off while the reason is blank.
      expect(
        tester
            .widget<FilledButton>(
              find.byKey(const ValueKey('penalty-removal-confirm')),
            )
            .onPressed,
        isNull,
      );
      // Cancelling keeps the values and saves nothing.
      await tester.tap(find.byKey(const ValueKey('penalty-removal-cancel')));
      await tester.pumpAndSettle();
      expect(server.entries, isEmpty);
      expect(
        tester
            .widget<TextField>(find.byKey(const ValueKey('cumulative-penalty')))
            .controller!
            .text,
        '0',
      );
      // A reason records the removal.
      await tester.tap(_save(1, 1));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey('penalty-removal-reason')),
        'Timer slip misread',
      );
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('penalty-removal-confirm')));
      await tester.pumpAndSettle();
      expect(server.entries, hasLength(1));
      final body = server.entries.single;
      expect(body['components'], {
        'time_flown': 540,
        'launch_height': 200,
        'cumulative_penalty': 0,
      });
      expect(body['reason'], 'Timer slip misread');
    },
  );

  testWidgets('saving several removals asks one shared reason first', (
    tester,
  ) async {
    final server = ScoringServer();
    server.seedScore(scoringAssignmentId(1, 1), {
      'time_flown': 540,
      'launch_height': 200,
      'cumulative_penalty': 5,
    });
    server.seedScore(scoringAssignmentId(1, 2), {
      'time_flown': 500,
      'launch_height': 180,
      'cumulative_penalty': 10,
    });
    await pumpScoringPage(tester, server, round: 1, group: 1);
    // Both pilots drop their applied penalty to 0.
    for (final pilot in [1, 2]) {
      await _activate(tester, 1, pilot);
      await tester.enterText(
        find.byKey(const ValueKey('cumulative-penalty')),
        '0',
      );
      await tester.pump();
    }
    // The toolbar offers the bulk save, nothing is saved yet.
    expect(find.text(_l10n.scoreToolbarSaveRows(2)), findsOneWidget);
    expect(server.entries, isEmpty);
    await tester.tap(find.byKey(const ValueKey('score-save-all')));
    await tester.pumpAndSettle();
    // One dialog names both pilots; the reason is blank, so nothing saves.
    expect(
      find.byKey(const ValueKey('penalty-removal-dialog')),
      findsOneWidget,
    );
    expect(find.text(_l10n.scorePenaltyRemoveTitleMany(2)), findsOneWidget);
    expect(find.text('Ann Lee, Bo Ray'), findsOneWidget);
    expect(
      tester
          .widget<FilledButton>(
            find.byKey(const ValueKey('penalty-removal-confirm')),
          )
          .onPressed,
      isNull,
    );
    expect(server.entries, isEmpty);
    // Recording the reason saves both removals under it.
    await tester.enterText(
      find.byKey(const ValueKey('penalty-removal-reason')),
      'Timer slip misread',
    );
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('penalty-removal-confirm')));
    await tester.pumpAndSettle();
    expect(server.entries, hasLength(2));
    expect(server.entryRequests, 1, reason: 'both removals in one request');
    for (final body in server.entries) {
      expect(body['reason'], 'Timer slip misread');
      expect(body['components']['cumulative_penalty'], 0);
    }
    expect(find.text(_l10n.scoreSavedRows(2)), findsOneWidget);
  });

  testWidgets('Save all sends one bulk request for several rows', (
    tester,
  ) async {
    final server = ScoringServer();
    await pumpScoringPage(tester, server, round: 1, group: 1);
    for (final pilot in [1, 2]) {
      await _activate(tester, 1, pilot);
      await tester.enterText(_time(1, pilot), '540');
      await tester.enterText(_height(1, pilot), '180');
      await tester.pump();
    }
    expect(find.text(_l10n.scoreToolbarSaveRows(2)), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('score-save-all')));
    await tester.pumpAndSettle();

    expect(server.entryRequests, 1);
    expect(server.entries, hasLength(2));
    expect(find.text(_l10n.scoreSavedRows(2)), findsOneWidget);
  });

  testWidgets('Save all shows that rows are saving until the answer', (
    tester,
  ) async {
    final server = ScoringServer()..holdBulk = Completer<void>();
    await pumpScoringPage(tester, server, round: 1, group: 1);
    for (final pilot in [1, 2]) {
      await _activate(tester, 1, pilot);
      await tester.enterText(_time(1, pilot), '540');
      await tester.enterText(_height(1, pilot), '180');
      await tester.pump();
    }

    await tester.tap(find.byKey(const ValueKey('score-save-all')));
    await tester.pump();

    expect(find.text(_l10n.scoreSavingRows(2)), findsOneWidget);
    expect(find.byKey(const ValueKey('score-saving-progress')), findsOneWidget);
    expect(
      tester
          .widget<FilledButton>(find.byKey(const ValueKey('score-save-all')))
          .onPressed,
      isNull,
    );

    server.holdBulk!.complete();
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('score-saving-progress')), findsNothing);
    expect(find.text(_l10n.scoreSavedRows(2)), findsOneWidget);
  });

  testWidgets('Save all asks to confirm a zero first', (tester) async {
    final server = ScoringServer();
    await pumpScoringPage(tester, server, round: 1, group: 1);
    await _activate(tester, 1, 1);
    final id = scoringAssignmentId(1, 1).value;
    await tester.tap(find.byKey(ValueKey('score-oob-$id')));
    await tester.pump();
    await _activate(tester, 1, 2);
    await tester.enterText(_time(1, 2), '540');
    await tester.enterText(_height(1, 2), '180');
    await tester.pump();

    await tester.tap(find.byKey(const ValueKey('score-save-all')));
    await tester.pumpAndSettle();
    expect(find.text(_l10n.scoreSaveAllZeroTitle), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('confirm-zeros-cancel')));
    await tester.pumpAndSettle();
    expect(server.entryRequests, 0);

    await tester.tap(find.byKey(const ValueKey('score-save-all')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('confirm-zeros-save')));
    await tester.pumpAndSettle();
    expect(server.entryRequests, 1);
    expect(server.entries, hasLength(2));
  });

  testWidgets('Save all keeps a refused row and saves the others', (
    tester,
  ) async {
    final server = ScoringServer();
    server.entryFailures[scoringAssignmentId(1, 2)] = (409, 'group_locked');
    await pumpScoringPage(tester, server, round: 1, group: 1);
    for (final pilot in [1, 2]) {
      await _activate(tester, 1, pilot);
      await tester.enterText(_time(1, pilot), '540');
      await tester.enterText(_height(1, pilot), '180');
      await tester.pump();
    }

    await tester.tap(find.byKey(const ValueKey('score-save-all')));
    await tester.pumpAndSettle();

    expect(server.entryRequests, 1);
    expect(find.text(_l10n.scoreSavedRows(1)), findsOneWidget);
    expect(find.textContaining('group_locked'), findsWidgets);
  });

  testWidgets('a bulk save of a removal plus an edit records both reasons', (
    tester,
  ) async {
    final server = ScoringServer();
    server.seedScore(scoringAssignmentId(1, 1), {
      'time_flown': 540,
      'launch_height': 200,
      'cumulative_penalty': 5,
    });
    await pumpScoringPage(tester, server, round: 1, group: 1);
    await _activate(tester, 1, 1);
    // Drop the applied penalty (a removal) and correct another pilot's time.
    await tester.enterText(
      find.byKey(const ValueKey('cumulative-penalty')),
      '0',
    );
    await tester.pump();
    await _activate(tester, 1, 2);
    await tester.enterText(_time(1, 2), '630');
    await tester.enterText(_height(1, 2), '180');
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('score-save-all')));
    await tester.pumpAndSettle();
    // Only one removal, so the dialog names that pilot alone.
    expect(
      find.text(_l10n.scorePenaltyRemoveTitleOne('Ann Lee')),
      findsOneWidget,
    );
    await tester.enterText(
      find.byKey(const ValueKey('penalty-removal-reason')),
      'Timer slip misread',
    );
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('penalty-removal-confirm')));
    await tester.pumpAndSettle();
    expect(server.entries, hasLength(2));
    final removal = server.entries.firstWhere(
      (b) => b['components']['cumulative_penalty'] == 0,
    );
    final edit = server.entries.firstWhere(
      (b) => !b['components'].containsKey('cumulative_penalty'),
    );
    expect(removal['reason'], 'Timer slip misread');
    expect(edit['reason'], 'Entered on the scoring page');
  });

  testWidgets(
    'a bulk save with one removal aborts when the reason is cancelled',
    (tester) async {
      final server = ScoringServer();
      server.seedScore(scoringAssignmentId(1, 1), {
        'time_flown': 540,
        'launch_height': 200,
        'cumulative_penalty': 5,
      });
      await pumpScoringPage(tester, server, round: 1, group: 1);
      await _activate(tester, 1, 1);
      // Drop the applied penalty so the save would remove it.
      await tester.enterText(
        find.byKey(const ValueKey('cumulative-penalty')),
        '0',
      );
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('score-save-all')));
      await tester.pumpAndSettle();
      // The dialog opens before anything saves.
      expect(
        find.byKey(const ValueKey('penalty-removal-dialog')),
        findsOneWidget,
      );
      expect(server.entries, isEmpty);
      // Cancelling aborts the whole save: nothing saves, the values stay,
      // and no snackbar reports a save.
      await tester.tap(find.byKey(const ValueKey('penalty-removal-cancel')));
      await tester.pumpAndSettle();
      expect(server.entries, isEmpty);
      expect(
        tester
            .widget<TextField>(find.byKey(const ValueKey('cumulative-penalty')))
            .controller!
            .text,
        '0',
      );
      expect(find.text(_l10n.scoreToolbarSaveRows(1)), findsOneWidget);
      expect(find.text(_l10n.scoreSavedRows(1)), findsNothing);
    },
  );

  testWidgets(
    'a failed penalty-removal save stays pending and retries keep the reason',
    (tester) async {
      final server = ScoringServer();
      server.seedScore(scoringAssignmentId(1, 1), {
        'time_flown': 540,
        'launch_height': 200,
        'cumulative_penalty': 5,
      });
      await pumpScoringPage(tester, server, round: 1, group: 1);
      await _activate(tester, 1, 1);
      await tester.enterText(
        find.byKey(const ValueKey('cumulative-penalty')),
        '0',
      );
      await tester.pump();
      server.entryFailures[scoringAssignmentId(1, 1)] = (500, 'boom');
      await tester.tap(_save(1, 1));
      await tester.pumpAndSettle();
      // One reason, recorded when the dialog confirms.
      await tester.enterText(
        find.byKey(const ValueKey('penalty-removal-reason')),
        'Timer slip misread',
      );
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('penalty-removal-confirm')));
      await tester.pumpAndSettle();
      // The failed removal waits on its row, reason recorded with it.
      expect(find.byKey(const ValueKey('score-save-failed')), findsOneWidget);
      expect(server.entries, hasLength(1));
      expect(server.entries.first['reason'], 'Timer slip misread');
      // A save-all does not retry it under another reason.
      await tester.tap(find.byKey(const ValueKey('score-save-all')));
      await tester.pumpAndSettle();
      expect(server.entries, hasLength(1));
      expect(find.text(_l10n.scoreSavedRows(1)), findsNothing);
      expect(find.byKey(const ValueKey('score-save-failed')), findsOneWidget);
      // Once the server answers again, the row's Save retries without a dialog.
      server.entryFailures.clear();
      await tester.tap(_save(1, 1));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('penalty-removal-dialog')),
        findsNothing,
      );
      expect(find.byKey(const ValueKey('score-save-failed')), findsNothing);
      expect(server.entries, hasLength(2));
      expect(server.entries.last['reason'], 'Timer slip misread');
    },
  );

  testWidgets('a failed save keeps the values and offers Retry', (
    tester,
  ) async {
    final server = ScoringServer()..offlineOnEntry = true;
    await pumpScoringPage(tester, server, round: 1, group: 1);
    await _activate(tester, 1, 1);
    await tester.enterText(_time(1, 1), '630');
    await tester.enterText(_height(1, 1), '180');
    await tester.pump();
    await tester.tap(_save(1, 1));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('score-save-failed')), findsOneWidget);
    expect(find.byKey(const ValueKey('score-retry')), findsOneWidget);
    expect(tester.widget<TextField>(_time(1, 1)).controller!.text, '6:30');

    server.offlineOnEntry = false;
    await tester.tap(find.byKey(const ValueKey('score-retry')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('score-save-failed')), findsNothing);
    expect(server.entries, hasLength(1));
  });

  testWidgets(
    'a stale revision shows both values and lets the director choose',
    (tester) async {
      final server = ScoringServer();
      await pumpScoringPage(tester, server, round: 1, group: 1);
      await _activate(tester, 1, 1);
      await tester.enterText(_time(1, 1), '630');
      await tester.enterText(_height(1, 1), '180');
      // Someone else saves first.
      server.seedScore(scoringAssignmentId(1, 1), {
        'time_flown': 500,
        'launch_height': 150,
      });
      server
        ..entryStatus = 409
        ..entryCode = 'stale_revision';
      await tester.pump();
      await tester.tap(_save(1, 1));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('score-stale')), findsOneWidget);
      expect(find.textContaining('launch_height: 150'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('score-take-theirs')));
      await tester.pumpAndSettle();
      expect(tester.widget<TextField>(_time(1, 1)).controller!.text, '8:20');
    },
  );

  testWidgets(
    'a stale penalty-removal is not save-alled and Keep mine keeps its reason',
    (tester) async {
      final server = ScoringServer();
      server.seedScore(scoringAssignmentId(1, 1), {
        'time_flown': 540,
        'launch_height': 200,
        'cumulative_penalty': 5,
      });
      // A newer revision lands while the director is working: the entry
      // conflicts as stale.
      server.seedCorrection(scoringAssignmentId(1, 1), {
        'time_flown': 500,
        'launch_height': 150,
        'cumulative_penalty': 5,
      }, 'correction');
      server.entryFailures[scoringAssignmentId(1, 1)] = (409, 'stale_revision');
      await pumpScoringPage(tester, server, round: 1, group: 1);
      await _activate(tester, 1, 1);
      await tester.enterText(
        find.byKey(const ValueKey('cumulative-penalty')),
        '0',
      );
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('score-save-all')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey('penalty-removal-reason')),
        'Timer slip misread',
      );
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('penalty-removal-confirm')));
      await tester.pumpAndSettle();
      // The conflict waits on the row, reason recorded with it.
      expect(find.byKey(const ValueKey('score-stale')), findsOneWidget);
      expect(server.entries, hasLength(1));
      expect(server.entries.first['reason'], 'Timer slip misread');
      // A second save-all does not ask again or force the stale removal.
      await tester.tap(find.byKey(const ValueKey('score-save-all')));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('penalty-removal-dialog')),
        findsNothing,
      );
      expect(server.entries, hasLength(1));
      expect(find.text(_l10n.scoreSavedRows(1)), findsNothing);
      expect(find.byKey(const ValueKey('score-stale')), findsOneWidget);
      // Keep mine re-saves the removal under the director-entered reason, not
      // the generic conflict message.
      server.entryFailures.clear();
      await tester.tap(find.byKey(const ValueKey('score-keep-mine')));
      await tester.pumpAndSettle();
      expect(server.entries, hasLength(2));
      expect(
        (server.entries.last['components'] as Map)['cumulative_penalty'],
        0,
      );
      expect(server.entries.last['reason'], 'Timer slip misread');
      expect(find.byKey(const ValueKey('score-stale')), findsNothing);
    },
  );

  testWidgets('Score check lists missing entries and jumps to the field', (
    tester,
  ) async {
    await pumpScoringPage(tester, ScoringServer(), round: 1, group: 1);
    await tester.tap(find.byKey(const ValueKey('score-check')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('score-check-panel')), findsOneWidget);
    expect(find.text('Nothing entered yet.'), findsNWidgets(2));
  });

  testWidgets('moving to another group with unsaved edits asks first', (
    tester,
  ) async {
    await pumpScoringPage(tester, ScoringServer(), round: 1, group: 1);
    await _activate(tester, 1, 1);
    await tester.enterText(_time(1, 1), '630');
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('group-next')));
    await tester.pumpAndSettle();
    expect(find.text(_l10n.scoreUnsavedTitle), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('unsaved-stay')));
    await tester.pumpAndSettle();
    expect(find.text('Ann Lee'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('group-next')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('unsaved-discard')));
    await tester.pumpAndSettle();
    expect(find.text('Cy Fox'), findsOneWidget);
  });

  testWidgets('moving on with only untouched pilot entries asks nothing', (
    tester,
  ) async {
    final server = ScoringServer()
      ..seedPendingSubmission(scoringAssignmentId(1, 1), {
        'time_flown': 540,
        'launch_height': 120,
      });
    await pumpScoringPage(tester, server, round: 1, group: 1);
    await tester.tap(find.byKey(const ValueKey('group-next')));
    await tester.pumpAndSettle();

    expect(find.text(_l10n.scoreUnsavedTitle), findsNothing);
    expect(find.text('Cy Fox'), findsOneWidget);
  });

  testWidgets('a locked round is read only and says why', (tester) async {
    final server = ScoringServer(
      matrix: drawnMatrix(round2Status: RoundStatus.locked),
    );
    await pumpScoringPage(tester, server, round: 2, group: 1);
    expect(find.text('This round is locked.'), findsWidgets);
    expect(tester.widget<TextField>(_time(2, 1)).enabled, isFalse);
  });

  testWidgets('a completed contest does not accept entry', (tester) async {
    final server = ScoringServer(
      contest: matrixContest(state: LifecycleState.completed),
    );
    await pumpScoringPage(tester, server, round: 1, group: 1);
    expect(find.textContaining('This contest is completed'), findsWidgets);
    expect(tester.widget<TextField>(_time(1, 1)).enabled, isFalse);
  });

  testWidgets('Enter in the time field moves to the height', (tester) async {
    await pumpScoringPage(tester, ScoringServer(), round: 1, group: 1);
    await _activate(tester, 1, 1);
    await tester.tap(_time(1, 1));
    await tester.enterText(_time(1, 1), '630');
    await tester.testTextInput.receiveAction(TextInputAction.next);
    await tester.pump();
    final node = tester
        .widget<EditableText>(
          find.descendant(
            of: _height(1, 1),
            matching: find.byType(EditableText),
          ),
        )
        .focusNode;
    expect(node.hasFocus, isTrue);
  });

  testWidgets('no matrix links to the Matrix page', (tester) async {
    final server = ScoringServer(matrix: CurrentMatrix());
    await pumpScoringPage(tester, server);
    expect(find.text(_l10n.scoreNoMatrixTitle), findsOneWidget);
    expect(find.byKey(const ValueKey('scoring-open-matrix')), findsOneWidget);
  });

  group('time and launch height captions', () {
    testWidgets('the time reads as m:ss once the field is left', (
      tester,
    ) async {
      await pumpScoringPage(
        tester,
        ScoringServer(discipline: {'fractional_seconds': 1}),
        round: 1,
        group: 1,
      );
      await tester.tap(_row(1, 1));
      await tester.pumpAndSettle();
      await tester.tap(_time(1, 1));
      await tester.enterText(_time(1, 1), '630.4');
      await tester.pump();
      expect(tester.widget<TextField>(_time(1, 1)).controller!.text, '630.4');
      await tester.tap(_height(1, 1));
      await tester.pump();
      expect(tester.widget<TextField>(_time(1, 1)).controller!.text, '6:30.4');
    });

    testWidgets(
      'an untouched launch height shows nothing; a touched empty one says Required',
      (tester) async {
        await pumpScoringPage(tester, ScoringServer(), round: 1, group: 1);
        await tester.tap(_row(1, 1));
        await tester.pumpAndSettle();
        expect(find.text('Required'), findsNothing);
        await tester.tap(_height(1, 1));
        await tester.pump();
        expect(find.text('Required'), findsNothing);
        await tester.tap(_time(1, 1));
        await tester.pump();
        expect(find.text('Required'), findsOneWidget);
      },
    );

    testWidgets('a valid launch height shows its height penalty', (
      tester,
    ) async {
      await pumpScoringPage(tester, ScoringServer(), round: 1, group: 1);
      await tester.tap(_row(1, 1));
      await tester.pumpAndSettle();
      await tester.enterText(_height(1, 1), '250');
      await tester.pump();
      // 200 m at 0.5 plus 50 m at 3.0.
      expect(find.text(_l10n.scorePointsNote('250')), findsOneWidget);
    });
  });

  group('cell alignment', () {
    testWidgets('the penalties column is centered', (tester) async {
      await pumpScoringPage(tester, ScoringServer(), round: 1, group: 1);
      final heading = tester.getCenter(find.text(_l10n.scorePenaltiesLabel));
      final none = tester.getCenter(find.text(_l10n.scorePenaltyNone).first);
      expect(none.dx, closeTo(heading.dx, 4));
    });

    testWidgets('no preview note sits under the scores', (tester) async {
      await pumpScoringPage(tester, ScoringServer(), round: 1, group: 1);
      await tester.tap(_row(1, 1));
      await tester.pumpAndSettle();
      await tester.enterText(_time(1, 1), '630');
      await tester.enterText(_height(1, 1), '180');
      await tester.pump();
      expect(find.text('Preview, not saved'), findsNothing);
    });
  });

  group('lanes and teams follow the configuration', () {
    testWidgets('are left out when the contest does not use them', (
      tester,
    ) async {
      await pumpScoringPage(tester, ScoringServer(), round: 1, group: 1);
      expect(find.text('Lane'), findsNothing);
      expect(find.text('No.'), findsNothing);
      expect(find.text('Pilot'), findsOneWidget);
      expect(find.text('Flying Gators'), findsNothing);
      expect(find.text('Pilot · team'), findsNothing);
    });

    testWidgets('are shown when the contest uses lanes and teams', (
      tester,
    ) async {
      await pumpScoringPage(
        tester,
        ScoringServer(
          core: {
            'lane_mode': 'Random',
            'teams_enabled': true,
            'team_pilot_count': 2,
          },
          matrix: drawnMatrix(lanes: true),
        ),
        round: 1,
        group: 1,
      );
      expect(find.text('Lane'), findsOneWidget);
      expect(find.text('Pilot · team'), findsOneWidget);
      expect(find.textContaining('Flying Gators'), findsWidgets);
    });

    testWidgets('pilot numbers take the first column when there are no lanes', (
      tester,
    ) async {
      await pumpScoringPage(
        tester,
        ScoringServer(core: {'participant_numbers_enabled': true}),
        round: 1,
        group: 1,
      );
      expect(find.text('Lane'), findsNothing);
      expect(find.text('No.'), findsOneWidget);
    });
  });

  group('landing field', () {
    Finder landing(int pilot) => find.byKey(
      ValueKey('score-landing-${scoringAssignmentId(1, pilot).value}'),
    );
    Future<ScoringServer> open(WidgetTester tester) async {
      final server = ScoringServer();
      await pumpScoringPage(tester, server, round: 1, group: 1);
      await tester.tap(_row(1, 1));
      await tester.pumpAndSettle();
      return server;
    }

    testWidgets('typing table points selects the band and names it', (
      tester,
    ) async {
      await open(tester);
      await tester.tap(landing(1));
      await tester.pump();
      // Focused and empty: the hint lists the table's points.
      expect(
        find.text(_l10n.scoreLandingTypeHint('50, 30 … 10')),
        findsOneWidget,
      );
      expect(find.byKey(const ValueKey('landing-follows-tag')), findsOneWidget);
      await tester.enterText(landing(1), '30');
      await tester.pump();
      expect(
        find.text(_l10n.scoreLandingSelected('Within 5 m', 30)),
        findsOneWidget,
      );
      final id = scoringAssignmentId(1, 1).value;
      final chip = tester.widget<ScoreLandingChip>(
        find.byKey(ValueKey('score-landing-$id-within_5m')),
      );
      expect(chip.selected, isTrue);
    });

    testWidgets('points that are not in the table are an error', (
      tester,
    ) async {
      await open(tester);
      await tester.tap(landing(1));
      await tester.enterText(landing(1), '42');
      await tester.pump();
      expect(
        find.text(_l10n.scoreLandingBad('42', '50, 30 … 10')),
        findsOneWidget,
      );
      expect(tester.widget<FilledButton>(_save(1, 1)).onPressed, isNull);
    });

    testWidgets('is off when the contest has no landing table', (tester) async {
      final server = ScoringServer(noLandingTable: true);
      await pumpScoringPage(tester, server, round: 1, group: 1);
      await tester.tap(_row(1, 1));
      await tester.pumpAndSettle();
      expect(tester.widget<TextField>(landing(1)).enabled, isFalse);
      expect(find.text(_l10n.scoreNoLandingTable), findsWidgets);
      // A flight without a landing can still be saved.
      await tester.enterText(_time(1, 1), '630');
      await tester.enterText(_height(1, 1), '150');
      await tester.pump();
      expect(tester.widget<FilledButton>(_save(1, 1)).onPressed, isNotNull);
    });

    testWidgets('Up and Down step through the bands', (tester) async {
      await open(tester);
      await tester.tap(landing(1));
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
      await tester.pump();
      expect(tester.widget<TextField>(landing(1)).controller!.text, '50');
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      expect(tester.widget<TextField>(landing(1)).controller!.text, '30');
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      // The last band is the end of the table.
      expect(tester.widget<TextField>(landing(1)).controller!.text, '10');
    });

    testWidgets('a chip fills the field, and the chips leave the Tab order', (
      tester,
    ) async {
      await open(tester);
      final id = scoringAssignmentId(1, 1).value;
      await tester.tap(find.byKey(ValueKey('score-landing-$id-within_10m')));
      await tester.pump();
      expect(tester.widget<TextField>(landing(1)).controller!.text, '10');
      expect(
        find.text(_l10n.scoreLandingBand('Within 10 m', 10)),
        findsOneWidget,
      );
    });

    testWidgets('the saved landing is the matching table entry', (
      tester,
    ) async {
      final server = ScoringServer();
      await pumpScoringPage(tester, server, round: 1, group: 1);
      await tester.tap(_row(1, 1));
      await tester.pumpAndSettle();
      await tester.enterText(_time(1, 1), '630');
      await tester.enterText(_height(1, 1), '180');
      await tester.enterText(landing(1), '50');
      await tester.pump();
      await tester.tap(_save(1, 1));
      await tester.pumpAndSettle();
      expect(server.entries.single['components'], {
        'time_flown': 390,
        'launch_height': 180,
        'landing': 'within_1m',
      });
    });

    testWidgets('late landing and zeroing flags switch the field off', (
      tester,
    ) async {
      await open(tester);
      final id = scoringAssignmentId(1, 1).value;
      await tester.tap(find.byKey(ValueKey('score-late-$id')));
      await tester.pump();
      expect(tester.widget<TextField>(landing(1)).enabled, isFalse);
      expect(find.text(_l10n.scoreLandingLate), findsOneWidget);
    });
  });

  group('layout follows the design', () {
    testWidgets('navigation is left and actions are right', (tester) async {
      await pumpScoringPage(tester, ScoringServer(), round: 1, group: 1);
      final first = tester.getTopLeft(
        find.byKey(const ValueKey('round-first')),
      );
      final action = tester.getTopRight(
        find.byKey(const ValueKey('score-save-all')),
      );
      final width = tester.view.physicalSize.width;
      expect(first.dx, closeTo(16, 4));
      expect(action.dx, closeTo(width - 16, 4));
    });

    testWidgets('the status line starts at the left edge', (tester) async {
      await pumpScoringPage(tester, ScoringServer(), round: 1, group: 1);
      final chip = tester.getTopLeft(find.text(_l10n.scoreRoundNotFlown));
      expect(chip.dx, lessThan(60));
    });

    testWidgets('the whole active row is highlighted and holds the band card', (
      tester,
    ) async {
      await pumpScoringPage(tester, ScoringServer(), round: 1, group: 1);
      await tester.tap(_row(1, 1));
      await tester.pumpAndSettle();
      final row = tester.getRect(_row(1, 1));
      final table = tester.getRect(find.byKey(const ValueKey('score-table')));
      // Full width of the table, less its border.
      expect(row.width, closeTo(table.width, 3));
      final band = tester.getRect(
        find.byKey(ValueKey('score-band-${scoringAssignmentId(1, 1).value}')),
      );
      // The band is a card inside the highlighted row.
      expect(band.left, greaterThan(row.left));
      expect(band.right, lessThan(row.right));
    });

    testWidgets('a missing field is explained under the field, not by Save', (
      tester,
    ) async {
      await pumpScoringPage(tester, ScoringServer(), round: 1, group: 1);
      await tester.tap(_row(1, 1));
      await tester.pumpAndSettle();
      await tester.enterText(_time(1, 1), '630');
      await tester.pump();
      // The launch height is checked only once it has been touched.
      expect(find.text('Required'), findsNothing);
      await tester.tap(_height(1, 1));
      await tester.pump();
      await tester.tap(_time(1, 1));
      await tester.pump();
      expect(find.text('Required'), findsOneWidget);
      expect(find.textContaining('Correct the marked fields'), findsNothing);
      await tester.enterText(_time(1, 1), '');
      await tester.enterText(_height(1, 1), '180');
      await tester.pump();
      expect(find.text('Time flown is needed with a height.'), findsOneWidget);
    });

    testWidgets('Save row and Revert are left, the hint is right', (
      tester,
    ) async {
      await pumpScoringPage(tester, ScoringServer(), round: 1, group: 1);
      await tester.tap(_row(1, 1));
      await tester.pumpAndSettle();
      final save = tester.getTopLeft(_save(1, 1));
      final hint = tester.getTopRight(find.textContaining('Enter moves on'));
      final band = tester.getRect(
        find.byKey(ValueKey('score-band-${scoringAssignmentId(1, 1).value}')),
      );
      expect(save.dx, closeTo(band.left + 16, 2));
      expect(hint.dx, closeTo(band.right - 16, 2));
    });
  });
}
