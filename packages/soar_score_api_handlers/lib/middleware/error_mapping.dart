import 'dart:convert';

import 'package:logging/logging.dart';
import 'package:shelf/shelf.dart';
import 'package:soar_score_core/soar_score_core.dart';

import 'request_id.dart';
import 'request_limits.dart';

final _logger = Logger('Errors');

/// Builds the standard JSON error response:
/// `{"error": {"code", "message", "requestId"}}`, with [details] beside them.
Response errorResponse(
  int statusCode,
  String code,
  String message, {
  String? requestId,
  Map<String, Object?> details = const {},
}) => Response(
  statusCode,
  body: jsonEncode({
    'error': {
      'code': code,
      'message': message,
      'requestId': requestId,
      ...details,
    },
  }),
  headers: {'content-type': 'application/json; charset=utf-8'},
);

/// Flattens [text] to a single, bounded line for the log: control characters
/// (including newlines) become spaces and the result is cut off, so a message
/// can never forge an extra log line.
String _oneLine(String text) {
  const max = 500;
  final flat = text.replaceAll(RegExp(r'[\u0000-\u001F]'), ' ').trim();
  return flat.length <= max ? flat : flat.substring(0, max);
}

/// Logs one warning line for a handled error and answers with the JSON
/// error response.
///
/// The line carries the method and path without its query string, the status,
/// the error code and the request id, so an unexpected 400 or 404 leaves a
/// trace. Query strings and headers are left out, so secrets never reach the
/// log. The message is the exception's own text, not its stack, flattened to
/// one line and truncated so it cannot forge extra log lines. Stacks stay in
/// the log only for the unexpected 500 branch, which does not use this.
Response handledError(
  Request request,
  int statusCode,
  String code,
  String message, {
  Map<String, Object?> details = const {},
}) {
  final requestId = requestIdOf(request);
  _logger.warning(
    '$statusCode on ${request.method} /${request.url.path} '
    'code=$code request=$requestId message=${_oneLine(message)}',
  );
  return errorResponse(
    statusCode,
    code,
    message,
    requestId: requestId,
    details: details,
  );
}

/// [wait] in whole seconds for `retry-after`, rounded up, at least one.
int _retrySeconds(Duration wait) {
  final seconds = (wait.inMilliseconds / 1000).ceil();
  return seconds < 1 ? 1 : seconds;
}

/// Turns thrown errors and bare 404s into the standard JSON error body.
///
/// - `SyncRefusal`: its own status and code (426, 409, 403, 410)
/// - `AccountClaimError`: 409 with its code
/// - `ParticipantLinkError`: 409 `already_linked`, 404 `link_not_found`,
///   403 `profile_not_owned`
/// - `GliderScoreImportError`: its own status (503, 404, 415, 422) and code
/// - `PilotImportReviewChangedError`: 409 `import_review_changed`
/// - `StaleRevisionError`, `AlreadyStoredError`, `AlreadySupersededError`,
///   `ContestStateError`, `BackendOnlyError` (code `backend_only`): 409
/// - `TaskChangedError`: 409 `task_changed` with the `current_task_code`
/// - `InvitationAccessError`: 404 for a link, 401 for a guest session
/// - `ForbiddenError`: 403
/// - `EntityNotFoundError`: 404
/// - `ArgumentError`, `FormatException`, `ScoringValidationError`: 400
/// - `ContestBusyError`: 503 `contest_busy` with `retry-after`; nothing was
///   kept, so the request is safe to repeat as it is
/// - `PayloadTooLargeError`: 413; `TooManyRequestsError`: 429 with
///   `retry-after`
/// - an unmatched route: 404
/// - anything else: 500 with a generic message. The details go to the log
///   only, so a response never leaks a stack trace or SQL.
Middleware errorMappingMiddleware() =>
    (inner) => (request) async {
      try {
        final response = await inner(request);
        if (response.statusCode == 404 &&
            !(response.headers['content-type'] ?? '').contains('json')) {
          return handledError(request, 404, 'not_found', 'No such route.');
        }
        return response;
      } on HijackException {
        rethrow;
      } on PayloadTooLargeError catch (e) {
        return handledError(request, 413, 'payload_too_large', e.message);
      } on TooManyRequestsError catch (e) {
        return handledError(
          request,
          429,
          'rate_limited',
          'Too many requests; try again shortly.',
        ).change(headers: {'retry-after': '${e.retryAfter.inSeconds + 1}'});
      } on ContestBusyError catch (e) {
        // Say nothing of the database's own error: it is in the log only.
        return handledError(
          request,
          503,
          'contest_busy',
          'The contest is busy with another score write; try again shortly.',
        ).change(headers: {'retry-after': '${_retrySeconds(e.retryAfter)}'});
      } on EntityNotFoundError catch (e) {
        return handledError(request, 404, 'not_found', '$e');
      } on ForbiddenError catch (e) {
        return handledError(request, 403, e.code, e.message);
      } on InvitationAccessError catch (e) {
        return handledError(
          request,
          e.code == 'session_invalid' ? 401 : 404,
          e.code,
          e.message,
        );
      } on SyncRefusal catch (e) {
        return handledError(request, e.statusCode, e.code, e.message);
      } on ParticipantLinkError catch (e) {
        return handledError(
          request,
          switch (e.code) {
            'link_not_found' => 404,
            'profile_not_owned' => 403,
            // `already_linked`, and any later code: a refusal because of
            // what is stored.
            _ => 409,
          },
          e.code,
          e.message,
        );
      } on AccountClaimError catch (e) {
        return handledError(request, 409, e.code, e.message);
      } on GliderScoreImportError catch (e) {
        return handledError(request, e.statusCode, e.code, e.message);
      } on BackendOnlyError catch (e) {
        return handledError(request, 409, 'backend_only', '$e');
      } on TaskChangedError catch (e) {
        return handledError(
          request,
          409,
          e.code,
          e.message,
          details: {'current_task_code': e.currentTaskCode},
        );
      } on ContestStateError catch (e) {
        return handledError(request, 409, e.code, e.message);
      } on PilotImportReviewChangedError {
        // The ids of the changed participants are not sent: the director
        // reviews the list again.
        return handledError(
          request,
          409,
          'import_review_changed',
          'The participants changed after the import was reviewed; '
              'review it again.',
        );
      } on StaleRevisionError catch (e) {
        return handledError(request, 409, 'stale_revision', '$e');
      } on AlreadyStoredError catch (e) {
        return handledError(request, 409, 'already_stored', '$e');
      } on AlreadySupersededError catch (e) {
        return handledError(request, 409, 'already_superseded', '$e');
      } on ScoringValidationError catch (e) {
        return handledError(request, 400, 'invalid_request', '$e');
      } on ArgumentError catch (e) {
        return handledError(
          request,
          400,
          'invalid_request',
          e.message ?? e.toString(),
        );
      } on FormatException catch (e) {
        return handledError(request, 400, 'invalid_request', e.message);
      } catch (e, stack) {
        final requestId = requestIdOf(request);
        _logger.severe('Unhandled error (request $requestId)', e, stack);
        return errorResponse(
          500,
          'internal_error',
          'Something went wrong on the server.',
          requestId: requestId,
        );
      }
    };
