import 'dart:convert';
import 'dart:io';

import 'package:soar_score_core/soar_score_core.dart' as core;
import 'package:soar_score_data/soar_score_data.dart';

import 'fixtures.dart';

const _fixtures = '../soar_score_core/test/fixtures/gliderscore';

/// Restores GliderScore competition [competition] of the fixture [file] into
/// [db] for [owner], as the import wizard does, and returns the contest. The
/// participants are created first and reused by a later restore.
Future<core.RestoreImportResult> restoreCompetition(
  SoarScoreDatabase db,
  core.Id owner, {
  String file = 'scores_reference.json',
  int competition = 35,
  bool completed = true,
}) async {
  final json = jsonDecode(
    File('$_fixtures/$file').readAsStringSync(),
  ) as Map<String, Object?>;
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
  final profiles = Repository(db).participantProfileRepository;
  final held = {
    for (final p in await profiles.listForOwner(owner)) p.lastName: p.id,
  };
  final now = DateTime.utc(2026, 5, 1, 11);
  return ContestImportRepository(db).importRestore(
    core.RestoreImportPlan(
      plan: plan,
      profileIds: {
        for (final p in plan.contest.participants)
          p.sourcePilotNo:
              held['Pilot${p.sourcePilotNo}'] ??
              (await profiles.save(
                core.ParticipantProfile(
                  id: core.Id.create(),
                  ownerAccountId: owner,
                  firstName: 'Pilot',
                  lastName: 'Pilot${p.sourcePilotNo}',
                  createdAt: now,
                  updatedAt: now,
                ),
                metadata: metadata(clientTime: now),
              )).id,
      },
      owner: core.ImportOwner(signedInAccountId: owner),
      timezone: 'UTC',
      importOperationId: core.Id.create(),
      fileFingerprint: 'sha256:abc',
      toolVersion: '1.0.0',
      completed: completed,
    ),
    metadata: metadata(clientTime: DateTime.now().toUtc()),
  );
}
