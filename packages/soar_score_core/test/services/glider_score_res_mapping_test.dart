import 'dart:convert';
import 'dart:io';

import 'package:soar_score_core/soar_score_core.dart';
import 'package:test/test.dart';

// `res_synthetic.json` is built by hand from the FAI rules. It shows that the
// import does what the rules documents say. It does not show that Soar Score
// agrees with GliderScore: only a real contest file can.

GliderScoreImportResult _result(Map<String, List<Map<String, Object?>>> t) =>
    GliderScoreImportResult(
      id: Id.create(),
      sourceDbFile: 'x.mdb',
      tables: [
        for (final e in t.entries)
          GliderScoreTable(
            name: e.key,
            rows: e.value,
            rowCount: e.value.length,
            rowCapExceeded: false,
          ),
      ],
    );

GliderScoreImportResult _synthetic() {
  final json = jsonDecode(
    File('test/fixtures/gliderscore/res_synthetic.json').readAsStringSync(),
  ) as Map<String, Object?>;
  return _result({
    for (final t
        in (json['tables']! as List<Object?>).cast<Map<String, Object?>>())
      t['name']! as String: (t['rows']! as List<Object?>)
          .cast<Map<String, Object?>>(),
  });
}

RestorePlan _plan(int comp) => const GliderScoreRestoreMapper()
    .map(_synthetic())
    .singleWhere((p) => p.sourceCompNo == comp);

/// Competition 9401 (F3L, landing table 2) after [change] on its rows.
RestorePlan _changed(
  void Function(List<Map<String, Object?>> Function(String table) rows) change,
) {
  final result = _synthetic();
  change((name) => result.tables.firstWhere((t) => t.name == name).rows);
  return const GliderScoreRestoreMapper()
      .map(result)
      .singleWhere((p) => p.sourceCompNo == 9401);
}

/// Takes the scores off the flights of competition 9401 from [fromRound] on:
/// GliderScore keeps a drawn flight as a row that was not updated.
void _unfly(List<Map<String, Object?>> scores, {int fromRound = 1}) {
  for (final row in scores) {
    if (row['CompNo'] != 9401 || (row['RoundNo']! as int) < fromRound) continue;
    row.addAll({
      'Updated': 'False',
      'Time1Mins': 0,
      'Landing': 0,
      'Penalty': 0,
      'RawScore': 0,
      'NormalisedScore': 0,
    });
  }
}

/// One competition with one pilot, for the settings.
ContestImportDraft _settings({
  String cls = 'F3L',
  Map<String, Object?> comp = const {},
  Map<String, Object?> dur = const {},
}) => const GliderScoreContestMapper()
    .map(
      _result({
        'Comps': [
          {
            'CompNo': 1,
            'CompName': 'C',
            'GSCompClass': cls,
            'CompDate': '06/14/26 00:00:00',
            ...comp,
          },
        ],
        'CompPilots': [
          {'CompNo': 1, 'PilotNo': 1},
        ],
        'Pilots': [
          {'PilotNo': 1, 'FirstName': 'A', 'LastName': 'B'},
        ],
        'Dur': [
          {'CompNo': 1, ...dur},
        ],
      }),
    )
    .contests
    .single;

String? _detail(ContestImportDraft c, String code) =>
    c.warnings.where((w) => w.code == code).firstOrNull?.detail;

LandingSelection _landing(
  List<LandingRow> rows,
  Set<num> observed, {
  String? name,
  bool openFlights = false,
}) => const ResScoreMapper().selectLanding(
  sourceTableNo: 11,
  sourceTableName: name,
  tableRows: rows,
  observed: observed,
  openFlights: openFlights,
);

FlightValues _flight({
  num? time,
  num? landing,
  num? penalty,
  num? deduction,
  Map<num, String> keys = const {96: 'points_96'},
}) => const ResScoreMapper().mapFlight(
  FlightDraft(
    taskNo: 1,
    roundNo: 1,
    groupNo: 1,
    reflightNo: 0,
    sourcePilotNo: 7,
    scored: true,
    time1Mins: time,
    landing: landing,
    penalty: penalty,
    flightScoreDeduction: deduction,
  ),
  ScoreMappingContext(
    restartOption: null,
    workingTimeSeconds: 540,
    landing: LandingSelection(
      match: LandingMatch.system,
      systemTable: 'resStandard',
      entryKeys: keys,
    ),
  ),
);

void main() {
  group('settings', () {
    test('F3L: target, points per second and an assumed working time', () {
      final c = _settings(
        dur: {
          'durTargetTime': 360,
          'DurPointsPerSecond': 2,
          'durDecimalsForTiming': 0,
          'durRefHeight': 200,
          'durLndg': 2,
        },
      );
      expect(c.status, ContestImportStatus.importable);
      expect(c.disciplineType, 'F3L');
      expect(c.config!.discipline, {
        'working_time': 540,
        'target_time': 360,
        'points_per_second': 2.0,
        'fractional_seconds': 0,
      });
      expect(c.sourceLandingTableNo, 2);
      expect(_detail(c, ContestImportWarning.workingTimeAssumed), '540');
    });

    test('missing settings stay at the defaults', () {
      final c = _settings();
      expect(c.config!.discipline, {'working_time': 540});
      expect(
        c.defaultedSettings,
        containsAll([
          'discipline.target_time',
          'discipline.points_per_second',
          'discipline.fractional_seconds',
        ]),
      );
    });

    test('a value that cannot be used is reported', () {
      final c = _settings(dur: {'durTargetTime': 360.5});
      expect(
        _detail(c, ContestImportWarning.settingOutOfRange),
        'target_time=360.5',
      );
      expect(c.config!.discipline, isNot(contains('target_time')));
    });

    test('a target of exactly the working time is imported', () {
      expect(
        _settings(dur: {'durTargetTime': 540}).status,
        ContestImportStatus.importable,
      );
    });

    test('a target above the assumed working time blocks the competition', () {
      final c = _settings(dur: {'durTargetTime': 541});
      expect(c.status, ContestImportStatus.blocked);
      expect(c.reason, ContestImportReason.configInvalid);
      expect(c.reasonDetail, 'target_time=541 is above working_time=540');
    });

    test('a target too large for the setting is blocked, not defaulted', () {
      for (final target in [3600, 540.5]) {
        final c = _settings(dur: {'durTargetTime': target});
        expect(c.status, ContestImportStatus.blocked, reason: '$target');
        expect(c.reason, ContestImportReason.configInvalid);
        expect(c.reasonDetail, 'target_time=$target is above working_time=540');
      }
    });

    test('drops that differ from the rules are kept and reported', () {
      const code = ContestImportWarning.dropsDifferFromRules;
      final none = _settings(comp: {'Drop1AtRound': 99});
      expect(none.config!.core['drop_after_rounds'], isEmpty);
      expect(_detail(none, code), 'file []; rules [5]');
      expect(_detail(_settings(), code), 'file []; rules [5]');
      expect(_detail(_settings(comp: {'Drop1AtRound': 5}), code), isNull);
      expect(
        _detail(_settings(cls: 'F5L', comp: {'Drop1AtRound': 6}), code),
        isNull,
      );
      final two = _settings(
        cls: 'F5L',
        comp: {'Drop1AtRound': 6, 'Drop2AtRound': 12},
      );
      expect(two.config!.core['drop_after_rounds'], [6, 12]);
      expect(_detail(two, code), 'file [6, 12]; rules [6]');
    });

    test('F5J gets neither of the two notes', () {
      final c = _settings(cls: 'F5J', dur: {'durTargetTime': 600});
      expect(_detail(c, ContestImportWarning.workingTimeAssumed), isNull);
      expect(_detail(c, ContestImportWarning.dropsDifferFromRules), isNull);
    });
  });

  group('landing table', () {
    test('a table of points is the standard table', () {
      final s = _landing(
        const [(value: 96, points: 96), (value: 30, points: 30)],
        {96, 30},
      );
      expect(s.match, LandingMatch.system);
      expect(s.systemTable, 'resStandard');
      expect(s.unresolved, isEmpty);
    });

    test('a table of metres is the distance table, with fractions', () {
      final s = _landing(
        const [
          (value: 0.2, points: 100),
          (value: 1, points: 96),
          (value: 3, points: 90),
        ],
        {0.2, 1, 3},
      );
      expect(s.match, LandingMatch.system);
      expect(s.systemTable, 'resDistance');
      expect(s.entryKeys.keys, [0.2, 1, 3]);
    });

    test('centimetres use the standard table by the points', () {
      final s = _landing(
        const [(value: 15, points: 100), (value: 95, points: 96)],
        {15, 95},
      );
      expect(s.match, LandingMatch.system);
      expect(s.systemTable, 'resStandard');
      expect(s.entryKeys, {15: 'points_100', 95: 'points_96'});
    });

    test('other points rebuild the table of the competition', () {
      final s = _landing(
        const [(value: 0.5, points: 50), (value: 2, points: 25)],
        {0.5, 2},
        name: 'Club table',
      );
      expect(s.match, LandingMatch.reconstructed);
      expect(s.reconstructedName, 'Club table');
      expect(s.entryKeys, {0.5: 'gs_0_5', 2: 'gs_2'});
      expect(s.entries.first.label, '0.5m');
    });

    test('a value the table does not have stays unresolved', () {
      final s = _landing(const [(value: 1, points: 96)], {1, 7});
      expect(s.match, LandingMatch.partial);
      expect(s.unresolved, {7});
    });

    test('no landing at all falls back to the standard table', () {
      final s = _landing(const [], {});
      expect(s.match, LandingMatch.none);
      expect(s.systemTable, 'resStandard');
    });

    test('an unflown draw keeps a table with the FAI values', () {
      final l = _changed((rows) => _unfly(rows('Scores'))).landing!;
      expect(l.match, LandingMatch.system);
      expect(l.systemTable, 'resDistance');
    });

    test('an unflown draw keeps a table with other points', () {
      final l = _changed((rows) {
        _unfly(rows('Scores'));
        rows('LndgPoints').firstWhere(
          (r) => r['LndgNo'] == 2 && r['Distance'] == 5,
        )['Points'] = 10;
      }).landing!;
      expect(l.match, LandingMatch.reconstructed);
      expect(l.inputUnit, LandingInputUnit.meters);
      expect(l.entries, hasLength(23));
      expect(l.entries.singleWhere((e) => e.entryKey == 'gs_5').points, 10);
    });

    test('a shorter table is not taken for the FAI one', () {
      final l = _changed((rows) {
        _unfly(rows('Scores'));
        rows(
          'LndgPoints',
        ).removeWhere((r) => r['LndgNo'] == 2 && (r['Distance']! as num) > 10);
      }).landing!;
      expect(l.match, LandingMatch.reconstructed);
      expect(l.entries, hasLength(18));
    });

    test('a partly flown draw keeps the values not landed on yet', () {
      final p = _changed((rows) {
        _unfly(rows('Scores'), fromRound: 2);
        // No flight of round 1 landed at 5 m.
        rows('LndgPoints').firstWhere(
          (r) => r['LndgNo'] == 2 && r['Distance'] == 5,
        )['Points'] = 10;
      });
      expect(p.landing!.match, LandingMatch.reconstructed);
      expect(p.landing!.unresolved, isEmpty);
      expect(p.flights.first.components['landing'], 'gs_1');
    });

    test('open flights keep a centimetre table with the FAI points', () {
      final s = _landing(
        [
          for (final r in SystemLandingTables.resStandard.results)
            if (r.pointValue != 0)
              (value: 1000 - r.pointValue, points: r.pointValue),
        ],
        {900},
        openFlights: true,
      );
      expect(s.match, LandingMatch.system);
      expect(s.systemTable, 'resStandard');
      expect(s.entryKeys[900], 'points_100');
    });

    test('an unflown draw without its table uses the standard one', () {
      final l = _changed((rows) {
        _unfly(rows('Scores'));
        rows('LndgPoints').clear();
      }).landing!;
      expect(l.match, LandingMatch.none);
      expect(l.systemTable, 'resStandard');
    });

    test('landingValue has one form per value', () {
      expect(landingValue(20.0), 20);
      expect(landingValue(20.0), isA<int>());
      expect(landingValue(0.1 + 0.2), 0.3);
    });
  });

  group('flights', () {
    test('time and landing', () {
      final f = _flight(time: 555, landing: 96);
      expect(f.isRefused, isFalse);
      expect(f.components, {'time_flown': 355, 'landing': 'points_96'});
    });

    test('a time with a fraction', () {
      for (final (packed, seconds) in [
        (555.4, 355.4),
        (555.04, 355.04),
        (604.125, 364.125),
        (859.9, 539.9),
        (0.5, 0.5),
        // A file that stores the number in single precision.
        (555.4000244140625, 355.4),
      ]) {
        final f = _flight(time: packed);
        expect(f.isRefused, isFalse, reason: '$packed');
        expect(f.components['time_flown'], seconds, reason: '$packed');
      }
      expect(_flight(time: 555.0).components['time_flown'], isA<int>());
      expect(_flight(time: 560.4).refusal, FlightRefusal.timeInvalid);
      expect(_flight(time: -0.5).refusal, FlightRefusal.timeInvalid);
      expect(_flight(time: 900.1).refusal, FlightRefusal.timeOverWorkingTime);
    });

    test('a penalty comes off the total', () {
      expect(_flight(time: 500, penalty: 100).components, {
        'time_flown': 300,
        'cumulative_penalty': 100,
      });
    });

    test('nothing recorded is a zero with a note', () {
      final f = _flight(time: 0, landing: 0);
      expect(f.kind, RestoredFlightKind.allZero);
      expect(f.components, isEmpty);
      expect(f.warnings.single.code, RestoreWarning.allZeroFlight);
    });

    test('no landing is no bonus, even when the table has a zero distance', () {
      for (final landing in [null, 0]) {
        final f = _flight(time: 500, landing: landing, keys: {0: 'gs_0'});
        expect(f.components, {'time_flown': 300});
        expect(f.warnings, isEmpty);
      }
    });

    test('a landing without a time keeps the landing', () {
      expect(_flight(time: 0, landing: 96).components, {
        'time_flown': 0,
        'landing': 'points_96',
      });
    });

    test('a landing that is not in the table is reported', () {
      final f = _flight(time: 500, landing: 7);
      expect(f.components, {'time_flown': 300});
      expect(f.warnings.single.code, RestoreWarning.landingUnresolved);
    });

    test('values that cannot be represented refuse the flight', () {
      expect(_flight(time: 575).refusal, FlightRefusal.timeInvalid);
      expect(_flight(time: 859).refusal, isNull);
      expect(_flight(time: 900).refusal, FlightRefusal.timeOverWorkingTime);
      expect(
        _flight(time: 500, penalty: 0.5).refusal,
        FlightRefusal.penaltyNotWhole,
      );
      expect(
        _flight(time: 500, deduction: 30).refusal,
        FlightRefusal.deductionNotSupported,
      );
    });
  });

  group('the synthetic competitions', () {
    for (final (comp, type, flights, landing) in [
      (9401, 'F3L', 12, 'resDistance'),
      (9402, 'F5L', 8, 'resStandard'),
    ]) {
      test('$type gives the same raw scores as the rules', () {
        final plan = _plan(comp);
        expect(plan.isImportable, isTrue, reason: '${plan.reason}');
        expect(plan.contest.disciplineType, type);
        expect(plan.landing!.systemTable, landing);
        final table = landing == 'resDistance'
            ? SystemLandingTables.resDistance
            : SystemLandingTables.resStandard;
        final result = const GliderScoreRestoreComparison().check(
          plan.flights,
          profile: type == 'F3L' ? F3lProfile() : F5lProfile(),
          overrides: plan.contest.config!.discipline,
          landingPoints: {
            for (final r in table.results) r.entryKey: r.pointValue.toDouble(),
          },
        );
        expect(result.checked, flights);
        expect(result.mismatches, isEmpty);
      });
    }

    test('every flight that differs is listed, not only the first few', () {
      final plan = _plan(9401);
      final result = const GliderScoreRestoreComparison().check(
        plan.flights,
        profile: F3lProfile(),
        overrides: plan.contest.config!.discipline,
        // No landing table: every flight with a landing differs.
        landingPoints: const {},
      );
      expect(result.mismatchCount, greaterThan(5));
      expect(result.mismatches, hasLength(result.mismatchCount));
    });

    test('the target above the working time is not imported', () {
      final plan = _plan(9403);
      expect(plan.isImportable, isFalse);
      expect(plan.reason, ContestImportReason.configInvalid);
    });
  });
}
