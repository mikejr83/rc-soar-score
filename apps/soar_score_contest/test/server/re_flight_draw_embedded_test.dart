import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:soar_score_api/soar_score_api.dart';
import 'package:soar_score_contest/server/embedded_server.dart';
import 'package:soar_score_contest/services/scoring/re_flight_draw_draft.dart';
import 'package:soar_score_core/soar_score_core.dart' hide Platform;

import '../support/embedded_matrix_support.dart';

/// A draw put together on the page against a real server: the picks the app
/// makes are the ones the server reproduces.
void main() {
  test('the server accepts the draws the page made', () async {
    final tempDir = Directory.systemTemp.createTempSync('soar_score_draw');
    final server = await startEmbeddedServer(
      '${tempDir.path}${Platform.pathSeparator}soar_score.db',
    );
    final client = ApiClient(
      baseUrl: server.baseUrl,
      tokenProvider: () async => server.secret,
    );
    addTearDown(() async {
      client.close();
      await server.close();
      tempDir.deleteSync(recursive: true);
    });
    final contestId = await seedMatrixContest(client);
    final matrix = await client.drawMatrix(
      contestId,
      DrawMatrixRequest(
        id: Id.create(),
        rounds: 1,
        groupsPerRound: 3,
        randomSeed: 42,
      ),
    );
    final source = matrix.assignments.firstWhere((a) => a.group == 1);
    await client.enterScore(
      contestId,
      source.id,
      const EnterScoreRequest(
        clientMutationId: 'draw-score',
        baseScoreRevision: 0,
        components: {
          'time_flown': 540,
          'launch_height': 45,
          'landing': 'points_50',
        },
      ),
    );
    final round = matrix.rounds.single;
    final view = await client.reFlightDrawContext(contestId, round.id);
    final draft = ReFlightDrawDraft(
      seed: 123456,
      recommendedSize: view.recommendedSize,
      maximumSize: view.maximumSize,
      pilots: [for (final p in view.pilots) p.toPilot()],
    );
    draft.grant(source.contestParticipationId, DraftSource.rowMenu);
    // One pilot is drawn and removed again, the next one declines.
    final removed = draft.addRandom()!;
    draft.remove(removed);
    final declined = draft.addRandom()!;
    draft.choose(declined, ReFlightDrawChoice.declines);
    while (!draft.isFull) {
      draft.choose(draft.addRandom()!, ReFlightDrawChoice.accepts);
    }

    final id = Id.create();
    CreateRandomDrawRequest request() => CreateRandomDrawRequest(
      id: id,
      roundId: round.id,
      history: [
        for (final action in draft.history) RandomDrawActionDto.of(action),
      ],
      seed: draft.seed,
      requestedGroupSize: draft.size,
      reason: 'Mid-air',
    );
    final reFlight = await client.createRandomDraw(contestId, request());

    expect(reFlight.status, ReFlightStatus.readyToFly);
    expect(reFlight.flownGroup, round.groupCount + 1);

    // A retry of the same request answers with the group; a changed one, as
    // after a lost response, is refused.
    expect((await client.createRandomDraw(contestId, request())).id, id);
    final accepted = draft.entries.lastWhere(
      (e) => e.choice == ReFlightDrawChoice.accepts,
    );
    draft.choose(accepted.participationId, ReFlightDrawChoice.granted);
    await expectLater(
      client.createRandomDraw(contestId, request()),
      throwsA(
        isA<ApiHttpError>()
            .having((e) => e.statusCode, 'status', 409)
            .having((e) => e.error?.code, 'code', 'already_created'),
      ),
    );
  });
}
