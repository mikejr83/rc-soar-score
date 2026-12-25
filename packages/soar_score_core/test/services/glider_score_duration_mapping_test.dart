import 'dart:convert';
import 'dart:io';

import 'package:soar_score_core/soar_score_core.dart';
import 'package:test/test.dart';

// `duration_reference.json` holds real GliderScore competitions: 20 is F3J,
// 2 DurGeneral (Thermal Duration) and 23 DurALES.

GliderScoreImportResult _reference() {
  final json = jsonDecode(
    File('test/fixtures/gliderscore/duration_reference.json')
        .readAsStringSync(),
  ) as Map<String, Object?>;
  return GliderScoreImportResult(
    id: Id.create(),
    sourceDbFile: 'x.mdb',
    tables: [
      for (final t
          in (json['tables']! as List<Object?>).cast<Map<String, Object?>>())
        GliderScoreTable(
          name: t['name']! as String,
          rows: (t['rows']! as List<Object?>).cast<Map<String, Object?>>(),
          rowCount: t['rowCount']! as int,
          rowCapExceeded: false,
        ),
    ],
  );
}

RestorePlan _plan(int comp) => const GliderScoreRestoreMapper()
    .map(_reference())
    .singleWhere((p) => p.sourceCompNo == comp);

DurationScoringProfile _profile(int comp) => switch (comp) {
  20 => F3jProfile(),
  2 => ThermalProfile(),
  _ => AlesProfile(),
};

RestoreComparisonResult _compare(
  RestorePlan plan, {
  required int? rawScoreDecimals,
}) {
  final landing = plan.landing!;
  final shipped = {
    'f3jStandard': SystemLandingTables.f3jStandard,
    'alesStandard': SystemLandingTables.alesStandard,
  }[landing.systemTable];
  return const GliderScoreRestoreComparison().check(
    plan.flights,
    profile: _profile(plan.sourceCompNo),
    overrides: plan.contest.config!.discipline,
    landingPoints: {
      if (shipped != null)
        for (final r in shipped.results) r.entryKey: r.pointValue.toDouble(),
      for (final e in landing.entries) e.entryKey: e.points.toDouble(),
    },
    rawScoreDecimals: rawScoreDecimals,
  );
}

FlightValues _flight(
  ClassScoreMapper mapper, {
  num time = 530,
  num? deduction,
  num? landing,
  num? penalty,
  num? over75,
  num? restarted,
  num limit = 600,
}) => mapper.mapFlight(
  FlightDraft(
    taskNo: 1,
    roundNo: 1,
    groupNo: 1,
    reflightNo: 0,
    sourcePilotNo: 1,
    scored: true,
    time1Mins: time,
    flightScoreDeduction: deduction,
    landing: landing,
    penalty: penalty,
    landingOver75m: over75,
    motorRestarted: restarted,
  ),
  ScoreMappingContext(
    restartOption: null,
    workingTimeSeconds: limit,
    landing: const LandingSelection(
      match: LandingMatch.system,
      entryKeys: {50: 'points_50'},
    ),
  ),
);

void main() {
  group('real competitions', () {
    for (final (comp, type, flights) in [
      (20, 'F3J', 60),
      (2, 'ThermalDuration', 28),
      (23, 'ALES', 113),
    ]) {
      test('comp $comp is restored as $type and matches', () {
        final plan = _plan(comp);
        expect(plan.isImportable, isTrue, reason: '${plan.reason}');
        expect(plan.contest.disciplineType, type);
        expect(plan.flights, hasLength(flights));
        final result = _compare(plan, rawScoreDecimals: plan.rawScoreDecimals);
        expect(result.checked, flights);
        expect(result.mismatches, isEmpty);
      });
    }

    test('comp 20 needs GliderScore\'s rounding of the raw score', () {
      final plan = _plan(20);
      expect(plan.rawScoreDecimals, 1);
      expect(_compare(plan, rawScoreDecimals: null).mismatchCount, 26);
    });

    test('comp 20 has its one late landing', () {
      final late = _plan(20).flights
          .where((f) => f.components['late_landing'] == true);
      expect(late, hasLength(1));
    });

    test('settings and landing tables', () {
      final f3j = _plan(20);
      expect(f3j.contest.config!.discipline['working_time'], 600);
      expect(f3j.contest.config!.discipline['fractional_seconds'], 2);
      expect(f3j.landing!.systemTable, 'f3jStandard');

      final thermal = _plan(2);
      expect(thermal.contest.config!.discipline['target_time'], 900);
      expect(thermal.landing!.match, LandingMatch.reconstructed);
      expect(thermal.landing!.inputUnit, LandingInputUnit.meters);

      final ales = _plan(23);
      expect(ales.contest.config!.discipline['target_time'], 480);
      expect(ales.contest.config!.core['group_score_mode'], 'Time');
      expect(ales.landing!.systemTable, 'alesStandard');
    });
  });

  group('F3J flights', () {
    const mapper = F3jScoreMapper();

    test('a deduction of 30 is a late landing', () {
      final values = _flight(mapper, deduction: 30);
      expect(values.components, {'time_flown': 330, 'late_landing': true});
    });

    test('any other deduction, or 30 with a landing, is refused', () {
      for (final values in [
        _flight(mapper, deduction: 10),
        _flight(mapper, deduction: 30, landing: 50),
      ]) {
        expect(values.refusal, FlightRefusal.deductionNotSupported);
      }
    });

    test('a time at the working time is refused', () {
      expect(
        _flight(mapper, time: 1000).refusal,
        FlightRefusal.timeOverWorkingTime,
      );
    });

    test('over 75 m is out of bounds and a penalty is cumulative', () {
      expect(_flight(mapper, over75: 1, penalty: 100).components, {
        'time_flown': 330,
        'out_of_bounds': true,
        'cumulative_penalty': 100,
      });
    });
  });

  group('Thermal and ALES flights', () {
    const thermal = ThermalScoreMapper();
    const ales = AlesScoreMapper();

    test('the over-flight status starts past a minute over the target', () {
      expect(
        _flight(thermal, time: 1100).components,
        isNot(contains('overflight_gt_one_min')),
      );
      expect(
        _flight(thermal, time: 1101).components['overflight_gt_one_min'],
        isTrue,
      );
    });

    test('only one zero status is set', () {
      expect(_flight(thermal, time: 1200, over75: 1).components, {
        'time_flown': 720,
        'out_of_bounds': true,
      });
      expect(_flight(ales, time: 1200, over75: 1, restarted: 1).components, {
        'time_flown': 720,
        'motor_restart': true,
      });
    });

    test('Thermal has no motor restart', () {
      expect(_flight(thermal, restarted: 1).components, {'time_flown': 330});
    });

    test('a deduction is refused', () {
      expect(
        _flight(thermal, deduction: 30).refusal,
        FlightRefusal.deductionNotSupported,
      );
    });
  });
}
