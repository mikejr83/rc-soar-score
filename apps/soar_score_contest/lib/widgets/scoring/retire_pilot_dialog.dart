import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../../services/scoring/retire_impact.dart';
import '../api_error_text.dart';

/// Asks before a pilot is retired from a round on, or taken back, and names
/// what changes in the round counts. When the round chosen is at or before
/// the pilot's last entry, it names those entries and offers rule R's round
/// as the default; the director can still retire from the chosen round.
/// [apply] makes the change from a round; an error it throws is shown in the
/// dialog, which stays open. Returns the round applied, or null when the
/// director cancelled.
Future<int?> confirmRetirement(
  BuildContext context, {
  required RetireImpact impact,
  required Future<void> Function(int round) apply,
}) {
  return showDialog<int>(
    context: context,
    builder: (context) => _RetireDialog(impact: impact, apply: apply),
  );
}

class _RetireDialog extends StatefulWidget {
  const _RetireDialog({required this.impact, required this.apply});

  final RetireImpact impact;
  final Future<void> Function(int round) apply;

  @override
  State<_RetireDialog> createState() => _RetireDialogState();
}

class _RetireDialogState extends State<_RetireDialog> {
  bool _busy = false;
  String? _error;

  Future<void> _confirm(int round) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await widget.apply(round);
      if (mounted) Navigator.of(context).pop(round);
    } on Object catch (error) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = apiErrorText(error);
      });
    }
  }

  /// The round-count changes of [impact], or that there are none.
  List<Widget> _effects(AppLocalizations words, RetireImpact impact) {
    final lines = impact.changeLines;
    return [
      if (lines.isEmpty)
        Text(words.scoreRetireNoChanges)
      else
        for (final line in lines) Text(line),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    final impact = widget.impact;
    final reinstating = impact.reinstating;
    final alternative = impact.alternative;
    final suggested = impact.suggestedRound;
    return AlertDialog(
      key: const ValueKey('retire-dialog'),
      // A pilot with many entries lists them all: the content scrolls and the
      // buttons stay in view.
      scrollable: true,
      title: Text(
        reinstating
            ? words.scoreReinstateTitle(impact.pilot)
            : words.scoreRetireTitle(impact.pilot),
      ),
      content: SizedBox(
        width: 440,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (alternative == null) ...[
              Text(
                reinstating
                    ? words.scoreReinstateBody(impact.pilot, impact.fromRound)
                    : words.scoreRetireBody(impact.pilot, impact.fromRound),
              ),
              const SizedBox(height: 12),
              ..._effects(words, impact),
              if (impact.keptScores > 0) ...[
                const SizedBox(height: 8),
                Text(
                  words.scoreRetireKeptScores(
                    impact.keptScores,
                    impact.fromRound,
                  ),
                ),
              ],
            ],
            if (impact.stranded.isNotEmpty) ...[
              if (alternative == null) const SizedBox(height: 12),
              Text(
                words.scoreRetireStranded(impact.pilot, impact.fromRound),
                key: const ValueKey('retire-stranded'),
              ),
              for (final entry in impact.stranded)
                Text(
                  words.scoreRetireStrandedEntry(
                    entry.round,
                    entry.group,
                    entry.waiting ? 'waiting' : 'official',
                  ),
                ),
            ],
            if (alternative != null) ...[
              const SizedBox(height: 12),
              // What each choice does, so the recommended one is not judged
              // by the numbers of the other.
              Text(
                words.scoreRetireChoiceHeading(alternative.fromRound),
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              Text(words.scoreRetireStrandedHint(alternative.fromRound)),
              ..._effects(words, alternative),
              const SizedBox(height: 12),
              Text(
                words.scoreRetireChoiceHeading(impact.fromRound),
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              ..._effects(words, impact),
            ],
            if (_error != null) ...[
              const SizedBox(height: 12),
              Text(
                _error!,
                key: const ValueKey('retire-error'),
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          key: const ValueKey('retire-cancel'),
          onPressed: _busy ? null : () => Navigator.of(context).pop(),
          child: Text(AppLocalizations.of(context).cancelButton),
        ),
        if (suggested != null) ...[
          TextButton(
            key: const ValueKey('retire-confirm'),
            onPressed: _busy ? null : () => _confirm(impact.fromRound),
            child: Text(words.scoreRetireAnyway(impact.fromRound)),
          ),
          FilledButton(
            key: const ValueKey('retire-instead'),
            onPressed: _busy ? null : () => _confirm(suggested),
            child: Text(words.scoreRetireInstead(suggested)),
          ),
        ] else
          FilledButton(
            key: const ValueKey('retire-confirm'),
            onPressed: _busy ? null : () => _confirm(impact.fromRound),
            child: Text(
              reinstating
                  ? words.scoreReinstateButton
                  : words.scoreRetireButton,
            ),
          ),
      ],
    );
  }
}
