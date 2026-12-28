import 'dart:io';

import 'package:drift/native.dart';
import 'package:soar_score_contest/platform/native_bootstrap.dart';
import 'package:soar_score_core/soar_score_core.dart' hide Repository;
import 'package:soar_score_data/soar_score_data.dart';

/// Inserts service outcomes into the disposable native E2E database.
Future<({String conflictId, String mutationId})> createDiscardSyncFixture({
  required String contestId,
  required String assignmentId,
  required int scoreRevision,
}) async {
  final db = SoarScoreDatabase(
    NativeDatabase(File(await NativeBootstrap.databasePath(demo: true))),
    profile: DatabaseProfile.native,
  );
  try {
    final stores = EntityStores.forDatabase(db);
    final now = DateTime.now().toUtc();
    final mutationId = Id.create();
    final entityId = Id.create();
    final conflictId = Id.create();
    await stores
        .of('MutationRecord')
        .upsertJson(
          MutationRecord(
            id: mutationId,
            contestId: Id.parse(contestId),
            entityType: discardReceiptEntityType,
            entityId: entityId,
            clientMutationId: 'e2e-refused-${mutationId.value}',
            authority: Authority.director,
            clientTime: now,
            serverRejectionTime: now,
            payload: const {'version': 1, 'data': {}},
            outcome: MutationOutcome.rejected,
            reasonCode: 'score_locked',
            errorMessage: 'E2E score discard refusal',
          ).toJson(),
        );
    await stores
        .of('ConflictRecord')
        .upsertJson(
          ConflictRecord(
            id: conflictId,
            contestId: Id.parse(contestId),
            entityType: discardReceiptEntityType,
            entityId: entityId,
            competingMutationId: mutationId,
            reasonCode: SyncReasonCode.staleSource.code,
            reason: 'E2E unfinished score entry',
            createdAt: now,
            acceptedPayload: {
              'assignment_id': assignmentId,
              'expected_score_revision': scoreRevision,
              'pending_score_write_ids': ['attempt:${Id.create().value}'],
            },
          ).toJson(),
        );
    return (conflictId: conflictId.value, mutationId: mutationId.value);
  } finally {
    await db.close();
  }
}

/// Leaves the contest [contestName] as after a first upload whose answer never
/// came, or, with [inDoubt] false, takes that back.
Future<void> setFirstUploadInDoubt(
  String contestName, {
  required bool inDoubt,
}) async {
  final db = SoarScoreDatabase(
    NativeDatabase(File(await NativeBootstrap.databasePath(demo: true))),
    profile: DatabaseProfile.native,
  );
  try {
    final contest = (await Repository(
      db,
    ).contestRepository.getAll()).singleWhere((c) => c.name == contestName);
    final store = DriftSyncStore(db);
    if (inDoubt) {
      if (await store.beginFirstUpload(contest.id, fits: (_) => true) == null) {
        throw StateError('$contestName does not qualify for a first upload');
      }
    } else {
      await store.abandonFirstUpload(contest.id);
    }
  } finally {
    await db.close();
  }
}

Future<void> removeDiscardSyncFixture(
  String conflictId,
  String mutationId,
) async {
  final db = SoarScoreDatabase(
    NativeDatabase(File(await NativeBootstrap.databasePath(demo: true))),
    profile: DatabaseProfile.native,
  );
  try {
    final stores = EntityStores.forDatabase(db);
    await stores.of('ConflictRecord').remove(Id.parse(conflictId));
    await stores.of('MutationRecord').remove(Id.parse(mutationId));
  } finally {
    await db.close();
  }
}
