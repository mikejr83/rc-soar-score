import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:soar_score_core/soar_score_core.dart';

import '../../l10n/app_localizations.dart';
import '../../services/sync/conflict_answer.dart';
import '../../services/sync/open_conflict.dart';
import '../../services/pilot_import/pilot_import.dart';
import 'payload_comparison.dart';
import 'pilot_link_review.dart';

/// Sends the director's decision: one of the two versions, or an edited one.
typedef ResolveConflict = Future<ConflictAnswer> Function(
  ConflictResolutionChoice choice,
  Map<String, Object?>? payload,
);

/// Shows both versions of a conflict and asks which to keep. The dialog closes
/// with the [ConflictAnswer] once the service accepted the decision. Otherwise it stays open
/// and says why.
class ConflictResolveDialog extends StatefulWidget {
  const ConflictResolveDialog({
    super.key,
    required this.conflict,
    required this.onResolve,
  });

  final OpenConflict conflict;
  final ResolveConflict onResolve;

  @override
  State<ConflictResolveDialog> createState() => _ConflictResolveDialogState();
}

class _ConflictResolveDialogState extends State<ConflictResolveDialog> {
  late final TextEditingController _edit;
  bool _editing = false;
  bool _sending = false;
  String? _error;
  String? _picked;
  late final Future<List<ParticipantProfile>> _participants;

  bool get _isLinkReview => widget.conflict.entityType == 'PilotImportLink';
  bool get _isDiscardedScoreWrite =>
      widget.conflict.reasonCode == SyncReasonCode.staleSource.code &&
      const {
        'ScoreAttempt',
        'OfficialScore',
        'ScorePlaceholder',
      }.contains(widget.conflict.entityType);

  @override
  void initState() {
    super.initState();
    _participants =
        PilotImportStore.current?.existing() ??
        Future.value(const <ParticipantProfile>[]);
    final start =
        widget.conflict.acceptedPayload ??
        widget.conflict.competingPayload ??
        const <String, Object?>{};
    _edit = TextEditingController(
      text: const JsonEncoder.withIndent('  ').convert(start),
    );
  }

  @override
  void dispose() {
    _edit.dispose();
    super.dispose();
  }

  Future<void> _send(
    ConflictResolutionChoice choice, {
    Map<String, Object?>? payload,
  }) async {
    setState(() {
      _sending = true;
      _error = null;
    });
    final answer = await widget.onResolve(choice, payload);
    if (!mounted) return;
    if (_isLinkReview &&
        choice == ConflictResolutionChoice.merged &&
        answer.refusal != null) {
      // The participant picked is gone or no longer valid: pick another.
      setState(() {
        _sending = false;
        _error = AppLocalizations.of(context).pilotLinkReviewPickRefused;
      });
      return;
    }
    if (answer.resolved || (_isLinkReview && answer.refusal != null)) {
      // A refused link review was replaced while it was open: the page loads
      // the new comparison and the director decides again.
      Navigator.of(context).pop(answer);
      return;
    }
    final problem = answer.problem;
    setState(() {
      _sending = false;
      _error = problem == null
          ? answer.refusal
          : '${problem.label}. ${problem.explanation}';
    });
  }

  void _sendEdited() {
    final Object? decoded;
    try {
      decoded = jsonDecode(_edit.text);
    } on FormatException catch (e) {
      setState(
        () => _error = 'The edited value is not valid JSON: ${e.message}',
      );
      return;
    }
    if (decoded is! Map<String, Object?>) {
      setState(() => _error = 'The edited value must be a JSON object.');
      return;
    }
    _send(ConflictResolutionChoice.merged, payload: decoded);
  }

  /// Lets the director link the pilot to a participant of their own choosing.
  Widget _picker(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return FutureBuilder<List<ParticipantProfile>>(
      future: _participants,
      builder: (context, snapshot) => Row(
        children: [
          Expanded(
            child: DropdownButtonFormField<String>(
              key: const ValueKey('conflict-pick-participant'),
              isExpanded: true,
              initialValue: _picked,
              decoration: InputDecoration(labelText: l10n.pilotLinkReviewPick),
              items: [
                for (final p in snapshot.data ?? const <ParticipantProfile>[])
                  DropdownMenuItem(
                    value: p.id.value,
                    child: Text('${p.firstName} ${p.lastName}'),
                  ),
              ],
              onChanged: _sending ? null : (v) => setState(() => _picked = v),
            ),
          ),
          const SizedBox(width: 8),
          OutlinedButton(
            key: const ValueKey('conflict-use-picked'),
            onPressed: _sending || _picked == null
                ? null
                : () => _send(
                    ConflictResolutionChoice.merged,
                    payload: {'participant_profile_id': _picked},
                  ),
            child: Text(l10n.pilotLinkReviewUsePicked),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final conflict = widget.conflict;
    return AlertDialog(
      key: const ValueKey('conflict-dialog'),
      title: Text(
        _isLinkReview
            ? l10n.shellNavAccountSync
            : l10n.syncResolveTitle(conflict.entityType),
      ),
      content: SizedBox(
        width: 640,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(conflict.explanation),
              if (_isDiscardedScoreWrite) ...[
                const SizedBox(height: 12),
                Text(l10n.discardedScoreWriteExplanation),
              ],
              const SizedBox(height: 12),
              if (_editing) ...[
                Text(
                  'Edit the value to keep. It replaces both versions.',
                  style: theme.textTheme.bodyMedium,
                ),
                const SizedBox(height: 8),
                TextField(
                  key: const ValueKey('conflict-edit-field'),
                  controller: _edit,
                  maxLines: 12,
                  style: const TextStyle(fontFamily: 'monospace'),
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                  ),
                ),
              ] else if (_isLinkReview)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    PilotLinkReview(
                      conflict: conflict,
                      participants: _participants,
                    ),
                    const SizedBox(height: 12),
                    _picker(context),
                  ],
                )
              else
                PayloadComparison(
                  acceptedLabel: 'Accepted by the service',
                  competingLabel: 'Competing change',
                  accepted: conflict.acceptedPayload,
                  competing: conflict.competingPayload,
                ),
              if (_error != null) ...[
                const SizedBox(height: 12),
                Text(
                  _error!,
                  key: const ValueKey('conflict-error'),
                  style: TextStyle(color: theme.colorScheme.error),
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          key: const ValueKey('conflict-close'),
          onPressed: _sending ? null : () => Navigator.of(context).pop(),
          child: Text(l10n.syncDecideLater),
        ),
        if (_editing) ...[
          TextButton(
            key: const ValueKey('conflict-edit-cancel'),
            onPressed: _sending ? null : () => setState(() => _editing = false),
            child: Text(l10n.syncBack),
          ),
          FilledButton(
            key: const ValueKey('conflict-edit-save'),
            onPressed: _sending ? null : _sendEdited,
            child: Text(l10n.syncKeepEdited),
          ),
        ] else ...[
          if (conflict.entityType != 'PilotImportLink' &&
              !_isDiscardedScoreWrite)
            OutlinedButton(
              key: const ValueKey('conflict-edit'),
              onPressed: _sending
                  ? null
                  : () => setState(() => _editing = true),
              child: Text(l10n.syncEdit),
            ),
          if (!_isDiscardedScoreWrite)
            OutlinedButton(
              key: const ValueKey('conflict-take-competing'),
              onPressed: _sending
                  ? null
                  : () => _send(ConflictResolutionChoice.tookCompeting),
              child: _isLinkReview
                  ? _LinkChoiceLabel(
                      participants: _participants,
                      payload: conflict.competingPayload,
                      label: l10n.pilotLinkReviewUse,
                    )
                  : Text(l10n.syncUseCompeting),
            ),
          FilledButton(
            key: const ValueKey('conflict-keep-accepted'),
            onPressed: _sending
                ? null
                : () => _send(ConflictResolutionChoice.keptAccepted),
            child: _isLinkReview
                ? _LinkChoiceLabel(
                    participants: _participants,
                    payload: conflict.acceptedPayload,
                    label: l10n.pilotLinkReviewKeep,
                  )
                : Text(l10n.syncKeepAccepted),
          ),
        ],
      ],
    );
  }
}

/// A button label that names the participant of one link.
class _LinkChoiceLabel extends StatelessWidget {
  const _LinkChoiceLabel({
    required this.participants,
    required this.payload,
    required this.label,
  });

  final Future<List<ParticipantProfile>> participants;
  final Map<String, Object?>? payload;
  final String Function(String name) label;

  @override
  Widget build(BuildContext context) => FutureBuilder<List<ParticipantProfile>>(
    future: participants,
    builder: (context, snapshot) {
      final id = PilotLinkReview.participantId(payload);
      for (final p in snapshot.data ?? const <ParticipantProfile>[]) {
        if (p.id.value == id) {
          return Text(label('${p.firstName} ${p.lastName}'));
        }
      }
      return Text(
        label(AppLocalizations.of(context).pilotLinkReviewNoParticipant),
      );
    },
  );
}
