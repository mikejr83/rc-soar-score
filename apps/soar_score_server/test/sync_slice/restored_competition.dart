import 'dart:convert';
import 'dart:io';

import 'package:soar_score_core/soar_score_core.dart' as core;
import 'package:soar_score_data/soar_score_data.dart';
import 'package:test/test.dart';

import 'sync_slice_support.dart';

const _fixture =
    '../../packages/soar_score_core/test/fixtures/gliderscore/'
    'scores_reference.json';

/// Restores a GliderScore competition of the fixture into [laptop] for the
/// director, as the import wizard does: 35 is a small one, 29 a real-sized one
/// (244 scored flights).
Future<({core.Id contestId, int flights, core.RestoreIdentity identity})>
restoreCompetition(
  SyncSliceInstallation laptop, {
  int competition = 35,
  bool completed = true,
}) async {
  final owner = laptop.server.director;
  final json =
      jsonDecode(File(_fixture).readAsStringSync()) as Map<String, Object?>;
  final plan = const core.GliderScoreRestoreMapper()
      .map(
        core.GliderScoreImportResult(
          id: core.Id.create(),
          sourceDbFile: json['sourceDbFile']! as String,
          tables: [
            for (final t
                in (json['tables']! as List).cast<Map<String, Object?>>())
              core.GliderScoreTable(
                name: t['name']! as String,
                rows: (t['rows']! as List).cast<Map<String, Object?>>(),
                rowCount: t['rowCount']! as int,
                rowCapExceeded: t['rowCapExceeded']! as bool,
              ),
          ],
        ),
      )
      .firstWhere((p) => p.sourceCompNo == competition);
  core.MutationMetadata metadata() => core.MutationMetadata(
    clientMutationId: 'import-${core.Id.create().value}',
    authority: core.Authority.director,
    clientTime: DateTime.now().toUtc(),
    actorId: owner,
  );
  final now = DateTime.now().toUtc();
  final profiles = <int, core.Id>{};
  for (final p in plan.contest.participants) {
    final saved = await laptop.repository.participantProfileRepository.save(
      core.ParticipantProfile(
        id: core.Id.create(),
        ownerAccountId: owner,
        firstName: 'Pilot',
        lastName: 'Number ${p.sourcePilotNo}',
        createdAt: now,
        updatedAt: now,
      ),
      metadata: metadata(),
    );
    profiles[p.sourcePilotNo] = saved.id;
  }
  final result = await ContestImportRepository(laptop.database).importRestore(
    core.RestoreImportPlan(
      plan: plan,
      profileIds: profiles,
      owner: core.ImportOwner(signedInAccountId: owner),
      timezone: 'UTC',
      importOperationId: core.Id.create(),
      fileFingerprint: 'sha256:slice',
      toolVersion: '1.0.0',
      completed: completed,
    ),
    metadata: metadata(),
  );
  if (result is! core.CompetitionRestored) fail('not restored: $result');
  return (
    contestId: result.contestId,
    flights: result.flightCount,
    identity: plan.identity,
  );
}
