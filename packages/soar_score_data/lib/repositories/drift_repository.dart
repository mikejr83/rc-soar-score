import 'package:soar_score_core/soar_score_core.dart' as core;

import '../database.dart';
import '../schema/table_group.dart';
import '../sync/drift_unit_of_work.dart';
import '../sync/entity_store.dart';
import '../sync/entity_stores.dart';

/// What every Drift-backed repository needs: the stores and the unit of work.
///
/// Pass the same [stores] to several repositories to share them; otherwise
/// each builds its own from [db].
abstract class DriftRepository {
  DriftRepository(this.db, {EntityStores? stores})
    : stores = stores ?? EntityStores.forDatabase(db) {
    unitOfWork = DriftUnitOfWork(db, this.stores);
  }

  /// The database the repository reads and writes through.
  final SoarScoreDatabase db;

  /// The entity stores; shared when passed, otherwise built from [db].
  final EntityStores stores;

  /// The unit of work, bound to [db] and [stores].
  late final core.UnitOfWork unitOfWork;

  /// The store of [entityType], as the entity class [T].
  EntityStore<T> store<T extends Object>(String entityType) =>
      stores.of(entityType) as EntityStore<T>;

  /// The store of a backend-only [entityType], as the entity class [T].
  ///
  /// Throws a [core.BackendOnlyError] on a database whose profile has no
  /// backend-only tables (an installation), so a caller gets a clear error
  /// instead of a missing-table failure.
  EntityStore<T> backendStore<T extends Object>(String entityType) {
    if (!db.profile.groups.contains(TableGroup.backendOnly)) {
      throw core.BackendOnlyError(entityType);
    }
    return store<T>(entityType);
  }

  /// Replaces every row of [contestId] in [store] with [rows], in one
  /// transaction, for derived data that is recomputed and never mutated.
  ///
  /// Throws an [ArgumentError] before changing anything if a row belongs to
  /// another contest.
  Future<void> replaceRows<T extends Object>(
    EntityStore<T> store,
    core.Id contestId,
    Iterable<T> rows,
    core.Id Function(T row) contestOf,
  ) {
    final list = rows.toList();
    for (final row in list) {
      if (contestOf(row) != contestId) {
        throw ArgumentError('a ${store.entityType} belongs to another contest');
      }
    }
    return db.transaction(() async {
      await store.removeWhereId('contest_id', contestId);
      for (final row in list) {
        await store.upsertJson(store.encode(row));
      }
    });
  }
}
