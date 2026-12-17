import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:soar_score_api/soar_score_api.dart' show ApiHttpError;
import 'package:soar_score_core/soar_score_core.dart';

import '../../l10n/app_localizations.dart';
import '../../services/api_failure.dart';
import '../../services/scoring/score_lock_target.dart';
import '../../services/scoring/scoring_controller.dart';
import '../../services/workspace/next_step/next_step_text.dart';
import '../api_error_text.dart';

/// Asks before a score, a group or a round is locked or unlocked (ticket
/// 151): names what the change covers, from a dry run, and takes an optional
/// note that only directors see.
///
/// Returns the outcome when the change was stored (also when its follow-up
/// failed and the director closed the dialog), or null when it was cancelled
/// or nothing changed.
Future<LockOutcome?> showScoreLockDialog(
  BuildContext context, {
  required ScoringController controller,
  required ScoreLockTarget target,
  String? groupName,
}) {
  return showDialog<LockOutcome>(
    context: context,
    // A tap outside must not drop the answer of a request in flight; Cancel
    // closes the dialog while nothing is pending.
    barrierDismissible: false,
    builder: (context) => ScoreLockDialog(
      controller: controller,
      target: target,
      groupName: groupName,
    ),
  );
}

class ScoreLockDialog extends StatefulWidget {
  const ScoreLockDialog({
    super.key,
    required this.controller,
    required this.target,
    this.groupName,
  });

  final ScoringController controller;
  final ScoreLockTarget target;

  /// The scoring page's name for the group ("B", or "A, Re-Flight 1"); the
  /// group's letter when null.
  final String? groupName;

  @override
  State<ScoreLockDialog> createState() => _ScoreLockDialogState();
}

class _ScoreLockDialogState extends State<ScoreLockDialog> {
  final _note = TextEditingController();

  /// What the dry run said; null while it is out or after it failed.
  LockOutcome? _preview;
  bool _loading = true;
  bool _busy = false;
  String? _error;

  /// The stored unlock whose follow-up failed: Try again sends it once more.
  LockOutcome? _followUpFailed;

  @override
  void initState() {
    super.initState();
    _read();
  }

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _read({bool keepError = false}) async {
    setState(() {
      _loading = true;
      if (!keepError) _error = null;
    });
    try {
      final outcome = await widget.controller.previewLock(widget.target);
      if (!mounted) return;
      setState(() {
        _preview = outcome;
        _loading = false;
      });
      // The target already has the requested state: another session changed
      // it, so the page behind the dialog is stale. Read it again; the
      // preview itself wrote nothing.
      if (!outcome.changed && _followUpFailed == null) {
        unawaited(widget.controller.refreshAfterSync());
      }
    } on Object catch (error) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = apiErrorText(error);
      });
    }
  }

  Future<void> _confirm() async {
    final preview = _preview;
    if (preview == null || _busy) return;
    final words = AppLocalizations.of(context);
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      var expectedRevision = preview.revision;
      var expectedCoverage = preview.coverage;
      if (_followUpFailed != null) {
        // A retry of a stored unlock first asks again what the unlock would
        // change. If it would change something, the target was locked again
        // meanwhile: that is a new decision, not a retry, so the dialog goes
        // back to asking.
        final fresh = await widget.controller.previewLock(widget.target);
        if (!mounted) return;
        if (fresh.changed) {
          setState(() {
            _busy = false;
            _followUpFailed = null;
            _preview = fresh;
            _error = words.scoreLockStale;
          });
          return;
        }
        expectedRevision = fresh.revision;
        expectedCoverage = null;
      }
      final outcome = await widget.controller.changeLock(
        widget.target,
        reason: _note.text,
        expectedRevision: expectedRevision,
        expectedCoverage: expectedCoverage,
      );
      if (!mounted) return;
      if (outcome.followUpFailed) {
        setState(() {
          _busy = false;
          _followUpFailed = outcome;
          _error = words.scoreLockFollowUpFailed;
        });
        return;
      }
      Navigator.of(context).pop(outcome);
    } on Object catch (error) {
      if (!mounted) return;
      final failure = ApiFailure.of(error);
      final coverage =
          error is ApiHttpError && error.error?.code == 'lock_coverage_changed';
      final changed = coverage || failure.kind == ApiFailureKind.conflict;
      setState(() {
        _busy = false;
        _error = coverage
            ? words.scoreLockCoverageChanged
            : failure.kind == ApiFailureKind.conflict
            ? words.scoreLockStale
            : (failure.message.isEmpty
                  ? words.scoreLockFailed
                  : failure.message);
        // Whatever changed meanwhile is read again, so the counts shown and
        // the next try name what is stored now.
        if (changed) _preview = null;
      });
      if (changed) await _read(keepError: true);
    }
  }

  String _title(AppLocalizations words) {
    final t = widget.target;
    final group = widget.groupName ?? NextStepText.group(t.group ?? 1);
    return switch ((t.scope, t.locks)) {
      (LockScope.score, true) => words.scoreLockTitleScore(t.pilot ?? ''),
      (LockScope.score, false) => words.scoreUnlockTitleScore(t.pilot ?? ''),
      (LockScope.group, true) => words.scoreLockTitleGroup(group, t.round),
      (LockScope.group, false) => words.scoreUnlockTitleGroup(group, t.round),
      (LockScope.round, true) => words.scoreLockTitleRound(t.round),
      (LockScope.round, false) => words.scoreUnlockTitleRound(t.round),
    };
  }

  String _body(AppLocalizations words, LockOutcome outcome) {
    final t = widget.target;
    final group = widget.groupName ?? NextStepText.group(t.group ?? 1);
    return switch ((t.scope, t.locks)) {
      (LockScope.score, true) => words.scoreLockBodyScore(t.round, group),
      (LockScope.score, false) => words.scoreUnlockBodyScore(t.round, group),
      (LockScope.group, true) => words.scoreLockBodyGroup(outcome.scores),
      (LockScope.group, false) => words.scoreUnlockBodyGroup(outcome.scores),
      (LockScope.round, true) => words.scoreLockBodyRound(
        outcome.groups,
        outcome.scores,
      ),
      (LockScope.round, false) => words.scoreUnlockBodyRound(
        outcome.groups,
        outcome.scores,
      ),
    };
  }

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final preview = _preview;
    final locks = widget.target.locks;
    final unchanged = preview != null && !preview.changed;
    final retrying = _followUpFailed != null;
    return PopScope(
      canPop: !_busy,
      child: AlertDialog(
        key: const ValueKey('score-lock-dialog'),
        scrollable: true,
        title: Text(_title(words)),
        content: SizedBox(
          width: 440,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (_loading)
                const Center(child: CircularProgressIndicator())
              else if (preview != null) ...[
                Text(
                  unchanged
                      ? words.scoreLockAlready(locks ? 'lock' : 'unlock')
                      : _body(words, preview),
                  key: const ValueKey('score-lock-body'),
                ),
                if (!unchanged && !retrying) ...[
                  const SizedBox(height: 16),
                  TextField(
                    key: const ValueKey('score-lock-note'),
                    controller: _note,
                    enabled: !_busy,
                    maxLength: 200,
                    decoration: InputDecoration(
                      labelText: words.scoreLockNoteLabel,
                      helperText: words.scoreLockNoteHelp,
                    ),
                  ),
                ],
              ],
              if (_error != null) ...[
                const SizedBox(height: 12),
                Text(
                  _error!,
                  key: const ValueKey('score-lock-error'),
                  style: TextStyle(color: scheme.error),
                ),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(
            key: const ValueKey('score-lock-cancel'),
            onPressed: _busy
                ? null
                : () => Navigator.of(context).pop(_followUpFailed),
            child: Text(retrying ? words.scoreLockClose : words.cancelButton),
          ),
          if (preview == null && !_loading && _error != null)
            FilledButton(
              key: const ValueKey('score-lock-retry-read'),
              onPressed: () => _read(),
              child: Text(words.scoreLockRetry),
            )
          else if (retrying)
            FilledButton(
              key: const ValueKey('score-lock-retry'),
              onPressed: _busy ? null : _confirm,
              child: Text(words.scoreLockRetry),
            )
          else
            FilledButton(
              key: const ValueKey('score-lock-confirm'),
              onPressed: _busy || _loading || preview == null || unchanged
                  ? null
                  : _confirm,
              child: Text(
                locks ? words.scoreLockConfirm : words.scoreUnlockConfirm,
              ),
            ),
        ],
      ),
    );
  }
}
