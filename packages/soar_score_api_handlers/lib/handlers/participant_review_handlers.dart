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

final _logger = Logger('ParticipantReviews');

/// The pilot's score review requests, added to the guest-session router of
/// the participant routes (`/api/v1/self-scoring`). A helper uses the same
/// routes under `/pilots/{participationId}`.
///
/// - `GET /rounds/{round}/review` answers where the review of the flight
///   stands (a [ParticipantReviewDto]): the score that stands, the latest
///   request on it and, when no request can be made, the reason. Nothing is
///   written. `?flight=` names a re-flight.
/// - `POST /rounds/{round}/review` asks the director to review the score
///   (201 with a [RequestParticipantReviewResponse]). The pilot, the slot and
///   the requester come from the session, never from the body. A repeat of
///   the same `client_mutation_id` answers the first request (200). A refusal
///   is a [ParticipantErrorDto] as the bare body: `validation_failed` (400,
///   with the fields), `no_change` (400), `score_changed` (409) and
///   `mutation_conflict` (409), or a 409 state error from
///   [ParticipantReviewCodes]: `review_requests_disabled`, `review_closed`,
///   `review_already_open`, `review_not_available`, `contest_locked`.
///   A locked score, group or round does not refuse a request.
///
/// A request changes no score and publishes nothing: it only holds the slot
/// (`InReview`), so automatic acceptance skips that one score until the
/// director decides.
void addParticipantReviewRoutes(
  Router router,
  Repository repository, {
  DateTime Function()? clock,
}) {
  final reviews = ReviewService(repository, clock: clock);

  router.get('/rounds/<round>/review', (Request request, String round) async {
    final principal = requireParticipant(request);
    final roundNumber = _roundOf(round);
    final flight = _flightOf(request);
    final state = await reviews.state(
      principal.access,
      roundNumber,
      flight: flight,
    );
    final tasks = await ParticipantRoundTasks.load(
      repository,
      principal.access.contestId,
    );
    return _json(_stateDto(state, tasks).toJson(), 200);
  });

  router.post('/rounds/<round>/review', (Request request, String round) async {
    final principal = requireParticipant(request);
    final roundNumber = _roundOf(round);
    final body = await readJsonBody(
      request,
      RequestParticipantReviewRequest.fromJson,
    );
    try {
      final result = await reviews.request(
        principal.access,
        roundNumber,
        clientMutationId: body.clientMutationId,
        baseScoreRevision: body.baseScoreRevision,
        components: body.components,
        message: body.message,
        flight: body.flight,
      );
      return _json(
        RequestParticipantReviewResponse(review: _reviewDto(result.review))
            .toJson(),
        result.replayed ? 200 : 201,
      );
    } on ParticipantSubmissionRefusal catch (refusal) {
      final requestId = requestIdOf(request);
      _logger.warning(
        '${refusal.statusCode} on review request '
        'code=${refusal.code} request=$requestId',
      );
      return _json(
        ParticipantErrorDto(
          code: refusal.code,
          message: refusal.message,
          requestId: requestId,
          fieldErrors: [
            for (final e in refusal.fieldErrors)
              FieldErrorDto(field: e.field, code: e.code),
          ],
        ).toJson(),
        refusal.statusCode,
      );
    }
  });
}

int _roundOf(String round) {
  final number = int.tryParse(round);
  if (number == null || number < 1) {
    throw ArgumentError('the round must be a positive whole number');
  }
  return number;
}

int? _flightOf(Request request) {
  final values = request.url.queryParametersAll['flight'] ?? const [];
  if (values.isEmpty) return null;
  final sequence = values.length == 1 ? int.tryParse(values.single) : null;
  if (sequence == null || sequence < 1) {
    throw ArgumentError('the flight must be a positive whole number');
  }
  return sequence;
}

ParticipantReviewDto _stateDto(
  ParticipantReviewState state,
  ParticipantRoundTasks tasks,
) => ParticipantReviewDto(
  task: tasks.forRound(state.round),
  round: state.round,
  scoreRevision: state.scoreRevision,
  components: state.components,
  available: state.available,
  unavailableCode: state.unavailableCode,
  locked: state.locked,
  review: state.review == null ? null : _reviewDto(state.review!),
);

ParticipantReviewRequestDto _reviewDto(ReviewRequest review) =>
    ParticipantReviewRequestDto(
      id: review.id.value,
      status: switch (review.state) {
        ReviewRequestState.submitted => ParticipantReviewStatus.submitted,
        ReviewRequestState.underReview => ParticipantReviewStatus.underReview,
        ReviewRequestState.approved => ParticipantReviewStatus.approved,
        ReviewRequestState.rejected => ParticipantReviewStatus.rejected,
        ReviewRequestState.superseded => ParticipantReviewStatus.superseded,
      },
      components: review.proposedComponents,
      message: review.participantMessage,
      baseScoreRevision: review.baseScoreRevision,
      requestedBy: reviewRequesterLabel(review.requesterKind),
      requestedAt: review.requestedAt,
      decidedAt: review.decisionTime,
      // Only a rejection's explanation is for the participant; the text of a
      // superseded or approved request is the director's own bookkeeping.
      decisionMessage: review.state == ReviewRequestState.rejected
          ? review.decisionMessage
          : null,
    );

Response _json(Map<String, Object?> body, int status) => jsonResponse(
  body,
  statusCode: status,
).change(headers: {'cache-control': 'no-store'});
