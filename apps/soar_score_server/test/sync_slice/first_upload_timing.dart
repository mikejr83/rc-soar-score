import 'package:http/http.dart' as http;
import 'package:soar_score_api/soar_score_api.dart' show ApiClient;
import 'package:soar_score_core/soar_score_core.dart' as core;
import 'package:soar_score_sync/soar_score_sync.dart';
import 'package:test/test.dart';

import 'restored_competition.dart';
import 'sync_slice_support.dart';

/// Times the first upload of a real-sized GliderScore import (competition 29:
/// 244 scored flights) on each backend.
///
/// Not a `_test.dart` file, so the normal suites skip it. Run it by name:
/// `dart test test/sync_slice/first_upload_timing.dart`.
void main() {
  forEachSyncSliceBackend((backend) {
    for (final completed in [false, true]) {
      // By exchanges, as an older service takes it, and in one request.
      for (final (bulk, runs) in [(false, 1), (true, 3)]) {
        for (var run = 1; run <= runs; run++) {
          test(
            'first upload, completed=$completed, bulk=$bulk, run $run',
            () => _measure(backend, completed: completed, bulk: bulk, run: run),
            timeout: const Timeout(Duration(minutes: 10)),
          );
        }
      }
    }
  });
}

Future<void> _measure(
  SyncSliceBackend backend, {
  required bool completed,
  required bool bulk,
  required int run,
}) async {
  final server = await SyncSliceServer.open(backend);
  server.bridge.withoutFirstUpload = !bulk;
  final laptop = await server.openInstallation(label: 'Timing laptop');
  final client = _TimedClient(server.bridge.httpClient);
  final engine = SyncEngine(
    store: laptop.syncStore,
    applier: laptop.applier,
    gateway: ApiClientSyncGateway(
      ApiClient(
        baseUrl: Uri.parse('http://sync.invalid'),
        tokenProvider: () async => server.director.value,
        httpClient: client,
      ),
    ),
    config: SyncEngineConfig(
      installationId: laptop.installationId,
      label: 'Timing laptop',
      platform: core.Platform.windows,
      schemaVersion: laptop.database.schemaVersion,
    ),
  );
  try {
    final (:contestId, :flights, identity: _) = await restoreCompetition(
      laptop,
      competition: 29,
      completed: completed,
    );
    final scope = core.ContestScopeKey(contestId);
    final pending = await laptop.pendingCount(scope);
    final director = Stopwatch()..start();
    expect(
      await engine.syncScope(core.DirectorScopeKey(server.director)),
      isNull,
    );
    director.stop();
    client.reset();

    final total = Stopwatch()..start();
    expect(await engine.syncScope(scope), isNull);
    total.stop();

    final refused = <String, int>{};
    for (final m in await engine.rejectedMutations(scope)) {
      final key = '${m.entityType}:${m.reasonCode}';
      refused[key] = (refused[key] ?? 0) + 1;
    }
    // ignore: avoid_print
    print(
      'TIMING backend=${backend.name} completed=$completed bulk=$bulk run=$run '
      'flights=$flights records=$pending requests=${client.requests} '
      'sentKiB=${client.sent ~/ 1024} receivedKiB=${client.received ~/ 1024} '
      'directorMs=${director.elapsedMilliseconds} '
      'serverMs=${client.watch.elapsedMilliseconds} '
      'totalMs=${total.elapsedMilliseconds} '
      'stillPending=${await laptop.pendingCount(scope)} refused=$refused '
      'serverScores=${await server.count('official_scores')}',
    );
  } finally {
    await engine.dispose();
    await laptop.close();
    await server.close();
  }
}

/// Counts requests and bytes, and times the service's answers.
class _TimedClient extends http.BaseClient {
  _TimedClient(this._inner);

  final http.Client _inner;
  final watch = Stopwatch();
  int requests = 0;
  int sent = 0;
  int received = 0;

  void reset() {
    watch.reset();
    requests = sent = received = 0;
  }

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    requests++;
    sent += request.contentLength ?? 0;
    watch.start();
    try {
      final response = await _inner.send(request);
      final bytes = await response.stream.toBytes();
      received += bytes.length;
      return http.StreamedResponse(
        Stream.value(bytes),
        response.statusCode,
        headers: response.headers,
        request: request,
        contentLength: bytes.length,
      );
    } finally {
      watch.stop();
    }
  }
}
