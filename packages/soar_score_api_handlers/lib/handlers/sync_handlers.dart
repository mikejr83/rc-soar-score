import 'package:logging/logging.dart';
import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';
import 'package:soar_score_api/soar_score_api.dart';
import 'package:soar_score_api_handlers/auth/principal.dart';
import 'package:soar_score_api_handlers/handlers/submission_review_handlers.dart';
import 'package:soar_score_api_handlers/handlers/contest_authorization.dart';
import 'package:soar_score_api_handlers/handlers/health_handler.dart';
import 'package:soar_score_api_handlers/handlers/request_body.dart';
import 'package:soar_score_core/soar_score_core.dart';

final _logger = Logger('Sync');

/// Adds the sync routes to [router] (which is mounted under `/api/v1`):
///
/// - `GET /sync/info` the protocol and schema ranges the service accepts
/// - `POST /installations`, `GET /installations`,
///   `POST /installations/{id}/revoke` register, list and revoke the caller's
///   installations
/// - `POST /contests/{contestId}/activations` makes an installation the
///   contest's administration installation
/// - `GET /contests/{contestId}/download` and `.../export` a complete
///   contest — the export adds the raw score revisions, audit history,
///   conflicts, tombstones, pending mutations and publication references —
///   paged like an exchange; `POST /contests/import` restores one, keeping
///   every identifier, refusing a partial page and refusing a contest that
///   is already stored
/// - `GET /sync/revision` where a scope's log stands, to learn cheaply
///   whether anything changed (`contest_id` picks a contest, else the
///   caller's own data)
/// - `POST /sync/exchange` pushes unsent mutations and pulls the changes
///   after the cursor for one scope
/// - `POST /sync/first-upload` stores a contest the service has never seen,
///   with its whole history, in one transaction or not at all
/// - `GET /sync/system-data` the pull-only system data stream
/// - `POST /sync/conflicts/{conflictId}/resolve` the director's decision for
///   a conflict
///
/// Specified in `plan/architecture-requirements/sync-protocol.md`. The
/// hosted server only: the embedded instance has no installations and
/// answers 409 `backend_only`. Problems with a single mutation are results in
/// the exchange response, never HTTP errors; the whole request is refused
/// only for a version outside the range (426 or 409), a revoked installation
/// (403) or an expired page token (410).
///
/// Returns the `GET /sync/info` handler, so the caller can also serve it
/// without a sign-in: an app learns it must update before anyone signs in.
Handler addSyncRoutes(
  Router router,
  Repository repository, {
  required SyncVersions versions,
  RecalculationService? recalculation,
  bool publishingEnabled = false,
}) {
  final installations = InstallationSyncService(repository);
  // Results never sync, so the service rebuilds a contest's after it accepts
  // changes to it. An import rebuilds them too, so pending scores stay
  // pending as they came.
  final results = recalculation ?? RecalculationService.automatic(repository);
  final acceptor = SyncAcceptorService(
    repository,
    versions: versions,
    recalculation: results,
    // A synced change republishes as the contest's update mode calls for.
    publicUpdates: publishingEnabled ? PublicUpdateService(repository) : null,
  );
  // The contest's own archive: a paged download, an export that adds the
  // history, and an import that restores one keeping every identifier.
  final archives = ContestArchiveService(
    repository,
    versions: versions,
    recalculation: results,
  );

  addSubmissionReviewRoutes(router, repository, acceptor);

  Response info(Request request) => jsonResponse(
    SyncInfoDto(
      protocolVersion: versions.protocolVersion,
      minProtocolVersion: versions.minProtocolVersion,
      minSchemaVersion: versions.minSchemaVersion,
      maxSchemaVersion: versions.maxSchemaVersion,
      serverTime: acceptor.serverTime,
      capabilities: acceptor.capabilities,
      minClientVersion: versions.minClientVersion,
      latestClientVersion: versions.latestClientVersion,
    ).toJson(),
  );
  router.get('/sync/info', info);

  router.post('/installations', (Request request) async {
    final principal = requirePrincipal(request);
    final body = await readJsonBody(
      request,
      RegisterInstallationRequest.fromJson,
    );
    _logger.info(
      'Registering installation for account ${principal.accountId} with id ${body.id}',
    );
    final installation = await installations.register(
      accountId: principal.accountId,
      id: body.id,
      label: body.label,
      platform: body.platform,
    );
    return jsonResponse(installation.toJson());
  });

  router.get('/installations', (Request request) async {
    final principal = requirePrincipal(request);
    _logger.fine('Listing installations for account ${principal.accountId}');
    final found = await installations.list(principal.accountId);
    _logger.fine(
      'Found ${found.length} installations for account ${principal.accountId}',
    );
    return jsonResponse(<String, dynamic>{
      'installations': [for (final i in found) i.toJson()],
    });
  });

  router.post('/installations/<id>/revoke', (Request request, String id) async {
    final principal = requirePrincipal(request);
    final installation = await installations.revoke(
      accountId: principal.accountId,
      id: Id.parse(id),
    );
    _logger.fine('Revoked installation $id for account ${principal.accountId}');
    return jsonResponse(installation.toJson());
  });

  router.post('/contests/<contestId>/activations', (
    Request request,
    String contestId,
  ) async {
    final principal = requirePrincipal(request);
    final id = Id.parse(contestId);
    // The contest's director, before the body is read. The installation's
    // owner is a different check and stays in the service.
    await requireContestDirector(request, repository, id);
    final body = await readJsonBody(
      request,
      ActivateInstallationRequest.fromJson,
    );
    final activation = await installations.activate(
      accountId: principal.accountId,
      contestId: id,
      installationId: body.installationId,
      kind: body.kind,
    );
    return jsonResponse(activation.toJson());
  });

  // One page of a download or an export. A GET carries the versions as
  // required query parameters, since a GET has no body to carry them in.
  Future<Response> archivePage(
    Request request,
    Id id, {
    required bool full,
    required String kind,
  }) async {
    final principal = requirePrincipal(request);
    // The contest's director, before anything is read or built: an unknown
    // contest is a 404 and a foreign one a 403.
    await requireContestDirector(request, repository, id);
    final params = request.url.queryParameters;
    final protocol = int.tryParse(params['protocol_version'] ?? '');
    final schema = int.tryParse(params['schema_version'] ?? '');
    if (protocol == null || schema == null) {
      throw ArgumentError(
        'protocol_version and schema_version are required query parameters.',
      );
    }
    final page = await archives.archive(
      accountId: principal.accountId,
      contestId: id,
      full: full,
      protocolVersion: protocol,
      schemaVersion: schema,
      pageToken: params['page_token'],
    );
    // Counts only: no account, contest content or payload.
    _logger.info(
      'Contest ${id.value} $kind by account ${principal.accountId}: '
      'rows=${page.data.values.fold<int>(0, (n, rows) => n + rows.length)} '
      'more=${page.nextPageToken != null}',
    );
    return jsonResponse(
      ContestArchiveDto(
        protocolVersion: versions.protocolVersion,
        schemaVersion: versions.maxSchemaVersion,
        contestId: id,
        serverSequence: page.serverSequence,
        data: page.data,
        nextPageToken: page.nextPageToken,
      ).toJson(),
    );
  }

  router.get(
    '/contests/<contestId>/download',
    (Request request, String contestId) async => archivePage(
      request,
      Id.parse(contestId),
      full: false,
      kind: 'downloaded',
    ),
  );

  router.get(
    '/contests/<contestId>/export',
    (Request request, String contestId) async =>
        archivePage(request, Id.parse(contestId), full: true, kind: 'exported'),
  );

  router.post('/contests/import', (Request request) async {
    final principal = requirePrincipal(request);
    final body = await readJsonBody(
      request,
      ContestArchiveDto.fromJson,
      maxBytes: contestImportMaxBodyBytes,
    );
    // Every export page carries every table key, so a first page containing
    // the contest and its dependencies can pass validation even when later
    // pages still hold history; persisting that partial archive would make
    // the complete retry fail `contest_exists`, so the request is refused
    // before anything is written.
    if (body.nextPageToken != null) {
      throw ArgumentError(
        'An import stores a complete archive; a body that carries a '
        'next_page_token is one page of several. Download every page and '
        'import the merged archive.',
      );
    }
    // No contest-director check: the contest does not exist yet. The service
    // checks the archive's own contest and owner, and refuses a contest that
    // is already stored without changing anything.
    final receipt = await archives.importContest(
      accountId: principal.accountId,
      contestId: body.contestId,
      tables: body.data,
      protocolVersion: body.protocolVersion,
      schemaVersion: body.schemaVersion,
    );
    _logger.info(
      'Contest ${receipt.contestId.value} imported by account '
      '${principal.accountId}: rows=${receipt.rowCount}',
    );
    return jsonResponse(
      ContestArchiveDto(
        protocolVersion: versions.protocolVersion,
        schemaVersion: versions.maxSchemaVersion,
        contestId: receipt.contestId,
        serverSequence: receipt.serverSequence,
        data: body.data,
      ).toJson(),
    );
  });

  router.get('/sync/revision', (Request request) async {
    final principal = requirePrincipal(request);
    final raw = request.url.queryParameters['contest_id'];
    final Id? contestId;
    try {
      contestId = raw == null ? null : Id.parse(raw);
    } on ArgumentError {
      throw ArgumentError.value(raw, 'contest_id', 'is not a contest id');
    }
    // Unlike an exchange, which must accept the first upload of a contest the
    // service does not hold yet, a read needs a contest that exists and is the
    // caller's: a deleted contest keeps its log, which is not for anyone else.
    if (contestId != null) {
      await requireContestDirector(request, repository, contestId);
    }
    final sequence = await acceptor.revision(
      accountId: principal.accountId,
      scope: contestId == null
          ? DirectorScopeKey(principal.accountId)
          : ContestScopeKey(contestId),
    );
    return jsonResponse(
      SyncRevisionDto(
        accountId: principal.accountId,
        contestId: contestId,
        sequence: sequence,
      ).toJson(),
    );
  });

  router.post('/sync/exchange', (Request request) async {
    final principal = requirePrincipal(request);
    final body = await readJsonBody(
      request,
      SyncExchangeRequest.fromJson,
      maxBytes: syncExchangeMaxBodyBytes,
    );
    if (body.mutations.length > syncExchangeMaxMutations) {
      throw ArgumentError(
        'an exchange takes at most $syncExchangeMaxMutations mutations',
      );
    }
    final watch = Stopwatch()..start();
    final output = await acceptor.exchange(
      accountId: principal.accountId,
      input: SyncExchangeInput(
        protocolVersion: body.protocolVersion,
        schemaVersion: body.schemaVersion,
        installationId: body.installationId,
        firstUpload: _firstUploadOf(body.firstUpload),
        scope: _scopeOf(body.scope),
        lastAcknowledgedSequence: body.lastAcknowledgedSequence,
        pageToken: body.pageToken,
        mutations: [for (final m in body.mutations) _mutationOf(m)],
      ),
    );
    final results = <MutationOutcome, int>{};
    for (final r in output.results) {
      results[r.outcome] = (results[r.outcome] ?? 0) + 1;
    }
    // Counts and timing only: no account, installation or payload.
    _logger.info(
      'Exchange handled: scope=${body.scope.contestId == null ? 'director' : 'contest/${body.scope.contestId!.value}'} '
      'mutationsIn=${body.mutations.length} '
      'results=${results.isEmpty ? 'none' : results.entries.map((e) => '${e.key.name}:${e.value}').join(',')} '
      'changesOut=${output.changes.length} '
      'more=${output.nextPageToken != null} '
      'acceptorMs=${watch.elapsedMilliseconds}',
    );
    return jsonResponse(
      SyncExchangeResponse(
        protocolVersion: versions.protocolVersion,
        results: [for (final r in output.results) _resultOf(r)],
        changes: [for (final c in output.changes) _changeOf(c)],
        conflicts: [
          for (final c in output.conflicts)
            SyncConflictRef(id: c.id, requiresAction: c.requiresAction),
        ],
        nextPageToken: output.nextPageToken,
        serverSequence: output.serverSequence,
      ).toJson(),
    );
  });

  router.post('/sync/first-upload', (Request request) async {
    final principal = requirePrincipal(request);
    final body = await readJsonBody(
      request,
      SyncFirstUploadRequest.fromJson,
      maxBytes: syncExchangeMaxBodyBytes,
    );
    if (body.mutations.length > syncExchangeMaxMutations) {
      throw ArgumentError(
        'a first upload takes at most $syncExchangeMaxMutations mutations',
      );
    }
    final watch = Stopwatch()..start();
    final output = await acceptor.firstUpload(
      accountId: principal.accountId,
      input: FirstUploadInput(
        protocolVersion: body.protocolVersion,
        schemaVersion: body.schemaVersion,
        installationId: body.installationId,
        contestId: body.contestId,
        mutations: [for (final m in body.mutations) _mutationOf(m)],
      ),
    );
    // Counts and timing only: no account, installation or payload.
    _logger.info(
      'First upload handled: contest=${body.contestId.value} '
      'mutationsIn=${body.mutations.length} '
      'accepted=${output.results.length} '
      'repeat=${output.results.any((r) => r.replayed)} '
      'acceptorMs=${watch.elapsedMilliseconds}',
    );
    return jsonResponse(
      SyncFirstUploadResponse(
        protocolVersion: versions.protocolVersion,
        results: [for (final r in output.results) _resultOf(r)],
        acknowledgedSequence: output.acknowledgedSequence,
      ).toJson(),
    );
  });

  router.get('/sync/system-data', (Request request) {
    requirePrincipal(request);
    final after = int.tryParse(
      request.url.queryParameters['after_sequence'] ?? '',
    );
    if (after == null || after < 0) {
      throw ArgumentError('after_sequence must be a non-negative integer.');
    }
    final page = acceptor.systemData(afterSequence: after);
    return jsonResponse(
      SystemDataResponse(
        changes: [for (final c in page.changes) _changeOf(c)],
        systemDataSeq: page.systemDataSeq,
      ).toJson(),
    );
  });

  router.post('/sync/conflicts/<conflictId>/resolve', (
    Request request,
    String conflictId,
  ) async {
    final principal = requirePrincipal(request);
    final id = Id.parse(conflictId);
    // The decider of the conflict's scope, before the body is read.
    await acceptor.requireConflictDecider(
      accountId: principal.accountId,
      conflictId: id,
    );
    final body = await readJsonBody(request, ResolveConflictRequest.fromJson);
    _logger.info(
      'Resolving conflict $conflictId for account ${principal.accountId}',
    );
    final result = await acceptor.resolveConflict(
      accountId: principal.accountId,
      conflictId: id,
      clientMutationId: body.clientMutationId,
      choice: body.choice,
      payload: body.payload,
    );
    return jsonResponse(_resultOf(result).toJson());
  });

  return info;
}

SyncScopeKey _scopeOf(SyncScopeDto scope) => scope.contestId != null
    ? ContestScopeKey(scope.contestId!)
    : DirectorScopeKey(scope.ownerAccountId!);

SyncMutation _mutationOf(SyncMutationDto m) => SyncMutation(
  id: m.id,
  clientMutationId: m.clientMutationId,
  entityType: m.entityType,
  entityId: m.entityId,
  baseRevision: m.baseRevision,
  authority: m.authority,
  clientTime: m.clientTime,
  dependsOnMutationId: m.dependsOnMutationId,
  aggregateId: m.aggregateId,
  payload: m.payload,
);

SyncMutationResult _resultOf(MutationResult r) => SyncMutationResult(
  clientMutationId: r.clientMutationId,
  outcome: r.outcome,
  revision: r.revision,
  sequence: r.sequence,
  reasonCode: r.reasonCode,
  currentRevision: r.currentRevision,
  dependsOn: r.dependsOn,
  replayed: r.replayed ? true : null,
);

SyncChangeDto _changeOf(AcceptedChange c) => SyncChangeDto(
  sequence: c.sequence,
  entityType: c.entityType,
  entityId: c.entityId,
  revision: c.revision,
  payload: c.payload,
  aggregateId: c.aggregateId,
);

FirstUploadPhase? _firstUploadOf(String? wire) {
  if (wire == null) return null;
  return FirstUploadPhase.tryParse(wire) ??
      (throw ArgumentError.value(
        wire,
        'first_upload',
        'is not open or finish',
      ));
}
