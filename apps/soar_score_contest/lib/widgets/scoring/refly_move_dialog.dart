import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:soar_score_api/soar_score_api.dart';
import 'package:soar_score_core/soar_score_core.dart';

import '../../l10n/app_localizations.dart';
import '../../services/api_failure.dart';
import '../../services/scoring/re_flight_repeat.dart';
import '../../services/scoring/scoring_page_data.dart';
import '../../services/scoring/scoring_row.dart';
import '../../services/workspace/next_step/next_step_text.dart';

/// How the move dialog ended after the contest may have changed.
class ReFlightMoveResult {
  const ReFlightMoveResult(this.reFlight);

  /// The stored re-flight, or null when no move is confirmed; the page then
  /// only reads the contest again.
  final ReFlight? reFlight;
}

/// Asks which group of [round] the pilot of [row] flies a re-flight in, and
/// moves them there. Null when nothing was attempted.
///
/// [onPending] says while a move waits for its answer, so the page can hold
/// still until then.
Future<ReFlightMoveResult?> showReFlightMoveDialog(
  BuildContext context, {
  required ApiClient client,
  required ScoringPageData data,
  required Round round,
  required ScoringRow row,
  required ValueChanged<bool> onPending,
}) => showDialog<ReFlightMoveResult>(
  context: context,
  barrierDismissible: false,
  builder: (context) => _ReFlightMoveDialog(
    client: client,
    data: data,
    round: round,
    row: row,
    onPending: onPending,
  ),
);

class _ReFlightMoveDialog extends StatefulWidget {
  const _ReFlightMoveDialog({
    required this.client,
    required this.data,
    required this.round,
    required this.row,
    required this.onPending,
  });

  final ApiClient client;
  final ScoringPageData data;
  final Round round;
  final ScoringRow row;
  final ValueChanged<bool> onPending;

  @override
  State<_ReFlightMoveDialog> createState() => _ReFlightMoveDialogState();
}

class _ReFlightMoveDialogState extends State<_ReFlightMoveDialog> {
  /// One id for the dialog's life, so a repeated Move cannot move twice.
  final Id _reFlightId = Id.create();

  /// The groups that can take the pilot, or null while they are read.
  List<ReFlightMoveTargetView>? _targets;
  bool _loadFailed = false;
  ReFlightMoveTargetView? _target;
  int? _lane;
  bool _moving = false;
  bool _attempted = false;
  ApiFailure? _failure;

  /// Set when the server holds a move from an earlier try, other than the one
  /// chosen now.
  bool _movedEarlier = false;

  /// That move, or null when it could not be read.
  ReFlight? _earlier;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    setState(() => _loadFailed = false);
    try {
      final all = await widget.client.reFlightMoveTargets(
        widget.data.contest.id,
        widget.row.id,
      );
      if (!mounted) return;
      final targets = [
        for (final target in all)
          if (target.fit != ReFlightMoveFit.blocked) target,
      ];
      setState(() {
        _targets = targets;
        _choose(
          targets.where((t) => t.fit == ReFlightMoveFit.open).firstOrNull ??
              targets.firstOrNull,
        );
      });
    } on Object {
      if (mounted) setState(() => _loadFailed = true);
    }
  }

  void _choose(ReFlightMoveTargetView? target) {
    _target = target;
    _lane = target?.freeLanes?.firstOrNull;
  }

  Future<void> _move() async {
    final target = _target!;
    final reason = AppLocalizations.of(context).reFlyMoveReason;
    final navigator = Navigator.of(context);
    setState(() {
      _moving = true;
      _attempted = true;
      _failure = null;
    });
    widget.onPending(true);
    try {
      final reFlight = await widget.client.reFlyMove(
        widget.data.contest.id,
        MoveReFlightRequest(
          id: _reFlightId,
          sourceAssignmentId: widget.row.id,
          targetGroup: target.group,
          lane: _lane,
          reason: reason,
          allowNotIdeal: target.fit == ReFlightMoveFit.notIdeal,
        ),
      );
      widget.onPending(false);
      if (mounted) navigator.pop(ReFlightMoveResult(reFlight));
    } on Object catch (error) {
      ReFlight? earlier;
      final repeat = createdByAnEarlierTry(error);
      if (repeat) earlier = await _storedMove();
      widget.onPending(false);
      if (!mounted) return;
      setState(() {
        _movedEarlier = repeat;
        _earlier = earlier;
        _moving = false;
        _failure = ApiFailure.of(error);
      });
    }
  }

  Future<ReFlight?> _storedMove() =>
      storedReFlight(widget.client, widget.data.contest.id, _reFlightId);

  Future<void> _findEarlier() async {
    setState(() => _moving = true);
    final found = await _storedMove();
    if (!mounted) return;
    setState(() {
      _moving = false;
      _earlier = found;
    });
  }

  void _close() =>
      Navigator.of(context)
          .pop(_attempted ? const ReFlightMoveResult(null) : null);

  /// Whether the server refused the move, so only reading again helps.
  bool get _refused => _failure != null && !_failure!.retryable;

  /// Why [target] is not ideal, or null when it is open.
  String? _why(AppLocalizations words, ReFlightMoveTargetView target) {
    if (target.fit != ReFlightMoveFit.notIdeal) return null;
    if (target.code == 'group_full') {
      return words.reFlyMoveFull(target.pilots, target.capacity);
    }
    final team = widget.row.pilot.teamId;
    final mates = [
      for (final other in widget.data.rowsOf(widget.round, target.group))
        if (team != null && other.pilot.teamId == team) other.pilot.name,
    ];
    return words.reFlyMoveTeammate(mates.join(', '));
  }

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    final material = MaterialLocalizations.of(context);
    final targets = _targets;
    final canMove = targets != null && targets.isNotEmpty && !_refused;
    if (_movedEarlier) return _earlierMove(words);
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && !_moving) _close();
      },
      child: AlertDialog(
        key: const ValueKey('refly-move-dialog'),
        icon: const Icon(Icons.move_down),
        title: Text(words.reFlyMoveTitle),
        scrollable: true,
        content: SizedBox(width: 432, child: _content(words, targets)),
        actions: [
          if (_refused)
            FilledButton(
              key: const ValueKey('refly-move-reload'),
              onPressed: _close,
              child: Text(words.reFlyReload),
            )
          else
            TextButton(
              key: const ValueKey('refly-move-cancel'),
              onPressed: _moving ? null : _close,
              child: Text(
                targets != null && targets.isEmpty
                    ? material.closeButtonLabel
                    : material.cancelButtonLabel,
              ),
            ),
          if (canMove)
            FilledButton.icon(
              key: const ValueKey('refly-move-confirm'),
              onPressed: _moving ? null : _move,
              icon: _moving
                  ? const SizedBox.square(
                      dimension: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.move_down, size: 18),
              label: Text(
                _failure == null ? words.reFlyMoveConfirm : words.reFlyTryAgain,
              ),
            ),
        ],
      ),
    );
  }

  /// Says an earlier try moved the pilot, in place of the choices, which can
  /// no longer be saved. The group it chose is offered only once it has been
  /// read.
  Widget _earlierMove(AppLocalizations words) {
    final stored = _earlier;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && !_moving) _close();
      },
      child: AlertDialog(
        key: const ValueKey('refly-move-dialog'),
        icon: const Icon(Icons.move_down),
        title: Text(words.reFlyMoveEarlierTitle),
        scrollable: true,
        content: SizedBox(
          width: 432,
          child: Text(
            stored == null
                ? words.reFlyEarlierUnreadBody
                : words.reFlyEarlierBody,
          ),
        ),
        actions: [
          if (stored == null) ...[
            TextButton(
              key: const ValueKey('refly-move-close-created'),
              onPressed: _moving ? null : _close,
              child: Text(MaterialLocalizations.of(context).closeButtonLabel),
            ),
            FilledButton(
              key: const ValueKey('refly-move-find-created'),
              onPressed: _moving ? null : _findEarlier,
              child: _moving
                  ? SizedBox.square(
                      dimension: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        semanticsLabel: words.reFlyLoading,
                      ),
                    )
                  : Text(words.reFlyTryAgain),
            ),
          ] else
            FilledButton(
              key: const ValueKey('refly-move-open-created'),
              onPressed: () =>
                  Navigator.of(context).pop(ReFlightMoveResult(stored)),
              child: Text(words.reFlyEarlierOpen),
            ),
        ],
      ),
    );
  }

  Widget _content(
    AppLocalizations words,
    List<ReFlightMoveTargetView>? targets,
  ) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final name = widget.row.pilot.name;
    if (_loadFailed) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(words.reFlyMoveLoadFailed),
          const SizedBox(height: 8),
          OutlinedButton(
            key: const ValueKey('refly-move-retry-load'),
            onPressed: _load,
            child: Text(words.reFlyTryAgain),
          ),
        ],
      );
    }
    if (targets == null) {
      return Center(
        child: CircularProgressIndicator(
          semanticsLabel: words.reFlyMoveLoading,
        ),
      );
    }
    final target = _target;
    if (target == null) return Text(words.reFlyMoveNone(name));
    final why = _why(words, target);
    final lanes = target.freeLanes;
    final failure = _failure;
    final locked = _moving || _refused;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(words.reFlyMoveBody(name, widget.round.ordinal)),
        const SizedBox(height: 16),
        DropdownButtonFormField<int>(
          key: const ValueKey('refly-move-group'),
          initialValue: target.group,
          isExpanded: true,
          itemHeight: null,
          decoration: InputDecoration(
            border: const OutlineInputBorder(),
            labelText: words.reFlyMoveGroupLabel,
          ),
          selectedItemBuilder: (context) => [
            for (final option in targets) Text(_groupLabel(words, option)),
          ],
          items: [
            for (final option in targets)
              DropdownMenuItem<int>(
                key: ValueKey('refly-move-option-${option.group}'),
                value: option.group,
                child: _option(words, option),
              ),
          ],
          onChanged: locked
              ? null
              : (group) => setState(
                  () => _choose(targets.firstWhere((t) => t.group == group)),
                ),
        ),
        if (why != null) ...[
          const SizedBox(height: 4),
          Row(
            key: const ValueKey('refly-move-why'),
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.warning_amber, size: 16),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  words.reFlyMoveWhy(why),
                  style: theme.textTheme.bodySmall,
                ),
              ),
            ],
          ),
        ],
        const SizedBox(height: 4),
        Text(
          words.reFlyMoveHelp,
          style: theme.textTheme.bodySmall?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
        if (lanes != null) ...[
          const SizedBox(height: 16),
          DropdownButtonFormField<int>(
            // A new field per group: each has its own free lanes.
            key: ValueKey('refly-move-lane-${target.group}'),
            initialValue: _lane,
            isExpanded: true,
            decoration: InputDecoration(
              border: const OutlineInputBorder(),
              labelText: words.reFlyMoveLaneLabel,
            ),
            items: [
              for (final lane in lanes)
                DropdownMenuItem<int>(value: lane, child: Text('$lane')),
            ],
            onChanged: locked ? null : (lane) => setState(() => _lane = lane),
          ),
        ],
        if (failure != null) ...[
          const SizedBox(height: 16),
          Semantics(
            liveRegion: true,
            child: Container(
              key: const ValueKey('refly-move-failed'),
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
                      words.reFlyMoveFailedTitle,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    Text(
                      failure.retryable
                          ? words.reFlyUnreachableBody(failure.message)
                          : words.reFlyFailedBody(failure.sentence),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }

  String _groupLabel(AppLocalizations words, ReFlightMoveTargetView target) =>
      words.reFlyMoveGroupOption(NextStepText.group(target.group));

  Widget _option(AppLocalizations words, ReFlightMoveTargetView target) {
    final theme = Theme.of(context);
    final why = _why(words, target);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(_groupLabel(words, target)),
              if (why != null)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.warning_amber, size: 14),
                    const SizedBox(width: 4),
                    Text(
                      words.reFlyMoveNotIdeal,
                      style: theme.textTheme.labelSmall,
                    ),
                  ],
                ),
            ],
          ),
          Text(
            why == null
                ? words.reFlyMovePlaces(target.pilots, target.capacity)
                : words.reFlyMoveWhy(why),
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
