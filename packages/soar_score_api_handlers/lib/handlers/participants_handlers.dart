import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';
import 'package:soar_score_api/soar_score_api.dart';
import 'package:soar_score_api_handlers/auth/principal.dart';
import 'package:soar_score_api_handlers/handlers/contest_authorization.dart';
import 'package:soar_score_api_handlers/handlers/health_handler.dart';
import 'package:soar_score_api_handlers/handlers/request_body.dart';
import 'package:soar_score_api_handlers/handlers/write_metadata.dart';
import 'package:soar_score_core/soar_score_core.dart';

/// Adds the participant routes to [router] (which is mounted under
/// `/api/v1`):
///
/// - `GET /participants` and `GET /participants/{id}` read the caller's
///   profiles
/// - `GET /contests/{id}/participants` reads only the profiles of the
///   people in one contest (the director's, like the other contest reads)
/// - `POST /participants` creates a profile owned by the request's principal
/// - `POST /participants/import` saves the pilots of a reviewed import file
///   (new profiles and updates) in one transaction
/// - `PUT /participants/{id}` replaces its details
/// - `DELETE /participants/{id}` deletes a profile that is in no contest
///
/// A profile belongs to the principal that created it; another principal's
/// profile is answered as not found. The handlers only translate between
/// HTTP and [ParticipantsService].
void addParticipantRoutes(Router router, Repository repository) {
  final service = ParticipantsService(repository);

  router.get('/participants', (Request request) async {
    final principal = requirePrincipal(request);
    final profiles = [
      for (final owner in principal.visibleOwners) ...await service.list(owner),
    ];
    return jsonResponse(<String, dynamic>{
      'participants': [for (final profile in profiles) profile.toJson()],
    });
  });

  router.get('/contests/<id>/participants', (Request request, String id) async {
    final contestId = Id.parse(id);
    await requireContestDirector(request, repository, contestId);
    final profiles = await service.listForContest(contestId);
    return jsonResponse(<String, dynamic>{
      'participants': [for (final profile in profiles) profile.toJson()],
    });
  });

  router.get('/participants/<id>', (Request request, String id) async {
    final principal = requirePrincipal(request);
    final profile = await service.get(principal.accountId, Id.parse(id));
    return jsonResponse(profile.toJson());
  });

  router.post('/participants', (Request request) async {
    final principal = requirePrincipal(request);
    final body = await readJsonBody(request, CreateParticipantRequest.fromJson);

    final profile = await service.create(
      principal.accountId,
      body.id,
      ParticipantDetails(
        firstName: body.firstName,
        lastName: body.lastName,
        club: body.club,
        faiNumber: body.faiNumber,
        nationalOrgId: body.nationalOrgId,
        city: body.city,
        state: body.state,
        country: body.country,
        email: body.email,
      ),
      metadata: writeMetadata(principal),
    );
    return jsonResponse(profile.toJson(), statusCode: 201);
  });

  router.post('/participants/import', (Request request) async {
    final principal = requirePrincipal(request);
    final body = await readJsonBody(request, ImportPilotsRequest.fromJson);
    final selections = _importSelections(body);

    final outcome =
        await PilotImportService(repository.participantProfileRepository).apply(
          principal.accountId,
          selections,
          reviewedRevisions: {
            for (final entry in body.reviewedRevisions.entries)
              Id.parse(entry.key): entry.value,
          },
          metadata: writeMetadata(principal),
        );
    return jsonResponse(
      ImportPilotsResponse(
        added: outcome.added,
        updated: outcome.updated,
        unchanged: outcome.unchanged,
      ).toJson(),
    );
  });

  router.put('/participants/<id>', (Request request, String id) async {
    final principal = requirePrincipal(request);
    final profileId = Id.parse(id);
    final body = await readJsonBody(request, UpdateParticipantRequest.fromJson);

    final profile = await service.update(
      principal.accountId,
      profileId,
      ParticipantDetails(
        firstName: body.firstName,
        lastName: body.lastName,
        club: body.club,
        faiNumber: body.faiNumber,
        nationalOrgId: body.nationalOrgId,
        city: body.city,
        state: body.state,
        country: body.country,
        email: body.email,
      ),
      baseRevision: body.baseRevision,
      metadata: writeMetadata(principal),
    );
    return jsonResponse(profile.toJson());
  });

  router.delete('/participants/<id>', (Request request, String id) async {
    final principal = requirePrincipal(request);
    await service.delete(
      principal.accountId,
      Id.parse(id),
      metadata: writeMetadata(principal),
    );
    return Response(204);
  });
}

/// The service's selections for [request], after checking what the service
/// does not: the size of the import and the shape of each selection.
List<PilotImportSelection> _importSelections(ImportPilotsRequest request) {
  final count = request.selections.length;
  if (count == 0) {
    throw ArgumentError('The import has no pilots.');
  }
  if (count > ImportPilotsRequest.maxSelections) {
    throw ArgumentError(
      'An import takes at most ${ImportPilotsRequest.maxSelections} pilots.',
    );
  }
  final selections = <PilotImportSelection>[];
  for (final selection in request.selections) {
    final pilot = selection.pilot;
    final draft = PilotDraft(
      sourcePilotNo: null,
      firstName: pilot.firstName.trim(),
      lastName: pilot.lastName.trim(),
      email: _blankToNull(pilot.email),
      faiNumber: _blankToNull(pilot.faiNumber),
      nationalOrgId: _blankToNull(pilot.nationalOrgId),
      club: _blankToNull(pilot.club),
      city: _blankToNull(pilot.city),
      state: _blankToNull(pilot.state),
      country: _blankToNull(pilot.country),
    );
    switch (selection.choice) {
      case 'add':
        final id = selection.newProfileId;
        if (id == null) {
          throw ArgumentError('An added pilot needs "new_profile_id".');
        }
        selections.add(
          PilotImportSelection(
            match: _match(draft, const []),
            choice: PilotImportChoice.add,
            newProfileId: id,
          ),
        );
      case 'update':
        final target = selection.targetProfileId;
        if (target == null) {
          throw ArgumentError('An updated pilot needs "target_profile_id".');
        }
        selections.add(
          PilotImportSelection(
            match: selection.keepRegistrationNumbers
                ? _maybeMatch(draft, [target])
                : _match(draft, [target]),
            choice: PilotImportChoice.update,
            targetProfileId: target,
            expectedRevision: selection.expectedRevision,
          ),
        );
      default:
        throw ArgumentError('"choice" must be "add" or "update".');
    }
  }
  return selections;
}

PilotMatch _match(PilotDraft draft, List<Id> candidates) => PilotMatch(
  draft: draft,
  kind: candidates.isEmpty ? PilotMatchKind.newPilot : PilotMatchKind.exact,
  candidateIds: candidates,
);

/// A pilot the director linked from the "maybe the same person" list.
PilotMatch _maybeMatch(PilotDraft draft, List<Id> candidates) => PilotMatch(
  draft: draft,
  kind: PilotMatchKind.likely,
  candidateIds: candidates,
);

String? _blankToNull(String? value) {
  final trimmed = value?.trim();
  return trimmed == null || trimmed.isEmpty ? null : trimmed;
}
