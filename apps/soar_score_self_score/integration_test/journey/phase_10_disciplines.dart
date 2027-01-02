import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soar_score_self_score/router.dart';
import 'package:soar_score_self_score/widgets/entry/attempt_row.dart';

import '../support/director_api.dart';
import '../support/entry_form.dart';
import '../support/launch_app.dart';
import '../support/pilot_session.dart';
import 'journey.dart';
import 'phase_2_invitation.dart';

/// The fields one discipline's form shows, to check the form follows the
/// contest's profile.
class _Discipline {
  const _Discipline({
    required this.name,
    required this.profileId,
    required this.options,
    required this.offset,
    required this.time,
    required this.reviewTime,
    required this.present,
    required this.absent,
    this.zero,
  });

  final String name;
  final String profileId;
  final Map<String, Object?> options;

  /// Moves the seed's ids away from the F5J contest and the other disciplines.
  final int offset;

  /// The time the pilot types, and the changed time the review asks for.
  final String time;
  final String reviewTime;

  /// Labels the form must show, and must not.
  final List<String> present;
  final List<String> absent;

  /// For F3L and F5L: the switch of a zero condition the pilot enters in
  /// round 2, after a time of the 9:00 working time was refused.
  final String? zero;
}

const _overflight = 'Over-flight of more than one minute';
const _over30 = 'Over 30 seconds late';
const _limiter = 'Launch limiter invalid';

const _disciplines = [
  _Discipline(
    name: 'F3J',
    profileId: f3jProfileId,
    options: {'working_time': 600},
    offset: 0x10000,
    // F3J times to a tenth.
    time: '900.5',
    reviewTime: '930.5',
    present: ['Time flown', 'Late landing', 'Out of bounds'],
    absent: ['Launch height (m)', 'Motor restart', 'No altitude recorded'],
  ),
  _Discipline(
    name: 'ALES',
    profileId: alesProfileId,
    options: {'target_time': 600},
    offset: 0x20000,
    time: '900',
    reviewTime: '930',
    present: ['Time flown', 'Motor restart', 'Out of bounds', _overflight],
    absent: ['Launch height (m)', 'Late landing', 'No altitude recorded'],
  ),
  _Discipline(
    name: 'Thermal Duration',
    profileId: thermalProfileId,
    options: {'target_time': 600},
    offset: 0x30000,
    time: '900',
    reviewTime: '930',
    present: ['Time flown', 'Out of bounds', _overflight],
    absent: [
      'Launch height (m)',
      'Motor restart',
      'Late landing',
      'No altitude recorded',
    ],
  ),
  _Discipline(
    name: 'F3L',
    profileId: f3lProfileId,
    options: {'target_time': 360, 'working_time': 540},
    offset: 0x40000,
    // Four seconds over the 6:00 maximum still scores.
    time: '604',
    reviewTime: '555',
    present: ['Time flown', 'Late landing', 'Out of bounds', _over30],
    absent: [
      'Launch height (m)',
      'Motor restart',
      'No altitude recorded',
      _overflight,
      _limiter,
    ],
    zero: _over30,
  ),
  _Discipline(
    name: 'F5L',
    profileId: f5lProfileId,
    options: {'target_time': 390, 'working_time': 540},
    offset: 0x50000,
    // Seven seconds over the 6:30 maximum still scores.
    time: '637',
    reviewTime: '630',
    present: ['Time flown', 'Late landing', 'Out of bounds', _over30, _limiter],
    absent: [
      'Launch height (m)',
      'Motor restart',
      'No altitude recorded',
      _overflight,
    ],
    zero: _limiter,
  ),
];

/// Phase 10: the pilot enters a score and asks for a review in each of the
/// other duration disciplines (F3J, ALES, Thermal Duration, F3L, F5L). Each has
/// its own contest, set up through the API, and the form follows the contest's
/// profile. Last, an F3K contest, whose form follows the round's task.
Future<void> phase10Disciplines(WidgetTester tester, Journey journey) async {
  await journey.phase(10, 'Other duration disciplines', () async {
    for (final discipline in _disciplines) {
      late SeededContest contest;
      late String pilotId;
      final pilot = 'Pia ${discipline.name}';
      await journey.step(
        '${discipline.name}: set up the contest (API)',
        () async {
          contest = await seedContest(
            name: 'E2E ${discipline.name} Open',
            pilots: [pilot, 'Quinn ${discipline.name}'],
            rounds: 2,
            groups: 1,
            disciplineProfileId: discipline.profileId,
            discipline: discipline.options,
            idOffset: discipline.offset,
          );
          pilotId = await signInAs(tester, contest, pilot);
        },
      );
      await journey.step(
        '${discipline.name}: the form shows its own fields',
        () async {
          await openPath(tester, scoreEntryPath(contest.id, pilotId, '1'));
          await pumpUntilFound(tester, find.text('Time flown'));
          for (final label in discipline.present) {
            await scrollTo(tester, find.text(label));
            expect(find.text(label), findsOneWidget, reason: label);
          }
          for (final label in discipline.absent) {
            expect(find.text(label), findsNothing, reason: label);
          }
        },
      );
      await journey.step('${discipline.name}: enter and submit', () async {
        await tester.enterText(
          await fieldFor(tester, 'Time flown'),
          discipline.time,
        );
        await tester.pump(const Duration(milliseconds: 300));
        await chooseLanding(tester);
        await tapVisible(tester, find.text('Submit score'));
        await pumpUntilFound(tester, find.textContaining('Score: '));
        expect(find.text('This flight is read-only.'), findsOneWidget);
        // The server's number is a preliminary one until the director says.
        expect(find.textContaining('Official score'), findsNothing);
      });
      await journey.step('${discipline.name}: the score reads back', () async {
        await openPath(tester, resultsPath(contest.id));
        await tester.pump(const Duration(milliseconds: 300));
        await openPath(tester, scoreEntryPath(contest.id, pilotId, '1'));
        await pumpUntilFound(tester, find.text('Time flown'));
        final time = tester.widget<TextField>(
          await fieldFor(tester, 'Time flown'),
        );
        expect(time.controller!.text, discipline.time);
        expect(time.enabled, isFalse);
        expect(find.text('Submit score'), findsNothing);
      });
      await journey.step('${discipline.name}: ask for a review', () async {
        await openPath(tester, reviewPath(contest.id, pilotId, '1'));
        await pumpUntilFound(tester, find.text('Request a review'));
        for (final label in discipline.absent) {
          expect(find.text(label), findsNothing, reason: label);
        }
        await tester.enterText(
          await fieldFor(tester, 'Time flown'),
          discipline.reviewTime,
        );
        await tester.pump(const Duration(milliseconds: 300));
        await tapVisible(tester, find.text('Send review request'));
        await pumpUntilFound(tester, find.text('Review requested'));
      });
      if (discipline.name == 'ALES') {
        await journey.step(
          'ALES: an over-flight is a zero with no time',
          () async {
            await openPath(tester, scoreEntryPath(contest.id, pilotId, '2'));
            await pumpUntilFound(tester, find.text('Time flown'));
            // Whole seconds only: a tenth is refused before anything is sent.
            await tester.enterText(
              await fieldFor(tester, 'Time flown'),
              '900.5',
            );
            await tester.pump(const Duration(milliseconds: 300));
            expect(find.textContaining('whole seconds'), findsWidgets);
            await tapVisible(tester, find.text(_overflight));
            await tester.pump(const Duration(milliseconds: 300));
            expect(
              tester
                  .widget<TextField>(await fieldFor(tester, 'Time flown'))
                  .controller!
                  .text,
              isEmpty,
            );
            await tapVisible(tester, find.text('Submit score'));
            await pumpUntilFound(tester, find.textContaining('Score: '));
            expect(find.textContaining('over-flight'), findsWidgets);
          },
        );
      }
      if (discipline.zero case final zero?) {
        await journey.step(
          '${discipline.name}: a zero condition replaces the time',
          () async {
            await openPath(tester, scoreEntryPath(contest.id, pilotId, '2'));
            await pumpUntilFound(tester, find.text('Time flown'));
            await tester.enterText(await fieldFor(tester, 'Time flown'), '900');
            await tester.pump(const Duration(milliseconds: 300));
            expect(
              find.text('The time must be under the working time of 9:00.'),
              findsOneWidget,
            );
            await tapVisible(tester, find.text(zero));
            await tester.pump(const Duration(milliseconds: 300));
            expect(
              tester
                  .widget<TextField>(await fieldFor(tester, 'Time flown'))
                  .controller!
                  .text,
              isEmpty,
            );
            await tapVisible(tester, find.text('Submit score'));
            await pumpUntilFound(tester, find.textContaining('Score: '));
          },
        );
        await journey.step(
          '${discipline.name}: the group results name the zero',
          () async {
            await tapVisible(tester, find.text('See group results'));
            await pumpUntilFound(
              tester,
              find.textContaining('Zero: ${zero.toLowerCase()}'),
            );
          },
        );
      }
    }
    await _f3k(tester, journey);
  });
}

/// F3K: one field for each attempt of the round's task.
Future<void> _f3k(WidgetTester tester, Journey journey) async {
  late SeededContest contest;
  late String pilotId;
  Finder attempt(int number) => find.descendant(
    of: find.byType(AttemptRow).at(number - 1),
    matching: find.byType(TextField),
  );
  Future<void> type(int number, String time) async {
    await scrollTo(tester, attempt(number));
    await tester.enterText(attempt(number), time);
    await tester.pump(const Duration(milliseconds: 300));
  }

  await journey.step('F3K: set up the contest (API)', () async {
    contest = await seedContest(
      name: 'E2E F3K Open',
      pilots: ['Pia F3K', 'Quinn F3K'],
      rounds: 2,
      groups: 1,
      disciplineProfileId: f3kProfileId,
      discipline: const {},
      roundTasks: const ['G', 'A10'],
      idOffset: 0x60000,
    );
    pilotId = await signInAs(tester, contest, 'Pia F3K');
  });
  await journey.step('F3K: the overview names each task', () async {
    await openPath(tester, pilotPath(contest.id, pilotId));
    await pumpUntilFound(tester, find.text('G: Five longest flights'));
    await scrollTo(tester, find.text('A: Last flight'));
  });
  await journey.step('F3K: enter and submit the attempts', () async {
    await openPath(tester, scoreEntryPath(contest.id, pilotId, '1'));
    await pumpUntilFound(
      tester,
      find.text('Enter the 5 longest attempts, in any order'),
    );
    expect(find.byType(AttemptRow), findsNWidgets(5));
    // 2:01.4 counts 2:00, and the third was flown but scores zero.
    await type(1, '201.4');
    await type(2, '158.2');
    await type(3, '0');
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pump(const Duration(milliseconds: 300));
    await scrollTo(tester, find.text('238.2 points'));
    await tapVisible(tester, find.text('Submit score'));
    await pumpUntilFound(tester, find.text('This score is read-only.'));
  });
  await journey.step('F3K: the score reads back', () async {
    await openPath(tester, resultsPath(contest.id));
    await tester.pump(const Duration(milliseconds: 300));
    await openPath(tester, scoreEntryPath(contest.id, pilotId, '1'));
    await pumpUntilFound(tester, find.text('2:01.4, counts 2:00'));
    expect(find.text('0, scored zero'), findsOneWidget);
    expect(find.text('Not flown'), findsNWidgets(2));
    expect(find.text('238.2 points'), findsOneWidget);
    expect(find.text('Submit score'), findsNothing);
  });
  await journey.step('F3K: the group results list the attempts', () async {
    await tapVisible(tester, find.text('See group results'));
    await pumpUntilFound(tester, find.text('Pilot and attempts'));
    expect(find.text('2:01.4'), findsOneWidget);
    expect(find.text('238.2'), findsOneWidget);
    expect(find.text('1000.0'), findsOneWidget);
    expect(find.text('No score yet'), findsOneWidget);
  });
  await journey.step('F3K: ask for a review', () async {
    await openPath(tester, reviewPath(contest.id, pilotId, '1'));
    await pumpUntilFound(tester, find.text('Request a review'));
    await type(3, '45');
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pump(const Duration(milliseconds: 300));
    await scrollTo(tester, find.text('283.2 points'));
    await tapVisible(tester, find.text('Send review request'));
    await pumpUntilFound(tester, find.text('Review requested'));
    await scrollTo(tester, find.text('Submitted: 0'));
  });
}
