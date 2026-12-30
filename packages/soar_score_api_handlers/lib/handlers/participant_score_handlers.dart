import 'package:logging/logging.dart';
import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';
import 'package:soar_score_api/soar_score_api.dart';
import 'package:soar_score_core/soar_score_core.dart';

import '../auth/participant_principal.dart';
import '../middleware/request_id.dart';
import 'health_handler.dart';
import 'participant_tasks.dart';
import 'request_body.dart';

final _logger = Logger('ParticipantScores');

/// The pilot's score submission, added to the guest-session router of the
/// participant routes (`/api/v1/self-scoring`):
///
/// - `POST /rounds/{round}/scores` stores the preliminary score the pilot of the session
///   enters for one of their own rounds (a re-flight is named by `flight`) (201 with a
///   [SubmitParticipantScoreResponse]). The pilot and the slot come from the
///   session, never from the body. A repeat of the same `client_mutation_id`
///   answers the first acceptance (200). A refusal answers a
///   [ParticipantErrorDto] as the bare body: `score_already_submitted` (409,
///   with the accepted score), `validation_failed` (400, with the fields),
///   `stale_matrix`, `out_of_order`, `task_changed` (the round's task is not
///   the one the times were entered for; `current_task` names it),
///   `task_not_set`, `flight_replaced` (a claimed re-flight replaces the
///   flight) and `mutation_conflict` (409). A closed
///   or locked contest is 409 `scoring_closed` / `contest_locked`.
///
/// The score is preliminary: an attempt and a `Submitted` slot, no official
/// score, so the official results and the public projection are unchanged
/// and nothing is recalculated or published. The exception is a contest that
/// accepts scores on its own ("Scores become official"): a submission that
/// completes its round or group makes it and the waiting ones official, and the
/// results are recalculated, all in the same transaction as the submission.
void addParticipantScoreRoutes(
  Router router,
  Repository repository, {
  DateTime Function()? clock,
}) {
  final scores = ScoresService(repository, clock: clock);

  router.post('/rounds/<round>/scores', (Request request, String round) async {
    final principal = requireParticipant(request);
    final roundNumber = int.tryParse(round);
    if (roundNumber == null || roundNumber < 1) {
      throw ArgumentError('the round must be a positive whole number');
    }
    final body = await readJsonBody(
      request,
      SubmitParticipantScoreRequest.fromJson,
    );
    final requestId = requestIdOf(request);
    try {
      final stored = await scores.submitParticipantScore(
        principal.access,
        roundNumber,
        clientMutationId: body.clientMutationId,
        matrixRevision: body.matrixRevision,
        components: body.components,
        sourceDevice: _sourceDevice(request),
        flight: body.flight,
        taskCode: body.taskCode,
      );
      final name = await _pilotName(repository, principal);
      return _json(
        SubmitParticipantScoreResponse(
          score: _scoreDto(stored, name),
          nextOperation: 'view_results',
          nextRound: stored.nextRound,
        ).toJson(),
        stored.replayed ? 200 : 201,
      );
    } on ParticipantSubmissionRefusal catch (refusal) {
      final accepted = refusal.accepted;
      _logger.warning(
        '${refusal.statusCode} on participant score submission '
        'code=${refusal.code} request=$requestId',
      );
      return _json(
        ParticipantErrorDto(
          code: refusal.code,
          message: refusal.message,
          requestId: requestId,
          acceptedScore: accepted == null
              ? null
              : _scoreDto(accepted, await _pilotName(repository, principal)),
          nextOperation: accepted == null ? null : 'view_results',
          fieldErrors: [
            for (final e in refusal.fieldErrors)
              FieldErrorDto(field: e.field, code: e.code),
          ],
          currentTask: participantTask(refusal.currentTaskCode),
        ).toJson(),
        refusal.statusCode,
      );
    }
  });
}

String? _sourceDevice(Request request) {
  final agent = request.headers['user-agent']?.trim();
  if (agent == null || agent.isEmpty) return null;
  return agent.length <= 200 ? agent : agent.substring(0, 200);
}

Future<String> _pilotName(
  Repository repository,
  ParticipantPrincipal principal,
) async {
  final profile = await repository.participantProfileRepository.findById(
    principal.access.participation.participantProfileId,
  );
  return [profile?.firstName, profile?.lastName].whereType<String>().join(' ');
}

ParticipantScoreDto _scoreDto(ParticipantSubmission stored, String pilotName) {
  final byPilot = stored.authority == Authority.participant;
  final byHelper = stored.authority == Authority.helper;
  return ParticipantScoreDto(
    assignmentId: stored.assignmentId,
    round: stored.round,
    // The pilot's own score is the preliminary "submitted" one; once the
    // director entered or corrected it, or the contest accepted it on its
    // own, it is "official".
    state: (byPilot || byHelper) && !stored.isOfficial
        ? ParticipantScoreState.submitted
        : ParticipantScoreState.official,
    revision: stored.revision,
    components: stored.components,
    // A helper is named by role, as everywhere else the pilot sees it.
    enteredBy: byPilot
        ? pilotName
        : byHelper
        ? 'Helper'
        : 'Director',
    enteredAt: stored.enteredAt,
    flightScore: stored.calculated.rawScore,
    rawScore: stored.calculated.rawScore,
    attempts: stored.taskCode == null
        ? null
        : participantAttempts(stored.calculated.attempts),
  );
}

Response _json(Map<String, Object?> body, int status) => jsonResponse(
  body,
  statusCode: status,
).change(headers: {'cache-control': 'no-store'});
