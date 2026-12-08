import '../models/id.dart';
import '../models/landing/landing_table.dart';
import '../models/landing/landing_table_with_results.dart';
import '../models/matrix/matrix_assignment.dart';
import '../models/shared/append_only.dart';
import '../models/shared/synchronizable.dart';
import 'mutation_metadata.dart';

/// The writes available inside a [UnitOfWork].
abstract interface class WriteContext {
  /// Stores [entity], bumps its revision, and records a `MutationRecord`, all
  /// in the surrounding transaction. Returns the entity as stored.
  Future<T> save<T extends Synchronizable>(
    T entity, {
    required MutationMetadata metadata,
  });

  /// Deletes [entity] and records a `Tombstone` and a `MutationRecord` in the
  /// surrounding transaction.
  Future<void> delete(
    Synchronizable entity, {
    required MutationMetadata metadata,
  });

  /// Stores a new append-only [entity] and records a `MutationRecord`.
  ///
  /// Throws an `AlreadyStoredError` if an entity with the same id is stored.
  Future<T> append<T extends AppendOnly>(
    T entity, {
    required MutationMetadata metadata,
  });

  /// Records an operation that changes no entity by itself (a score
  /// promotion's receipt): one `MutationRecord` for [entityType] and
  /// [entityId] with [payload], in the surrounding transaction. Joins the
  /// scope [contestId] on the service like any other write.
  Future<void> recordOperation({
    required String entityType,
    required Id entityId,
    required Id contestId,
    required Map<String, Object?> payload,
    required MutationMetadata metadata,
  });

  /// Removes [assignment] and records a `Tombstone` and a `MutationRecord`.
  ///
  /// Assignments are append-only, so this is for one case: a pilot with no
  /// scores leaves the contest (or stops flying) after the draw and their
  /// matrix rows go with them. The matrix revision is not changed. Does
  /// nothing when the assignment is not stored. The caller removes the
  /// assignment's score placeholder first.
  Future<void> removeAssignment(
    MatrixAssignment assignment, {
    required MutationMetadata metadata,
  });

  /// Stores a new director-owned landing [table] with its entries and records
  /// one `MutationRecord` whose payload carries the entries too.
  ///
  /// Throws an `AlreadyStoredError` if the table id is stored, and an
  /// `ArgumentError` if the table has no owner, because system tables are
  /// seeded, not written locally.
  Future<LandingTableWithResults> appendLandingTable(
    LandingTableWithResults table, {
    required MutationMetadata metadata,
  });

  /// Removes a director-owned landing [table] and its entries, and records a
  /// `Tombstone` and one `MutationRecord`.
  ///
  /// Does nothing when the table is not stored. Throws an `ArgumentError` if
  /// the table has no owner, because system tables are never removed.
  Future<void> removeLandingTable(
    LandingTable table, {
    required MutationMetadata metadata,
  });

  /// Stores [moved], an assignment of type `Moved` (or `Reflight`, for a
  /// replaced re-flight flight), and sets `superseded_by_assignment_id` on
  /// the assignment it replaces, which is [replaces], or its
  /// `sourceAssignmentId` when [replaces] is null. One `MutationRecord`
  /// covers both.
  ///
  /// This is the only update an assignment ever gets. It throws an
  /// `AlreadySupersededError` if the replaced row was already moved, and an
  /// `ArgumentError` if [moved] is neither a `Moved` nor a `Reflight`
  /// assignment or the replaced row is not stored.
  Future<MatrixAssignment> moveAssignment(
    MatrixAssignment moved, {
    Id? replaces,
    required MutationMetadata metadata,
  });
}
