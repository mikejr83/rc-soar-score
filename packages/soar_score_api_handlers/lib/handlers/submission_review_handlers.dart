import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';
import 'package:soar_score_api/soar_score_api.dart';
import 'package:soar_score_api_handlers/auth/principal.dart';
import 'package:soar_score_api_handlers/handlers/contest_authorization.dart';
import 'package:soar_score_api_handlers/handlers/health_handler.dart';
import 'package:soar_score_core/soar_score_core.dart';

/// The director's view of participant submissions (#792, #1128), inside
/// `/api/v1`:
///
/// - `GET /contests/{id}/submissions/waiting` lists the pilot submissions
///   still waiting for the director: who entered each, for whom, when and
///   from which device ([WaitingSubmissionsDto]);
/// - `GET /contests/{id}/submissions/conflicts` lists the submissions that
///   lost to the director's official score and were kept, with both values,
///   who made each and when ([SubmissionConflictsDto]). `?pending=true`
///   leaves out the acknowledged ones;
/// - `POST /contests/{id}/submissions/conflicts/{conflictId}/acknowledge`
///   marks one reviewed ([SubmissionConflictDto]). The record is kept and
///   audited; repeating the request changes nothing. A record that is not a
///   kept submission is 409 `not_acknowledgeable`.
///
/// All need the contest's director. A kept submission never replaces the
/// director's score. Conflict records exist on the hosted service only; an
/// installation that does not sync answers 409 `backend_only` for them.
void addSubmissionReviewRoutes(
  Router router,
  Repository repository,
  SyncAcceptorService acceptor,
) {
  final review = SubmissionReview(repository);

  router.get('/contests/<id>/submissions/waiting', (
    Request request,
    String id,
  ) async {
    final contestId = Id.parse(id);
    await requireContestDirector(request, repository, contestId);
    final waiting = await review.waiting(contestId);
    return jsonResponse(
      WaitingSubmissionsDto(
        contestId: contestId,
        submissions: waiting.map(WaitingSubmissionDto.from).toList(),
      ).toJson(),
    );
  });

  router.get('/contests/<id>/submissions/conflicts', (
    Request request,
    String id,
  ) async {
    final principal = requirePrincipal(request);
    final contestId = Id.parse(id);
    await requireContestDirector(request, repository, contestId);
    final conflicts = await acceptor.submissionConflicts(
      accountId: principal.accountId,
      contestId: contestId,
      pendingOnly: request.url.queryParameters['pending'] == 'true',
    );
    return jsonResponse(
      SubmissionConflictsDto(
        contestId: contestId,
        conflicts: conflicts.map(SubmissionConflictDto.from).toList(),
      ).toJson(),
    );
  });

  router.post('/contests/<id>/submissions/conflicts/<conflictId>/acknowledge', (
    Request request,
    String id,
    String conflictId,
  ) async {
    final principal = requirePrincipal(request);
    final contestId = Id.parse(id);
    await requireContestDirector(request, repository, contestId);
    final target = Id.parse(conflictId);
    await acceptor.acknowledgeConflict(
      accountId: principal.accountId,
      contestId: contestId,
      conflictId: target,
    );
    final all = await acceptor.submissionConflicts(
      accountId: principal.accountId,
      contestId: contestId,
    );
    final updated = all.firstWhere((c) => c.record.id == target);
    return jsonResponse(SubmissionConflictDto.from(updated).toJson());
  });
}
