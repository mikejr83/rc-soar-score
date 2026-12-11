import 'package:material_ui/material_ui.dart';
import 'package:soar_score_ui/soar_score_ui.dart';

import '../l10n/app_localization_delegates.dart';
import '../l10n/app_localizations.dart';
import '../services/startup/startup_mode.dart';

/// The app shown while it starts, before the data layer is ready: the name,
/// a progress bar and one status line for the kind of start it is.
class StartupSplashApp extends StatelessWidget {
  const StartupSplashApp({super.key, required this.mode});

  final StartupMode mode;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Soar Score',
      theme: ContestAppTheme.lightTheme,
      darkTheme: ContestAppTheme.darkTheme,
      themeMode: ThemeMode.system,
      localizationsDelegates: appLocalizationDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      debugShowCheckedModeBanner: false,
      home: StartupSplashPage(mode: mode),
    );
  }
}

/// The screen shown inside [StartupSplashApp] while the app starts: the
/// lockup, a progress bar and the status line for the kind of start.
class StartupSplashPage extends StatelessWidget {
  const StartupSplashPage({super.key, required this.mode});

  final StartupMode mode;

  /// The lockup for the system's light or dark theme.
  static String logoAsset(Brightness brightness) =>
      brightness == Brightness.dark
      ? 'assets/brand/rc-soar-score-lockup-dark.png'
      : 'assets/brand/rc-soar-score-lockup-light.png';

  /// The status line for the kind of start [mode] is making.
  static String message(AppLocalizations l10n, StartupMode mode) =>
      switch (mode) {
        StartupMode.initializing => l10n.startupInitializing,
        StartupMode.starting => l10n.startupStarting,
        StartupMode.updating => l10n.startupUpdating,
      };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      key: const ValueKey('startup-splash'),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 360),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Image.asset(
                  logoAsset(theme.brightness),
                  key: const ValueKey('startup-splash-logo'),
                  height: 96,
                  semanticLabel: 'Soar Score',
                ),
                const SizedBox(height: 24),
                const LinearProgressIndicator(),
                const SizedBox(height: 16),
                Text(
                  message(l10n, mode),
                  key: const ValueKey('startup-splash-message'),
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyLarge,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
