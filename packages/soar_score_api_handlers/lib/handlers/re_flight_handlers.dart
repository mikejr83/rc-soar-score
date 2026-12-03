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
///   cancelled ones included;
/// - `POST /contests/{id}/re-flights/group` re-flies a whole group, creating
///   the re-flight ready to fly.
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
    return jsonResponse(<String, dynamic>{
      're_flights': [for (final reFlight in reFlights) reFlight.toJson()],
    });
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
