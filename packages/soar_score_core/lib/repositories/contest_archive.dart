import '../models/id.dart';

/// The rows of a contest archive, by table name.
///
/// The same shape the `.rcsoar` file exchange uses, so a contest read from
/// the service and one read from a file carry the same rows.
typedef ContestArchiveTables = Map<String, List<Map<String, Object?>>>;

/// What [SyncAcceptorStore.buildContestArchive] read.
class ContestArchiveBuild {
  const ContestArchiveBuild({
    required this.contestId,
    required this.serverSequence,
    required this.tables,
  });

  final Id contestId;

  /// The contest scope's highest log sequence when the archive was read.
  final int serverSequence;

  /// The rows by table, each table's rows in id order, in a fixed table
  /// order so a paged read of the same archive always walks the rows the
  /// same way.
  final ContestArchiveTables tables;
}

/// What [SyncAcceptorStore.importContestArchive] writes.
class ContestArchiveImport {
  const ContestArchiveImport({
    required this.contestId,
    required this.ownerAccountId,
    required this.tables,
    required this.restoredAt,
  });

  final Id contestId;

  /// The account the archive belongs to; every owned row must name it.
  final Id ownerAccountId;

  /// The rows by table, as they arrive from the wire: each table's rows as
  /// objects. The store checks and normalizes them before it writes.
  final Map<String, Object?> tables;

  /// The instant the import happened, for its audit event.
  final DateTime restoredAt;
}

/// What [SyncAcceptorStore.importContestArchive] stored.
class ContestImportReceipt {
  const ContestImportReceipt({
    required this.contestId,
    required this.serverSequence,
    required this.rowCount,
  });

  final Id contestId;

  /// The contest scope's highest log sequence after the import.
  final int serverSequence;

  /// How many rows the import stored. Director rows that were already
  /// stored with the same content are reused, not counted.
  final int rowCount;
}
