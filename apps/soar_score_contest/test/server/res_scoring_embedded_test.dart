import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:soar_score_api/soar_score_api.dart';
import 'package:soar_score_contest/server/embedded_server.dart';
import 'package:soar_score_contest/services/scoring/score_entry_settings.dart';
import 'package:soar_score_contest/services/scoring/score_row_draft.dart';
import 'package:soar_score_core/soar_score_core.dart';

/// One pilot of a worked example: what the director does on the form, and the
/// group score the rules document works out.
typedef _Flight = ({void Function(ScoreRowDraft form) enter, double score});

/// The worked examples of plan/business-requirements/disciplines/f3l.md and
/// f5l.md, typed in the score form and stored by the real server.
void main() {
  late Directory tempDir;
  late EmbeddedServer server;
  late ApiClient client;

  setUp(() async {
    tempDir = Directory.systemTemp.createTempSync('soar_score_res');
    server = await startEmbeddedServer('${tempDir.path}/soar_score.db');
    client = ApiClient(
      baseUrl: server.baseUrl,
      tokenProvider: () async => server.secret,
    );
  });

  tearDown(() async {
    client.close();
    await server.close();
    tempDir.deleteSync(recursive: true);
  });

  /// A running contest of [pilots] pilots in one group of one round.
  Future<(Id, List<MatrixAssignment>)> contestOf(Id profile, int pilots) async {
    final contestId = Id.create();
    await client.createContest(
      CreateContestRequest(
        id: contestId,
        name: 'RES Open',
        startDateTime: DateTime.utc(2026, 10, 17, 14),
        endDateTime: DateTime.utc(2026, 10, 18, 22),
        timezone: 'America/Denver',
      ),
    );
    await client.saveConfiguration(
      contestId,
      SaveConfigurationRequest(
        baseRevisionNumber: 0,
        disciplineProfileId: profile,
        config: ContestConfig(core: const {}, discipline: const {}),
        landingTableId: SystemLandingTables.resStandardId,
      ),
    );
    for (var n = 1; n <= pilots; n++) {
      final participant = await client.createParticipant(
        CreateParticipantRequest(
          id: Id.create(),
          firstName: 'Pilot$n',
          lastName: 'Test',
        ),
      );
      await client.addParticipation(
        contestId,
        AddParticipationRequest(
          id: Id.create(),
          participantProfileId: participant.id,
        ),
      );
    }
    final drawn = await client.drawMatrix(
      contestId,
      DrawMatrixRequest(id: Id.create(), rounds: 1, groupsPerRound: 1),
    );
    return (contestId, drawn.assignments);
  }

  void Function(ScoreRowDraft) fly(String time, int points) =>
      (form) => form
        ..setTime(time)
        ..setLanding('points_$points');

  for (final (type, profile, flights) in <(DisciplineType, Id, List<_Flight>)>[
    (
      DisciplineType.f3l,
      SystemDisciplineProfiles.f3lId,
      [
        (enter: fly('5:55', 96), score: 993),
        (enter: fly('6:04', 100), score: 1000),
        (enter: fly('6:00', 85), score: 991),
        (
          enter: (form) => form
            ..setTime('5:00')
            ..setLateLanding(true),
          score: 739,
        ),
        (enter: fly('7:30', 90), score: 776),
        (enter: (form) => form.setOutOfBounds(true), score: 0),
        (enter: (form) => form.setOverThirty(true), score: 0),
      ],
    ),
    (
      DisciplineType.f5l,
      SystemDisciplineProfiles.f5lId,
      [
        (enter: fly('6:30', 99), score: 1000),
        (enter: fly('6:37', 91), score: 975),
        (enter: fly('6:12', 100), score: 960),
        (enter: (form) => form.setLimiterInvalid(true), score: 0),
      ],
    ),
  ]) {
    test('the ${type.name.toUpperCase()} worked examples', () async {
      final (contestId, slots) = await contestOf(profile, flights.length);
      final settings = ScoreEntrySettings.fromDiscipline(
        const {},
        disciplineType: type,
      );
      for (final (i, flight) in flights.indexed) {
        final form = ScoreRowDraft(settings: settings);
        flight.enter(form);
        expect(form.problems, isEmpty);
        await client.enterScore(
          contestId,
          slots[i].id,
          EnterScoreRequest(
            clientMutationId: Id.create().value,
            baseScoreRevision: 0,
            components: form.components,
          ),
        );
      }

      final results = await client.roundResults(contestId, 1);
      final scores = {
        for (final f in results.flights)
          f.result.contestParticipationId: f.result.groupScore,
      };
      expect(
        [for (final slot in slots) scores[slot.contestParticipationId]],
        [for (final flight in flights) flight.score],
      );
    });
  }
}
