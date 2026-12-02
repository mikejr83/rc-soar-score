import 'package:soar_score_core/soar_score_core.dart';
import 'package:test/test.dart';

import '../../models/contest/fixtures.dart';
import '../../support/memory_repositories.dart';

void main() {
  group('AssignmentMoveService reason handling', () {
    late AssignmentMoveService service;
    late MemoryContestRepository contests;

    setUp(() {
      contests = MemoryContestRepository();
      service = AssignmentMoveService(
        FakeRepository(contestRepository: contests),
      );
    });

    test(
      'overrideLocks without reason throws override_requires_reason',
      () async {
        // Save the contest so it can be found
        final contest = makeContest();
        await contests.save(
          contest,
          metadata: MutationMetadata(
            clientMutationId: 'm1',
            authority: Authority.director,
            clientTime: DateTime.now(),
            actorId: id(2),
          ),
        );

        await expectLater(
          service.move(
            contest.id,
            id(3),
            id: id(4),
            group: 1,
            overrideLocks: true,
            actorId: id(2),
            metadata: MutationMetadata(
              clientMutationId: 'm2',
              authority: Authority.director,
              clientTime: DateTime.now(),
              actorId: id(2),
            ),
          ),
          throwsA(
            isA<ContestStateError>().having(
              (e) => e.code,
              'code',
              'override_requires_reason',
            ),
          ),
        );
      },
    );

    test(
      'overrideLocks with blank reason throws override_requires_reason',
      () async {
        final contest = makeContest();
        await contests.save(
          contest,
          metadata: MutationMetadata(
            clientMutationId: 'm1',
            authority: Authority.director,
            clientTime: DateTime.now(),
            actorId: id(2),
          ),
        );

        await expectLater(
          service.move(
            contest.id,
            id(3),
            id: id(4),
            group: 1,
            reason: '   ',
            overrideLocks: true,
            actorId: id(2),
            metadata: MutationMetadata(
              clientMutationId: 'm2',
              authority: Authority.director,
              clientTime: DateTime.now(),
              actorId: id(2),
            ),
          ),
          throwsA(
            isA<ContestStateError>().having(
              (e) => e.code,
              'code',
              'override_requires_reason',
            ),
          ),
        );
      },
    );

    test(
      'non-override move without reason does not throw override error',
      () async {
        await expectLater(
          service.move(
            id(1),
            id(3),
            id: id(4),
            group: 1,
            actorId: id(2),
            metadata: MutationMetadata(
              clientMutationId: 'm1',
              authority: Authority.director,
              clientTime: DateTime.now(),
              actorId: id(2),
            ),
          ),
          // Should throw EntityNotFoundError because the contest isn't saved.
          throwsA(
            isA<EntityNotFoundError>().having(
              (e) => e.entityType,
              'entityType',
              'Contest',
            ),
          ),
        );
      },
    );
  });
}
