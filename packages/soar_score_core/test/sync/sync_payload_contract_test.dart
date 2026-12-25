import 'dart:io';

import 'package:soar_score_core/sync/sync_protocol.dart';
import 'package:test/test.dart';

/// Guards the rule that lets the service accept older apps (issue #90): the
/// accepted schema floor, `SyncProtocol.minSchemaVersion`, stays put only
/// while synced payloads change compatibly.
///
/// The files below define what crosses the wire: the enums, the entity models
/// (including the shipped system data), the entity catalog and the sync DTOs.
/// Their comment-stripped content is fingerprinted in
/// `sync_payload_contract.txt`. When this test fails, a file that defines a
/// synced payload changed, and someone has to decide which kind of change it
/// is before the fingerprint moves:
///
/// - **Additive** (a new optional field, a new row of system data, a new enum
///   value an older app never receives or can ignore, a new optional route
///   parameter): older apps keep working. Update the fingerprint and leave
///   `minSchemaVersion` alone.
/// - **Breaking** (a required field an older app does not send, a changed
///   meaning or rule, a new enum value an older app would reject, a new entity
///   type it would not parse): ship the Store build first, then raise
///   `SyncProtocol.minSchemaVersion` to the schema that introduces the change
///   in the same release, and update the fingerprint.
///
/// Refresh the fingerprint with
/// `UPDATE_SYNC_CONTRACT=1 dart test test/sync/sync_payload_contract_test.dart`.
/// The versions line records the floor the fingerprint was reviewed against,
/// so raising the floor without looking at it fails too. See
/// docs/releasing.md.
void main() {
  final coreDir = Directory.current.absolute;
  final packagesDir = coreDir.parent;
  final core = coreDir.path;
  final api = '${packagesDir.path}${Platform.pathSeparator}soar_score_api';
  final fingerprintFile = File('$core/test/sync/sync_payload_contract.txt');

  /// The files that define synced payloads, as repository-relative paths.
  List<File> contractFiles() {
    final files = <File>[];
    for (final dir in [
      Directory('$core/lib/enums'),
      Directory('$core/lib/models'),
      Directory('$core/lib/sync'),
      Directory('$api/lib/dto'),
    ]) {
      files.addAll(
        dir
            .listSync(recursive: true)
            .whereType<File>()
            .where(
              (f) => f.path.endsWith('.dart') && !f.path.endsWith('.g.dart'),
            ),
      );
    }
    files.add(File('$core/lib/services/sync/sync_entity_catalog.dart'));
    files.sort((a, b) => a.path.compareTo(b.path));
    return files;
  }

  /// The repository-relative path with forward slashes, whatever the host
  /// platform, so the committed fingerprint is the same everywhere.
  String posix(String path) => path.replaceAll(r'\', '/');
  final repoRoot = '${posix(packagesDir.parent.path)}/';

  String relative(File f) {
    final path = posix(f.path);
    return path.startsWith(repoRoot) ? path.substring(repoRoot.length) : path;
  }

  String normalized(String source) => source
      .replaceAll(RegExp(r'/\*[\s\S]*?\*/'), '')
      .replaceAll(RegExp(r'(^|\s)//.*$', multiLine: true), ' ')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();

  // FNV-1a, 64 bit, as an unsigned hex string: enough to notice a change.
  String hash(String text) {
    var h = BigInt.parse('cbf29ce484222325', radix: 16);
    final prime = BigInt.parse('100000001b3', radix: 16);
    final mask = (BigInt.one << 64) - BigInt.one;
    for (final unit in text.codeUnits) {
      h = ((h ^ BigInt.from(unit)) * prime) & mask;
    }
    return h.toRadixString(16).padLeft(16, '0');
  }

  Map<String, String> current() {
    final entries = <String, String>{
      'minSchemaVersion': '${SyncProtocol.minSchemaVersion}',
      'protocolVersion': '${SyncProtocol.protocolVersion}',
    };
    for (final f in contractFiles()) {
      entries[relative(f)] = hash(normalized(f.readAsStringSync()));
    }
    return entries;
  }

  String render(Map<String, String> entries) =>
      '${entries.entries.map((e) => '${e.key} ${e.value}').join('\n')}\n';

  Map<String, String> parse(String text) => {
    // The fingerprint file may be checked out with CRLF line endings on
    // Windows; normalize before splitting so recorded hashes carry no \r.
    for (final line
        in text
            .replaceAll('\r\n', '\n')
            .split('\n')
            .where((l) => l.trim().isNotEmpty))
      line.substring(0, line.lastIndexOf(' ')): line.substring(
        line.lastIndexOf(' ') + 1,
      ),
  };

  test('synced payload definitions match the reviewed fingerprint', () {
    final now = current();
    if (Platform.environment['UPDATE_SYNC_CONTRACT'] == '1') {
      fingerprintFile.writeAsStringSync(render(now));
      return;
    }
    final recorded = parse(fingerprintFile.readAsStringSync());

    final changed = <String>[
      for (final key in {...recorded.keys, ...now.keys})
        if (recorded[key] != now[key])
          '$key: ${recorded[key] ?? 'new'} -> ${now[key] ?? 'removed'}',
    ];
    expect(
      changed,
      isEmpty,
      reason:
          'A file that defines a synced payload changed. Decide whether the '
          'change is additive or breaking for apps already shipped, raise '
          'SyncProtocol.minSchemaVersion if it is breaking, then refresh the '
          'fingerprint (see this test\'s header and docs/releasing.md).',
    );
  });
}
