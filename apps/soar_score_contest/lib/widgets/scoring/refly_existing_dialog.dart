import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:soar_score_api/soar_score_api.dart';
import 'package:soar_score_core/soar_score_core.dart';

import '../../l10n/app_localizations.dart';

/// Which way a pilot selected for a re-flight goes.
enum ReFlightRoute {
  /// Into a group of the round that has not flown.
  existingGroup,

  /// Into a group filled by a random draw.
  drawnGroup,
}

/// Asks whether the pilot of [assignmentId] re-flies in an existing group.
/// Goes straight to the draw when no group can take them. Null when dismissed.
Future<ReFlightRoute?> askReFlyExistingGroup(
  BuildContext context, {
  required ApiClient client,
  required Id contestId,
  required Id assignmentId,
}) => showDialog<ReFlightRoute>(
  context: context,
  builder: (context) => _ReFlyExistingDialog(
    client: client,
    contestId: contestId,
    assignmentId: assignmentId,
  ),
);

class _ReFlyExistingDialog extends StatefulWidget {
  const _ReFlyExistingDialog({
    required this.client,
    required this.contestId,
    required this.assignmentId,
  });

  final ApiClient client;
  final Id contestId;
  final Id assignmentId;

  @override
  State<_ReFlyExistingDialog> createState() => _ReFlyExistingDialogState();
}

class _ReFlyExistingDialogState extends State<_ReFlyExistingDialog> {
  /// Whether a group can take the pilot, or null while that is read.
  bool? _canMove;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    setState(() => _failed = false);
    try {
      final targets = await widget.client.reFlightMoveTargets(
        widget.contestId,
        widget.assignmentId,
      );
      // Dismissed while reading: the answer is not wanted any more.
      if (!mounted || !(ModalRoute.of(context)?.isCurrent ?? false)) return;
      if (targets.every((t) => t.fit == ReFlightMoveFit.blocked)) {
        Navigator.of(context).pop(ReFlightRoute.drawnGroup);
        return;
      }
      setState(() => _canMove = true);
    } on Object {
      if (mounted) setState(() => _failed = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    final ready = _canMove == true;
    return AlertDialog(
      key: const ValueKey('refly-existing-dialog'),
      icon: const Icon(Icons.swap_horiz),
      title: Text(words.reFlyExistingTitle),
      scrollable: true,
      content: SizedBox(
        width: 432,
        child: _failed
            ? Text(words.reFlyMoveLoadFailed)
            : ready
            ? Text(words.reFlyExistingBody)
            : Center(
                child: CircularProgressIndicator(
                  semanticsLabel: words.reFlyMoveLoading,
                ),
              ),
      ),
      actions: [
        TextButton(
          key: const ValueKey('refly-existing-cancel'),
          onPressed: () => Navigator.of(context).pop(),
          child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
        ),
        if (_failed)
          FilledButton(
            key: const ValueKey('refly-existing-retry'),
            onPressed: _load,
            child: Text(words.reFlyTryAgain),
          ),
        if (ready) ...[
          TextButton(
            key: const ValueKey('refly-existing-no'),
            onPressed: () =>
                Navigator.of(context).pop(ReFlightRoute.drawnGroup),
            child: Text(words.reFlyDialogNo),
          ),
          FilledButton(
            key: const ValueKey('refly-existing-yes'),
            onPressed: () =>
                Navigator.of(context).pop(ReFlightRoute.existingGroup),
            child: Text(words.reFlyDialogYes),
          ),
        ],
      ],
    );
  }
}
