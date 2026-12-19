import 'package:flutter_test/flutter_test.dart';
import 'package:soar_score_contest/services/client_update/client_version_source.dart';

void main() {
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
