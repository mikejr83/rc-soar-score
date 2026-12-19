import 'package:flutter/foundation.dart' show kReleaseMode;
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

/// The switch that makes a native app report another release to the service
/// (`SOAR_SCORE_ACT_AS_VERSION=0.2.0` in the environment, or
/// `--dart-define=SOAR_SCORE_ACT_AS_VERSION=0.2.0`), to try the client against
/// a specific API. Never honoured in a release build.
const String actAsVersionVariable = 'SOAR_SCORE_ACT_AS_VERSION';

const String _actAsVersionDefine = String.fromEnvironment(actAsVersionVariable);

/// Whether [baseUrl] is the developer's own machine, where the API is the
/// local development server and the version check has nothing to say.
bool isLocalApi(Uri baseUrl) =>
    const {'localhost', '127.0.0.1', '::1', '[::1]'}.contains(baseUrl.host);

/// The release number the app reports to the service at [baseUrl], or null for
/// none (no header, no startup check).
///
/// - [actAs] (see [actAsVersionVariable]) wins when it is a readable
///   `major.minor.patch`, even against a local API, so the update page can be
///   tried there. An unreadable value is logged and ignored.
/// - Otherwise a local API is not checked at all.
/// - Otherwise it is this build's own version, null when the platform cannot
///   say.
///
/// [environment], [define], [release] and [load] are replaced in tests.
Future<String?> resolveClientVersion({
  required Uri baseUrl,
  String? environment,
  String define = _actAsVersionDefine,
  bool release = kReleaseMode,
  Future<String> Function() load = _platformVersion,
}) async {
  final requested = (environment != null && environment.isNotEmpty)
      ? environment
      : define;
  if (!release && requested.isNotEmpty) {
    final version = ClientVersion.tryParse(requested);
    if (version != null) {
      _logger.info('Acting as app version $version ($actAsVersionVariable)');
      return version.toString();
    }
    _logger.warning(
      '$actAsVersionVariable "$requested" is not major.minor.patch; ignored',
    );
  }
  if (isLocalApi(baseUrl)) return null;
  return readClientVersion(load: load);
}
