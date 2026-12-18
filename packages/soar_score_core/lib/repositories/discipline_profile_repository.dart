import '../models/discipline/discipline_profile.dart';
import '../models/discipline/discipline_profile_with_rules.dart';
import '../models/id.dart';

/// Abstract persistence contract for discipline profiles and the rows that
/// define them.
///
/// Profiles are system data: they are installed from what the app ships or
/// synchronized down, and a client never edits one.
abstract interface class DisciplineProfileRepository {
  /// The profile with [id] and its child rows, or `null` when it is not
  /// stored.
  Future<DisciplineProfileWithRules?> findById(Id id);

  /// The profile row with [id] alone, without its child rows, or `null` when
  /// it is not stored. One statement, for readers that need only the type,
  /// version or name.
  Future<DisciplineProfile?> findHeadById(Id id);

  /// Every published profile, by type and version.
  Future<List<DisciplineProfileWithRules>> listPublished();

  /// Stores a system [profile] and its child rows in one transaction, so a
  /// profile is complete or absent.
  ///
  /// Returns `true` when the profile row was added, `false` when a profile
  /// with the same id was already stored; either way, any of the profile's
  /// child rows that are not stored yet are added, so an installation that
  /// seeded an earlier version of the shipped data gains rows shipped later,
  /// and stored rows are never rewritten. System data is seeded, so no
  /// mutation is recorded. Throws a `StateError`, storing nothing, when the
  /// profile's default landing table is not stored.
  Future<bool> installSystemProfile(DisciplineProfileWithRules profile);
}
