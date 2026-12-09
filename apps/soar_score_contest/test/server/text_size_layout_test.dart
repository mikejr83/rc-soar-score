import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soar_score_api/soar_score_api.dart';
import 'package:soar_score_contest/api_client_provider.dart';
import 'package:soar_score_contest/l10n/app_localization_delegates.dart';
import 'package:soar_score_contest/l10n/app_localizations.dart';
import 'package:soar_score_contest/app.dart';
import 'package:soar_score_contest/pages/contest/matrix_page.dart';
import 'package:soar_score_contest/router.dart';
import 'package:soar_score_contest/server/embedded_server.dart';
import 'package:soar_score_contest/services/reports/report_kind.dart';
import 'package:soar_score_contest/services/text_size/preferred_text_scaler.dart';
import 'package:soar_score_contest/services/text_size/text_size.dart';
import 'package:soar_score_contest/services/text_size/text_size_controller.dart';
import 'package:soar_score_core/soar_score_core.dart' show Id;
import 'package:soar_score_ui_storage/soar_score_ui_storage.dart';

import '../support/embedded_matrix_support.dart';
import '../support/fake_bootstrap.dart';

/// `FakeBootstrap` that talks to a real embedded server, so the contest pages
/// have a contest, pilots and a drawn matrix to lay out.
class _EmbeddedBootstrap extends FakeBootstrap {
  _EmbeddedBootstrap(super.store, this.client);

  final ApiClient client;

  @override
  ApiClient get apiClient => client;

  @override
  ApiClient get remoteApiClient => client;

  @override
  Future<void> close() async {}
}

/// Every key page of the contest app at each text size and width: nothing
/// overflows or throws. Network calls are real, so the test lets real time
/// pass between frames.
void main() {
  testWidgets('key pages lay out at every text size', (tester) async {
    // The test binding blocks real HTTP; this test talks to a loopback server.
    HttpOverrides.global = null;
    addTearDown(tester.view.reset);
    tester.view.devicePixelRatio = 1;

    final tempDir = Directory.systemTemp.createTempSync('soar_score_text');
    addTearDown(() => tempDir.deleteSync(recursive: true));

    final failures = <String>[];
    final reported = <String>[];
    final original = FlutterError.onError;
    FlutterError.onError = (details) {
      final what = details.exceptionAsString().split('\n').first;
      final widget = details
          .toString()
          .split('\n')
          .where((l) => l.contains('file:///') && !l.contains('/test/'))
          .take(2)
          .join(' ');
      reported.add('$what $widget'.trim());
      original!(details);
    };

    await tester.runAsync(() async {
      final server = await startEmbeddedServer(
        '${tempDir.path}${Platform.pathSeparator}soar_score.db',
      );
      final client = ApiClient(
        baseUrl: server.baseUrl,
        tokenProvider: () async => server.secret,
      );
      addTearDown(() async {
        client.close();
        await server.close();
      });
      final contestId = await seedMatrixContest(client);
      await client.drawMatrix(
        contestId,
        DrawMatrixRequest(
          id: Id.create(),
          rounds: 4,
          groupsPerRound: 3,
          randomSeed: 42,
        ),
      );
      // The re-flight page opens only for a group that has flown, so it has a
      // contest of its own: the other pages keep one that has no scores.
      final flownId = await seedMatrixContest(client);
      final flown = await client.drawMatrix(
        flownId,
        DrawMatrixRequest(
          id: Id.create(),
          rounds: 1,
          groupsPerRound: 3,
          randomSeed: 42,
        ),
      );
      await client.enterScore(
        flownId,
        flown.assignments.firstWhere((a) => a.group == 1).id,
        const EnterScoreRequest(
          clientMutationId: 'layout-score',
          baseScoreRevision: 0,
          components: {
            'time_flown': 540,
            'launch_height': 45,
            'landing': 'points_50',
          },
        ),
      );
      final id = contestId.value;
      final routes = {
        'contests': homePath,
        'workspace': contestWorkspacePath(id),
        'publication': contestPublicationPath(id),
        'configuration': contestConfigurationPath(id),
        'configuration (scored)': contestConfigurationPath(flownId.value),
        'contest participants': contestParticipantsPath(id),
        'matrix': contestMatrixPath(id),
        'scoring': contestScoringPath(id, round: 1, group: 1),
        're-flight selection': contestReFlightPath(flownId.value, 1, 1),
        'drawn re-flight': contestReFlightDrawPath(
          flownId.value,
          1,
          1,
          pilot: flown.assignments
              .firstWhere((a) => a.group == 1)
              .contestParticipationId
              .value,
        ),
        'reports': contestReportsPath(id),
        'pilot scoring cards': contestReportPath(id, ReportKind.cards),
        'sync': contestSyncPath(id),
        'account sync': accountSyncPath,
        'settings': settingsPath,
        'participants': participantsPath,
        'roles': rolesPath,
        'landings': landingsPath,
        'new contest': newContestPath,
      };

      // Phone width is the matrix layout alone: the rest needs a tablet.
      for (final (width, height) in [
        (1280.0, 900.0),
        (800.0, 900.0),
        (800.0, 600.0),
        (400.0, 900.0),
      ]) {
        for (final size in TextSize.values) {
          for (final MapEntry(key: name, value: path) in routes.entries) {
            if (width < 600 && name != 'matrix') continue;
            final phone = width < 600;
            tester.view.physicalSize = Size(width, height);
            final store = BackendLocalUiStore(MemoryLocalUiBackend());
            final controller = TextSizeController();
            await controller.setSize(size);
            await tester.pumpWidget(
              phone
                  ? ApiClientInherited(
                      client: client,
                      child: MaterialApp(
                        localizationsDelegates: appLocalizationDelegates,
                        supportedLocales: AppLocalizations.supportedLocales,
                        home: Scaffold(
                          body: MatrixPage(key: UniqueKey(), contestId: id),
                        ),
                        builder: (context, child) => MediaQuery(
                          data: MediaQuery.of(context).copyWith(
                            textScaler: PreferredTextScaler.of(
                              TextScaler.noScaling,
                              size,
                            ),
                          ),
                          child: child!,
                        ),
                      ),
                    )
                  : SoarScoreContestApp(
                      key: UniqueKey(),
                      bootstrap: _EmbeddedBootstrap(store, client),
                      routerInitialLocation: path,
                      textSizeController: controller,
                    ),
            );
            for (var i = 0; i < 20; i++) {
              await Future<void>.delayed(const Duration(milliseconds: 50));
              await tester.pump();
            }
            if (name == 're-flight selection') {
              expect(
                find.byKey(const ValueKey('refly-reason')),
                findsOneWidget,
                reason: 'The selection page must load before checking layout',
              );
            }
            if (name == 'drawn re-flight') {
              expect(
                find.byKey(const ValueKey('draw-random')),
                findsOneWidget,
                reason: 'The draw page must load before checking layout',
              );
            }
            if (name == 'publication') {
              expect(
                find.byKey(const ValueKey('publication-page-policy')),
                findsOneWidget,
                reason: 'Publication content must load before checking layout',
              );
            }
            // Flutter reports only the first exception to `takeException`,
            // so read each one from the error handler and name its widget.
            tester.takeException();
            for (final line in reported.toSet()) {
              failures.add(
                '$name at ${width.round()}x${height.round()} dp, '
                '${size.name}: $line',
              );
            }
            reported.clear();
            controller.dispose();
          }
        }
      }
    });

    expect(failures, isEmpty, reason: failures.join('\n'));
  }, timeout: const Timeout(Duration(minutes: 10)));
}
