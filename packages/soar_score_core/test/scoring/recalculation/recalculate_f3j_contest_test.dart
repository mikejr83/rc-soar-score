import 'package:soar_score_core/soar_score_core.dart';
import 'package:test/test.dart';

F3jFlightEntry flight(String id, num time, double bonus) => F3jFlightEntry(
  pilotId: id,
  components: {'time_flown': time},
  landingBonus: bonus,
);

F3jContestInput contest({num aRound2 = 300}) => F3jContestInput(
  pilotIds: ['a', 'b'],
  rounds: [
    F3jRoundInput(
      round: 1,
      groups: [
        [flight('a', 500, 50), flight('b', 400, 100)],
      ],
    ),
    F3jRoundInput(
      round: 2,
      groups: [
        [flight('a', aRound2, 0), flight('b', 450, 50)],
      ],
    ),
  ],
);

/// Runs a contest with the official F3J defaults: a 600 s working time,
/// Normalized group scoring, 1 decimal, truncated.
F3jRecalculation run(
  F3jContestInput input, {
  Map<String, Object?> options = const {},
  RecalculationScope? scope,
}) => recalculateF3jContest(
  input,
  options: options,
  completedRounds: 2,
  scope: scope,
);

void main() {
  test('runs the whole pipeline on a two round contest', () {
    final result = run(contest());

    // Round 1: raw scores 500 + 50 = 550 and 400 + 100 = 500, so the best
    // (550) normalizes to 1000 and b to 500 / 550 * 1000, truncated to 1
    // decimal. Round 2: raw scores 300 and 450 + 50 = 500, so the best (500)
    // normalizes to 1000 and a to 300 / 500 * 1000.
    final groupScores = {
      for (final f in result.flights) (f.round, f.pilotId): f.group.groupScore,
    };
    expect(groupScores[(1, 'a')], 1000.0);
    expect(groupScores[(1, 'b')], 909.0);
    expect(groupScores[(2, 'a')], 600.0);
    expect(groupScores[(2, 'b')], 1000.0);

    expect(result.calculationVersion, f3jCalculationVersion);
    expect(result.standings.map((s) => s.asOfRound), [1, 2]);
    final first = result.standings[0].ranking;
    expect(first.placeOf('a')!.place, 1);
    final last = result.standings[1];
    expect(last.totals.map((t) => t.overallScore), [1600, 1909.0]);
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
    // Round 2 now: raw scores 500 and 500, so both normalize to 1000.
    expect(after.standings.single.totals.map((t) => t.overallScore), [
      2000,
      1909.0,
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
    // Raw mode scores the raw flight: the flight points plus the landing.
    expect(scores[(1, 'a')], 550);
    expect(scores[(1, 'b')], 500);
    expect(raw.standings.last.totals.map((t) => t.overallScore), [850, 1000]);
  });

  test('a pilot who has not flown a round is preliminary', () {
    final input = F3jContestInput(
      pilotIds: ['a', 'b'],
      rounds: [
        F3jRoundInput(
          round: 1,
          groups: [
            [flight('a', 500, 0)],
          ],
        ),
      ],
    );
    final totals = recalculateF3jContest(
      input,
      options: const {},
      completedRounds: 1,
    ).standings.single.totals;
    expect(totals.firstWhere((t) => t.pilotId == 'a').isPreliminary, isFalse);
    expect(totals.firstWhere((t) => t.pilotId == 'b').isPreliminary, isTrue);
    expect(totals.firstWhere((t) => t.pilotId == 'b').overallScore, 0);
  });

  test('drops and teams run through the pipeline', () {
    final result = recalculateF3jContest(
      F3jContestInput(
        pilotIds: ['a', 'b'],
        rounds: contest().rounds,
        teams: [
          TeamEntry(teamId: 't', pilotIds: ['a', 'b']),
        ],
      ),
      options: const {},
      completedRounds: 2,
      dropAfterRounds: [2],
      teamPilotCount: 2,
    );
    final standing = result.standings.last;
    // a keeps 1000 and drops 600; b keeps 1000 and drops 909.0.
    expect(standing.totals.first.droppedRounds, [2]);
    expect(standing.totals.first.overallScore, 1000);
    expect(standing.totals.last.droppedRounds, [1]);
    expect(standing.totals.last.overallScore, 1000);
    expect(standing.teams.single.total, 1000 + 1000);
  });

  test('an unknown pilot in a group is rejected', () {
    expect(
      () => recalculateF3jContest(
        F3jContestInput(
          pilotIds: ['a'],
          rounds: [
            F3jRoundInput(
              round: 1,
              groups: [
                [flight('a', 500, 0), flight('x', 400, 0)],
              ],
            ),
          ],
        ),
        options: const {},
        completedRounds: 1,
      ),
      throwsArgumentError,
    );
  });

  test('invalid components fail the whole recalculation', () {
    F3jRecalculation invalid(Map<String, Object?> components) =>
        recalculateF3jContest(
          F3jContestInput(
            pilotIds: ['a'],
            rounds: [
              F3jRoundInput(
                round: 1,
                groups: [
                  [F3jFlightEntry(pilotId: 'a', components: components)],
                ],
              ),
            ],
          ),
          options: const {},
          completedRounds: 1,
        );
    // A negative time is out of range.
    expect(
      () => invalid({'time_flown': -5}),
      throwsA(isA<ScoringValidationError>()),
    );
    // A time that reaches the working time is out of range.
    expect(
      () => invalid({'time_flown': 600}),
      throwsA(isA<ScoringValidationError>()),
    );
    // More decimal places than the one the defaults allow is rejected.
    expect(
      () => invalid({'time_flown': 599.12}),
      throwsA(isA<ScoringValidationError>()),
    );
  });

  test('a late landing keeps the flight points, drops the landing bonus '
      'and takes the fixed penalty', () {
    F3jRecalculation singleFlight(Map<String, Object?> components) =>
        recalculateF3jContest(
          F3jContestInput(
            pilotIds: ['a'],
            rounds: [
              F3jRoundInput(
                round: 1,
                groups: [
                  [
                    F3jFlightEntry(
                      pilotId: 'a',
                      components: components,
                      landingBonus: 50,
                    ),
                  ],
                ],
              ),
            ],
          ),
          options: {'group_score_mode': 'Raw'},
          completedRounds: 1,
        );
    final flight = singleFlight({'time_flown': 595, 'late_landing': true})
        .flights
        .single
        .flight;
    expect(flight.outcome, FlightOutcome.scored);
    expect(flight.lateLanding, isTrue);
    expect(flight.flightPoints, 595);
    expect(flight.landingBonus, 0);
    expect(flight.latePenalty, 30);
    expect(flight.rawScore, 565);
    // Without the flag the same flight keeps the bonus.
    expect(
      singleFlight({'time_flown': 595}).flights.single.flight.rawScore,
      645,
    );
    // The recalculation view reports the whole points deducted: the fixed
    // late landing penalty alone, and it plus any entered flight penalty.
    expect(
      singleFlight({'time_flown': 595, 'late_landing': true})
          .flights
          .single
          .flightPenalty,
      30,
    );
    expect(
      singleFlight({
        'time_flown': 595,
        'late_landing': true,
        'flight_penalty': 20,
      }).flights.single.flightPenalty,
      50,
    );
  });

  group('forced zeros', () {
    F3jRecalculation twoFlights(F3jFlightEntry zeroed) => recalculateF3jContest(
      F3jContestInput(
        pilotIds: ['a', 'b'],
        rounds: [
          F3jRoundInput(
            round: 1,
            groups: [
              [flight('a', 500, 0), zeroed],
            ],
          ),
        ],
      ),
      options: const {},
      completedRounds: 1,
    );

    test('out of bounds zeroes the flight and its landing', () {
      final result = twoFlights(
        F3jFlightEntry(
          pilotId: 'b',
          components: {'time_flown': 400, 'out_of_bounds': true},
          landingBonus: 30,
        ),
      );
      final flight = result.flights.singleWhere((f) => f.pilotId == 'b');
      expect(flight.flight.outcome, FlightOutcome.zero);
      expect(flight.flight.zeroReasons, [F3jZeroReason.outOfBounds]);
      expect(flight.flight.landingBonus, 0);
      expect(flight.flight.rawScore, 0);
      // The zeroed flight scores nothing in the group and keeps no
      // landing.
      expect(flight.group.groupScore, 0);
      expect(
        result.flights.singleWhere((f) => f.pilotId == 'a').group.groupScore,
        1000,
      );
    });

    test('out of bounds takes precedence over the late landing flag', () {
      final result = twoFlights(
        F3jFlightEntry(
          pilotId: 'b',
          components: {
            'time_flown': 595,
            'late_landing': true,
            'out_of_bounds': true,
          },
        ),
      );
      final flight = result.flights.singleWhere((f) => f.pilotId == 'b');
      // The forced zero reads the time and the late landing flag, so they
      // are ignored.
      expect(flight.flight.outcome, FlightOutcome.zero);
      expect(flight.flight.zeroReasons, [F3jZeroReason.outOfBounds]);
      expect(flight.flight.lateLanding, isFalse);
      expect(flight.flight.rawScore, 0);
    });

    test('a blank score is an ordinary zero with no reason', () {
      final result = twoFlights(
        F3jFlightEntry(pilotId: 'b', components: const {}),
      );
      final flight = result.flights.singleWhere((f) => f.pilotId == 'b');
      expect(flight.flight.outcome, FlightOutcome.zero);
      expect(flight.flight.zeroReasons, isEmpty);
      expect(flight.flight.rawScore, 0);
    });
  });

  test('a forced zero round is dropped like any other round', () {
    final result = recalculateF3jContest(
      F3jContestInput(
        pilotIds: ['a'],
        rounds: [
          F3jRoundInput(
            round: 1,
            groups: [
              [flight('a', 500, 0)],
            ],
          ),
          F3jRoundInput(
            round: 2,
            groups: [
              [
                F3jFlightEntry(
                  pilotId: 'a',
                  components: {'out_of_bounds': true},
                ),
              ],
            ],
          ),
          F3jRoundInput(
            round: 3,
            groups: [
              [flight('a', 450, 0)],
            ],
          ),
        ],
      ),
      options: const {},
      completedRounds: 3,
      dropAfterRounds: [2],
    );
    final total = result.standings.last.totals.single;
    // The zero of round 2 is droppable, so the drop takes it and keeps the
    // two 1000 rounds.
    expect(total.droppedRounds, [2]);
    expect(total.overallScore, 2000);
  });

  test('a flight penalty larger than the score floors the raw score at '
      'zero', () {
    final result = recalculateF3jContest(
      F3jContestInput(
        pilotIds: ['a'],
        rounds: [
          F3jRoundInput(
            round: 1,
            groups: [
              [
                F3jFlightEntry(
                  pilotId: 'a',
                  components: {'time_flown': 100, 'flight_penalty': 150},
                  landingBonus: 10,
                ),
              ],
            ],
          ),
        ],
      ),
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

  test('a group with every raw score zero scores zero, with no division', () {
    final result = run(
      F3jContestInput(
        pilotIds: ['a', 'b'],
        rounds: [
          F3jRoundInput(
            round: 1,
            groups: [
              [
                F3jFlightEntry(
                  pilotId: 'a',
                  components: {'time_flown': 100, 'flight_penalty': 150},
                  landingBonus: 10,
                ),
                F3jFlightEntry(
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
    // Both flights floor at a zero raw score, so the normalized part has no
    // best to divide by and the group scores zero.
    for (final f in result.flights) {
      expect(f.flight.rawScore, 0);
      expect(f.group.groupScore, 0);
    }
  });

  test('a retired pilot is left out of the normalization', () {
    final result = run(
      F3jContestInput(
        pilotIds: ['a', 'b'],
        rounds: [
          F3jRoundInput(
            round: 1,
            groups: [
              [
                F3jFlightEntry(
                  pilotId: 'a',
                  components: {'time_flown': 500},
                  retired: true,
                ),
                flight('b', 450, 0),
              ],
            ],
          ),
        ],
      ),
    );
    // a is retired and scores zero for the round; b is the only eligible
    // flight and normalizes to 1000.
    final a = result.flights.singleWhere((f) => f.pilotId == 'a');
    expect(a.flight.rawScore, 500);
    expect(a.group.groupScore, 0);
    expect(
      result.flights.singleWhere((f) => f.pilotId == 'b').group.groupScore,
      1000,
    );
  });
}
