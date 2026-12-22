import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:soar_score_core/soar_score_core.dart';
import 'package:test/test.dart';

/// Real scored GliderScore contests run through Soar Score's own scoring and
/// compared with what GliderScore stored: raw score and group score of every
/// flight, and the contest totals of the pilots who flew every round. The
/// fixture holds numbers only (see `test/fixtures/gliderscore/README.md`).
///
/// Contests: 1 and 20 are F3J, 2, 4 and 12 are DurGeneral (Thermal Duration)
/// and 23 is ALES. The known differences are asserted below, not hidden.
void main() {
  final data = jsonDecode(
    File('test/fixtures/gliderscore/scoring_parity.json').readAsStringSync(),
  ) as Map<String, Object?>;
  final contests = (data['contests']! as Map).cast<String, Map>();

  DurationScoringProfile profile(String discipline) => switch (discipline) {
    'F3J' => F3jProfile(),
    'ALES' => AlesProfile(),
    _ => ThermalProfile(),
  };

  Map<String, Object?> options(String discipline, Map o) => {
    if (discipline == 'F3J')
      'working_time': o['target']
    else
      'target_time': o['target'],
    'points_per_second': o['pointsPerSecond'],
    'fractional_seconds': o['decimals'],
    'group_score_mode': o['groupScore'],
    'rounding_mode': o['rounding'],
    'decimal_places': o['groupDecimals'],
  };

  for (final entry in contests.entries) {
    final id = entry.key;
    final c = entry.value;
    final discipline = c['discipline']! as String;
    final o = c['options']! as Map;
    final groupDecimals = o['groupDecimals']! as int;
    final flights = (c['flights']! as List).cast<List>();
    // round, group, pilot, seconds, landingPoints, late, penalty, raw, group.
    final byRound = <int, Map<int, List<List>>>{};
    for (final f in flights) {
      (byRound.putIfAbsent(
        f[0] as int,
        () => {},
      )).putIfAbsent(f[1] as int, () => []).add(f);
    }
    final rounds = byRound.keys.toList()..sort();
    final drops = (c['dropAfterRounds']! as List).cast<int>();

    group('contest $id ($discipline)', () {
      late final Recalculation result;
      final gs = {for (final f in flights) '${f[0]}/${f[2]}': f};

      setUpAll(() {
        FlightEntry entry(List f) {
          final seconds = (f[3] as num).toDouble();
          final late = f[5] == 1;
          return FlightEntry(
            pilotId: '${f[2]}',
            components: {
              if (seconds > 0) 'time_flown': seconds,
              if (late) 'late_landing': true,
            },
            landingBonus: late ? 0 : (f[4] as num).toDouble(),
            cumulativePenalty: (f[6] as num).toDouble(),
          );
        }

        result = recalculateContest(
          ContestInput(
            pilotIds: {for (final f in flights) '${f[2]}'}.toList(),
            rounds: [
              for (final r in rounds)
                RoundInput(
                  round: r,
                  groups: [
                    for (final g in byRound[r]!.values)
                      [for (final f in g) entry(f)],
                  ],
                ),
            ],
          ),
          profile: profile(discipline),
          options: options(discipline, o),
          completedRounds: rounds.last,
          dropAfterRounds: drops,
        );
      });

      test('every flight is calculated', () {
        expect(result.flights, hasLength(flights.length));
      });

      test('raw scores equal GliderScore\'s', () {
        // GliderScore stores the raw score rounded to the group score
        // decimals; Soar keeps the unrounded value.
        final tolerance = 0.5 / math.pow(10, groupDecimals) + 1e-6;
        final differing = [
          for (final f in result.flights)
            if ((f.rawScore - (gs['${f.round}/${f.pilotId}']![7] as num))
                    .abs() >
                tolerance)
              f,
        ];
        if (id == '12') {
          // One flight with no landing is 10 points lower in GliderScore and
          // is not explained by any setting; the group score is unaffected
          // because that flight is the group's best either way.
          expect(differing, hasLength(1));
          final f = differing.single;
          expect(
            f.rawScore - (gs['${f.round}/${f.pilotId}']![7] as num),
            closeTo(10, 1e-9),
          );
        } else {
          expect(differing, isEmpty);
        }
      });

      test('group scores equal GliderScore\'s', () {
        // GliderScore normalises from the raw score it has already rounded to
        // the group score decimals; Soar normalises the unrounded raw score,
        // as the discipline rules say. Contest 20 records times to two
        // decimals and scores to one, so it differs by at most 0.2.
        final tolerance = id == '20' ? 0.25 : 0.0051;
        for (final f in result.flights) {
          final expected = gs['${f.round}/${f.pilotId}']![8] as num;
          expect(
            (f.groupScore - expected).abs(),
            lessThanOrEqualTo(tolerance),
            reason: 'round ${f.round} pilot ${f.pilotId}',
          );
        }
      });

      test('contest totals equal the sum of GliderScore\'s group scores', () {
        final perPilot = <String, List<double>>{};
        final penalty = <String, num>{};
        for (final f in flights) {
          perPilot
              .putIfAbsent('${f[2]}', () => [])
              .add((f[8] as num).toDouble());
          penalty['${f[2]}'] = (penalty['${f[2]}'] ?? 0) + (f[6] as num);
        }
        final dropped = drops.where((d) => d <= rounds.last).length;
        final totals = {
          for (final t in result.standings.last.totals)
            t.pilotId: t.overallScore,
        };
        var compared = 0;
        for (final p in perPilot.entries) {
          // A pilot who missed a round has no GliderScore total to compare.
          if (p.value.length != rounds.length) continue;
          final sorted = [...p.value]..sort();
          final expected =
              sorted.skip(dropped).fold<double>(0, (a, b) => a + b) -
              penalty[p.key]!;
          expect(
            totals[p.key],
            closeTo(expected, 0.5),
            reason: 'pilot ${p.key}',
          );
          compared++;
        }
        expect(compared, greaterThan(5));
      });
    });
  }
}
