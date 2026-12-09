import 'package:material_ui/material_ui.dart';

import '../data/self_score_repository.dart';
import '../data/self_score_scope.dart';
import '../l10n/app_localizations.dart';
import '../models/pilot_retirement.dart';

/// Shows what retiring does, from the server's rule, and retires the pilot on
/// confirmation. Resolves true when the pilot was retired by this dialog.
Future<bool> showRetirePilotDialog(BuildContext context) async {
  final retired = await showDialog<bool>(
    context: context,
    builder: (context) => const RetirePilotDialog(),
  );
  return retired ?? false;
}

/// The retire dialog. It loads the preview first, so the pilot sees the round
/// the retirement starts at before confirming.
class RetirePilotDialog extends StatefulWidget {
  const RetirePilotDialog({super.key});

  @override
  State<RetirePilotDialog> createState() => _RetirePilotDialogState();
}

class _RetirePilotDialogState extends State<RetirePilotDialog> {
  PilotRetirement? _preview;
  RetirementUnavailable? _refused;
  String? _error;
  bool _busy = true;
  bool _started = false;

  /// The retire request is out. The dialog cannot be dismissed meanwhile, so
  /// a success always reaches the page that opened it.
  bool _sending = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    _load();
  }

  Future<void> _load() async {
    final repository = context.repository;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final preview = await repository.retirementPreview();
      if (!mounted) return;
      setState(() {
        _preview = preview;
        _busy = false;
      });
    } on SelfScoreLoadException catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error.message;
        _busy = false;
      });
    }
  }

  Future<void> _confirm() async {
    final repository = context.repository;
    final navigator = Navigator.of(context);
    setState(() {
      _busy = true;
      _sending = true;
      _error = null;
    });
    try {
      await repository.retire();
      // Let the route pop, whatever dismissed it before.
      _sending = false;
      if (mounted) navigator.pop(true);
    } on RetirementRefusedException catch (error) {
      if (!mounted) return;
      setState(() {
        _refused = error.reason;
        _busy = false;
        _sending = false;
      });
    } on SelfScoreLoadException catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error.message;
        _busy = false;
        _sending = false;
      });
    }
  }

  String _reason(AppLocalizations l10n, RetirementUnavailable reason) =>
      switch (reason) {
        RetirementUnavailable.scoringClosed => l10n.retireDialogClosed,
        RetirementUnavailable.notAvailable => l10n.retireDialogNotAvailable,
        RetirementUnavailable.noRoundsLeft => l10n.retireDialogNoRoundsLeft,
      };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final preview = _preview;
    final blocked = _refused ?? preview?.unavailable;
    final String? body;
    if (_error != null) {
      body = _error;
    } else if (blocked != null) {
      body = _reason(l10n, blocked);
    } else if (preview == null) {
      body = null;
    } else if (preview.retired) {
      body = l10n.retireDialogAlreadyRetired(preview.round);
    } else if (preview.startsAtFirstRound) {
      body = l10n.retireDialogBodyNoScores;
    } else {
      body = l10n.retireDialogBody(preview.round, preview.round - 1);
    }
    final canConfirm =
        preview != null &&
        blocked == null &&
        !preview.retired &&
        _error == null;
    return PopScope(
      // Neither the barrier nor the back button closes the dialog while the
      // request is out.
      canPop: !_sending,
      child: AlertDialog(
        title: Text(l10n.retireDialogTitle),
        content: body == null
            ? const SizedBox(
                height: 48,
                child: Center(child: CircularProgressIndicator()),
              )
            : Semantics(liveRegion: true, child: Text(body)),
        actions: [
          TextButton(
            onPressed: _busy ? null : () => Navigator.of(context).pop(false),
            child: Text(
              canConfirm || _error != null
                  ? l10n.retireDialogCancel
                  : l10n.retireDialogClose,
            ),
          ),
          if (_error != null)
            FilledButton(
              onPressed: _busy ? null : (preview == null ? _load : _confirm),
              child: Text(l10n.retireDialogTryAgain),
            )
          else if (canConfirm)
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: Theme.of(context).colorScheme.error,
                foregroundColor: Theme.of(context).colorScheme.onError,
              ),
              onPressed: _busy ? null : _confirm,
              child: Text(l10n.retireDialogConfirm),
            ),
        ],
      ),
    );
  }
}
