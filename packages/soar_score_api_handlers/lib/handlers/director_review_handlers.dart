import 'package:logging/logging.dart';
import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';
import 'package:soar_score_api/soar_score_api.dart';
import 'package:soar_score_api_handlers/auth/principal.dart';
import 'package:soar_score_api_handlers/handlers/contest_authorization.dart';
import 'package:soar_score_api_handlers/handlers/health_handler.dart';
import 'package:soar_score_api_handlers/handlers/request_body.dart';
import 'package:soar_score_api_handlers/handlers/write_metadata.dart';
import 'package:soar_score_core/soar_score_core.dart';

final _logger = Logger('DirectorReviews');

/// The director's side of score review requests, inside `/api/v1`:
///
/// - `GET /contests/{id}/reviews` lists the open requests, by round, group and
///   pilot, each with the proposed and the current score
///   ([DirectorReviewsDto]);
/// - `POST /contests/{id}/reviews/{reviewId}/decision` decides one
///   ([DecideReviewRequest]: `approve`, `reject` or `supersede`, with an
///   optional message) and answers a [DecideReviewResponse] (201, or 200 for a
///   repeat of the same decision).
///
/// Both need the contest's director. A decision that changes a score is
/// followed by the recalculation and the public update of the contest's mode
/// (the pending marker, see `PublicUpdateService.recoverPending`), as after a
/// director's score entry; a failure of either never fails the decision, and
/// a failed public update is retried by the next write or a repeat of the
/// decision. Refusals: 404 for an unknown review, 409 `review_decided` (decided
/// another way), `review_stale` (the score moved since the request: only
/// `supersede`), `score_locked`, `group_locked`, `round_locked` (approve only;
/// reject and supersede work on a locked score), `contest_locked`, `scoring_not_available`, `promotion_pending`.
///
/// Decisions are made on the hosted service only: the decision route answers
/// 409 `backend_only` on an installation.
void addDirectorReviewRoutes(
  Router router,
  Repository repository, {
  bool publishingEnabled = false,
  RecalculationService? recalculation,
  PublicUpdateService? publicUpdates,
}) {
  final reviews = DirectorReviewService(repository);
  final recalculationService =
      recalculation ?? RecalculationService.automatic(repository);
  final updates = publicUpdates ?? PublicUpdateService(repository);

  router.get('/contests/<id>/reviews', (Request request, String id) async {
    final contestId = Id.parse(id);
    await requireContestDirector(request, repository, contestId);
    final open = await reviews.listOpen(contestId);
    return jsonResponse(
      DirectorReviewsDto(
        contestId: contestId,
        reviews: open.map(DirectorReviewDto.from).toList(),
      ).toJson(),
    );
  });

  router.post('/contests/<id>/reviews/<reviewId>/decision', (
    Request request,
    String id,
    String reviewId,
  ) async {
    final principal = requirePrincipal(request);
    final contestId = Id.parse(id);
    await requireContestDirector(request, repository, contestId);
    // A decision is made on the hosted service: an installation (the
    // embedded Windows server) has no link tables, so this answers 409
    // `backend_only` there, and a decision made offline can never conflict
    // with the hosted one on the next sync.
    await repository.participantAccountLinkRepository.findById(Id.create());
    final body = await readJsonBody(request, DecideReviewRequest.fromJson);
    _logger.fine('Deciding review $reviewId of contest $id: ${body.decision}');
    final result = await reviews.decide(
      contestId,
      Id.parse(reviewId),
      body.decision,
      message: body.message,
      actorId: principal.accountId,
      metadata: writeMetadata(principal),
    );
    // Superseding releases a submission the review held, which automatic
    // officialization may now accept, so it runs the pass too.
    final releases = body.decision == ReviewDecisionOutcome.supersede;
    if (result.changedScore || releases) {
      // A replay finishes what a request that stopped after the decision may
      // have missed.
      final warning = await recalculationService.recalculateAfterEntry(
        contestId,
      );
      if (warning != null) {
        _logger.info(
          'Recalculation warning after deciding review $reviewId: $warning',
        );
      }
    }
    // The public update: the decision (and the acceptance pass after it)
    // marked the rounds whose official scores changed, in the transaction
    // that wrote them, and a publish clears what it showed. Recovering the
    // marker publishes the rounds the update mode allows, whichever request
    // made them pending, and publishes nothing when none is: a repeat that
    // changed nothing leaves the public results alone, and one that follows
    // a failed publish finishes it (#1187).
    String? publicUpdateWarning;
    if (publishingEnabled) {
      try {
        await updates.recoverPending(
          contestId,
          retryKey: 'review-${result.review.id.value}',
        );
      } on Object catch (error, stackTrace) {
        _logger.warning(
          'Public update after a review decision failed; the last '
          'projection stays public and the update stays pending',
          error,
          stackTrace,
        );
        publicUpdateWarning = PublicUpdateService.pendingWarning;
      }
    }
    return jsonResponse(
      DecideReviewResponse.from(
        result,
        publicUpdateWarning: publicUpdateWarning,
      ).toJson(),
      statusCode: result.replayed ? 200 : 201,
    );
  });
}
