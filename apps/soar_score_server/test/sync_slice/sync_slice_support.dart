/// The issue #91 sync e2e slice: the real server handler over a real
/// database, and the real client engine over its own native database,
/// bridged in process.
///
/// An engine's [ApiClient] calls the handler through a [MockClient] — the
/// pattern `apps/soar_score_contest/test/platform/two_installations_sync_test.dart`
/// uses — so the whole path (engine, gateway, API client, routing, acceptor,
/// repository, database) runs as it does in production, with no socket, per
/// the api_handlers no-socket convention. The PostgreSQL leg creates and
/// drops a database per run, and skips with an explicit unverified report
/// when none is configured (issue #91's acceptance asks for that report).
library;

import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:postgres/postgres.dart' as pg;
import 'package:shelf/shelf.dart' as shelf;
import 'package:soar_score_api/soar_score_api.dart' show ApiClient;
import 'package:soar_score_api_handlers/soar_score_api_handlers.dart'
    show Principal, fixedPrincipal;
import 'package:soar_score_core/services/services.dart';
import 'package:soar_score_core/soar_score_core.dart' as core;
import 'package:soar_score_data/soar_score_data.dart';
import 'package:soar_score_server/handler.dart';
import 'package:soar_score_sync/soar_score_sync.dart';
import 'package:test/test.dart';

/// The database an API slice test runs on.
enum SyncSliceBackend { sqlite, postgres }

/// Runs [body] once for every backend, each in its own group.
///
/// The PostgreSQL group is reported as skipped when no server is configured:
/// an unverified run, which is how issue #91's acceptance clause reports it.
void forEachSyncSliceBackend(void Function(SyncSliceBackend backend) body) {
  final postgresMissing = PostgresConfig.fromEnvironment() == null;
  for (final backend in SyncSliceBackend.values) {
    group(
      backend.name,
      () => body(backend),
      skip: backend == SyncSliceBackend.postgres && postgresMissing
          ? 'PostgreSQL run unverified: no PostgreSQL instance configured '
                '(set DATABASE_URL or POSTGRES_PASSWORD; '
                'scripts/test-postgres.ps1 starts one)'
          : false,
    );
  }
}

/// One `POST /api/v1/sync/exchange` the bridge carried, as the test sees it.
class BridgedExchange {
  const BridgedExchange({
    required this.scope,
    required this.installationId,
    required this.cursor,
    required this.mutationCount,
    required this.clientMutationIds,
    this.firstUpload,
  });

  /// `contest`, `director` or `other`, from the request's scope.
  final String scope;

  /// The installation the request came from, as its id value.
  final String? installationId;

  /// The `last_acknowledged_sequence` the request pulled from.
  final int cursor;

  final int mutationCount;

  /// The `client_mutation_id`s the request carried, in order.
  final List<String> clientMutationIds;

  /// `open` or `finish` while a first upload runs; null for any other
  /// request.
  final String? firstUpload;
}

/// The in-process bridge between an [ApiClient] and the shelf handler.
///
/// It records every exchange it carries, can drop every request as an
/// unreachable service does, can lose the answer of one mutation-carrying
/// exchange after the handler has committed it, and can answer every request
/// with the expired-token 401 the auth layer sends.
class SyncSliceBridge {
  SyncSliceBridge(this._handler);

  final shelf.Handler _handler;

  /// Every exchange the bridge carried, in order.
  final List<BridgedExchange> exchanges = [];

  late final MockClient httpClient = MockClient(_serve);

  /// The `client_mutation_id`s of every first upload the bridge carried.
  final List<List<String>> firstUploads = [];

  /// Runs while the next first upload is on its way, before the handler.
  Future<void> Function()? duringFirstUpload;

  /// Whether the service hides `first_upload`, as an older one does.
  bool withoutFirstUpload = false;

  /// Whether exchanges of a contest fail to connect; the director's pass.
  bool contestUnreachable = false;

  bool _failNextFirstUpload = false;

  /// The next first upload commits on the server and then loses its answer.
  void failNextFirstUploadAfterCommit() => _failNextFirstUpload = true;

  bool _offline = false;
  bool _failNextMutationExchange = false;
  bool _tokenExpired = false;

  /// An [ApiClient] whose requests go through the bridge, acting as
  /// [director].
  ApiClient clientFor(core.Id director) => ApiClient(
    baseUrl: Uri.parse('http://sync.invalid'),
    tokenProvider: () async => director.value,
    httpClient: httpClient,
  );

  /// Every request fails from now on, as with no network at all.
  void goOffline() => _offline = true;

  /// Requests reach the handler again.
  void goOnline() => _offline = false;

  /// The next exchange that carries mutations commits on the server and then
  /// loses its answer, as a timeout after the commit would. The engine keeps
  /// those mutations pending and sends them again under the same
  /// `client_mutation_id`s.
  void failNextMutationExchangeAfterCommit() =>
      _failNextMutationExchange = true;

  /// Every request is answered with the expired-token 401 the auth layer
  /// sends (`unauthorized`, `www-authenticate: Bearer`) until [renewToken]:
  /// nothing reaches the handler, so nothing is recorded or committed. This
  /// is the shape `bearerAuth` answers a bad token with, not a plainer one,
  /// so the client sees exactly what a real expired token produces.
  void expireToken() => _tokenExpired = true;

  /// The token works again; requests reach the handler once more.
  void renewToken() => _tokenExpired = false;

  static http.Response _expiredTokenResponse() => http.Response(
    '{"error":{"code":"unauthorized","message":"The token is not valid.",'
    '"requestId":null}}',
    401,
    headers: {
      'content-type': 'application/json; charset=utf-8',
      'www-authenticate': 'Bearer',
    },
  );

  Future<http.Response> _serve(http.Request request) async {
    if (_offline) {
      throw http.ClientException('the bridge is offline');
    }
    if (_tokenExpired) {
      return _expiredTokenResponse();
    }
    if (contestUnreachable &&
        request.url.path.endsWith('/sync/exchange') &&
        _scopeLabel(
              (jsonDecode(utf8.decode(request.bodyBytes))
                      as Map<String, Object?>)['scope']
                  as Map<String, Object?>?,
            ) ==
            'contest') {
      throw http.ClientException('the connection was lost');
    }
    final isFirstUpload = request.url.path.endsWith('/sync/first-upload');
    if (isFirstUpload) {
      final body =
          jsonDecode(utf8.decode(request.bodyBytes)) as Map<String, Object?>;
      firstUploads.add([
        for (final m in body['mutations']! as List<Object?>)
          (m! as Map<String, Object?>)['client_mutation_id']! as String,
      ]);
      final during = duringFirstUpload;
      duringFirstUpload = null;
      await during?.call();
    }
    final response = await _handler(
      shelf.Request(
        request.method,
        request.url,
        headers: request.headers,
        body: request.bodyBytes,
      ),
    );
    final bytes = await response.read().expand((chunk) => chunk).toList();
    if (isFirstUpload && _failNextFirstUpload) {
      _failNextFirstUpload = false;
      throw http.ClientException('the answer was lost after the commit');
    }
    if (withoutFirstUpload && request.url.path.endsWith('/sync/info')) {
      final info = jsonDecode(utf8.decode(bytes)) as Map<String, Object?>;
      (info['capabilities']! as List<Object?>).remove('first_upload');
      return http.Response(
        jsonEncode(info),
        response.statusCode,
        headers: {'content-type': 'application/json; charset=utf-8'},
      );
    }
    if (request.method == 'POST' &&
        request.url.path.endsWith('/sync/exchange')) {
      final body =
          jsonDecode(utf8.decode(request.bodyBytes)) as Map<String, Object?>;
      final mutations = body['mutations'] as List<Object?>? ?? const [];
      exchanges.add(
        BridgedExchange(
          scope: _scopeLabel(body['scope'] as Map<String, Object?>?),
          installationId: body['installation_id'] as String?,
          cursor: body['last_acknowledged_sequence'] as int? ?? 0,
          mutationCount: mutations.length,
          clientMutationIds: [
            for (final mutation in mutations)
              (mutation as Map<String, Object?>)['client_mutation_id']
                  as String,
          ],
          firstUpload: body['first_upload'] as String?,
        ),
      );
      if (mutations.isNotEmpty && _failNextMutationExchange) {
        _failNextMutationExchange = false;
        throw http.ClientException('the answer was lost after the commit');
      }
    }
    return http.Response.bytes(
      bytes,
      response.statusCode,
      headers: response.headers,
    );
  }

  static String _scopeLabel(Map<String, Object?>? scope) {
    if (scope?['contest_id'] != null) return 'contest';
    if (scope?['owner_account_id'] != null) return 'director';
    return 'other';
  }
}

/// The deployed server's handler over a fresh database: the same
/// [createServerHandler] wiring the production server and every api slice
/// test uses, acting as one director account whose row is stored first.
class SyncSliceServer {
  SyncSliceServer._(this.backend, this.database, this.director, this._drop);

  /// Opens a fresh server database on [backend] with the system data and the
  /// director account seeded. [director] names the seeded account: pass
  /// another slice's director to open a service that knows the same account,
  /// as a second machine's service would.
  static Future<SyncSliceServer> open(
    SyncSliceBackend backend, {
    core.Id? director,
  }) async {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    final directorId = director ?? core.Id.create();
    final SoarScoreDatabase database;
    Future<void> Function()? drop;
    switch (backend) {
      case SyncSliceBackend.sqlite:
        database = SoarScoreDatabase(
          NativeDatabase.memory(),
          profile: DatabaseProfile.server,
        );
      case SyncSliceBackend.postgres:
        final config = PostgresConfig.fromEnvironment()!;
        final name =
            'soar_sync_slice_${DateTime.now().microsecondsSinceEpoch}_'
            '${Random().nextInt(1 << 30)}';
        final admin = await pg.Connection.open(
          config.named('postgres').toEndpoint(),
          settings: config.toSettings(),
        );
        await admin.execute('CREATE DATABASE "$name"');
        database = SoarScoreDatabase(
          config.named(name).toPgDatabase(),
          profile: DatabaseProfile.server,
        );
        drop = () async {
          await admin.execute('DROP DATABASE "$name" WITH (FORCE)');
          await admin.close();
        };
    }
    await SystemDataSeeder(database).seed();
    final now = DateTime.utc(2026, 10, 17, 15);
    await Repository(database).accountRepository.save(
      core.Account(
        id: directorId,
        firstName: 'Dana',
        lastName: 'Director',
        kind: core.AccountKind.registered,
        createdAt: now,
        updatedAt: now,
      ),
    );
    return SyncSliceServer._(backend, database, directorId, drop);
  }

  final SyncSliceBackend backend;

  /// The server's database.
  final SoarScoreDatabase database;

  /// The account every request acts as.
  final core.Id director;

  /// The bridge every installation of this server connects through.
  late final SyncSliceBridge bridge = SyncSliceBridge(
    createServerHandler(
      database,
      authMiddleware: fixedPrincipal(Principal(accountId: director)),
    ),
  );

  late final Repository repository = Repository(database);

  late final EntityStores stores = EntityStores.forDatabase(database);

  final Future<void> Function()? _drop;

  /// Another installation, connecting through the same bridge. [schemaVersion]
  /// is the schema the engine reports in its exchanges; it defaults to the
  /// installation database's own, and a test lowers it to stand in for an
  /// installation from an older app build. [databaseFile] backs the
  /// installation with that SQLite file instead of memory, so
  /// [SyncSliceInstallation.restart] can reopen it.
  Future<SyncSliceInstallation> openInstallation({
    String? label,
    int? schemaVersion,
    File? databaseFile,
  }) => SyncSliceInstallation._connect(
    this,
    label: label,
    schemaVersion: schemaVersion,
    databaseFile: databaseFile,
  );

  /// The number of rows in [table].
  Future<int> count(String table) async =>
      (await database
              .customSelect('SELECT COUNT(*) AS n FROM $table')
              .getSingle())
          .read<int>('n');

  Future<void> close() async {
    await database.close();
    await _drop?.call();
  }
}

/// One client installation: a native-profile database, the real sync store
/// and change applier, and the real [SyncEngine] over the server's bridge.
class SyncSliceInstallation {
  SyncSliceInstallation._(
    this.server,
    this.database,
    this.installationId,
    String label,
    int schemaVersion,
    this._databaseFile,
  ) : _label = label {
    syncStore = DriftSyncStore(database);
    applier = DriftReplicatedChangeApplier(
      database,
      EntityStores.forDatabase(database),
    );
    engine = SyncEngine(
      store: syncStore,
      applier: applier,
      gateway: ApiClientSyncGateway(server.bridge.clientFor(server.director)),
      config: SyncEngineConfig(
        installationId: installationId,
        label: label,
        platform: core.Platform.windows,
        schemaVersion: schemaVersion,
      ),
    );
  }

  static Future<SyncSliceInstallation> _connect(
    SyncSliceServer server, {
    String? label,
    int? schemaVersion,
    core.Id? installationId,
    File? databaseFile,
  }) async {
    final database = SoarScoreDatabase(
      databaseFile == null
          ? NativeDatabase.memory()
          : NativeDatabase(databaseFile),
      profile: DatabaseProfile.native,
    );
    await SystemDataSeeder(database).seed();
    return SyncSliceInstallation._(
      server,
      database,
      installationId ?? core.Id.create(),
      label ?? 'Slice laptop',
      schemaVersion ?? database.schemaVersion,
      databaseFile,
    );
  }

  /// The server this installation syncs with.
  final SyncSliceServer server;

  /// The installation's own database.
  final SoarScoreDatabase database;

  /// The installation's id, sent with every exchange.
  final core.Id installationId;

  final String _label;
  final File? _databaseFile;

  /// The database file this installation was opened from, when it is
  /// file-backed.
  File? get databaseFile => _databaseFile;

  /// Restarts this installation the way an app relaunch does: this engine
  /// and database close, and a fresh one opens over the same persisted file
  /// and the same installation id. Use the returned installation from here
  /// on; this one is closed. Only a file-backed installation (opened with
  /// [SyncSliceServer.openInstallation]'s `databaseFile`) can restart — an
  /// in-memory database keeps nothing to reopen.
  Future<SyncSliceInstallation> restart() async {
    final file = _databaseFile;
    if (file == null) {
      throw UnsupportedError(
        'restart is available only for a file-backed installation',
      );
    }
    await engine.dispose();
    await database.close();
    return _connect(
      server,
      label: _label,
      installationId: installationId,
      databaseFile: file,
    );
  }

  late final DriftSyncStore syncStore;

  late final DriftReplicatedChangeApplier applier;

  /// The real engine.
  late final SyncEngine engine;

  late final Repository repository = Repository(database);

  late final EntityStores stores = EntityStores.forDatabase(database);

  /// Syncs [scope]: null when it completed, else why it failed.
  Future<SyncFailureKind?> sync(core.SyncScopeKey scope) =>
      engine.syncScope(scope);

  /// The mutations still waiting in the outbox of [scope].
  Future<int> pendingCount(core.SyncScopeKey scope) async =>
      (await syncStore.pendingMutations(scope)).length;

  /// The mutations the service rejected in [scope].
  Future<List<core.MutationRecord>> rejectedMutations(
    core.SyncScopeKey scope,
  ) => engine.rejectedMutations(scope);

  /// The number of rows in [table] of this installation's database.
  Future<int> count(String table) async =>
      (await database
              .customSelect('SELECT COUNT(*) AS n FROM $table')
              .getSingle())
          .read<int>('n');

  Future<void> close() => database.close();
}

/// Creates, configures and draws a duration contest of [pilots] pilots (four
/// by default) in [rounds] rounds of [groupsPerRound] groups (one by default),
/// owned by [actor]. The discipline is [disciplineProfileId] (F5J by default)
/// with [disciplineOptions] as the `discipline` part of the configuration.
/// [coreOptions] is the `core` part of the configuration.
///
/// Mirrors `packages/soar_score_data/test/support/drawn_contest.dart`, which
/// another package's tests cannot import.
Future<core.Id> drawContest(
  Repository repository,
  core.Id actor, {
  String mutationPrefix = 'setup',
  int rounds = 2,
  int pilots = 4,
  int groupsPerRound = 1,
  Map<String, Object?> coreOptions = const {},
  core.Id? disciplineProfileId,
  Map<String, Object?> disciplineOptions = const {'working_time': 600},
  String name = 'Spring Open',
  DateTime? start,
  DateTime? end,
  String? host,
  String? city,
}) async {
  var n = 0;
  core.MutationMetadata meta() => core.MutationMetadata(
    clientMutationId: '$mutationPrefix-${n++}',
    authority: core.Authority.director,
    clientTime: DateTime.utc(2026, 10, 8),
    actorId: actor,
  );
  final contestId = core.Id.create();
  await ContestsService(repository).createContest(
    NewContest(
      id: contestId,
      timezone: 'America/Denver',
      details: ContestDetails(
        name: name,
        host: host,
        city: city,
        startDateTime: start ?? DateTime.utc(2026, 10, 17, 14),
        endDateTime: end ?? DateTime.utc(2026, 10, 18, 22),
      ),
    ),
    ownerAccountId: actor,
    metadata: meta(),
  );
  await ContestConfigurationService(repository).save(
    contestId,
    ConfigurationInput(
      baseRevisionNumber: 0,
      disciplineProfileId:
          disciplineProfileId ?? core.SystemDisciplineProfiles.f5jId,
      config: core.ContestConfig(
        core: coreOptions,
        discipline: disciplineOptions,
      ),
    ),
    createdBy: actor,
    metadata: meta(),
  );
  for (var i = 0; i < pilots; i++) {
    final profile = await ParticipantsService(repository).create(
      actor,
      core.Id.create(),
      ParticipantDetails(
        firstName: 'Pilot$i',
        lastName: 'Test',
        club: 'Club$i',
        faiNumber: 'FAI-$i',
        email: 'pilot$i@example.com',
      ),
      metadata: meta(),
    );
    await ParticipationsService(repository).add(
      contestId,
      actor,
      id: core.Id.create(),
      participantProfileId: profile.id,
      metadata: meta(),
    );
  }
  await MatrixService(repository).drawFirst(
    contestId,
    id: core.Id.create(),
    rounds: rounds,
    groupsPerRound: groupsPerRound,
    randomSeed: 7,
    actorId: actor,
    metadata: meta(),
  );
  return contestId;
}

/// The round-1 assignments of [contestId], in the order the matrix lists
/// them: the slots a first score goes to.
Future<List<core.Id>> firstRoundSlots(
  Repository repository,
  core.Id contestId,
) async {
  final matrix = await MatrixService(repository).current(contestId);
  final first = matrix.rounds.firstWhere((round) => round.ordinal == 1);
  return [
    for (final assignment in matrix.assignments)
      if (assignment.scheduledRoundId == first.id) assignment.id,
  ];
}

/// A lane slot no live assignment of [contestId] holds: the first free
/// (round, group, lane) across the current rounds. A round's lanes run 1 to
/// the largest group the draw made, so a round whose groups are uneven leaves
/// the smaller groups' top lanes free. Throws [StateError] when every lane is
/// filled, so a scenario that needs a free lane to move into fails loudly
/// instead of quietly drawing a contested slot.
Future<({core.Id roundId, int group, int lane})> findFreeLaneSlot(
  Repository repository,
  core.Id contestId,
) async {
  final matrix = await MatrixService(repository).current(contestId);
  for (final round in matrix.rounds) {
    final inRound = [
      for (final assignment in matrix.assignments)
        if (assignment.scheduledRoundId == round.id) assignment,
    ];
    final groupSizes = <int, int>{};
    for (final assignment in inRound) {
      groupSizes.update(assignment.group, (n) => n + 1, ifAbsent: () => 1);
    }
    final capacity = groupSizes.values.fold<int>(1, max);
    for (var group = 1; group <= round.groupCount; group++) {
      for (var lane = 1; lane <= capacity; lane++) {
        final taken = inRound.any(
          (assignment) => assignment.group == group && assignment.lane == lane,
        );
        if (!taken) {
          return (roundId: round.id, group: group, lane: lane);
        }
      }
    }
  }
  throw StateError('contest $contestId has no free lane slot to move into');
}

/// Enters the official score of one slot as the director, with the F5J
/// components the drawn contest's discipline accepts, the way the contest app
/// does before a sync carries it.
Future<core.ScoreEntryResult> enterOfficial(
  SyncSliceInstallation installation,
  core.Id contestId,
  core.Id assignmentId, {
  required String clientMutationId,
  int baseScoreRevision = 0,
  String? reason,
}) => ScoresService(installation.repository).enterOfficialScore(
  contestId,
  assignmentId,
  clientMutationId: clientMutationId,
  baseScoreRevision: baseScoreRevision,
  reason: reason,
  components: const {
    'time_flown': 540,
    'launch_height': 200,
    'landing': 'points_50',
  },
  actorId: installation.server.director,
  metadata: core.MutationMetadata(
    clientMutationId: clientMutationId,
    authority: core.Authority.director,
    clientTime: DateTime.utc(2026, 10, 14),
    actorId: installation.server.director,
  ),
);
