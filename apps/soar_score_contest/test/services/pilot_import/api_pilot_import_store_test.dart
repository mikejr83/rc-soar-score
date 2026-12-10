import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:soar_score_api/soar_score_api.dart';
import 'package:soar_score_contest/services/pilot_import/api_pilot_import_store.dart';
import 'package:soar_score_contest/services/pilot_import/pilot_import.dart';
import 'package:soar_score_core/soar_score_core.dart';

import '../../support/pilot_import_fakes.dart';

void main() {
  late List<http.Request> requests;
  late http.Response Function(http.Request) answer;

  ApiPilotImportStore store() {
    requests = [];
    return ApiPilotImportStore(
      ApiClient(
        baseUrl: Uri.parse('http://localhost'),
        httpClient: MockClient((request) async {
          requests.add(request);
          return answer(request);
        }),
      ),
    );
  }

  http.Response json(Object body, [int status = 200]) => http.Response(
    jsonEncode(body),
    status,
    headers: {'content-type': 'application/json; charset=utf-8'},
  );

  PilotMatch match(PilotDraft draft, [List<Id> candidates = const []]) =>
      PilotMatch(
        draft: draft,
        kind: candidates.isEmpty
            ? PilotMatchKind.newPilot
            : PilotMatchKind.exact,
        candidateIds: candidates,
        candidateRevisions: {for (final c in candidates) c: 3},
      );

  const ann = PilotDraft(
    sourcePilotNo: null,
    sourceRow: 2,
    firstName: 'Ann',
    lastName: 'Pilot',
    email: 'ann@example.com',
    club: 'Front Range',
  );

  test('a browser store imports CSV files only', () {
    expect(store().sources, {PilotImportSource.csv});
  });

  test('existing reads the director\'s participants through the API', () async {
    final s = store();
    answer = (_) => json({
      'participants': [profile(first: 'Zed', last: 'Old').toJson()],
    });

    final found = await s.existing();

    expect(found.single.firstName, 'Zed');
    expect(requests.single.method, 'GET');
    expect(requests.single.url.path, '/api/v1/participants');
  });

  test('apply sends adds and updates, and leaves out skipped pilots', () async {
    final s = store();
    final target = Id.create();
    final added = profile(first: 'Ann', last: 'Pilot');
    answer = (_) => json({
      'added': [added.toJson()],
      'updated': <Object>[],
      'unchanged': 1,
    });
    final add = PilotImportSelection(
      match: match(ann),
      choice: PilotImportChoice.add,
    );
    final update = PilotImportSelection(
      match: match(ann, [target]),
      choice: PilotImportChoice.update,
      targetProfileId: target,
    );
    final skip = PilotImportSelection(
      match: match(ann),
      choice: PilotImportChoice.skip,
    );

    final outcome = await s.apply(
      [add, update, skip],
      reviewedRevisions: {target: 3},
    );

    expect(outcome.added.single.id, added.id);
    expect(outcome.unchanged, 1);
    expect(outcome.skipped, 1);
    final body = jsonDecode(requests.single.body) as Map<String, dynamic>;
    expect(requests.single.url.path, '/api/v1/participants/import');
    expect(body['reviewed_revisions'], {target.value: 3});
    final sent = body['selections'] as List<dynamic>;
    expect(sent, hasLength(2));
    expect(sent[0]['choice'], 'add');
    expect(sent[0]['new_profile_id'], add.newProfileId.value);
    expect(sent[0]['pilot']['email'], 'ann@example.com');
    expect(sent[1]['choice'], 'update');
    expect(sent[1]['target_profile_id'], target.value);
    expect(sent[1]['expected_revision'], 3);
  });

  test(
    'only a Maybe-list link asks the server to keep registration numbers',
    () async {
      final s = store();
      final target = Id.create();
      answer = (_) =>
          json({'added': <Object>[], 'updated': <Object>[], 'unchanged': 0});
      PilotMatch of(PilotMatchKind kind, {bool remembered = false}) =>
          PilotMatch(
            draft: ann,
            kind: kind,
            candidateIds: [target],
            candidateRevisions: {target: 3},
            remembered: remembered,
          );
      await s.apply(
        [
          for (final m in [
            of(PilotMatchKind.likely),
            of(PilotMatchKind.exact),
            of(PilotMatchKind.exact, remembered: true),
          ])
            PilotImportSelection(
              match: m,
              choice: PilotImportChoice.update,
              targetProfileId: target,
            ),
        ],
        reviewedRevisions: {target: 3},
      );
      final sent =
          (jsonDecode(requests.single.body)
                  as Map<String, dynamic>)['selections']
              as List<dynamic>;
      expect(sent.map((e) => e['keep_registration_numbers']), [
        true,
        false,
        false,
      ]);
    },
  );

  test('a review that changed is a PilotImportReviewChangedError', () async {
    for (final code in ['import_review_changed', 'stale_revision']) {
      final s = store();
      answer = (_) => json({
        'error': {'code': code, 'message': 'changed'},
      }, 409);

      await expectLater(
        s.apply([
          PilotImportSelection(
            match: match(ann),
            choice: PilotImportChoice.add,
          ),
        ], reviewedRevisions: const {}),
        throwsA(isA<PilotImportReviewChangedError>()),
        reason: code,
      );
    }
  });

  test('other refusals pass through', () async {
    final s = store();
    answer = (_) => json({
      'error': {'code': 'invalid_request', 'message': 'bad'},
    }, 400);

    await expectLater(
      s.apply([
        PilotImportSelection(match: match(ann), choice: PilotImportChoice.add),
      ], reviewedRevisions: const {}),
      throwsA(isA<ApiHttpError>()),
    );
  });

  test('nothing chosen sends nothing', () async {
    final s = store();
    answer = (_) => fail('no request expected');

    final outcome = await s.apply([
      PilotImportSelection(match: match(ann), choice: PilotImportChoice.skip),
    ], reviewedRevisions: const {});

    expect(outcome.skipped, 1);
    expect(requests, isEmpty);
  });
}
