import 'package:shelf/shelf.dart';
import 'package:soar_score_api_handlers/soar_score_api_handlers.dart';
import 'package:soar_score_core/soar_score_core.dart';
import 'package:test/test.dart';

import '../stubs/stub_contest_repository.dart';
import '../stubs/stub_repository.dart';
import 'handler_test_support.dart';

final _account = Id.parse('019c0000-0000-7000-8000-000000000001');

void main() {
  HandlerHarness harness({String? min, String? latest}) => HandlerHarness(
    _account,
    minClientVersion: min,
    latestClientVersion: latest,
  );

  test(
    'an app below the minimum is a 426 client_too_old on any route',
    () async {
      final api = harness(min: '0.2.0');

      final response = await api.send(
        'GET',
        '/ping',
        headers: {'x-client-version': '0.1.9'},
      );

      expect(response.statusCode, 426);
      expect((await api.errorOf(response))['code'], 'client_too_old');
    },
  );

  test('an app at or above the minimum, or with a pre-release suffix of it, '
      'passes', () async {
    final api = harness(min: '0.2.0');

    for (final version in ['0.2.0', '0.10.0', '1.0.0', '0.2.0-alpha.3']) {
      final response = await api.send(
        'GET',
        '/ping',
        headers: {'x-client-version': version},
      );
      expect(response.statusCode, 200, reason: version);
    }
  });

  test(
    'an app that sends no version, or one that cannot be read, passes',
    () async {
      final api = harness(min: '0.2.0');

      expect((await api.send('GET', '/ping')).statusCode, 200);
      expect(
        (await api.send(
          'GET',
          '/ping',
          headers: {'x-client-version': 'banana'},
        )).statusCode,
        200,
      );
    },
  );

  test('without a minimum nothing is refused', () async {
    final api = harness();

    final response = await api.send(
      'GET',
      '/ping',
      headers: {'x-client-version': '0.0.1'},
    );

    expect(response.statusCode, 200);
  });

  test('sync/info still answers an app below the minimum and reports both '
      'versions', () async {
    final api = harness(min: '0.2.0', latest: '0.3.1');

    final response = await api.send(
      'GET',
      '/sync/info',
      headers: {'x-client-version': '0.1.0'},
    );

    expect(response.statusCode, 200);
    final json = await api.json(response);
    expect(json['min_client_version'], '0.2.0');
    expect(json['latest_client_version'], '0.3.1');
  });

  test('sync/info leaves the versions out when none is configured', () async {
    final json = await harness().json(
      await harness().send('GET', '/sync/info'),
    );

    expect(json['min_client_version'], isNull);
    expect(json['latest_client_version'], isNull);
  });

  test('sync/info needs no sign-in, so an app can check before anyone signs '
      'in', () async {
    final handler = buildApiHandler(
      name: 'soar_score_server',
      displayName: 'Soar Score API Server',
      version: '0.1.0',
      repository: StubRepository(StubContestRepository()),
      minClientVersion: '0.2.0',
      authMiddleware: (_) =>
          (request) => Response(401, body: 'sign in'),
    );

    final info = await handler(
      Request('GET', Uri.parse('http://localhost/api/v1/sync/info')),
    );
    final other = await handler(
      Request('GET', Uri.parse('http://localhost/api/v1/ping')),
    );

    expect(info.statusCode, 200);
    expect(other.statusCode, 401);
  });

  test(
    'an app below the minimum is told to update before authentication runs',
    () async {
      var authCalls = 0;
      final handler = buildApiHandler(
        name: 'soar_score_server',
        displayName: 'Soar Score API Server',
        version: '0.1.0',
        repository: StubRepository(StubContestRepository()),
        minClientVersion: '0.2.0',
        authMiddleware: (_) => (request) {
          authCalls++;
          return Response(401, body: 'sign in');
        },
      );
      Future<Response> ask(String version) async => handler(
        Request(
          'GET',
          Uri.parse('http://localhost/api/v1/ping'),
          headers: {'x-client-version': version},
        ),
      );

      final old = await ask('0.1.0');
      expect(old.statusCode, 426);
      expect(authCalls, 0);

      final supported = await ask('0.2.0');
      expect(supported.statusCode, 401);
      expect(authCalls, 1);
    },
  );
}
