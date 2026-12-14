import 'package:logging/logging.dart';
import 'package:shelf/shelf.dart';
import 'package:soar_score_api/soar_score_api.dart';
import 'package:shelf_router/shelf_router.dart';
import 'package:soar_score_core/soar_score_core.dart';

import '../auth/guest_session_auth.dart';
import '../auth/guest_session_cookie.dart';
import '../auth/participant_principal.dart';
import '../middleware/error_mapping.dart';
import '../middleware/client_address.dart';
import '../middleware/invitation_throttle.dart';
import '../middleware/request_id.dart';
import '../middleware/request_limits.dart';
import 'health_handler.dart';
import 'invitation_handlers.dart' show defaultSelfScoringBaseUrl;
import 'participant_retirement_handlers.dart';
import 'participant_review_handlers.dart';
import 'participant_score_handlers.dart';
import 'participant_results_views.dart';
import 'participant_team_views.dart';
import 'participant_views.dart';
import 'request_body.dart';

final _logger = Logger('ParticipantHandlers');

/// The participant routes, served at `/api/v1/self-scoring`, outside the account sign-in with no account sign-in:
///
/// - `POST /invitations/resolve` with a [ResolveInvitationRequest] opens an
///   invitation link (the credential from
///   `https://score.rcsoarscore.com/invitations/{credential}`). It answers
///   a [ResolveInvitationResponse]: the guest session and the contest and
///   pilot the link is for.
///   Every link that does not open is the same 404 `invalid_invitation`;
///   too many attempts or failures from one address is a 429 `rate_limited`
///   (see [InvitationThrottle]).
/// - `POST /session/end` removes the session cookie (204).
/// - `GET /session` is the session's own context, behind the guest session
///   layer: the call the app makes to check a stored session.
///
/// - `GET /invitation-link` is the session's own invitation link (a
///   [ContestInvitationDto]), so the pilot can copy it to another device.
///
/// - `GET /overview` is the pilot's overview: their flight in every round,
///   its score state and the next round to score (a
///   [ParticipantOverviewDto]).
/// - `GET /rounds/{round}/entry` is the entry context of the pilot's flight
///   in round number `{round}` (a [ParticipantEntryContextDto]); 404
///   `not_found` for a round the pilot has no flight in.
/// - `GET /rounds/{round}/group-results` is the pilot's group in that round
///   (a [ParticipantGroupResultsDto]), calculated from official scores and
///   pilots' submitted attempts; 404 `not_found` like the entry route.
/// - `GET /results?round={n}` is the overall individual standings (a
///   [ParticipantOverallResultsDto]), held at the director's hidden-through
///   round while results are hidden; 404 `not_found` for a round without
///   scores. Pilot-entered scores are preliminary and appear only here and
///   in the group results, never in stored or published results.
///
/// - `GET /retirement` is what retiring would do for the pilot (a
///   [ParticipantRetirementDto]; writes nothing) and `POST /retirement` with a
///   [RetireParticipantRequest] retires the pilot from the round after their
///   last entry (rule R, 201; a repeat or an already retired pilot is 200).
///   The client sends no round.
///
/// Routes that read or change a pilot's data sit behind `guestSessionAuth`
/// too and read `requireParticipant`: they answer for the session's own
/// participation only, and take no pilot or contest id from the request. With [service] null
/// (a server without an invitation secret, or the embedded instance) every
/// route answers 409 `invitations_not_available`.
Handler buildParticipantHandler(
  Repository repository, {
  required InvitationService? service,
  InvitationThrottle? throttle,
  String? trustedProxySecret,
  Set<String> allowedOrigins = const {},
  DateTime Function()? clock,
  String selfScoringBaseUrl = defaultSelfScoringBaseUrl,
  RecalculationService? recalculation,
}) {
  final now = clock ?? DateTime.now;
  final limits = throttle ?? InvitationThrottle();
  final router = Router();
  // Group and overall results calculate from every score of the contest.
  final resultsLimiter = RequestRateLimiter(maxRequests: 60);

  InvitationService requireService() =>
      service ??
      (throw ContestStateError(
        'invitations_not_available',
        'this server does not issue invitations',
      ));

  router.post('/invitations/resolve', (Request request) async {
    final invitations = requireService();
    final address = clientAddressOf(
      request,
      trustedProxySecret: trustedProxySecret,
    );
    final wait = await limits.admit(address);
    if (wait != null) {
      _logger.warning('Too many invitation attempts from one address.');
      return errorResponse(
        429,
        'rate_limited',
        'Too many attempts. Try again later.',
        requestId: requestIdOf(request),
      ).change(headers: {'retry-after': '${wait.inSeconds + 1}'});
    }
    final ResolveInvitationRequest body;
    try {
      body = await readJsonBody(request, ResolveInvitationRequest.fromJson);
    } on ArgumentError {
      // A body that is not a request counts like a wrong credential.
      await limits.recordFailure(address);
      rethrow;
    }
    try {
      final resolution = await invitations.resolve(body.credential.trim());
      return await resolutionResponse(
        repository,
        request,
        resolution,
        now: now,
      );
    } on InvitationAccessError {
      await limits.recordFailure(address);
      rethrow;
    }
  });

  final session = Router()
    ..get('/session', (Request request) async {
      final access = requireParticipant(request).access;
      final context = await participantContext(repository, access);
      return jsonResponse({
        'contest': context.contest.toJson(),
        'participant': context.participant.toJson(),
      }).change(headers: {'cache-control': 'no-store'});
    })
    ..get('/invitation-link', (Request request) async {
      final access = requireParticipant(request).access;
      final credential = requireService().credentialForAccess(access);
      final base = selfScoringBaseUrl.replaceAll(RegExp(r'/+$'), '');
      // The link is the pilot's own bearer credential: sent only to the
      // session that holds it, never cached, never logged.
      return jsonResponse(
        ContestInvitationDto(
          participationId: access.participationId,
          link: '$base/invitations/$credential',
        ).toJson(),
      ).change(headers: {'cache-control': 'no-store'});
    })
    ..get('/overview', (Request request) async {
      final access = requireParticipant(request).access;
      final overview = await participantOverview(repository, access);
      return jsonResponse(overview.toJson())
          .change(headers: {'cache-control': 'no-store'});
    })
    ..get('/team', (Request request) async {
      final access = requireParticipant(request).access;
      resultsLimiter.check(access.guestAccountId.toString());
      // Only a helper acting for their own team, while teams are enabled: a
      // pilot, or a helper without exactly one team, gets the answer of an
      // unknown route.
      final teamId = access.isHelper
          ? await requireService().helperTeam(
              access.contest,
              access.actingParticipation,
            )
          : null;
      final overview = teamId == null
          ? null
          : await participantTeamOverview(repository, access, teamId);
      if (overview == null) {
        return errorResponse(
          404,
          'not_found',
          'Not found.',
          requestId: requestIdOf(request),
        );
      }
      return jsonResponse(overview.toJson())
          .change(headers: {'cache-control': 'no-store'});
    })
    ..get('/rounds/<round>/entry', (Request request, String round) async {
      final access = requireParticipant(request).access;
      final ordinal = int.tryParse(round);
      final flight = _flightOf(request);
      final entry = ordinal == null || flight.invalid
          ? null
          : await participantEntryContext(
              repository,
              access,
              ordinal,
              flightSequence: flight.sequence,
            );
      if (entry == null) {
        return errorResponse(
          404,
          'not_found',
          'No such round.',
          requestId: requestIdOf(request),
        );
      }
      return jsonResponse(entry.toJson())
          .change(headers: {'cache-control': 'no-store'});
    });

  session
    ..get('/rounds/<round>/group-results', (
      Request request,
      String round,
    ) async {
      final access = requireParticipant(request).access;
      resultsLimiter.check(access.guestAccountId.toString());
      final ordinal = int.tryParse(round);
      final flight = _flightOf(request);
      final group = ordinal == null || flight.invalid
          ? null
          : await participantGroupResults(
              repository,
              access,
              ordinal,
              flightSequence: flight.sequence,
            );
      if (group == null) {
        return errorResponse(
          404,
          'not_found',
          'No such round.',
          requestId: requestIdOf(request),
        );
      }
      return jsonResponse(group.toJson())
          .change(headers: {'cache-control': 'no-store'});
    })
    ..get('/results', (Request request) async {
      final access = requireParticipant(request).access;
      resultsLimiter.check(access.guestAccountId.toString());
      final params = request.url.queryParametersAll['round'] ?? const [];
      final param = params.length == 1 ? params.single : null;
      final asOf = param == null ? null : int.tryParse(param);
      // A malformed or repeated round is not a round.
      final results = params.length > 1 || (param != null && asOf == null)
          ? null
          : await participantOverallResults(
              repository,
              access,
              asOfRound: asOf,
            );
      if (results == null) {
        return errorResponse(
          404,
          'not_found',
          'No results for that round.',
          requestId: requestIdOf(request),
        );
      }
      return jsonResponse(results.toJson())
          .change(headers: {'cache-control': 'no-store'});
    });

  addParticipantScoreRoutes(session, repository, clock: clock);
  addParticipantReviewRoutes(session, repository, clock: clock);
  addParticipantRetirementRoutes(
    session,
    repository,
    clock: clock,
    recalculation: recalculation,
  );

  // Ends the session in this browser: removes the cookie. Needs no valid
  // session (a dead cookie must be removable); a cookie write still has to
  // pass the same-site check.
  router.post('/session/end', (Request request) {
    final cookie = guestSessionFromCookieHeader(request.headers['cookie']);
    if (cookie != null) {
      final refusal = requireCookieWriteIsSameSite(request, allowedOrigins);
      if (refusal != null) return refusal;
    }
    return Response(
      204,
      headers: {
        'set-cookie': guestSessionClearCookie(),
        'cache-control': 'no-store',
      },
    );
  });

  router.mount(
    '/',
    service == null
        ? (Request request) => throw ContestStateError(
            'invitations_not_available',
            'this server does not issue invitations',
          )
        : guestSessionAuth(
            service,
            allowedOrigins: allowedOrigins,
            gatedByService: _isReviewRequest,
          )(_withPilotSubject(service, session.call)),
  );
  return router.call;
}

/// The answer to opening an invitation: a [ResolveInvitationResponse] with
/// the session, in a cookie for the web app (it sends X-Requested-With and
/// never sees the token) and in the body for other clients.
Future<Response> resolutionResponse(
  Repository repository,
  Request request,
  InvitationResolution resolution, {
  DateTime Function()? now,
}) async {
  final answer = await _resolution(repository, resolution);
  final json = answer.toJson();
  final web = (request.headers[webClientHeader] ?? '').isNotEmpty;
  if (web) json['session_token'] = null;
  return jsonResponse(json).change(
    headers: {
      'cache-control': 'no-store',
      if (web)
        'set-cookie': guestSessionSetCookie(
          resolution.sessionToken,
          resolution.sessionExpiresAt.difference((now ?? DateTime.now)()),
        ),
    },
  );
}

Future<ResolveInvitationResponse> _resolution(
  Repository repository,
  InvitationResolution resolution,
) async {
  final context = await participantContext(repository, resolution.access);
  return ResolveInvitationResponse(
    sessionToken: resolution.sessionToken,
    sessionExpiresAt: resolution.sessionExpiresAt,
    contest: context.contest,
    participant: context.participant,
  );
}

/// The `flight` query parameter of a round route: the flight sequence of a
/// re-flight (1 is the original). Absent means the server picks; a repeated
/// or malformed value is not a flight.
({int? sequence, bool invalid}) _flightOf(Request request) {
  final values = request.url.queryParametersAll['flight'] ?? const [];
  if (values.isEmpty) return (sequence: null, invalid: false);
  final sequence = values.length == 1 ? int.tryParse(values.single) : null;
  if (sequence == null || sequence < 1) return (sequence: null, invalid: true);
  return (sequence: sequence, invalid: false);
}

/// `POST .../rounds/{round}/review`, for a pilot or for a helper under
/// `/pilots/{id}`. The review service checks scoring access itself, after it
/// looks up a request it accepted earlier.
bool _isReviewRequest(Request request) {
  if (request.method != 'POST') return false;
  final segments = request.url.pathSegments;
  final rest = segments.isNotEmpty && segments.first == 'pilots'
      ? segments.skip(2).toList()
      : segments;
  return rest.length == 3 && rest[0] == 'rounds' && rest[2] == 'review';
}

/// The first path segments of the routes about a pilot. `results` is not one:
/// the contest's standings are the same for everyone, so a helper reads them
/// as themselves (their own team is the one marked), and with a subject too.
const _pilotRoutes = {'overview', 'rounds'};

/// Routes a helper session to a pilot of their team, and keeps the routes
/// about a pilot to the session that owns them.
///
/// `/pilots/{participationId}/...` repeats the pilot routes for a helper's
/// session, acting for that pilot ([InvitationService.accessForSubject]). The
/// pilot's own routes answer a helper, and `/pilots/...` answers a pilot's
/// own session, with the same 404 as a pilot that does not exist, so a helper
/// learns nothing about pilots outside their team.
Handler _withPilotSubject(InvitationService service, Handler inner) =>
    (request) async {
      final access = requireParticipant(request).access;
      final segments = request.url.pathSegments;
      Response notFound() => errorResponse(
        404,
        'not_found',
        'Not found.',
        requestId: requestIdOf(request),
      );
      if (segments.isNotEmpty && segments.first == 'pilots') {
        if (!access.isHelper || segments.length < 3) return notFound();
        final pilotId = _parseId(segments[1]);
        final subject = pilotId == null
            ? null
            : await service.accessForSubject(access, pilotId);
        if (subject == null) return notFound();
        return inner(
          request.change(
            path: 'pilots/${segments[1]}',
            context: {
              participantPrincipalContextKey: ParticipantPrincipal(subject),
            },
          ),
        );
      }
      if (access.isHelper &&
          segments.isNotEmpty &&
          _pilotRoutes.contains(segments.first)) {
        return notFound();
      }
      return inner(request);
    };

Id? _parseId(String value) {
  try {
    return Id.parse(value);
  } on Object {
    return null;
  }
}
