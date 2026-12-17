import 'package:soar_score_core/soar_score_core.dart';
import 'package:test/test.dart';

/// The shared duration pipeline driven with the Thermal Duration profile,
/// the same boundaries F5J and ALES are covered at.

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

/// Runs a contest with the official Thermal defaults: a 600 s target,
/// Normalized group scoring, 0 decimals.
Recalculation run(
  ContestInput input, {
  Map<String, Object?> options = const {},
  RecalculationScope? scope,
}) => recalculateContest(
  input,
  profile: ThermalProfile(),
  options: options,
  completedRounds: 2,
  scope: scope,
);

void main() {
  test('resolves from the stored discipline and rules version', () {
    final profile = ScoringProfileRegistry.standard().resolve(
      DisciplineType.thermalDuration,
      1,
    ) as ThermalProfile;

    expect(profile.discipline, DisciplineType.thermalDuration);
    expect(profile.rulesVersion, 1);
    expect(profile.calculationVersion, thermalCalculationVersion);
    // The engine stamps the results it computes with that version.
    final result = recalculateContest(
      contest(),
      profile: profile,
      options: const {},
      completedRounds: 2,
    );
    expect(result.calculationVersion, 'thermal-1');
  });

  test('runs the whole pipeline on a two round contest', () {
    final result = run(contest());

    // Round 1: raw a 550, b 500 -> 1000 and 909. Round 2: raw a 300, b 500
    // -> 600 and 1000 (Normalized mode, 0 decimals).
    final groupScores = {
      for (final f in result.flights) (f.round, f.pilotId): f.group.groupScore,
    };
    expect(groupScores[(1, 'a')], 1000);
    expect(groupScores[(1, 'b')], 909);
    expect(groupScores[(2, 'a')], 600);
    expect(groupScores[(2, 'b')], 1000);

    expect(result.calculationVersion, 'thermal-1');
    expect(result.standings.map((s) => s.asOfRound), [1, 2]);
    final first = result.standings[0].ranking;
    expect(first.placeOf('a')!.place, 1);
    final last = result.standings[1];
    expect(last.totals.map((t) => t.overallScore), [1600, 1909]);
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
    // Round 2 now: raw a 500, b 500 -> both 1000.
    expect(after.standings.single.totals.map((t) => t.overallScore), [
      2000,
      1909,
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
      profile: ThermalProfile(),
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
      profile: ThermalProfile(),
      options: const {},
      completedRounds: 2,
      dropAfterRounds: [2],
      teamPilotCount: 2,
    );
    final standing = result.standings.last;
    // a drops the 600, b drops the 909; both keep 1000.
    expect(standing.totals.first.droppedRounds, [2]);
    expect(standing.totals.first.overallScore, 1000);
    expect(standing.totals.last.droppedRounds, [1]);
    expect(standing.totals.last.overallScore, 1000);
    expect(standing.teams.single.total, 1000 + 1000);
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
        profile: ThermalProfile(),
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
          profile: ThermalProfile(),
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
      () => invalid({'out_of_bounds': true, 'overflight_gt_one_min': true}),
      throwsA(isA<ScoringValidationError>()),
    );
    // The motor restart has no place in a Thermal score.
    expect(
      () => invalid({'motor_restart': true}),
      throwsA(isA<ScoringValidationError>()),
    );
  });

  group('the worked examples of the Thermal rules', () {
    // Target 480 s, 1 point per second, 0 decimals.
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
        profile: ThermalProfile(),
        options: {...exampleOptions, 'group_score_mode': 'Time'},
        completedRounds: 1,
      );
      // Raw flight points: a 477 (under the target), b 480 - 3 = 477 (3 s
      // over, inside the one-minute over-flight limit, no flag needed), c
      // 470.
      final flights = {
        for (final f in result.flights) f.pilotId: f.flight as ThermalFlightResult,
      };
      expect(flights['a']!.flightPoints, 477);
      expect(flights['b']!.flightPoints, 477);
      expect(flights['c']!.flightPoints, 470);
      expect(flights['b']!.overflightSeconds, 3);
      // The best time score is 477, held by a and b, so they start from 1000
      // and add their landings: 1030 and 1025. c scores 470 / 477 * 1000 =
      // 985.3, rounded to 0 decimals, plus its 50 landing: 1035.
      expect(scoresOf(result), {'a': 1030, 'b': 1025, 'c': 1035});
      final standing = result.standings.single;
      expect(standing.totals.map((t) => t.overallScore), [1030, 1025, 1035]);
      expect(standing.ranking.placeOf('c')!.place, 1);
      expect(standing.ranking.placeOf('a')!.place, 2);
      expect(standing.ranking.placeOf('b')!.place, 3);
    });

    test('Normalized mode (the default) normalizes flight points plus the '
        'landing', () {
      final result = recalculateContest(
        exampleContest(),
        profile: ThermalProfile(),
        options: exampleOptions,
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
      profile: ThermalProfile(),
      options: options,
      completedRounds: 1,
    );

    test('the target time scores in full', () {
      final result = singleFlight({'time_flown': 600});
      final flight = result.flights.single.flight as ThermalFlightResult;
      expect(flight.outcome, FlightOutcome.scored);
      expect(flight.flightPoints, 600);
      expect(flight.overflightSeconds, 0);
    });

    test('flying over the target scores as if the overage flew under it', () {
      final result = singleFlight({'time_flown': 602});
      final flight = result.flights.single.flight as ThermalFlightResult;
      expect(flight.flightPoints, 598);
      expect(flight.overflightSeconds, 2);
    });

    test('exactly one minute past the target needs no flag', () {
      final result = singleFlight({'time_flown': 660});
      final flight = result.flights.single.flight as ThermalFlightResult;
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
      expect(flight.zeroReasons, [ThermalZeroReason.overflightOverOneMinute]);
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
        ThermalZeroReason.overflightOverOneMinute,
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

  group('fractional-second precision', () {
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
      profile: ThermalProfile(),
      options: options,
      completedRounds: 1,
    );

    for (var decimals = 0; decimals <= 3; decimals++) {
      test('decimal places up to $decimals are accepted', () {
        final time = switch (decimals) {
          0 => 540,
          1 => 540.5,
          2 => 540.25,
          _ => 540.125,
        };
        final result = singleFlight(
          {'time_flown': time},
          options: {'fractional_seconds': decimals},
        );
        expect(result.flights.single.flight.outcome, FlightOutcome.scored);
      });
    }

    test('more decimals than the contest allows are rejected', () {
      expect(
        () => singleFlight({'time_flown': 540.25}, options: {'fractional_seconds': 1}),
        throwsA(isA<ScoringValidationError>()),
      );
    });

    test('more than three decimals is rejected even at the field cap', () {
      expect(
        () => singleFlight(
          {'time_flown': 540.1234},
          options: {'fractional_seconds': 3},
        ),
        throwsA(isA<ScoringValidationError>()),
      );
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
          profile: ThermalProfile(),
          options: const {},
          completedRounds: 1,
        );

    test('each status flag alone zeroes the flight and its landing', () {
      for (final (components, reason) in const [
        (
          {'time_flown': 400, 'out_of_bounds': true},
          ThermalZeroReason.outOfBounds,
        ),
        (
          {'time_flown': 700, 'overflight_gt_one_min': true},
          ThermalZeroReason.overflightOverOneMinute,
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

    test('the two status flags together are rejected', () {
      expect(
        () => twoFlights(
          FlightEntry(
            pilotId: 'b',
            components: {'out_of_bounds': true, 'overflight_gt_one_min': true},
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
      profile: ThermalProfile(),
      options: {'group_score_mode': 'Raw'},
      completedRounds: 1,
    );
    final flight = result.flights.single.flight as ThermalFlightResult;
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
    // (`plan/business-requirements/disciplines/thermal.md`).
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
    for (final mode in const ['Normalized', 'Raw', 'Time']) {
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

  test('a cumulative penalty is deducted after the drops', () {
    final result = recalculateContest(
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
                  cumulativePenalty: 200,
                ),
                flight('b', 400, 0),
              ],
            ],
          ),
        ],
      ),
      profile: ThermalProfile(),
      options: const {},
      completedRounds: 1,
    );
    final a = result.standings.single.totals.singleWhere((t) => t.pilotId == 'a');
    // The group maximum is a (1000); the 200 penalty leaves 800, behind b.
    expect(a.penaltyTotal, 200);
    expect(a.overallScore, 800);
    expect(result.standings.single.ranking.placeOf('b')!.place, 1);
  });

  test('a retired pilot is excluded from the normalization and counts '
      'zero', () {
    final result = recalculateContest(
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
                flight('b', 400, 0),
              ],
            ],
          ),
          RoundInput(
            round: 2,
            groups: [
              [flight('b', 450, 0)],
            ],
          ),
        ],
        retiredAtRound: {'a': 2},
      ),
      profile: ThermalProfile(),
      options: const {},
      completedRounds: 2,
    );
    // a's flight keeps its raw score but stays out of the group.
    final a1 = result.flights.singleWhere((f) => f.pilotId == 'a' && f.round == 1);
    expect(a1.flight.rawScore, 500);
    expect(a1.group.groupScore, 0);
    expect(
      result.flights
          .singleWhere((f) => f.pilotId == 'b' && f.round == 1)
          .group
          .groupScore,
      1000,
    );
    // Round 2 is after a's retirement: a zero without a record, so the total
    // is not preliminary.
    final aTotal = result.standings.last.totals.singleWhere((t) => t.pilotId == 'a');
    expect(aTotal.overallScore, 0);
    expect(aTotal.isPreliminary, isFalse);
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
