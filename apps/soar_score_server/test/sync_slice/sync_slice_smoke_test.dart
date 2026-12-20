import 'package:soar_score_core/services/services.dart';
import 'package:soar_score_core/soar_score_core.dart' as core;
import 'package:test/test.dart';

import 'sync_slice_support.dart';

/// The harness itself: one installation's first upload reaches the handler,
/// the database and back, and a second installation receives what the first
/// pushed. Every scenario in this directory is built on these pieces.
void main() {
  forEachSyncSliceBackend((backend) {
    late SyncSliceServer server;
    late SyncSliceInstallation laptop;
    late core.Id contestId;

    setUp(() async {
      server = await SyncSliceServer.open(backend);
      laptop = await server.openInstallation(label: 'Laptop');
      contestId = await drawContest(laptop.repository, server.director);
    });

    tearDown(() async {
      await laptop.close();
      await server.close();
    });

    test(
      'the first upload reaches the service, and the service reaches a '
      'second installation',
      () async {
        final scope = core.ContestScopeKey(contestId);
        expect(
          await laptop.sync(core.DirectorScopeKey(server.director)),
          isNull,
        );
        expect(await laptop.sync(scope), isNull);

        // The whole drawn contest is on the service, the installation is
        // registered, and nothing is pending or rejected.
        expect(
          await server.repository.contestRepository.findById(contestId),
          isNotNull,
        );
        expect(await server.count('installations'), 1);
        expect(await laptop.pendingCount(scope), 0);
        expect(await laptop.rejectedMutations(scope), isEmpty);

        // The engine pulled before it pushed, and the upload ran as a first
        // upload: the contest was created by this installation.
        final contestExchanges = server.bridge.exchanges
            .where(
              (e) =>
                  e.scope == 'contest' &&
                  e.installationId == laptop.installationId.value,
            )
            .toList();
        expect(contestExchanges, isNotEmpty);
        expect(
          contestExchanges.first.mutationCount,
          0,
          reason: 'the engine pulls before it pushes',
        );
        expect(
          contestExchanges.any((e) => e.firstUpload == 'open'),
          isTrue,
          reason: 'the upload of a created contest is a first upload',
        );

        // A second installation receives what the first pushed.
        final field = await server.openInstallation(label: 'Field laptop');
        addTearDown(field.close);
        expect(
          await field.sync(core.DirectorScopeKey(server.director)),
          isNull,
        );
        expect(await field.sync(scope), isNull);

        expect(
          await field.repository.contestRepository.findById(contestId),
          isNotNull,
        );
        final laptopMatrix = await MatrixService(
          laptop.repository,
        ).current(contestId);
        final fieldMatrix = await MatrixService(
          field.repository,
        ).current(contestId);
        expect(
          fieldMatrix.assignments.map((a) => a.id),
          laptopMatrix.assignments.map((a) => a.id),
        );
        expect((await field.stores.of('ParticipantProfile').all()).length, 4);
      },
    );
  });
}