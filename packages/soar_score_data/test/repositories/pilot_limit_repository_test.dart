import 'package:soar_score_core/soar_score_core.dart' as core;
import 'package:soar_score_data/soar_score_data.dart';
import 'package:test/test.dart';

import '../support/backends.dart';
import '../support/fixtures.dart';

/// A director's list holds at most [core.maxPilotsPerDirector] pilots (#1073),
/// whichever repository path adds them.
void main() => forEachBackend((backend) {
  late Installation inst;
  late Repository repo;
  final owner = core.Id.create();
  final other = core.Id.create();
  final now = DateTime.utc(2026);
  setUp(() async {
    inst = await Installation.open(backend);
    repo = Repository(inst.db);
  });
  tearDown(() => inst.close());

  core.ParticipantProfile profile(core.Id ownerId, [core.Id? id]) =>
      core.ParticipantProfile(
        id: id ?? core.Id.create(),
        ownerAccountId: ownerId,
        firstName: 'A',
        lastName: 'Pilot',
        createdAt: now,
        updatedAt: now,
      );

  Future<void> fill(core.Id ownerId, int count) =>
      repo.participantProfileRepository.saveAll([
        for (var i = 0; i < count; i++) profile(ownerId),
      ], metadata: metadata());

  test('the 300th pilot is stored and the 301st is refused', () async {
    await fill(owner, core.maxPilotsPerDirector - 1);
    await repo.participantProfileRepository.save(
      profile(owner),
      metadata: metadata(),
    );

    await expectLater(
      repo.participantProfileRepository.save(
        profile(owner),
        metadata: metadata(),
      ),
      throwsA(isA<core.PilotLimitError>()),
    );
    expect(
      await repo.participantProfileRepository.listForOwner(owner),
      hasLength(core.maxPilotsPerDirector),
    );
  });

  test('a batch that would pass the cap stores none of it', () async {
    await fill(owner, core.maxPilotsPerDirector - 2);

    await expectLater(
      repo.participantProfileRepository.saveAll([
        profile(owner),
        profile(owner),
        profile(owner),
      ], metadata: metadata()),
      throwsA(isA<core.PilotLimitError>()),
    );
    expect(
      await repo.participantProfileRepository.listForOwner(owner),
      hasLength(core.maxPilotsPerDirector - 2),
    );
  });

  test('a GliderScore import that would pass the cap stores none', () async {
    await fill(owner, core.maxPilotsPerDirector);
    final id = core.Id.create();

    await expectLater(
      repo.pilotImportLinkRepository.saveImport(
        [profile(owner, id)],
        [
          core.PilotImportLink(
            id: core.Id.create(),
            ownerAccountId: owner,
            sourcePilotNo: 1,
            participantProfileId: id,
            sourceValues: const {'first_name': 'A'},
            createdAt: now,
            updatedAt: now,
          ),
        ],
        metadata: metadata(),
      ),
      throwsA(isA<core.PilotLimitError>()),
    );
    expect(await repo.pilotImportLinkRepository.listForOwner(owner), isEmpty);
  });

  test(
    'a full list can still be edited and shrunk, then grows again',
    () async {
      await fill(owner, core.maxPilotsPerDirector);
      final all = await repo.participantProfileRepository.listForOwner(owner);

      final edited = await repo.participantProfileRepository.save(
        core.ParticipantProfile.fromJson({
          ...all.first.toJson(),
          'first_name': 'Renamed',
        }),
        metadata: metadata(),
      );
      expect(edited.firstName, 'Renamed');

      expect(
        await repo.participantProfileRepository.delete(
          all.last.id,
          metadata: metadata(),
        ),
        isTrue,
      );
      await repo.participantProfileRepository.save(
        profile(owner),
        metadata: metadata(),
      );
    },
  );

  test('the cap is per director', () async {
    await fill(owner, core.maxPilotsPerDirector);

    await repo.participantProfileRepository.save(
      profile(other),
      metadata: metadata(),
    );
  });
});
