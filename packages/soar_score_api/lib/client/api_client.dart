import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:soar_score_core/soar_score_core.dart';

import '../dto/re_fly_group_request.dart';
import '../dto/cancel_re_flight_request.dart';
import '../dto/create_random_draw_request.dart';
import '../dto/re_flight_draw_context_view.dart';
import '../dto/re_flight_list.dart';
import '../dto/re_flight_move_target_view.dart';
import '../dto/activate_installation_request.dart';
import '../dto/add_model_link_request.dart';
import '../dto/account_participation_dto.dart';
import '../dto/add_participation_request.dart';
import '../dto/add_profile_model_request.dart';
import '../dto/add_team_member_request.dart';
import '../dto/audit_event_dto.dart';
import '../dto/claim_local_account_request.dart';
import '../dto/contest_action_request.dart';
import '../dto/contest_archive_dto.dart';
import '../dto/contest_invitations_dto.dart';
import '../dto/submission_review_dto.dart';
import '../dto/create_contest_request.dart';
import '../dto/create_landing_table_request.dart';
import '../dto/create_participant_request.dart';
import '../dto/create_role_request.dart';
import '../dto/create_team_request.dart';
import '../dto/directory_entry_dto.dart';
import '../dto/directory_lookup_dto.dart';
import '../dto/draw_matrix_request.dart';
import '../dto/draw_status_dto.dart';
import '../dto/enter_score_request.dart';
import '../dto/lock_request.dart';
import '../dto/enter_scores_request.dart';
import '../dto/health_dto.dart';
import '../dto/import_gliderscore_request.dart';
import '../dto/import_pilots_request.dart';
import '../dto/local_account_claim_dto.dart';
import '../dto/late_add_request.dart';
import '../dto/matrix_revision_summary.dart';
import '../dto/move_assignment_request.dart';
import '../dto/move_re_flight_request.dart';
import '../dto/participant_entry_dto.dart';
import '../dto/participant_invitation_dto.dart';
import '../dto/participant_overview_dto.dart';
import '../dto/participant_retirement_dto.dart';
import '../dto/director_review_dto.dart';
import '../dto/participant_review_dto.dart';
import '../dto/participant_results_dto.dart';
import '../dto/participant_submit_dto.dart';
import '../dto/participant_team_overview_dto.dart';
import '../dto/promote_group_request.dart';
import '../dto/promote_score_request.dart';
import '../dto/public_publication_dto.dart';
import '../dto/public_publication_summary_dto.dart';
import '../dto/publication_history_entry_dto.dart';
import '../dto/publish_contest_request.dart';
import '../dto/register_installation_request.dart';
import '../dto/redraw_matrix_request.dart';
import '../dto/rename_role_request.dart';
import '../dto/resolve_conflict_request.dart';
import '../dto/request_delisting_request.dart';
import '../dto/save_configuration_request.dart';
import '../dto/set_visibility_request.dart';
import '../dto/sync_exchange_request.dart';
import '../dto/sync_exchange_response.dart';
import '../dto/sync_first_upload_request.dart';
import '../dto/sync_first_upload_response.dart';
import '../dto/sync_info_dto.dart';
import '../dto/sync_mutation_result.dart';
import '../dto/sync_revision_dto.dart';
import '../dto/system_data_response.dart';
import '../dto/update_contest_request.dart';
import '../dto/update_model_link_request.dart';
import '../dto/update_profile_model_request.dart';
import '../dto/update_participant_request.dart';
import '../dto/update_participation_request.dart';
import '../dto/update_team_request.dart';
import '../errors/api_exception.dart';
import '../errors/api_http_error.dart';
import '../errors/api_network_error.dart';
import '../errors/sync_refused_error.dart';

/// Supplies the bearer token for authenticated requests, or `null` when the
/// route is public.
///
/// The callback is asynchronous so an identity layer (ticket 010) can
/// acquire or refresh a token on demand before the request is sent.
typedef TokenProvider = Future<String?> Function();

/// Shared HTTP client for talking to the Soar Score API.
///
/// The target server is never hard-coded: [baseUrl] is required and
/// caller-supplied, so the same client code serves the web build pointed
/// at the deployed `soar_score_server` and the Windows build pointed at a
/// local embedded instance (tickets 017/018) with no client-side platform
/// branching.
///
/// [httpClient] is injected for testability; a default [http.Client] is
/// used when none is given. [tokenProvider] should return `null` for public
/// routes (such as `health()`); no `Authorization` header is sent in that
/// case.
class ApiClient {
  ApiClient({
    required this.baseUrl,
    http.Client? httpClient,
    this.tokenProvider,
    this.accountTokenProvider,
    this.defaultHeaders = const {},
  }) : _httpClient = httpClient ?? http.Client();

  /// Base URI of the target server, e.g. `Uri.parse('https://api.example.com')`.
  /// Relative route paths are resolved against this value.
  final Uri baseUrl;

  /// Optional bearer-token provider; `null` means no token is ever sent.
  final TokenProvider? tokenProvider;

  /// When set, the bearer-token provider of the signed-in account routes
  /// (`/api/v1/account/...`), used there instead of [tokenProvider].
  ///
  /// The self-scoring app needs two credentials side by side: its guest
  /// session (which the participant routes read from `Authorization` ahead of
  /// the cookie, so an account token there would end the session) and the
  /// identity provider's access token, which only the account routes take.
  final TokenProvider? accountTokenProvider;

  /// Headers added to every request, such as `X-Requested-With`, which the
  /// server wants on cookie-authenticated writes.
  final Map<String, String> defaultHeaders;

  final http.Client _httpClient;

  /// Closes the underlying [http.Client].
  ///
  /// Clients that were injected by the caller are owned by the caller;
  /// closing them here is harmless.
  void close() => _httpClient.close();

  /// `GET /health` — public server identity and liveness payload.
  Future<HealthDto> health() async {
    final uri = _resolve('/health');
    final response = await _send('GET', uri);
    return _decode<HealthDto>(response, uri, HealthDto.fromJson);
  }

  /// `POST /api/v1/self-scoring/invitations/resolve` — trades the credential
  /// of an invitation link for a guest session. Public: no token is sent, so
  /// an old session cannot get in the way.
  ///
  /// An unknown, expired or replaced credential is an [ApiHttpError] whose
  /// [ApiHttpError.participantError] has code `invalid_invitation`.
  Future<ResolveInvitationResponse> resolveInvitation(
    ResolveInvitationRequest request,
  ) async {
    final uri = _resolve('/api/v1/self-scoring/invitations/resolve');
    final response = await _send(
      'POST',
      uri,
      body: request.toJson(),
      authenticated: false,
    );
    return _decode<ResolveInvitationResponse>(
      response,
      uri,
      ResolveInvitationResponse.fromJson,
    );
  }

  /// `POST /api/v1/self-scoring/session/end` — ends the guest session and
  /// clears its cookie. Works with a dead cookie. Needs the CSRF header (see
  /// [defaultHeaders]).
  Future<void> endGuestSession() async {
    await _send('POST', _resolve('/api/v1/self-scoring/session/end'));
  }

  /// `GET /api/v1/self-scoring/invitation-link` — the signed-in
  /// participant's own invitation link, to copy to another device. Needs the
  /// guest session token. The link is a secret: never log it.
  Future<ContestInvitationDto> participantInvitationLink() async {
    final uri = _resolve('/api/v1/self-scoring/invitation-link');
    final response = await _send('GET', uri);
    return _decode<ContestInvitationDto>(
      response,
      uri,
      ContestInvitationDto.fromJson,
    );
  }

  /// The path the participant routes live under: the session's own, or, for a
  /// helper acting for a pilot of their team, that pilot's.
  static String _selfScoringBase(Id? pilotId) => pilotId == null
      ? '/api/v1/self-scoring'
      : '/api/v1/self-scoring/pilots/${pilotId.value}';

  /// `GET /api/v1/self-scoring/overview` — the signed-in participant's
  /// rounds, groups and score states. Needs the guest session token.
  ///
  /// A helper's session names the pilot it acts for with [pilotId]
  /// (`/self-scoring/pilots/{id}/overview`); a pilot's session leaves it out.
  Future<ParticipantOverviewDto> participantOverview({Id? pilotId}) async {
    final uri = _resolve('${_selfScoringBase(pilotId)}/overview');
    final response = await _send('GET', uri);
    return _decode<ParticipantOverviewDto>(
      response,
      uri,
      ParticipantOverviewDto.fromJson,
    );
  }

  /// `GET /api/v1/self-scoring/team` — a helper's team: its pilots with
  /// Up now, Up next and Just flown indicators, and every team's standing.
  /// Answers 404 for a pilot session or a helper without exactly one team.
  Future<ParticipantTeamOverviewDto> participantTeamOverview() async {
    final uri = _resolve('/api/v1/self-scoring/team');
    final response = await _send('GET', uri);
    return _decode<ParticipantTeamOverviewDto>(
      response,
      uri,
      ParticipantTeamOverviewDto.fromJson,
    );
  }

  /// `GET /api/v1/self-scoring/rounds/{round}/entry` — what the entry form
  /// for [round] needs: the draw, the fields and the landing table. [flight]
  /// names a re-flight of the round (the original is 1); without it the
  /// server answers the first flight the pilot still has to score.
  Future<ParticipantEntryContextDto> participantEntryContext(
    int round, {
    int? flight,
    Id? pilotId,
  }) async {
    final uri = _resolve('${_selfScoringBase(pilotId)}/rounds/$round/entry')
        .replace(queryParameters: {if (flight != null) 'flight': '$flight'});
    final response = await _send('GET', uri);
    return _decode<ParticipantEntryContextDto>(
      response,
      uri,
      ParticipantEntryContextDto.fromJson,
    );
  }

  /// `POST /api/v1/self-scoring/rounds/{round}/scores` — submits the score
  /// for [round]. Repeating the same `client_mutation_id` returns the first
  /// answer. A refusal is an [ApiHttpError] whose
  /// [ApiHttpError.participantError] says why (`score_already_submitted`,
  /// `validation_failed`, `scoring_closed`, ...).
  Future<SubmitParticipantScoreResponse> submitParticipantScore(
    int round,
    SubmitParticipantScoreRequest request, {
    Id? pilotId,
  }) async {
    final uri = _resolve('${_selfScoringBase(pilotId)}/rounds/$round/scores');
    final response = await _send('POST', uri, body: request.toJson());
    return _decode<SubmitParticipantScoreResponse>(
      response,
      uri,
      SubmitParticipantScoreResponse.fromJson,
    );
  }

  /// `GET /api/v1/self-scoring/rounds/{round}/review` — where the review of
  /// the pilot's flight in [round] stands and whether one can be requested.
  /// [flight] names a re-flight; [pilotId] is the pilot a helper acts for.
  Future<ParticipantReviewDto> participantReview(
    int round, {
    int? flight,
    Id? pilotId,
  }) async {
    final base = _selfScoringBase(pilotId);
    final uri = _resolve(
      '$base/rounds/$round/review${flight == null ? '' : '?flight=$flight'}',
    );
    final response = await _send('GET', uri);
    return _decode<ParticipantReviewDto>(
      response,
      uri,
      ParticipantReviewDto.fromJson,
    );
  }

  /// `POST /api/v1/self-scoring/rounds/{round}/review` — asks the director to
  /// review the score of the pilot's flight in [round]. Repeating the same
  /// `client_mutation_id` returns the first answer. A refusal is an
  /// [ApiHttpError] (`review_requests_disabled`, `review_already_open`,
  /// `review_closed`, `score_locked`, `score_changed`, `no_change`,
  /// `validation_failed`, ...).
  Future<RequestParticipantReviewResponse> requestParticipantReview(
    int round,
    RequestParticipantReviewRequest request, {
    Id? pilotId,
  }) async {
    final uri = _resolve('${_selfScoringBase(pilotId)}/rounds/$round/review');
    final response = await _send('POST', uri, body: request.toJson());
    return _decode<RequestParticipantReviewResponse>(
      response,
      uri,
      RequestParticipantReviewResponse.fromJson,
    );
  }

  /// `GET /api/v1/self-scoring/retirement` — what retiring would do for the
  /// pilot of the session: the round it starts at (rule R) and why it is not
  /// possible, if so. Writes nothing.
  Future<ParticipantRetirementDto> participantRetirementPreview() async {
    final uri = _resolve('/api/v1/self-scoring/retirement');
    final response = await _send('GET', uri);
    return _decode<ParticipantRetirementDto>(
      response,
      uri,
      ParticipantRetirementDto.fromJson,
    );
  }

  /// `POST /api/v1/self-scoring/retirement` — retires the pilot of the
  /// session from the round the server works out. A repeat answers the stored
  /// retirement. A refusal is an [ApiHttpError] (`contest_completed`,
  /// `contest_locked`, `scoring_not_available`, `no_rounds_left`).
  Future<ParticipantRetirementDto> retireParticipant(
    RetireParticipantRequest request,
  ) async {
    final uri = _resolve('/api/v1/self-scoring/retirement');
    final response = await _send('POST', uri, body: request.toJson());
    return _decode<ParticipantRetirementDto>(
      response,
      uri,
      ParticipantRetirementDto.fromJson,
    );
  }

  /// `GET /api/v1/self-scoring/rounds/{round}/group-results` — the group the
  /// participant flew in for [round], or, with [flight], the group of that
  /// flight (a re-flight of the round).
  Future<ParticipantGroupResultsDto> participantGroupResults(
    int round, {
    int? flight,
    Id? pilotId,
  }) async {
    final uri = _resolve(
      '${_selfScoringBase(pilotId)}/rounds/$round/group-results',
    ).replace(queryParameters: {if (flight != null) 'flight': '$flight'});
    final response = await _send('GET', uri);
    return _decode<ParticipantGroupResultsDto>(
      response,
      uri,
      ParticipantGroupResultsDto.fromJson,
    );
  }

  /// `GET /api/v1/self-scoring/results?round={n}` — overall individual
  /// standings as of [asOfRound], or the latest round when null.
  Future<ParticipantOverallResultsDto> participantOverallResults({
    int? asOfRound,
    Id? pilotId,
  }) async {
    final uri = _resolve(
      '${_selfScoringBase(pilotId)}/results',
    ).replace(queryParameters: {if (asOfRound != null) 'round': '$asOfRound'});
    final response = await _send('GET', uri);
    return _decode<ParticipantOverallResultsDto>(
      response,
      uri,
      ParticipantOverallResultsDto.fromJson,
    );
  }

  /// `GET /api/v1/contests` — the contests stored on the target server.
  Future<List<Contest>> contests() async {
    final uri = _resolve('/api/v1/contests');
    final response = await _send('GET', uri);
    return _decode<List<Contest>>(
      response,
      uri,
      (json) => [
        for (final item in json['contests'] as List<dynamic>)
          Contest.fromJson(item as Map<String, dynamic>),
      ],
    );
  }

  /// `GET /api/v1/contests/{id}` — one contest.
  ///
  /// A missing contest is an [ApiHttpError] with status 404.
  Future<Contest> contest(Id id) async {
    final uri = _resolve('/api/v1/contests/${id.value}');
    final response = await _send('GET', uri);
    return _decode<Contest>(response, uri, Contest.fromJson);
  }

  /// `GET /api/v1/contests/{id}/audit-events` — the contest's audit events,
  /// newest first, optionally only those of [action], at most [limit], after
  /// the first [offset] (which needs a [limit]).
  Future<List<AuditEventDto>> auditEvents(
    Id id, {
    AuditAction? action,
    int? limit,
    int? offset,
  }) async {
    final uri = _resolve('/api/v1/contests/${id.value}/audit-events').replace(
      queryParameters: {
        if (action != null) 'action': action.text,
        if (limit != null) 'limit': '$limit',
        if (offset != null) 'offset': '$offset',
      },
    );
    final response = await _send('GET', uri);
    return _decode<List<AuditEventDto>>(
      response,
      uri,
      (json) => [
        for (final item in json['audit_events'] as List<dynamic>)
          AuditEventDto.fromJson(item as Map<String, dynamic>),
      ],
    );
  }

  /// `POST /api/v1/contests` — creates a contest owned by the caller.
  ///
  /// Repeating the same [request] returns the contest it created; the same
  /// id with different content is an [ApiHttpError] with status 409.
  Future<Contest> createContest(CreateContestRequest request) async {
    final uri = _resolve('/api/v1/contests');
    final response = await _send('POST', uri, body: request.toJson());
    return _decode<Contest>(response, uri, Contest.fromJson);
  }

  /// `PUT /api/v1/contests/{id}` — replaces the identity, schedule and
  /// location of contest [id].
  Future<Contest> updateContest(Id id, UpdateContestRequest request) async {
    final uri = _resolve('/api/v1/contests/${id.value}');
    final response = await _send('PUT', uri, body: request.toJson());
    return _decode<Contest>(response, uri, Contest.fromJson);
  }

  /// `POST /api/v1/contests/{id}/actions` — applies a director action such as
  /// completing or locking the contest.
  ///
  /// The result carries the server's `public_update_warning` when the
  /// public results update that the action triggered failed.
  Future<ContestActionResult> applyContestAction(
    Id id,
    ContestActionRequest request,
  ) async {
    final uri = _resolve('/api/v1/contests/${id.value}/actions');
    final response = await _send('POST', uri, body: request.toJson());
    return _decode<ContestActionResult>(
      response,
      uri,
      (json) => ContestActionResult(
        contest: Contest.fromJson(json),
        publicUpdateWarning: json['public_update_warning'] as String?,
      ),
    );
  }

  /// `GET /api/v1/contests/{id}/configuration` — the latest configuration
  /// revision of contest [id].
  ///
  /// A contest with no configuration yet is an [ApiHttpError] with status
  /// 404.
  Future<ContestConfigurationRevision> configuration(Id id) async {
    final uri = _resolve('/api/v1/contests/${id.value}/configuration');
    final response = await _send('GET', uri);
    return _decode<ContestConfigurationRevision>(
      response,
      uri,
      ContestConfigurationRevision.fromJson,
    );
  }

  /// `GET /api/v1/contests/{id}/configuration/revisions` — every
  /// configuration revision of contest [id], oldest first.
  Future<List<ContestConfigurationRevision>> configurationRevisions(
    Id id,
  ) async {
    final uri = _resolve(
      '/api/v1/contests/${id.value}/configuration/revisions',
    );
    final response = await _send('GET', uri);
    return _decode<List<ContestConfigurationRevision>>(
      response,
      uri,
      (json) => [
        for (final item in json['revisions'] as List<dynamic>)
          ContestConfigurationRevision.fromJson(item as Map<String, dynamic>),
      ],
    );
  }

  /// `POST /api/v1/contests/{id}/configuration` — stores the next
  /// configuration revision and returns it with the contest as it is after
  /// the change (the contest's revision and lifecycle state may have moved).
  Future<SavedConfiguration> saveConfiguration(
    Id id,
    SaveConfigurationRequest request,
  ) async {
    final uri = _resolve('/api/v1/contests/${id.value}/configuration');
    final response = await _send('POST', uri, body: request.toJson());
    return _decode<SavedConfiguration>(
      response,
      uri,
      SavedConfiguration.fromJson,
    );
  }

  /// `GET /api/v1/participants` — the caller's participant profiles.
  Future<List<ParticipantProfile>> participants() async {
    final uri = _resolve('/api/v1/participants');
    final response = await _send('GET', uri);
    return _decode<List<ParticipantProfile>>(
      response,
      uri,
      (json) => [
        for (final item in json['participants'] as List<dynamic>)
          ParticipantProfile.fromJson(item as Map<String, dynamic>),
      ],
    );
  }

  /// `POST /api/v1/participants/import` — saves the pilots of a reviewed
  /// import file in one transaction: new profiles and updates of existing
  /// ones. Nothing is saved when any part is refused: a 409
  /// `import_review_changed` (a participant changed since the review) or
  /// `stale_revision`, a 400 for an invalid pilot or more than
  /// [ImportPilotsRequest.maxSelections] pilots.
  Future<ImportPilotsResponse> importPilots(ImportPilotsRequest request) async {
    final uri = _resolve('/api/v1/participants/import');
    final response = await _send('POST', uri, body: request.toJson());
    return _decode<ImportPilotsResponse>(
      response,
      uri,
      ImportPilotsResponse.fromJson,
    );
  }

  /// `GET /api/v1/contests/{id}/participants` — only the profiles of the
  /// people in contest [id], instead of the whole directory.
  Future<List<ParticipantProfile>> contestParticipants(Id id) async {
    final uri = _resolve('/api/v1/contests/${id.value}/participants');
    final response = await _send('GET', uri);
    return _decode<List<ParticipantProfile>>(
      response,
      uri,
      (json) => [
        for (final item in json['participants'] as List<dynamic>)
          ParticipantProfile.fromJson(item as Map<String, dynamic>),
      ],
    );
  }

  /// `GET /api/v1/contests/{id}/report-data` — what the reports read, in one
  /// request. With no arguments, the facts every report needs; with [asOfRound]
  /// or [rounds] it adds the stored standings and the flight results of those
  /// rounds, and with [facts] false it leaves the facts out (the official
  /// scores still come when [scores] is true).
  Future<ReportData> reportData(
    Id id, {
    bool facts = true,
    bool scores = false,
    int? asOfRound,
    List<int> rounds = const [],
  }) async {
    final standings = asOfRound != null || rounds.isNotEmpty;
    final uri = _resolve('/api/v1/contests/${id.value}/report-data').replace(
      queryParameters: {
        'include': [
          if (facts) 'facts',
          if (scores) 'scores',
          if (standings) 'standings',
        ].join(','),
        if (asOfRound != null) 'asOfRound': '$asOfRound',
        if (rounds.isNotEmpty) 'rounds': rounds.join(','),
      },
    );
    final response = await _send('GET', uri);
    return _decode<ReportData>(response, uri, ReportData.fromJson);
  }

  /// `GET /api/v1/participants/{id}` — one of the caller's profiles.
  Future<ParticipantProfile> participant(Id id) async {
    final uri = _resolve('/api/v1/participants/${id.value}');
    final response = await _send('GET', uri);
    return _decode<ParticipantProfile>(
      response,
      uri,
      ParticipantProfile.fromJson,
    );
  }

  /// `POST /api/v1/participants` — creates a profile owned by the caller.
  ///
  /// Repeating the same [request] returns the profile it created; the same id
  /// with different content is an [ApiHttpError] with status 409.
  ///
  /// With [forContest] the profile is made for that contest: when the contest
  /// was imported for inspection the profile belongs to the contest's owner,
  /// so it can be added to it. Elsewhere the parameter changes nothing.
  Future<ParticipantProfile> createParticipant(
    CreateParticipantRequest request, {
    Id? forContest,
  }) async {
    final uri = _resolve('/api/v1/participants${_forContest(forContest)}');
    final response = await _send('POST', uri, body: request.toJson());
    return _decode<ParticipantProfile>(
      response,
      uri,
      ParticipantProfile.fromJson,
    );
  }

  /// `PUT /api/v1/participants/{id}` — replaces the details of profile [id].
  Future<ParticipantProfile> updateParticipant(
    Id id,
    UpdateParticipantRequest request,
  ) async {
    final uri = _resolve('/api/v1/participants/${id.value}');
    final response = await _send('PUT', uri, body: request.toJson());
    return _decode<ParticipantProfile>(
      response,
      uri,
      ParticipantProfile.fromJson,
    );
  }

  /// `DELETE /api/v1/participants/{id}` — deletes profile [id].
  ///
  /// A profile that is in a contest is an [ApiHttpError] with status 409.
  Future<void> deleteParticipant(Id id) async {
    await _send('DELETE', _resolve('/api/v1/participants/${id.value}'));
  }

  /// `GET /api/v1/landing-tables` — the system landing tables and the
  /// caller's own, each marked with whether it is in use.
  Future<List<LandingTableView>> landingTables() async {
    final uri = _resolve('/api/v1/landing-tables');
    final response = await _send('GET', uri);
    return _decode<List<LandingTableView>>(
      response,
      uri,
      (json) => [
        for (final item in json['landing_tables'] as List<dynamic>)
          LandingTableView.fromJson(item as Map<String, dynamic>),
      ],
    );
  }

  /// `POST /api/v1/landing-tables` — creates a landing table owned by the
  /// caller.
  ///
  /// [forContest] is as for [createParticipant].
  Future<LandingTableView> createLandingTable(
    CreateLandingTableRequest request, {
    Id? forContest,
  }) async {
    final uri = _resolve('/api/v1/landing-tables${_forContest(forContest)}');
    final response = await _send('POST', uri, body: request.toJson());
    return _decode<LandingTableView>(response, uri, LandingTableView.fromJson);
  }

  /// `DELETE /api/v1/landing-tables/{id}` — removes one of the caller's
  /// tables.
  ///
  /// A system table, or a table in use, is an [ApiHttpError] with status 409.
  Future<void> deleteLandingTable(Id id) async {
    await _send('DELETE', _resolve('/api/v1/landing-tables/${id.value}'));
  }

  /// `GET /api/v1/roles` — the system roles and the caller's own roles.
  Future<List<Role>> roles() async {
    final uri = _resolve('/api/v1/roles');
    final response = await _send('GET', uri);
    return _decode<List<Role>>(
      response,
      uri,
      (json) => [
        for (final item in json['roles'] as List<dynamic>)
          Role.fromJson(item as Map<String, dynamic>),
      ],
    );
  }

  /// `POST /api/v1/roles` — adds a non-flier role owned by the caller.
  ///
  /// Repeating the same [request] returns the role it created. A name the
  /// caller already has is an [ApiHttpError] with status 409.
  ///
  /// [forContest] is as for [createParticipant].
  Future<Role> createRole(CreateRoleRequest request, {Id? forContest}) async {
    final uri = _resolve('/api/v1/roles${_forContest(forContest)}');
    final response = await _send('POST', uri, body: request.toJson());
    return _decode<Role>(response, uri, Role.fromJson);
  }

  /// `POST /api/v1/account/local-claims` — claims the installation's Local
  /// account [request] into the signed-in account.
  ///
  /// Repeating a claim for the same account returns the same answer. A Local
  /// account another account claimed is an [ApiHttpError] with status 409.
  Future<LocalAccountClaimDto> claimLocalAccount(
    ClaimLocalAccountRequest request,
  ) async {
    final uri = _resolve('/api/v1/account/local-claims');
    final response = await _send('POST', uri, body: request.toJson());
    return _decode<LocalAccountClaimDto>(
      response,
      uri,
      LocalAccountClaimDto.fromJson,
    );
  }

  /// `GET /api/v1/account/participations` — the contests the signed-in
  /// account reaches through its confirmed links, newest first.
  Future<AccountParticipationsDto> accountParticipations() async {
    final uri = _resolve('/api/v1/account/participations');
    final response = await _send('GET', uri);
    return _decode<AccountParticipationsDto>(
      response,
      uri,
      AccountParticipationsDto.fromJson,
    );
  }

  /// `GET /api/v1/account/history` — one page of the finished contests the
  /// signed-in account reaches through its confirmed links, newest first.
  /// [AccountHistoryDto.nextOffset] is the [offset] of the next page.
  Future<AccountHistoryDto> accountHistory({int? limit, int offset = 0}) async {
    final query = {
      if (limit != null) 'limit': '$limit',
      if (offset != 0) 'offset': '$offset',
    };
    var uri = _resolve('/api/v1/account/history');
    if (query.isNotEmpty) uri = uri.replace(queryParameters: query);
    final response = await _send('GET', uri);
    return _decode<AccountHistoryDto>(
      response,
      uri,
      AccountHistoryDto.fromJson,
    );
  }

  /// `GET /api/v1/account/link-candidates` — the "Is this you?" matches of
  /// the account's verified email; empty when there are none.
  Future<LinkCandidatesDto> linkCandidates() async {
    final uri = _resolve('/api/v1/account/link-candidates');
    final response = await _send('GET', uri);
    return _decode<LinkCandidatesDto>(
      response,
      uri,
      LinkCandidatesDto.fromJson,
    );
  }

  /// `POST /api/v1/account/link-candidates/{id}/confirm` — says the
  /// candidate [candidateId] is the caller. Repeating it returns the same
  /// link. Another account that holds the pilot is an [ApiHttpError] with
  /// status 409 (`already_linked`); a candidate that is not (or no longer)
  /// one is status 404 (`link_not_found`).
  Future<AccountLinkDto> confirmLinkCandidate(Id candidateId) async {
    final uri = _resolve(
      '/api/v1/account/link-candidates/${candidateId.value}/confirm',
    );
    final response = await _send('POST', uri);
    return _decode<AccountLinkDto>(response, uri, AccountLinkDto.fromJson);
  }

  /// `POST /api/v1/account/link-candidates/{id}/decline` — says the
  /// candidate [candidateId] is not the caller, so it is not offered again.
  /// Repeating it changes nothing.
  Future<void> declineLinkCandidate(Id candidateId) async {
    await _send(
      'POST',
      _resolve('/api/v1/account/link-candidates/${candidateId.value}/decline'),
    );
  }

  /// `GET /api/v1/account/links` — the caller's confirmed links.
  Future<AccountLinksDto> accountLinks() async {
    final uri = _resolve('/api/v1/account/links');
    final response = await _send('GET', uri);
    return _decode<AccountLinksDto>(response, uri, AccountLinksDto.fromJson);
  }

  /// `POST /api/v1/account/links/{id}/end` — ends the caller's link
  /// [linkId]. Ending an ended link returns it unchanged; a link that is not
  /// the caller's is an [ApiHttpError] with status 404 (`link_not_found`).
  Future<AccountLinkDto> endAccountLink(Id linkId) async {
    final uri = _resolve('/api/v1/account/links/${linkId.value}/end');
    final response = await _send('POST', uri);
    return _decode<AccountLinkDto>(response, uri, AccountLinkDto.fromJson);
  }

  /// `POST /api/v1/account/invitation-claims` — the signed-in pilot opens an
  /// invitation link: the account is linked to the pilot the link is for, the
  /// guest entries are claimed, and the answer is the session to keep,
  /// acting as the account. Needs the account token. The credential is a
  /// secret: never log it.
  ///
  /// A link that does not open is an [ApiHttpError] whose
  /// [ApiHttpError.participantError] has code `invalid_invitation`; a pilot
  /// another account already holds is status 409 (`already_linked`).
  Future<ResolveInvitationResponse> claimInvitation(
    ResolveInvitationRequest request,
  ) async {
    final uri = _resolve('/api/v1/account/invitation-claims');
    final response = await _send('POST', uri, body: request.toJson());
    return _decode<ResolveInvitationResponse>(
      response,
      uri,
      ResolveInvitationResponse.fromJson,
    );
  }

  /// `POST /api/v1/account/participations/{id}/session` — opens a contest of
  /// the participations list: the session, acting as the account. A
  /// participation that is not on the caller's list is an [ApiHttpError]
  /// with status 404 (`link_not_found`). [participationId] is the id the
  /// list gave; a text that is not an id throws [FormatException] before any
  /// request.
  Future<ResolveInvitationResponse> openAccountParticipation(
    String participationId,
  ) async {
    final uri = _resolve(
      '/api/v1/account/participations/${Id.parse(participationId).value}/'
      'session',
    );
    final response = await _send('POST', uri);
    return _decode<ResolveInvitationResponse>(
      response,
      uri,
      ResolveInvitationResponse.fromJson,
    );
  }

  /// `GET /api/v1/account` — the id of the account the caller acts as: the
  /// id the audit trail records as the actor of the caller's actions. It is
  /// not the sign-in identity's subject.
  Future<Id> accountId() async {
    final uri = _resolve('/api/v1/account');
    final response = await _send('GET', uri);
    return _decode<Id>(
      response,
      uri,
      (json) => Id.parse(json['account_id'] as String),
    );
  }

  /// `GET /api/v1/account/preferences` — the signed-in account's preferred
  /// time zone and locale; a field is null until chosen.
  Future<AccountPreferences> getAccountPreferences() async {
    final uri = _resolve('/api/v1/account/preferences');
    final response = await _send('GET', uri);
    return _decode<AccountPreferences>(
      response,
      uri,
      AccountPreferences.fromJson,
    );
  }

  /// `PUT /api/v1/account/preferences` — replaces the signed-in account's
  /// preferences with [preferences]; a null field clears that choice.
  ///
  /// An unknown time zone or unsupported locale is an [ApiHttpError] with
  /// status 400.
  Future<AccountPreferences> updateAccountPreferences(
    AccountPreferences preferences,
  ) async {
    final uri = _resolve('/api/v1/account/preferences');
    final response = await _send('PUT', uri, body: preferences.toJson());
    return _decode<AccountPreferences>(
      response,
      uri,
      AccountPreferences.fromJson,
    );
  }

  /// `GET /api/v1/account/directory-entry` — the details the signed-in
  /// account offers contest directors (`entry` is null until it has made
  /// them), with the account's own name to start from.
  ///
  /// A guest, local or deleted account is an [ApiHttpError] with status 403.
  Future<DirectoryEntryStateDto> getDirectoryEntry() async {
    final uri = _resolve('/api/v1/account/directory-entry');
    final response = await _send('GET', uri);
    return _decode<DirectoryEntryStateDto>(
      response,
      uri,
      DirectoryEntryStateDto.fromJson,
    );
  }

  /// `PUT /api/v1/account/directory-entry` — creates the signed-in account's
  /// directory entry or replaces its details. Repeating it changes nothing.
  ///
  /// A blank name is an [ApiHttpError] with status 400; a guest, local or
  /// deleted account one with status 403.
  Future<DirectoryEntryStateDto> putDirectoryEntry(
    PutDirectoryEntryRequest request,
  ) async {
    final uri = _resolve('/api/v1/account/directory-entry');
    final response = await _send('PUT', uri, body: request.toJson());
    return _decode<DirectoryEntryStateDto>(
      response,
      uri,
      DirectoryEntryStateDto.fromJson,
    );
  }

  /// `POST /api/v1/directory/lookups` — the listed pilots whose [key] is
  /// exactly [value] (empty when there are none). Needs a signed-in director
  /// account; rate limited (status 429). A stored email is returned only for
  /// a pilot who made it visible.
  Future<DirectoryLookupResponse> lookupDirectory(
    DirectoryLookupRequest request,
  ) async {
    final uri = _resolve('/api/v1/directory/lookups');
    final response = await _send('POST', uri, body: request.toJson());
    return _decode<DirectoryLookupResponse>(
      response,
      uri,
      DirectoryLookupResponse.fromJson,
    );
  }

  /// `POST /api/v1/directory/copies` — links the pilot of the listed entry
  /// to the director's profile [DirectoryCopyRequest.profileId] and returns
  /// the details to copy. Repeating it changes nothing. A pilot who is not
  /// listed is status 404 (`link_not_found`); a profile owned by another
  /// director is 403 (`profile_not_owned`).
  Future<DirectoryMatchDto> copyDirectoryEntry(
    DirectoryCopyRequest request,
  ) async {
    final uri = _resolve('/api/v1/directory/copies');
    final response = await _send('POST', uri, body: request.toJson());
    return _decode<DirectoryMatchDto>(
      response,
      uri,
      DirectoryMatchDto.fromJson,
    );
  }

  /// `POST /api/v1/directory/refreshes` — the pilot's current details, for a
  /// profile this director copied them to. Writes nothing; status 404
  /// (`link_not_found`) for any other profile or an entry no longer listed.
  Future<DirectoryMatchDto> refreshDirectoryEntry(
    DirectoryCopyRequest request,
  ) async {
    final uri = _resolve('/api/v1/directory/refreshes');
    final response = await _send('POST', uri, body: request.toJson());
    return _decode<DirectoryMatchDto>(
      response,
      uri,
      DirectoryMatchDto.fromJson,
    );
  }

  /// `DELETE /api/v1/account/directory-entry` — removes the entry; nothing
  /// happens when there is none.
  Future<void> deleteDirectoryEntry() async {
    final uri = _resolve('/api/v1/account/directory-entry');
    await _send('DELETE', uri);
  }

  /// `PUT /api/v1/roles/{id}` — renames the caller's role [id].
  ///
  /// A system role is an [ApiHttpError] with status 409.
  Future<Role> renameRole(Id id, RenameRoleRequest request) async {
    final uri = _resolve('/api/v1/roles/${id.value}');
    final response = await _send('PUT', uri, body: request.toJson());
    return _decode<Role>(response, uri, Role.fromJson);
  }

  /// `DELETE /api/v1/roles/{id}` — deletes the caller's role [id].
  ///
  /// A system role, or a role a contest participant has, is an
  /// [ApiHttpError] with status 409.
  Future<void> deleteRole(Id id) async {
    await _send('DELETE', _resolve('/api/v1/roles/${id.value}'));
  }

  /// `GET /api/v1/roles/{id}/usage` — the contests with participants in role
  /// [id].
  Future<List<RoleUsage>> roleUsage(Id id) async {
    final uri = _resolve('/api/v1/roles/${id.value}/usage');
    final response = await _send('GET', uri);
    return _decode<List<RoleUsage>>(
      response,
      uri,
      (json) => [
        for (final item in json['usage'] as List<dynamic>)
          RoleUsage.fromJson(item as Map<String, dynamic>),
      ],
    );
  }

  /// `GET /api/v1/contests/{id}/participations` — who takes part in contest
  /// [id], in the order they were added.
  Future<List<ContestParticipation>> participations(Id id) async {
    final uri = _resolve('/api/v1/contests/${id.value}/participations');
    final response = await _send('GET', uri);
    return _decode<List<ContestParticipation>>(
      response,
      uri,
      (json) => [
        for (final item in json['participations'] as List<dynamic>)
          ContestParticipation.fromJson(item as Map<String, dynamic>),
      ],
    );
  }

  /// `GET /api/v1/contests/{id}/invitations` — the participations of contest
  /// [id] that have an active invitation, with the link each one's QR code
  /// carries, and whether the contest may issue more now. The hosted server
  /// answers 404 for a contest it has not synchronized.
  Future<ContestInvitationsDto> contestInvitations(Id id) async {
    final uri = _resolve('/api/v1/contests/${id.value}/invitations');
    final response = await _send('GET', uri);
    return _decode<ContestInvitationsDto>(
      response,
      uri,
      ContestInvitationsDto.fromJson,
    );
  }

  /// `POST /api/v1/contests/{id}/invitations` — issues an invitation for each
  /// participation in [request] that has none. Sends no email. Pilots that
  /// already have one keep it, so repeating changes nothing. All or nothing:
  /// a request that cannot complete is an error and issues nothing.
  Future<IssueInvitationsResponse> issueInvitations(
    Id id,
    IssueInvitationsRequest request,
  ) async {
    final uri = _resolve('/api/v1/contests/${id.value}/invitations');
    final response = await _send('POST', uri, body: request.toJson());
    return _decode<IssueInvitationsResponse>(
      response,
      uri,
      IssueInvitationsResponse.fromJson,
    );
  }

  /// `POST /api/v1/contests/{id}/invitations/regenerate` — replaces the
  /// active invitation of one participation with a new link. The old link and
  /// any guest session made from it stop working at once. Sends no email.
  /// Repeating the same request id returns the same new link.
  Future<ContestInvitationDto> regenerateInvitation(
    Id id,
    RegenerateInvitationRequest request,
  ) async {
    final uri = _resolve('/api/v1/contests/${id.value}/invitations/regenerate');
    final response = await _send('POST', uri, body: request.toJson());
    return _decode<ContestInvitationDto>(
      response,
      uri,
      ContestInvitationDto.fromJson,
    );
  }

  /// `POST /api/v1/contests/{id}/invitations/email` — emails the active
  /// invitation link of each pilot in [request] that has an address (#790).
  ///
  /// The link exists whatever the outcome. Repeating the same request id
  /// sends nothing again and returns the stored outcomes; a resend uses a new
  /// request id. A pilot that cannot be emailed comes back with a `skipped`
  /// reason. A server that cannot send email answers 409
  /// `email_not_available`.
  Future<EmailInvitationsResponse> emailInvitations(
    Id id,
    EmailInvitationsRequest request,
  ) async {
    final uri = _resolve('/api/v1/contests/${id.value}/invitations/email');
    final response = await _send('POST', uri, body: request.toJson());
    return _decode<EmailInvitationsResponse>(
      response,
      uri,
      EmailInvitationsResponse.fromJson,
    );
  }

  /// `GET /api/v1/contests/{id}/submissions/waiting` — the pilot submissions
  /// still waiting for the director, with who entered each and when (#1128).
  Future<WaitingSubmissionsDto> waitingSubmissions(Id id) async {
    final uri = _resolve('/api/v1/contests/${id.value}/submissions/waiting');
    final response = await _send('GET', uri);
    return _decode<WaitingSubmissionsDto>(
      response,
      uri,
      WaitingSubmissionsDto.fromJson,
    );
  }

  /// `GET /api/v1/contests/{id}/submissions/conflicts` — the participant
  /// submissions that lost to the director's score and were kept, with both
  /// values. With [pendingOnly] the acknowledged ones are left out. The
  /// installation's own service answers 409 `backend_only`.
  Future<SubmissionConflictsDto> submissionConflicts(
    Id id, {
    bool pendingOnly = false,
  }) async {
    final uri = _resolve(
      '/api/v1/contests/${id.value}/submissions/conflicts'
      '${pendingOnly ? '?pending=true' : ''}',
    );
    final response = await _send('GET', uri);
    return _decode<SubmissionConflictsDto>(
      response,
      uri,
      SubmissionConflictsDto.fromJson,
    );
  }

  /// `POST /api/v1/contests/{id}/submissions/conflicts/{conflictId}/acknowledge`
  /// — marks a kept submission reviewed. The record stays; repeating the
  /// request changes nothing.
  Future<SubmissionConflictDto> acknowledgeSubmissionConflict(
    Id id,
    Id conflictId,
  ) async {
    final uri = _resolve(
      '/api/v1/contests/${id.value}/submissions/conflicts/'
      '${conflictId.value}/acknowledge',
    );
    final response = await _send('POST', uri);
    return _decode<SubmissionConflictDto>(
      response,
      uri,
      SubmissionConflictDto.fromJson,
    );
  }

  /// `GET /api/v1/contests/{id}/reviews` — the open score review requests of
  /// contest [id], each with the proposed and the current score.
  Future<DirectorReviewsDto> directorReviews(Id id) async {
    final uri = _resolve('/api/v1/contests/${id.value}/reviews');
    final response = await _send('GET', uri);
    return _decode<DirectorReviewsDto>(
      response,
      uri,
      DirectorReviewsDto.fromJson,
    );
  }

  /// `POST /api/v1/contests/{id}/reviews/{reviewId}/decision` — approves,
  /// rejects or supersedes a review request. Repeating the same decision
  /// answers the first one. A refusal is an [ApiHttpError] (`review_decided`,
  /// `review_stale`, `score_locked`, ...).
  Future<DecideReviewResponse> decideReview(
    Id id,
    Id reviewId,
    DecideReviewRequest request,
  ) async {
    final uri = _resolve(
      '/api/v1/contests/${id.value}/reviews/${reviewId.value}/decision',
    );
    final response = await _send('POST', uri, body: request.toJson());
    return _decode<DecideReviewResponse>(
      response,
      uri,
      DecideReviewResponse.fromJson,
    );
  }

  /// `POST /api/v1/contests/{id}/participations` — adds one of the caller's
  /// profiles to contest [id].
  ///
  /// Repeating the same [request] returns the participation it created; the
  /// profile already being in the contest, or a Completed contest, is an
  /// [ApiHttpError] with status 409.
  Future<ContestParticipation> addParticipation(
    Id id,
    AddParticipationRequest request,
  ) async {
    final uri = _resolve('/api/v1/contests/${id.value}/participations');
    final response = await _send('POST', uri, body: request.toJson());
    return _decode<ContestParticipation>(
      response,
      uri,
      ContestParticipation.fromJson,
    );
  }

  /// `PUT /api/v1/contests/{id}/participations/{participationId}` — changes
  /// the role, classification or retirement of a participation. A changed
  /// retirement recalculates the results; when that fails the answer carries
  /// [ParticipationUpdateResult.recalculationWarning]. A pilot with no scores
  /// who becomes a non-flier gives up their matrix rows
  /// ([ParticipationUpdateResult.matrixRowsRemoved]).
  Future<ParticipationUpdateResult> updateParticipation(
    Id id,
    Id participationId,
    UpdateParticipationRequest request,
  ) async {
    final uri = _resolve(
      '/api/v1/contests/${id.value}/participations/${participationId.value}',
    );
    final response = await _send('PUT', uri, body: request.toJson());
    return _decode<ParticipationUpdateResult>(
      response,
      uri,
      ParticipationUpdateResult.fromJson,
    );
  }

  /// `DELETE /api/v1/contests/{id}/participations/{participationId}` —
  /// removes a participant from the contest.
  ///
  /// A pilot with matrix rows but no scores leaves with them
  /// ([ParticipationRemoveResult.matrixRowsRemoved]); the draw then needs
  /// redoing. One with a score is an [ApiHttpError] with status 409 and code
  /// `has_scores`.
  Future<ParticipationRemoveResult> removeParticipation(
    Id id,
    Id participationId,
  ) async {
    final uri = _resolve(
      '/api/v1/contests/${id.value}/participations/${participationId.value}',
    );
    final response = await _send('DELETE', uri);
    if (response.bodyBytes.isEmpty) return const ParticipationRemoveResult();
    return _decode<ParticipationRemoveResult>(
      response,
      uri,
      ParticipationRemoveResult.fromJson,
    );
  }

  /// `GET /api/v1/participants/{id}/models` — the models of profile [id], by
  /// name.
  Future<List<ModelCatalog>> profileModels(Id id) async {
    final uri = _resolve('/api/v1/participants/${id.value}/models');
    final response = await _send('GET', uri);
    return _decode<List<ModelCatalog>>(
      response,
      uri,
      (json) => [
        for (final item in json['models'] as List<dynamic>)
          ModelCatalog.fromJson(item as Map<String, dynamic>),
      ],
    );
  }

  /// `POST /api/v1/participants/{id}/models` — adds a model to profile [id].
  ///
  /// Repeating the same [request] returns the model it created; the same
  /// name and manufacturer already on the profile is an [ApiHttpError] with
  /// status 409.
  Future<ModelCatalog> addProfileModel(
    Id id,
    AddProfileModelRequest request,
  ) async {
    final uri = _resolve('/api/v1/participants/${id.value}/models');
    final response = await _send('POST', uri, body: request.toJson());
    return _decode<ModelCatalog>(response, uri, ModelCatalog.fromJson);
  }

  /// `PUT /api/v1/participants/{id}/models/{modelId}` — replaces the details
  /// of a model. A stale [UpdateProfileModelRequest.baseRevision] is an
  /// [ApiHttpError] with status 409.
  Future<ModelCatalog> updateProfileModel(
    Id id,
    Id modelId,
    UpdateProfileModelRequest request,
  ) async {
    final uri = _resolve(
      '/api/v1/participants/${id.value}/models/${modelId.value}',
    );
    final response = await _send('PUT', uri, body: request.toJson());
    return _decode<ModelCatalog>(response, uri, ModelCatalog.fromJson);
  }

  /// `DELETE /api/v1/participants/{id}/models/{modelId}` — removes a model
  /// from the profile. Contest entries keep their own copy.
  Future<void> removeProfileModel(Id id, Id modelId) async {
    await _send(
      'DELETE',
      _resolve('/api/v1/participants/${id.value}/models/${modelId.value}'),
    );
  }

  /// `GET /api/v1/contests/{id}/model-links` — the models of every pilot of
  /// contest [id].
  Future<List<ContestModelLink>> modelLinks(Id id) async {
    final uri = _resolve('/api/v1/contests/${id.value}/model-links');
    final response = await _send('GET', uri);
    return _decode<List<ContestModelLink>>(
      response,
      uri,
      (json) => [
        for (final item in json['model_links'] as List<dynamic>)
          ContestModelLink.fromJson(item as Map<String, dynamic>),
      ],
    );
  }

  /// `POST /api/v1/contests/{id}/participations/{participationId}/model-links`
  /// — adds a model to a pilot.
  ///
  /// Repeating the same [request] returns the link it created. A participant
  /// who is not a pilot is an [ApiHttpError] with status 400.
  Future<ContestModelLink> addModelLink(
    Id id,
    Id participationId,
    AddModelLinkRequest request,
  ) async {
    final uri = _resolve(
      '/api/v1/contests/${id.value}/participations/'
      '${participationId.value}/model-links',
    );
    final response = await _send('POST', uri, body: request.toJson());
    return _decode<ContestModelLink>(response, uri, ContestModelLink.fromJson);
  }

  /// `PUT /api/v1/contests/{id}/model-links/{linkId}` — replaces the details
  /// of a pilot's model. A stale [UpdateModelLinkRequest.baseRevision] is an
  /// [ApiHttpError] with status 409.
  Future<ContestModelLink> updateModelLink(
    Id id,
    Id linkId,
    UpdateModelLinkRequest request,
  ) async {
    final uri = _resolve(
      '/api/v1/contests/${id.value}/model-links/${linkId.value}',
    );
    final response = await _send('PUT', uri, body: request.toJson());
    return _decode<ContestModelLink>(response, uri, ContestModelLink.fromJson);
  }

  /// `DELETE /api/v1/contests/{id}/model-links/{linkId}` — removes a model
  /// from a pilot.
  Future<void> removeModelLink(Id id, Id linkId) async {
    await _send(
      'DELETE',
      _resolve('/api/v1/contests/${id.value}/model-links/${linkId.value}'),
    );
  }

  /// `GET /api/v1/contests/{id}/teams` — the teams of contest [id], by name.
  Future<List<Team>> teams(Id id) async {
    final uri = _resolve('/api/v1/contests/${id.value}/teams');
    final response = await _send('GET', uri);
    return _decode<List<Team>>(
      response,
      uri,
      (json) => [
        for (final item in json['teams'] as List<dynamic>)
          Team.fromJson(item as Map<String, dynamic>),
      ],
    );
  }

  /// `POST /api/v1/contests/{id}/teams` — creates a team.
  ///
  /// Repeating the same [request] returns the team it created; the name
  /// already being used in the contest is an [ApiHttpError] with status 409.
  Future<Team> createTeam(Id id, CreateTeamRequest request) async {
    final uri = _resolve('/api/v1/contests/${id.value}/teams');
    final response = await _send('POST', uri, body: request.toJson());
    return _decode<Team>(response, uri, Team.fromJson);
  }

  /// `PUT /api/v1/contests/{id}/teams/{teamId}` — renames a team.
  Future<Team> updateTeam(Id id, Id teamId, UpdateTeamRequest request) async {
    final uri = _resolve('/api/v1/contests/${id.value}/teams/${teamId.value}');
    final response = await _send('PUT', uri, body: request.toJson());
    return _decode<Team>(response, uri, Team.fromJson);
  }

  /// `DELETE /api/v1/contests/{id}/teams/{teamId}` — deletes a team with its
  /// memberships.
  ///
  /// A team with pilots, once a matrix is drawn, is an [ApiHttpError] with
  /// status 409.
  Future<void> deleteTeam(Id id, Id teamId) async {
    await _send(
      'DELETE',
      _resolve('/api/v1/contests/${id.value}/teams/${teamId.value}'),
    );
  }

  /// `GET /api/v1/contests/{id}/team-memberships` — who is on which team in
  /// contest [id].
  Future<List<TeamMembership>> teamMemberships(Id id) async {
    final uri = _resolve('/api/v1/contests/${id.value}/team-memberships');
    final response = await _send('GET', uri);
    return _decode<List<TeamMembership>>(
      response,
      uri,
      (json) => [
        for (final item in json['team_memberships'] as List<dynamic>)
          TeamMembership.fromJson(item as Map<String, dynamic>),
      ],
    );
  }

  /// `POST /api/v1/contests/{id}/team-memberships` — puts a participant on a
  /// team.
  ///
  /// A participant already on a team is an [ApiHttpError] with status 409:
  /// take them off first. The result carries a notice when the recalculation
  /// that follows a team change failed.
  Future<TeamMembershipResult> addTeamMember(
    Id id,
    AddTeamMemberRequest request,
  ) async {
    final uri = _resolve('/api/v1/contests/${id.value}/team-memberships');
    final response = await _send('POST', uri, body: request.toJson());
    return _decode<TeamMembershipResult>(
      response,
      uri,
      TeamMembershipResult.fromJson,
    );
  }

  /// `DELETE /api/v1/contests/{id}/team-memberships/{membershipId}` — takes a
  /// participant off their team. Completes with a notice when the
  /// recalculation that follows a team change failed, otherwise `null`.
  Future<String?> removeTeamMember(Id id, Id membershipId) async {
    final response = await _send(
      'DELETE',
      _resolve(
        '/api/v1/contests/${id.value}/team-memberships/${membershipId.value}',
      ),
    );
    if (response.statusCode != 200 || response.bodyBytes.isEmpty) return null;
    final decoded = jsonDecode(utf8.decode(response.bodyBytes));
    return decoded is Map<String, dynamic>
        ? decoded['recalculation_warning'] as String?
        : null;
  }

  /// `GET /api/v1/contests/{id}/matrix` — the contest's current matrix:
  /// the latest finalized revision with its rounds, groups and assignments.
  /// Empty (no revision) until the first draw.
  Future<CurrentMatrix> matrix(Id id) async {
    final uri = _resolve('/api/v1/contests/${id.value}/matrix');
    final response = await _send('GET', uri);
    return _decode<CurrentMatrix>(response, uri, CurrentMatrix.fromJson);
  }

  /// `GET /api/v1/contests/{id}/matrix/revisions` — every matrix
  /// revision of contest [id], newest first; empty before the first draw.
  Future<List<MatrixRevisionSummary>> matrixRevisions(Id id) async {
    final uri = _resolve('/api/v1/contests/${id.value}/matrix/revisions');
    final response = await _send('GET', uri);
    return _decode<List<MatrixRevisionSummary>>(
      response,
      uri,
      (json) => [
        for (final item in json['revisions'] as List<dynamic>)
          MatrixRevisionSummary.fromJson(item as Map<String, dynamic>),
      ],
    );
  }

  /// `GET /api/v1/contests/{id}/matrix/revisions/{revisionId}` — one
  /// stored matrix revision with its rounds, groups and the original
  /// assignments the draw made, for a read-only history view.
  ///
  /// A contest or revision that does not exist, or a revision that belongs
  /// to a different contest, is an [ApiHttpError] with status 404.
  Future<CurrentMatrix> matrixRevision(Id id, Id revisionId) async {
    final uri = _resolve(
      '/api/v1/contests/${id.value}/matrix/revisions/${revisionId.value}',
    );
    final response = await _send('GET', uri);
    return _decode<CurrentMatrix>(response, uri, CurrentMatrix.fromJson);
  }

  /// `POST /api/v1/contests/{id}/matrix/draws` — draws and finalizes the
  /// first matrix.
  ///
  /// Repeating the same [request] returns the matrix it drew. A contest that
  /// is not being configured, is locked, or already has a matrix is an
  /// [ApiHttpError] with status 409; settings the draw cannot meet (no
  /// pilots, more groups than pilots, a team larger than the groups under
  /// team protection) are status 400.
  Future<CurrentMatrix> drawMatrix(Id id, DrawMatrixRequest request) async {
    final uri = _resolve('/api/v1/contests/${id.value}/matrix/draws');
    final response = await _send('POST', uri, body: request.toJson());
    return _decode<CurrentMatrix>(response, uri, CurrentMatrix.fromJson);
  }

  /// `GET /api/v1/contests/{id}/matrix/draws/{drawId}` — how far the draw
  /// started with request id [drawId] has come, or `null` when the server
  /// does not know that draw (it never started, or is long finished).
  Future<DrawStatusDto?> drawStatus(Id contestId, Id drawId) async {
    final uri = _resolve(
      '/api/v1/contests/${contestId.value}/matrix/draws/${drawId.value}',
    );
    try {
      final response = await _send('GET', uri);
      return _decode<DrawStatusDto>(response, uri, DrawStatusDto.fromJson);
    } on ApiHttpError catch (error) {
      if (error.statusCode == 404) return null;
      rethrow;
    }
  }

  /// `DELETE /api/v1/contests/{id}/matrix/draws/{drawId}` — cancels the draw
  /// started with request id [drawId] and returns its status, or `null` when
  /// the server does not know it. The draw request then fails with status 409
  /// and code `draw_cancelled`, and nothing about the contest changes. A draw
  /// that has already finished is not undone.
  Future<DrawStatusDto?> cancelDraw(Id contestId, Id drawId) async {
    final uri = _resolve(
      '/api/v1/contests/${contestId.value}/matrix/draws/${drawId.value}',
    );
    try {
      final response = await _send('DELETE', uri);
      return _decode<DrawStatusDto>(response, uri, DrawStatusDto.fromJson);
    } on ApiHttpError catch (error) {
      if (error.statusCode == 404) return null;
      rethrow;
    }
  }

  /// Moves the pilot of assignment [assignmentId] of contest [contestId] to
  /// another slot of the matrix and returns the current matrix.
  ///
  /// Repeating the same [request] changes nothing more. A move the contest
  /// cannot take (locked, a lane taken, a teammate in the group, a locked
  /// group or score without an override, nothing changed) is an
  /// [ApiHttpError] with status 409; a missing reason or a slot that does
  /// not exist is status 400.
  Future<CurrentMatrix> moveAssignment(
    Id contestId,
    Id assignmentId,
    MoveAssignmentRequest request,
  ) async {
    final uri = _resolve(
      '/api/v1/contests/${contestId.value}/matrix/assignments/'
      '${assignmentId.value}/moves',
    );
    final response = await _send('POST', uri, body: request.toJson());
    return _decode<CurrentMatrix>(response, uri, CurrentMatrix.fromJson);
  }

  /// Reads unfinished score writes before the director confirms cancellation.
  Future<({int scoreRevision, List<String> pendingIds})> pendingScoreWrites(
    Id contestId,
    Id assignmentId,
  ) async {
    final uri = _resolve(
      '/api/v1/contests/${contestId.value}/matrix/assignments/'
      '${assignmentId.value}/pending-score-writes',
    );
    final response = await _send('GET', uri);
    return _decode(
      response,
      uri,
      (json) => (
        scoreRevision: json['score_revision'] as int,
        pendingIds: (json['pending_score_write_ids'] as List).cast<String>(),
      ),
    );
  }

  /// Discards a score, or queues the request for the sync service to decide.
  /// Returns true when the request is queued.
  Future<bool> discardScore(
    Id contestId,
    Id assignmentId,
    MoveAssignmentRequest request,
  ) async {
    final uri = _resolve(
      '/api/v1/contests/${contestId.value}/matrix/assignments/'
      '${assignmentId.value}/moves',
    );
    final response = await _send('POST', uri, body: request.toJson());
    return _decode<bool>(response, uri, (json) => json['queued'] as bool);
  }

  /// `GET /api/v1/contests/{id}/scores` — every score slot of the contest's
  /// current matrix with its current official score, and the scored and
  /// total count of each round.
  Future<ContestScores> scores(Id id) async {
    final uri = _resolve('/api/v1/contests/${id.value}/scores');
    final response = await _send('GET', uri);
    return _decode<ContestScores>(response, uri, ContestScores.fromJson);
  }

  /// `POST /api/v1/contests/{id}/assignments/{assignmentId}/scores` — enters
  /// [request] as the official score of one pilot in one group, and returns
  /// the stored score with the calculated flight.
  ///
  /// Repeating the same `client_mutation_id` returns the first entry. A
  /// locked contest, group or score, a contest that is not being flown, or a
  /// slot whose score changed since it was read is an [ApiHttpError] with
  /// status 409; components the discipline refuses are status 400.
  ///
  /// The entry is followed by a recalculation, retried once. When it fails
  /// twice the score is still stored, the results read as stale, and
  /// [ScoreEntryResult.recalculationWarning] carries the notice (ticket 297).
  Future<ScoreEntryResult> enterScore(
    Id contestId,
    Id assignmentId,
    EnterScoreRequest request,
  ) async {
    final uri = _resolve(
      '/api/v1/contests/${contestId.value}/assignments/'
      '${assignmentId.value}/scores',
    );
    final response = await _send('POST', uri, body: request.toJson());
    return _decode<ScoreEntryResult>(response, uri, ScoreEntryResult.fromJson);
  }

  /// `POST /api/v1/contests/{id}/locks` — locks or unlocks one score, group
  /// or round, or (with `dry_run`) says what it would change. Refusals are
  /// [ApiHttpError]s: 409 `contest_locked`, `round_not_current`,
  /// `assignment_superseded` or `stale_revision`, 404 for an unknown target.
  Future<LockOutcome> changeLock(Id contestId, LockRequest request) async {
    final uri = _resolve('/api/v1/contests/${contestId.value}/locks');
    final response = await _send('POST', uri, body: request.toJson());
    return _decode<LockOutcome>(response, uri, LockOutcome.fromJson);
  }

  /// `POST /api/v1/contests/{id}/assignments/{assignmentId}/scores/official`
  /// — accepts the stored participant submission named by [request] as the
  /// official score. A source or score revision that is no longer current is
  /// an [ApiHttpError] with status 409; a locked slot is 409 as well.
  Future<PromotionDecision> promoteScore(
    Id contestId,
    Id assignmentId,
    PromoteScoreRequest request,
  ) async {
    final uri = _resolve(
      '/api/v1/contests/${contestId.value}/assignments/'
      '${assignmentId.value}/scores/official',
    );
    final response = await _send('POST', uri, body: request.toJson());
    return _decode<PromotionDecision>(
      response,
      uri,
      PromotionDecision.fromJson,
    );
  }

  /// `POST /api/v1/contests/{id}/rounds/{roundId}/groups/{group}/scores/official`
  /// — accepts the stored submissions named by [request] as official. A slot
  /// that is stale, locked or invalid is refused on its own outcome and the
  /// others still go ahead; live slots the request did not name are listed in
  /// [GroupPromotionResult.notRequested] and left alone.
  Future<GroupPromotionResult> promoteGroup(
    Id contestId,
    Id roundId,
    int group,
    PromoteGroupRequest request,
  ) async {
    final uri = _resolve(
      '/api/v1/contests/${contestId.value}/rounds/${roundId.value}/groups/'
      '$group/scores/official',
    );
    final response = await _send('POST', uri, body: request.toJson());
    return _decode<GroupPromotionResult>(
      response,
      uri,
      GroupPromotionResult.fromJson,
    );
  }

  /// `POST /api/v1/contests/{id}/scores/bulk` — enters the scores of several
  /// slots at once. The entries are stored together, then the results are
  /// recalculated once. An entry that is refused (stale revision, locked,
  /// invalid) is reported on its own outcome and the others still save.
  Future<EnterScoresResult> enterScores(
    Id contestId,
    EnterScoresRequest request,
  ) async {
    final uri = _resolve('/api/v1/contests/${contestId.value}/scores/bulk');
    final response = await _send('POST', uri, body: request.toJson());
    return _decode<EnterScoresResult>(
      response,
      uri,
      EnterScoresResult.fromJson,
    );
  }

  /// `GET /api/v1/contests/{id}/assignments/{assignmentId}/scores/history` —
  /// every submission to one slot, oldest first: the official revisions with
  /// their reasons, and the attempts that never became official.
  Future<ScoreHistory> scoreHistory(Id id, Id assignmentId) async {
    final uri = _resolve(
      '/api/v1/contests/${id.value}/assignments/'
      '${assignmentId.value}/scores/history',
    );
    final response = await _send('GET', uri);
    return _decode<ScoreHistory>(response, uri, ScoreHistory.fromJson);
  }

  /// `GET /api/v1/contests/{id}/results` - the standings and team totals as
  /// of the latest scored round, or as of [asOfRound] when given (the stored
  /// standing of that round). `preliminary` is set while rounds are unscored
  /// or the stored results are stale.
  ///
  /// A round with no standing is an [ApiHttpError] with status 400.
  Future<ContestResults> results(Id id, {int? asOfRound}) async {
    final uri = _resolve('/api/v1/contests/${id.value}/results').replace(
      queryParameters: asOfRound == null ? null : {'asOfRound': '$asOfRound'},
    );
    final response = await _send('GET', uri);
    return _decode<ContestResults>(response, uri, ContestResults.fromJson);
  }

  /// `GET /api/v1/contests/{id}/re-flights` — every re-flight of the
  /// contest, cancelled ones included.
  Future<List<ReFlight>> reFlights(Id id) async =>
      (await reFlightList(id)).reFlights;

  /// [reFlights] together with who claimed each.
  Future<ReFlightList> reFlightList(Id id) async {
    final uri = _resolve('/api/v1/contests/${id.value}/re-flights');
    final response = await _send('GET', uri);
    return _decode<ReFlightList>(response, uri, ReFlightList.fromJson);
  }

  /// `POST /api/v1/contests/{id}/re-flights/group` — re-flies a whole group
  /// and returns the re-flight, ready to fly.
  Future<ReFlight> reFlyGroup(Id id, ReFlyGroupRequest request) async {
    final uri = _resolve('/api/v1/contests/${id.value}/re-flights/group');
    final response = await _send('POST', uri, body: request.toJson());
    return _decode<ReFlight>(response, uri, ReFlight.fromJson);
  }

  /// `POST /api/v1/contests/{id}/re-flights/{reFlightId}/cancel` — cancels a
  /// re-flight and returns it. Repeating it changes nothing more.
  Future<ReFlight> cancelReFlight(
    Id id,
    Id reFlightId,
    CancelReFlightRequest request,
  ) async {
    final uri = _resolve(
      '/api/v1/contests/${id.value}/re-flights/${reFlightId.value}/cancel',
    );
    final response = await _send('POST', uri, body: request.toJson());
    return _decode<ReFlight>(response, uri, ReFlight.fromJson);
  }

  /// `GET /api/v1/contests/{id}/re-flights/move-targets` — the regular
  /// groups of the round of [assignmentId], as places for that pilot to fly a
  /// re-flight.
  Future<List<ReFlightMoveTargetView>> reFlightMoveTargets(
    Id id,
    Id assignmentId,
  ) async {
    final uri = _resolve(
      '/api/v1/contests/${id.value}/re-flights/move-targets'
      '?assignment_id=${assignmentId.value}',
    );
    final response = await _send('GET', uri);
    return _decode<List<ReFlightMoveTargetView>>(
      response,
      uri,
      (json) => [
        for (final item in json['targets'] as List<dynamic>)
          ReFlightMoveTargetView.fromJson(item as Map<String, dynamic>),
      ],
    );
  }

  /// `POST /api/v1/contests/{id}/re-flights/move` — awards a re-flight in
  /// another group of the round and returns the re-flight, ready to fly.
  Future<ReFlight> reFlyMove(Id id, MoveReFlightRequest request) async {
    final uri = _resolve('/api/v1/contests/${id.value}/re-flights/move');
    final response = await _send('POST', uri, body: request.toJson());
    return _decode<ReFlight>(response, uri, ReFlight.fromJson);
  }

  /// `GET /api/v1/contests/{id}/re-flights/draw-context` — what a drawn
  /// re-flight group of the round [roundId] can be made of.
  Future<ReFlightDrawContextView> reFlightDrawContext(Id id, Id roundId) async {
    final uri = _resolve(
      '/api/v1/contests/${id.value}/re-flights/draw-context'
      '?round_id=${roundId.value}',
    );
    final response = await _send('GET', uri);
    return _decode<ReFlightDrawContextView>(
      response,
      uri,
      ReFlightDrawContextView.fromJson,
    );
  }

  /// `POST /api/v1/contests/{id}/re-flights/draw` — creates a drawn
  /// re-flight group and returns the re-flight, ready to fly.
  Future<ReFlight> createRandomDraw(
    Id id,
    CreateRandomDrawRequest request,
  ) async {
    final uri = _resolve('/api/v1/contests/${id.value}/re-flights/draw');
    final response = await _send('POST', uri, body: request.toJson());
    return _decode<ReFlight>(response, uri, ReFlight.fromJson);
  }

  /// `GET /api/v1/contests/{id}/results/rounds/{ordinal}` — every flight
  /// result of one round, grouped by group. A round that does not exist is an
  /// [ApiHttpError] with status 400.
  Future<RoundResults> roundResults(Id id, int ordinal) async {
    final uri = _resolve(
      '/api/v1/contests/${id.value}/results/rounds/$ordinal',
    );
    final response = await _send('GET', uri);
    return _decode<RoundResults>(response, uri, RoundResults.fromJson);
  }

  /// `POST /api/v1/contests/{id}/results/recalculation` — rebuilds the
  /// results from the official scores now and returns them. A contest that
  /// has no configuration, or whose discipline is not calculated yet, is an
  /// [ApiHttpError] with status 409.
  Future<ContestResults> recalculateResults(Id id) async {
    final uri = _resolve('/api/v1/contests/${id.value}/results/recalculation');
    final response = await _send('POST', uri);
    return _decode<ContestResults>(response, uri, ContestResults.fromJson);
  }

  /// `POST /api/v1/contests/{id}/publication` — publishes the contest as it
  /// is now and returns the publication (`publication_id`, `visibility` and
  /// a summary of the `current_projection`).
  ///
  /// The first publish is Unlisted. Repeating the same `client_mutation_id`
  /// returns the first projection. Only the contest's director may publish
  /// (403); a contest that changed since `source_contest_revision`
  /// (`stale_source_revision`), stale results (`results_stale`), a delisted
  /// publication or a contest not ready to publish is an [ApiHttpError] with
  /// status 409. The embedded server answers 409 `publishing_not_available`.
  Future<Map<String, Object?>> publishContest(
    Id contestId,
    PublishContestRequest request,
  ) async {
    final uri = _resolve('/api/v1/contests/${contestId.value}/publication');
    final response = await _send('POST', uri, body: request.toJson());
    return _decode<Map<String, Object?>>(response, uri, (json) => json);
  }

  /// `GET /api/v1/contests/{id}/publication` — the director's view of the
  /// publication. A contest that was never published is a 404.
  Future<Map<String, Object?>> publication(Id contestId) async {
    final uri = _resolve('/api/v1/contests/${contestId.value}/publication');
    final response = await _send('GET', uri);
    return _decode<Map<String, Object?>>(response, uri, (json) => json);
  }

  /// `PATCH /api/v1/contests/{id}/publication/visibility` — switches the
  /// publication between `Unlisted` and `Public`. A delisted publication is
  /// an [ApiHttpError] with status 409.
  Future<Map<String, Object?>> setPublicationVisibility(
    Id contestId,
    SetVisibilityRequest request,
  ) async {
    final uri = _resolve(
      '/api/v1/contests/${contestId.value}/publication/visibility',
    );
    final response = await _send('PATCH', uri, body: request.toJson());
    return _decode<Map<String, Object?>>(response, uri, (json) => json);
  }

  /// `GET /api/v1/contests/{id}/publication/projections` — the projections
  /// of the publication, newest first, each with who published it (see
  /// [PublicationHistoryEntryDto]). [limit] is at most 100. An unpublished
  /// contest is a 404.
  Future<List<PublicationHistoryEntryDto>> publicationProjections(
    Id contestId, {
    int? limit,
    int? offset,
  }) async {
    final uri =
        _resolve('/api/v1/contests/${contestId.value}/publication/projections')
            .replace(
              queryParameters: {
                'limit': ?limit?.toString(),
                'offset': ?offset?.toString(),
              },
            );
    final response = await _send('GET', uri);
    return _decode<List<PublicationHistoryEntryDto>>(
      response,
      uri,
      (json) => [
        for (final item in json['projections'] as List<dynamic>)
          PublicationHistoryEntryDto.fromJson(item as Map<String, dynamic>),
      ],
    );
  }

  /// `POST /api/v1/contests/{id}/publication/delist-requests` — asks a
  /// system administrator to remove the publication from public view.
  /// Repeating it while a request is pending returns that request. A
  /// delisted publication is a 409; the embedded server answers 409
  /// `publishing_not_available`.
  Future<DelistRequest> requestDelisting(Id contestId, {String? reason}) async {
    final uri = _resolve(
      '/api/v1/contests/${contestId.value}/publication/delist-requests',
    );
    final response = await _send(
      'POST',
      uri,
      body: RequestDelistingRequest(reason: reason).toJson(),
    );
    return _decode<DelistRequest>(response, uri, DelistRequest.fromJson);
  }

  /// `GET .../publication/delist-requests/current` — the latest delist
  /// request, in any state; 404 when there is none.
  Future<DelistRequest> currentDelistRequest(Id contestId) async {
    final uri = _resolve(
      '/api/v1/contests/${contestId.value}/publication/delist-requests/current',
    );
    final response = await _send('GET', uri);
    return _decode<DelistRequest>(response, uri, DelistRequest.fromJson);
  }

  /// `DELETE .../publication/delist-requests/current` — withdraws the
  /// pending delist request; 404 when none is pending.
  Future<DelistRequest> withdrawDelistRequest(Id contestId) async {
    final uri = _resolve(
      '/api/v1/contests/${contestId.value}/publication/delist-requests/current',
    );
    final response = await _send('DELETE', uri);
    return _decode<DelistRequest>(response, uri, DelistRequest.fromJson);
  }

  /// `GET /public/publications` — the Public publications by contest start,
  /// newest first, with no sign-in. [name] and [venue] match as
  /// case-insensitive substrings; [from] and [to] bound the contest start day
  /// (inclusive, UTC; without [to] the server lists only contests starting
  /// through the coming Sunday). [limit] is at most 100 (the server's default
  /// is 50) and [offset] skips the first entries.
  ///
  /// A server that does not publish contests is an [ApiHttpError] with status
  /// 409 and code `publishing_not_available`.
  Future<List<PublicPublicationSummaryDto>> publicPublications({
    String? name,
    String? venue,
    DateTime? from,
    DateTime? to,
    int? limit,
    int? offset,
  }) async {
    String day(DateTime d) => d.toUtc().toIso8601String().substring(0, 10);
    final query = <String, String>{
      'name': ?name,
      'venue': ?venue,
      'from': ?(from == null ? null : day(from)),
      'to': ?(to == null ? null : day(to)),
      'limit': ?limit?.toString(),
      'offset': ?offset?.toString(),
    };
    var uri = _resolve('/public/publications');
    if (query.isNotEmpty) uri = uri.replace(queryParameters: query);
    final response = await _send('GET', uri);
    return _decode<List<PublicPublicationSummaryDto>>(
      response,
      uri,
      (json) => [
        for (final item in json['publications'] as List<dynamic>)
          PublicPublicationSummaryDto.fromJson(item as Map<String, dynamic>),
      ],
    );
  }

  /// `GET /public/publications/{id}` — the current projection of a Public or
  /// Unlisted publication, with no sign-in.
  ///
  /// An unknown or delisted publication is an [ApiHttpError] with status 404;
  /// a server that does not publish contests is one with status 409 and code
  /// `publishing_not_available`.
  Future<PublicPublicationDto> publicPublication(Id id) async {
    final uri = _resolve('/public/publications/${id.value}');
    final response = await _send('GET', uri);
    return _decode<PublicPublicationDto>(
      response,
      uri,
      PublicPublicationDto.fromJson,
    );
  }

  /// Places a pilot who joined late, or who is making up a missed round, in
  /// a group of contest [contestId] and returns the current matrix.
  ///
  /// Repeating the same [request] changes nothing more. A late add the
  /// contest cannot take (locked, no open spot, a group that already has
  /// scores, a lane taken, a teammate in the group, a retired pilot) is an
  /// [ApiHttpError] with status 409; a missing reason or a slot that does not
  /// exist is status 400.
  Future<CurrentMatrix> lateAdd(Id contestId, LateAddRequest request) async {
    final uri = _resolve(
      '/api/v1/contests/${contestId.value}/matrix/late-adds',
    );
    final response = await _send('POST', uri, body: request.toJson());
    return _decode<CurrentMatrix>(response, uri, CurrentMatrix.fromJson);
  }

  /// `POST /api/v1/contests/{id}/matrix/late-placements` — puts a pilot who
  /// joined after the draw in every round: the last group that can take them,
  /// and a zero score in a round that is already fully scored.
  ///
  /// A round no group can take the pilot in is reported in the result, not
  /// failed. Repeating the call places nobody twice. A contest with no matrix,
  /// a locked one, or a participation that is not an active pilot is an
  /// [ApiHttpError] with status 409.
  Future<LatePlacementResult> placeInAllRounds(
    Id contestId,
    Id participationId,
  ) async {
    final uri = _resolve(
      '/api/v1/contests/${contestId.value}/matrix/late-placements',
    );
    final response = await _send(
      'POST',
      uri,
      body: {'contest_participation_id': participationId.value},
    );
    return _decode<LatePlacementResult>(
      response,
      uri,
      LatePlacementResult.fromJson,
    );
  }

  /// Adds rounds to the matrix of contest [contestId], or draws its unscored
  /// tail again, and returns the current matrix.
  ///
  /// Repeating the same [request] returns the matrix it drew. A contest that
  /// has no matrix, is locked, or whose rounds to replace have scores or a
  /// locked group is an [ApiHttpError] with status 409; settings the draw
  /// cannot meet, or a first round beyond one past the last round, are status
  /// 400.
  Future<CurrentMatrix> redrawMatrix(
    Id contestId,
    RedrawMatrixRequest request,
  ) async {
    final uri = _resolve('/api/v1/contests/${contestId.value}/matrix/redraws');
    // The body's `preview` is forced off, so the answer is a matrix even when
    // the request was built for a preview.
    final response = await _send(
      'POST',
      uri,
      body: {...request.toJson(), 'preview': false},
    );
    return _decode<CurrentMatrix>(response, uri, CurrentMatrix.fromJson);
  }

  /// Runs [request]'s redraw without storing it and returns what it would
  /// store: the seed that draws the candidate, its fairness report and
  /// whether it beats the current matrix's.
  ///
  /// Sends [request] with `preview` set, so the answer is the preview, not a
  /// matrix. A redraw with an id already stored on the contest is an
  /// [ApiHttpError] with status 409; the same state errors as [redrawMatrix]
  /// apply.
  ///
  /// Requires a server that knows the `preview` key: an older server ignores
  /// it and stores an ordinary redraw, whose matrix answer fails to decode as
  /// a [RedrawPreview].
  Future<RedrawPreview> previewRedraw(
    Id contestId,
    RedrawMatrixRequest request,
  ) async {
    final uri = _resolve('/api/v1/contests/${contestId.value}/matrix/redraws');
    final response = await _send(
      'POST',
      uri,
      body: {...request.toJson(), 'preview': true},
    );
    return _decode<RedrawPreview>(response, uri, RedrawPreview.fromJson);
  }

  /// `GET /api/v1/sync/info` — the version ranges the service accepts.
  Future<SyncInfoDto> syncInfo() async {
    final uri = _resolve('/api/v1/sync/info');
    final response = await _sendSync('GET', uri);
    return _decode<SyncInfoDto>(response, uri, SyncInfoDto.fromJson);
  }

  /// `GET /api/v1/sync/revision` — where the log of the contest
  /// [contestId], or of the caller's own data when it is null, stands. A cheap
  /// way to learn whether anything changed since the last look.
  Future<SyncRevisionDto> syncRevision({Id? contestId}) async {
    final uri = _resolve('/api/v1/sync/revision')
        .replace(queryParameters: {'contest_id': ?contestId?.value});
    final response = await _send('GET', uri);
    return _decode<SyncRevisionDto>(response, uri, SyncRevisionDto.fromJson);
  }

  /// `POST /api/v1/installations` — registers an installation for the
  /// caller's account. Registering the same id again returns the stored row.
  Future<Installation> registerInstallation(
    RegisterInstallationRequest request,
  ) async {
    final uri = _resolve('/api/v1/installations');
    final response = await _sendSync('POST', uri, body: request.toJson());
    return _decode<Installation>(response, uri, Installation.fromJson);
  }

  /// `GET /api/v1/installations` — the caller's installations.
  Future<List<Installation>> installations() async {
    final uri = _resolve('/api/v1/installations');
    final response = await _sendSync('GET', uri);
    return _decode<List<Installation>>(
      response,
      uri,
      (json) => [
        for (final item in json['installations'] as List<dynamic>)
          Installation.fromJson(item as Map<String, dynamic>),
      ],
    );
  }

  /// `POST /api/v1/installations/{id}/revoke` — revokes an installation, for
  /// example a lost device. Returns the revoked row.
  Future<Installation> revokeInstallation(Id id) async {
    final uri = _resolve('/api/v1/installations/${id.value}/revoke');
    final response = await _sendSync('POST', uri);
    return _decode<Installation>(response, uri, Installation.fromJson);
  }

  /// `POST /api/v1/contests/{id}/activations` — makes an installation the
  /// contest's administration installation, ending the previous one.
  ///
  /// Throws [SyncRefusedError] with `reclaim_requires_sync` when a reclaim
  /// is attempted before the installation has pulled and reconciled.
  Future<InstallationActivation> activateInstallation(
    Id contestId,
    ActivateInstallationRequest request,
  ) async {
    final uri = _resolve('/api/v1/contests/${contestId.value}/activations');
    final response = await _sendSync('POST', uri, body: request.toJson());
    return _decode<InstallationActivation>(
      response,
      uri,
      InstallationActivation.fromJson,
    );
  }

  /// `POST /api/v1/sync/exchange` — pushes unsent mutations and pulls the
  /// changes after the cursor for one scope.
  ///
  /// Throws [SyncRefusedError] when the service refuses the versions. A
  /// rejected mutation is not an error; it is a result in the response.
  Future<SyncExchangeResponse> exchange(SyncExchangeRequest request) async {
    final uri = _resolve('/api/v1/sync/exchange');
    final response = await _sendSync('POST', uri, body: request.toJson());
    return _decode<SyncExchangeResponse>(
      response,
      uri,
      SyncExchangeResponse.fromJson,
    );
  }

  /// `POST /api/v1/sync/first-upload` — stores a contest the service has
  /// never seen, in one transaction. A repeat answers as the first did.
  ///
  /// Only for a service that lists `first_upload`. Throws [SyncRefusedError]
  /// with `first_upload_refused` when nothing was stored because a change is
  /// not acceptable, and with `first_upload_not_applicable` when the changes
  /// belong in an [exchange].
  Future<SyncFirstUploadResponse> firstUpload(
    SyncFirstUploadRequest request,
  ) async {
    final uri = _resolve('/api/v1/sync/first-upload');
    final response = await _sendSync('POST', uri, body: request.toJson());
    return _decode<SyncFirstUploadResponse>(
      response,
      uri,
      SyncFirstUploadResponse.fromJson,
    );
  }

  /// `GET /api/v1/sync/system-data` — system data after [afterSequence].
  /// Pass the previous response's `nextPageToken` as [pageToken] to continue.
  Future<SystemDataResponse> systemData({
    required int afterSequence,
    String? pageToken,
  }) async {
    final uri = _resolve('/api/v1/sync/system-data').replace(
      queryParameters: {
        'after_sequence': '$afterSequence',
        'page_token': ?pageToken,
      },
    );
    final response = await _sendSync('GET', uri);
    return _decode<SystemDataResponse>(
      response,
      uri,
      SystemDataResponse.fromJson,
    );
  }

  /// `POST /api/v1/sync/conflicts/{conflictId}/resolve` — submits the
  /// director's decision for a conflict. Repeating [request] returns the
  /// original result.
  Future<SyncMutationResult> resolveConflict(
    Id conflictId,
    ResolveConflictRequest request,
  ) async {
    final uri = _resolve('/api/v1/sync/conflicts/${conflictId.value}/resolve');
    final response = await _sendSync('POST', uri, body: request.toJson());
    return _decode<SyncMutationResult>(
      response,
      uri,
      SyncMutationResult.fromJson,
    );
  }

  /// `GET /api/v1/contests/{id}/download` — the complete contest, for
  /// initializing a replacement installation.
  ///
  /// The archive is paged: pass the previous response's `nextPageToken` as
  /// [pageToken] to continue. The versions travel as query parameters, since
  /// a GET has no body to carry them in.
  Future<ContestArchiveDto> downloadContest(
    Id contestId, {
    required int protocolVersion,
    required int schemaVersion,
    String? pageToken,
  }) async {
    final uri = _resolve('/api/v1/contests/${contestId.value}/download')
        .replace(
          queryParameters: {
            'protocol_version': '$protocolVersion',
            'schema_version': '$schemaVersion',
            'page_token': ?pageToken,
          },
        );
    final response = await _sendSync('GET', uri);
    return _decode<ContestArchiveDto>(
      response,
      uri,
      ContestArchiveDto.fromJson,
    );
  }

  /// `GET /api/v1/contests/{id}/export` — everything in the download plus
  /// audit history, conflicts, tombstones and pending mutations.
  ///
  /// Paged like [downloadContest]: pass the previous response's
  /// `nextPageToken` as [pageToken] to continue.
  Future<ContestArchiveDto> exportContest(
    Id contestId, {
    required int protocolVersion,
    required int schemaVersion,
    String? pageToken,
  }) async {
    final uri = _resolve('/api/v1/contests/${contestId.value}/export').replace(
      queryParameters: {
        'protocol_version': '$protocolVersion',
        'schema_version': '$schemaVersion',
        'page_token': ?pageToken,
      },
    );
    final response = await _sendSync('GET', uri);
    return _decode<ContestArchiveDto>(
      response,
      uri,
      ContestArchiveDto.fromJson,
    );
  }

  /// `POST /api/v1/imports/gliderscore` — reads the GliderScore `.mdb` at
  /// [path] on the machine the embedded server runs on and returns its tables
  /// as a snapshot for the wizard to review. [tables] limits which tables are
  /// included; `null` includes every table, in database order.
  ///
  /// Only the native Windows build serves this route; the hosted server and
  /// the web build answer 503 `import_unavailable`.
  Future<GliderScoreImportResult> importGliderScore(
    String path, {
    List<String>? tables,
  }) async {
    final uri = _resolve('/api/v1/imports/gliderscore');
    final response = await _send(
      'POST',
      uri,
      body: ImportGliderscoreRequest(path: path, tables: tables).toJson(),
    );
    return _decode<GliderScoreImportResult>(
      response,
      uri,
      _gliderScoreImportResultFromJson,
    );
  }

  GliderScoreImportResult _gliderScoreImportResultFromJson(
    Map<String, dynamic> json,
  ) {
    final tables = <GliderScoreTable>[];
    for (final item in json['tables'] as List<dynamic>) {
      final tableJson = item as Map<String, dynamic>;
      final rows = <Map<String, Object?>>[];
      for (final row in tableJson['rows'] as List<dynamic>) {
        rows.add(Map<String, Object?>.from(row as Map<dynamic, dynamic>));
      }
      tables.add(
        GliderScoreTable(
          name: tableJson['name'] as String,
          rows: rows,
          rowCount: tableJson['rowCount'] as int,
          rowCapExceeded: tableJson['rowCapExceeded'] as bool,
        ),
      );
    }
    return GliderScoreImportResult(
      id: Id.parse(json['id'] as String),
      sourceDbFile: json['sourceDbFile'] as String,
      tables: tables,
    );
  }

  /// `POST /api/v1/contests/import` — imports an export, keeping every
  /// identifier.
  ///
  /// Throws [SyncRefusedError] with `contest_exists` rather than overwrite a
  /// contest that is already there.
  Future<ContestArchiveDto> importContest(ContestArchiveDto archive) async {
    final uri = _resolve('/api/v1/contests/import');
    final response = await _sendSync('POST', uri, body: archive.toJson());
    return _decode<ContestArchiveDto>(
      response,
      uri,
      ContestArchiveDto.fromJson,
    );
  }

  /// Like [_send], but turns a refusal that names a sync reason code into a
  /// [SyncRefusedError].
  Future<http.Response> _sendSync(
    String method,
    Uri uri, {
    Map<String, dynamic>? body,
  }) async {
    try {
      return await _send(method, uri, body: body);
    } on ApiHttpError catch (error) {
      final reason = SyncReasonCode.tryParse(error.error?.code);
      if (reason == null) rethrow;
      throw SyncRefusedError(
        error.message,
        reason: reason,
        statusCode: error.statusCode,
        body: error.body,
        requestUri: error.requestUri,
      );
    }
  }

  String _forContest(Id? contestId) =>
      contestId == null ? '' : '?contest_id=${contestId.value}';

  Uri _resolve(String path) => baseUrl.resolveUri(Uri.parse(path));

  /// Sends a [method] request for the absolute [uri], with [body] as JSON
  /// when given, and returns its 2xx [http.Response].
  ///
  /// [authenticated] false leaves the token off, for public routes.
  ///
  /// Throws [ApiHttpError] for non-2xx responses and [ApiNetworkError] for
  /// transport failures.
  Future<http.Response> _send(
    String method,
    Uri uri, {
    Map<String, dynamic>? body,
    bool authenticated = true,
  }) async {
    final headers = <String, String>{
      ...defaultHeaders,
      'accept': 'application/json',
    };
    final isAccountRoute =
        uri.path == '/api/v1/account' ||
        uri.path.startsWith('/api/v1/account/');
    final provider = isAccountRoute
        ? (accountTokenProvider ?? tokenProvider)
        : tokenProvider;
    final token = authenticated ? await provider?.call() : null;
    if (token != null) {
      headers['authorization'] = 'Bearer $token';
    }
    try {
      final request = http.Request(method, uri)..headers.addAll(headers);
      if (body != null) {
        request.headers['content-type'] = 'application/json; charset=utf-8';
        request.body = jsonEncode(body);
      }
      final response = await http.Response.fromStream(
        await _httpClient.send(request),
      );
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return response;
      }
      throw ApiHttpError(
        'request to $uri failed with status ${response.statusCode}',
        statusCode: response.statusCode,
        requestUri: uri,
        body: utf8.decode(response.bodyBytes),
      );
    } on http.ClientException catch (error) {
      throw ApiNetworkError(
        'could not reach $uri: $error',
        cause: error,
        requestUri: uri,
      );
    }
  }

  T _decode<T>(
    http.Response response,
    Uri requestUri,
    T Function(Map<String, dynamic> json) fromJson,
  ) {
    try {
      final decoded = jsonDecode(utf8.decode(response.bodyBytes));
      if (decoded is! Map<String, dynamic>) {
        throw const FormatException('body is not a JSON object');
      }
      return fromJson(decoded);
    } on ApiException {
      rethrow;
    } on Object catch (error) {
      throw ApiException(
        'could not decode response from $requestUri: $error',
        requestUri: requestUri,
      );
    }
  }
}
