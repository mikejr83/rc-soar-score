import 'package:soar_score_core/soar_score_core.dart';
import 'package:test/test.dart';

/// A Thermal contest on the 600 s target with Time group scoring, so a time
/// at or under the target earns one point a second and the group score is the
/// time normalized to 1000, rounded to the default 0 decimals. The landings
/// stay at 0 below. The re-flight rules are the shared duration rules,
/// verified here with the Thermal profile.
const thermalOptions = <String, Object?>{
  'target_time': 600,
  'group_score_mode': 'Time',
};

FlightEntry fly(
  String id,
  num time, {
  int sequence = 1,
  bool claimed = false,
  double penalty = 0,
}) => FlightEntry(
  pilotId: id,
  components: {'time_flown': time},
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
  profile: ThermalProfile(),
  options: thermalOptions,
  completedRounds: rounds.length,
  dropAfterRounds: dropAfterRounds,
);

RoundFlight flightOf(Recalculation r, String pilot, int sequence) => r
    .flights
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
          [fly('a', 600), fly('b', 100), fly('c', 500)],
          [
            fly('a', 560, sequence: 2),
            fly('b', 580, sequence: 2, claimed: true),
            fly('c', 520, sequence: 2),
          ],
          [fly('d', 400)],
        ],
      ]);

      // Original group: maximum 600 (a); re-flight group: maximum 580 (b).
      expect(flightOf(result, 'a', 1).group.groupScore, 1000);
      expect(flightOf(result, 'b', 1).group.groupScore, 167);
      expect(flightOf(result, 'c', 1).group.groupScore, 833);
      expect(flightOf(result, 'b', 2).group.groupScore, 1000);
      expect(flightOf(result, 'a', 2).group.groupScore, 966);
      expect(flightOf(result, 'c', 2).group.groupScore, 897);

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
      expect(total(result, 'c'), 897);
      expect(total(result, 'd'), 1000);
    });

    test('a claimant with a worse re-flight still takes the re-flight', () {
      final result = run([
        [
          [fly('a', 600), fly('b', 590)],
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
          [fly('a', 600), fly('b', 500)],
          [fly('c', 580), fly('d', 400)],
          [
            fly('a', 540, sequence: 2),
            fly('d', 450, sequence: 2, claimed: true),
          ],
        ],
      ]);
      expect(flightOf(result, 'a', 2).group.groupScore, 1000);
      expect(flightOf(result, 'd', 2).group.groupScore, 833);
      // a's two flights tie at 1000, so the flight flown first counts; d is
      // the claimant (833).
      expect(flightOf(result, 'a', 1).selected, isTrue);
      expect(total(result, 'd'), 833);
      // The original groups' other pilots are unchanged.
      expect(flightOf(result, 'b', 1).group.groupScore, 833);
      expect(flightOf(result, 'c', 1).group.groupScore, 1000);
    });

    test('a move into a re-flight group only adds that group', () {
      final result = run([
        [
          [fly('a', 600), fly('b', 500)],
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
          [fly('a', 600), fly('b', 500)],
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
      expect(total(result, 'b'), 690);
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
            [fly('a', 600), fly('b', 500)],
            [fly('a', 300, sequence: 2, claimed: true), fly('c', 450)],
            [fly('d', 300)],
          ],
          [
            [fly('a', 600), fly('b', 500), fly('c', 400), fly('d', 300)],
          ],
        ],
        dropAfterRounds: const [2],
      );
      final totals = result.standings.last.totals;
      final a = totals.singleWhere((t) => t.pilotId == 'a');
      expect(a.droppedRounds, hasLength(1));
      // Round 1 counted once (the re-flight, 667); round 2 is 1000, so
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
                    [fly('a', 600), fly('b', 500)],
                    if (reflightGroup.isNotEmpty) reflightGroup,
                    [fly('c', 400), fly('d', 300)],
                  ],
                  pendingClaims: reflightGroup.isEmpty ? const {'a': 2} : {},
                ),
              ],
            ),
            profile: ThermalProfile(),
            options: thermalOptions,
            completedRounds: 1,
          );

      final pending = withPending(const []);
      expect(flightOf(pending, 'a', 1).group.groupScore, 1000);
      expect(flightOf(pending, 'b', 1).group.groupScore, 833);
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

    test('a pending claim keeps the round penalty in the provisional total',
        () {
          final result = recalculateContest(
            ContestInput(
              pilotIds: ['a', 'b', 'c', 'd'],
              rounds: [
                RoundInput(
                  round: 1,
                  groups: [
                    [fly('a', 600), fly('b', 500), fly('c', 400), fly('d', 300)],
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
            profile: ThermalProfile(),
            options: thermalOptions,
            completedRounds: 2,
          );

          // a's round 1 is 1000 (the group maximum); round 2 waits for the
          // unscored re-flight and counts zero, but the 100 penalty on the
          // round still counts.
          final a = result.standings.last.totals
              .singleWhere((t) => t.pilotId == 'a');
          expect(a.penaltyTotal, 100);
          expect(a.overallScore, 900);
          expect(a.isPreliminary, isTrue);

          final pending = result.flights
              .singleWhere((f) => f.pilotId == 'a' && f.round == 2);
          expect(pending.selected, isFalse);
          expect(pending.selection, FlightSelectionReason.awaitingClaim);
        });

    test('two flights of one pilot with the same sequence are refused', () {
      expect(
        () => run([
          [
            [fly('a', 600)],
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
        // replaces b's original (833), which carries the penalty.
        final result = run([
          [
            [fly('a', 600), fly('b', 500, penalty: 100)],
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
        // a keeps the original (1000 > 966) and has no penalty.
        expect(a.penaltyTotal, 0);
        expect(a.overallScore, 1000);
        // b takes the re-flight (1000) minus the penalty on its original.
        expect(b.penaltyTotal, 100);
        expect(b.overallScore, 900);
      },
    );

    test('penalties on every flight of a pilot\'s round are summed', () {
      // a did not claim and keeps the original (1000 > 893); the
      // penalties on both of a's flights count for the round.
      final result = run([
        [
          [fly('a', 600, penalty: 100), fly('b', 500)],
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
}
