import 'package:logging/logging.dart';
import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';
import 'package:soar_score_api/soar_score_api.dart';
import 'package:soar_score_api_handlers/auth/principal.dart';
import 'package:soar_score_api_handlers/draw/isolate_draw_runner.dart';
import 'package:soar_score_api_handlers/handlers/contest_authorization.dart';
import 'package:soar_score_api_handlers/handlers/health_handler.dart';
import 'package:soar_score_api_handlers/handlers/request_body.dart';
import 'package:soar_score_api_handlers/handlers/write_metadata.dart';
import 'package:soar_score_api_handlers/middleware/request_limits.dart';
import 'package:soar_score_core/soar_score_core.dart';

/// The flight matrix routes (all inside `/api/v1`):
///
/// - `GET /contests/{id}/matrix` is the current matrix: the latest finalized
///   revision with its rounds, groups and assignments, empty before the first
///   draw;
/// - `GET /contests/{id}/matrix/revisions` lists every matrix revision,
///   newest first, and `GET /contests/{id}/matrix/revisions/{revisionId}`
///   reads one of them back with its rounds, groups and the original
///   assignments, so history can be shown read-only;
/// - `POST /contests/{id}/matrix/draws` draws and finalizes the first matrix,
///   which moves a `Configuring` contest to `Ready` and numbers the
///   participants;
/// - `GET /contests/{id}/matrix/draws/{drawId}` says how far a draw has come
///   (404 when the server does not know it), and `DELETE` on the same path
///   cancels it, which fails the draw request with 409 `draw_cancelled` and
///   changes nothing; {drawId} is the `id` of the draw's request and must belong to the contest in the path (404 otherwise);
/// - `POST /contests/{id}/matrix/assignments/{assignmentId}/moves` moves a
///   pilot to another group, lane or round, resetting a score already
///   entered for the old slot;
/// - `POST /contests/{id}/matrix/late-adds` places a pilot who joined after
///   the draw, or who is making up a missed round, in a group with an open
///   spot;
/// - `POST /contests/{id}/matrix/late-placements` puts a pilot who joined
///   after the draw in the last group that can take them in every round, with
///   a zero score in rounds that are already fully scored;
/// - `POST /contests/{id}/matrix/redraws` adds rounds to the matrix or draws
///   its unscored tail again, as a new matrix revision.
///
/// Draws run on an isolate of their own ([drawRunner], an
/// [IsolateDrawRunner] unless given), so a long draw never stops the server
/// from answering.
///
/// The handlers only translate between HTTP and [MatrixService].
void addMatrixRoutes(
  Router router,
  Repository repository, {
  DrawRunner drawRunner = const IsolateDrawRunner(),
  RecalculationService? recalculation,
  PromotionIntentPolicy? promotionIntents,
  bool publishingEnabled = false,
}) {
  final jobs = DrawJobs();
  // A draw or redraw (a preview included) is the costliest request a director
  // makes; this stops one account from queueing them back to back.
  final drawLimiter = RequestRateLimiter(maxRequests: 20);
  final service = MatrixService(repository, runner: drawRunner, jobs: jobs);
  final moves = AssignmentMoveService(repository);
  final lateAdds = LateAddService(repository);
  final placements = LatePlacementService(repository);
  final recalculationService =
      recalculation ?? RecalculationService.automatic(repository);
  final redraws = MatrixRedrawService(
    repository,
    runner: drawRunner,
    jobs: jobs,
  );

  router.get('/contests/<id>/matrix', (Request request, String id) async {
    final contestId = Id.parse(id);
    await requireContestDirector(request, repository, contestId);
    final matrix = await service.current(contestId);
    return jsonResponse(matrix.toJson());
  });

  router.get('/contests/<id>/matrix/revisions', (
    Request request,
    String id,
  ) async {
    final contestId = Id.parse(id);
    await requireContestDirector(request, repository, contestId);
    final revisions = await service.revisions(contestId);
    return jsonResponse(<String, dynamic>{
      'revisions': [
        for (final revision in revisions)
          MatrixRevisionSummary.of(revision).toJson(),
      ],
    });
  });

  router.get('/contests/<id>/matrix/revisions/<revisionId>', (
    Request request,
    String id,
    String revisionId,
  ) async {
    final contestId = Id.parse(id);
    await requireContestDirector(request, repository, contestId);
    final matrix = await service.revision(contestId, Id.parse(revisionId));
    return jsonResponse(matrix.toJson());
  });

  router.post('/contests/<id>/matrix/draws', (
    Request request,
    String id,
  ) async {
    final principal = requirePrincipal(request);
    final contestId = Id.parse(id);
    await requireContestDirector(request, repository, contestId);
    drawLimiter.check(principal.accountId.toString());
    final body = await readJsonBody(request, DrawMatrixRequest.fromJson);

    final matrix = await service.drawFirst(
      contestId,
      id: body.id,
      rounds: body.rounds,
      groupsPerRound: body.groupsPerRound,
      randomSeed: body.randomSeed,
      attemptsPerRound:
          body.attemptsPerRound ?? BasicDraw.defaultAttemptsPerRound,
      seedCount: body.seedCount ?? DrawEngine.defaultSeedCount,
      actorId: principal.accountId,
      metadata: writeMetadata(principal),
    );
    return jsonResponse(matrix.toJson(), statusCode: 201);
  });

  router.get('/contests/<id>/matrix/draws/<drawId>', (
    Request request,
    String id,
    String drawId,
  ) async {
    final contestId = Id.parse(id);
    await requireContestDirector(request, repository, contestId);
    final status = jobs.status(contestId, Id.parse(drawId));
    if (status == null) {
      throw EntityNotFoundError(entityType: 'Draw', entityId: Id.parse(drawId));
    }
    return jsonResponse(DrawStatusDto.of(status).toJson());
  });

  router.delete('/contests/<id>/matrix/draws/<drawId>', (
    Request request,
    String id,
    String drawId,
  ) async {
    final contestId = Id.parse(id);
    await requireContestDirector(request, repository, contestId);
    final status = jobs.cancel(contestId, Id.parse(drawId));
    if (status == null) {
      throw EntityNotFoundError(entityType: 'Draw', entityId: Id.parse(drawId));
    }
    return jsonResponse(DrawStatusDto.of(status).toJson());
  });

  router.get(
    '/contests/<id>/matrix/assignments/<assignmentId>/pending-score-writes',
    (Request request, String id, String assignmentId) async {
      final contestId = Id.parse(id);
      await requireContestDirector(request, repository, contestId);
      return repository.officialScoreRepository.withContestGate(
        contestId,
        () async {
          final assignment = await repository.matrixAssignmentRepository
              .findById(Id.parse(assignmentId));
          if (assignment == null || assignment.contestId != contestId) {
            throw EntityNotFoundError(
              entityType: 'MatrixAssignment',
              entityId: Id.parse(assignmentId),
            );
          }
          final placeholder = await repository.scorePlaceholderRepository
              .findForAssignment(assignment.id);
          if (placeholder == null) {
            throw EntityNotFoundError(
              entityType: 'ScorePlaceholder',
              entityId: assignment.id,
            );
          }
          final attempts = await repository.scoreAttemptRepository
              .listForPlaceholder(placeholder.id);
          final officials = await repository.officialScoreRepository
              .listForPlaceholder(placeholder.id);
          final pending = <String>[
            for (final attempt in attempts)
              if (attempt.baseScoreRevision >= placeholder.scoreRevision)
                'attempt:${attempt.id.value}',
            for (final score in officials)
              if (score.scoreRevision > placeholder.scoreRevision)
                'official:${score.id.value}',
          ]..sort();
          return jsonResponse({
            'score_revision': placeholder.scoreRevision,
            'pending_score_write_ids': pending,
          });
        },
      );
    },
  );

  router.post('/contests/<id>/matrix/assignments/<assignmentId>/moves', (
    Request request,
    String id,
    String assignmentId,
  ) async {
    final principal = requirePrincipal(request);
    final contestId = Id.parse(id);
    await requireContestDirector(request, repository, contestId);
    final body = await readJsonBody(request, MoveAssignmentRequest.fromJson);

    if (body.expectedScoreRevision != null &&
        await (promotionIntents ?? const NoPromotionIntents()).queuesPromotions(
          contestId,
        )) {
      await repository.officialScoreRepository.withContestGate(
        contestId,
        () async {
          final sourceId = Id.parse(assignmentId);
          final slot = await repository.scorePlaceholderRepository
              .findForAssignment(sourceId);
          if (slot == null ||
              slot.contestId != contestId ||
              slot.scoreRevision != body.expectedScoreRevision ||
              slot.state == ScorePlaceholderState.notEntered) {
            throw ContestStateError(
              'stale_revision',
              'The score changed. Refresh and discard it again.',
            );
          }
          await repository.promotionIntentRepository.queueDiscard(
            contestId: contestId,
            assignmentId: sourceId,
            replacementAssignmentId: body.id,
            expectedScoreRevision: body.expectedScoreRevision!,
            cancelPendingScoreWriteIds: body.cancelPendingScoreWriteIds,
            recoveryConflictId: body.recoveryConflictId,
            metadata: writeMetadata(principal),
          );
        },
      );
      return jsonResponse({'queued': true}, statusCode: 202);
    }

    final matrix = await moves.move(
      contestId,
      Id.parse(assignmentId),
      id: body.id,
      scheduledRoundId: body.scheduledRoundId,
      group: body.group,
      lane: body.lane,
      reason: body.reason,
      overrideLocks: body.overrideLocks,
      expectedScoreRevision: body.expectedScoreRevision,
      cancelPendingScoreWriteIds: body.cancelPendingScoreWriteIds,
      actorId: principal.accountId,
      metadata: writeMetadata(principal),
    );
    // A move can complete the group it leaves (or the round it joins), so
    // the contest's automatic officialization runs; a failure is logged and
    // leaves everything stored, as after a redraw.
    await recalculationService.recalculateAfterEntry(
      contestId,
      cause: 'an assignment move',
    );
    if (body.expectedScoreRevision != null) {
      if (publishingEnabled) {
        try {
          // The move's commit left the public results behind (#1193).
          await repository.publicationPendingRepository.markForAssignment(
            Id.parse(assignmentId),
            DateTime.now(),
          );
          await PublicUpdateService(repository).afterSync(
            contestId,
            entityTypes: {discardReceiptEntityType},
            exchangeMutationId: 'discard-${body.id.value}',
          );
        } on Object catch (error, stackTrace) {
          Logger('Matrix').warning(
            'Public update after discard failed; the discard is stored',
            error,
            stackTrace,
          );
        }
      }
      return jsonResponse({'queued': false}, statusCode: 201);
    }
    return jsonResponse(matrix.toJson(), statusCode: 201);
  });

  router.post('/contests/<id>/matrix/late-adds', (
    Request request,
    String id,
  ) async {
    final principal = requirePrincipal(request);
    final contestId = Id.parse(id);
    await requireContestDirector(request, repository, contestId);
    final body = await readJsonBody(request, LateAddRequest.fromJson);

    final matrix = await lateAdds.add(
      contestId,
      id: body.id,
      participationId: body.contestParticipationId,
      scheduledRoundId: body.scheduledRoundId,
      creditedRoundId: body.creditedRoundId,
      group: body.group,
      lane: body.lane,
      reason: body.reason,
      actorId: principal.accountId,
      metadata: writeMetadata(principal),
    );
    await recalculationService.recalculateAfterEntry(
      contestId,
      cause: 'a late add',
    );
    return jsonResponse(matrix.toJson(), statusCode: 201);
  });

  router.post('/contests/<id>/matrix/late-placements', (
    Request request,
    String id,
  ) async {
    final principal = requirePrincipal(request);
    final contestId = Id.parse(id);
    await requireContestDirector(request, repository, contestId);
    final participationId = await readJsonBody(
      request,
      (json) => Id.parse(json['contest_participation_id']! as String),
    );

    final rounds = await placements.placeInAllRounds(
      contestId,
      participationId,
      actorId: principal.accountId,
      metadata: writeMetadata(principal),
    );
    // A zero score changes the results, and any placement can change which
    // rounds and groups are complete.
    final warning = await recalculationService.recalculateAfterEntry(
      contestId,
      cause: 'a pilot added after the round was scored',
    );
    return jsonResponse(
      LatePlacementResult(
        rounds: rounds,
        recalculationWarning: warning,
      ).toJson(),
      statusCode: 201,
    );
  });

  router.post('/contests/<id>/matrix/redraws', (
    Request request,
    String id,
  ) async {
    final principal = requirePrincipal(request);
    final contestId = Id.parse(id);
    await requireContestDirector(request, repository, contestId);
    drawLimiter.check(principal.accountId.toString());
    final body = await readJsonBody(request, RedrawMatrixRequest.fromJson);
    final attemptsPerRound =
        body.attemptsPerRound ?? BasicDraw.defaultAttemptsPerRound;
    final seedCount = body.seedCount ?? DrawEngine.defaultSeedCount;
    if (body.preview ?? false) {
      final preview = await redraws.previewRedraw(
        contestId,
        id: body.id,
        firstRound: body.firstRound,
        rounds: body.rounds,
        groupsPerRound: body.groupsPerRound,
        randomSeed: body.randomSeed,
        attemptsPerRound: attemptsPerRound,
        seedCount: seedCount,
        base: body.baseMatrixRevision,
      );
      if (preview == null) {
        throw AlreadyStoredError(entityType: 'Redraw', entityId: body.id);
      }
      return jsonResponse(preview.toJson());
    }
    final matrix = await redraws.redraw(
      contestId,
      id: body.id,
      firstRound: body.firstRound,
      rounds: body.rounds,
      groupsPerRound: body.groupsPerRound,
      randomSeed: body.randomSeed,
      attemptsPerRound: attemptsPerRound,
      seedCount: seedCount,
      reason: body.reason,
      base: body.baseMatrixRevision,
      actorId: principal.accountId,
      metadata: writeMetadata(principal),
    );
    // The new matrix revision outdates every stored result, even when no
    // score changed (a round was only added), so the standings would read as
    // preliminary until the next score entry. A failure is logged and leaves
    // the results stale, as after a score entry.
    await recalculationService.recalculateAfterEntry(
      contestId,
      cause: 'a matrix redraw',
    );
    return jsonResponse(matrix.toJson(), statusCode: 201);
  });
}
