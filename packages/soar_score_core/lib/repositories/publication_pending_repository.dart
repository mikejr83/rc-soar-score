import '../models/id.dart';

/// One round of a published contest whose official scores changed since the
/// public projection last showed them.
class PendingPublication {
  const PendingPublication({
    required this.contestId,
    required this.roundId,
    required this.version,
    required this.markedAt,
  });

  final Id contestId;

  /// The round the changed score is flown in.
  final Id roundId;

  /// The generation of the mark: it grows with every mark of the round and
  /// is never reused after the row is deleted, so it identifies one pending
  /// state (a publish clears only the generation it read, and keys its
  /// publication by it).
  final int version;

  final DateTime markedAt;

  @override
  String toString() => 'PendingPublication($roundId v$version)';
}

/// The durable "public results are behind" marker of a published contest
/// (#1187): one entry per round whose official scores changed and whose
/// publish has not happened yet.
///
/// Operational state of the service, not an entity: it is never synced or
/// exported. The data layer marks a round inside the transaction that makes
/// a score official, so a request that fails after its commit (or a publish
/// that fails) leaves the marker behind; a successful publish clears what it
/// read before it built.
abstract interface class PublicationPendingRepository {
  /// The marked rounds of [contestId], by round id.
  Future<List<PendingPublication>> listForContest(Id contestId);

  /// Removes the entries in [seen] whose version is still the one seen (a
  /// round marked again since stays). Returns how many were removed.
  Future<int> clear(Id contestId, Iterable<PendingPublication> seen);

  /// The contests that have a marker, for recovery at startup.
  Future<List<Id>> contestsWithPending();
}
