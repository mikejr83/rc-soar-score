import '../models/id.dart';

/// One round of a published contest whose official scores changed since the
/// public projection last showed them.
class PendingPublication {
  const PendingPublication({
    required this.contestId,
    required this.roundId,
    required this.version,
    required this.markedAt,
    this.identityVersion = 0,
    this.publishedIdentityVersion = 0,
    this.identitySnapshot,
  });

  final Id contestId;

  /// The round the changed score is flown in.
  final Id roundId;

  /// How many times the round was marked. It only grows (a publish keeps the
  /// row and records what it showed), so it identifies one pending state: a
  /// publish clears only the version it read, and keys its publication by it.
  final int version;

  final DateTime markedAt;

  /// For the contest-level entry: how many of the marks were a change to what
  /// the contest identity shows (details, visibility, completion), and how
  /// many a publish has shown. Only a pending identity change makes a publish
  /// compare the contest identity, so a staged edit that nothing marked is
  /// never published as a side effect of another pending change (#1206).
  final int identityVersion;
  final int publishedIdentityVersion;

  /// The contest row (JSON) the latest identity change left, to publish its
  /// accepted values (#1206). Null for an entry without one.
  final Map<String, Object?>? identitySnapshot;

  bool get identityPending => identityVersion > publishedIdentityVersion;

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

  /// Marks the entries in [seen] as published, if their version is still the
  /// one seen (a round marked again since stays pending). Returns how many.
  Future<int> clear(Id contestId, Iterable<PendingPublication> seen);

  /// The contests that have a marker, for recovery at startup.
  Future<List<Id>> contestsWithPending();
}
