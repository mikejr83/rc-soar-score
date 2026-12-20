import 'package:soar_score_api/soar_score_api.dart'
    show ApiHttpError, ContestArchiveDto, SyncRefusedError;
import 'package:soar_score_core/services/services.dart';
import 'package:soar_score_core/soar_score_core.dart' as core;
import 'package:soar_score_data/soar_score_data.dart'
    show contestExchangeTables, directorExchangeTables;
import 'package:test/test.dart';

import 'sync_slice_support.dart';

/// Scenario 13 (ticket 037, issue #91): "Export of a contest including
/// pending mutations, imported on a second machine without overwriting an
/// existing contest."
///
/// The server stores only decided mutation records, so the export's
/// "pending mutations" category is empty server-side by construction
/// (decision D-89e): the export carries the contest's decided mutation log,
/// and the mutations an installation has not sent yet stay in its outbox. The
/// test therefore exercises the export's mutation log, not a pending one.
///
/// A second machine imports the archive over its own service and keeps every
/// identifier. Importing over a contest that is already stored is refused with
/// `contest_exists` and changes nothing, and an account that does not own the
/// contest is refused with `not_director`.
///
/// The export is paged, and every page carries every exchange table as a
/// key — empty lists where the page holds no rows of a table — so the merged
/// download carries the full table set the import requires and the round trip
/// runs the way a real client runs it.
void main() {
  forEachSyncSliceBackend((backend) {
    group('scenario 13 — export and import', () {
      late SyncSliceServer source;
      late core.Id contestId;
      late ContestArchiveDto exported;
      late int exportedMutationCount;

      setUp(() async {
        source = await SyncSliceServer.open(backend);
        contestId = await drawContest(source.repository, source.director);
        // One official score so the export carries a score row, not just the
        // draw's structure.
        final slots = await firstRoundSlots(source.repository, contestId);
        await ScoresService(source.repository).enterOfficialScore(
          contestId,
          slots.first,
          clientMutationId: 'score-1',
          baseScoreRevision: 0,
          components: const {
            'time_flown': 540,
            'launch_height': 200,
            'landing': 'points_50',
          },
          actorId: source.director,
          metadata: core.MutationMetadata(
            clientMutationId: 'score-1',
            authority: core.Authority.director,
            clientTime: DateTime.utc(2026, 10, 14),
            actorId: source.director,
          ),
        );
        exported = await _exportAllPages(source, contestId);
        exportedMutationCount =
            (exported.data['mutation_records'] as List?)?.length ?? 0;
      });

      tearDown(() async {
        await source.close();
      });

      test('import on a second machine keeps every identifier', () async {
        final second = await SyncSliceServer.open(
          backend,
          director: source.director,
        );
        addTearDown(second.close);

        await second.bridge.clientFor(second.director).importContest(exported);

        expect(await second.count('contests'), 1);
        expect(
          await _ids(second, 'rounds', contestId),
          await _ids(source, 'rounds', contestId),
        );
        expect(
          await _ids(second, 'matrix_assignments', contestId),
          await _ids(source, 'matrix_assignments', contestId),
        );
        expect(
          await _ids(second, 'contest_participations', contestId),
          await _ids(source, 'contest_participations', contestId),
        );
        expect(
          await _ids(second, 'participant_profiles'),
          await _ids(source, 'participant_profiles'),
        );
        expect(
          await _ids(second, 'official_scores', contestId),
          await _ids(source, 'official_scores', contestId),
        );
        // The decided mutation log arrives whole: the import stores as many
        // mutation records as the export carried.
        expect(exportedMutationCount, greaterThan(0));
        expect(await second.count('mutation_records'), exportedMutationCount);
      });

      test(
        'importing over an existing contest is refused and changes nothing',
        () async {
          final second = await SyncSliceServer.open(
            backend,
            director: source.director,
          );
          addTearDown(second.close);
          final client = second.bridge.clientFor(second.director);
          await client.importContest(exported);
          final contestsAfterFirst = await second.count('contests');
          final mutationsAfterFirst = await second.count('mutation_records');

          await expectLater(
            client.importContest(exported),
            throwsA(
              isA<SyncRefusedError>()
                  .having(
                    (e) => e.reason,
                    'reason',
                    core.SyncReasonCode.contestExists,
                  )
                  .having((e) => e.statusCode, 'statusCode', 409),
            ),
          );
          expect(await second.count('contests'), contestsAfterFirst);
          expect(await second.count('mutation_records'), mutationsAfterFirst);
        },
      );

      test("importing another account's contest is refused", () async {
        final foreign = await SyncSliceServer.open(backend);
        addTearDown(foreign.close);

        await expectLater(
          foreign.bridge.clientFor(foreign.director).importContest(exported),
          throwsA(
            isA<ApiHttpError>()
                .having((e) => e.statusCode, 'statusCode', 403)
                .having((e) => e.error?.code, 'code', 'not_director'),
          ),
        );
        expect(await foreign.count('contests'), 0);
      });

      test('importing a single page leaves no contest behind and a complete retry succeeds', () async {
        final second = await SyncSliceServer.open(
          backend,
          director: source.director,
        );
        addTearDown(second.close);
        final client = second.bridge.clientFor(second.director);

        final sourceClient = source.bridge.clientFor(source.director);
        final page = await sourceClient.exportContest(
          contestId,
          protocolVersion: core.SyncProtocol.protocolVersion,
          schemaVersion: source.database.schemaVersion,
        );
        // The drawn contest fits one page, so the token falls back to a
        // stand-in for the continuation a multi-page first page would
        // carry; the handler must refuse any non-null token.
        final partial = ContestArchiveDto(
          protocolVersion: core.SyncProtocol.protocolVersion,
          schemaVersion: source.database.schemaVersion,
          contestId: contestId,
          serverSequence: page.serverSequence,
          data: page.data,
          nextPageToken: page.nextPageToken ?? 'more-pages-follow',
        );

        await expectLater(
          client.importContest(partial),
          throwsA(
            isA<ApiHttpError>()
                .having((e) => e.statusCode, 'statusCode', 400)
                .having((e) => e.error?.code, 'code', 'invalid_request'),
          ),
        );
        // The archive carries the decided mutation log, so any persisted
        // partial import would show rows here.
        expect(await second.count('contests'), 0);
        expect(await second.count('mutation_records'), 0);

        await client.importContest(exported);
        expect(await second.count('contests'), 1);
      });
    });
  });
}

/// Exports [contestId] from [source], following every page and merging the
/// rows, and returns the archive. Every exchange table is a key on every
/// page, so the merged archive carries the full table set the import's
/// "every table present" rule requires.
Future<ContestArchiveDto> _exportAllPages(
  SyncSliceServer source,
  core.Id contestId,
) async {
  final client = source.bridge.clientFor(source.director);
  final merged = <String, Object?>{};
  String? token;
  var serverSequence = 0;
  do {
    final page = await client.exportContest(
      contestId,
      protocolVersion: core.SyncProtocol.protocolVersion,
      schemaVersion: source.database.schemaVersion,
      pageToken: token,
    );
    serverSequence = page.serverSequence;
    page.data.forEach((table, rows) {
      final existing = (merged[table] as List?) ?? <Map<String, Object?>>[];
      existing.addAll((rows as List).cast<Map<String, Object?>>());
      merged[table] = existing;
    });
    token = page.nextPageToken;
  } while (token != null);

  final expected = <String>{
    for (final t in contestExchangeTables) t.table,
    for (final t in directorExchangeTables) t.table,
  };
  expect(
    merged.keys,
    containsAll(expected),
    reason: 'the merged export carries every exchange table',
  );
  return ContestArchiveDto(
    protocolVersion: core.SyncProtocol.protocolVersion,
    schemaVersion: source.database.schemaVersion,
    contestId: contestId,
    serverSequence: serverSequence,
    data: merged,
  );
}

/// The `id` values of [table] on [server], ordered, optionally scoped to
/// [contest]. The ids are generated UUIDs, so they are safe to place in the
/// query.
Future<List<String>> _ids(
  SyncSliceServer server,
  String table, [
  core.Id? contest,
]) async {
  final where = contest == null ? '' : " WHERE contest_id = '${contest.value}'";
  final rows = await server.database
      .customSelect('SELECT id FROM $table$where ORDER BY id')
      .get();
  return [for (final row in rows) row.read<String>('id')];
}
