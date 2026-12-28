import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:soar_score_contest/platform/native_pilot_import_store.dart';
import 'package:soar_score_contest/server/embedded_server.dart';
import 'package:soar_score_contest/services/pilot_import/pilot_import.dart';
import 'package:soar_score_core/soar_score_core.dart'
    hide ParticipantProfileRepository, PilotImportLinkRepository;
import 'package:soar_score_data/soar_score_data.dart';

import '../support/pilot_import_fakes.dart';

/// An import whose pilots all match a participant exactly still has links to
/// save the first time, in the real local database.
void main() {
  late Directory dir;
  late EmbeddedServer server;

  setUp(() async {
    dir = Directory.systemTemp.createTempSync('pilot_first_links');
    server = await startEmbeddedServer('${dir.path}/soar_score.db');
  });

  tearDown(() async {
    await server.close();
    dir.deleteSync(recursive: true);
  });

  test('first links are saved and recognised by the next import', () async {
    final owner = server.actingAccountId;
    final now = DateTime.utc(2026, 4);
    final erin = await ParticipantProfileRepository(server.database).save(
      ParticipantProfile(
        id: Id.create(),
        ownerAccountId: owner,
        firstName: 'Erin',
        lastName: 'Existing',
        email: 'e@x.test',
        createdAt: now,
        updatedAt: now,
      ),
      metadata: MutationMetadata(
        clientMutationId: 'profile',
        authority: Authority.director,
        clientTime: now,
        actorId: owner,
      ),
    );
    final snapshot = pilotsSnapshot([
      {
        'PilotNo': 2,
        'FirstName': 'Erin',
        'LastName': 'Existing',
        'Email': 'e@x.test',
      },
    ]);
    Future<PilotImportController> review() async {
      final controller = PilotImportController(
        store: NativePilotImportStore(server),
        readFile: (_) async => snapshot,
      );
      addTearDown(controller.dispose);
      await controller.loadResult(snapshot);
      return controller;
    }

    final first = await review();
    expect(first.selections.single.match.isUnchanged, isTrue);
    expect(first.savesAnything(), isTrue);
    expect(first.savesAnything(include: (_) => false), isFalse);
    await first.apply();
    expect(first.error, isNull);

    final link = (await PilotImportLinkRepository(
      server.database,
    ).listForOwner(owner)).single;
    expect(link.sourcePilotNo, 2);
    expect(link.participantProfileId, erin.id);
    final stored = (await ParticipantProfileRepository(
      server.database,
    ).listForOwner(owner)).single;
    expect(stored.revision, erin.revision);
    expect(stored.toJson(), erin.toJson());

    final second = await review();
    expect(second.selections.single.match.remembered, isTrue);
    expect(second.savesAnything(), isFalse);
  });
}
