import 'package:material_ui/material_ui.dart';
import 'package:soar_score_api/soar_score_api.dart';
import 'package:url_launcher/url_launcher.dart';

import '../services/client_update/store_link.dart';

Future<bool> _openExternal(Uri uri) =>
    launchUrl(uri, mode: LaunchMode.externalApplication);

/// Shown before the app when the online service says this version is too old
/// ([ClientUpdateStatus.required]) or that a newer one exists
/// ([ClientUpdateStatus.available]).
///
/// Offline work never depends on the service, so both cases let the user go
/// on; an app that must update still cannot sync, publish or sign in until it
/// does (the sync status says so). Like the startup failure page it sits above
/// the app and its localizations, so its text is English.
class ClientUpdateGate extends StatefulWidget {
  const ClientUpdateGate({
    required this.status,
    required this.child,
    this.store,
    this.opener = _openExternal,
    super.key,
  });

  final ClientUpdateStatus status;

  /// The app, shown once the user goes on (or at once when [status] is
  /// [ClientUpdateStatus.current]).
  final Widget child;

  /// Opens the Store page; replaced in tests.
  final Future<bool> Function(Uri uri) opener;

  /// The Store page to open; this build's own by default.
  final Uri? store;

  @override
  State<ClientUpdateGate> createState() => _ClientUpdateGateState();
}

class _ClientUpdateGateState extends State<ClientUpdateGate> {
  late bool _dismissed = widget.status == ClientUpdateStatus.current;

  @override
  Widget build(BuildContext context) {
    if (_dismissed) return widget.child;
    return ClientUpdatePage(
      required: widget.status == ClientUpdateStatus.required,
      store: widget.store ?? storeUri(),
      opener: widget.opener,
      onContinue: () => setState(() => _dismissed = true),
    );
  }
}

/// The page itself, in an app of its own so it can stand before the real one.
class ClientUpdatePage extends StatelessWidget {
  const ClientUpdatePage({
    required this.required,
    required this.store,
    required this.opener,
    required this.onContinue,
    super.key,
  });

  /// Whether the app cannot use the service until it is updated.
  final bool required;
  final Uri store;
  final Future<bool> Function(Uri uri) opener;
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'RC Soar Score',
      theme: ThemeData(useMaterial3: true),
      home: Builder(builder: _page),
    );
  }

  Widget _page(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      // Scrolls, so a short window or a large text size never pushes the
      // buttons out of reach (Continue offline is the way to local contests).
      body: LayoutBuilder(
        builder: (context, viewport) => SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: viewport.maxHeight),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.system_update_alt,
                        size: 40,
                        color: required
                            ? theme.colorScheme.error
                            : theme.colorScheme.primary,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        required ? 'Update required' : 'Update available',
                        style: theme.textTheme.headlineSmall,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        required
                            ? 'This version of RC Soar Score can no longer work with '
                                  'the online service. Update the app from the '
                                  'Microsoft Store to sync, publish and sign in. '
                                  'Your contests stay on this computer, and you can '
                                  'keep working offline until you update.'
                            : 'A newer version of RC Soar Score is available in the '
                                  'Microsoft Store.',
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 24),
                      Wrap(
                        spacing: 12,
                        runSpacing: 12,
                        alignment: WrapAlignment.center,
                        children: [
                          FilledButton.icon(
                            key: const ValueKey('client-update-store'),
                            onPressed: () => _openStore(context),
                            icon: const Icon(Icons.open_in_new),
                            label: const Text('Open Microsoft Store'),
                          ),
                          OutlinedButton(
                            key: const ValueKey('client-update-continue'),
                            onPressed: onContinue,
                            child: Text(
                              required ? 'Continue offline' : 'Not now',
                            ),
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
    );
  }

  Future<void> _openStore(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    var opened = false;
    try {
      opened = await opener(store);
    } on Object {
      opened = false;
    }
    if (!opened) {
      messenger.showSnackBar(
        const SnackBar(
          content: Text(
            'Could not open the Microsoft Store. Open it and search for '
            'RC Soar Score.',
          ),
        ),
      );
    }
  }
}
