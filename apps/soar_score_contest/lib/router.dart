import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:soar_score_api/soar_score_api.dart';
import 'package:soar_score_contest/widgets/page_surface.dart';
import 'package:soar_score_contest/pages/contest/participants_page.dart';
import 'package:soar_score_contest/pages/contest/report_viewer_page.dart';
import 'package:soar_score_contest/services/reports/viewer/report_printers.dart';
import 'package:soar_score_contest/pages/contest/reports_page.dart';
import 'package:soar_score_contest/pages/contest/sync_page.dart';
import 'package:soar_score_contest/pages/contest/re_flight_draw_page.dart';
import 'package:soar_score_contest/pages/contest/re_flight_page.dart';
import 'package:soar_score_contest/pages/contest/scoring_page.dart';

import 'app_mode_provider.dart';
import 'auth/auth_session.dart';
import 'auth/auth_session_inherited.dart';
import 'auth/identity_provider_check.dart';
import 'pages/competition_import_page.dart';
import 'pages/contest/configuration_page.dart';
import 'pages/contest/activity_page.dart';
import 'pages/contest/publication_page.dart';
import 'pages/contest/workspace_page.dart';
import 'pages/home_page.dart';
import 'pages/landing_editor_page.dart';
import 'pages/landings_page.dart';
import 'pages/landing_page.dart';
import 'pages/contest/matrix_page.dart';
import 'services/matrix/matrix_rounds_plan.dart';
import 'services/competition_import/competition_import.dart';
import 'services/pilot_import/pilot_import.dart';
import 'pages/new_contest_wizard_page.dart';
import 'pages/participant_editor_page.dart';
import 'pages/participants_page.dart';
import 'pages/pilot_import_page.dart';
import 'pages/roles_page.dart';
import 'services/reports/report_kind.dart';
import 'services/reports/viewer/report_view_params.dart';
import 'pages/settings_page.dart';
import 'services/workspace/workspace_control_target.dart';
import 'widgets/contest_shell.dart';
import 'widgets/unsaved_changes_guard.dart';

/// The contest-administration root path (the landing page).
const String landingPath = '/contest-administration';

/// The main page (contest selection). The user arrives here after signing in
/// or choosing offline mode, and the application shell wraps it and every
/// route below it.
const String homePath = '$landingPath/home';

/// The root of the per-contest routes. Every route below it belongs to one
/// selected contest, and the shell shows contest-scoped navigation there.
const String contestsPath = '$landingPath/contests';

/// The New Contest wizard. It sits below [contestsPath] but creates a
/// contest rather than belonging to one, so it stays in the system scope.
const String newContestPath = '$contestsPath/new';

/// The wizard that imports GliderScore competitions as contests.
const String competitionImportPath = '$contestsPath/import';

/// The director's participant list (system scope).
const String participantsPath = '$landingPath/participants';

/// The roles page (system scope).
const String rolesPath = '$landingPath/roles';

/// The roles page with its name dialog open, for the `New role` action.
const String newRolePath = '$rolesPath?new=1';

/// The account's own sync page (system scope): the decisions its devices
/// could not make, such as which participant a GliderScore pilot is linked to.
const String accountSyncPath = '$landingPath/account-sync';

/// The settings page (system scope), opened from the account control.
const String settingsPath = '$landingPath/settings';

/// The settings page inside the contest with [contestId], so opening
/// settings from a contest keeps the contest shell.
String contestSettingsPath(String contestId) =>
    '$contestsPath/$contestId/settings';

/// The landings page (system scope).
const String landingsPath = '$landingPath/landings';

/// The landing table form; a copy starts from the table passed as `extra`.
const String newLandingPath = '$landingsPath/new';

/// The participant editor in create mode.
const String newParticipantPath = '$participantsPath/new';

/// The wizard that imports the pilots of a GliderScore file.
const String pilotImportPath = '$participantsPath/import';

/// The participant editor for the profile with [participantId].
String participantPath(String participantId) =>
    '$participantsPath/$participantId';

/// The contest workspace for the contest with [contestId].
String contestWorkspacePath(String contestId) =>
    '$contestsPath/$contestId/workspace';

/// The workspace of the contest with [contestId], opened on [target]'s
/// control (`…/workspace#administration`).
String contestWorkspacePathFor(
  String contestId,
  WorkspaceControlTarget target,
) => '${contestWorkspacePath(contestId)}#${target.fragment}';

/// The configuration page of the contest with [contestId].
String contestConfigurationPath(String contestId) =>
    '$contestsPath/$contestId/configuration';

/// The participants page of the contest with [contestId].
String contestParticipantsPath(String contestId) =>
    '$contestsPath/$contestId/participants';

/// The scoring page of the contest with [contestId], opened at [round] (and
/// [group] within it) when given. The Scoring page reads both from the query.
String contestScoringPath(String contestId, {int? round, int? group}) {
  final base = '$contestsPath/$contestId/scoring';
  final query = [
    if (round != null) 'round=$round',
    if (round != null && group != null) 'group=$group',
  ];
  return query.isEmpty ? base : '$base?${query.join('&')}';
}

/// The Re-Flight Group Selection page for [group] of [round] of the contest
/// with [contestId].
String contestReFlightPath(String contestId, int round, int group) =>
    '$contestsPath/$contestId/scoring/re-flight?round=$round&group=$group';

/// The page that puts together a drawn re-flight group of round [round],
/// opened from [group], with the pilot of the participation [pilot] already
/// granted the re-flight.
String contestReFlightDrawPath(
  String contestId,
  int round,
  int group, {
  String? pilot,
}) =>
    '$contestsPath/$contestId/scoring/re-flight/draw'
    '?round=$round&group=$group${pilot == null ? '' : '&pilot=$pilot'}';

/// The reports page of the contest with [contestId].
String contestReportsPath(String contestId) =>
    '$contestsPath/$contestId/reports';

/// The viewer of one report of the contest with [contestId]. It sits outside
/// the shell and holds its filters and page setup in the query.
String contestReportPath(String contestId, ReportKind kind) =>
    '$contestsPath/$contestId/reports/${kind.key}';

/// The publication page of the contest with [contestId].
String contestPublicationPath(String contestId) =>
    '$contestsPath/$contestId/publication';

/// The activity page (the full audit list) of the contest with [contestId].
String contestActivityPath(String contestId) =>
    '$contestsPath/$contestId/activity';

/// The sync details page of the contest with [contestId].
String contestSyncPath(String contestId) => '$contestsPath/$contestId/sync';

/// The matrix page of the contest with [contestId].
String contestMatrixPath(String contestId, {MatrixIntent? intent}) =>
    '$contestsPath/$contestId/matrix'
    '${intent == null ? '' : '?action=${intent.query}'}';

/// The selected contest's id when [path] is a contest-scoped route, else
/// `null`. The New Contest wizard ([newContestPath]) and the GliderScore
/// import ([competitionImportPath]) are not contests.
String? contestIdFor(String path) {
  if (!path.startsWith('$contestsPath/') ||
      path == newContestPath ||
      path.startsWith('$newContestPath/') ||
      path == competitionImportPath) {
    return null;
  }
  final segments = path
      .substring(contestsPath.length)
      .split('/')
      .where((segment) => segment.isNotEmpty);
  return segments.isEmpty ? null : segments.first;
}

/// Builds the app router. [appMode], [auth] and [identityCheck] are test-only
/// seams; the app leaves them null.
GoRouter buildAppRouter({
  String initialLocation = landingPath,
  AppModeNotifier? appMode,
  AuthSession? auth,
  IdentityProviderCheck? identityCheck,
}) {
  // One editor is open at a time, so one guard serves both editor routes.
  final editorGuard = UnsavedChangesGuard();
  final wizardGuard = UnsavedChangesGuard();
  final importGuard = UnsavedChangesGuard();
  final configurationGuard = UnsavedChangesGuard();
  final matrixGuard = UnsavedChangesGuard();
  final scoringGuard = UnsavedChangesGuard();
  final reFlightGuard = UnsavedChangesGuard();
  final reFlightDrawGuard = UnsavedChangesGuard();
  final participantsGuard = UnsavedChangesGuard();
  return GoRouter(
    initialLocation: initialLocation,
    // Re-runs the guard when offline mode or the signed-in state changes.
    refreshListenable: Listenable.merge([if (!kIsWeb) ?appMode, ?auth]),
    redirect: (context, state) =>
        navigationGuard(context, state, appMode: appMode, auth: auth),
    routes: [
      // The landing page is a plain page outside the shell; the shell starts
      // once the user is using the application.
      GoRoute(
        path: landingPath,
        name: 'landing',
        builder: (context, state) => identityCheck == null
            ? const LandingPage()
            : LandingPage(identityCheck: identityCheck),
      ),
      // A report opens in its own tab or window, so it has no shell.
      GoRoute(
        path: '$contestsPath/:contestId/reports/:report',
        name: 'contestReport',
        builder: (context, state) {
          final key = state.pathParameters['report'];
          final inPlace = state.uri.queryParameters['back'] == '1';
          return ReportViewerPage(
            printer: ReportPrinters.current,
            contestId: state.pathParameters['contestId']!,
            report: ReportKind.values
                .where((kind) => kind.key == key)
                .firstOrNull,
            params: ReportViewParams.fromQuery(state.uri.queryParameters),
            openedInPlace: inPlace,
            // The URL follows the filters, so refreshing or copying the link
            // restores the view. A replace keeps the same page (and the viewer
            // state) and back-button history clean; on the web it also keeps
            // the address bar in step.
            onParams: (params) {
              if (!context.mounted) {
                // The page went away while params were settling; nothing to
                // point the URL at anymore.
                return;
              }
              final router = GoRouter.maybeOf(context);
              if (router == null) {
                return;
              }
              router.replace(
                Uri(
                  path: state.uri.path,
                  queryParameters: {
                    ...params.toQuery(),
                    if (inPlace) 'back': '1',
                  },
                ).toString(),
              );
            },
          );
        },
      ),
      ShellRoute(
        builder: (context, state, child) =>
            ContestShell(state: state, child: child),
        routes: [
          _shellRoute(
            path: homePath,
            name: 'home',
            builder: (context, state) => const HomePage(),
          ),
          _shellRoute(
            path: participantsPath,
            name: 'participants',
            builder: (context, state) => const ParticipantsPage(),
          ),
          _shellRoute(
            path: rolesPath,
            name: 'roles',
            builder: (context, state) => RolesPage(
              createRequested: state.uri.queryParameters['new'] == '1',
            ),
          ),
          _shellRoute(
            path: accountSyncPath,
            name: 'accountSync',
            builder: (context, state) => const AccountSyncPage(),
          ),
          _shellRoute(
            path: settingsPath,
            name: 'settings',
            builder: (context, state) => const SettingsPage(),
          ),
          _shellRoute(
            path: '$contestsPath/:contestId/settings',
            name: 'contestSettings',
            builder: (context, state) => const SettingsPage(),
          ),
          _shellRoute(
            path: landingsPath,
            name: 'landings',
            builder: (context, state) => const LandingsPage(),
          ),
          _shellRoute(
            path: newLandingPath,
            name: 'newLanding',
            builder: (context, state) => LandingEditorPage(
              source: state.extra is LandingTableView
                  ? state.extra as LandingTableView
                  : null,
              guard: editorGuard,
            ),
            onExit: (context, state) => editorGuard.confirmLeave(),
          ),
          _shellRoute(
            path: newParticipantPath,
            name: 'newParticipant',
            builder: (context, state) =>
                ParticipantEditorPage(guard: editorGuard),
            onExit: (context, state) => editorGuard.confirmLeave(),
          ),
          // A build without a GliderScore reader (the web) has no import.
          _shellRoute(
            path: pilotImportPath,
            name: 'pilotImport',
            redirect: (context, state) =>
                _gliderScorePilots == null ? participantsPath : null,
            builder: (context, state) => switch (_gliderScorePilots) {
              null => const SizedBox.shrink(),
              final store => PilotImportPage(store: store, guard: importGuard),
            },
            onExit: (context, state) => importGuard.confirmLeave(),
          ),
          _shellRoute(
            path: competitionImportPath,
            name: 'competitionImport',
            redirect: (context, state) =>
                CompetitionImportStore.current == null ? homePath : null,
            builder: (context, state) =>
                switch (CompetitionImportStore.current) {
                  null => const SizedBox.shrink(),
                  final store => CompetitionImportPage(
                    store: store,
                    guard: importGuard,
                  ),
                },
            onExit: (context, state) => importGuard.confirmLeave(),
          ),
          _shellRoute(
            path: '$participantsPath/:participantId',
            name: 'editParticipant',
            builder: (context, state) => ParticipantEditorPage(
              participantId: state.pathParameters['participantId'],
              guard: editorGuard,
            ),
            onExit: (context, state) => editorGuard.confirmLeave(),
          ),
          _shellRoute(
            path: newContestPath,
            name: 'newContest',
            builder: (context, state) =>
                NewContestWizardPage(guard: wizardGuard),
            onExit: (context, state) => wizardGuard.confirmLeave(),
          ),
          _shellRoute(
            path: '$contestsPath/:contestId/configuration',
            name: 'contestConfiguration',
            builder: (context, state) => ContestConfigurationPage(
              contestId: state.pathParameters['contestId']!,
              guard: configurationGuard,
            ),
            onExit: (context, state) => configurationGuard.confirmLeave(),
          ),
          _shellRoute(
            path: '$contestsPath/:contestId/matrix',
            name: 'contestMatrix',
            builder: (context, state) => MatrixPage(
              contestId: state.pathParameters['contestId']!,
              initialIntent: MatrixIntent.fromQuery(
                state.uri.queryParameters['action'],
              ),
              guard: matrixGuard,
            ),
            onExit: (context, state) => matrixGuard.confirmLeave(),
          ),
          _shellRoute(
            path: '$contestsPath/:contestId/workspace',
            name: 'contestWorkspace',
            builder: (context, state) => ContestWorkspacePage(
              contestId: state.pathParameters['contestId']!,
              initialFocus: WorkspaceControlTarget.fromFragment(
                state.uri.fragment,
              ),
            ),
          ),
          _shellRoute(
            path: '$contestsPath/:contestId/scoring',
            name: 'contestScoring',
            builder: (context, state) => ContestScoringPage(
              contestId: state.pathParameters['contestId']!,
              round: int.tryParse(state.uri.queryParameters['round'] ?? ''),
              group: int.tryParse(state.uri.queryParameters['group'] ?? ''),
              guard: scoringGuard,
            ),
            onExit: (context, state) => scoringGuard.confirmLeave(),
          ),
          _shellRoute(
            path: '$contestsPath/:contestId/scoring/re-flight',
            name: 'contestReFlight',
            builder: (context, state) => ContestReFlightPage(
              contestId: state.pathParameters['contestId']!,
              round: int.tryParse(state.uri.queryParameters['round'] ?? ''),
              group: int.tryParse(state.uri.queryParameters['group'] ?? ''),
              guard: reFlightGuard,
            ),
            onExit: (context, state) => reFlightGuard.confirmLeave(),
          ),
          _shellRoute(
            path: '$contestsPath/:contestId/scoring/re-flight/draw',
            name: 'contestReFlightDraw',
            builder: (context, state) => ContestReFlightDrawPage(
              contestId: state.pathParameters['contestId']!,
              round: int.tryParse(state.uri.queryParameters['round'] ?? ''),
              group: int.tryParse(state.uri.queryParameters['group'] ?? ''),
              pilot: state.uri.queryParameters['pilot'],
              guard: reFlightDrawGuard,
            ),
            onExit: (context, state) => reFlightDrawGuard.confirmLeave(),
          ),
          _shellRoute(
            path: '$contestsPath/:contestId/reports',
            name: 'contestReports',
            builder: (context, state) => ContestReportsPage(
              contestId: state.pathParameters['contestId']!,
            ),
          ),
          _shellRoute(
            path: '$contestsPath/:contestId/publication',
            name: 'contestPublication',
            builder: (context, state) => ContestPublicationPage(
              contestId: state.pathParameters['contestId']!,
            ),
          ),
          _shellRoute(
            path: '$contestsPath/:contestId/activity',
            name: 'contestActivity',
            builder: (context, state) => ContestActivityPage(
              contestId: state.pathParameters['contestId']!,
            ),
          ),
          _shellRoute(
            path: '$contestsPath/:contestId/sync',
            name: 'contestSync',
            builder: (context, state) =>
                ContestSyncPage(contestId: state.pathParameters['contestId']!),
          ),
          _shellRoute(
            path: '$contestsPath/:contestId/participants',
            name: 'contestParticipants',
            builder: (context, state) => ContestParticipantsPage(
              contestId: state.pathParameters['contestId']!,
              guard: participantsGuard,
            ),
            onExit: (context, state) => participantsGuard.confirmLeave(),
          ),
        ],
      ),
    ],
  );
}

/// A page route inside the shell. Every shell page sits on a [PageSurface], so
/// a click on empty background never reaches the navigator's modal barrier
/// (which plays the system alert sound).
GoRoute _shellRoute({
  required String path,
  required String name,
  required GoRouterWidgetBuilder builder,
  ExitCallback? onExit,
  GoRouterRedirect? redirect,
}) => GoRoute(
  path: path,
  name: name,
  redirect: redirect,
  builder: (context, state) => PageSurface(child: builder(context, state)),
  onExit: onExit,
);

/// The pilot import store when this build reads GliderScore files.
PilotImportStore? get _gliderScorePilots => switch (PilotImportStore.current) {
  final store? when store.sources.contains(PilotImportSource.gliderScore) =>
    store,
  _ => null,
};

/// Navigation-guard seam (ticket 020).
///
/// Guard behavior:
/// - Unknown paths outside the contest administration hierarchy fall back to [landingPath].
/// - The landing page ([landingPath]) is accessible anonymously. A signed-in
///   user ([auth]) is sent on to the main page ([homePath]) instead.
/// - When in offline mode (native desktop only), the navigation guard is inactive
///   for routes, permitting access beyond the landing page.
/// - A signed-in user ([auth]) has access beyond the landing page.
/// - When not in offline mode (and unauthenticated), attempting to access routes
///   beyond the landing page redirects back to [landingPath].
String? navigationGuard(
  BuildContext context,
  GoRouterState state, {
  AppModeNotifier? appMode,
  AuthSession? auth,
}) {
  final path = state.uri.path;

  // Unknown paths fall back to the landing page so browser back never lands on a dead URL.
  if (path != landingPath && !path.startsWith('$landingPath/')) {
    return landingPath;
  }

  final signedIn =
      auth?.isSignedIn ?? authSessionOf(context)?.isSignedIn ?? false;

  // The landing page allows anonymous access; signing in moves on to the
  // main page.
  if (path == landingPath) {
    return signedIn ? homePath : null;
  }

  // Check if offline mode is active (desktop only; tree-shaken on web).
  if (!kIsWeb) {
    final isOffline =
        appMode?.isOfflineMode ?? appModeOf(context)?.isOfflineMode ?? false;
    if (isOffline) {
      return null;
    }
  }

  // A signed-in user may go anywhere.
  if (signedIn) {
    return null;
  }

  // When not in offline mode (and not yet authenticated), routes beyond
  // the landing page are guarded and redirected to the landing page.
  return landingPath;
}
