import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';
import 'package:soar_score_api/soar_score_api.dart';
import 'package:soar_score_api_handlers/auth/principal.dart';
import 'package:soar_score_api_handlers/handlers/contest_authorization.dart';
import 'package:soar_score_api_handlers/handlers/health_handler.dart';
import 'package:soar_score_api_handlers/handlers/request_body.dart';
import 'package:soar_score_api_handlers/handlers/write_metadata.dart';
import 'package:soar_score_core/soar_score_core.dart';

/// The director's re-flight routes (all inside `/api/v1`):
///
/// - `GET /contests/{id}/re-flights` lists every re-flight of the contest,
///   cancelled ones included, and who claimed each that stands;
/// - `POST /contests/{id}/re-flights/group` re-flies a whole group, creating
///   the re-flight ready to fly;
/// - `GET /contests/{id}/re-flights/move-targets?assignment_id=…` lists the
///   groups a pilot could fly a re-flight in;
/// - `POST /contests/{id}/re-flights/move` awards a re-flight in one of them;
/// - `GET /contests/{id}/re-flights/draw-context?round_id=…` lists what a
///   drawn group of a round can be made of;
/// - `POST /contests/{id}/re-flights/draw` creates a drawn re-flight group;
/// - `POST /contests/{id}/re-flights/{reFlightId}/cancel` cancels one.
///
/// The handlers only translate between HTTP and [ReFlightService].
void addReFlightRoutes(
  Router router,
  Repository repository, {
  RecalculationService? recalculation,
}) {
  final service = ReFlightService(repository);
  final recalculationService =
      recalculation ?? RecalculationService.automatic(repository);

  router.get('/contests/<id>/re-flights', (Request request, String id) async {
    final contestId = Id.parse(id);
    await requireContestDirector(request, repository, contestId);
    final reFlights = await repository.reFlightRepository.listForContest(
      contestId,
    );
    final claims = reFlights.isEmpty
        ? ReflightClaims.none
        : ReflightClaims.of(
            reFlights,
            await repository.reFlightParticipantRepository.listForContest(
              contestId,
            ),
          );
    return jsonResponse(
      ReFlightList(
        reFlights: reFlights,
        claimants: {
          for (final reFlight in reFlights)
            if (!reFlight.isCancelled)
              reFlight.id: claims.claimantsOf(reFlight.id),
        },
      ).toJson(),
    );
  });

  router.post('/contests/<id>/re-flights/<reFlightId>/cancel', (
    Request request,
    String id,
    String reFlightId,
  ) async {
    final principal = requirePrincipal(request);
    final contestId = Id.parse(id);
    await requireContestDirector(request, repository, contestId);
    final body = await readJsonBody(request, CancelReFlightRequest.fromJson);

    final reFlight = await service.cancel(
      contestId,
      Id.parse(reFlightId),
      reason: body.reason,
      actorId: principal.accountId,
      metadata: writeMetadata(principal),
    );
    // A claimant's original holds its group open again.
    await recalculationService.recalculateAfterEntry(
      contestId,
      cause: 'a cancelled re-flight',
    );
    return jsonResponse(reFlight.toJson());
  });

  router.get('/contests/<id>/re-flights/move-targets', (
    Request request,
    String id,
  ) async {
    final contestId = Id.parse(id);
    await requireContestDirector(request, repository, contestId);
    final assignmentId = request.url.queryParameters['assignment_id'];
    if (assignmentId == null) {
      throw ArgumentError('assignment_id is required');
    }
    final targets = await service.moveTargets(
      contestId,
      Id.parse(assignmentId),
    );
    return jsonResponse(<String, dynamic>{
      'targets': [
        for (final target in targets)
          ReFlightMoveTargetView(
            group: target.group,
            fit: target.fit,
            code: target.code,
            pilots: target.pilots,
            capacity: target.capacity,
            freeLanes: target.freeLanes,
          ).toJson(),
      ],
    });
  });

  router.post('/contests/<id>/re-flights/move', (
    Request request,
    String id,
  ) async {
    final principal = requirePrincipal(request);
    final contestId = Id.parse(id);
    await requireContestDirector(request, repository, contestId);
    final body = await readJsonBody(request, MoveReFlightRequest.fromJson);

    final lane = body.lane;
    final reFlight = await service.moveToGroup(
      contestId,
      id: body.id,
      sourceAssignmentIds: [body.sourceAssignmentId],
      targetGroup: body.targetGroup,
      lanes: lane == null ? const {} : {body.sourceAssignmentId: lane},
      reason: body.reason,
      allowNotIdeal: body.allowNotIdeal,
      actorId: principal.accountId,
      metadata: writeMetadata(principal),
    );
    await recalculationService.recalculateAfterEntry(
      contestId,
      cause: 'a re-flight',
    );
    return jsonResponse(reFlight.toJson(), statusCode: 201);
  });

  router.get('/contests/<id>/re-flights/draw-context', (
    Request request,
    String id,
  ) async {
    final contestId = Id.parse(id);
    await requireContestDirector(request, repository, contestId);
    final roundId = request.url.queryParameters['round_id'];
    if (roundId == null) {
      throw ArgumentError('round_id is required');
    }
    final context = await service.drawContext(contestId, Id.parse(roundId));
    return jsonResponse(
      ReFlightDrawContextView(
        recommendedSize: context.recommendedSize,
        maximumSize: context.maximumSize,
        pilots: [
          for (final pilot in context.pilots) ReFlightDrawPilotView.of(pilot),
        ],
      ).toJson(),
    );
  });

  router.post('/contests/<id>/re-flights/draw', (
    Request request,
    String id,
  ) async {
    final principal = requirePrincipal(request);
    final contestId = Id.parse(id);
    await requireContestDirector(request, repository, contestId);
    final body = await readJsonBody(request, CreateRandomDrawRequest.fromJson);

    final reFlight = await service.createRandomDraw(
      contestId,
      id: body.id,
      roundId: body.roundId,
      history: [for (final action in body.history) action.toAction()],
      seed: body.seed,
      requestedGroupSize: body.requestedGroupSize,
      sizeExceptionConfirmed: body.sizeExceptionConfirmed,
      reason: body.reason,
      deviationAcknowledged: body.deviationAcknowledged,
      actorId: principal.accountId,
      metadata: writeMetadata(principal),
    );
    await recalculationService.recalculateAfterEntry(
      contestId,
      cause: 'a re-flight',
    );
    return jsonResponse(reFlight.toJson(), statusCode: 201);
  });

  router.post('/contests/<id>/re-flights/group', (
    Request request,
    String id,
  ) async {
    final principal = requirePrincipal(request);
    final contestId = Id.parse(id);
    await requireContestDirector(request, repository, contestId);
    final body = await readJsonBody(request, ReFlyGroupRequest.fromJson);

    final reFlight = await service.reflyGroup(
      contestId,
      id: body.id,
      roundId: body.roundId,
      group: body.group,
      awardedParticipationIds: body.awardedParticipationIds.toSet(),
      reason: body.reason,
      deviationAcknowledged: body.deviationAcknowledged,
      actorId: principal.accountId,
      metadata: writeMetadata(principal),
    );
    // A claimant's original no longer holds its group open, so the group may
    // now be complete; a failure is logged and leaves everything stored.
    await recalculationService.recalculateAfterEntry(
      contestId,
      cause: 'a re-flight',
    );
    return jsonResponse(reFlight.toJson(), statusCode: 201);
  });
}
