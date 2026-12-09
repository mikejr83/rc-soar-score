import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:soar_score_api/soar_score_api.dart';
import 'package:soar_score_contest/api_client_provider.dart';
import 'package:soar_score_contest/app_sync_provider.dart';
import 'package:soar_score_contest/l10n/app_localization_delegates.dart';
import 'package:soar_score_contest/l10n/app_localizations.dart';
import 'package:soar_score_contest/pages/participant_editor_page.dart';
import 'package:soar_score_contest/services/participants/directory_updates.dart';
import 'package:soar_score_contest/services/participants/participant_field.dart';
import 'package:soar_score_contest/services/sync/no_app_sync.dart';
import 'package:soar_score_core/soar_score_core.dart';

import '../support/participant_test_support.dart';

/// A directory whose check fails the first time and offers an entry on the
/// retry.
class _FlakyDirectory extends DirectoryUpdates {
  _FlakyDirectory({required this.first, required this.after})
    : super(
        hosted: clientFor((_) async => json({'results': []})),
        local: clientFor((_) async => json({'participants': []})),
        store: null,
        accountId: 'test-account',
      );

  DirectoryCheckResult first;
  DirectoryCheckResult after;
  int calls = 0;

  @override
  Future<DirectoryCheckResult> check(ParticipantProfile profile) async {
    calls += 1;
    return calls <= 1 ? first : after;
  }

  @override
  Future<DirectoryCheckResult> checkTyped({
    required String firstName,
    required String lastName,
    String? email,
    String? faiNumber,
    String? nationalOrgId,
  }) async {
    calls += 1;
    return calls <= 1 ? first : after;
  }
}

const _addRoute = '/contest-administration/participants/new';
const _listRoute = '/contest-administration/participants';

Widget _savedScreen() => Scaffold(body: Text('No participants yet.'));

Widget _addApp(ApiClient client, {DirectoryUpdates? directory}) {
  final router = GoRouter(
    initialLocation: _addRoute,
    routes: [
      GoRoute(path: _listRoute, builder: (_, _) => _savedScreen()),
      GoRoute(
        path: _addRoute,
        builder: (_, _) =>
            Scaffold(body: ParticipantEditorPage(directory: directory)),
      ),
    ],
  );
  return ApiClientInherited(
    client: client,
    child: MaterialApp.router(
      routerConfig: router,
      localizationsDelegates: appLocalizationDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
    ),
  );
}

void main() {
  testWidgets('managed fields are read-only with an explanation', (
    tester,
  ) async {
    useTallWindow(tester);
    final existing = profile('Ada', 'Lovelace');
    await tester.pumpWidget(
      editorApp(
        clientFor((_) async => json(existing.toJson())),
        ParticipantEditorPage(
          participantId: existing.id.value,
          managedFields: const {
            ParticipantField.firstName,
            ParticipantField.lastName,
            ParticipantField.email,
          },
        ),
      ),
    );
    await tester.pumpAndSettle();

    final first = tester.widget<TextField>(
      find.byKey(const ValueKey('first-name')),
    );
    expect(first.readOnly, isTrue);
    expect(
      find.text(
        'Managed by the participant. Only they can change it from their '
        'account.',
      ),
      findsNWidgets(3),
    );
    // Club is the first editable field and stays editable.
    expect(
      tester.widget<TextField>(find.byKey(const ValueKey('club'))).readOnly,
      isFalse,
    );
  });

  testWidgets('an unavailable directory offers a retry that recovers', (
    tester,
  ) async {
    useTallWindow(tester);
    final directory = _FlakyDirectory(
      first: DirectoryCheckResult.unavailable(Object()),
      after: DirectoryCheckResult.updated(
        DirectoryMatchDto(
          entryId: Id.parse('019c0000-0000-7000-8000-0000000000d1'),
          firstName: 'Ada',
          lastName: 'Lovelace',
          emailAvailable: false,
        ),
      ),
    );
    final client = clientFor((request) async {
      if (request.method == 'POST') {
        return json(profile('Sam', 'Okafor').toJson(), 201);
      }
      return json({'participants': []});
    });
    await tester.pumpWidget(_addApp(client, directory: directory));
    await tester.pumpAndSettle();
    await enterField(tester, 'email', 'sam@example.com');
    await leaveField(tester, 'email');
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('directory-unavailable')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('directory-unavailable-retry')));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('directory-unavailable')), findsNothing);
    expect(find.byKey(const ValueKey('directory-notice')), findsOneWidget);

    // The editor still saves.
    await enterField(tester, 'first-name', 'Sam');
    await enterField(tester, 'last-name', 'Okafor');
    await saveEditor(tester);
    expect(find.text('No participants yet.'), findsOneWidget);
  });

  testWidgets('the storage chip appears only when the build syncs', (
    tester,
  ) async {
    useTallWindow(tester);
    final existing = profile('Ada', 'Lovelace');
    await tester.pumpWidget(
      AppSyncInherited(
        sync: const NoAppSync(),
        child: editorApp(
          clientFor((_) async => json(existing.toJson())),
          ParticipantEditorPage(participantId: existing.id.value),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Synced'), findsNothing);
    expect(find.text('Local only, not yet synced'), findsNothing);
  });

  testWidgets('a phone width stacks the fields and keeps the bar', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      _addApp(clientFor((_) async => json({'participants': []}))),
    );
    await tester.pumpAndSettle();

    final first = tester.getRect(find.byKey(const ValueKey('first-name')));
    final last = tester.getRect(find.byKey(const ValueKey('last-name')));
    expect(last.top, greaterThan(first.bottom));
    expect(find.byKey(const ValueKey('cancel-participant')), findsOneWidget);
    expect(find.byKey(const ValueKey('save-participant')), findsOneWidget);
  });

  testWidgets('a wide window puts the names side by side', (tester) async {
    useTallWindow(tester);
    await tester.pumpWidget(
      _addApp(clientFor((_) async => json({'participants': []}))),
    );
    await tester.pumpAndSettle();

    final first = tester.getRect(find.byKey(const ValueKey('first-name')));
    final last = tester.getRect(find.byKey(const ValueKey('last-name')));
    expect(last.left, greaterThan(first.right));
    expect(last.top, first.top);
  });
}
