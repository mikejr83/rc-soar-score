import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'package:soar_score_ui_storage/soar_score_ui_storage.dart';

import '../l10n/app_localizations.dart';
import '../services/welcome_notice/welcome_notice_key.dart';
import '../services/ui_account/ui_account.dart';

/// Covers [child] with the welcome message until the user ticks the
/// acknowledgement and continues. With a [store] the acknowledgement time is
/// remembered on this device and the message stays away for
/// [welcomeNoticeQuietPeriod], so a page reload (such as the sign-in redirect on
/// web) does not bring it back. Without a store it is kept for this run only.
///
/// [child] stays mounted underneath (the router keeps its place) but cannot
/// be reached by pointer, keyboard or screen reader while the message shows.
class WelcomeNoticeGate extends StatefulWidget {
  const WelcomeNoticeGate({
    super.key,
    required this.enabled,
    required this.child,
    this.store,
    this.now = DateTime.now,
  });

  /// Where the acknowledgement time is remembered; `null` keeps it in memory.
  final LocalUiStore? store;

  /// The current time; tests replace it.
  final DateTime Function() now;

  /// When `false` the message never shows (demo and E2E builds, tests).
  final bool enabled;

  final Widget child;

  @override
  State<WelcomeNoticeGate> createState() => _WelcomeNoticeGateState();
}

const Duration _clockSkew = Duration(minutes: 1);

class _WelcomeNoticeGateState extends State<WelcomeNoticeGate> {
  bool _acknowledged = false;
  late bool _loading = widget.enabled && widget.store != null;

  @override
  void initState() {
    super.initState();
    if (_loading) unawaited(_loadAcknowledgement());
  }

  /// Reads the stored time; until it arrives the app stays covered, so the
  /// message never flashes for someone who already acknowledged it. A failed
  /// read counts as never acknowledged.
  Future<void> _loadAcknowledgement() async {
    try {
      final at = await widget.store!.get(
        localUiAccountId,
        welcomeNoticeAcknowledgedKey,
      );
      if (!mounted) return;
      if (at != null) {
        final age = widget.now().difference(at);
        // A little negative age is clock jitter between two launches.
        _acknowledged = age >= -_clockSkew && age < welcomeNoticeQuietPeriod;
      }
    } catch (_) {
      // Show the message rather than leave the app covered.
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _acknowledge() {
    setState(() => _acknowledged = true);
    final store = widget.store;
    if (store != null) {
      unawaited(
        store.set(localUiAccountId, welcomeNoticeAcknowledgedKey, widget.now()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.enabled || _acknowledged) return widget.child;
    return Stack(
      fit: StackFit.expand,
      children: [
        ExcludeFocus(
          child: ExcludeSemantics(child: AbsorbPointer(child: widget.child)),
        ),
        const ModalBarrier(dismissible: false, color: Colors.black54),
        if (!_loading)
          FocusScope(
            autofocus: true,
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: _WelcomeNoticeCard(onContinue: _acknowledge),
              ),
            ),
          ),
      ],
    );
  }
}

class _WelcomeNoticeCard extends StatefulWidget {
  const _WelcomeNoticeCard({required this.onContinue});

  final VoidCallback onContinue;

  @override
  State<_WelcomeNoticeCard> createState() => _WelcomeNoticeCardState();
}

class _WelcomeNoticeCardState extends State<_WelcomeNoticeCard> {
  bool _understood = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Semantics(
      scopesRoute: true,
      explicitChildNodes: true,
      namesRoute: true,
      label: l10n.welcomeNoticeTitle,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: Material(
          elevation: 6,
          borderRadius: BorderRadius.circular(16),
          color: theme.colorScheme.surface,
          clipBehavior: Clip.antiAlias,
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Flexible(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.waving_hand_outlined,
                              color: theme.colorScheme.primary,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                l10n.welcomeNoticeTitle,
                                style: theme.textTheme.headlineSmall,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Text(l10n.welcomeNoticeIntro),
                        Padding(
                          padding: const EdgeInsets.only(top: 12),
                          child: Text(l10n.welcomeNoticeDisclaimer),
                        ),
                        const SizedBox(height: 8),
                        CheckboxListTile(
                          contentPadding: EdgeInsets.zero,
                          controlAffinity: ListTileControlAffinity.leading,
                          value: _understood,
                          onChanged: (v) =>
                              setState(() => _understood = v ?? false),
                          title: Text(l10n.welcomeNoticeAcknowledge),
                        ),
                        const SizedBox(height: 8),
                        Align(
                          alignment: Alignment.centerRight,
                          child: FilledButton(
                            onPressed: _understood ? widget.onContinue : null,
                            child: Text(l10n.welcomeNoticeContinue),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
