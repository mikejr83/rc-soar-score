import 'dart:convert';

import 'package:shelf/shelf.dart';

/// Fault injection for the end-to-end tests: after [arm], the next write (any
/// method but GET, HEAD and OPTIONS) answers 503 once, without reaching the
/// API. Every other request passes through.
///
/// The Windows counterpart of `POST /__e2e/fail-next-write` on the web E2E
/// server (`apps/soar_score_server/tool/e2e_server.dart`). It is armed in
/// process, so it adds no endpoint. The app installs it only when
/// `NativeBootstrap.e2eFaults` is true, which a release build cannot be.
class FailNextWrite {
  static const _reads = {'GET', 'HEAD', 'OPTIONS'};

  bool _armed = false;

  /// Makes the next write fail.
  void arm() => _armed = true;

  Handler middleware(Handler inner) => (request) {
    if (!_armed || _reads.contains(request.method)) return inner(request);
    _armed = false;
    return Response(
      503,
      headers: {'content-type': 'application/json; charset=utf-8'},
      body: jsonEncode({
        'error': {
          'code': 'unavailable',
          'message': 'The E2E build was told to fail this write.',
        },
      }),
    );
  };
}
