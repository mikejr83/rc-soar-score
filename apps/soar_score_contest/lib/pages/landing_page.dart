import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:soar_score_contest/l10n/app_localizations.dart';
import 'package:soar_score_core/soar_score_core.dart';
import 'package:soar_score_ui/soar_score_ui.dart';
import 'package:soar_score_contest/app_mode_provider.dart';
import 'package:soar_score_contest/auth/auth_session.dart';
import 'package:soar_score_contest/auth/auth_session_inherited.dart';
import 'package:soar_score_contest/auth/auth_config.dart';
import 'package:soar_score_contest/auth/e2e_mode.dart';
import 'package:soar_score_contest/auth/identity_provider_check.dart';
import 'package:soar_score_contest/connectivity_provider.dart';
import 'package:soar_score_contest/services/connectivity/app_connectivity.dart';
import 'package:soar_score_contest/widgets/connectivity_indicator.dart';
import 'package:url_launcher/url_launcher.dart';

import '../widgets/app_window_title.dart';
import '../widgets/not_wired_up_dialog.dart';

/// The signed-out start screen: the sign-in and continue-offline choice,
/// gated by the connectivity and identity-provider states. It has no app
/// shell — the shell is added only once a contest is selected.
class LandingPage extends StatefulWidget {
  const LandingPage({super.key, this.isWeb = kIsWeb, this.identityCheck});

  final bool isWeb;

  /// The identity-provider reachability check behind the loading and
  /// unavailable states. When `null` (the app's router) the page makes one
  /// for the platform's Auth0 tenant when a session is present. Provided in
  /// tests only.
  final IdentityProviderCheck? identityCheck;

  static const String title = 'RC Soar Score';

  @override
  State<LandingPage> createState() => _LandingPageState();
}

class _LandingPageState extends State<LandingPage> {
  /// The page's identity-provider check, present only while a session is
  /// inherited (bare tests pump the page without one and render exactly as
  /// before the states existed).
  IdentityProviderCheck? _check;

  bool _ownsCheck = false;

  AppConnectivity? _monitor;

  /// The monitor's last seen internet status, so only a transition to
  /// `available` re-probes (no flicker on flapping connections).
  ConnectivityStatus? _lastInternetStatus;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final session = authSessionOf(context);
    final monitor = appConnectivityOf(context);
    final previousMonitor = _monitor;
    _monitor = monitor;
    _lastInternetStatus = monitor?.internetStatus;
    if (previousMonitor != null && previousMonitor != monitor) {
      previousMonitor.removeListener(_onConnectivityChanged);
    }
    if (monitor != null && monitor != previousMonitor) {
      monitor.addListener(_onConnectivityChanged);
    }
    if (session == null) {
      _disposeCheck();
      return;
    }
    if (_check == null) {
      final injected = widget.identityCheck;
      _check =
          injected ??
          IdentityProviderCheck(
            tenantDomain: widget.isWeb
                ? Auth0Config.web().domain
                : Auth0Config.windows().domain,
            scriptedE2e: e2eSignedOutMode,
          );
      _ownsCheck = injected == null;
      _check?.check();
    }
  }

  void _onConnectivityChanged() {
    final monitor = _monitor;
    if (monitor == null) {
      return;
    }
    if (monitor.internetStatus == ConnectivityStatus.available &&
        _lastInternetStatus != ConnectivityStatus.available) {
      _lastInternetStatus = monitor.internetStatus;
      _check?.check();
    }
    _lastInternetStatus = monitor.internetStatus;
  }

  void _disposeCheck() {
    if (_ownsCheck) {
      _check?.dispose();
    }
    _check = null;
    _ownsCheck = false;
  }

  @override
  void dispose() {
    _monitor?.removeListener(_onConnectivityChanged);
    _disposeCheck();
    super.dispose();
  }

  /// Opens an external URL in a new tab. External navigation is visibly
  /// identified so it does not silently discard local work: the user
  /// confirms the navigation in a dialog before leaving.
  Future<void> _openExternalLink(
    BuildContext context,
    String url,
    String label,
  ) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      barrierDismissible: true,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.landingOpenExternalTitle),
        content: Text(l10n.landingOpenExternalContent(label)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.landingOpenExternalCancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.landingOpenExternalOpen),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) {
      return;
    }

    final uri = Uri.parse(url);
    final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!launched && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.landingOpenExternalFailed(label))),
      );
    }
  }

  /// Starts sign-in (or sign-up), showing the reason when it fails.
  Future<void> _signIn(
    BuildContext context,
    AuthSession session, {
    bool createAccount = false,
  }) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      await session.signIn(createAccount: createAccount);
    } on AuthException catch (error) {
      messenger.showSnackBar(SnackBar(content: Text(error.message)));
    }
  }

  Widget _authenticationArea(
    BuildContext context,
    AppConnectivity? monitor,
    AuthSession? session,
    IdentityProviderCheck? check,
  ) {
    if (session != null && session.isSignedIn) {
      return _signedInArea(session);
    }

    Widget buttons(bool internetAvailable, bool apiAvailable) {
      final l10n = AppLocalizations.of(context);
      final authUsable = internetAvailable && apiAvailable;
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (session?.endedReason != null) ...[
            Text(
              session!.endedReason!,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 12),
          ],
          FilledButton.icon(
            onPressed: authUsable
                ? () => session == null
                      ? showNotWiredUpDialog(context, l10n.landingSignIn)
                      : _signIn(context, session)
                : null,
            icon: const Icon(Icons.login),
            label: Text(l10n.landingSignIn),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: authUsable
                ? () => session == null
                      ? showNotWiredUpDialog(context, l10n.landingCreateAccount)
                      : _signIn(context, session, createAccount: true)
                : null,
            icon: const Icon(Icons.person_add_alt_1),
            label: Text(l10n.landingCreateAccount),
          ),
        ],
      );
    }

    final Widget normal = monitor == null
        ? buttons(false, false)
        : ListenableBuilder(
            listenable: monitor,
            builder: (context, _) => buttons(
              monitor.internetStatus == ConnectivityStatus.available,
              monitor.apiStatus == ConnectivityStatus.available,
            ),
          );

    if (check == null) {
      return normal;
    }

    return ListenableBuilder(
      listenable: check,
      builder: (context, _) {
        final l10n = AppLocalizations.of(context);
        final status = check.status;
        if (status == IdentityProviderStatus.checking) {
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircularProgressIndicator(),
              const SizedBox(height: 12),
              Text(l10n.landingCheckingSignIn),
            ],
          );
        }
        if (status == IdentityProviderStatus.unavailable) {
          final lastError = check.lastError;
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.cloud_off, size: 40),
              const SizedBox(height: 8),
              Text(
                l10n.landingSignInUnavailable,
                style: Theme.of(context).textTheme.titleMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 4),
              Text(
                l10n.landingSignInUnavailableDetail(
                  lastError ?? 'unknown error',
                ),
                style: Theme.of(context).textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: () => check.check(),
                icon: const Icon(Icons.refresh),
                label: Text(l10n.landingRetry),
              ),
            ],
          );
        }
        return normal;
      },
    );
  }

  Widget _signedInArea(AuthSession session) {
    final l10n = AppLocalizations.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (session.displayName != null) ...[
          Text(
            l10n.landingSignedInAs(session.displayName!),
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 12),
        ],
        FilledButton.icon(
          onPressed: () => context.pushNamed('home'),
          icon: const Icon(Icons.arrow_forward),
          label: Text(l10n.landingContinue),
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: session.signOut,
          icon: const Icon(Icons.logout),
          label: Text(l10n.landingSignOut),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final actionWidgets = List<Widget>.empty(growable: true);
    final monitor = _monitor;
    final session = authSessionOf(context);

    if (!kIsWeb && monitor != null) {
      // Indicators exist only when a bootstrap created the monitor (D5).
      // Internet first; hidden when the host cannot report connectivity at
      // all (decision D8).
      if (monitor.supportsConnectivity) {
        actionWidgets.add(ConnectivityIndicator.internet(monitor));
      }
      actionWidgets.add(ConnectivityIndicator.api(monitor));
    }

    return AppWindowTitle(
      title: LandingPage.title,
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          actions: actionWidgets,
        ),
        // Scrolls instead of overflowing on short or narrow windows and with
        // larger text; the content stays centered when it fits.
        body: LayoutBuilder(
          builder: (context, viewport) => SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: viewport.maxHeight),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 560),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 32,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // The lockup already carries the app name.
                        const BrandLogo(
                          variant: BrandLogoVariant.lockup,
                          height: 120,
                          semanticLabel: LandingPage.title,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          l10n.landingTagline,
                          style: Theme.of(context).textTheme.bodyLarge,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 32),
                        _authenticationArea(context, monitor, session, _check),
                        const SizedBox(height: 32),
                        if (!widget.isWeb) ...[
                          Text(
                            l10n.landingOfflineNote,
                            style: Theme.of(context).textTheme.bodyMedium,
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 16),
                        ],
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          alignment: WrapAlignment.center,
                          children: [
                            // `Continue offline` is available only in the offline
                            // (desktop) version of the app. The web build does not
                            // show it.
                            if (!widget.isWeb)
                              TextButton.icon(
                                onPressed: () {
                                  if (!kIsWeb) {
                                    appModeOf(context)?.enterOfflineMode();
                                  }
                                  context.pushNamed('home');
                                },
                                icon: const Icon(Icons.wifi_off, size: 16),
                                label: Text(l10n.landingContinueOffline),
                              ),
                            TextButton.icon(
                              onPressed: () => _openExternalLink(
                                context,
                                'https://rcsoarscore.com/docs',
                                l10n.landingHelp,
                              ),
                              icon: const Icon(Icons.open_in_new, size: 16),
                              label: Text(l10n.landingHelp),
                            ),
                            TextButton.icon(
                              onPressed: () => _openExternalLink(
                                context,
                                'https://rcsoarscore.com/results/contests',
                                l10n.landingPublicSite,
                              ),
                              icon: const Icon(Icons.open_in_new, size: 16),
                              label: Text(l10n.landingPublicSite),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
