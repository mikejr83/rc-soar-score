import 'package:flutter_test/flutter_test.dart';
import 'package:http/testing.dart';
import 'package:soar_score_api/soar_score_api.dart';
import 'package:soar_score_core/soar_score_core.dart';

import 'package:soar_score_contest/services/matrix/matrix_page_data.dart';
import 'package:soar_score_contest/services/reports/csv_export/overall_results_format.dart';
import 'package:soar_score_contest/services/reports/csv_export/score_csv_exporter.dart';
import 'package:soar_score_contest/services/reports/csv_export/score_export_options.dart';
import 'package:soar_score_contest/services/reports/csv_export/score_export_source.dart';
import 'package:soar_score_contest/services/reports/reports_facts.dart';
import 'package:soar_score_contest/services/reports/reports_facts_loader.dart';
import 'package:soar_score_contest/services/reports/standings/standings_options.dart';
import 'package:soar_score_contest/services/reports/standings/standings_report_data.dart';
import 'package:soar_score_contest/services/reports/standings/standings_table.dart';
import 'package:soar_score_contest/services/workspace/workspace_facts.dart';

import '../../../support/matrix_test_support.dart';
import '../../../support/standings_fixtures.dart';

/// The shared derivation must not drift from the viewer: the CSV engine and
/// the Overall Standings report read the same contest and must agree on the
/// rounds, the option columns, the decimals, and every pilot's numbers.
void main() {
  for (final official in [false, true]) {
    test(
      'completed report and CSV use the available snapshot with trailing official=$official',
      () async {
        final fixture = StandingsFixture(
          trailingScore: official
              ? ScorePlaceholderState.official
              : ScorePlaceholderState.submitted,
        );
        final server = StandingsServer(
          fixture,
          state: LifecycleState.completed,
        );
        final client = ApiClient(
          baseUrl: Uri.parse('http://localhost'),
          httpClient: MockClient(server.handle),
        );
        final facts = await ReportsFactsLoader.load(client, contestId);
        final options = ScoreExportOptions.of(const {}, facts);
        final expectedRound = official ? 2 : 1;

        expect(options.requestedTo, expectedRound);
        expect(options.to, expectedRound);
        expect(StandingsOptions.of(const {}, facts).rounds, options.rounds);

        final data = await client.reportData(
          contestId,
          asOfRound: options.to,
          rounds: options.rounds,
        );
        final source = ScoreExportSource.of(data, options);
        final csv = ScoreCsvExporter().exportCsv(
          source,
          OverallResultsFormat(options),
        );
        final header = csv.split('\n').first;
        expect(header, contains('R1'));
        expect(header, official ? contains('R2') : isNot(contains('R2')));
        expect(source.standings, hasLength(4));
        if (official) {
          expect(
            source.standings.where((r) => r.cells[2]?.score == null),
            hasLength(3),
          );
        }
      },
    );
  }

  final fixture = StandingsFixture();

  // A configuration that uses teams, numbers and classes, with two decimals,
  // so both sides populate the pilot's identity the same way.
  final core = const {
    'teams_enabled': true,
    'team_pilot_count': 2,
    'participant_numbers_enabled': true,
    'classes_enabled': true,
    'decimal_places': 2,
  };
  final config = matrixConfiguration(core);
  final participations = matrixParticipations(numbered: true);
  final data = MatrixPageData(
    contest: matrixContest(state: LifecycleState.running),
    configuration: config,
    participations: participations,
    profiles: matrixProfiles(),
    teams: matrixTeams(),
    memberships: matrixMemberships(),
    matrix: fixture.matrix,
  );
  final scores = fixture.scores;
  final facts = ReportsFacts.derive(
    data: data,
    scores: scores,
    workspace: WorkspaceFacts.derive(data: data, scores: scores),
  );

  // The same filters drive both the viewer's options and the export's.
  final filters = {
    ...StandingsOptions.defaults(facts),
    'raw': '1',
    'team': '1',
    'num': '1',
    'cls': '1',
  };

  // The viewer's side: the report's options and table.
  final viewerOptions = StandingsOptions.of(filters, facts);
  final flights = {
    for (var r = 1; r <= 2; r++)
      r: {
        for (final f in fixture.roundResults[r]!.flights)
          if (f.result.isSelected) f.participationId: f,
      },
  };
  final details = {
    for (var r = 1; r <= 2; r++)
      r: {
        for (final id in flights[r]!.keys)
          id: const FlightDetail(seconds: 592, landing: 50, height: 105),
      },
  };
  final reportData = StandingsReportData(
    results: fixture.standings[2]!,
    flights: flights,
    details: details,
  );
  final table = StandingsTable.build(
    facts: facts,
    options: viewerOptions,
    data: reportData,
  );

  // The engine's side: one read and the same filters.
  final read = ReportData(
    contest: data.contest,
    configuration: config,
    participations: participations,
    participants: matrixProfiles(),
    teams: matrixTeams(),
    teamMemberships: matrixMemberships(),
    scores: scores,
    results: fixture.standings[2]!,
    roundResults: [for (final r in fixture.roundResults.values) r],
  );
  final exportOptions = ScoreExportOptions.of(filters, facts);
  final source = ScoreExportSource.of(read, exportOptions);

  test('the options agree on the rounds and the columns', () {
    expect(source.rounds, viewerOptions.rounds);
    expect(exportOptions.from, viewerOptions.from);
    expect(exportOptions.to, viewerOptions.to);
    expect(exportOptions.percentage, viewerOptions.percentage);
    expect(exportOptions.raw, viewerOptions.raw);
    expect(exportOptions.team, viewerOptions.team);
    expect(exportOptions.number, viewerOptions.number);
    expect(exportOptions.pilotClass, viewerOptions.pilotClass);
    expect(source.decimalPlaces, facts.decimalPlaces);
  });

  test('every pilot agrees on identity, totals and round scores', () {
    final viewerByPilot = {
      for (final row in table.rows) row.pilot.participationId: row,
    };
    final engineByPilot = {
      for (final row in source.standings) row.pilot.participationId: row,
    };
    expect(engineByPilot.keys.toSet(), viewerByPilot.keys.toSet());

    for (final entry in engineByPilot.entries) {
      final engine = entry.value;
      final viewer = viewerByPilot[entry.key]!;
      // Identity.
      expect(engine.pilot.listName, viewer.pilot.listName);
      expect(engine.pilot.number, viewer.pilot.number);
      expect(engine.pilot.team, viewer.pilot.team);
      expect(engine.pilot.className, viewer.pilot.className);
      expect(engine.pilot.retiredAtRound, viewer.pilot.retiredAtRound);
      // The stored standing's numbers.
      expect(engine.place, viewer.place);
      expect(engine.total, viewer.total);
      expect(engine.raw, viewer.raw);
      expect(engine.penalty, viewer.penalty);
      if (viewer.percentage == null) {
        expect(engine.percentage, isNull);
      } else {
        expect(engine.percentage, moreOrLessEquals(viewer.percentage!));
      }
      // Each shown round's score and drop.
      for (final round in viewerOptions.rounds) {
        expect(engine.cells[round]?.score, viewer.cells[round]?.score);
        expect(engine.cells[round]?.dropped, viewer.cells[round]?.dropped);
      }
    }
  });

  test('time and height agree between the engine and the viewer details', () {
    // The engine reads time and height from the official score components; the
    // viewer reads them from the report details. Both must agree per flight.
    final engineFlights = {
      for (final f in source.flights)
        '${f.pilot.participationId.value}${f.round}': f,
    };
    for (var r = 1; r <= 2; r++) {
      for (final f in fixture.roundResults[r]!.flights) {
        final engine = engineFlights['${f.participationId.value}$r'];
        expect(engine, isNotNull);
        expect(engine!.seconds, 592);
        expect(engine.height, 105);
        expect(engine.landing, 50);
      }
    }
  });

  test('a retired pilot is zeroed in the rounds after retirement', () {
    // Pilot 3 retired after round 1: they flew round 1 (700) but did not fly
    // round 2, so the engine shows a plain 0.0 for round 2 (no flight behind
    // it), not null.
    final retired = ReportData(
      contest: data.contest,
      configuration: config,
      participations: [
        for (final p in participations)
          p.id == participationId(3) ? p.withRetiredAtRound(2) : p,
      ],
      participants: matrixProfiles(),
      teams: matrixTeams(),
      teamMemberships: matrixMemberships(),
      scores: scores,
      results: fixture.standings[2]!,
      roundResults: [
        fixture.roundResults[1]!,
        RoundResults(
          ordinal: 2,
          flights: fixture.roundResults[2]!.flights.where(
            (f) => f.participationId != participationId(3),
          ),
        ),
      ],
    );
    final source = ScoreExportSource.of(
      retired,
      ScoreExportOptions.of(filters, facts),
    );
    final lee = source.standings.singleWhere(
      (r) => r.pilot.participationId == participationId(3),
    );
    expect(lee.cells[1]?.score, 700); // round 1 flew
    expect(lee.cells[2]?.score, 0.0); // round 2 is zeroed (retired)
    expect(lee.cells[2]?.dropped, isFalse);
    // The zero is marked retired, so a reader can tell it from a flown zero.
    expect(lee.cells[1]?.retired, isFalse);
    expect(lee.cells[2]?.retired, isTrue);

    // A score kept in the retirement round is not retired: it counts as it
    // was scored.
    final kept = ScoreExportSource.of(
      ReportData(
        contest: retired.contest,
        configuration: config,
        participations: retired.participations,
        participants: retired.participants,
        teams: retired.teams,
        teamMemberships: retired.teamMemberships,
        scores: scores,
        results: fixture.standings[2]!,
        roundResults: [fixture.roundResults[1]!, fixture.roundResults[2]!],
      ),
      ScoreExportOptions.of(filters, facts),
    );
    final keptLee = kept.standings.singleWhere(
      (r) => r.pilot.participationId == participationId(3),
    );
    expect(keptLee.cells[2]?.score, 700);
    expect(keptLee.cells[2]?.retired, isFalse);
    expect(kept.flights.any((f) => f.retired), isFalse);

    // Flight details: a row for the retired round, none for flown rounds the
    // pilot was not in, with the retired marker.
    final rows = source.flights
        .where((f) => f.pilot.participationId == participationId(3))
        .toList();
    expect(rows.where((f) => f.retired).map((f) => f.round), [2]);
    expect(rows.singleWhere((f) => f.retired).roundScore, 0);
    expect(rows.where((f) => !f.retired).map((f) => f.round), [1]);
  });
}
