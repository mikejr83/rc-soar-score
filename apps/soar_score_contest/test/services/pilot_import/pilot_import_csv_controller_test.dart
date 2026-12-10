import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:soar_score_contest/services/pilot_import/pilot_import.dart';
import 'package:soar_score_core/soar_score_core.dart';

import '../../support/pilot_import_fakes.dart';

void main() {
  late FakePilotImportStore store;
  late ParticipantProfile erin;

  PilotImportController controller(String? text, {String name = 'p.csv'}) =>
      PilotImportController.csv(
        store: store,
        files: CsvPilotFiles(
          choose: () async => text == null
              ? null
              : CsvPilotFile(
                  name: name,
                  readBytes: () async => utf8.encode(text),
                ),
        ),
      );

  setUp(() {
    erin = profile(first: 'Erin', last: 'Existing', email: 'e@x.test');
    store = FakePilotImportStore([erin]);
  });

  test('a cancelled chooser reads nothing', () async {
    final c = controller(null);
    expect(await c.chooseAndRead(), isFalse);
    expect(c.step, PilotImportStep.idle);
  });

  test('reads a file into a review that matches participants', () async {
    final c = controller(
      'first_name,last_name,email,club\n'
      'Nina,Newcomer,n@x.test,Club\n'
      'Erin,Existing,E@x.test,New Club\n',
      name: 'pilots.csv',
    );
    expect(await c.chooseAndRead(), isTrue);

    expect(c.step, PilotImportStep.review);
    expect(c.fileName, 'pilots.csv');
    expect(c.review!.matches, hasLength(2));
    expect(c.review!.matches.first.draft.sourceRow, 2);
    expect(c.plan, (added: 1, updated: 1, unchanged: 0, skipped: 0));
  });

  test(
    'saves without remembered links and with the reviewed revisions',
    () async {
      final c = controller(
        'first_name,last_name,email\nNina,Newcomer,n@x.test\n',
      );
      await c.chooseAndRead();
      await c.apply();

      expect(c.step, PilotImportStep.done);
      expect(store.rememberedLinks, [false]);
      expect(store.appliedRevisions.single, {erin.id: erin.revision});
    },
  );

  test('never consults the remembered links of the store', () async {
    store.managedElsewhere = true;
    store.underReview = {1};
    final c = controller('first_name,last_name\nNina,Newcomer\n');
    await c.chooseAndRead();

    expect(c.linksManagedElsewhere, isFalse);
    expect(c.needsOneTimeChoice, isFalse);
    await c.apply();
    expect(c.step, PilotImportStep.done);
    expect(store.rememberedLinks, [false]);
  });

  test('an unusable file reviews as no pilots with the reason', () async {
    final c = controller('first_name\nNina\n');
    await c.chooseAndRead();

    expect(c.step, PilotImportStep.review);
    expect(c.review!.matches, isEmpty);
    expect(
      c.review!.draft.warnings.single.code,
      PilotImportWarning.csvMissingColumn,
    );
  });

  test('a file that is not UTF-8 is refused as unreadable', () async {
    final c = PilotImportController.csv(
      store: store,
      files: CsvPilotFiles(
        choose: () async => CsvPilotFile(
          name: 'p.csv',
          readBytes: () async => [0xff, 0xfe, 0x41],
        ),
      ),
    );
    await c.chooseAndRead();

    expect(
      c.review!.draft.warnings.single.code,
      PilotImportWarning.csvUnreadable,
    );
  });

  test(
    'a participant edited during the review asks for a new review',
    () async {
      final c = controller(
        'first_name,last_name,email\nErin,Existing,e@x.test\n',
      );
      await c.chooseAndRead();
      store.applyError = StaleRevisionError(
        entityType: 'participant',
        entityId: erin.id,
        expectedRevision: 0,
        storedRevision: 1,
      );
      await c.apply();

      expect(c.step, PilotImportStep.failed);
      expect(c.changedDuringReview, isTrue);
      store.applyError = null;
      await c.reviewAgain();
      expect(c.step, PilotImportStep.review);
    },
  );

  test('a failing chooser can be tried again', () async {
    final c = PilotImportController.csv(
      store: store,
      files: CsvPilotFiles(choose: () async => throw StateError('no dialog')),
    );
    await c.chooseAndRead();

    expect(c.step, PilotImportStep.failed);
    expect(c.canChooseAgain, isTrue);
  });
}
