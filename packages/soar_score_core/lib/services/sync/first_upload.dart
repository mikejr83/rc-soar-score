import '../../enums/authority.dart';
import '../../enums/mutation_outcome.dart';
import '../../enums/sync_reason_code.dart';
import '../../errors/sync_refusal.dart';
import '../../models/id.dart';
import '../../models/sync/mutation_record.dart';
import '../../repositories/contest_archive.dart';
import '../../repositories/recorded_score.dart';
import '../../repositories/sync_acceptor_store.dart';
import '../../repositories/sync_scope_key.dart';
import 'exchange_context.dart';
import 'mutation_payloads.dart';
import 'mutation_processor.dart';
import 'mutation_result.dart';
import 'sync_entity_catalog.dart';
import 'sync_log.dart';
import 'sync_mutation.dart';
import 'sync_scope_guard.dart';

/// One `POST /sync/first-upload`, translated from the wire.
class FirstUploadInput {
  const FirstUploadInput({
    required this.protocolVersion,
    required this.schemaVersion,
    required this.installationId,
    required this.contestId,
    required this.mutations,
  });

  final int protocolVersion;
  final int schemaVersion;
  final Id installationId;
  final Id contestId;

  /// Everything the installation did to the contest, in dependency order.
  final List<SyncMutation> mutations;
}

/// What a first upload stored, or had stored when this one is a retry.
class FirstUploadOutput {
  const FirstUploadOutput({
    required this.results,
    required this.acknowledgedSequence,
  });

  /// The accepted mutations with their sequences. A retry leaves out what the
  /// installation added since the upload that was stored: those are still
  /// unsent changes.
  final List<MutationResult> results;

  /// Every change of the contest up to this sequence came from this upload,
  /// so the installation holds them all and pulls from here.
  final int acknowledgedSequence;
}

/// Stores a contest the service has never seen, with its whole history, in
/// one transaction: all of it or nothing.
///
/// The mutations are decided by the same [MutationProcessor] as an exchange's,
/// one after another, so no rule exists twice. It works on a buffered
/// transaction: reads and writes stay in memory, and the final rows, the log,
/// the audit events and the `Initial` activation are written together at the
/// end. The first mutation that is not accepted refuses the upload.
class FirstUpload {
  FirstUpload(this._store, this._log);

  final SyncAcceptorStore _store;
  final SyncLog _log;

  /// The log records read at a time to recognize a retry.
  static const _logBatch = 2000;

  /// Keys whose target may be missing: the reference is information, not a
  /// foreign key, so an exchange accepts it too.
  static const _looseReferences = {'current_attempt_id'};

  /// Decides [mutations] for the contest of [ctx]. Call it inside the
  /// transaction [tx], with the contest's score gate and its log locked.
  ///
  /// Throws a [SyncRefusal]: `first_upload_not_applicable` when the contest
  /// (or a decision about it) is stored and not by this upload, or the
  /// history holds what only an exchange decides; `first_upload_refused` when
  /// a mutation is not acceptable.
  Future<FirstUploadOutput> run(
    SyncAcceptorTransaction tx,
    ExchangeContext ctx,
    List<SyncMutation> mutations,
  ) async {
    final scope = ctx.scope as ContestScopeKey;
    final creation = mutations.indexWhere(
      (m) =>
          m.entityType == 'Contest' &&
          m.entityId == scope.contestId &&
          m.baseRevision == null,
    );
    if (creation < 0) {
      throw _notApplicable('it does not carry the creation of the contest');
    }
    if (mutations.any(_needsExchange)) {
      throw _notApplicable('it carries a change only an exchange decides');
    }
    if (await tx.findEntity('Contest', scope.contestId) != null) {
      return _replay(tx, ctx, scope, mutations, mutations[creation]);
    }
    if ((await tx.decidedMutationsFor(
      scope,
      'Contest',
      scope.contestId,
    )).isNotEmpty) {
      throw _notApplicable('the service decided about the contest before');
    }

    // The creation first, wherever it sits: it opens the activation that
    // everything else needs, as in an exchange.
    final ordered = [
      mutations[creation],
      for (var i = 0; i < mutations.length; i++)
        if (i != creation) mutations[i],
    ];
    return _store.bufferedTransaction(_rowsNamedBy(ordered), (buffer) async {
      final processor = MutationProcessor(_BufferStore(buffer), log: _log);
      final results = <MutationResult>[];
      for (final m in ordered) {
        if (m.authority != Authority.director) {
          throw _refused(
            m,
            SyncReasonCode.unauthorized.code,
            'only the director uploads a contest',
          );
        }
        final result = await processor.process(ctx, m);
        if (result.outcome != MutationOutcome.accepted) {
          final record = await buffer.findMutation(scope, m.clientMutationId);
          throw _refused(
            m,
            result.reasonCode ?? result.outcome.name,
            record?.errorMessage ?? 'it was not accepted',
          );
        }
        results.add(result);
      }
      await _requireReferences(buffer, ordered);
      return FirstUploadOutput(
        results: results,
        acknowledgedSequence: _prefix({for (final r in results) r.sequence!}),
      );
    });
  }

  /// Answers a repeat of an upload that is stored with its first sequences.
  Future<FirstUploadOutput> _replay(
    SyncAcceptorTransaction tx,
    ExchangeContext ctx,
    ContestScopeKey scope,
    List<SyncMutation> mutations,
    SyncMutation creation,
  ) async {
    // An upload still open belongs to a first upload by exchanges.
    final activations = await tx.listActivations(scope.contestId);
    if (!activations.any(
      (a) =>
          a.isOpen && !a.uploadOpen && a.installationId == ctx.installationId,
    )) {
      throw _notApplicable('the contest is already stored');
    }
    final wanted = {for (final m in mutations) m.clientMutationId};
    final stored = <String, MutationRecord>{};
    var after = 0;
    while (stored.length < wanted.length) {
      final batch = await tx.acceptedAfter(scope, after, limit: _logBatch);
      for (final record in batch) {
        if (wanted.contains(record.clientMutationId)) {
          stored[record.clientMutationId] = record;
        }
      }
      if (batch.length < _logBatch) break;
      after = batch.last.sequence!;
    }
    if (!stored.containsKey(creation.clientMutationId)) {
      throw _notApplicable('the contest was stored by another upload');
    }
    return FirstUploadOutput(
      results: [
        for (final m in mutations)
          if (stored[m.clientMutationId] case final record?)
            MutationResult(
              clientMutationId: m.clientMutationId,
              outcome: MutationOutcome.accepted,
              sequence: record.sequence,
              replayed: true,
            ),
      ],
      acknowledgedSequence: _prefix({
        for (final record in stored.values) record.sequence!,
      }),
    );
  }

  /// The end of the unbroken run of [sequences] that starts at 1.
  static int _prefix(Set<int> sequences) {
    var end = 0;
    while (sequences.contains(end + 1)) {
      end++;
    }
    return end;
  }

  static bool _needsExchange(SyncMutation m) =>
      m.entityType == promotionReceiptEntityType ||
      m.entityType == discardReceiptEntityType ||
      (m.entityType == 'Contest' && _isDelete(m));

  static bool _isDelete(SyncMutation m) {
    try {
      return MutationPayload.parse(m.payload).isDelete;
    } on FormatException {
      return false; // The processor refuses it with the reason.
    }
  }

  /// The rows [mutations] write or refer to, by entity type, so the buffer
  /// reads them together instead of one by one.
  static Map<String, Set<Id>> _rowsNamedBy(List<SyncMutation> mutations) {
    final rows = <String, Set<Id>>{};
    for (final m in mutations) {
      if (SyncEntityCatalog.of(m.entityType) == null) continue;
      (rows[m.entityType] ??= {}).add(m.entityId);
      final entity = _entityOf(m);
      if (entity == null) continue;
      for (final (_, type, id) in SyncScopeGuard.references(
        m.entityType,
        entity,
      )) {
        (rows[type] ??= {}).add(id);
      }
    }
    return rows;
  }

  static Map<String, Object?>? _entityOf(SyncMutation m) {
    try {
      final payload = MutationPayload.parse(m.payload);
      return payload.isDelete ? null : payload.entity;
    } on FormatException {
      return null;
    }
  }

  /// Refuses a final row that refers to one the service does not have, by
  /// name: the database would only say that some row of many does.
  Future<void> _requireReferences(
    SyncAcceptorTransaction buffer,
    List<SyncMutation> mutations,
  ) async {
    final checked = <(String, Id)>{};
    for (final m in mutations) {
      if (!checked.add((m.entityType, m.entityId))) continue;
      final row = await buffer.findEntity(m.entityType, m.entityId);
      if (row == null) continue; // Deleted again within the upload.
      for (final (key, type, id) in SyncScopeGuard.references(
        m.entityType,
        row,
      )) {
        if (_looseReferences.contains(key)) continue;
        if (await buffer.findEntity(type, id) == null) {
          throw _refused(
            m,
            SyncReasonCode.invalidPayload.code,
            'its $key names a $type the service does not have',
          );
        }
      }
    }
  }

  static SyncRefusal _refused(SyncMutation m, String reason, String message) =>
      SyncRefusal(
        SyncReasonCode.firstUploadRefused.code,
        422,
        'Nothing of the contest was stored. ${m.entityType} '
        '${m.entityId.value} was refused ($reason): $message',
      );

  static SyncRefusal _notApplicable(String why) => SyncRefusal(
    SyncReasonCode.firstUploadNotApplicable.code,
    409,
    'This is not the first upload of a new contest: $why. Send the changes '
    'in an exchange.',
  );
}

/// Hands the processor the one buffered transaction for each of its steps.
/// Nothing is rolled back in between: a step that fails ends the upload.
class _BufferStore implements SyncAcceptorStore {
  _BufferStore(this._buffer);

  final SyncAcceptorTransaction _buffer;

  @override
  Future<T> transaction<T>(
    Future<T> Function(SyncAcceptorTransaction tx) body,
  ) => body(_buffer);

  @override
  Future<T> bufferedTransaction<T>(
    Map<String, Set<Id>> rows,
    Future<T> Function(SyncAcceptorTransaction tx) body,
  ) => body(_buffer);

  @override
  Future<ContestArchiveBuild> buildContestArchive(
    Id contestId, {
    required bool full,
  }) => throw UnsupportedError('not part of an upload');

  @override
  Future<ContestImportReceipt> importContestArchive(
    ContestArchiveImport archive,
  ) => throw UnsupportedError('not part of an upload');
}
