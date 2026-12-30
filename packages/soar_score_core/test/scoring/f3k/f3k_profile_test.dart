import 'package:soar_score_core/soar_score_core.dart';
import 'package:test/test.dart';

// The worked examples and rules of
// plan/business-requirements/disciplines/f3k.md.
void main() {
  final profile = F3kProfile();

  TaskDefinition task(String code) => profile.taskForCode(code)!;

  Map<String, Object?> attempts(List<num> times) => {
    for (var i = 0; i < times.length; i++) 'attempt_${i + 1}_time': times[i],
  };

  F3kFlightResult fly(
    String code,
    List<num> times, {
    Map<String, Object?>? overrides,
  }) => profile.calculateFlight(
    attempts(times),
    task: task(code),
    overrides: overrides,
  );

  double raw(String code, List<num> times) => fly(code, times).rawScore;

  List<double> counted(String code, List<num> times) => [
    for (final a in fly(code, times).attempts) a.countedTime,
  ];

  List<double> groupScores(String code, List<List<num>> pilots) => [
    for (final entry in profile.scoreGroup(
      [
        for (var i = 0; i < pilots.length; i++)
          profile.toPilotRound(fly(code, pilots[i]), '$i'),
      ],
      profile.groupScoreOptions(profile.resolveOptions()),
      task: task(code),
    ))
      entry.groupScore,
  ];

  Matcher refuses(String code, [String? field]) => throwsA(
    isA<ScoringValidationError>().having(
      (e) => [
        for (final i in e.issues) (i.code, field == null ? null : i.fieldId),
      ],
      'issues',
      contains((code, field)),
    ),
  );

  group('worked examples', () {
    test('Task G, one group', () {
      const a = [121.4, 120.6, 119.2, 118.0, 117.5];
      const b = [120.0, 98.3, 95.1, 88.8];
      expect(counted('G', a), [120, 120, 119.2, 118.0, 117.5]);
      expect(raw('G', a), 594.7);
      expect(raw('G', b), 402.2);
      expect(raw('G', const []), 0);
      expect(groupScores('G', [a, b, const []]), [1000.0, 676.3, 0.0]);
    });

    test('Task H sorts before applying the maximums', () {
      expect(raw('H', [63, 239, 182, 90]), 569.0);
      // The attempts keep their entry order.
      expect(counted('H', [63, 239, 182, 90]), [60, 239, 180, 90]);
    });

    test('Task H with one attempt starts at 240', () {
      expect(raw('H', [65.4]), 65.4);
    });

    test('Task H is limited to the working time less 4 seconds', () {
      expect(counted('H', [240.2, 180.1, 120.1, 59.4]), [240, 180, 120, 59.4]);
      expect(raw('H', [240.2, 180.1, 120.1, 59.4]), 596.0);
    });

    test('Task B', () {
      expect(raw('B10', [55, 85]), 140);
      expect(raw('B10', [200, 0]), 200);
    });

    test('Task K', () {
      expect(raw('K', [61.0, 88.5, 0, 140.0, 185.0]), 468.5);
    });

    test('Task C3, the example in the rules', () {
      const pilots = [
        [45, 50, 35],
        [50, 50, 60],
        [30, 80, 40],
      ];
      expect([for (final p in pilots) raw('C3', p)], [130, 160, 150]);
      expect(groupScores('C3', pilots), [812.5, 1000.0, 937.5]);
    });

    test('Task E', () {
      expect(raw('E10', [45, 50, 47]), 142);
      expect(raw('E10', [200, 180, 150.3]), 530.3);
    });
  });

  test('every task code reaches exactly its documented highest score', () {
    const highest = <String, (List<num>, double)>{
      'A10': ([300], 300),
      'A7': ([300], 300),
      'B10': ([240, 240], 480),
      'B7': ([180, 180], 360),
      'C3': ([213, 213, 213], 540),
      'C4': ([213, 213, 213, 213], 720),
      'C5': ([213, 213, 213, 213, 213], 900),
      'D': ([300, 300], 598),
      'E10': ([600], 599),
      'E15': ([900], 899),
      'F': ([180, 180, 180], 540),
      'G': ([120, 120, 120, 120, 120], 595),
      'H': ([240, 180, 120, 60], 596),
      'I': ([200, 200, 200], 597),
      'J': ([180, 180, 180], 540),
      'K': ([60, 90, 120, 150, 180], 595),
      'L10': ([600], 599),
      'L7': ([420], 419),
      'M': ([180, 300, 420], 897),
      'N': ([600], 599),
    };
    expect(highest.keys, [for (final t in profile.tasks) t.code]);
    for (final MapEntry(key: code, value: (times, score)) in highest.entries) {
      expect(raw(code, times), score, reason: code);
    }
  });

  group('zeros and missing attempts', () {
    test('a zero keeps its place in Tasks C, K and M', () {
      expect(counted('C3', [200, 0, 190]), [180, 0, 180]);
      expect(counted('K', [70, 0, 130]), [60, 0, 120]);
      expect(counted('M', [190, 0, 430]), [180, 0, 420]);
    });

    test('a zero takes no second off the limit', () {
      expect(raw('D', [300, 0]), 300);
      expect(raw('H', [240, 180, 120, 0]), 540);
    });

    test('fewer attempts than allowed', () {
      expect(raw('G', [100.5]), 100.5);
      expect(raw('K', [60, 90]), 150);
    });

    test('no attempts or only zeros is a zero', () {
      expect(fly('G', const []).outcome, FlightOutcome.zero);
      expect(fly('G', const [0, 0]).outcome, FlightOutcome.zero);
      expect(fly('G', const [0, 1]).outcome, FlightOutcome.scored);
    });

    test('a group of zeros scores zero', () {
      expect(
        groupScores('K', [
          [0],
          const [],
        ]),
        [0, 0],
      );
    });

    test('an empty attempt cannot come before a filled one', () {
      expect(
        () => profile.calculateFlight({'attempt_2_time': 10}, task: task('G')),
        refuses('required', 'attempt_1_time'),
      );
    });
  });

  test('sums are exact to a tenth of a second', () {
    expect(raw('G', [0.1, 0.2, 0.4, 100.1, 100.2]), 201);
    expect(raw('D', [0.1, 0.2]), 0.3);
  });

  group('refused entries', () {
    test('too many decimals, without rounding', () {
      expect(() => fly('G', [10.25]), refuses('too_precise', 'attempt_1_time'));
      expect(
        () => fly('G', [10.5], overrides: {'fractional_seconds': 0}),
        refuses('too_precise', 'attempt_1_time'),
      );
      expect(fly('G', [10], overrides: {'fractional_seconds': 0}).rawScore, 10);
    });

    test('more than one decimal cannot be configured', () {
      expect(
        () => fly('G', [10], overrides: {'fractional_seconds': 2}),
        refuses('invalid_option', 'fractional_seconds'),
      );
    });

    test('an attempt beyond the number of the task', () {
      expect(
        () => fly('A10', [10, 10]),
        refuses('not_allowed', 'attempt_2_time'),
      );
    });

    test('a time longer than the working time, or 3:33 in Task C', () {
      expect(
        () => fly('A7', [420.1]),
        refuses('out_of_range', 'attempt_1_time'),
      );
      expect(
        () => fly('C3', [213.1]),
        refuses('out_of_range', 'attempt_1_time'),
      );
    });

    test('times that add up to more than the working time', () {
      expect(
        () => fly('D', [300, 300.1]),
        refuses('out_of_range', 'attempt_2_time'),
      );
    });

    test('a zero in poker', () {
      expect(
        () => fly('E10', [45, 0]),
        refuses('not_allowed', 'attempt_2_time'),
      );
    });

    test('a flight penalty, a negative time and a submitted raw score', () {
      for (final (key, value, code) in [
        ('flight_penalty', 10, 'unknown_field'),
        ('attempt_1_time', -1, 'out_of_range'),
        ('raw_score', 1, 'derived_field'),
      ]) {
        expect(
          () => profile.calculateFlight({key: value}, task: task('G')),
          refuses(code, key),
        );
      }
    });

    test('a flight without a task', () {
      expect(() => profile.calculateFlight(const {}), throwsArgumentError);
    });
  });

  group('contest', () {
    Recalculation recalculate(List<(double, double)> rounds) =>
        recalculateContest(
          ContestInput(
            pilotIds: const ['a', 'b'],
            rounds: [
              for (var i = 0; i < rounds.length; i++)
                RoundInput(
                  round: i + 1,
                  task: task('L10'),
                  groups: [
                    [
                      FlightEntry(
                        pilotId: 'a',
                        components: attempts([rounds[i].$1]),
                      ),
                      FlightEntry(
                        pilotId: 'b',
                        components: attempts([rounds[i].$2]),
                      ),
                    ],
                  ],
                ),
            ],
          ),
          profile: profile,
          options: profile.resolveOptions(),
          completedRounds: rounds.length,
          dropAfterRounds: const [6],
          tieBreakerEnabled: true,
        );

    double total(Recalculation r, String pilot) => r.standings.last.totals
        .singleWhere((t) => t.pilotId == pilot)
        .overallScore;

    test('nothing is dropped after 5 rounds, the worst after 6', () {
      const five = [
        (100.0, 50.0),
        (100.0, 100.0),
        (100.0, 100.0),
        (100.0, 100.0),
        (100.0, 100.0),
      ];
      expect(total(recalculate(five), 'b'), 4500);
      expect(total(recalculate([...five, (100, 100)]), 'b'), 5000);
    });

    test('a tie is separated by the dropped score only', () {
      // Level after the drop; the dropped scores are 500 for a and 200 for b.
      final result = recalculate(const [
        (100, 100),
        (100, 100),
        (100, 100),
        (100, 100),
        (50, 100),
        (100, 20),
      ]);
      expect(total(result, 'a'), total(result, 'b'));
      expect(
        [for (final p in result.standings.last.ranking.places) p.place],
        [1, 2],
      );
    });
  });

  test('publishes what picks a task description and its maximums', () {
    Map<String, Object?> published(String code) =>
        F3kProfile().publishedTask(F3kProfile().taskForCode(code)!);

    expect(published('C3'), {
      'code': 'C3',
      'name': 'C: All up, last down',
      'working_time_seconds': null,
      'attempt_count': 3,
      'letter': 'C',
      'variant': 3,
      'attempt_max_seconds': [180, 180, 180],
      'launches': 3,
    });
    expect(published('E10')['variant'], 10);
    expect(published('E10')['attempt_max_seconds'], isNull);
  });
}
