import 'dart:convert';

import 'package:logging/logging.dart';

import '../../enums/sync_reason_code.dart';
import '../../errors/forbidden_error.dart';
import '../../errors/sync_constraint_error.dart';
import '../../errors/sync_refusal.dart';
import '../../models/id.dart';
import '../../repositories/already_stored_error.dart';
import '../../repositories/contest_archive.dart';
import '../../repositories/repository.dart';
import '../../repositories/sync_acceptor_store.dart';
import '../../sync/sync_protocol.dart';
import '../recalculation/recalculation_service.dart';
import 'sync_versions.dart';

final _logger = Logger('ContestArchive');

/// One page of a contest archive: part of the rows, in the archive's fixed
/// table order, and the token that continues past them.
class ContestArchivePage {
  const ContestArchivePage({
    required this.serverSequence,
    required this.data,
    this.nextPageToken,
  });

  /// The contest scope's highest log sequence in the archive's snapshot.
  final int serverSequence;

  /// The rows of this page, by table. Every archive table is a key: a table
  /// the page holds no rows of is an empty list, so the pages of a download
  /// merge into the full table set the import requires.
  final ContestArchiveTables data;

  /// The token that continues past this page, or null at the end.
  final String? nextPageToken;
}

/// The server side of `GET /contests/{id}/download`, `GET
/// /contests/{id}/export` and `POST /contests/import`, specified in
/// `plan/architecture-requirements/sync-protocol.md` under *Full Download,
/// Export and Import*.
///
/// A download carries the contest's current state and its scope cursor; an
/// export adds the history (raw score revisions, audit, conflicts,
/// tombstones, the mutation log and publication references). An import
/// stores an archive keeping every identifier, and never overwrites: a
/// contest that is already stored is refused.
class ContestArchiveService {
  ContestArchiveService(
    this._repository, {
    required this.versions,
    DateTime Function()? clock,
    this.pageSize = SyncProtocol.defaultPageSize,
    this.recalculation,
  }) : _clock = clock ?? (() => DateTime.now().toUtc());

  /// The protocol and schema ranges accepted, checked before anything else.
  final SyncVersions versions;

  /// The most rows one page carries.
  final int pageSize;

  /// Rebuilds the contest's results after an import, so the standings are
  /// there when the director opens them. Null (the default) recalculates
  /// nothing.
  final RecalculationService? recalculation;

  final Repository _repository;
  final DateTime Function() _clock;

  // Built on first use, so building the service does not touch the store.
  late final SyncAcceptorStore _store = _repository.syncAcceptorStore;

  /// One page of [contestId]'s archive, current state only when [full] is
  /// false.
  ///
  /// [pageToken] continues a paged read; a token of another contest,
  /// account or kind is refused. Every write to the contest joins its log
  /// with a new sequence, so a continuation whose snapshot sequence differs
  /// from the token's is refused and the download restarts.
  ///
  /// Throws a [SyncRefusal] for a version outside the range and for an
  /// expired page token, and an [EntityNotFoundError] for a contest that is
  /// not stored.
  Future<ContestArchivePage> archive({
    required Id accountId,
    required Id contestId,
    required bool full,
    required int protocolVersion,
    required int schemaVersion,
    String? pageToken,
  }) async {
    versions.require(
      protocolVersion: protocolVersion,
      schemaVersion: schemaVersion,
    );
    final (offset, snapshotSequence) = pageToken == null
        ? (0, 0)
        : _readToken(pageToken, contestId, accountId, full);
    final build = await _store.buildContestArchive(contestId, full: full);

    // Every write to the contest joins its log with a new sequence, so a
    // differing sequence means the archive changed between the pages and the
    // client must restart the download rather than advance past a change it
    // has not seen.
    if (pageToken != null && build.serverSequence != snapshotSequence) {
      throw SyncRefusal(
        'page_token_expired',
        410,
        'The page token is no longer valid. Restart the download.',
      );
    }

    final flat = <(String, Map<String, Object?>)>[];
    for (final entry in build.tables.entries) {
      for (final row in entry.value) {
        flat.add((entry.key, row));
      }
    }
    if (offset > flat.length) {
      throw SyncRefusal(
        'page_token_expired',
        410,
        'The page token is no longer valid. Restart the download.',
      );
    }
    final end = (offset + pageSize).clamp(0, flat.length);
    final data = <String, List<Map<String, Object?>>>{
      for (final table in build.tables.keys) table: <Map<String, Object?>>[],
    };
    for (final (table, row) in flat.sublist(offset, end)) {
      data[table]!.add(row);
    }
    return ContestArchivePage(
      serverSequence: build.serverSequence,
      data: data,
      nextPageToken: end < flat.length
          ? _token(contestId, accountId, full, end, build.serverSequence)
          : null,
    );
  }

  /// Stores the archive [tables] as the contest [contestId], owned by
  /// [accountId].
  ///
  /// The version check comes first, then the archive's own contest and
  /// owner, then whether the contest is already stored. Everything is one
  /// transaction in the store: nothing is written unless every row is.
  ///
  /// Throws a [SyncRefusal] for a version outside the range and for a
  /// contest that is already stored (`contest_exists`), a [ForbiddenError]
  /// when the archive belongs to another account, and an [ArgumentError]
  /// when the rows are malformed.
  Future<ContestImportReceipt> importContest({
    required Id accountId,
    required Id contestId,
    required Map<String, Object?> tables,
    required int protocolVersion,
    required int schemaVersion,
  }) async {
    versions.require(
      protocolVersion: protocolVersion,
      schemaVersion: schemaVersion,
    );
    final contests = tables['contests'];
    if (contests is! List || contests.length != 1) {
      throw ArgumentError.value(
        tables.length,
        'archive',
        'The archive must hold exactly the contest it names.',
      );
    }
    final contest = contests.single;
    if (contest is! Map || contest['id'] != contestId.value) {
      throw ArgumentError.value(
        tables.length,
        'archive',
        'The archive must hold exactly the contest it names.',
      );
    }
    if (contest['owner_account_id'] != accountId.value) {
      throw ForbiddenError(
        'not_director',
        'Only the account the contest belongs to imports its archive.',
      );
    }
    if (await _repository.contestRepository.findById(contestId) != null) {
      throw SyncRefusal(
        SyncReasonCode.contestExists.code,
        409,
        'A contest with the identifier ${contestId.value} is already '
        'stored; the import changes nothing.',
      );
    }
    final ContestImportReceipt receipt;
    try {
      receipt = await _store.importContestArchive(
        ContestArchiveImport(
          contestId: contestId,
          ownerAccountId: accountId,
          tables: tables,
          restoredAt: _clock(),
        ),
      );
    } on SyncConstraintError catch (error) {
      // What the store's own checks let through and the database caught at
      // commit: a deferred pointer that names nothing is a malformed
      // archive, and a key taken in the meantime is a stored row.
      throw error.kind == SyncConstraintKind.foreignKey
          ? ArgumentError('The archive refers to rows it does not hold: $error')
          : AlreadyStoredError(entityType: 'Contest', entityId: contestId);
    }
    await _recalculateAfterImport(contestId);
    return receipt;
  }

  /// Recalculates the imported contest's results, leaving pending scores
  /// pending as they came. The import is committed, so a failure is logged
  /// only and never fails it.
  Future<void> _recalculateAfterImport(Id contestId) async {
    final recalculation = this.recalculation;
    if (recalculation == null) return;
    try {
      final warning = await recalculation.recalculateWithoutOfficialization(
        contestId,
        cause: 'a contest import',
      );
      if (warning != null) {
        _logger.warning(
          'Recalculating the results of contest $contestId after an import '
          'reported: $warning',
        );
      }
    } on Object catch (error, stackTrace) {
      _logger.warning(
        'Recalculating the results of contest $contestId after an import '
        'failed; the contest is stored, the results are stale',
        error,
        stackTrace,
      );
    }
  }

  /// An opaque token for the next page: the contest, the account, the kind
  /// of archive, where to continue and the sequence the snapshot was taken
  /// at.
  String _token(
    Id contestId,
    Id accountId,
    bool full,
    int offset,
    int serverSequence,
  ) => base64Url.encode(
    utf8.encode(
      jsonEncode({
        'contest': contestId.value,
        'account': accountId.value,
        'full': full,
        'offset': offset,
        'seq': serverSequence,
      }),
    ),
  );

  (int, int) _readToken(String token, Id contestId, Id accountId, bool full) {
    try {
      final data = jsonDecode(
        utf8.decode(base64Url.decode(token)),
      ) as Map<String, Object?>;
      if (data['contest'] == contestId.value &&
          data['account'] == accountId.value &&
          data['full'] == full &&
          data['offset'] is int &&
          data['seq'] is int) {
        return (data['offset']! as int, data['seq']! as int);
      }
    } on Object {
      // Falls through to the refusal below.
    }
    throw SyncRefusal(
      'page_token_expired',
      410,
      'The page token is no longer valid. Restart the download.',
    );
  }
}
