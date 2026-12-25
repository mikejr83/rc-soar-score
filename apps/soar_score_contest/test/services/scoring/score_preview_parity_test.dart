import 'package:flutter_test/flutter_test.dart';
import 'package:soar_score_contest/services/scoring/score_preview.dart';
import 'package:soar_score_core/soar_score_core.dart';

/// What the server does for a score entry (`ScoresService._calculate`): the
/// standard registry's profile validates the components and scores them with
/// the contest's options and the landing bonus of the chosen entry. The
/// director's preview must give the same raw score.
double? _server(
  DisciplineType type,
  Map<String, Object?> components,
  Map<String, Object?> options,
  List<LandingResult> landings,
) {
  final profile = ScoringProfileRegistry.standard().profiles
      .whereType<DurationScoringProfile>()
      .firstWhere((p) => p.discipline == type);
  try {
    profile.validateOrThrow(components);
  } on Object {
    return null;
  }
  var bonus = 0.0;
  for (final landing in landings) {
    if (landing.entryKey == components['landing']) {
      bonus = landing.pointValue.toDouble();
    }
  }
  return profile
      .calculate(components, overrides: options, landingBonus: bonus)
      .rawScore;
}

class _Case {
  const _Case(
    this.name,
    this.type,
    this.table,
    this.components, {
    this.options = const {},
    this.expected,
  });

  final String name;
  final DisciplineType type;
  final LandingTableWithResults table;
  final Map<String, Object?> components;
  final Map<String, Object?> options;

  /// A hand-worked raw score, where one is stated by the discipline rules.
  final double? expected;
}

void main() {
  final ales = SystemLandingTables.alesStandard;
  final thermal = SystemLandingTables.thermalStandard;
  final f3j = SystemLandingTables.f3jStandard;
  final res = SystemLandingTables.resStandard;

  final cases = <_Case>[
    _Case('Thermal within target', DisciplineType.thermalDuration, thermal, {
      'time_flown': 540,
      'landing': 'points_90',
    }, expected: 630),
    _Case(
      'Thermal over target loses a point per second',
      DisciplineType.thermalDuration,
      thermal,
      {'time_flown': 630, 'landing': 'points_100'},
      expected: 670,
    ),
    _Case(
      'Thermal overflight scores zero',
      DisciplineType.thermalDuration,
      thermal,
      {'overflight_gt_one_min': true},
      expected: 0,
    ),
    _Case(
      'Thermal out of bounds scores zero',
      DisciplineType.thermalDuration,
      thermal,
      {'time_flown': 500, 'out_of_bounds': true},
      expected: 0,
    ),
    _Case(
      'Thermal with a longer target',
      DisciplineType.thermalDuration,
      thermal,
      {'time_flown': 700, 'landing': 'points_50'},
      options: {'target_time': 720},
      expected: 750,
    ),
    _Case('ALES within target', DisciplineType.ales, ales, {
      'time_flown': 580,
      'landing': 'points_50',
    }, expected: 630),
    _Case('ALES over target', DisciplineType.ales, ales, {
      'time_flown': 640,
      'landing': 'points_45',
    }, expected: 605),
    _Case('ALES motor restart scores zero', DisciplineType.ales, ales, {
      'time_flown': 580,
      'motor_restart': true,
      'landing': 'points_50',
    }, expected: 0),
    _Case('ALES overflight scores zero', DisciplineType.ales, ales, {
      'overflight_gt_one_min': true,
    }, expected: 0),
    _Case('F3J full flight', DisciplineType.f3j, f3j, {
      'time_flown': 390,
      'landing': 'within_15m',
    }),
    _Case('F3J late landing takes the penalty', DisciplineType.f3j, f3j, {
      'time_flown': 390,
      'late_landing': true,
    }),
    _Case('F3J out of bounds scores zero', DisciplineType.f3j, f3j, {
      'time_flown': 390,
      'out_of_bounds': true,
    }, expected: 0),
    // The worked examples of plan/business-requirements/disciplines/f3l.md
    // and f5l.md.
    for (final (type, pilot, components, raw)
        in <(DisciplineType, String, Map<String, Object?>, double)>[
          (
            DisciplineType.f3l,
            'A',
            {'time_flown': 355, 'landing': 'points_96'},
            806,
          ),
          (
            DisciplineType.f3l,
            'B',
            {'time_flown': 364, 'landing': 'points_100'},
            812,
          ),
          (
            DisciplineType.f3l,
            'C',
            {'time_flown': 360, 'landing': 'points_85'},
            805,
          ),
          (
            DisciplineType.f3l,
            'D',
            {'time_flown': 300, 'late_landing': true},
            600,
          ),
          (
            DisciplineType.f3l,
            'E',
            {'time_flown': 450, 'landing': 'points_90'},
            630,
          ),
          (DisciplineType.f3l, 'F', {'out_of_bounds': true}, 0),
          (
            DisciplineType.f3l,
            'over 30 s late',
            {'overflight_gt_30s': true},
            0,
          ),
          (
            DisciplineType.f5l,
            'A',
            {'time_flown': 390, 'landing': 'points_99'},
            879,
          ),
          (
            DisciplineType.f5l,
            'B',
            {'time_flown': 397, 'landing': 'points_91'},
            857,
          ),
          (
            DisciplineType.f5l,
            'C',
            {'time_flown': 372, 'landing': 'points_100'},
            844,
          ),
          (DisciplineType.f5l, 'D', {'limiter_invalid': true}, 0),
        ])
      _Case(
        '${type.name.toUpperCase()} example $pilot',
        type,
        res,
        components,
        expected: raw,
      ),
  ];

  for (final c in cases) {
    test('${c.name}: the preview is the server result', () {
      final options = {
        ...ScoringProfileRegistry.standard().profiles
            .whereType<DurationScoringProfile>()
            .firstWhere((p) => p.discipline == c.type)
            .defaultOptions,
        ...c.options,
      };
      final preview = previewRawScore(
        c.components,
        discipline: options,
        landings: c.table.results,
        disciplineType: c.type,
      );
      expect(preview, _server(c.type, c.components, options, c.table.results));
      expect(preview, isNotNull);
      if (c.expected != null) expect(preview, c.expected);
    });
  }

  test('the F3J late landing penalty lowers the score by 30', () {
    double score(Map<String, Object?> components) => previewRawScore(
      components,
      discipline: F3jProfile().defaultOptions,
      landings: f3j.results,
      disciplineType: DisciplineType.f3j,
    )!;
    final landed = score({'time_flown': 390, 'landing': 'within_15m'});
    final late = score({'time_flown': 390, 'late_landing': true});
    expect(late, 390 - F3jProfile.latePenaltyPoints);
    expect(landed, greaterThan(late));
  });

  test('every ALES group score mode previews the same raw score', () {
    const flight = {'time_flown': 580, 'landing': 'points_50'};
    final scores = {
      for (final mode in GroupScoreMode.values.map((m) => m.json))
        mode: previewRawScore(
          flight,
          discipline: {
            ...AlesProfile().defaultOptions,
            'group_score_mode': mode,
          },
          landings: ales.results,
          disciplineType: DisciplineType.ales,
        ),
    };
    expect(scores.values.toSet(), {630.0});
  });

  test('an invalid flight has no preview, as the server refuses it', () {
    const bad = {'time_flown': -5};
    expect(
      previewRawScore(
        bad,
        discipline: ThermalProfile().defaultOptions,
        landings: thermal.results,
        disciplineType: DisciplineType.thermalDuration,
      ),
      isNull,
    );
  });
}
