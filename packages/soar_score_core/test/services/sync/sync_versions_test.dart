import 'package:soar_score_core/errors/sync_refusal.dart';
import 'package:soar_score_core/services/sync/sync_versions.dart';
import 'package:test/test.dart';

void main() {
  const versions = SyncVersions(minSchemaVersion: 2, maxSchemaVersion: 3);

  Matcher refusal(String code, int status) => throwsA(
    isA<SyncRefusal>()
        .having((e) => e.code, 'code', code)
        .having((e) => e.statusCode, 'status', status),
  );

  test('versions inside the range pass', () {
    versions.require(
      protocolVersion: versions.protocolVersion,
      schemaVersion: 3,
    );
  });

  test('a protocol out of range is a 426', () {
    expect(
      () => versions.require(
        protocolVersion: versions.protocolVersion + 1,
        schemaVersion: 2,
      ),
      refusal('unsupported_protocol_version', 426),
    );
  });

  test('a schema below the minimum is a 426', () {
    expect(
      () => versions.require(
        protocolVersion: versions.protocolVersion,
        schemaVersion: 1,
      ),
      refusal('schema_too_old', 426),
    );
  });

  test('a schema above the maximum is a 409', () {
    expect(
      () => versions.require(
        protocolVersion: versions.protocolVersion,
        schemaVersion: 4,
      ),
      refusal('unsupported_protocol_version', 409),
    );
  });

  test('exactly accepts one schema version only', () {
    const one = SyncVersions.exactly(1);

    expect(one.minSchemaVersion, one.maxSchemaVersion);
  });

  group('exactly (the production wiring)', () {
    const service = SyncVersions.exactly(7);

    test('a schema below it is told to update with a 426', () {
      expect(
        () => service.require(protocolVersion: 1, schemaVersion: 6),
        refusal('schema_too_old', 426),
      );
    });

    test('a schema above it is told to wait with a 409', () {
      expect(
        () => service.require(protocolVersion: 1, schemaVersion: 8),
        refusal('unsupported_protocol_version', 409),
      );
    });

    test('its own schema passes', () {
      service.require(protocolVersion: 1, schemaVersion: 7);
    });
  });

  test('a protocol below the minimum is a 426', () {
    expect(
      () => versions.require(protocolVersion: 0, schemaVersion: 2),
      refusal('unsupported_protocol_version', 426),
    );
  });

  group('requireClient', () {
    const limited = SyncVersions.exactly(1, minClientVersion: '0.2.0');

    test('refuses an app below the minimum with a 426', () {
      expect(
        () => limited.requireClient('0.1.0'),
        refusal('client_too_old', 426),
      );
    });

    test(
      'lets through an app at the minimum, without a header or unreadable',
      () {
        limited.requireClient('0.2.0');
        limited.requireClient(null);
        limited.requireClient('banana');
      },
    );

    test('refuses nothing when no minimum is set', () {
      const SyncVersions.exactly(1).requireClient('0.0.1');
    });
  });
}
