import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';
import 'package:soar_score_api_handlers/handlers/health_handler.dart';
import 'package:soar_score_api_handlers/draw/isolate_draw_runner.dart';
import 'package:soar_score_core/repositories/promotion_intent_policy.dart';
import 'package:soar_score_core/repositories/repository.dart';
import 'package:soar_score_core/services/invitations/invitation_email_service.dart';
import 'package:soar_score_core/services/matrix/draw_job.dart';
import 'package:soar_score_core/services/sync/sync_versions.dart';
import 'package:soar_score_api_handlers/handlers/account_handlers.dart';
import 'package:soar_score_api_handlers/handlers/account_claim_handlers.dart';
import 'package:soar_score_api_handlers/handlers/account_link_handlers.dart';
import 'package:soar_score_api_handlers/handlers/account_preferences_handlers.dart';
import 'package:soar_score_api_handlers/handlers/configuration_handlers.dart';
import 'package:soar_score_api_handlers/handlers/contests_handlers.dart';
import 'package:soar_score_api_handlers/handlers/directory_entry_handlers.dart';
import 'package:soar_score_api_handlers/handlers/directory_lookup_handlers.dart';
import 'package:soar_score_api_handlers/handlers/landing_table_handlers.dart';
import 'package:soar_score_api_handlers/handlers/matrix_handlers.dart';
import 'package:soar_score_api_handlers/handlers/re_flight_handlers.dart';
import 'package:soar_score_api_handlers/handlers/models_handlers.dart';
import 'package:soar_score_api_handlers/handlers/invitation_handlers.dart';
import 'package:soar_score_api_handlers/handlers/participant_handlers.dart';
import 'package:soar_score_api_handlers/handlers/participants_handlers.dart';
import 'package:soar_score_api_handlers/middleware/invitation_throttle.dart';
import 'package:soar_score_core/soar_score_core.dart' show InvitationService;
import 'package:soar_score_api_handlers/handlers/participations_handlers.dart';
import 'package:soar_score_api_handlers/handlers/roles_handlers.dart';
import 'package:soar_score_api_handlers/handlers/public_publication_handlers.dart';
import 'package:soar_score_api_handlers/handlers/publication_handlers.dart';
import 'package:soar_score_api_handlers/handlers/report_data_handlers.dart';
import 'package:soar_score_api_handlers/handlers/results_handlers.dart';
import 'package:soar_score_api_handlers/handlers/director_review_handlers.dart';
import 'package:soar_score_api_handlers/handlers/scores_handlers.dart';
import 'package:soar_score_api_handlers/handlers/sync_handlers.dart';
import 'package:soar_score_api_handlers/handlers/teams_handlers.dart';
import 'package:soar_score_core/services/publication/public_update_service.dart';
import 'package:soar_score_core/services/recalculation/recalculation_service.dart';
import 'package:soar_score_core/import/glider_score_import_runner.dart';
import 'package:soar_score_api_handlers/handlers/import_handlers.dart';

({
  Handler healthHandler,
  Handler apiHandler,
  Handler syncInfoHandler,
  Handler publicHandler,
  Handler participantHandler,
})
/// Assembles the handler set the API serves.
///
/// Wires every domain's route function (the `add*Routes` functions in this
/// folder) onto one [Router] and returns the handlers the server uses:
/// - `healthHandler` — the public `GET /health` payload (see
///   `health_handler.dart`);
/// - `syncInfoHandler` — `GET /sync/info` on its own, for serving it without
///   a sign-in.
/// - `apiHandler` — the `/api/v1` routes; the caller applies the common
///   request-id, logging and error middleware around it;
/// - `publicHandler` — the sign-in-free reads and publications at `/public`;
/// - `participantHandler` — the self-scoring guest routes at
///   `/api/v1/self-scoring`.
///
/// [repository] is the data store the routes read and write through. The
/// optional services are wired in only when provided; an automatic
/// [RecalculationService] and an in-memory [InvitationThrottle] apply when
/// they are omitted.
createHandlers(
  String name,
  String displayName,
  String version,
  Repository repository, {
  int? schemaRevision,
  bool publishingEnabled = false,
  RecalculationService? recalculation,
  PublicUpdateService? publicUpdates,
  SyncVersions? syncVersions,
  GliderScoreImportRunner? gliderScoreImport,
  DrawRunner? drawRunner,
  InvitationService? invitations,
  InvitationEmailService? invitationEmail,
  InvitationThrottle? invitationThrottle,
  String? trustedProxySecret,
  Set<String> corsAllowedOrigins = const {},
  String selfScoringBaseUrl = defaultSelfScoringBaseUrl,
  String publicSiteBaseUrl = defaultPublicSiteBaseUrl,
  PromotionIntentPolicy? promotionIntents,
}) {
  // One recalculation service for every route that triggers the automatic
  // officialization, so an installation whose contest syncs never accepts
  // scores on its own.
  // One throttle for opening a link anonymously and signed in, so both count
  // the same attempts.
  invitationThrottle ??= InvitationThrottle();
  recalculation ??= RecalculationService.automatic(
    repository,
    promotionIntents: promotionIntents,
  );
  final router = Router()
    ..get(
      '/ping',
      (Request request) => jsonResponse(<String, Object>{'status': 'ok'}),
    );
  addAccountClaimRoutes(router, repository);
  addAccountRoutes(router);
  addAccountPreferencesRoutes(router, repository);
  addDirectoryEntryRoutes(router, repository);
  addDirectoryLookupRoutes(router, repository, invitations: invitations);
  addAccountLinkRoutes(
    router,
    repository,
    invitations: invitations,
    throttle: invitationThrottle,
    trustedProxySecret: trustedProxySecret,
    publicSiteBaseUrl: publicSiteBaseUrl,
  );
  addContestRoutes(router, repository, publishingEnabled: publishingEnabled);
  addConfigurationRoutes(router, repository, recalculation: recalculation);
  addLandingTableRoutes(router, repository);
  addParticipantRoutes(router, repository);
  addInvitationRoutes(
    router,
    repository,
    service: invitations,
    email: invitationEmail,
    selfScoringBaseUrl: selfScoringBaseUrl,
  );
  addModelRoutes(router, repository);
  addRoleRoutes(router, repository);
  addParticipationRoutes(router, repository, recalculation: recalculation);
  addTeamRoutes(router, repository, recalculation: recalculation);
  addMatrixRoutes(
    router,
    repository,
    drawRunner: drawRunner ?? const IsolateDrawRunner(),
    publishingEnabled: publishingEnabled,
    recalculation: recalculation,
    promotionIntents: promotionIntents,
  );
  addReFlightRoutes(router, repository, recalculation: recalculation);
  addScoreRoutes(
    router,
    repository,
    publishingEnabled: publishingEnabled,
    recalculation: recalculation,
    promotionIntents: promotionIntents,
  );
  addDirectorReviewRoutes(
    router,
    repository,
    publishingEnabled: publishingEnabled,
    recalculation: recalculation,
    publicUpdates: publicUpdates,
  );
  addResultsRoutes(router, repository);
  addReportDataRoutes(router, repository);
  addPublicationRoutes(router, repository, enabled: publishingEnabled);
  addImportRoutes(router, gliderScoreImport);
  final syncInfoHandler = addSyncRoutes(
    router,
    repository,
    versions: syncVersions ?? const SyncVersions.exactly(1),
    recalculation: recalculation,
    publishingEnabled: publishingEnabled,
  );

  return (
    healthHandler: createHealthHandler(
      name,
      displayName,
      version,
      repository,
      schemaRevision: schemaRevision,
    ),
    apiHandler: router.call,
    syncInfoHandler: syncInfoHandler,
    publicHandler: buildPublicHandler(repository, enabled: publishingEnabled),
    participantHandler: buildParticipantHandler(
      repository,
      service: invitations,
      throttle: invitationThrottle,
      trustedProxySecret: trustedProxySecret,
      allowedOrigins: corsAllowedOrigins,
      selfScoringBaseUrl: selfScoringBaseUrl,
      recalculation: recalculation,
    ),
  );
}
