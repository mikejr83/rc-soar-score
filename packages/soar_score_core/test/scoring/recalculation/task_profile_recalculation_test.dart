import 'package:soar_score_core/soar_score_core.dart';
import 'package:test/test.dart';

import '../../support/task_test_profile.dart';

FlightEntry flight(
  String id,
  num first, {
  num? second,
  int sequence = 1,
  bool claimed = false,
}) => FlightEntry(
  pilotId: id,
  components: {'attempt_1_time': first, 'attempt_2_time': ?second},
  flightSequence: sequence,
  claimed: claimed,
);

/// Longest, fastest, longest. In round 2 pilot c fails, and pilot b re-flies
/// in a group of its own with pilot a.
final input = ContestInput(
  pilotIds: ['a', 'b', 'c'],
  rounds: [
    RoundInput(
      round: 1,
      task: TaskTestProfile.longest,
      groups: [
        [flight('a', 100, second: 200), flight('b', 100), flight('c', 50)],
      ],
    ),
    RoundInput(
      round: 2,
      task: TaskTestProfile.fastest,
      groups: [
        [flight('a', 40), flight('b', 80), flight('c', 0)],
        [
          flight('b', 25, sequence: 2, claimed: true),
          flight('a', 50, sequence: 2),
        ],
      ],
    ),
    RoundInput(
      round: 3,
      task: TaskTestProfile.longest,
      groups: [
        [flight('a', 300), flight('b', 150), flight('c', 300)],
      ],
    ),
  ],
);

void main() {
  final result = recalculateContest(
    input,
    profile: TaskTestProfile(),
    options: const {},
    completedRounds: 3,
    tieBreakerEnabled: true,
  );

  Map<String, double> counted(int round) => {
    for (final f in result.flights)
      if (f.round == round && f.selected) f.pilotId: f.groupScore,
  };

  test('each round is scored by its own task', () {
    expect(counted(1), {'a': 1000, 'b': 500, 'c': 250});
    expect(counted(3), {'a': 1000, 'b': 500, 'c': 1000});
    expect(result.calculationVersion, 'task-test-1');
  });

  test('the lowest time wins and a failed flight does not', () {
    // The failed flight has a raw score of 0, the lowest number there is.
    expect(counted(2)['c'], 0);
    // a keeps the better of 1000 in group 1 and 500 in the re-flight group.
    expect(counted(2)['a'], 1000);
  });

  test('a re-flight uses the task of its credited round', () {
    final reflight = result.flights.singleWhere(
      (f) => f.round == 2 && f.pilotId == 'b' && f.flightSequence == 2,
    );
    expect(reflight.selected, isTrue);
    expect(reflight.groupScore, 1000);
  });

  test('a flight carries its attempts into the calculated flight', () {
    final flight = result.flights.first.flight;
    expect(CalculatedFlight.from(flight).attempts, const [
      FlightAttempt(enteredTime: 100, countedTime: 100),
      FlightAttempt(enteredTime: 200, countedTime: 200),
    ]);
    final calculated = CalculatedFlight.from(flight);
    expect(calculated.flightPoints, 200);
    expect(CalculatedFlight.fromJson(calculated.toJson()), calculated);
  });

  test('a profile without tie-breakers leaves equal scores tied', () {
    final level = recalculateContest(
      ContestInput(
        pilotIds: ['a', 'b'],
        rounds: [
          RoundInput(
            round: 1,
            task: TaskTestProfile.longest,
            groups: [
              [flight('a', 100), flight('b', 100)],
            ],
          ),
        ],
      ),
      profile: TaskTestProfile(),
      options: const {},
      completedRounds: 1,
      tieBreakerEnabled: true,
    );
    final places = level.standings.single.ranking.places;
    expect(
      [for (final p in places) (p.place, p.isTied)],
      [(1, true), (1, true)],
    );
  });

  test('a Flight Penalty is refused where the profile has none', () {
    final profile = TaskTestProfile();
    expect(profile.hasFlightPenalty, isFalse);
    expect(F5jProfile().hasFlightPenalty, isTrue);
    expect(profile.validate({'attempt_1_time': 10, 'flight_penalty': 100}), [
      isA<ScoringIssue>().having((i) => i.code, 'code', 'unknown_field'),
    ]);
  });
}
