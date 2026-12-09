import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';
import 'package:soar_score_api/soar_score_api.dart';
import 'package:soar_score_core/soar_score_core.dart';

import '../auth/participant_principal.dart';
import 'health_handler.dart';
import 'request_body.dart';
import 'retirement_recalculation.dart';

/// The pilot's own retirement, added to the guest-session router of the
/// participant routes (`/api/v1/self-scoring`):
///
/// - `GET /retirement` answers what retiring would do now (a
///   [ParticipantRetirementDto]); nothing is written. A reason the pilot
///   cannot retire is in `unavailable`, not an error.
/// - `POST /retirement` retires the pilot (201). The pilot, the contest and
///   the round come from the session and the stored entries, never from the
///   body: the retirement starts at the round after the pilot's last entry,
///   round 1 when there is none. A pilot who is already retired is answered
///   with the stored retirement (200), so a repeat is harmless. A refusal is
///   409 with the code in [ParticipantRetirementCodes].
///
/// A new retirement, and a repeat for a pilot already retired, recalculate the
/// results, like the director's change; a repeat retries a failed first run.
///
/// Every entry the pilot made, official or waiting, stays valid. Entry for
/// the retirement round or later is refused by the existing `pilot_retired`
/// rule. The director can reinstate through the participation update.
void addParticipantRetirementRoutes(
  Router router,
  Repository repository, {
  DateTime Function()? clock,
  RecalculationService? recalculation,
}) {
  final retirements = ParticipantRetirementService(repository, clock: clock);
  final recalculationService =
      recalculation ?? RecalculationService.automatic(repository);

  router.get('/retirement', (Request request) async {
    final access = requireParticipant(request).access;
    final preview = await retirements.preview(access);
    return _json(_dto(preview, null), 200);
  });

  router.post('/retirement', (Request request) async {
    final principal = requireParticipant(request);
    final body = await readJsonBody(request, RetireParticipantRequest.fromJson);
    final done = await retirements.retire(
      principal.access,
      clientMutationId: body.clientMutationId,
      sourceDevice: _sourceDevice(request),
    );
    // The retired rounds count as 0 and the group scores move, as when the
    // director retires a pilot. The retirement is stored first; a failed
    // recalculation leaves the results stale and is reported.
    // A repeat for a pilot who is still retired recalculates too, so a first
    // request whose recalculation failed is finished by the retry. A replay
    // of a first outcome after the pilot was reinstated adds no work.
    String? warning;
    if (done.changed || done.alreadyRetired) {
      warning = await recalculateAfterRetirement(
        repository,
        recalculationService,
        principal.access.contestId,
      );
    }
    return _json(_dto(done, warning), done.changed ? 201 : 200);
  });
}

ParticipantRetirementDto _dto(ParticipantRetirement r, String? warning) =>
    ParticipantRetirementDto(
      retirementRound: r.retirementRound,
      retired: r.alreadyRetired || r.changed,
      changed: r.changed,
      lastEntryRound: r.lastEntryRound,
      roundCount: r.roundCount,
      unavailable: r.unavailable,
      recalculationWarning: warning,
    );

String? _sourceDevice(Request request) {
  final agent = request.headers['user-agent']?.trim();
  if (agent == null || agent.isEmpty) return null;
  return agent.length <= 200 ? agent : agent.substring(0, 200);
}

Response _json(ParticipantRetirementDto dto, int status) => jsonResponse(
  dto.toJson(),
  statusCode: status,
).change(headers: {'cache-control': 'no-store'});
