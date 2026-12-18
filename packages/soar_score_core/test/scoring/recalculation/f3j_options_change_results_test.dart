import 'package:soar_score_core/soar_score_core.dart';
import 'package:test/test.dart';

/// Proves each Recalculating contest option (plan/data-model/contest-options.md)
/// changes the results, so an option that is stored but ignored fails here.
///
/// The F3J defaults are a 600 s working time, Normalized group scoring,
/// 1 point per second, 1 fractional second and truncation to 1 decimal.

FlightEntry flight(String id, num time, {double bonus = 0}) => FlightEntry(
  pilotId: id,
  components: {'time_flown': time},
  landingBonus: bonus,
);

/// Two pilots, two rounds, all under the 600 s working time. Pilot a wins
/// round 1, b wins round 2, so their Normalized totals tie at 1500 while a
/// has the higher raw total.
ContestInput tiedContest() => ContestInput(
  pilotIds: ['a', 'b'],
  rounds: [
    RoundInput(
      round: 1,
      groups: [
        [flight('a', 500), flight('b', 250)],
      ],
    ),
    RoundInput(
      round: 2,
      groups: [
        [flight('a', 200), flight('b', 400)],
      ],
    ),
  ],
);

/// Three pilots of one team and one outsider flying a single group.
ContestInput teamContest() => ContestInput(
  pilotIds: ['a', 'b', 'c', 'x'],
  rounds: [
    RoundInput(
      round: 1,
      groups: [
        [
          flight('a', 500),
          flight('b', 400),
          flight('c', 300),
          flight('x', 450),
        ],
      ],
    ),
  ],
  teams: [
    TeamEntry(teamId: 't', pilotIds: ['a', 'b', 'c']),
    TeamEntry(teamId: 'u', pilotIds: ['x']),
  ],
);

Standing last(
  ContestInput input, {
  Map<String, Object?> options = const {},
  int completedRounds = 2,
  List<int> dropAfterRounds = const [],
  bool tieBreakerEnabled = false,
  int? teamPilotCount,
}) => recalculateContest(
  input,
  profile: F3jProfile(),
  options: options,
  completedRounds: completedRounds,
  dropAfterRounds: dropAfterRounds,
  tieBreakerEnabled: tieBreakerEnabled,
  teamPilotCount: teamPilotCount,
).standings.last;

List<double> scores(Standing s) => [for (final t in s.totals) t.overallScore];

void main() {
  test('group_score_mode changes the standings', () {
    // The official F3J default is Normalized group scoring.
    final normalized = last(tiedContest());
    final raw = last(tiedContest(), options: {'group_score_mode': 'Raw'});
    expect(scores(normalized), [1500, 1500]);
    expect(scores(raw), [700, 650]);
  });

  test(
    'Time and Normalized modes order the group differently with landings',
    () {
      // a flies 400 s and lands worth 100; b flies 500 s and lands worth 0.
      final input = ContestInput(
        pilotIds: ['a', 'b'],
        rounds: [
          RoundInput(
            round: 1,
            groups: [
              [flight('a', 400, bonus: 100), flight('b', 500)],
            ],
          ),
        ],
      );
      final time = last(
        input,
        completedRounds: 1,
        options: {'group_score_mode': 'Time'},
      );
      final normalized = last(
        input,
        completedRounds: 1,
        options: {'group_score_mode': 'Normalized'},
      );
      // Time: b's 500 s normalizes to 1000; a scores 400 / 500 * 1000 = 800
      // then adds the 100 landing: 900. Normalized: the raw scores are both
      // 500, so they tie at 1000.
      expect(scores(time), [900, 1000]);
      expect(time.ranking.placeOf('b')!.place, 1);
      expect(scores(normalized), [1000, 1000]);
      expect(normalized.ranking.placeOf('a')!.isTied, isTrue);
    },
  );

  test('rounding_mode changes the group scores', () {
    // 500 / 550 does not divide: 909.0909... The F3J default truncates to
    // 1 decimal; rounding the same value gives one tenth more.
    final input = ContestInput(
      pilotIds: ['a', 'b'],
      rounds: [
        RoundInput(
          round: 1,
          groups: [
            [flight('a', 550), flight('b', 500)],
          ],
        ),
      ],
    );
    final truncated = last(
      input,
      completedRounds: 1,
      options: {'decimal_places': 1},
    );
    final rounded = last(
      input,
      completedRounds: 1,
      options: {'rounding_mode': 'Round', 'decimal_places': 1},
    );
    expect(scores(truncated), [1000, 909.0]);
    expect(scores(rounded), [1000, 909.1]);
  });

  test('decimal_places changes the group scores', () {
    final input = ContestInput(
      pilotIds: ['a', 'b'],
      rounds: [
        RoundInput(
          round: 1,
          groups: [
            [flight('a', 550), flight('b', 500)],
          ],
        ),
      ],
    );
    expect(
      scores(last(input, completedRounds: 1, options: {'decimal_places': 0})),
      [1000, 909],
    );
    expect(
      scores(last(input, completedRounds: 1, options: {'decimal_places': 2})),
      [1000, 909.09],
    );
  });

  test('working_time changes what times are accepted', () {
    // The working time is a cap, not a scoring target: a time may never
    // reach it.
    final long = ContestInput(
      pilotIds: ['a'],
      rounds: [
        RoundInput(
          round: 1,
          groups: [
            [flight('a', 590)],
          ],
        ),
      ],
    );
    // On the 600 s default working time the 590 s flight scores.
    expect(scores(last(long, completedRounds: 1)), [1000]);
    // A 580 s working time rejects it...
    expect(
      () => last(
        long,
        completedRounds: 1,
        options: {'working_time': 580},
      ),
      throwsA(isA<ScoringValidationError>()),
    );
    // ...and still accepts a 570 s flight.
    final shorter = ContestInput(
      pilotIds: ['a'],
      rounds: [
        RoundInput(
          round: 1,
          groups: [
            [flight('a', 570)],
          ],
        ),
      ],
    );
    expect(
      scores(
        last(
          shorter,
          completedRounds: 1,
          options: {'working_time': 580},
        ),
      ),
      [1000],
    );
  });

  test('points_per_second changes the results in Raw mode', () {
    // Normalized group scoring is scale invariant, so use Raw mode where the
    // points per second are the result.
    final input = ContestInput(
      pilotIds: ['a', 'b'],
      rounds: [
        RoundInput(
          round: 1,
          groups: [
            [flight('a', 500), flight('b', 400)],
          ],
        ),
      ],
    );
    const raw = <String, Object?>{'group_score_mode': 'Raw'};
    expect(
      scores(
        last(
          input,
          completedRounds: 1,
          options: {...raw, 'points_per_second': 1},
        ),
      ),
      [500, 400],
    );
    expect(
      scores(
        last(
          input,
          completedRounds: 1,
          options: {...raw, 'points_per_second': 2},
        ),
      ),
      [1000, 800],
    );
  });

  test('fractional_seconds changes what time precision is accepted', () {
    Recalculation single(num time, int decimals) => recalculateContest(
      ContestInput(
        pilotIds: ['a'],
        rounds: [
          RoundInput(
            round: 1,
            groups: [
              [flight('a', time)],
            ],
          ),
        ],
      ),
      profile: F3jProfile(),
      options: {
        'group_score_mode': 'Raw',
        'decimal_places': 1,
        'fractional_seconds': decimals,
      },
      completedRounds: 1,
    );
    // Half a second is rejected when the contest allows no fractional
    // second and accepted when it allows a decimal.
    expect(() => single(500.5, 0), throwsA(isA<ScoringValidationError>()));
    final result = single(500.5, 1);
    expect(result.standings.single.totals.single.overallScore, 500.5);
  });

  test('drop_after_rounds changes the standings', () {
    final without = last(tiedContest());
    final dropped = last(tiedContest(), dropAfterRounds: [2]);
    expect(scores(without), [1500, 1500]);
    expect(scores(dropped), [1000, 1000]);
    expect(dropped.totals.first.droppedRounds, isNotEmpty);
  });

  test('tiebreaker_enabled breaks a tie on raw points', () {
    final off = last(tiedContest());
    final on = last(tiedContest(), tieBreakerEnabled: true);
    expect(off.ranking.placeOf('a')!.place, 1);
    expect(off.ranking.placeOf('b')!.place, 1);
    expect(off.ranking.placeOf('a')!.isTied, isTrue);
    expect(on.ranking.placeOf('a')!.place, 1);
    expect(on.ranking.placeOf('b')!.place, 2);
    expect(on.ranking.placeOf('b')!.isTied, isFalse);
  });

  test('team_pilot_count changes the team totals', () {
    final one = last(teamContest(), completedRounds: 1, teamPilotCount: 1);
    final two = last(teamContest(), completedRounds: 1, teamPilotCount: 2);
    double totalOf(Standing s, String team) =>
        s.teams.firstWhere((t) => t.teamId == team).total;
    expect(totalOf(one, 't'), 1000);
    expect(totalOf(two, 't'), 1000 + 800);
    expect(totalOf(one, 't'), isNot(totalOf(two, 't')));
  });

  test('without team_pilot_count no team standings are produced', () {
    expect(last(teamContest(), completedRounds: 1).teams, isEmpty);
  });
}