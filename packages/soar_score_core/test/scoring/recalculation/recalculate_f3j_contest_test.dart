import 'package:soar_score_core/soar_score_core.dart';
import 'package:test/test.dart';

/// The shared duration pipeline driven with the F3J profile, the same
/// boundaries F5J, ALES and Thermal are covered at.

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

/// Runs a contest with the official F3J defaults: a 600 s working time,
/// Normalized group scoring, truncated to 1 decimal.
Recalculation run(
  ContestInput input, {
  Map<String, Object?> options = const {},
  RecalculationScope? scope,
}) => recalculateContest(
  input,
  profile: F3jProfile(),
  options: options,
  completedRounds: 2,
  scope: scope,
);

void main() {
  test('resolves from the stored discipline and rules version', () {
    final profile = ScoringProfileRegistry.standard().resolve(
      DisciplineType.f3j,
      1,
    ) as F3jProfile;

    expect(profile.discipline, DisciplineType.f3j);
    expect(profile.rulesVersion, 1);
    expect(profile.calculationVersion, f3jCalculationVersion);
    // The engine stamps the results it computes with that version.
    final result = recalculateContest(
      contest(),
      profile: profile,
      options: const {},
      completedRounds: 2,
    );
    expect(result.calculationVersion, 'f3j-1');
  });

  test('runs the whole pipeline on a two round contest', () {
    final result = run(contest());

    // Round 1: raw a 550, b 500 -> 1000 and 909.0. Round 2: raw a 300, b
    // 500 -> 600 and 1000 (Normalized mode, truncated to 1 decimal).
    final groupScores = {
      for (final f in result.flights) (f.round, f.pilotId): f.group.groupScore,
    };
    expect(groupScores[(1, 'a')], 1000);
    expect(groupScores[(1, 'b')], 909.0);
    expect(groupScores[(2, 'a')], 600);
    expect(groupScores[(2, 'b')], 1000);

    expect(result.calculationVersion, 'f3j-1');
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
    // Round 2 now: raw a 500, b 500 -> both 1000.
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
      profile: F3jProfile(),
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
      profile: F3jProfile(),
      options: const {},
      completedRounds: 2,
      dropAfterRounds: [2],
      teamPilotCount: 2,
    );
    final standing = result.standings.last;
    // a drops the 600, b drops the 909.0; both keep 1000.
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
        profile: F3jProfile(),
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
          profile: F3jProfile(),
          options: const {},
          completedRounds: 1,
        );
    // A negative time is out of range.
    expect(
      () => invalid({'time_flown': -5}),
      throwsA(isA<ScoringValidationError>()),
    );
    // A time at the working time is out of range.
    expect(
      () => invalid({'time_flown': 600}),
      throwsA(isA<ScoringValidationError>()),
    );
    // The motor restart has no place in an F3J score.
    expect(
      () => invalid({'motor_restart': true}),
      throwsA(isA<ScoringValidationError>()),
    );
    // A negative cumulative penalty is out of range.
    expect(
      () => invalid({'cumulative_penalty': -1}),
      throwsA(isA<ScoringValidationError>()),
    );
  });

  group('the F3J flight rules through the pipeline', () {
    Recalculation singleFlight(
      Map<String, Object?> components, {
      double landingBonus = 0,
      Map<String, Object?> options = const {},
    }) => recalculateContest(
      ContestInput(
        pilotIds: ['a'],
        rounds: [
          RoundInput(
            round: 1,
            groups: [
              [
                FlightEntry(
                  pilotId: 'a',
                  components: components,
                  landingBonus: landingBonus,
                ),
              ],
            ],
          ),
        ],
      ),
      profile: F3jProfile(),
      options: options,
      completedRounds: 1,
    );

    test('a late landing keeps the flight points, loses the bonus and '
        'takes the 30 point penalty', () {
      final result = singleFlight({
        'time_flown': 500,
        'late_landing': true,
      }, landingBonus: 50);
      final flight = result.flights.single.flight as F3jFlightResult;
      expect(flight.outcome, FlightOutcome.scored);
      expect(flight.lateLanding, isTrue);
      expect(flight.flightPoints, 500);
      expect(flight.landingBonus, 0);
      expect(flight.latePenalty, 30);
      expect(flight.rawScore, 470);
      // Alone in the group, the penalty is visible in the group score:
      // 470 of 470 is 1000, but the raw score the round carries is 470.
      expect(result.flights.single.group.groupScore, 1000);
      expect(result.standings.single.totals.single.overallScore, 1000);
    });

    test('the late penalty floors the raw score at zero', () {
      final result = singleFlight({
        'time_flown': 10,
        'late_landing': true,
      }, landingBonus: 5);
      final flight = result.flights.single.flight as F3jFlightResult;
      // 10 flight points less the 30 point penalty is -20, which the rules
      // floor at zero; a lone zero-raw group scores zero with no division.
      expect(flight.outcome, FlightOutcome.scored);
      expect(flight.rawScore, 0);
      expect(result.flights.single.group.groupScore, 0);
    });

    test('out of bounds is a forced zero with the reason kept', () {
      final result = singleFlight({
        'time_flown': 500,
        'out_of_bounds': true,
      }, landingBonus: 50);
      final flight = result.flights.single.flight as F3jFlightResult;
      expect(flight.outcome, FlightOutcome.zero);
      expect(flight.zeroReasons, [F3jZeroReason.outOfBounds]);
      expect(flight.landingBonus, 0);
      expect(flight.rawScore, 0);
      expect(result.flights.single.group.groupScore, 0);
    });

    test('a blank score is an ordinary zero with no reason', () {
      final result = singleFlight(const {});
      final flight = result.flights.single.flight as F3jFlightResult;
      expect(flight.outcome, FlightOutcome.zero);
      expect(flight.zeroReasons, isEmpty);
      expect(flight.rawScore, 0);
    });

    test('a flight penalty is deducted from the flight', () {
      final result = singleFlight(
        {'time_flown': 500, 'flight_penalty': 100},
        options: {'group_score_mode': 'Raw'},
      );
      final flight = result.flights.single.flight as F3jFlightResult;
      expect(flight.flightPenalty, 100);
      expect(flight.rawScore, 400);
      expect(result.flights.single.group.groupScore, 400);
    });

    test('a cumulative penalty is deducted after the group score', () {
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
        profile: F3jProfile(),
        options: const {},
        completedRounds: 1,
      );
      final a = result.standings.single.totals.singleWhere(
        (t) => t.pilotId == 'a',
      );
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
        profile: F3jProfile(),
        options: const {},
        completedRounds: 2,
      );
      // a's flight keeps its raw score but stays out of the group.
      final a1 = result.flights.singleWhere(
        (f) => f.pilotId == 'a' && f.round == 1,
      );
      expect(a1.flight.rawScore, 500);
      expect(a1.group.groupScore, 0);
      expect(
        result.flights
            .singleWhere((f) => f.pilotId == 'b' && f.round == 1)
            .group
            .groupScore,
        1000,
      );
      final aTotal = result.standings.last.totals.singleWhere(
        (t) => t.pilotId == 'a',
      );
      expect(aTotal.overallScore, 0);
      expect(aTotal.isPreliminary, isFalse);
    });
  });

  group('the profile contract', () {
    test('toPilotRound carries the late penalty as a deduction', () {
      final profile = F3jProfile();
      final result = profile.calculate({
        'time_flown': 500,
        'late_landing': true,
      }, landingBonus: 50);
      final round = profile.toPilotRound(result, 'a');

      expect(round.flightPoints, 500);
      expect(round.landingBonus, 0);
      expect(round.deductions, 30);
      expect(round.rawScore, 470);
    });

    test('the group score options are the contest options', () {
      final options = F3jProfile().groupScoreOptions(const {});
      expect(options.mode, GroupScoreMode.normalized);
      expect(options.roundingMode, RoundingMode.truncate);
      expect(options.decimalPlaces, 1);
    });

    test('the entry form hints forbid a motor restart and carry the '
        'time precision', () {
      final hints = F3jProfile().entryFormHints(const {});
      // The F3J form does not name its times.
      expect(hints.targetTimeSeconds, isNull);
      expect(hints.workingTimeSeconds, isNull);
      expect(hints.motorRestartAllowed, isFalse);
      expect(hints.timeDecimals, 1);

      final custom = F3jProfile().entryFormHints(const {
        'fractional_seconds': 2,
      });
      expect(custom.timeDecimals, 2);
    });
  });
}
