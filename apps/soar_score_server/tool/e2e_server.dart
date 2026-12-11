import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:shelf/shelf.dart';
import 'package:shelf/shelf_io.dart' as shelf_io;
import 'package:soar_score_api_handlers/soar_score_api_handlers.dart';
import 'package:soar_score_core/soar_score_core.dart'
    show
        Authority,
        Id,
        Invitation,
        InvitationCodec,
        InvitationService,
        MutationMetadata,
        ParticipantAccess,
        ParticipantDirectoryEntry,
        ProtectedCredential,
        ReFlightService,
        ReviewRequest,
        ScoreAttempt,
        ScorePlaceholder,
        ScorePlaceholderState,
        ParticipantScoresService,
        PromoteSubmissionService,
        ParticipantSubmissionRefusal,
        ScoresService;
import 'package:soar_score_data/soar_score_data.dart';

import 'e2e_database.dart';
import 'e2e_directory.dart';
import 'e2e_pilot_account.dart';

/// The secret the E2E server signs invitation links with. Public on purpose:
/// this server is never deployed.
const e2eInvitationSecret = 'e2e-invitation-secret-at-least-32-bytes-long';

/// The API server the web end-to-end tests run against.
///
/// NOT for deployment: it skips token checks, so every request acts as the
/// installation's Local account, exactly like the Windows build's embedded
/// server. It serves a fresh SQLite database with the system data and the
/// demo data, and allows cross-origin calls so the browser build can reach it.
///
///     dart run tool/e2e_server.dart [--port 8080] [--database <file>]
///         [--profile native|server]
///
/// `--profile native` (the default) is the contest app's installation
/// database with the demo data. `--profile server` is the hosted server's
/// profile with only the system data and one director account: the self
/// scoring app's journey (`scripts/e2e-score.sh`) needs it, because invitations
/// exist only on the hosted server.
/// `--publishing` adds the backend tables to the native profile as well, while
/// keeping its Local account and demo data for the contest lifecycle journey.
/// The journey's server then acts as a signed-in registered director (the
/// Local account's id), owns the demo data, and holds the two listed
/// directory pilots of `tool/e2e_directory.dart`, so the directory lookups,
/// copies and refreshes answer as a real hosted server would.
///
/// Without `--database` it uses a new temporary file, deleted on exit. It
/// prints `E2E_SERVER_READY <port>` once it listens; `scripts/e2e` waits for
/// that line.
///
/// Matrix draws are held for a few seconds (`DelayedDrawRunner`) so a journey
/// can see their progress and cancel one.
///
/// `GET /api/v1/sync/revision` answers with the count of writes accepted so
/// far, standing in for the hosted server's sync log (the web app's Refresh).
///
/// `POST /__e2e/fail-next-write` makes the next write (any method but GET,
/// HEAD and OPTIONS) answer 503 once, so a journey can check what the app
/// does when a save fails and then succeeds on Retry. Test-only, like the
/// rest of this server. The Windows run does the same inside the app
/// (`FailNextWrite` in `soar_score_contest`).
/// `POST /__e2e/unfinished-score-write` stores an incomplete correction for
/// the assignment named by `assignment_id`, to exercise discard recovery.
/// Without `--publishing` the native profile's database omits the directory
/// tables, so the fixture answers directory lookups with an empty result.
///
/// `POST /__e2e/directory-update` changes one of the seeded directory
/// pilots' club and city (`{"pilot": "a" | "b"}`, with optional `club` and
/// `city`), so a journey that took the pilot's details can see the "newer
/// details" offer after the entry changed. The answer is the updated entry.
/// Test-only, like the rest of this server.
///
/// `POST /__e2e/pilot-submission` stores a pilot's own score the way the
/// self-scoring app's submission does (a preliminary `ScoreAttempt`; the row
/// shows the "Pilot entry" chip until the director saves), for a database that
/// has no invitations: the contest app's journeys run on the installation
/// profile, where a real invitation cannot exist. The body is
/// `{"contest_id", "participation_id", "round", "components"}`. The
/// submission is made through `ScoresService.submitParticipantScore` with a
/// made-up guest and invitation, so it is checked as a real one is. A
/// refusal (the pilot already has a score, say) answers 409 with its reason. Test-only,
/// like the rest of this server.
///
/// `POST /__e2e/pilot-review` opens a review request on the pilot's own
/// submission of a round (the slot becomes `InReview`), as the self-scoring
/// app's "request a review" will. The body is `{"contest_id",
/// "participation_id", "round", "components", "message"}`, `components` being
/// the values the pilot proposes. Review creation is not built yet (#145), so
/// this writes the request through the repository, as the demo seeder does.
/// Answers 409 when the pilot has no submission in that round. Test-only,
/// like the rest of this server.
///
/// `POST /__e2e/director-adopt` makes every pending submission of a round
/// official the way the director's "mark official" does
/// (`ScoresService.promoteSubmission`, acting as the Local account), so a
/// journey that put pending submissions into its contest can finish the round
/// without driving the UI for each row. An open review on a slot is
/// superseded, as in a real adoption. The body is `{"contest_id", "round"}`;
/// the answer says how many were adopted. Test-only, like the rest of this
/// server.
///
/// `POST /__e2e/director-reflight` awards a re-flight of a whole group the way
/// the contest app's director does (`ReFlightService.reflyGroup`, acting as the
/// Local account). The body is `{"contest_id", "round", "group",
/// "participation_ids"}`: the pilots of that group who are awarded it. There is
/// no REST route for it yet, so a journey that needs a re-flight asks here.
/// Test-only, like the rest of this server.
///
/// With `--profile server` the server also has a pilot account, Penny Pilot
/// (registered, verified email [e2ePilotEmail], no contests), which a request
/// acts as when it sends `Authorization: Bearer e2e-pilot` ([e2ePilotToken]);
/// every other request acts as the director, as before. This stands in for the
/// signed-in self-scoring app's Auth0 token. `POST /__e2e/pilot-account-link`
/// puts the account in front of a participation as an "Is this you?" candidate
/// or a confirmed link; see [e2ePilotAccountLink]. Test-only.
///
/// Invitations (the self-scoring app's links and guest sessions) are on, signed
/// with the fixed [e2eInvitationSecret]. `POST /__e2e/advance-clock?hours=N`
/// moves the invitation service's clock forward by N hours, so a journey can
/// reach the end of the 24 hours a completed contest's links stay open
/// without waiting. It moves only that clock (link expiry and guest sessions),
/// not stored timestamps. Test-only, like the rest of this server.
Future<void> main(List<String> args) async {
  final port = int.parse(_option(args, '--port') ?? '8080');
  final given = _option(args, '--database');
  final directory = given == null
      ? await Directory.systemTemp.createTemp('soar_score_e2e_')
      : null;
  final file = File(given ?? '${directory!.path}/soar_score_e2e.db');
  if (given != null && file.existsSync()) file.deleteSync();

  final serverProfile = (_option(args, '--profile') ?? 'native') == 'server';
  final publishingEnabled = args.contains('--publishing');
  final database = E2eDatabase(
    serverProfile
        ? NativeDatabase(file, enableMigrations: true)
        : NativeDatabase.createInBackground(file, enableMigrations: true),
    profile: serverProfile ? DatabaseProfile.server : DatabaseProfile.native,
    publishingEnabled: publishingEnabled,
  );
  final localAccountId = await seedE2eDatabase(
    database,
    serverProfile: serverProfile,
    publishingEnabled: publishingEnabled,
  );
  final repository = Repository(database);
  // The native profile with publishing on holds the listed directory pilots
  // the journey's directory steps exercise.
  final directoryPilots = publishingEnabled
      ? await seedE2eDirectoryPilots(repository)
      : const <String, Id>{};

  final clock = _AdvanceableClock();
  // Only the service gets the advanceable clock: link and guest session
  // expiry are enforced inside it. The participant handler keeps the real
  // clock, which only sets the cookie's Max-Age at resolve time; do not hand
  // it this clock.
  final invitations = InvitationService(
    repository,
    InvitationCodec.fromText(e2eInvitationSecret),
    clock: clock.now,
  );
  // The server profile also has the pilot account the signed-in self-scoring
  // app acts as; the installation profile has no such accounts.
  final pilotId = serverProfile ? await seedE2ePilotAccount(repository) : null;
  final inFlight = InFlightRequests();
  final handler = Pipeline()
      .addMiddleware(inFlight.middleware)
      .addMiddleware(_cors())
      .addMiddleware(_journeyLog())
      .addMiddleware(_failNextWrite())
      .addMiddleware(
        serverProfile || publishingEnabled
            ? (inner) => inner
            : _emptyDirectory(),
      )
      .addMiddleware(_syncRevision(localAccountId))
      .addMiddleware(_advanceClock(clock))
      .addMiddleware(_pilotSubmission(repository))
      .addMiddleware(_unfinishedScoreWrite(repository, localAccountId))
      .addMiddleware(_pilotReview(repository))
      .addMiddleware(_directorAdopt(repository, localAccountId))
      .addMiddleware(_directorReFlight(repository, localAccountId))
      .addMiddleware(_directoryUpdate(repository, directoryPilots))
      .addMiddleware(
        pilotId == null
            ? (inner) => inner
            : e2ePilotAccountLink(repository, invitations, pilot: pilotId),
      )
      .addHandler(
        buildApiHandler(
          name: 'soar_score_e2e',
          displayName: 'Soar Score E2E test server',
          version: '0.0.0',
          schemaRevision: database.schemaVersion,
          repository: repository,
          publishingEnabled: publishingEnabled,
          invitations: invitations,
          authMiddleware: pilotId == null
              ? fixedPrincipal(Principal(accountId: localAccountId))
              : e2ePrincipal(director: localAccountId, pilot: pilotId),
          // Draws are held a few seconds so a journey can see their progress
          // and cancel one.
          drawRunner: const DelayedDrawRunner(IsolateDrawRunner()),
        ),
      );
  final server = await shelf_io.serve(
    handler,
    InternetAddress.loopbackIPv4,
    port,
  );

  Future<void> stop(ProcessSignal _) async {
    // Refuse new requests, let the running ones answer, and only then close
    // the database under them; force is the fallback for a stuck connection.
    final graceful = server.close();
    await inFlight.drain();
    try {
      await graceful.timeout(const Duration(seconds: 10));
    } on TimeoutException {
      await server.close(force: true);
    }
    await database.close();
    if (directory != null) await directory.delete(recursive: true);
    exit(0);
  }

  ProcessSignal.sigint.watch().listen(stop);
  if (!Platform.isWindows) ProcessSignal.sigterm.watch().listen(stop);
  stdout.writeln('E2E_SERVER_READY ${server.port}');
}

String? _option(List<String> args, String name) {
  final i = args.indexOf(name);
  return i >= 0 && i + 1 < args.length ? args[i + 1] : null;
}

/// The native profile without `--publishing` has no directory tables, so a
/// lookup that reached them would fail; answer empty instead.
Middleware _emptyDirectory() =>
    (inner) => (request) async {
      if (request.method == 'POST' &&
          request.url.path == 'api/v1/directory/lookups') {
        return Response.ok(
          jsonEncode({'results': []}),
          headers: {'content-type': 'application/json'},
        );
      }
      return inner(request);
    };

/// Answers cross-origin calls from whatever origin the test app is served on.
/// The self-scoring app sends its guest cookie (`withCredentials`), and a
/// browser refuses a wildcard `Access-Control-Allow-Origin` for such a call, so
/// the request's own origin and headers are echoed and credentials allowed.
Map<String, String> _corsHeaders(Request request) => {
  'Access-Control-Allow-Origin': request.headers['origin'] ?? '*',
  'Access-Control-Allow-Credentials': 'true',
  'Access-Control-Allow-Methods': 'GET, POST, PUT, PATCH, DELETE, OPTIONS',
  'Access-Control-Allow-Headers':
      request.headers['access-control-request-headers'] ?? '*',
  'Vary': 'Origin',
};

Middleware _cors() =>
    (inner) => (request) async {
      if (request.method == 'OPTIONS') {
        return Response.ok('', headers: _corsHeaders(request));
      }
      final response = await inner(request);
      return response.change(headers: _corsHeaders(request));
    };

/// `POST /__e2e/log` prints its body as a line starting `[E2E]`, so a journey
/// that runs in the browser (and prints nothing live) can show its progress
/// in this server's output; `scripts/e2e-contest.sh` echoes those lines.
Middleware _journeyLog() =>
    (inner) => (request) async {
      if (request.method == 'POST' && request.url.path == '__e2e/log') {
        stdout.writeln('[E2E] ${(await request.readAsString()).trim()}');
        return Response.ok('logged');
      }
      return inner(request);
    };

/// See `POST /__e2e/fail-next-write` in the library comment.
Middleware _failNextWrite() {
  var failNext = false;
  return (inner) => (request) async {
    if (request.method == 'POST' &&
        request.url.path == '__e2e/fail-next-write') {
      failNext = true;
      return Response.ok('The next write will fail.');
    }
    final isWrite = !{'GET', 'HEAD', 'OPTIONS'}.contains(request.method);
    if (failNext && isWrite) {
      failNext = false;
      return Response(
        503,
        headers: {'content-type': 'application/json; charset=utf-8'},
        body: jsonEncode({
          'error': {
            'code': 'unavailable',
            'message': 'The E2E server was told to fail this write.',
          },
        }),
      );
    }
    return inner(request);
  };
}

/// Answers `GET /api/v1/sync/revision` for the web app's Refresh, which the
/// hosted server answers from the sync log. This server runs the installation
/// profile, which has no sync log, so it counts the writes it has accepted
/// instead: a number that moves exactly when the data changed, like the real
/// one. Test-only, like the rest of this server.
Middleware _syncRevision(Id accountId) {
  var writes = 0;
  return (inner) => (request) async {
    if (request.method == 'GET' && request.url.path == 'api/v1/sync/revision') {
      return Response.ok(
        jsonEncode({
          'account_id': accountId.value,
          'contest_id': request.url.queryParameters['contest_id'],
          'sequence': writes,
        }),
        headers: {'content-type': 'application/json; charset=utf-8'},
      );
    }
    final response = await inner(request);
    final isWrite = !{'GET', 'HEAD', 'OPTIONS'}.contains(request.method);
    if (isWrite && response.statusCode < 300) writes++;
    return response;
  };
}

/// The invitation service's clock: real time plus whatever
/// `POST /__e2e/advance-clock` has added.
class _AdvanceableClock {
  Duration _offset = Duration.zero;

  DateTime now() => DateTime.now().toUtc().add(_offset);

  void advance(Duration by) => _offset += by;
}

/// See `POST /__e2e/advance-clock` in the library comment.
Middleware _advanceClock(_AdvanceableClock clock) =>
    (inner) => (request) async {
      if (request.method == 'POST' &&
          request.url.path == '__e2e/advance-clock') {
        final hours = int.tryParse(request.url.queryParameters['hours'] ?? '');
        if (hours == null || hours < 0) {
          return Response.badRequest(body: 'Pass ?hours=<whole hours>.');
        }
        clock.advance(Duration(hours: hours));
        return Response.ok('The invitation clock is now ${clock.now()}.');
      }
      return inner(request);
    };

/// See `POST /__e2e/pilot-submission` in the library comment.
Middleware _pilotSubmission(Repository repository) =>
    (inner) => (request) async {
      if (request.method != 'POST' ||
          request.url.path != '__e2e/pilot-submission') {
        return inner(request);
      }
      final body =
          jsonDecode(await request.readAsString()) as Map<String, dynamic>;
      final contest = await repository.contestRepository.findById(
        Id.parse(body['contest_id'] as String),
      );
      final participation = await repository.contestParticipationRepository
          .findById(Id.parse(body['participation_id'] as String));
      if (contest == null || participation == null) {
        return Response.notFound('No such contest or participation.');
      }
      final latest = await repository.matrixRevisionRepository.latestForContest(
        contest.id,
      );
      if (latest == null) return Response.badRequest(body: 'No draw yet.');
      final guest = Id.create();
      final invitation = Invitation(
        id: Id.create(),
        contestId: contest.id,
        contestParticipationId: participation.id,
        protectedCredential: ProtectedCredential('e2e-no-real-credential'),
        issuedBy: guest,
        issuedAt: DateTime.now().toUtc(),
        clientMutationId: 'e2e-pilot-submission-${Id.create().value}',
      );
      final access = ParticipantAccess(
        guestAccountId: guest,
        invitation: invitation,
        participation: participation,
        contest: contest,
        readOnly: false,
      );
      try {
        await ScoresService(repository).submitParticipantScore(
          access,
          body['round'] as int,
          clientMutationId: 'e2e-pilot-${Id.create().value}',
          matrixRevision: latest.revisionNumber,
          components: Map<String, Object?>.from(body['components'] as Map),
          sourceDevice: 'e2e',
        );
      } on ParticipantSubmissionRefusal catch (refusal) {
        // Answered here so the browser can read it (an escaped error is a
        // 500 without CORS headers, which it reports as "Failed to fetch").
        return Response(409, body: '${refusal.code}: ${refusal.message}');
      }
      return Response(201, body: 'The pilot submission is stored.');
    };

/// Creates the retained first part of an unfinished synced score correction.
Middleware _unfinishedScoreWrite(Repository repository, Id actor) =>
    (inner) => (request) async {
      if (request.method != 'POST' ||
          request.url.path != '__e2e/unfinished-score-write') {
        return inner(request);
      }
      final body =
          jsonDecode(await request.readAsString()) as Map<String, dynamic>;
      final assignmentId = Id.parse(body['assignment_id'] as String);
      final placeholder = await repository.scorePlaceholderRepository
          .findForAssignment(assignmentId);
      if (placeholder == null || placeholder.scoreRevision == 0) {
        return Response(409, body: 'The assignment has no score.');
      }
      final attempts = await repository.scoreAttemptRepository
          .listForPlaceholder(placeholder.id);
      if (attempts.isEmpty) {
        return Response(409, body: 'The score has no attempt.');
      }
      final previous = attempts.last;
      final mutationId = 'e2e-unfinished-${Id.create().value}';
      await repository.scoreAttemptRepository.append(
        ScoreAttempt(
          id: Id.create(),
          contestId: placeholder.contestId,
          scorePlaceholderId: placeholder.id,
          configRevisionId: previous.configRevisionId,
          matrixRevisionId: previous.matrixRevisionId,
          rawComponents: previous.rawComponents,
          actorId: actor,
          authority: Authority.director,
          clientMutationId: mutationId,
          baseScoreRevision: placeholder.scoreRevision,
          acceptedAt: DateTime.now().toUtc(),
        ),
        metadata: MutationMetadata(
          clientMutationId: mutationId,
          authority: Authority.director,
          clientTime: DateTime.now().toUtc(),
          actorId: actor,
        ),
      );
      return Response.ok('The unfinished score write is stored.');
    };

/// See `POST /__e2e/pilot-review` in the library comment.
Middleware _pilotReview(Repository repository) =>
    (inner) => (request) async {
      if (request.method != 'POST' ||
          request.url.path != '__e2e/pilot-review') {
        return inner(request);
      }
      final body =
          jsonDecode(await request.readAsString()) as Map<String, dynamic>;
      final contestId = Id.parse(body['contest_id'] as String);
      final participationId = Id.parse(body['participation_id'] as String);
      final round = body['round'] as int;
      final rounds = (await repository.roundRepository.listForContest(
        contestId,
      )).where((r) => r.isCurrent && r.ordinal == round);
      ScorePlaceholder? slot;
      for (final r in rounds) {
        for (final assignment
            in await repository.matrixAssignmentRepository.listLiveForRound(
              r.id,
            )) {
          if (assignment.contestParticipationId == participationId) {
            slot = await repository.scorePlaceholderRepository
                .findForAssignment(assignment.id);
          }
        }
      }
      if (slot == null || slot.state != ScorePlaceholderState.submitted) {
        return Response(
          409,
          body: 'The pilot has no pending submission in round $round.',
        );
      }
      final attempt = (await repository.scoreAttemptRepository.findById(
        slot.currentAttemptId!,
      ))!;
      // One mutation id for each write: ids are unique within a contest.
      MutationMetadata metadata() => MutationMetadata(
        clientMutationId: 'e2e-pilot-review-${Id.create().value}',
        authority: Authority.director,
        clientTime: DateTime.now().toUtc(),
        actorId: attempt.actorId,
      );
      await repository.reviewRequestRepository.save(
        ReviewRequest(
          id: Id.create(),
          contestId: contestId,
          scorePlaceholderId: slot.id,
          proposedComponents: Map<String, Object?>.from(
            body['components'] as Map,
          ),
          participantMessage: body['message'] as String?,
          requesterId: attempt.actorId,
          baseScoreRevision: slot.scoreRevision,
          requestedAt: DateTime.now().toUtc(),
        ),
        metadata: metadata(),
      );
      await repository.scorePlaceholderRepository.save(
        ScorePlaceholder(
          id: slot.id,
          contestId: slot.contestId,
          contestParticipationId: slot.contestParticipationId,
          assignmentId: slot.assignmentId,
          state: ScorePlaceholderState.inReview,
          scoreRevision: slot.scoreRevision,
          currentAttemptId: slot.currentAttemptId,
          lockedBy: slot.lockedBy,
          lockedAt: slot.lockedAt,
          revision: slot.revision,
        ),
        metadata: metadata(),
      );
      return Response(201, body: 'The review request is stored.');
    };

/// See `POST /__e2e/director-reflight` in the library comment.
Middleware _directorReFlight(Repository repository, Id accountId) =>
    (inner) => (request) async {
      if (request.method != 'POST' ||
          request.url.path != '__e2e/director-reflight') {
        return inner(request);
      }
      final body =
          jsonDecode(await request.readAsString()) as Map<String, dynamic>;
      final contestId = Id.parse(body['contest_id'] as String);
      final ordinal = body['round'] as int;
      final round = (await repository.roundRepository.listForContest(contestId))
          .firstWhere((r) => r.isCurrent && r.ordinal == ordinal);
      final reFlight = await ReFlightService(repository).reflyGroup(
        contestId,
        id: Id.create(),
        roundId: round.id,
        group: body['group'] as int,
        awardedParticipationIds: {
          for (final id in body['participation_ids'] as List)
            Id.parse(id as String),
        },
        reason: 'E2E re-flight',
        actorId: accountId,
        metadata: MutationMetadata(
          clientMutationId: 'e2e-reflight-${Id.create().value}',
          authority: Authority.director,
          clientTime: DateTime.now().toUtc(),
          actorId: accountId,
        ),
      );
      return Response(201, body: reFlight.id.value);
    };

/// See `POST /__e2e/directory-update` in the library comment.
Middleware _directoryUpdate(Repository repository, Map<String, Id> pilots) {
  return (inner) => (request) async {
    if (request.method != 'POST' ||
        request.url.path != '__e2e/directory-update') {
      return inner(request);
    }
    final body =
        jsonDecode(await request.readAsString()) as Map<String, dynamic>;
    final entryId = pilots[body['pilot'] as String? ?? 'a'];
    final entry = entryId == null
        ? null
        : await repository.participantDirectoryEntryRepository.findById(
            entryId,
          );
    if (entry == null) {
      return Response.badRequest(
        body: 'pilot must be one of the seeded directory pilots.',
      );
    }
    final now = DateTime.now().toUtc();
    final updated = ParticipantDirectoryEntry(
      id: entry.id,
      accountId: entry.accountId,
      firstName: entry.firstName,
      lastName: entry.lastName,
      club: (body['club'] as String?) ?? entry.club,
      faiNumber: entry.faiNumber,
      nationalOrgId: entry.nationalOrgId,
      city: (body['city'] as String?) ?? entry.city,
      state: entry.state,
      country: entry.country,
      isListed: entry.isListed,
      emailVisibleToDirectors: entry.emailVisibleToDirectors,
      createdAt: entry.createdAt,
      updatedAt: now,
    );
    await repository.participantDirectoryEntryRepository.save(updated);
    return Response.ok(
      jsonEncode(updated.toJson()),
      headers: {'content-type': 'application/json'},
    );
  };
}

/// See `POST /__e2e/director-adopt` in the library comment.
Middleware _directorAdopt(Repository repository, Id accountId) =>
    (inner) => (request) async {
      if (request.method != 'POST' ||
          request.url.path != '__e2e/director-adopt') {
        return inner(request);
      }
      final body =
          jsonDecode(await request.readAsString()) as Map<String, dynamic>;
      final contestId = Id.parse(body['contest_id'] as String);
      final round = body['round'] as int;
      var adopted = 0;
      for (final r in (await repository.roundRepository.listForContest(
        contestId,
      )).where((r) => r.isCurrent && r.ordinal == round)) {
        for (final assignment
            in await repository.matrixAssignmentRepository.listLiveForRound(
              r.id,
            )) {
          final slot = await repository.scorePlaceholderRepository
              .findForAssignment(assignment.id);
          if (slot == null ||
              (slot.state != ScorePlaceholderState.submitted &&
                  slot.state != ScorePlaceholderState.inReview)) {
            continue;
          }
          await ScoresService(repository).promoteSubmission(
            contestId,
            assignment.id,
            sourceAttemptId: slot.currentAttemptId!,
            expectedScoreRevision: slot.scoreRevision,
            actorId: accountId,
            metadata: MutationMetadata(
              clientMutationId: 'e2e-adopt-${Id.create().value}',
              authority: Authority.director,
              clientTime: DateTime.now().toUtc(),
              actorId: accountId,
            ),
          );
          adopted++;
        }
      }
      return Response(200, body: '$adopted');
    };
