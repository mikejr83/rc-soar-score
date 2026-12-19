import 'package:soar_score_core/soar_score_core.dart';
import 'package:test/test.dart';

/// An F3J contest on the 600 s working time with Time group scoring, so a
/// time under the working time earns one point a second and the group score
/// is the time score normalized to 1000, truncated to the default 1 decimal.
/// The landings stay at 0 below. The re-flight rules are the shared duration
/// rules, verified here with the F3J profile, plus the F3J late landing and
/// cumulative penalty rules.
const f3jOptions = <String, Object?>{
  'working_time': 600,
  'group_score_mode': 'Time',
};

FlightEntry fly(
  String id,
  num time, {
  int sequence = 1,
  bool claimed = false,
  double penalty = 0,
  double bonus = 0,
  bool lateLanding = false,
}) => FlightEntry(
  pilotId: id,
  components: {'time_flown': time, if (lateLanding) 'late_landing': true},
  landingBonus: bonus,
  flightSequence: sequence,
  claimed: claimed,
  cumulativePenalty: penalty,
);

Recalculation run(
  List<List<List<FlightEntry>>> rounds, {
  List<String> pilots = const ['a', 'b', 'c', 'd'],
  List<int> dropAfterRounds = const [],
}) => recalculateContest(
  ContestInput(
    pilotIds: pilots,
    rounds: [
      for (var i = 0; i < rounds.length; i++)
        RoundInput(round: i + 1, groups: rounds[i]),
    ],
  ),
  profile: F3jProfile(),
  options: f3jOptions,
  completedRounds: rounds.length,
  dropAfterRounds: dropAfterRounds,
);

RoundFlight flightOf(Recalculation r, String pilot, int sequence) => r.flights
    .singleWhere((f) => f.pilotId == pilot && f.flightSequence == sequence);

double total(Recalculation r, String pilot) =>
    r.standings.last.totals.singleWhere((t) => t.pilotId == pilot).overallScore;

void main() {
  group('the engine with re-flights', () {
    test('a whole-group re-fly keeps each group normalized on its own', () {
      // Group 1 flew; the entire group re-flies as group 2. b is the claimant
      // (the original flight was disturbed) and flew badly the first time.
      final result = run([
        [
          [fly('a', 590), fly('b', 100), fly('c', 500)],
          [
            fly('a', 560, sequence: 2),
            fly('b', 580, sequence: 2, claimed: true),
            fly('c', 520, sequence: 2),
          ],
          [fly('d', 400)],
        ],
      ]);

      // Original group: maximum 590 (a); re-flight group: maximum 580 (b).
      expect(flightOf(result, 'a', 1).group.groupScore, 1000);
      expect(flightOf(result, 'b', 1).group.groupScore, 169.4);
      expect(flightOf(result, 'c', 1).group.groupScore, 847.4);
      expect(flightOf(result, 'b', 2).group.groupScore, 1000);
      expect(flightOf(result, 'a', 2).group.groupScore, 965.5);
      expect(flightOf(result, 'c', 2).group.groupScore, 896.5);

      // b takes the re-flight; a and c keep the better of their two flights.
      expect(flightOf(result, 'b', 2).selected, isTrue);
      expect(flightOf(result, 'b', 1).selected, isFalse);
      expect(
        flightOf(result, 'b', 1).selection,
        FlightSelectionReason.replacedByClaim,
      );
      expect(flightOf(result, 'a', 1).selected, isTrue);
      expect(flightOf(result, 'a', 2).selected, isFalse);
      expect(flightOf(result, 'c', 2).selected, isTrue);
      expect(flightOf(result, 'c', 1).selected, isFalse);

      // One score per pilot in the round.
      expect(total(result, 'a'), 1000);
      expect(total(result, 'b'), 1000);
      expect(total(result, 'c'), 896.5);
      expect(total(result, 'd'), 1000);
    });

    test('a claimant with a worse re-flight still takes the re-flight', () {
      final result = run([
        [
          [fly('a', 590), fly('b', 580)],
          [fly('a', 300, sequence: 2, claimed: true), fly('c', 500)],
          [fly('d', 400)],
        ],
      ]);

      // a's re-flight group: maximum 500 (c), so a scores 600 of 1000.
      expect(flightOf(result, 'a', 2).group.groupScore, 600);
      expect(flightOf(result, 'a', 2).selected, isTrue);
      expect(total(result, 'a'), 600);
    });

    test('the claimant\'s original stays in its group as entered', () {
      // a's original score was zeroed; others' normalization is unaffected by
      // the re-flight and the zero stays in the original group.
      final withoutReflight = run([
        [
          [fly('a', 0), fly('b', 500)],
          [fly('c', 400)],
          [fly('d', 300)],
        ],
      ]);
      final withReflight = run([
        [
          [fly('a', 0), fly('b', 500)],
          [fly('a', 450, sequence: 2, claimed: true), fly('c', 400)],
          [fly('d', 300)],
        ],
      ]);
      expect(
        flightOf(withReflight, 'b', 1).group.groupScore,
        flightOf(withoutReflight, 'b', 1).group.groupScore,
      );
      expect(total(withReflight, 'a'), 1000);
    });

    test('a random draw from several groups normalizes in the new group', () {
      final result = run([
        [
          [fly('a', 590), fly('b', 500)],
          [fly('c', 580), fly('d', 400)],
          [
            fly('a', 540, sequence: 2),
            fly('d', 450, sequence: 2, claimed: true),
          ],
        ],
      ]);
      expect(flightOf(result, 'a', 2).group.groupScore, 1000);
      expect(flightOf(result, 'd', 2).group.groupScore, 833.3);
      // a's two flights tie at 1000, so the flight flown first counts; d is
      // the claimant (833.3).
      expect(flightOf(result, 'a', 1).selected, isTrue);
      expect(total(result, 'd'), 833.3);
      // The original groups' other pilots are unchanged.
      expect(flightOf(result, 'b', 1).group.groupScore, 847.4);
      expect(flightOf(result, 'c', 1).group.groupScore, 1000);
    });

    test('a move into a re-flight group only adds that group', () {
      final result = run([
        [
          [fly('a', 590), fly('b', 500)],
          [fly('b', 520, sequence: 2, claimed: true)],
          [fly('c', 400), fly('d', 300)],
        ],
      ]);
      expect(flightOf(result, 'b', 2).group.groupScore, 1000);
      expect(total(result, 'b'), 1000);
    });

    test('a re-flight of a re-flight: the last claimed flight counts', () {
      final result = run([
        [
          [fly('a', 590), fly('b', 500)],
          [
            fly('b', 560, sequence: 2, claimed: true),
            fly('c', 540, sequence: 2),
          ],
          [
            fly('b', 400, sequence: 3, claimed: true),
            fly('c', 580, sequence: 3),
          ],
          [fly('d', 300)],
        ],
      ]);
      expect(flightOf(result, 'b', 3).selected, isTrue);
      expect(flightOf(result, 'b', 2).selected, isFalse);
      expect(flightOf(result, 'b', 1).selected, isFalse);
      // c flew both re-flights without a claim: the higher normalized score.
      expect(flightOf(result, 'c', 3).group.groupScore, 1000);
      expect(flightOf(result, 'c', 3).selected, isTrue);
      expect(flightOf(result, 'c', 2).selected, isFalse);
      expect(total(result, 'b'), 689.6);
    });

    test('a review changing the original after a re-flight changes the '
        'outcome for a pilot who did not claim', () {
      List<List<FlightEntry>> groups(num aOriginal) => [
        [fly('a', aOriginal), fly('b', 500)],
        [fly('a', 400, sequence: 2), fly('c', 450, claimed: true)],
        [fly('d', 300)],
      ];
      final before = run([groups(450)]);
      final after = run([groups(520)]);
      // Original group maximum 500 (b) then 520 (a).
      expect(flightOf(before, 'a', 1).selected, isTrue);
      expect(flightOf(after, 'a', 1).selected, isTrue);
      expect(total(after, 'a'), 1000);
      expect(total(before, 'a'), 900);
      // The review also moves b in the original group.
      expect(
        flightOf(after, 'b', 1).group.groupScore,
        isNot(flightOf(before, 'b', 1).group.groupScore),
      );
    });

    test('totals and drops see one score per round', () {
      final result = run(
        [
          [
            [fly('a', 590), fly('b', 500)],
            [fly('a', 300, sequence: 2, claimed: true), fly('c', 450)],
            [fly('d', 300)],
          ],
          [
            [fly('a', 590), fly('b', 500), fly('c', 400), fly('d', 300)],
          ],
        ],
        dropAfterRounds: const [2],
      );
      final totals = result.standings.last.totals;
      final a = totals.singleWhere((t) => t.pilotId == 'a');
      expect(a.droppedRounds, hasLength(1));
      // Round 1 counted once (the re-flight, 666.6); round 2 is 1000, so
      // round 1 is the dropped one.
      expect(a.droppedRounds.single, 1);
      expect(a.overallScore, 1000);
    });

    test('a pending claim keeps the original out of the round score but '
        'in its group', () {
      Recalculation withPending(List<FlightEntry> reflightGroup) =>
          recalculateContest(
            ContestInput(
              pilotIds: ['a', 'b', 'c', 'd'],
              rounds: [
                RoundInput(
                  round: 1,
                  groups: [
                    [fly('a', 590), fly('b', 500)],
                    if (reflightGroup.isNotEmpty) reflightGroup,
                    [fly('c', 400), fly('d', 300)],
                  ],
                  pendingClaims: reflightGroup.isEmpty ? const {'a': 2} : {},
                ),
              ],
            ),
            profile: F3jProfile(),
            options: f3jOptions,
            completedRounds: 1,
          );

      final pending = withPending(const []);
      expect(flightOf(pending, 'a', 1).group.groupScore, 1000);
      expect(flightOf(pending, 'b', 1).group.groupScore, 847.4);
      expect(flightOf(pending, 'a', 1).selected, isFalse);
      expect(
        flightOf(pending, 'a', 1).selection,
        FlightSelectionReason.awaitingClaim,
      );
      expect(total(pending, 'a'), 0);

      final scored = withPending([
        fly('a', 300, sequence: 2, claimed: true),
        fly('c', 500, sequence: 2),
      ]);
      expect(flightOf(scored, 'a', 2).selected, isTrue);
      expect(
        flightOf(scored, 'a', 2).selection,
        FlightSelectionReason.claimedReflight,
      );
      expect(total(scored, 'a'), 600);
    });

    test(
      'a pending claim keeps the round penalty in the provisional total',
      () {
        final result = recalculateContest(
          ContestInput(
            pilotIds: ['a', 'b', 'c', 'd'],
            rounds: [
              RoundInput(
                round: 1,
                groups: [
                  [fly('a', 590), fly('b', 500), fly('c', 400), fly('d', 300)],
                ],
              ),
              RoundInput(
                round: 2,
                groups: [
                  [fly('a', 500, penalty: 100), fly('b', 450)],
                ],
                pendingClaims: {'a': 2},
              ),
            ],
          ),
          profile: F3jProfile(),
          options: f3jOptions,
          completedRounds: 2,
        );

        // a's round 1 is 1000 (the group maximum); round 2 waits for the
        // unscored re-flight and counts zero, but the 100 penalty on the
        // round still counts.
        final a = result.standings.last.totals.singleWhere(
          (t) => t.pilotId == 'a',
        );
        expect(a.penaltyTotal, 100);
        expect(a.overallScore, 900);
        expect(a.isPreliminary, isTrue);

        final pending = result.flights.singleWhere(
          (f) => f.pilotId == 'a' && f.round == 2,
        );
        expect(pending.selected, isFalse);
        expect(pending.selection, FlightSelectionReason.awaitingClaim);
      },
    );

    test('two flights of one pilot with the same sequence are refused', () {
      expect(
        () => run([
          [
            [fly('a', 590)],
            [fly('a', 500)],
          ],
        ]),
        throwsArgumentError,
      );
    });

    test(
      'a penalty on a superseded flight still counts in the round total',
      () {
        // b is the claimant, so the re-flight (group maximum 580, 1000)
        // replaces b's original (847.4), which carries the penalty.
        final result = run([
          [
            [fly('a', 590), fly('b', 500, penalty: 100)],
            [
              fly('a', 560, sequence: 2),
              fly('b', 580, sequence: 2, claimed: true),
            ],
            [fly('c', 400)],
          ],
        ]);

        expect(flightOf(result, 'b', 1).selected, isFalse);
        expect(flightOf(result, 'b', 2).selected, isTrue);
        final totals = result.standings.last.totals;
        final a = totals.singleWhere((t) => t.pilotId == 'a');
        final b = totals.singleWhere((t) => t.pilotId == 'b');
        // a keeps the original (1000 > 965.5) and has no penalty.
        expect(a.penaltyTotal, 0);
        expect(a.overallScore, 1000);
        // b takes the re-flight (1000) minus the penalty on its original.
        expect(b.penaltyTotal, 100);
        expect(b.overallScore, 900);
      },
    );

    test('penalties on every flight of a pilot\'s round are summed', () {
      // a did not claim and keeps the original (1000 > 892.8); the
      // penalties on both of a's flights count for the round.
      final result = run([
        [
          [fly('a', 590, penalty: 100), fly('b', 500)],
          [fly('a', 500, sequence: 2, penalty: 50), fly('c', 560)],
          [fly('d', 400)],
        ],
      ]);

      expect(flightOf(result, 'a', 1).selected, isTrue);
      expect(flightOf(result, 'a', 2).selected, isFalse);
      final a = result.standings.last.totals.singleWhere(
        (t) => t.pilotId == 'a',
      );
      expect(a.penaltyTotal, 150);
      expect(a.overallScore, 850);
    });
  });

  group('the F3J rules with re-flights', () {
    test('a late landing flight in a re-flight group carries its penalty '
        'into the group', () {
      // a landed late: no landing bonus (the 50 entered is dropped) and the
      // fixed 30 point penalty. The re-flight group normalizes on its own.
      final result = run([
        [
          [fly('a', 500, bonus: 50, lateLanding: true), fly('b', 500)],
          [
            fly('a', 550, sequence: 2, claimed: true),
            fly('c', 500, sequence: 2),
          ],
        ],
      ]);

      final original = flightOf(result, 'a', 1);
      final late = original.flight as F3jFlightResult;
      expect(late.lateLanding, isTrue);
      expect(late.flightPoints, 500);
      expect(late.landingBonus, 0);
      expect(late.latePenalty, 30);
      expect(late.rawScore, 470);
      // The group maximum is b's 500: a's 470 time score is 940 of 1000.
      expect(original.group.groupScore, 940);
      expect(original.selected, isFalse);
      expect(original.selection, FlightSelectionReason.replacedByClaim);

      // a is the claimant, so the re-flight replaces the late flight.
      expect(flightOf(result, 'a', 2).selected, isTrue);
      expect(total(result, 'a'), 1000);
      expect(flightOf(result, 'c', 2).group.groupScore, 909.0);
    });

    test('a late landing flight that counts keeps its penalty in the '
        'total alongside a cumulative penalty', () {
      final result = run([
        [
          [fly('a', 500, penalty: 100, lateLanding: true), fly('b', 400)],
        ],
      ]);

      // a's time score is 470, the group maximum, so the group scores 1000;
      // the director's 100 cumulative penalty then leaves 900.
      final a = result.standings.last.totals.singleWhere(
        (t) => t.pilotId == 'a',
      );
      expect(a.penaltyTotal, 100);
      expect(a.overallScore, 900);
      // b's 400 time score over a's 470: 851.0 truncated to 1 decimal.
      expect(flightOf(result, 'b', 1).group.groupScore, 851.0);
    });
  });
}
