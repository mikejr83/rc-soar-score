import 'package:drift/drift.dart';
import 'package:soar_score_core/soar_score_core.dart' as core;

import '../database.dart';
import 'sql_placeholders.dart';

/// On PostgreSQL, takes a transaction-scoped lock on one director's list of
/// participant profiles. Every write that adds, changes or removes a profile
/// (the unit of work, so the API and sync-accepted mutations, and the
/// replicated-change applier) takes it first, and so does an import that
/// compares the list with its review, so none can land between that check and
/// the import's write. SQLite has one writer at a time.
///
/// Call it inside the transaction that does the write.
Future<void> lockParticipantOwner(SoarScoreDatabase db, core.Id owner) async {
  if (db.executor.dialect != SqlDialect.postgres) return;
  await db
      .customSelect(
        portableSql(db, 'SELECT pg_advisory_xact_lock(hashtextextended(?, 0))'),
        variables: [Variable<String>('participant_profiles:${owner.value}')],
      )
      .get();
}
