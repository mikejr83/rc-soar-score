import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:soar_score_api/soar_score_api.dart';
import 'package:soar_score_core/soar_score_core.dart';

import '../../l10n/app_localizations.dart';
import '../../services/api_failure.dart';

/// Asks before cancelling [reFlight], and cancels it. [body] says what
/// disappears.
///
/// Returns true once it is cancelled, false when a try failed and the director
/// gave up, so the contest should be read again, and null when nothing was
/// tried. [onPending] says while the request waits for its answer.
Future<bool?> showReFlightCancelDialog(
  BuildContext context, {
  required ApiClient client,
  required ReFlight reFlight,
  required String body,
  required ValueChanged<bool> onPending,
}) => showDialog<bool>(
  context: context,
  barrierDismissible: false,
  builder: (context) => _CancelDialog(
    client: client,
    reFlight: reFlight,
    body: body,
    onPending: onPending,
  ),
);

class _CancelDialog extends StatefulWidget {
  const _CancelDialog({
    required this.client,
    required this.reFlight,
    required this.body,
    required this.onPending,
  });

  final ApiClient client;
  final ReFlight reFlight;
  final String body;
  final ValueChanged<bool> onPending;

  @override
  State<_CancelDialog> createState() => _CancelDialogState();
}

class _CancelDialogState extends State<_CancelDialog> {
  bool _pending = false;
  ApiFailure? _failure;

  /// Whether the server refused, so only reading the page again helps.
  bool get _refused => _failure != null && !_failure!.retryable;

  Future<void> _cancel() async {
    final reason = AppLocalizations.of(context).reFlyCancelReason;
    final navigator = Navigator.of(context);
    setState(() {
      _pending = true;
      _failure = null;
    });
    widget.onPending(true);
    try {
      // Cancelling twice changes nothing more, so a lost answer is safe to
      // ask for again.
      await widget.client.cancelReFlight(
        widget.reFlight.contestId,
        widget.reFlight.id,
        CancelReFlightRequest(reason: reason),
      );
      widget.onPending(false);
      if (mounted) navigator.pop(true);
    } on Object catch (error) {
      widget.onPending(false);
      if (!mounted) return;
      setState(() {
        _pending = false;
        _failure = ApiFailure.of(error);
      });
    }
  }

  void _keep() => Navigator.of(context).pop(_failure == null ? null : false);

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final failure = _failure;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && !_pending) _keep();
      },
      child: AlertDialog(
        key: const ValueKey('refly-cancel-dialog'),
        icon: const Icon(Icons.cancel_outlined),
        title: Text(words.reFlyCancelTitle),
        scrollable: true,
        content: SizedBox(
          width: 432,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(widget.body),
              if (failure != null) ...[
                const SizedBox(height: 16),
                Semantics(
                  liveRegion: true,
                  child: Container(
                    key: const ValueKey('refly-cancel-failed'),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: scheme.errorContainer,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: DefaultTextStyle.merge(
                      style: TextStyle(color: scheme.onErrorContainer),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            words.reFlyCancelFailedTitle,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          Text(
                            failure.retryable
                                ? words.reFlyUnreachableBody(failure.message)
                                : failure.sentence,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        actions: [
          if (_refused)
            FilledButton(
              key: const ValueKey('refly-cancel-reload'),
              onPressed: _keep,
              child: Text(words.reFlyReload),
            )
          else ...[
            TextButton(
              key: const ValueKey('refly-cancel-keep'),
              onPressed: _pending ? null : _keep,
              child: Text(words.reFlyCancelKeep),
            ),
            FilledButton(
              key: const ValueKey('refly-cancel-confirm'),
              onPressed: _pending ? null : () => unawaited(_cancel()),
              child: _pending
                  ? SizedBox.square(
                      dimension: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        semanticsLabel: words.reFlyCancelPending,
                      ),
                    )
                  : Text(
                      failure == null
                          ? words.reFlyCancelConfirm
                          : words.reFlyTryAgain,
                    ),
            ),
          ],
        ],
      ),
    );
  }
}
