import 'dart:convert';

import 'package:crypto/crypto.dart';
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
      // The slots as the decision left them, to tell which ones the pass that
      // follows changes (best effort: it only widens the public update).
      Map<Id, Id>? before;
      if (publishingEnabled) {
        try {
          before = await _officialsOf(repository, contestId);
        } on Object catch (error, stackTrace) {
          _logger.warning('Reading the slots failed', error, stackTrace);
        }
      }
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
      // Publish for the official scores this request changed, and nothing
      // else: a decision that wrote none (a closed review, a repeat) leaves
      // the public results alone, since the contest-wide projection would
      // otherwise expose a score of another round the update mode withholds.
      // Recovery after a failed publish is #1187.
      if (publishingEnabled) {
        try {
          // The key follows the state being published, not the decision: the
          // pass that follows may accept other submissions, and a retry that
          // finally does so must publish again. A repeat that changes nothing
          // keeps its key, so it publishes once. The token covers every slot's
          // revision, which advances with each stored change whatever its
          // timestamp.
          final token = await _scoreStateToken(repository, contestId);
          final key = 'review-${result.review.id.value}-$token';
          // Under round-completion updates a round decides for itself, and
          // the pass can accept scores in other rounds than the decision's:
          // ask for each round the pass changed until one publishes.
          final assignments = <Id>{
            // The reviewed flight, when the decision itself wrote its score.
            if (!result.replayed && result.officialScore != null)
              result.placeholder.assignmentId,
            // Scores the acceptance pass of this request made official.
            ...await _changedAssignments(repository, contestId, before),
          };
          final tried = <Id>{};
          for (final assignmentId in assignments) {
            // One request per round: a round decides for itself.
            final roundId =
                (await repository.matrixAssignmentRepository.findById(
                  assignmentId,
                ))?.scheduledRoundId;
            if (roundId != null && !tried.add(roundId)) continue;
            final published = await publicUpdates.afterScoreEntry(
              contestId,
              assignmentId: assignmentId,
              entryMutationId: key,
            );
            if (published != null) break;
          }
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

/// A short token of the revisions of every score slot of [contestId]: equal
/// while no score changed, different after any change.
Future<String> _scoreStateToken(Repository repository, Id contestId) async {
  final slots = await repository.scorePlaceholderRepository.listForContest(
    contestId,
  );
  final parts = [for (final slot in slots) '${slot.id.value}:${slot.revision}']
    ..sort();
  return sha1.convert(utf8.encode(parts.join(','))).toString().substring(0, 16);
}

/// The id of the official score now standing on each slot of [contestId], by
/// slot id: what tells a score made official from any other write to a slot
/// (a review opened on it, say).
Future<Map<Id, Id>> _officialsOf(Repository repository, Id contestId) async {
  final slots = await repository.scorePlaceholderRepository.listForContest(
    contestId,
  );
  final current = await repository.officialScoreRepository
      .currentForPlaceholders([for (final slot in slots) slot.id]);
  return {for (final entry in current.entries) entry.key: entry.value.id};
}

/// The assignments whose standing official score is not the one in [before],
/// or none when [before] is unknown.
Future<List<Id>> _changedAssignments(
  Repository repository,
  Id contestId,
  Map<Id, Id>? before,
) async {
  if (before == null) return const [];
  final after = await _officialsOf(repository, contestId);
  final slots = await repository.scorePlaceholderRepository.listForContest(
    contestId,
  );
  return [
    for (final slot in slots)
      if (after[slot.id] != null && after[slot.id] != before[slot.id])
        slot.assignmentId,
  ];
}
