import 'package:soar_score_core/soar_score_core.dart';
import 'package:test/test.dart';

import '../res/support.dart';

/// F3L and F5L through the shared recalculation: the worked examples of
/// `plan/business-requirements/disciplines/f3l.md` and `f5l.md`, groups of
/// zeros, and the dropped round.

FlightEntry entry(
  String id,
  Map<String, Object?> components, {
  double bonus = 0,
}) => FlightEntry(pilotId: id, components: components, landingBonus: bonus);

/// Runs [rounds], each one group, with the profile's default options.
Recalculation run(
  ResProfile profile,
  List<List<FlightEntry>> rounds, {
  Map<String, Object?> options = const {},
  List<int> dropAfterRounds = const [],
}) => recalculateContest(
  ContestInput(
    pilotIds: {
      for (final round in rounds)
        for (final flight in round) flight.pilotId,
    }.toList(),
    rounds: [
      for (final (index, flights) in rounds.indexed)
        RoundInput(round: index + 1, groups: [flights]),
    ],
  ),
  profile: profile,
  options: options,
  completedRounds: rounds.length,
  dropAfterRounds: dropAfterRounds,
);

Map<String, double> rawScores(Recalculation result) => {
  for (final f in result.flights) f.pilotId: f.flight.rawScore,
};

Map<String, double> groupScores(Recalculation result) => {
  for (final f in result.flights) f.pilotId: f.group.groupScore,
};

void main() {
  test('the F3L worked examples', () {
    final result = run(f3l, [
      [
        entry('A', {'time_flown': 355}, bonus: landing('1m')),
        entry('B', {'time_flown': 364}, bonus: landing('0.2m')),
        entry('C', {'time_flown': 360}, bonus: landing('4m')),
        entry('D', {'time_flown': 300, 'late_landing': true}),
        entry('E', {'time_flown': 450}, bonus: landing('3m')),
        entry('F', {'out_of_bounds': true}),
      ],
    ]);

    expect(result.calculationVersion, 'f3l-1');
    expect(rawScores(result), {
      'A': 806,
      'B': 812,
      'C': 805,
      'D': 600,
      'E': 630,
      'F': 0,
    });
    expect(groupScores(result), {
      'A': 993,
      'B': 1000,
      'C': 991,
      'D': 739,
      'E': 776,
      'F': 0,
    });
  });

  test('the F5L worked examples', () {
    final result = run(f5l, [
      [
        entry('A', {'time_flown': 390}, bonus: landing('0.4m')),
        entry('B', {'time_flown': 397}, bonus: landing('2m')),
        entry('C', {'time_flown': 372}, bonus: landing('0.2m')),
        entry('D', {'time_flown': 385, 'limiter_invalid': true}),
      ],
    ]);

    expect(result.calculationVersion, 'f5l-1');
    expect(rawScores(result), {'A': 879, 'B': 857, 'C': 844, 'D': 0});
    expect(groupScores(result), {'A': 1000, 'B': 975, 'C': 960, 'D': 0});
  });

  for (final profile in resProfiles) {
    final name = profile.discipline.name.toUpperCase();

    test('$name: a group of zeros scores zero in every mode', () {
      for (final mode in GroupScoreMode.values) {
        final result = run(
          profile,
          [
            [
              entry('a', {'out_of_bounds': true}),
              entry('b', {'overflight_gt_30s': true}),
              entry('c', const {}),
              entry('d', {'time_flown': 10, 'flight_penalty': 20}),
            ],
          ],
          options: {'group_score_mode': mode.json},
        );

        expect(groupScores(result), {
          'a': 0,
          'b': 0,
          'c': 0,
          'd': 0,
        }, reason: mode.json);
      }
    });

    test('$name: a time at the working time fails the recalculation', () {
      expect(
        () => run(profile, [
          [
            entry('a', {'time_flown': 540}),
          ],
        ]),
        throwsA(isA<ScoringValidationError>()),
      );
    });

    // F3L drops after round 5 and F5L after round 6.
    final shipped = SystemDisciplineProfiles.all.singleWhere(
      (p) => p.profile.type == profile.discipline,
    );
    final drops = [
      for (final round
          in shipped.profile.defaultOptions!['drop_after_rounds']! as List)
        round as int,
    ];
    final dropRound = profile == f3l ? 5 : 6;
    final target = profile.defaultOptions['target_time']! as int;

    /// Pilot `a` always flies the target. Pilot `b` scores [first], then
    /// 700, 800, 900 and 1000 for every later round.
    Recalculation season(int rounds, Map<String, Object?> first) =>
        run(profile, [
          for (var round = 1; round <= rounds; round++)
            [
              entry('a', {'time_flown': target}),
              entry(
                'b',
                round == 1
                    ? first
                    : {
                        'time_flown': switch (round) {
                          2 => target * 7 ~/ 10,
                          3 => target * 8 ~/ 10,
                          4 => target * 9 ~/ 10,
                          _ => target,
                        },
                      },
              ),
            ],
        ], dropAfterRounds: drops);

    ContestTotal totalOfB(Recalculation result) =>
        result.standings.last.totals.singleWhere((t) => t.pilotId == 'b');

    test('$name: the lowest score drops after round $dropRound', () {
      expect(drops, [dropRound]);
      final half = {'time_flown': target ~/ 2};

      final before = totalOfB(season(dropRound - 1, half));
      expect(before.droppedRounds, isEmpty);
      // 500 + 700 + 800 + 900, and one more 1000 for F5L.
      expect(before.overallScore, profile == f3l ? 2900 : 3900);

      final after = totalOfB(season(dropRound, half));
      expect(after.droppedRounds, [1]);
      // Another 1000, less the 500.
      expect(after.overallScore, profile == f3l ? 3400 : 4400);
    });

    test('$name: every zero condition can be dropped', () {
      for (final condition in profile.zeroConditions) {
        final total = totalOfB(season(dropRound, {condition.code: true}));

        expect(total.droppedRounds, [1], reason: condition.code);
        expect(total.overallScore, profile == f3l ? 3400 : 4400);
      }
    });
  }
}
