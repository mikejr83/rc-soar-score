import 'package:soar_score_core/soar_score_core.dart';
import 'package:test/test.dart';

FlightEntry flight(String id, num time, double bonus) => FlightEntry(
  pilotId: id,
  components: {'time_flown': time},
  landingBonus: bonus,
);

ContestInput contest({num aRound2 = 300}) => ContestInput(
  pilotIds: ['a', 'b'],
  rounds: [
    RoundInput(
      round: 1,
      groups: [
        [flight('a', 500, 50), flight('b', 400, 100)],
      ],
    ),
    RoundInput(
      round: 2,
      groups: [
        [flight('a', aRound2, 0), flight('b', 450, 50)],
      ],
    ),
  ],
);

/// Runs a contest with the official ALES defaults: a 600 s target, Time
/// group scoring, 1 decimal.
Recalculation run(
  ContestInput input, {
  Map<String, Object?> options = const {},
  RecalculationScope? scope,
}) => recalculateContest(
  input,
  profile: AlesProfile(),
  options: options,
  completedRounds: 2,
  scope: scope,
);

void main() {
  test('runs the whole pipeline on a two round contest', () {
    final result = run(contest());

    // Round 1: times 500 and 400 under the 600 s target, so the best time
    // (500) normalizes to 1000 and the landing is added after: a 1000 + 50,
    // b 400 / 500 * 1000 + 100. Round 2: times 300 and 450, best 450: a
    // 300 / 450 * 1000 = 666.7, b 1000 + 50.
    final groupScores = {
      for (final f in result.flights) (f.round, f.pilotId): f.group.groupScore,
    };
    expect(groupScores[(1, 'a')], 1050);
    expect(groupScores[(1, 'b')], 900);
    expect(groupScores[(2, 'a')], 666.7);
    expect(groupScores[(2, 'b')], 1050);

    expect(result.calculationVersion, alesCalculationVersion);
    expect(result.standings.map((s) => s.asOfRound), [1, 2]);
    final first = result.standings[0].ranking;
    expect(first.placeOf('a')!.place, 1);
    final last = result.standings[1];
    expect(last.totals.map((t) => t.overallScore), [1716.7, 1950]);
    expect(last.ranking.placeOf('b')!.place, 1);
    expect(last.ranking.placeOf('a')!.place, 2);
    expect(last.totals.every((t) => !t.isPreliminary), isTrue);
  });

  test('the same input always gives the same result', () {
    expect(run(contest()), run(contest()));
  });

  test('a changed score from round 2 keeps round 1 untouched', () {
    final before = run(contest());
    final after = run(
      contest(aRound2: 500),
      scope: RecalculationScope.forScoreChange(2),
    );
    expect(after.fromRound, 2);
    expect(after.flights.map((f) => f.round).toSet(), {2});
    expect(after.standings.map((s) => s.asOfRound), [2]);
    // Round 2 now: times 500 and 450, best 500: a 1000, b 450 / 500 * 1000
    // + 50.
    expect(after.standings.single.totals.map((t) => t.overallScore), [
      2050,
      1850,
    ]);
    expect(
      after.standings.single.totals.map((t) => t.overallScore),
      isNot(before.standings.last.totals.map((t) => t.overallScore)),
    );
  });

  test('a scoped run equals the tail of a full run', () {
    final full = run(contest());
    final scoped = run(contest(), scope: RecalculationScope.forScoreChange(2));
    expect(scoped.standings, [full.standings.last]);
    expect(scoped.flights, full.flights.where((f) => f.round == 2).toList());
  });

  test('a recalculating option change gives the recomputed results', () {
    final raw = run(contest(), options: {'group_score_mode': 'Raw'});
    final scores = {
      for (final f in raw.flights) (f.round, f.pilotId): f.group.groupScore,
    };
    // Raw mode scores the raw flight: the time points plus the landing.
    expect(scores[(1, 'a')], 550);
    expect(scores[(1, 'b')], 500);
    expect(raw.standings.last.totals.map((t) => t.overallScore), [850, 1000]);
  });

  test('a pilot who has not flown a round is preliminary', () {
    final input = ContestInput(
      pilotIds: ['a', 'b'],
      rounds: [
        RoundInput(
          round: 1,
          groups: [
            [flight('a', 500, 0)],
          ],
        ),
      ],
    );
    final totals = recalculateContest(
      input,
      profile: AlesProfile(),
      options: const {},
      completedRounds: 1,
    ).standings.single.totals;
    expect(totals.firstWhere((t) => t.pilotId == 'a').isPreliminary, isFalse);
    expect(totals.firstWhere((t) => t.pilotId == 'b').isPreliminary, isTrue);
    expect(totals.firstWhere((t) => t.pilotId == 'b').overallScore, 0);
  });

  test('drops and teams run through the pipeline', () {
    final result = recalculateContest(
      ContestInput(
        pilotIds: ['a', 'b'],
        rounds: contest().rounds,
        teams: [
          TeamEntry(teamId: 't', pilotIds: ['a', 'b']),
        ],
      ),
      profile: AlesProfile(),
      options: const {},
      completedRounds: 2,
      dropAfterRounds: [2],
      teamPilotCount: 2,
    );
    final standing = result.standings.last;
    // a keeps 1050 and drops 666.7; b keeps 1000 + 50 and drops 900.
    expect(standing.totals.first.droppedRounds, [2]);
    expect(standing.totals.first.overallScore, 1050);
    expect(standing.totals.last.droppedRounds, [1]);
    expect(standing.totals.last.overallScore, 1050);
    expect(standing.teams.single.total, 1050 + 1050);
  });

  test('an unknown pilot in a group is rejected', () {
    expect(
      () => recalculateContest(
        ContestInput(
          pilotIds: ['a'],
          rounds: [
            RoundInput(
              round: 1,
              groups: [
                [flight('a', 500, 0), flight('x', 400, 0)],
              ],
            ),
          ],
        ),
        profile: AlesProfile(),
        options: const {},
        completedRounds: 1,
      ),
      throwsArgumentError,
    );
  });

  test('invalid components fail the whole recalculation', () {
    Recalculation invalid(Map<String, Object?> components) =>
        recalculateContest(
          ContestInput(
            pilotIds: ['a'],
            rounds: [
              RoundInput(
                round: 1,
                groups: [
                  [FlightEntry(pilotId: 'a', components: components)],
                ],
              ),
            ],
          ),
          profile: AlesProfile(),
          options: const {},
          completedRounds: 1,
        );
    // A negative time is out of range.
    expect(
      () => invalid({'time_flown': -5}),
      throwsA(isA<ScoringValidationError>()),
    );
    // Two of the zero-status flags is an exclusive status.
    expect(
      () => invalid({'motor_restart': true, 'out_of_bounds': true}),
      throwsA(isA<ScoringValidationError>()),
    );
  });

  group('the worked examples from the ALES rules', () {
    // Target 480 s, 1 point per second, 0 decimals, as the rules document
    // configures the contest.
    const exampleOptions = <String, Object?>{
      'target_time': 480,
      'decimal_places': 0,
    };

    ContestInput exampleContest() => ContestInput(
      pilotIds: ['a', 'b', 'c'],
      rounds: [
        RoundInput(
          round: 1,
          groups: [
            [flight('a', 477, 30), flight('b', 483, 25), flight('c', 470, 50)],
          ],
        ),
      ],
    );

    Map<String, double> scoresOf(Recalculation result) => {
      for (final f in result.flights) f.pilotId: f.group.groupScore,
    };

    test('Time mode normalizes the flight time, then adds the landing', () {
      final result = recalculateContest(
        exampleContest(),
        profile: AlesProfile(),
        options: exampleOptions,
        completedRounds: 1,
      );
      // Raw flight points: a 477 (under the target), b 480 - 3 = 477 (3 s
      // over, inside the one-minute over-flight limit, no flag needed), c
      // 470.
      final flights = {
        for (final f in result.flights) f.pilotId: f.flight as AlesFlightResult,
      };
      expect(flights['a']!.flightPoints, 477);
      expect(flights['b']!.flightPoints, 477);
      expect(flights['c']!.flightPoints, 470);
      expect(flights['b']!.overflightSeconds, 3);
      // The best time score is 477, held by a and b, so they start from 1000
      // and add their landings: 1030 and 1025. c scores 470 / 477 * 1000 =
      // 985.3, adds its 50 landing to 1035.3, rounded to 0 decimals.
      expect(scoresOf(result), {'a': 1030, 'b': 1025, 'c': 1035});
      final standing = result.standings.single;
      expect(standing.totals.map((t) => t.overallScore), [1030, 1025, 1035]);
      expect(standing.ranking.placeOf('c')!.place, 1);
      expect(standing.ranking.placeOf('a')!.place, 2);
      expect(standing.ranking.placeOf('b')!.place, 3);
    });

    test('Normalized mode normalizes flight points plus the landing', () {
      final result = recalculateContest(
        exampleContest(),
        profile: AlesProfile(),
        options: {...exampleOptions, 'group_score_mode': 'Normalized'},
        completedRounds: 1,
      );
      // Raw scores: a 477 + 30 = 507, b 477 + 25 = 502, c 470 + 50 = 520.
      // The best is c: a 507 / 520 * 1000 = 975, b 502 / 520 * 1000 = 965.4
      // rounded to 0 decimals, c 1000.
      expect(scoresOf(result), {'a': 975, 'b': 965, 'c': 1000});
    });
  });

  group('the over-flight boundary', () {
    Recalculation singleFlight(
      Map<String, Object?> components, {
      Map<String, Object?> options = const {},
    }) => recalculateContest(
      ContestInput(
        pilotIds: ['a'],
        rounds: [
          RoundInput(
            round: 1,
            groups: [
              [FlightEntry(pilotId: 'a', components: components)],
            ],
           ),
         ],
       ),
       profile: AlesProfile(),
       options: options,
       completedRounds: 1,
     );

    test('flying over the target scores as if the overage flew under it', () {
      final result = singleFlight({'time_flown': 602});
      final flight = result.flights.single.flight as AlesFlightResult;
      // The rules document: 602 s on a 600 s target earns 598 points.
      expect(flight.flightPoints, 598);
      expect(flight.overflightSeconds, 2);
    });

    test('exactly one minute past the target needs no flag', () {
      final result = singleFlight({'time_flown': 660});
      final flight = result.flights.single.flight as AlesFlightResult;
      // 660 s is 60 s past the 600 s target, not more than a minute: the
      // flight scores 660 - 2 * 60 = 540 points.
      expect(flight.outcome, FlightOutcome.scored);
      expect(flight.flightPoints, 540);
      expect(flight.zeroReasons, isEmpty);
      expect(flight.overflightSeconds, 60);
    });

    test('one second more past the limit requires the flag', () {
      expect(
        () => singleFlight({'time_flown': 661}),
        throwsA(isA<ScoringValidationError>()),
      );
      final result = singleFlight({
        'time_flown': 661,
        'overflight_gt_one_min': true,
      });
      final flight = result.flights.single.flight;
      expect(flight.outcome, FlightOutcome.zero);
      expect(flight.zeroReasons, [AlesZeroReason.overflightOverOneMinute]);
      expect(result.flights.single.group.groupScore, 0);
    });

    test('a fractional second over the limit needs the flag too', () {
      const fractional = <String, Object?>{'fractional_seconds': 1};
      expect(
        () => singleFlight({'time_flown': 660.1}, options: fractional),
        throwsA(isA<ScoringValidationError>()),
      );
      final result = singleFlight({
        'time_flown': 660.1,
        'overflight_gt_one_min': true,
      }, options: fractional);
      expect(result.flights.single.flight.zeroReasons, [
        AlesZeroReason.overflightOverOneMinute,
      ]);
    });

    test('the flag is rejected at and under the limit', () {
      for (final time in const [659, 660]) {
        expect(
          () =>
              singleFlight({'time_flown': time, 'overflight_gt_one_min': true}),
          throwsA(isA<ScoringValidationError>()),
        );
      }
    });
  });

  group('forced zeros', () {
    Recalculation twoFlights(FlightEntry zeroed) =>
        recalculateContest(
          ContestInput(
            pilotIds: ['a', 'b'],
            rounds: [
              RoundInput(
                round: 1,
                groups: [
                  [flight('a', 500, 0), zeroed],
                ],
              ),
            ],
          ),
          profile: AlesProfile(),
          options: const {},
          completedRounds: 1,
        );

    test('each status flag alone zeroes the flight and its landing', () {
      for (final (components, reason) in const [
        (
          {'time_flown': 500, 'motor_restart': true},
          AlesZeroReason.motorRestart,
        ),
        (
          {'time_flown': 400, 'out_of_bounds': true},
          AlesZeroReason.outOfBounds,
        ),
        (
          {'time_flown': 700, 'overflight_gt_one_min': true},
          AlesZeroReason.overflightOverOneMinute,
        ),
      ]) {
        final result = twoFlights(
          FlightEntry(
            pilotId: 'b',
            components: components,
            landingBonus: 30,
          ),
        );
        final flight = result.flights.singleWhere((f) => f.pilotId == 'b');
        expect(flight.flight.outcome, FlightOutcome.zero);
        expect(flight.flight.zeroReasons, [reason]);
        expect(flight.flight.landingBonus, 0);
        expect(flight.flight.rawScore, 0);
        // The zeroed flight scores nothing in the group and keeps no
        // landing.
        expect(flight.group.groupScore, 0);
        expect(
          result.flights.singleWhere((f) => f.pilotId == 'a').group.groupScore,
          1000,
        );
      }
    });

    test('two status flags together are rejected', () {
      expect(
        () => twoFlights(
          FlightEntry(
            pilotId: 'b',
            components: {'motor_restart': true, 'out_of_bounds': true},
          ),
        ),
        throwsA(isA<ScoringValidationError>()),
      );
    });

    test('a blank score is an ordinary zero with no reason', () {
      final result = twoFlights(
        FlightEntry(pilotId: 'b', components: const {}),
      );
      final flight = result.flights.singleWhere((f) => f.pilotId == 'b');
      expect(flight.flight.outcome, FlightOutcome.zero);
      expect(flight.flight.zeroReasons, isEmpty);
      expect(flight.flight.rawScore, 0);
    });
  });

  test('a flight penalty larger than the score floors the raw score at '
      'zero', () {
    final result = recalculateContest(
      ContestInput(
        pilotIds: ['a'],
        rounds: [
          RoundInput(
            round: 1,
            groups: [
              [
                FlightEntry(
                  pilotId: 'a',
                  components: {'time_flown': 100, 'flight_penalty': 150},
                  landingBonus: 10,
                ),
              ],
            ],
          ),
          ],
        ),
        profile: AlesProfile(),
        options: {'group_score_mode': 'Raw'},
        completedRounds: 1,
      );
    final flight = result.flights.single.flight;
    // 100 flight points plus a 10 landing less a 150 penalty is -40, which
    // the rules floor at zero.
    expect(flight.flightPoints, 100);
    expect(flight.flightPenalty, 150);
    expect(flight.rawScore, 0);
    expect(result.flights.single.group.groupScore, 0);
  });

  test('the all-zero-raw rule beats Time mode in every mode', () {
    // A zero-raw flight with a landing bonus offset by a flight penalty:
    // Time mode would normalize its time score and add the bonus back. The
    // all-zero-raw rule zeroes the whole group instead, whatever the mode
    // (`plan/business-requirements/disciplines/ales.md`).
    final allZero = ContestInput(
      pilotIds: ['a'],
      rounds: [
        RoundInput(
          round: 1,
          groups: [
            [
              FlightEntry(
                pilotId: 'a',
                components: {'time_flown': 100, 'flight_penalty': 150},
                landingBonus: 10,
              ),
            ],
          ],
        ),
      ],
    );
    for (final mode in const ['Time', 'Raw', 'Normalized']) {
      final result = run(allZero, options: {'group_score_mode': mode});
      expect(result.flights.single.group.groupScore, 0);
    }
  });

  test('a group with every raw score zero scores zero in Time mode', () {
    final result = run(
      ContestInput(
        pilotIds: ['a', 'b'],
        rounds: [
          RoundInput(
            round: 1,
            groups: [
              [
                FlightEntry(
                  pilotId: 'a',
                  components: {'time_flown': 100, 'flight_penalty': 150},
                  landingBonus: 10,
                ),
                FlightEntry(
                  pilotId: 'b',
                  components: {'time_flown': 120, 'flight_penalty': 170},
                  landingBonus: 20,
                ),
              ],
            ],
          ),
        ],
      ),
    );
    // Both flights floor at a zero raw score, so the whole group scores
    // zero: Time mode adds the landing after normalizing, and the rules
    // forbid that when every raw score is zero.
    for (final f in result.flights) {
      expect(f.flight.rawScore, 0);
      expect(f.group.groupScore, 0);
    }
  });

  test('the all-zero check ignores retired pilots', () {
    final result = run(
      ContestInput(
        pilotIds: ['a', 'b'],
        rounds: [
          RoundInput(
            round: 1,
            groups: [
              [
                FlightEntry(
                  pilotId: 'a',
                  components: {'time_flown': 500},
                  retired: true,
                ),
                FlightEntry(
                  pilotId: 'b',
                  components: {'time_flown': 100, 'flight_penalty': 150},
                  landingBonus: 10,
                ),
              ],
            ],
          ),
        ],
      ),
    );
    // a is retired and keeps its 500 raw score; b's 100 flight points less
    // the 150 penalty floor at a zero raw score. The group has no eligible
    // nonzero raw score, so it scores zero.
    final a = result.flights.singleWhere((f) => f.pilotId == 'a');
    expect(a.flight.rawScore, 500);
    expect(a.group.groupScore, 0);
    final b = result.flights.singleWhere((f) => f.pilotId == 'b');
    expect(b.flight.rawScore, 0);
    expect(b.group.groupScore, 0);
  });
}
