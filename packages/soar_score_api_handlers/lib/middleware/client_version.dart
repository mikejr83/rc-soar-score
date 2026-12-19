import 'package:shelf/shelf.dart';
import 'package:soar_score_core/services/sync/sync_versions.dart';
import 'package:soar_score_core/sync/client_version.dart';

/// Refuses an app older than the service's minimum client version with
/// `426 client_too_old` (see [SyncVersions.requireClient]).
///
/// `GET sync/info` is exempt, so an app too old to continue can still read
/// what the service requires and say so. Apps that send no header, such as
/// the web apps, are never refused. Mount it inside the error mapping.
Middleware clientVersionMiddleware(SyncVersions versions) {
  if (versions.minClientVersion == null) return (inner) => inner;
  return (inner) => (request) {
    if (request.url.path != 'sync/info') {
      versions.requireClient(request.headers[ClientVersion.headerName]);
    }
    return inner(request);
  };
}
