import 'package:logging/logging.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:soar_score_core/soar_score_core.dart';

final _logger = Logger('ClientVersionSource');

Future<String> _platformVersion() async =>
    (await PackageInfo.fromPlatform()).version;

/// Reads this app's release number, or null when the platform cannot say.
///
/// Startup never depends on it: without a version the app sends no
/// `X-Client-Version` header and skips the update check, and offline work
/// carries on. [load] is replaced in tests.
Future<String?> readClientVersion({
  Future<String> Function() load = _platformVersion,
}) async {
  try {
    final version = await load();
    return version.isEmpty ? null : version;
  } on Object catch (error) {
    _logger.warning('App version unavailable: $error');
    return null;
  }
}

/// The headers that name [version] to the service, none when it is unknown.
Map<String, String> clientVersionHeaders(String? version) => {
  ClientVersion.headerName: ?version,
};
