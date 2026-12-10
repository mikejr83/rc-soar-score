import 'dart:async';

import 'package:soar_score_core/soar_score_core.dart' as core;
import 'package:soar_score_data/soar_score_data.dart';
import 'package:soar_score_data/sync/participant_owner_lock.dart';
import 'package:test/test.dart';

import '../support/backends.dart';
import '../support/example_entities.dart';
import '../support/example_rows.dart';
import '../support/fixtures.dart';

/// Every writer of a director's participant list takes the owner lock, so an
/// import that compares the list with its review (under that lock) and the
/// writers take turns. The lock is held on one connection while a writer on
/// another tries to get in.
void main() => forPostgresOnly(_tests);

void _tests(Backend backend) {
  late Installation inst;
  late Installation peer;
  late Repository repository;
  late Repository peerRepository;
  late core.Id owner;

  setUp(() async {
    inst = await Installation.open(backend, profile: DatabaseProfile.server);
    await loadExamples(inst);
    peer = await inst.reopen();
    repository = Repository(inst.db);
    peerRepository = Repository(peer.db);
    owner = core.ParticipantProfile.fromJson(
      exampleRows('participant_profile').first,
    ).ownerAccountId;
  });
  tearDown(() async {
    await peer.db.close();
    await inst.close();
  });

  core.ParticipantProfile profile(String name) => core.ParticipantProfile(
    id: core.Id.create(),
    ownerAccountId: owner,
    firstName: name,
    lastName: 'Lock',
    createdAt: DateTime.utc(2026, 12),
    updatedAt: DateTime.utc(2026, 12),
  );

  /// Starts [writer] while the lock is held by [inst], checks it has not
  /// finished after a moment, then releases the lock and returns its result.
  Future<T> blockedWhileHeld<T>(
    Future<T> Function() writer, {
    Future<void> Function()? whileHeld,
  }) async {
    final started = Completer<void>();
    final release = Completer<void>();
    final holder = inst.db.transaction(() async {
      await lockParticipantOwner(inst.db, owner);
      await whileHeld?.call();
      started.complete();
      await release.future;
    });
    await started.future;
    var done = false;
    final result = writer().whenComplete(() => done = true);
    await Future<void>.delayed(const Duration(milliseconds: 500));
    expect(done, isFalse, reason: 'the writer must wait for the lock');
    release.complete();
    await holder;
    return result;
  }

  group('a writer waits for the owner lock', () {
    test('profile save', () async {
      final fresh = profile('Saved');
      await blockedWhileHeld(
        () => peerRepository.participantProfileRepository.save(
          fresh,
          metadata: metadata(),
        ),
      );
      expect(
        await repository.participantProfileRepository.findById(fresh.id),
        isNotNull,
      );
    });

    test('profile delete', () async {
      final fresh = profile('Deleted');
      await repository.participantProfileRepository.save(
        fresh,
        metadata: metadata(),
      );
      await blockedWhileHeld(
        () => peerRepository.participantProfileRepository.delete(
          fresh.id,
          metadata: metadata(),
        ),
      );
      expect(
        await repository.participantProfileRepository.findById(fresh.id),
        isNull,
      );
    });

    for (final operation in ['insert', 'update', 'delete']) {
      test('replicated $operation', () async {
        final existing = profile('Replicated');
        await repository.participantProfileRepository.save(
          existing,
          metadata: metadata(),
        );
        final stored = (await repository.participantProfileRepository.findById(
          existing.id,
        ))!;
        final target = operation == 'insert' ? profile('Incoming') : stored;
        final change = core.ReplicatedChange(
          scope: core.DirectorScopeKey(owner),
          sequence: 1,
          entityType: 'ParticipantProfile',
          entityId: target.id,
          revision: stored.revision + 1,
          payload: {...target.toJson(), 'club': 'Changed'},
          isDelete: operation == 'delete',
        );

        await blockedWhileHeld(() => peer.applier.apply(change));

        final after = await repository.participantProfileRepository.findById(
          target.id,
        );
        if (operation == 'delete') {
          expect(after, isNull);
        } else {
          expect(after?.club, 'Changed');
        }
      });
    }
  });

  group('an import compares its review under the lock', () {
    Future<Map<core.Id, int>> review() async => {
      for (final p
          in await repository.participantProfileRepository.listForOwner(owner))
        p.id: p.revision,
    };

    Future<List<core.ParticipantProfile>> importOne(
      Map<core.Id, int> reviewed,
      core.ParticipantProfile fresh,
    ) => peerRepository.participantProfileRepository.saveAll(
      [fresh],
      metadata: metadata(),
      reviewed: core.ReviewedParticipants(
        ownerAccountId: owner,
        revisions: reviewed,
      ),
    );

    test('a delete that commits first makes the import refuse, and no '
        'profile is stored', () async {
      final victim = profile('Victim');
      await repository.participantProfileRepository.save(
        victim,
        metadata: metadata(),
      );
      final reviewed = await review();
      final fresh = profile('Imported');

      await expectLater(
        blockedWhileHeld(
          () => importOne(reviewed, fresh),
          whileHeld: () => repository.participantProfileRepository.delete(
            victim.id,
            metadata: metadata(),
          ),
        ),
        throwsA(isA<core.PilotImportReviewChangedError>()),
      );
      expect(
        await repository.participantProfileRepository.findById(fresh.id),
        isNull,
      );
    });

    test('a replicated change that commits first makes the import refuse, '
        'and no profile is stored', () async {
      final reviewed = await review();
      final fresh = profile('Imported');
      final incoming = profile('Arrived');
      final change = core.ReplicatedChange(
        scope: core.DirectorScopeKey(owner),
        sequence: 1,
        entityType: 'ParticipantProfile',
        entityId: incoming.id,
        revision: 1,
        payload: incoming.toJson(),
      );

      await expectLater(
        blockedWhileHeld(
          () => importOne(reviewed, fresh),
          whileHeld: () => inst.applier.apply(change),
        ),
        throwsA(isA<core.PilotImportReviewChangedError>()),
      );
      expect(
        await repository.participantProfileRepository.findById(fresh.id),
        isNull,
      );
    });

    test('an import that gets the lock first completes before a delete '
        'goes ahead', () async {
      final victim = profile('Victim');
      await repository.participantProfileRepository.save(
        victim,
        metadata: metadata(),
      );
      final reviewed = await review();
      final fresh = profile('Imported');

      // The import runs on the peer and holds the lock until it commits; the
      // delete (issued meanwhile) waits and then removes the victim.
      final imported = await importOne(reviewed, fresh);
      final deleted = await repository.participantProfileRepository.delete(
        victim.id,
        metadata: metadata(),
      );

      expect(imported.single.id, fresh.id);
      expect(deleted, isTrue);
    });
  });
}
