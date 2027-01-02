import 'dart:convert';
import 'dart:math';

import 'package:soar_score_api/soar_score_api.dart';
import 'package:soar_score_core/soar_score_core.dart'
    show Id, TeamPilotIndicator;

import '../auth/auth_session.dart';
import '../models/account_link.dart';
import '../models/contests_view.dart';
import '../models/entry_context.dart';
import '../models/group_result_row.dart';
import '../models/group_results.dart';
import '../models/guest_session.dart';
import '../models/officialization_policy.dart';
import '../models/landing_result.dart';
import '../models/link_candidate.dart';
import '../models/own_directory.dart';
import '../models/past_contests.dart';
import '../models/pilot_overview.dart';
import '../models/pilot_retirement.dart';
import '../models/pilot_round.dart';
import '../models/results_snapshot.dart';
import '../models/results_view.dart';
import '../models/round_task.dart';
import '../models/score_review.dart';
import '../models/score_submission.dart';
import '../models/team_overview.dart';
import '../models/team_pilot.dart';
import '../services/flight_time_input.dart';
import '../services/score_format.dart';
import '../session/guest_session_store.dart';
import 'self_score_repository.dart';

/// Reads the self-scoring pages from the API. The guest session token travels
/// in the [ApiClient]'s token provider, so the server decides whose data it
/// is; the contest and pilot ids in a page address are not trusted.
class ApiSelfScoreRepository implements SelfScoreRepository {
  ApiSelfScoreRepository(this._client, this._sessions);

  final ApiClient _client;

  /// Where the contest and pilot names come from. They were given with the
  /// session, so pages that only need a name do not ask the server again.
  final GuestSessionStore _sessions;

  static const _notFound = 'This page could not be found.';

  /// The 409 code for a pilot another account already holds.
  static const _alreadyLinked = 'already_linked';

  /// The 404 code for a link or match that is not the account's (any more).
  static const _linkNotFound = 'link_not_found';

  static const _unreachable =
      'Could not reach the server. Check your connection and try again.';

  /// Runs an API call and turns its failures into words the person can read.
  /// The server's own message text is never shown: it is for logs, and the
  /// codes below are the contract.
  Future<T> _read<T>(Future<T> Function() call) async {
    try {
      return await call();
    } on ApiNetworkError {
      throw const SelfScoreLoadException(_unreachable);
    } on AuthTokenUnavailableException {
      throw const SelfScoreLoadException(_unreachable);
    } on ApiHttpError catch (error) {
      final code = _codeOf(error);
      if (code == ParticipantErrorCodes.sessionInvalid ||
          error.statusCode == 401) {
        throw const SessionEndedException();
      }
      throw SelfScoreLoadException(_messageFor(error.statusCode, code));
    } on ApiException {
      throw const SelfScoreLoadException(
        'Could not load this page. Try again in a moment.',
      );
    }
  }

  /// The error code in a response, whether the body is the bare participant
  /// object or the director routes' `{"error": {...}}` envelope. Null when
  /// the body is empty or not JSON.
  static String? _codeOf(ApiHttpError error) {
    final bare = error.participantError?.code;
    if (bare != null) return bare;
    try {
      final decoded = jsonDecode(error.body);
      if (decoded is Map<String, dynamic>) {
        final inner = decoded['error'];
        if (inner is Map<String, dynamic> && inner['code'] is String) {
          return inner['code'] as String;
        }
      }
    } on Object {
      // Empty or not JSON.
    }
    return null;
  }

  static String _messageFor(int status, String? code) {
    return switch (code) {
      ParticipantErrorCodes.scoringClosed =>
        'Scoring is closed for this contest.',
      ParticipantErrorCodes.staleMatrix =>
        'The draw changed. Reload the page to see the new draw.',
      _ when status == 404 => _notFound,
      _ when status == 403 => 'You cannot open this page.',
      _ when status == 429 => 'Too many requests. Wait a moment and try again.',
      _ => 'Could not load this page. Check your connection and try again.',
    };
  }

  @override
  Future<GuestSession> acceptInvitation(String credential) => _openInvitation(
    () => _client.resolveInvitation(
      ResolveInvitationRequest(credential: credential),
    ),
  );

  @override
  Future<GuestSession> claimInvitation(String credential) => _openInvitation(
    () => _client.claimInvitation(
      ResolveInvitationRequest(credential: credential),
    ),
    claim: true,
  );

  Future<GuestSession> _openInvitation(
    Future<ResolveInvitationResponse> Function() open, {
    bool claim = false,
  }) async {
    try {
      return _sessionOf(await open());
    } on ApiHttpError catch (error) {
      // Another account already holds this pilot: the pilot can still
      // continue as a guest. Other 409 answers (`invitations_not_available`,
      // `backend_only`) are not that: they fall through to the generic
      // failure below.
      if (claim &&
          error.statusCode == 409 &&
          _codeOf(error) == _alreadyLinked) {
        throw const PilotAlreadyLinkedException();
      }
      if (claim && error.statusCode == 401) {
        throw const AccountSignInExpiredException();
      }
      // 404 `link_not_found` is the account, not the link: an invalid link
      // answers `invalid_invitation`.
      if (claim && _codeOf(error) == _linkNotFound) {
        throw const AccountCannotLinkException();
      }
      // Every way the server says no to a link reads the same, whatever
      // the body: the bare error, the envelope, or nothing at all.
      if (_codeOf(error) == ParticipantErrorCodes.invalidInvitation ||
          const {400, 404, 410}.contains(error.statusCode)) {
        throw const InvalidInvitationException();
      }
      // Rate limiting and server faults are not the link's fault.
      throw const SelfScoreLoadException(_unreachable);
    } on ApiException {
      throw const SelfScoreLoadException(_unreachable);
    }
  }

  static GuestSession _sessionOf(ResolveInvitationResponse answer) =>
      GuestSession(
        contestId: answer.contest.contestId.value,
        contestName: answer.contest.name,
        pilotId: answer.participant.participationId.value,
        pilotName: answer.participant.pilotName,
        pilotNumber: answer.participant.pilotNumber,
        token: answer.sessionToken,
        role: answer.participant.role,
        expiresAt: answer.sessionExpiresAt,
      );

  @override
  Future<SubmitResult> submitScore(ScoreSubmission submission) async {
    try {
      final answer = await _client.submitParticipantScore(
        submission.round,
        SubmitParticipantScoreRequest(
          clientMutationId: submission.clientMutationId,
          matrixRevision: submission.matrixRevision,
          components: submission.components,
          // Always named, the original included, so a repeat of a request id
          // is only answered for the flight it first scored.
          flight: submission.flight,
          taskCode: submission.taskCode,
        ),
        pilotId: _subject(submission.pilotId),
      );
      final score = answer.score.flightScore;
      return ScoreAccepted(
        flightScore: score == null ? null : ScoreFormat.score(score),
        nextRound: answer.nextRound,
        details: _details(answer.score),
      );
    } on ApiHttpError catch (error) {
      final refusal = error.participantError;
      // A 401 ends the session whatever the body says.
      if (error.statusCode == 401 &&
          refusal?.code != ParticipantErrorCodes.sessionInvalid) {
        return const ScoreRejected(
          code: ParticipantErrorCodes.sessionInvalid,
          message: '',
        );
      }
      final transient =
          error.statusCode >= 500 ||
          error.statusCode == 408 ||
          error.statusCode == 429;
      // The director routes' envelope (`{"error": {"code": ...}}`) carries
      // the contest-state refusals, such as `scoring_closed` once the contest
      // is completed. That is a refusal, not a lost connection: queuing it
      // would retry a score that can never be accepted.
      final envelopeCode = refusal == null && !transient
          ? _codeOf(error)
          : null;
      if (envelopeCode != null) {
        return ScoreRejected(code: envelopeCode, message: '');
      }
      if (refusal == null || transient) {
        throw const SelfScoreOfflineException(_unreachable);
      }
      if (refusal.code == ParticipantErrorCodes.scoreAlreadySubmitted) {
        final score = refusal.acceptedScore?.flightScore;
        return ScoreAlreadySubmitted(
          flightScore: score == null ? null : ScoreFormat.score(score),
          details: refusal.acceptedScore == null
              ? null
              : _details(refusal.acceptedScore!),
        );
      }
      return ScoreRejected(
        code: refusal.code,
        message: refusal.message,
        fields: [for (final field in refusal.fieldErrors) field.field],
        currentTask: _task(refusal.currentTask),
      );
    } on ApiException {
      // Network failure or an answer that could not be read: the score may or
      // may not be stored, and sending it again with the same id is safe.
      throw const SelfScoreOfflineException(_unreachable);
    }
  }

  @override
  Future<ScoreReview> scoreReview(
    String contestId,
    String pilotId,
    int round, {
    int flight = 1,
  }) => _read(() async {
    final dto = await _client.participantReview(
      round,
      flight: flight,
      pilotId: _subject(pilotId),
    );
    return ScoreReview(
      scoreRevision: dto.scoreRevision,
      components: dto.components,
      available: dto.available,
      unavailable: dto.available
          ? null
          : _reviewUnavailable(dto.unavailableCode),
      locked: dto.locked,
      task: _task(dto.task),
      request: dto.review == null ? null : _reviewRequest(dto.review!),
    );
  });

  static ReviewUnavailable _reviewUnavailable(String? code) => switch (code) {
    ParticipantReviewCodes.reviewRequestsDisabled => ReviewUnavailable.disabled,
    ParticipantReviewCodes.scoreLocked ||
    ParticipantReviewCodes.groupLocked ||
    ParticipantReviewCodes.roundLocked ||
    ParticipantReviewCodes.contestLocked => ReviewUnavailable.locked,
    ParticipantReviewCodes.reviewClosed => ReviewUnavailable.closed,
    ParticipantReviewCodes.reviewNotAvailable => ReviewUnavailable.noScore,
    _ => ReviewUnavailable.other,
  };

  static ScoreReviewRequest _reviewRequest(ParticipantReviewRequestDto dto) =>
      ScoreReviewRequest(
        id: dto.id,
        status: switch (dto.status) {
          ParticipantReviewStatus.submitted ||
          ParticipantReviewStatus.underReview => ReviewStatus.open,
          ParticipantReviewStatus.approved => ReviewStatus.approved,
          ParticipantReviewStatus.rejected => ReviewStatus.rejected,
          ParticipantReviewStatus.superseded => ReviewStatus.superseded,
        },
        components: dto.components,
        message: dto.message,
        requestedBy: dto.requestedBy,
        decisionMessage: dto.decisionMessage,
      );

  @override
  Future<ReviewResult> requestReview(ReviewSubmission submission) async {
    try {
      final answer = await _client.requestParticipantReview(
        submission.round,
        RequestParticipantReviewRequest(
          clientMutationId: submission.clientMutationId,
          baseScoreRevision: submission.baseScoreRevision,
          components: submission.components,
          message: submission.message,
          flight: submission.flight,
        ),
        pilotId: _subject(submission.pilotId),
      );
      return ReviewAccepted(_reviewRequest(answer.review));
    } on ApiHttpError catch (error) {
      final refusal = error.participantError;
      if (error.statusCode == 401 &&
          refusal?.code != ParticipantErrorCodes.sessionInvalid) {
        return const ReviewRefused(code: ParticipantErrorCodes.sessionInvalid);
      }
      final transient =
          error.statusCode >= 500 ||
          error.statusCode == 408 ||
          error.statusCode == 429;
      if (transient) throw const SelfScoreOfflineException(_unreachable);
      // A refusal without a code is still a refusal: sending it again with
      // the same id would only be refused again.
      return ReviewRefused(
        code: _codeOf(error) ?? 'review_refused',
        fields: {for (final e in refusal?.fieldErrors ?? const []) e.field},
      );
    } on ApiException {
      // Network failure or an answer that could not be read: the request may
      // or may not be stored, and sending it again with the same id is safe.
      throw const SelfScoreOfflineException(_unreachable);
    }
  }

  static ScoreDetails _details(ParticipantScoreDto score) {
    String? number(num? value) =>
        value == null ? null : ScoreFormat.score(value);
    return ScoreDetails(
      official: score.state == ParticipantScoreState.official,
      rawScore: number(score.rawScore),
      roundScore: number(score.roundScore),
      rawValue: score.rawScore,
      roundValue: score.roundScore,
      cumulativePenalty: number(score.cumulativePenalty),
      enteredBy: score.enteredBy,
      enteredAt: _enteredAt(score.enteredAt),
      attempts: _attempts(score.attempts),
    );
  }

  static RoundTask? _task(ParticipantTaskDto? task) => task == null
      ? null
      : RoundTask(
          code: task.code,
          name: task.name,
          workingTimeSeconds: task.workingTimeSeconds,
          attemptCount: task.attemptCount,
          attemptMaxSeconds: task.attemptMaxSeconds,
          selection: task.selection,
        );

  static List<AttemptResult>? _attempts(
    List<ParticipantAttemptDto>? attempts,
  ) => attempts == null
      ? null
      : [
          for (final attempt in attempts)
            AttemptResult(
              number: attempt.number,
              enteredSeconds: attempt.enteredSeconds,
              countedSeconds: attempt.countedSeconds,
            ),
        ];

  @override
  Future<ContestsView> contests() async {
    try {
      final answer = await _read(_client.accountParticipations);
      return ContestsView(
        contests: [for (final row in answer.participations) _summary(row)],
      );
    } on SessionEndedException {
      // The account routes answer 401 when the access token is no longer
      // good. That is the sign-in, not the guest session.
      throw const SignedOutException();
    }
  }

  @override
  Future<PastContestsPage> pastContests({int offset = 0}) async {
    try {
      final answer = await _read(() => _client.accountHistory(offset: offset));
      return PastContestsPage(
        contests: [
          for (final row in answer.contests)
            PastContest(
              participationId: row.participationId.value,
              contestId: row.contestId.value,
              name: row.contestName,
              startDate: _day(row.startDate),
              endDate: _day(row.endDate),
              location: _placeOf(row.city, row.state, row.country),
              publicResultsUrl: _publicUrl(row.publicResultsUrl),
            ),
        ],
        nextOffset: answer.nextOffset,
      );
    } on SessionEndedException {
      throw const SignedOutException();
    }
  }

  static ContestSummary _summary(AccountParticipationDto row) => ContestSummary(
    participationId: row.participationId.value,
    contestId: row.contestId.value,
    name: row.contestName,
    startDate: _day(row.startDate),
    endDate: _day(row.endDate),
    phase: switch (row.phase) {
      AccountParticipationPhase.inProgress => ContestPhase.inProgress,
      AccountParticipationPhase.completed => ContestPhase.completed,
      _ => ContestPhase.invited,
    },
    location: _place(row),
    publicResultsUrl: _publicUrl(row.publicResultsUrl),
  );

  /// `YYYY-MM-DD` as UTC midnight.
  static DateTime _day(String text) {
    final parts = text.split('-').map(int.parse).toList();
    return DateTime.utc(parts[0], parts[1], parts[2]);
  }

  static String? _place(AccountParticipationDto row) =>
      _placeOf(row.city, row.state, row.country);

  static String? _placeOf(String? city, String? state, String? country) {
    final parts = [
      for (final part in [city, state, country])
        if (part != null && part.trim().isNotEmpty) part.trim(),
    ];
    return parts.isEmpty ? null : parts.join(', ');
  }

  /// Only a web address the page can open; anything else is no address.
  static Uri? _publicUrl(String? text) {
    final uri = text == null ? null : Uri.tryParse(text);
    return uri != null && (uri.isScheme('https') || uri.isScheme('http'))
        ? uri
        : null;
  }

  @override
  Future<GuestSession> openContest(String participationId) async {
    try {
      return _sessionOf(
        await _readAccount(
          () => _client.openAccountParticipation(participationId),
        ),
      );
    } on ApiHttpError catch (error) {
      // Only the server's own `link_not_found` means the contest left the
      // list: any other 404 is not that.
      if (error.statusCode == 404 && _codeOf(error) == _linkNotFound) {
        throw const ContestNotOnListException();
      }
      throw SelfScoreLoadException(
        _messageFor(error.statusCode, _codeOf(error)),
      );
    }
  }

  @override
  Future<List<LinkCandidate>> linkCandidates() async {
    final answer = await _readAccount(_client.linkCandidates);
    return [
      for (final candidate in answer.candidates)
        LinkCandidate(
          id: candidate.id.value,
          pilotName: '${candidate.firstName} ${candidate.lastName}'.trim(),
          contests: [
            for (final contest in candidate.contests)
              LinkCandidateContest(
                name: contest.name,
                startDate: _day(contest.startDate),
                endDate: _day(contest.endDate),
              ),
          ],
        ),
    ];
  }

  @override
  Future<OwnDirectory> ownDirectory() async {
    final state = await _readDirectory(_client.getDirectoryEntry);
    final entry = state.entry;
    return OwnDirectory(
      hasEntry: entry != null,
      emailAvailable: state.emailAvailable,
      initial: entry == null
          ? DirectoryDetails(
              firstName: state.suggestedFirstName,
              lastName: state.suggestedLastName,
            )
          : DirectoryDetails(
              firstName: entry.firstName,
              lastName: entry.lastName,
              club: entry.club,
              faiNumber: entry.faiNumber,
              nationalOrgId: entry.nationalOrgId,
              country: entry.country,
              city: entry.city,
              state: entry.state,
              isListed: entry.isListed,
              emailVisibleToDirectors: entry.emailVisibleToDirectors,
            ),
    );
  }

  @override
  Future<void> saveOwnDirectory(DirectoryDetails details) => _readDirectory(
    () => _client.putDirectoryEntry(
      PutDirectoryEntryRequest(
        firstName: details.firstName,
        lastName: details.lastName,
        club: details.club,
        faiNumber: details.faiNumber,
        nationalOrgId: details.nationalOrgId,
        country: details.country,
        city: details.city,
        state: details.state,
        isListed: details.isListed,
        emailVisibleToDirectors: details.emailVisibleToDirectors,
      ),
    ),
  );

  @override
  Future<void> deleteOwnDirectory() =>
      _readDirectory(_client.deleteDirectoryEntry);

  @override
  Future<List<AccountLink>> accountLinks() async {
    final answer = await _readDirectory(_client.accountLinks);
    return [
      for (final link in answer.links)
        AccountLink(id: link.id.value, pilotName: link.pilotName),
    ];
  }

  @override
  Future<void> endAccountLink(String linkId) async {
    try {
      await _readAccount(() => _client.endAccountLink(ApiId.parse(linkId)));
    } on ApiHttpError catch (error) {
      // A link that is gone is the answer the pilot wanted.
      if (error.statusCode == 404 && _codeOf(error) == 'link_not_found') return;
      throw const SelfScoreLoadException(_unreachable);
    }
  }

  @override
  Future<void> confirmLinkCandidate(String candidateId) => _answerCandidate(
    () => _client.confirmLinkCandidate(ApiId.parse(candidateId)),
  );

  @override
  Future<void> declineLinkCandidate(String candidateId) => _answerCandidate(
    () => _client.declineLinkCandidate(ApiId.parse(candidateId)),
  );

  /// Sends an "Is this you?" answer. Only the two documented refusals end the
  /// card: `already_linked` (another account holds the pilot) and
  /// `link_not_found` (not a match any more). Any other answer, whatever its
  /// status (a 409 `invitations_not_available` or `backend_only` included),
  /// may pass, so the card stays and the answer can be sent again.
  Future<void> _answerCandidate(Future<Object?> Function() send) async {
    try {
      await _readAccount(send);
    } on ApiHttpError catch (error) {
      throw switch ((error.statusCode, _codeOf(error))) {
        (409, _alreadyLinked) => const LinkCandidateGoneException(
          LinkCandidateGoneReason.alreadyLinked,
        ),
        (404, _linkNotFound) => const LinkCandidateGoneException(
          LinkCandidateGoneReason.notAvailable,
        ),
        _ => const SelfScoreLoadException(_unreachable),
      };
    }
  }

  /// Runs a call to the directory entry routes: every failure, a 404 or 409
  /// included, is a [SelfScoreLoadException] the pages handle. (`_readAccount`
  /// lets those two through for the "Is this you?" answers.)
  Future<T> _readDirectory<T>(Future<T> Function() call) async {
    try {
      return await _readAccount(call);
    } on ApiHttpError {
      throw const SelfScoreLoadException(_unreachable);
    }
  }

  /// Runs a call to an account route. Unlike [_read], a refusal is never a
  /// guest session ending: the account token has its own life, and the pilot
  /// can still use their guest link.
  ///
  /// A 401 is the sign-in ending ([SignedOutException]), never "could not
  /// reach the server": the pages offer signing in again.
  Future<T> _readAccount<T>(Future<T> Function() call) async {
    try {
      return await call();
    } on ApiHttpError catch (error) {
      if (error.statusCode == 401) throw const SignedOutException();
      // The answers of a link candidate keep their code for the caller.
      if (error.statusCode == 404 || error.statusCode == 409) rethrow;
      throw const SelfScoreLoadException(_unreachable);
    } on AuthTokenUnavailableException {
      throw const SelfScoreLoadException(_unreachable);
    } on ApiException {
      throw const SelfScoreLoadException(_unreachable);
    }
  }

  @override
  Future<TeamOverview> teamOverview(String contestId) => _read(() async {
    final dto = await _client.participantTeamOverview();
    final session = _session();
    return TeamOverview(
      contestName: session.contestName,
      teamName: dto.teamName,
      pilots: [for (final pilot in dto.pilots) _teamPilot(pilot)],
      standings: [
        for (final team in dto.standings)
          StandingLine(
            place: team.tied ? '${team.place}=' : '${team.place}',
            name: team.teamName,
            score: ScoreFormat.score(team.score),
            isYou: team.isYourTeam,
            tied: team.tied,
          ),
      ],
      noFurtherFlightDrawn: dto.noFurtherFlightDrawn,
      preliminary: dto.preliminary,
      heldAtRound: dto.heldAtRound,
    );
  });

  TeamPilot _teamPilot(TeamOverviewPilotDto pilot) {
    final retired = pilot.isRetired;
    final state = retired
        ? TeamPilotState.retired
        : switch (pilot.indicator) {
            TeamPilotIndicator.upNow => TeamPilotState.upNow,
            TeamPilotIndicator.upNext => TeamPilotState.upNext,
            TeamPilotIndicator.none => TeamPilotState.scheduled,
          };
    // The flight behind the indicator, else the next one to score.
    final upRound = pilot.upRound;
    final upGroup = pilot.upGroup;
    final nextRound = pilot.nextRound;
    final nextGroup = pilot.nextGroup;
    final TeamFlight? nextFlight =
        retired || nextRound == null || nextGroup == null
        ? null
        : TeamFlight(
            round: nextRound,
            group: nextGroup,
            lane: pilot.nextLane,
            task: _task(pilot.nextTask),
            taskNotSet: pilot.nextTaskNotSet ?? false,
          );
    final TeamFlight? upFlight = retired || upRound == null || upGroup == null
        ? null
        : TeamFlight(
            round: upRound,
            group: upGroup,
            lane: pilot.upLane,
            task: _task(pilot.upTask),
            taskNotSet: pilot.upTaskNotSet ?? false,
          );
    final justFlown = pilot.justFlown && !retired;
    return TeamPilot(
      id: pilot.participationId.toString(),
      name: pilot.pilotName,
      number: pilot.pilotNumber,
      state: state,
      flight: upFlight ?? nextFlight,
      justFlown: justFlown,
      // The flight that needs the score is the next one to score, which is
      // not the up flight when the pilot is both.
      scoreFlight: justFlown ? nextFlight : null,
    );
  }

  @override
  Future<String> invitationLink() =>
      _read(() async => (await _client.participantInvitationLink()).link);

  @override
  Future<PilotRetirement> retirementPreview() => _read(
    () async => _retirement(await _client.participantRetirementPreview()),
  );

  @override
  Future<PilotRetirement> retire() async => _retirement(
    await _read(() async {
      try {
        return await _client.retireParticipant(
          RetireParticipantRequest(clientMutationId: _retireMutationId()),
        );
      } on ApiHttpError catch (error) {
        final reason = _refusalOf(_codeOf(error));
        if (error.statusCode == 409 && reason != null) {
          throw RetirementRefusedException(reason, _refusalText(reason));
        }
        rethrow;
      }
    }),
  );

  static RetirementUnavailable? _refusalOf(String? code) => switch (code) {
    ParticipantRetirementCodes.scoringNotAvailable =>
      RetirementUnavailable.notAvailable,
    ParticipantRetirementCodes.noRoundsLeft =>
      RetirementUnavailable.noRoundsLeft,
    ParticipantRetirementCodes.scoringClosed ||
    'contest_completed' ||
    'contest_locked' => RetirementUnavailable.scoringClosed,
    _ => null,
  };

  static String _refusalText(RetirementUnavailable reason) => switch (reason) {
    RetirementUnavailable.scoringClosed =>
      'Scoring is closed for this contest, so you cannot retire now.',
    RetirementUnavailable.notAvailable =>
      'This contest is not taking scores yet, so you cannot retire now.',
    RetirementUnavailable.noRoundsLeft =>
      'Every round already has an entry, so there is nothing to retire from.',
  };

  PilotRetirement _retirement(ParticipantRetirementDto dto) => PilotRetirement(
    round: dto.retirementRound,
    roundCount: dto.roundCount,
    retired: dto.retired,
    unavailable: _unavailable(dto.unavailable),
  );

  static RetirementUnavailable? _unavailable(String? code) => switch (code) {
    null => null,
    ParticipantRetirementCodes.scoringNotAvailable =>
      RetirementUnavailable.notAvailable,
    ParticipantRetirementCodes.noRoundsLeft =>
      RetirementUnavailable.noRoundsLeft,
    _ => RetirementUnavailable.scoringClosed,
  };

  // The server answers a repeat from the stored retirement, so the id only
  // has to be unique. The random bound is a literal: `1 << 32` is 0 in a
  // browser build.
  static final _random = Random();
  static String _retireMutationId() =>
      'retire-${DateTime.now().microsecondsSinceEpoch}-'
      '${_random.nextInt(0x100000000)}';

  @override
  Future<PilotOverview> pilotOverview(String contestId, String pilotId) =>
      _read(
        () async => _overview(
          await _client.participantOverview(pilotId: _subject(pilotId)),
        ),
      );

  PilotOverview _overview(ParticipantOverviewDto dto) {
    final pilot = dto.participant.pilotName;
    // Only a pilot's own session calls their entry "you". A helper sees the
    // author the server names, the pilot's name included.
    final you = _isHelper ? null : pilot;
    final open = dto.access.code == 'open';
    return PilotOverview(
      contestName: dto.contest.name,
      teamName: dto.participant.teamName,
      pilotName: pilot,
      pilotNumber: dto.participant.pilotNumber,
      access: switch (dto.access.code) {
        'open' => ScoringAccess.open,
        'not_open' || 'not_started' => ScoringAccess.notStarted,
        'contest_completed' => ScoringAccess.completed,
        'retired' => ScoringAccess.retired,
        // Any other refusal is closed to the pilot.
        _ => ScoringAccess.closed,
      },
      rounds: [
        for (final round in dto.rounds)
          PilotRound(
            number: round.round,
            group: round.group,
            lane: round.lane,
            task: _task(round.task),
            taskNotSet: round.taskNotSet ?? false,
            status: _status(round, scoringOpen: open),
            unavailableReason: open ? null : _accessReason(dto.access.code),
            enteredBy: _enteredBy(round.enteredBy, you),
            enteredAt: _enteredAt(round.enteredAt),
            replacedByReFlight: round.replacedByReFlight,
            reFlights: [
              for (final reFlight in round.reFlights)
                _reFlight(reFlight, you: you, scoringOpen: open),
            ],
            roundScore: round.roundScore == null
                ? null
                : ScoreFormat.score(round.roundScore!),
            roundIndicator: _indicator(round.roundScoreIndicator),
            roundScorePreliminary: round.roundScorePreliminary,
          ),
      ],
    );
  }

  /// The server sends the epoch for a score whose time it never recorded.
  static DateTime? _enteredAt(DateTime? at) =>
      at == null || at.millisecondsSinceEpoch <= 0 ? null : at;

  static String? _enteredBy(String? name, String? you) => switch (name) {
    null => null,
    _ when you != null && name == you => 'you',
    _ => name,
  };

  static RoundIndicator? _indicator(ParticipantRoundIndicator? indicator) =>
      switch (indicator) {
        null => null,
        ParticipantRoundIndicator.claimed => RoundIndicator.claimed,
        ParticipantRoundIndicator.improved => RoundIndicator.improved,
      };

  PilotReFlight _reFlight(
    ParticipantReFlightDto dto, {
    required String? you,
    required bool scoringOpen,
  }) => PilotReFlight(
    kind: switch (dto.type) {
      ParticipantReFlightType.moveToGroup => ReFlightKind.moveToGroup,
      ParticipantReFlightType.randomDraw => ReFlightKind.randomDraw,
      ParticipantReFlightType.reflyEntireGroup => ReFlightKind.reflyEntireGroup,
    },
    role: switch (dto.role) {
      ParticipantReFlightRole.claimant => ReFlightRole.claimant,
      ParticipantReFlightRole.selected => ReFlightRole.selected,
    },
    sourceGroup: dto.sourceGroup,
    number: dto.number,
    group: dto.group,
    flight: dto.flightSequence,
    lane: dto.lane,
    status: dto.state == null
        ? null
        : _statusOfState(
            dto.state!,
            isNextToScore: dto.isNextToScore,
            scoringOpen: scoringOpen,
          ),
    enteredBy: _enteredBy(dto.enteredBy, you),
    enteredAt: _enteredAt(dto.enteredAt),
  );

  /// The server's state for the round decides the status. Closed access only
  /// affects rounds that have no score yet: a score that is already in stays
  /// as it is, and the pilot can still view it.
  PilotRoundStatus _status(
    ParticipantRoundDto round, {
    required bool scoringOpen,
  }) => _statusOfState(
    round.state,
    isNextToScore: round.isNextToScore,
    scoringOpen: scoringOpen,
  );

  PilotRoundStatus _statusOfState(
    ParticipantScoreState state, {
    required bool isNextToScore,
    required bool scoringOpen,
  }) {
    return switch (state) {
      ParticipantScoreState.submitted ||
      ParticipantScoreState.official ||
      ParticipantScoreState.zero => PilotRoundStatus.submitted,
      ParticipantScoreState.retired => PilotRoundStatus.retired,
      ParticipantScoreState.reviewRequested ||
      ParticipantScoreState.underReview => PilotRoundStatus.pendingReview,
      ParticipantScoreState.locked => PilotRoundStatus.locked,
      ParticipantScoreState.notEntered || ParticipantScoreState.draft =>
        !scoringOpen
            ? PilotRoundStatus.locked
            : isNextToScore
            ? PilotRoundStatus.nextToScore
            : PilotRoundStatus.upcoming,
    };
  }

  /// A fixed sentence for why scoring is closed, whatever the server's text.
  static String _accessReason(String code) => switch (code) {
    'not_open' || 'not_started' => 'Scoring has not opened yet.',
    _ => 'Scoring is closed for this contest.',
  };

  @override
  Future<EntryContext> entryContext(
    String contestId,
    String pilotId,
    int round, {
    int? flight,
  }) => _read(() async {
    final session = _session();
    final entry = await _client.participantEntryContext(
      round,
      flight: flight,
      pilotId: _subject(pilotId),
    );
    return EntryContext(
      flight: entry.flight,
      reFlight: entry.reFlight == null
          ? null
          : _reFlight(
              entry.reFlight!,
              you: _isHelper ? null : session.pilotName,
              scoringOpen: true,
            ),
      // A helper's session names the pilot they act for in the answer.
      pilotName: entry.pilotName ?? session.pilotName,
      // The answer names the pilot the entry is for, so its number, null
      // included, is theirs; only an answer without the subject falls back to
      // the session's own.
      pilotNumber: entry.pilotName != null
          ? entry.pilotNumber
          : session.pilotNumber,
      round: entry.round,
      roundCount: entry.roundCount,
      lastOpenRound: entry.lastOpenRound,
      group: entry.group,
      lane: entry.lane,
      taskType: entry.taskType,
      task: _task(entry.task),
      taskNotSet: entry.taskNotSet ?? false,
      decimalPlaces: entry.decimalPlaces,
      maxAttemptSeconds: [
        for (final field in entry.fields)
          if (field.key == RoundTask.attemptKey(1)) field.max?.toDouble(),
      ].firstOrNull,
      fieldKeys: [for (final field in entry.fields) field.key],
      timeDecimals: _timeDecimals(entry),
      targetTime: entry.targetTime,
      workingTime: entry.workingTime,
      landingTable: [
        for (final option in entry.landingTable)
          LandingResult(
            id: option.id,
            label: option.label,
            points: option.points,
            description: option.description,
          ),
      ],
      allowsMotorRestart: entry.allowsMotorRestart,
      matrixRevision: entry.matrixRevision,
      alreadySubmitted: switch (entry.state) {
        ParticipantScoreState.notEntered ||
        ParticipantScoreState.draft => false,
        _ => true,
      },
      submittedScore: switch (entry.submittedScore) {
        null => null,
        final score => SubmittedScore(
          components: score.components,
          flightScore: score.flightScore == null
              ? null
              : ScoreFormat.score(score.flightScore!),
          details: _details(score),
        ),
      },
    );
  });

  bool get _isHelper => _sessions.read()?.role == 'helper';

  /// The pilot a helper's session acts for, named in the page address; null
  /// for a pilot's own session, whose requests need no subject. The server
  /// checks the helper's team on every request.
  Id? _subject(String pilotId) {
    if (!_isHelper) return null;
    try {
      return Id.parse(pilotId);
    } on ArgumentError {
      // A hand-edited address: the same answer as a pilot that is not there.
      throw const SelfScoreLoadException(_notFound);
    }
  }

  /// The stored session, which every page after the invitation needs. With
  /// none, the person has to open their link again.
  GuestSession _session() {
    final session = _sessions.read();
    if (session == null) throw const SessionEndedException();
    return session;
  }

  @override
  Future<GroupResults> groupResults(
    String contestId,
    String pilotId,
    int round, {
    int? flight,
  }) => _read(() async {
    final session = _session();
    final group = await _client.participantGroupResults(
      round,
      flight: flight,
      pilotId: _subject(pilotId),
    );
    final decimals = group.task == null
        ? null
        : await _decimalsOf(round, flight: flight, pilotId: pilotId);
    return GroupResults(
      timeDecimals: decimals?.time,
      scoreDecimals: decimals?.score,
      flight: group.flight,
      reFlightNumber: group.reFlightNumber,
      sourceGroup: group.sourceGroup,
      contestName: session.contestName,
      round: group.round,
      group: group.group,
      latestRound: group.latestRound,
      task: _task(group.task),
      rows: [for (final row in group.rows) _groupRow(row)],
      policy: OfficializationPolicy.fromWire(group.scoresBecomeOfficial?.json),
      preliminary: group.preliminary,
    );
  });

  /// How many decimals the contest's times have; null when it does not say.
  static int? _timeDecimals(ParticipantEntryContextDto entry) => [
    for (final field in entry.fields)
      if (field.key == 'time_flown' || field.key == RoundTask.attemptKey(1))
        field.precision,
  ].firstOrNull;

  /// How precise a round's times and scores are. The group answer does not say,
  /// the entry answer does. Results are worth showing without it.
  Future<({int? time, int? score})?> _decimalsOf(
    int round, {
    required int? flight,
    required String pilotId,
  }) async {
    try {
      final entry = await _client.participantEntryContext(
        round,
        flight: flight,
        pilotId: _subject(pilotId),
      );
      return (time: _timeDecimals(entry), score: entry.decimalPlaces);
    } on Exception {
      return null;
    }
  }

  GroupResultRow _groupRow(ParticipantGroupRowDto row) {
    final kind = switch (row.state) {
      ParticipantScoreState.zero => GroupRowKind.zero,
      ParticipantScoreState.notEntered ||
      ParticipantScoreState.draft => GroupRowKind.noScore,
      ParticipantScoreState.retired => GroupRowKind.retired,
      _ => GroupRowKind.scored,
    };
    final seconds = row.timeFlownSeconds;
    final height = row.launchHeight;
    final score = row.flightScore;
    return GroupResultRow(
      name: row.pilotName,
      pilotNumber: row.pilotNumber,
      kind: kind,
      time: seconds == null ? null : FlightTimeInput.format(seconds.toDouble()),
      height: height?.round(),
      landing: row.landingPoints,
      noLandingBonus: row.noLandingBonus,
      rawScore: row.rawScore == null ? null : ScoreFormat.score(row.rawScore!),
      rawValue: row.rawScore,
      scoreValue: kind == GroupRowKind.noScore ? null : score,
      // A missing score is not in the standings yet, so it gets no value even
      // when the server carries an estimate.
      score: kind == GroupRowKind.noScore || score == null
          ? null
          : ScoreFormat.score(score),
      zeroReason: row.zeroReason?.toLowerCase(),
      isYou: row.isYou,
      reviewPending: row.reviewPending,
      counts: row.counts,
      indicator: _indicator(row.indicator),
      reFlightGranted: row.reFlightGranted,
      attempts: _attempts(row.attempts),
    );
  }

  @override
  Future<ResultsView> results(String contestId, {int? asOfRound}) =>
      _read(() async {
        final session = _session();
        final overall = await _client.participantOverallResults(
          asOfRound: asOfRound,
        );
        final place = overall.yourPlace;
        final score = overall.yourScore;
        return ResultsView(
          contestName: session.contestName,
          latestRound: overall.latestRound,
          heldRound: overall.heldAtRound,
          policy: OfficializationPolicy.fromWire(
            overall.scoresBecomeOfficial?.json,
          ),
          preliminary: overall.preliminary,
          snapshot: ResultsSnapshot(
            round: overall.asOfRound,
            ordinal: place == null ? '–' : ScoreFormat.ordinal(place),
            score: score == null ? '–' : ScoreFormat.score(score),
            pilots: [
              for (final line in overall.standings)
                StandingLine(
                  place: line.tied ? '${line.place}=' : '${line.place}',
                  name: line.pilotName,
                  score: ScoreFormat.score(line.score),
                  isYou: line.isYou,
                  tied: line.tied,
                  reviewPending: line.reviewPending,
                ),
            ],
            // Absent in the first field release, which has no teams.
            teams: [
              for (final team in overall.teamStandings ?? const [])
                StandingLine(
                  place: team.tied ? '${team.place}=' : '${team.place}',
                  name: team.teamName,
                  score: ScoreFormat.score(team.score),
                  isYou: team.isYourTeam,
                  tied: team.tied,
                ),
            ],
          ),
        );
      });
}
