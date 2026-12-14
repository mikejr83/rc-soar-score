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
/// followed by the recalculation and the public update of the contest's mode,
/// as after a director's score entry; a failure of either never fails the
/// decision. Refusals: 404 for an unknown review, 409 `review_decided` (decided
/// another way), `review_stale` (the score moved since the request: only
/// `supersede`), `score_locked`, `group_locked`, `round_locked`,
/// `contest_locked`, `scoring_not_available`, `promotion_pending`.
///
/// Decisions are made on the hosted service only: the decision route answers
/// 409 `backend_only` on an installation.
void addDirectorReviewRoutes(
  Router router,
  Repository repository, {
  bool publishingEnabled = false,
  RecalculationService? recalculation,
}) {
  final reviews = DirectorReviewService(repository);
  final recalculationService =
      recalculation ?? RecalculationService.automatic(repository);
  final publicUpdates = PublicUpdateService(repository);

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
      if (publishingEnabled) {
        // The key follows the state being published, not the decision: the
        // pass that follows may accept other submissions, and a retry that
        // finally does so must publish again. A repeat that changes nothing
        // keeps its key, so it publishes once.
        final latest = (await repository.officialScoreRepository
            .latestSetAtForContests({contestId}))[contestId];
        try {
          await publicUpdates.afterScoreEntry(
            contestId,
            assignmentId: result.placeholder.assignmentId,
            entryMutationId:
                'review-${result.review.id.value}-'
                '${latest?.microsecondsSinceEpoch ?? 0}',
          );
        } on Object catch (error, stackTrace) {
          _logger.warning(
            'Public update after a review decision failed; the last '
            'projection stays public',
            error,
            stackTrace,
          );
        }
      }
    }
    return jsonResponse(
      DecideReviewResponse.from(result).toJson(),
      statusCode: result.replayed ? 200 : 201,
    );
  });
}
