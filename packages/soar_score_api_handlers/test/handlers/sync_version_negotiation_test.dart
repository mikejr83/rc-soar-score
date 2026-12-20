import 'package:soar_score_core/soar_score_core.dart';
import 'package:test/test.dart';

import 'handler_test_support.dart';

final _account = Id.parse('019c0000-0000-7000-8000-000000000001');
final _installation = Id.parse('019c0000-0000-7000-8000-00000000b001');

/// Characterization of how the handler stack negotiates versions today:
/// the service is wired to its database's schema version exactly, so any
/// other schema (older or newer) is refused before anything is processed.
/// Issue #90 tracks the change this locks; see
/// `reports/sync-83-investigation/agents/05-issue-90-compatibility.md`.
void main() {
  late HandlerHarness api;

  setUp(() => api = HandlerHarness(_account, schemaRevision: 7));

  Map<String, Object?> exchange({int protocol = 1, int schema = 7}) => {
    'protocol_version': protocol,
    'schema_version': schema,
    'installation_id': _installation.value,
    'scope': {'owner_account_id': _account.value},
    'last_acknowledged_sequence': 0,
    'mutations': <Object?>[],
  };

  test('info publishes the database schema version as its only range', () async {
    final response = await api.send('GET', '/sync/info');

    expect(response.statusCode, 200);
    final json = await api.json(response);
    expect(json['protocol_version'], 1);
    expect(json['min_protocol_version'], 1);
    expect(json['min_schema_version'], 7);
    expect(json['max_schema_version'], 7);
  });

  test('an older schema is told to update before syncing (426)', () async {
    // The installation is unknown, which would answer 403 once the versions
    // passed; the refusal must come first, before anything is processed.
    final response = await api.send(
      'POST',
      '/sync/exchange',
      body: exchange(schema: 6),
    );

    expect(response.statusCode, 426);
    expect(
      (await api.errorOf(response))['code'],
      'schema_too_old',
    );
  });

  test('a newer schema is told to wait (409)', () async {
    final response = await api.send(
      'POST',
      '/sync/exchange',
      body: exchange(schema: 8),
    );

    expect(response.statusCode, 409);
    expect(
      (await api.errorOf(response))['code'],
      'unsupported_protocol_version',
    );
  });

  test('a protocol below the supported range is a 426', () async {
    final response = await api.send(
      'POST',
      '/sync/exchange',
      body: exchange(protocol: 0),
    );

    expect(response.statusCode, 426);
    expect(
      (await api.errorOf(response))['code'],
      'unsupported_protocol_version',
    );
  });

  test('versions inside the range pass the negotiation gate', () async {
    // The stub repository has no sync acceptor store, so processing stops
    // after the gate; the point is that no version refusal comes back.
    final response = await api.send(
      'POST',
      '/sync/exchange',
      body: exchange(),
    );

    expect(response.statusCode, isNot(426));
    expect(response.statusCode, isNot(409));
  });
}