import 'package:flutter_test/flutter_test.dart';
import 'package:soar_score_contest/services/client_update/client_version_source.dart';

void main() {
  _resolveTests();

  test('a platform that cannot name the app does not stop startup', () async {
    final version = await readClientVersion(
      load: () async => throw StateError('no package metadata'),
    );

    expect(version, isNull);
    expect(clientVersionHeaders(version), isEmpty);
  });

  test('a known version is sent as the X-Client-Version header', () async {
    final version = await readClientVersion(load: () async => '0.2.0');

    expect(clientVersionHeaders(version), {'x-client-version': '0.2.0'});
  });

  test('an empty version counts as unknown', () async {
    expect(await readClientVersion(load: () async => ''), isNull);
  });
}

void _resolveTests() {
  final local = Uri.parse('http://localhost:8080');
  final hosted = Uri.parse('https://api.rcsoarscore.com');

  Future<String?> resolve(
    Uri url, {
    String? environment,
    String define = '',
    bool release = false,
    Future<String> Function()? load,
  }) => resolveClientVersion(
    baseUrl: url,
    environment: environment,
    define: define,
    release: release,
    load: load ?? () async => '0.1.0',
  );

  group('resolveClientVersion', () {
    test('a local API is not checked', () async {
      for (final url in [
        'http://localhost:8080',
        'http://127.0.0.1:8080',
        'http://[::1]:8080',
      ]) {
        expect(await resolve(Uri.parse(url)), isNull, reason: url);
      }
    });

    test('a hosted API gets the build version', () async {
      expect(await resolve(hosted), '0.1.0');
    });

    test('act-as wins, from the environment or the define', () async {
      expect(await resolve(hosted, environment: '0.2.0'), '0.2.0');
      expect(await resolve(hosted, define: 'v0.3.1-alpha.1'), '0.3.1');
      expect(
        await resolve(hosted, environment: '0.2.0', define: '0.9.0'),
        '0.2.0',
      );
    });

    test('act-as also applies to a local API', () async {
      expect(await resolve(local, environment: '0.2.0'), '0.2.0');
    });

    test('an unreadable act-as value is ignored', () async {
      expect(await resolve(hosted, environment: 'banana'), '0.1.0');
      expect(await resolve(local, environment: 'banana'), isNull);
    });

    test('a release build ignores act-as', () async {
      expect(
        await resolve(hosted, environment: '9.9.9', release: true),
        '0.1.0',
      );
    });

    test('an unreadable build version still gives none', () async {
      expect(
        await resolve(hosted, load: () async => throw StateError('x')),
        isNull,
      );
    });
  });
}
