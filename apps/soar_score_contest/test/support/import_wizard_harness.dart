import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soar_score_contest/l10n/app_localization_delegates.dart';
import 'package:soar_score_contest/l10n/app_localizations.dart';
import 'package:soar_score_contest/pages/competition_import_page.dart';
import 'package:soar_score_contest/pages/pilot_import_page.dart';
import 'package:soar_score_contest/router.dart';
import 'package:soar_score_contest/services/competition_import/competition_import.dart';
import 'package:soar_score_contest/services/pilot_import/pilot_import.dart';
import 'package:soar_score_contest/widgets/contest_shell.dart';
import 'package:soar_score_contest/widgets/page_surface.dart';
import 'package:soar_score_contest/widgets/unsaved_changes_guard.dart';
import 'package:soar_score_core/soar_score_core.dart';
import 'package:soar_score_ui/soar_score_ui.dart';

import 'competition_import_fakes.dart';

Finder importKey(String key) => find.byKey(ValueKey(key));

/// The two GliderScore import wizards in the app's shell, with stand-ins for
/// the pages they leave to.
class ImportWizardHarness {
  ImportWizardHarness(
    this.tester, {
    required this.store,
    this.read,
    this.chosen = r'C:\gs\Contest.mdb',
  });

  final WidgetTester tester;
  final FakeCompetitionImportStore store;

  /// Reads the file; the snapshot of the fakes when not given.
  final Future<GliderScoreImportResult> Function(String path)? read;

  /// What the file chooser answers; null when the director cancels it.
  String? chosen;

  late final GoRouter router;

  String get location => router.routeInformationProvider.value.uri.path;

  Future<void> pump({
    bool pilotsOnly = false,
    Size size = const Size(1500, 1400),
    double textScale = 1,
    Brightness brightness = Brightness.light,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final guard = UnsavedChangesGuard();
    final files = GliderScoreFiles(choose: () async => chosen);
    final read = this.read ?? (_) async => competitionsSnapshot();
    Widget parent(String name) => Center(child: Text(name));
    router = GoRouter(
      initialLocation: pilotsOnly ? pilotImportPath : competitionImportPath,
      routes: [
        ShellRoute(
          builder: (context, state, child) =>
              ContestShell(state: state, child: child),
          routes: [
            GoRoute(path: homePath, builder: (_, _) => parent('Home content')),
            GoRoute(
              path: participantsPath,
              builder: (_, _) => parent('Participants content'),
            ),
            GoRoute(
              path: competitionImportPath,
              builder: (_, _) => PageSurface(
                child: CompetitionImportPage(
                  store: store,
                  guard: guard,
                  controller: CompetitionImportController(
                    store: store,
                    readFile: read,
                    files: files,
                    // The app maps on a background isolate; the tests in place.
                    mapFile: (result) async => mapGliderScoreFile(result),
                  ),
                ),
              ),
              onExit: (_, _) => guard.confirmLeave(),
            ),
            GoRoute(
              path: pilotImportPath,
              builder: (_, _) => PageSurface(
                child: PilotImportPage(
                  store: store,
                  guard: guard,
                  controller: PilotImportController(
                    store: store,
                    readFile: read,
                    files: files,
                  ),
                ),
              ),
              onExit: (_, _) => guard.confirmLeave(),
            ),
          ],
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      MaterialApp.router(
        debugShowCheckedModeBanner: false,
        theme: brightness == Brightness.light
            ? BrandTheme.light
            : BrandTheme.dark,
        localizationsDelegates: appLocalizationDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: router,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  /// Presses the control with [key], scrolled into view first.
  Future<void> tap(String key, {bool settle = true}) async {
    // A list below the fold is built only once it is scrolled to.
    if (importKey(key).evaluate().isEmpty) {
      await tester.dragUntilVisible(
        importKey(key),
        find.byType(CustomScrollView),
        const Offset(0, -150),
      );
    }
    await tester.ensureVisible(importKey(key));
    await tester.pump();
    await tester.tap(importKey(key));
    if (settle) {
      await tester.pumpAndSettle();
    } else {
      await tester.pump();
      await tester.pump();
    }
  }

  /// The footer's primary action.
  Future<void> next({bool settle = true}) =>
      tap('wizard-primary', settle: settle);

  /// Chooses the file and the competitions [numbers], up to the pilots.
  Future<void> toPilots(List<int> numbers) async {
    await next();
    for (final number in numbers) {
      await tap('competition-import-row-$number');
    }
    await next();
  }

  Future<void> toReview(List<int> numbers) async {
    await toPilots(numbers);
    await next();
  }
}
