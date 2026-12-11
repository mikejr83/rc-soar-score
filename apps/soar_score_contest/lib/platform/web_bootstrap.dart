import 'package:logging/logging.dart';
import 'package:soar_score_api/soar_score_api.dart';
import 'package:soar_score_core/soar_score_core.dart' as core;
import 'package:soar_score_ui_storage/soar_score_ui_storage.dart';

import '../auth/auth_session.dart';
import '../auth/auth_session_factory.dart';
import '../services/pilot_import/api_pilot_import_store.dart';
import '../services/pilot_import/pilot_import.dart';
import '../services/preferences/preferences_controller.dart';
import '../services/sync/app_sync.dart';
import '../services/sync/revision_app_sync.dart';
import '../services/ui_account/auth_ui_account.dart';
import '../services/ui_account/ui_account.dart';
import 'app_bootstrap.dart';
import '../services/startup/startup_mode.dart';
import '../services/startup/startup_splash_control.dart';

final _logger = Logger('WebBootstrap');

/// Base URL of the deployed `soar_score_server` for web builds.
///
/// The deployment location is not fixed yet, so the URL is supplied at build
/// time: `flutter build web --dart-define=SOAR_SCORE_API_BASE_URL=...`.
/// The default is the local development server (`dart run lib/main.dart`
/// binds `localhost:8080`), so an unmodified web build talks to a locally
/// running deployed server.
const String defaultApiBaseUrl = 'http://localhost:8080';

/// Web bootstrap: no embedded server — the browser build talks to the
/// deployed `soar_score_server` over HTTP. `close()` only releases the
/// `ApiClient`; everything else the native bootstrap does (server, SQLite)
/// is compiled out of the web artifact entirely.
class WebBootstrap extends AppBootstrap {
  WebBootstrap(this._client, this._auth, this.localUiStore)
    : uiAccount = AuthUiAccount(
        _auth,
        lookupActor: () async => (await _client.accountId()).value,
      ),
      _refresh = RevisionAppSync(
        fetch: _client.syncRevision,
        isSignedIn: () => _auth.isSignedIn,
        signInChanges: _auth,
      );

  final ApiClient _client;
  final AuthSession _auth;
  @override
  final LocalUiStore localUiStore;

  @override
  final UiAccount uiAccount;

  /// The web build has no sync engine; it asks the service now and then
  /// whether the data on screen changed and offers a Refresh.
  final RevisionAppSync _refresh;

  bool _closed = false;

  @override
  AppSync get appSync => _refresh;

  @override
  void syncFocusChanged(String? contestId) => _refresh.focusChanged(contestId);

  @override
  void appActiveChanged({required bool active}) =>
      _refresh.activeChanged(active: active);

  @override
  ApiClient get apiClient => _client;

  @override
  ApiClient get remoteApiClient => _client;

  @override
  AuthSession get authSession => _auth;

  @override
  Future<core.AccountPreferences> loadPreferences() async {
    if (!_auth.isSignedIn) return core.AccountPreferences();
    try {
      return await _client.getAccountPreferences();
    } on Object {
      return core.AccountPreferences();
    }
  }

  @override
  Future<void> savePreferences(core.AccountPreferences preferences) async {
    if (!_auth.isSignedIn) {
      throw const SignInRequiredError();
    }
    await _client.updateAccountPreferences(preferences);
  }

  @override
  Future<void> close() async {
    if (_closed) {
      return;
    }
    _closed = true;
    await _refresh.close();
    _client.close();
    await localUiStore.close();
    (uiAccount as AuthUiAccount).dispose();
  }

  /// Builds the client pointed at the deployed API.
  static Future<AppBootstrap> start() async {
    _logger.info("Starting web bootstrap");
    const String rawUrl = String.fromEnvironment('SOAR_SCORE_API_BASE_URL');
    final baseUrl = Uri.parse(rawUrl.isEmpty ? defaultApiBaseUrl : rawUrl);
    _logger.info("Base URL: $baseUrl");
    // Completes a sign-in redirect (or restores the stored session) before
    // the first frame, so the router starts with the right signed-in state.
    final auth = createAuthSession();
    await auth.restore();
    final client = ApiClient(baseUrl: baseUrl, tokenProvider: auth.accessToken);
    // The browser saves a CSV pilot import through the API.
    PilotImportStore.current = ApiPilotImportStore(client);
    final bootstrap = WebBootstrap(client, auth, await openLocalUiStore());
    // The activity lists tell the signed-in director's own events from
    // others' by the account id the audit trail records, which only the
    // service knows.
    await (bootstrap.uiAccount as AuthUiAccount).refreshActor();
    return bootstrap;
  }
}

/// Platform entry point shared by both bootstrap branches (see
/// `main.dart`'s conditional import).
Future<AppBootstrap> start() => WebBootstrap.start();

/// Quits the application; a no-op on web, which has no process to end.
void quitApplication() {}

/// The web build has no local database to build, so it shows no splash.
Future<StartupPlan?> startupPlan() async => null;

/// The web build has no startup splash setting.
Future<StartupSplashControl?> openStartupSplashControl() async => null;
