import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:soar_score_api/soar_score_api.dart';
import 'package:soar_score_contest/l10n/app_localizations_de.dart';
import 'package:soar_score_contest/l10n/app_localizations_en.dart';
import 'package:soar_score_contest/services/reports/pilot_cards/pilot_cards_data.dart';
import 'package:soar_score_contest/widgets/reports/pilot_cards/pilot_cards_dialogs.dart';
import 'package:soar_score_contest/services/reports/pilot_cards/pilot_invitations.dart';
import 'package:soar_score_contest/services/scoring/score_entry_settings.dart';
import 'package:soar_score_core/soar_score_core.dart';

import '../../../support/matrix_test_support.dart';
import '../../../support/workspace_facts_support.dart';

final _actor = Id.parse('019c0000-0000-7000-8000-0000000000b1');
final _reFlightId = Id.parse('019c0000-0000-7000-8000-000000000501');
final _roundOne = Id.parse('019c0000-0000-7000-8000-000200000001');

/// The fixture's rounds ({1,2} {3,4} in round 1) with a re-flight in group C
/// of round 1 for [reFlightPilot], who is scored in the original group when
/// [scoredOriginal] and in the re-flight group when [scoredReFlight].
typedef _Parts = ({
  CurrentMatrix matrix,
  List<ScoreSlot> slots,
  List<ReFlight> reFlights,
  MatrixAssignment original,
  MatrixAssignment again,
});

/// The score id the slot of [assignment] carries.
Id? _officialIdOf(_Parts parts, MatrixAssignment assignment) => parts.slots
    .firstWhere((s) => s.placeholder.assignmentId == assignment.id)
    .officialScore
    ?.id;

PilotCardsData _cards({
  ReFlightStatus status = ReFlightStatus.readyToFly,
  ReFlightType type = ReFlightType.reflyEntireGroup,
  bool scoredOriginal = false,
  bool scoredReFlight = false,
  Map<(int, String), CountedFlight> counted = const {},
  Set<int> staleRounds = const {},
  bool withReFlight = true,
  int reFlightPilot = 1,
}) => _assemble(
  _parts(
    status: status,
    type: type,
    scoredOriginal: scoredOriginal,
    scoredReFlight: scoredReFlight,
    withReFlight: withReFlight,
    reFlightPilot: reFlightPilot,
  ),
  counted: counted,
  staleRounds: staleRounds,
);

_Parts _parts({
  ReFlightStatus status = ReFlightStatus.readyToFly,
  ReFlightType type = ReFlightType.reflyEntireGroup,
  bool scoredOriginal = false,
  bool scoredReFlight = false,
  bool withReFlight = true,
  int reFlightPilot = 1,
}) {
  final base = drawnMatrix(lanes: true);
  final original = base.assignments.firstWhere(
    (a) => a.id == assignmentId(1, reFlightPilot),
  );
  final again = MatrixAssignment(
    id: Id.parse('019c0000-0000-7000-8000-000400009001'),
    contestId: contestId,
    matrixRevisionId: original.matrixRevisionId,
    contestParticipationId: participationId(reFlightPilot),
    scheduledRoundId: _roundOne,
    creditedRoundId: _roundOne,
    group: 3,
    lane: 1,
    flightSequence: 2,
    assignmentType: AssignmentType.reflight,
    sourceAssignmentId: original.id,
    reFlightId: _reFlightId,
    reason: 'Re-flight granted',
    actorId: _actor,
    createdAt: DateTime.utc(2026, 9),
  );
  final matrix = CurrentMatrix(
    revision: base.revision,
    rounds: base.rounds,
    groups: base.groups,
    assignments: [...base.assignments, if (withReFlight) again],
  );
  final slots = [
    for (final a in matrix.assignments)
      scoreSlot(
        a,
        setAt:
            (a.id == original.id && scoredOriginal) ||
                (a.id == again.id && scoredReFlight)
            ? at(1)
            : null,
      ),
  ];
  final proposed = status == ReFlightStatus.proposed;
  final reFlight = ReFlight(
    id: _reFlightId,
    contestId: contestId,
    creditedRoundId: _roundOne,
    sourceRoundId: _roundOne,
    sourceGroup: 1,
    type: type,
    status: status,
    reason: 'Re-flight granted',
    scheduledRoundId: _roundOne,
    flownGroup: 3,
    configRevisionId: Id.create(),
    createdBy: _actor,
    createdAt: DateTime.utc(2026, 9),
    groupFinalizedBy: proposed ? null : _actor,
    groupFinalizedAt: proposed ? null : DateTime.utc(2026, 9),
    finalizedBy: status == ReFlightStatus.finalized ? _actor : null,
    finalizedAt: status == ReFlightStatus.finalized
        ? DateTime.utc(2026, 9)
        : null,
    cancelledBy: status == ReFlightStatus.cancelled ? _actor : null,
    cancelledAt: status == ReFlightStatus.cancelled
        ? DateTime.utc(2026, 9)
        : null,
    cancelReason: status == ReFlightStatus.cancelled ? 'Undone' : null,
  );
  return (
    matrix: matrix,
    slots: slots,
    reFlights: withReFlight ? [reFlight] : const [],
    original: original,
    again: again,
  );
}

PilotCardsData _assemble(
  _Parts parts, {
  Map<(int, String), CountedFlight> counted = const {},
  Set<int> staleRounds = const {},
}) {
  return PilotCardsData.of(
    page: workspaceData(matrix: parts.matrix),
    scores: ContestScores(slots: parts.slots, rounds: const []),
    landings: const [],
    settings: ScoreEntrySettings.fromDiscipline(null),
    invitations: PilotInvitationSession(
      source: const UnavailablePilotInvitationSource(),
      client: ApiClient(baseUrl: Uri.parse('http://localhost:8085')),
      contestId: contestId,
      initial: const PilotInvitations(),
    ),
    reFlights: parts.reFlights,
    counted: counted,
    staleRounds: staleRounds,
  );
}

/// A pilot's rows as (round, group, has a score).
List<(int, String, bool)> _rows(
  PilotCardsData data,
  int pilot, {
  required bool prefill,
}) => [
  for (final row in data.rowsOf(participationId(pilot), prefill: prefill))
    (row.round, row.group, row.score != null),
];

void main() {
  test('a pilot without a re-flight has one row per round', () {
    expect(_rows(_cards(withReFlight: false), 1, prefill: false), [
      (1, 'A', false),
      (2, 'A', false),
    ]);
  });

  test('a blank card shows the re-flight group once for the round', () {
    expect(_rows(_cards(), 1, prefill: false), [
      (1, 'C', false),
      (2, 'A', false),
    ]);
  });

  test('a pilot who is not in the re-flight is unchanged', () {
    final data = _cards();
    expect(_rows(data, 2, prefill: false), [(1, 'A', false), (2, 'B', false)]);
    expect(_rows(data, 3, prefill: true), [(1, 'B', false), (2, 'A', false)]);
  });

  test('a pending re-flight shows its group with the scores printed', () {
    // The original flight has a score, but the re-flight is not final.
    expect(_rows(_cards(scoredOriginal: true), 1, prefill: true), [
      (1, 'C', false),
      (2, 'A', false),
    ]);
  });

  test('a scored pending re-flight prints its own score', () {
    final data = _cards(scoredOriginal: true, scoredReFlight: true);
    expect(_rows(data, 1, prefill: true).first, (1, 'C', true));
  });

  test('a finalized re-flight shows where the round score comes from', () {
    final key = (1, participationId(1).value);
    final reFlightCounts = _cards(
      status: ReFlightStatus.finalized,
      scoredOriginal: true,
      scoredReFlight: true,
      counted: {key: (group: 3, sequence: 2, scoreId: null)},
    );
    expect(_rows(reFlightCounts, 1, prefill: true).first, (1, 'C', true));

    final originalCounts = _cards(
      status: ReFlightStatus.finalized,
      scoredOriginal: true,
      scoredReFlight: true,
      counted: {key: (group: 1, sequence: 1, scoreId: null)},
    );
    expect(_rows(originalCounts, 1, prefill: true).first, (1, 'A', true));
    // A blank card still shows the re-flight group.
    expect(_rows(originalCounts, 1, prefill: false).first, (1, 'C', true));
  });

  test('a non-claimant whose original is higher prints the original', () {
    final data = _cards(
      status: ReFlightStatus.finalized,
      reFlightPilot: 2,
      scoredOriginal: true,
      scoredReFlight: true,
      counted: {
        (1, participationId(2).value): (group: 1, sequence: 1, scoreId: null),
      },
    );
    expect(_rows(data, 2, prefill: true).first, (1, 'A', true));
  });

  test('stale results leave the scored row blank, not another flight', () {
    final data = _cards(
      status: ReFlightStatus.finalized,
      scoredOriginal: true,
      scoredReFlight: true,
      staleRounds: {1},
    );
    expect(_rows(data, 1, prefill: true).first, (1, 'C', false));
    expect(data.unavailableRounds([participationId(1)], [1, 2]), [1]);
    // A blank card is not affected.
    expect(_rows(data, 1, prefill: false).first, (1, 'C', true));
  });

  test('a counted flight from another score revision prints no score', () {
    final data = _cards(
      status: ReFlightStatus.finalized,
      scoredOriginal: true,
      scoredReFlight: true,
      counted: {
        (1, participationId(1).value): (
          group: 1,
          sequence: 1,
          scoreId: Id.create(),
        ),
      },
    );
    expect(_rows(data, 1, prefill: true).first, (1, 'C', false));
    expect(data.unavailableRounds([participationId(1)], [1, 2]), [1]);
  });

  test('a finalized re-flight with no counted flight prints no score', () {
    // Fresh results select nothing while a later re-flight is pending.
    final data = _cards(
      status: ReFlightStatus.finalized,
      scoredOriginal: true,
      scoredReFlight: true,
    );
    expect(_rows(data, 1, prefill: true).first, (1, 'C', false));
    expect(data.unavailableRounds([participationId(1)], [1, 2]), [1]);
    expect(_rows(data, 3, prefill: true), [(1, 'B', false), (2, 'A', false)]);
  });

  test(
    'a round whose results cannot be read is unavailable, not fatal',
    () async {
      final client = ApiClient(
        baseUrl: Uri.parse('http://localhost:8085'),
        httpClient: MockClient((_) async => http.Response('{}', 500)),
      );
      final counted = await PilotCardsData.loadCountedRounds(
        client,
        contestId,
        [1],
      );
      expect(counted.staleRounds, {1});
      expect(counted.flights, isEmpty);
      final data = _cards(
        status: ReFlightStatus.finalized,
        scoredOriginal: true,
        scoredReFlight: true,
        staleRounds: counted.staleRounds,
      );
      expect(_rows(data, 1, prefill: false).first, (1, 'C', true));
      expect(_rows(data, 1, prefill: true).first, (1, 'C', false));
    },
  );

  test('a stalled round-results read gives up after the deadline', () async {
    final client = ApiClient(
      baseUrl: Uri.parse('http://localhost:8085'),
      httpClient: MockClient((_) => Completer<http.Response>().future),
    );
    final counted = await PilotCardsData.loadCountedRounds(client, contestId, [
      1,
      2,
    ], timeout: const Duration(milliseconds: 20));
    expect(counted.staleRounds, {1, 2});
  });

  test('only the failed and the stalled rounds are unavailable', () async {
    final parts = _parts(
      status: ReFlightStatus.finalized,
      scoredOriginal: true,
      scoredReFlight: true,
    );
    // Round 1 counts the re-flight, with the score the cards would print.
    final counting = RoundResults(
      ordinal: 1,
      flights: [
        RoundFlightResult(
          group: 3,
          flightSequence: 2,
          reFlightId: _reFlightId,
          claimed: true,
          result: FlightResult(
            id: Id.create(),
            contestId: contestId,
            scorePlaceholderId: Id.create(),
            officialScoreId: _officialIdOf(parts, parts.again)!,
            contestParticipationId: participationId(1),
            creditedRoundId: _roundOne,
            outcome: FlightOutcome.scored,
            rawPoints: 1000,
            groupScore: 1000,
            isPreliminary: false,
            configRevisionId: Id.create(),
            matrixRevisionId: Id.create(),
            calculationVersion: 'test',
            computedAt: DateTime.utc(2026, 9),
          ),
        ),
      ],
    );
    final late = Completer<http.Response>();
    final client = ApiClient(
      baseUrl: Uri.parse('http://localhost:8085'),
      httpClient: MockClient((request) {
        if (request.url.path.endsWith('/rounds/1')) {
          return Future.value(
            http.Response(
              jsonEncode(counting.toJson()),
              200,
              headers: const {'content-type': 'application/json'},
            ),
          );
        }
        if (request.url.path.endsWith('/rounds/2')) {
          return Future.value(http.Response('{}', 500));
        }
        return late.future;
      }),
    );
    final counted = await PilotCardsData.loadCountedRounds(client, contestId, [
      1,
      2,
      3,
    ], timeout: const Duration(milliseconds: 20));
    expect(counted.staleRounds, {2, 3});
    final data = _assemble(
      parts,
      counted: counted.flights,
      staleRounds: counted.staleRounds,
    );
    final scored = data.rowsOf(participationId(1), prefill: true);
    final blank = data.rowsOf(participationId(1), prefill: false);
    // The successful round prints exactly the counted flight and its score.
    expect(
      (scored.first.round, scored.first.group, scored.first.lane),
      (1, 'C', 1),
    );
    expect(scored.first.score, isNotNull);
    expect(scored.first.scoreUnavailable, isFalse);
    // The other rounds have no re-flight: their rows are unchanged.
    expect(_rows(data, 1, prefill: true).last, (2, 'A', false));
    expect(
      [for (final row in blank) (row.round, row.group, row.lane)],
      [(1, 'C', 1), (2, 'A', 1)],
    );
    // A reply that arrives after the deadline changes nothing.
    final before = _rows(data, 1, prefill: true);
    late.complete(
      http.Response(
        jsonEncode(RoundResults(ordinal: 3).toJson()),
        200,
        headers: const {'content-type': 'application/json'},
      ),
    );
    await Future<void>.delayed(Duration.zero);
    expect(_rows(data, 1, prefill: true), before);
    expect(counted.staleRounds, {2, 3});
  });

  group('the score-omission banner', () {
    // Pilot 1 is in the re-flight whose counted flight is not known; pilot 2
    // is not, so a card of pilot 2 prints its scores.
    final data = _cards(
      status: ReFlightStatus.finalized,
      scoredOriginal: true,
      scoredReFlight: true,
      staleRounds: {1},
    );
    final a = participationId(1);
    final b = participationId(2);

    List<String> leads(List<Id> pilots, List<int> rounds, bool prefill) => [
      for (final banner in unavailableScoreBanners(
        l10n: AppLocalizationsEn(),
        data: data,
        participations: pilots,
        rounds: rounds,
        prefill: prefill,
      ))
        banner.lead,
    ];

    test('covers only the cards and rounds being printed', () {
      expect(leads([b], [1, 2], true), isEmpty);
      expect(leads([a], [1, 2], true), ['Scores not printed for round 1.']);
      expect(leads([a, b], [1, 2], true), ['Scores not printed for round 1.']);
      expect(leads([a], [2], true), isEmpty);
      expect(leads([a], [1, 2], false), isEmpty);
      // Blank cards keep the re-flight assignment either way.
      expect(_rows(data, 1, prefill: false).first, (1, 'C', true));
    });

    test('the helper passes the count and the filtered rounds on', () {
      // Two rounds of one pilot are unavailable.
      final two = PilotCardsData(
        rowsByPilot: const {},
        scoredRowsByPilot: {
          a.value: [
            for (final round in [1, 3])
              CardRow(round: round, group: 'C', scoreUnavailable: true),
          ],
        },
        hasLanes: false,
        motorRestart: false,
        invitations: data.invitations,
      );
      String lead(List<int> rounds) => unavailableScoreBanners(
        l10n: AppLocalizationsDe(),
        data: two,
        participations: [a],
        rounds: rounds,
        prefill: true,
      ).single.lead;
      expect(lead([1, 2, 3]), 'Punkte für die Runden 1, 3 nicht gedruckt.');
      expect(lead([2, 3]), 'Punkte für Runde 3 nicht gedruckt.');
    });

    test('is localized and names every affected round', () {
      final banner = unavailableScoreBanners(
        l10n: AppLocalizationsDe(),
        data: data,
        participations: [a],
        rounds: [1],
        prefill: true,
      ).single;
      expect(banner.lead, 'Punkte für Runde 1 nicht gedruckt.');
      expect(banner.text, AppLocalizationsDe().cardsScoresNotPrintedText);
      expect(
        AppLocalizationsEn().cardsScoresNotPrintedLead(2, '1, 3'),
        'Scores not printed for rounds 1, 3.',
      );
      expect(
        AppLocalizationsDe().cardsScoresNotPrintedLead(2, '1, 3'),
        'Punkte für die Runden 1, 3 nicht gedruckt.',
      );
    });
  });

  test('a cancelled re-flight is ignored', () {
    expect(_rows(_cards(status: ReFlightStatus.cancelled), 1, prefill: false), [
      (1, 'A', false),
      (2, 'A', false),
    ]);
  });

  test('a move re-flight gives one row for the round too', () {
    final data = _cards(type: ReFlightType.moveToGroup);
    expect(_rows(data, 1, prefill: false), [(1, 'C', false), (2, 'A', false)]);
  });
}
