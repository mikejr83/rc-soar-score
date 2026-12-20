import 'package:soar_score_core/soar_score_core.dart';
import 'package:test/test.dart';

import 'handler_test_support.dart';

/// The routes of issue #89: a paged download and export of a contest's
/// archive, and an import that restores one. The refusals are tested here;
/// the archive content itself is tested in the data layer, where a real
/// database stands behind the store.
void main() {
  final contestId = Id.parse('019c0000-0000-7000-8000-00000000c001');

  late HandlerHarness api;

  setUp(
    () =>
        api = HandlerHarness(Id.parse('019c0000-0000-7000-8000-000000000001')),
  );

  String query({int? protocol = 1, int? schema = 1, String? pageToken}) {
    final parts = <String>[];
    if (protocol != null) parts.add('protocol_version=$protocol');
    if (schema != null) parts.add('schema_version=$schema');
    if (pageToken != null) parts.add('page_token=$pageToken');
    return parts.isEmpty ? '' : '?${parts.join('&')}';
  }

  Map<String, Object?> archiveBody({
    required String ownerId,
    int protocol = 1,
    int schema = 1,
    Map<String, Object?>? data,
  }) => {
    'protocol_version': protocol,
    'schema_version': schema,
    'contest_id': contestId.value,
    'server_sequence': 0,
    'data':
        data ??
        {
          'contests': [
            {'id': contestId.value, 'owner_account_id': ownerId},
          ],
        },
  };

  group('download', () {
    test('an unknown contest is a 404', () async {
      final response = await api.send(
        'GET',
        '/contests/${contestId.value}/download${query()}',
      );

      expect(response.statusCode, 404);
    });

    test('a foreign director is refused', () async {
      final two = TwoAccountApi()..storeContest(contestId);

      await two.expectDenied(
        two.outsiderApi,
        'GET',
        '/contests/${contestId.value}/download${query()}',
      );
    });

    test('a protocol outside the range is a 426 with its code', () async {
      final two = TwoAccountApi()..storeContest(contestId);

      final response = await two.ownerApi.send(
        'GET',
        '/contests/${contestId.value}/download${query(protocol: 2)}',
      );

      expect(response.statusCode, 426);
      expect(
        (await two.ownerApi.errorOf(response))['code'],
        'unsupported_protocol_version',
      );
    });

    test('a schema above the maximum is a 409', () async {
      final two = TwoAccountApi()..storeContest(contestId);

      final response = await two.ownerApi.send(
        'GET',
        '/contests/${contestId.value}/download${query(schema: 2)}',
      );

      expect(response.statusCode, 409);
    });

    test('missing versions are a 400', () async {
      final two = TwoAccountApi()..storeContest(contestId);

      final response = await two.ownerApi.send(
        'GET',
        '/contests/${contestId.value}/download${query(protocol: null, schema: null)}',
      );

      expect(response.statusCode, 400);
    });

    test('a page token that is not one is a 410', () async {
      final two = TwoAccountApi()..storeContest(contestId);

      final response = await two.ownerApi.send(
        'GET',
        '/contests/${contestId.value}/download${query(pageToken: 'not-a-token')}',
      );

      expect(response.statusCode, 410);
      expect(
        (await two.ownerApi.errorOf(response))['code'],
        'page_token_expired',
      );
    });
  });

  group('export', () {
    test('a foreign director is refused', () async {
      final two = TwoAccountApi()..storeContest(contestId);

      await two.expectDenied(
        two.outsiderApi,
        'GET',
        '/contests/${contestId.value}/export${query()}',
      );
    });

    test('a protocol outside the range is a 426', () async {
      final two = TwoAccountApi()..storeContest(contestId);

      final response = await two.ownerApi.send(
        'GET',
        '/contests/${contestId.value}/export${query(protocol: 2)}',
      );

      expect(response.statusCode, 426);
    });
  });

  group('import', () {
    test('a protocol outside the range is a 426', () async {
      final response = await api.send(
        'POST',
        '/contests/import',
        body: archiveBody(ownerId: api.principal.value, protocol: 2),
      );

      expect(response.statusCode, 426);
      expect(
        (await api.errorOf(response))['code'],
        'unsupported_protocol_version',
      );
    });

    test('a body that is not an archive is a 400', () async {
      final response = await api.send(
        'POST',
        '/contests/import',
        body: {
          'protocol_version': 1,
          'schema_version': 1,
          'contest_id': contestId.value,
          'server_sequence': 0,
        },
      );

      expect(response.statusCode, 400);
    });

    test('an archive without the contest is a 400', () async {
      final response = await api.send(
        'POST',
        '/contests/import',
        body: archiveBody(
          ownerId: api.principal.value,
          data: {'rounds': <Object?>[]},
        ),
      );

      expect(response.statusCode, 400);
    });

    test("an archive of another account is refused", () async {
      final two = TwoAccountApi()..storeContest(contestId);

      final response = await two.outsiderApi.send(
        'POST',
        '/contests/import',
        body: archiveBody(ownerId: two.owner.value),
      );

      expect(response.statusCode, 403);
      expect((await two.outsiderApi.errorOf(response))['code'], 'not_director');
    });

    test('a contest that is already stored is refused', () async {
      final two = TwoAccountApi()..storeContest(contestId);

      final response = await two.ownerApi.send(
        'POST',
        '/contests/import',
        body: archiveBody(ownerId: two.owner.value),
      );

      expect(response.statusCode, 409);
      expect((await two.ownerApi.errorOf(response))['code'], 'contest_exists');
    });

    test('a partial page is refused before anything is written', () async {
      // Every export page repeats every table key, so this body would pass
      // validation with only the first page's rows, and
      // StubRepository.syncAcceptorStore is not stubbed — a 400 rather than
      // a 500 proves the refusal happens before the service and the store,
      // i.e. nothing is written.
      final response = await api.send(
        'POST',
        '/contests/import',
        body: {
          ...archiveBody(ownerId: api.principal.value),
          'next_page_token': 'continues-with-more-pages',
        },
      );

      expect(response.statusCode, 400);
      expect((await api.errorOf(response))['code'], 'invalid_request');
    });
  });
}
