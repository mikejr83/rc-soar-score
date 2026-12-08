import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import 'package:soar_score_api/soar_score_api.dart';
import 'package:soar_score_contest/api_client_provider.dart';
import 'package:soar_score_contest/l10n/app_localization_delegates.dart';
import 'package:soar_score_contest/l10n/app_localizations.dart';
import 'package:soar_score_contest/l10n/app_localizations_en.dart';
import 'package:soar_score_contest/pages/participant_editor_page.dart';
import 'package:soar_score_contest/services/participants/directory_updates.dart';
import 'package:soar_score_core/soar_score_core.dart';

import '../support/participant_test_support.dart';

final _l10n = AppLocalizationsEn();

final _entryId = Id.parse('019c0000-0000-7000-8000-0000000000d1');

final _entry = DirectoryMatchDto(
  entryId: _entryId,
  firstName: 'Ada',
  lastName: 'Lovelace',
  club: 'Tampa Bay Soaring',
  faiNumber: '12345',
  nationalOrgId: 'USA-678',
  city: 'Tampa',
  state: 'Florida',
  country: 'United States',
  email: 'ada@hidden.example.com',
  emailAvailable: true,
);

/// A directory update whose check outcomes the test can swap.
class _FakeDirectory extends DirectoryUpdates {
  _FakeDirectory({
    required this.outcome,
    List<http.Request>? hostedRequests,
    List<http.Request>? localRequests,
    this.localPut,
  }) : hostedRequests = hostedRequests,
       localRequests = localRequests,
       super(
         hosted: clientFor((request) async {
           if (request.url.path.contains('copies')) {
             return json(_entry.toJson());
           }
           return json({'results': []});
         }, requests: hostedRequests),
         local: clientFor((request) async {
           final put = localPut;
           if (request.method == 'PUT' && put != null) {
             return put(request);
           }
           return json({'participants': []});
         }, requests: localRequests),
         store: null,
         accountId: 'test-account',
       );

  final Future<http.Response> Function(http.Request)? localPut;

  DirectoryCheckResult outcome;
  final List<http.Request>? hostedRequests;
  final List<http.Request>? localRequests;

  @override
  Future<DirectoryCheckResult> check(ParticipantProfile profile) async =>
      outcome;

  @override
  Future<DirectoryCheckResult> checkTyped({
    required String firstName,
    required String lastName,
    String? email,
    String? faiNumber,
    String? nationalOrgId,
  }) async => outcome;
}

const _addRoute = '/contest-administration/participants/new';
const _editRoute = '/contest-administration/participants/:participantId';
const _listRoute = '/contest-administration/participants';

/// Pumps the create and edit routes with [client] and [directory].
Widget editorApp(
  ApiClient client,
  String initial,
  DirectoryUpdates? directory,
) {
  final router = GoRouter(
    initialLocation: initial,
    routes: [
      GoRoute(
        path: _listRoute,
        builder: (_, _) => Scaffold(body: Text('No participants yet.')),
      ),
      GoRoute(
        path: _addRoute,
        builder: (_, _) =>
            Scaffold(body: ParticipantEditorPage(directory: directory)),
      ),
      GoRoute(
        path: _editRoute,
        builder: (_, state) => Scaffold(
          body: ParticipantEditorPage(
            participantId: state.pathParameters['participantId'],
            directory: directory,
          ),
        ),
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

String _editUrl(String id) => '/contest-administration/participants/$id';

const _fieldKeys = {
  'first-name': 'first-name',
  'last-name': 'last-name',
  'email': 'email',
  'club': 'club',
  'fai-number': 'fai-number',
  'national-organization-id': 'national-org-id',
  'city': 'city',
  'state': 'state',
  'country': 'country',
};

String _field(WidgetTester tester, String key) => tester
    .widget<TextField>(find.byKey(ValueKey(_fieldKeys[key] ?? key)))
    .controller!
    .text;

void main() {
  testWidgets('add mode: a listed entry is offered and adopted', (
    tester,
  ) async {
    useTallWindow(tester);
    final directory = _FakeDirectory(
      outcome: DirectoryCheckResult.updated(_entry),
    );
    await tester.pumpWidget(
      editorApp(
        clientFor((_) async => json({'participants': []})),
        _addRoute,
        directory,
      ),
    );
    await tester.pumpAndSettle();
    await enterField(tester, 'first-name', 'Ada');
    await enterField(tester, 'last-name', 'Lovelace');
    await enterField(tester, 'email', 'ada@example.com');
    await leaveField(tester, 'email');
    await tester.pumpAndSettle();

    expect(
      find.text(_l10n.directoryListedNotice('Ada Lovelace')),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('directory-notice')), findsOneWidget);
    expect(find.text(_l10n.directoryUsePilotDetails), findsOneWidget);
    expect(find.text(_l10n.directoryKeepMyDetails), findsOneWidget);

    await tester.tap(find.text(_l10n.directoryUsePilotDetails));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('directory-notice')), findsNothing);
    expect(_field(tester, 'first-name'), 'Ada');
    expect(_field(tester, 'last-name'), 'Lovelace');
    expect(_field(tester, 'club'), 'Tampa Bay Soaring');
    expect(_field(tester, 'fai-number'), '12345');
    expect(_field(tester, 'national-organization-id'), 'USA-678');
    expect(_field(tester, 'city'), 'Tampa');
    expect(_field(tester, 'state'), 'Florida');
    expect(_field(tester, 'country'), 'United States');
    // The email was never changed by the entry.
    expect(_field(tester, 'email'), 'ada@example.com');
  });

  testWidgets('add mode: declining keeps the typed values', (tester) async {
    useTallWindow(tester);
    final directory = _FakeDirectory(
      outcome: DirectoryCheckResult.updated(_entry),
    );
    await tester.pumpWidget(
      editorApp(
        clientFor((_) async => json({'participants': []})),
        _addRoute,
        directory,
      ),
    );
    await tester.pumpAndSettle();
    await enterField(tester, 'first-name', 'Ada');
    await enterField(tester, 'last-name', 'Lovelace');
    await enterField(tester, 'email', 'ada@example.com');
    await leaveField(tester, 'email');
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('directory-notice')), findsOneWidget);

    await tester.tap(find.text(_l10n.directoryKeepMyDetails));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('directory-notice')), findsNothing);
    expect(_field(tester, 'first-name'), 'Ada');
    expect(_field(tester, 'last-name'), 'Lovelace');
    expect(_field(tester, 'club'), '');
    expect(_field(tester, 'email'), 'ada@example.com');
  });

  testWidgets('add mode: an unavailable check offers a retry that recovers', (
    tester,
  ) async {
    useTallWindow(tester);
    final directory = _FakeDirectory(
      outcome: DirectoryCheckResult.unavailable(Object()),
    );
    await tester.pumpWidget(
      editorApp(
        clientFor((_) async => json({'participants': []})),
        _addRoute,
        directory,
      ),
    );
    await tester.pumpAndSettle();
    await enterField(tester, 'first-name', 'Ada');
    await enterField(tester, 'last-name', 'Lovelace');
    await enterField(tester, 'email', 'ada@example.com');
    await leaveField(tester, 'email');
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('directory-unavailable')), findsOneWidget);
    expect(find.text(_l10n.editorDirectoryUnavailable), findsOneWidget);
    expect(find.text(_l10n.editorDirectoryUnavailableBody), findsOneWidget);

    directory.outcome = DirectoryCheckResult.updated(_entry);
    await tester.tap(find.byKey(const ValueKey('directory-unavailable-retry')));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('directory-unavailable')), findsNothing);
    expect(find.byKey(const ValueKey('directory-notice')), findsOneWidget);
  });

  testWidgets('add mode: a rate-limited check says to wait', (tester) async {
    useTallWindow(tester);
    final directory = _FakeDirectory(
      outcome: const DirectoryCheckResult.rateLimited(),
    );
    await tester.pumpWidget(
      editorApp(
        clientFor((_) async => json({'participants': []})),
        _addRoute,
        directory,
      ),
    );
    await tester.pumpAndSettle();
    await enterField(tester, 'first-name', 'Ada');
    await enterField(tester, 'last-name', 'Lovelace');
    await enterField(tester, 'email', 'ada@example.com');
    await leaveField(tester, 'email');
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('directory-unavailable')), findsOneWidget);
    expect(find.text(_l10n.searchDirectoryRateLimited), findsOneWidget);
    expect(find.text(_l10n.editorDirectoryUnavailableBody), findsOneWidget);
  });

  testWidgets('add mode: saving after a tap links the entry to the profile', (
    tester,
  ) async {
    useTallWindow(tester);
    final hosted = <http.Request>[];
    final directory = _FakeDirectory(
      outcome: DirectoryCheckResult.updated(_entry),
      hostedRequests: hosted,
    );
    await tester.pumpWidget(
      editorApp(
        clientFor((request) async {
          if (request.method == 'POST') {
            return json(profile('Ada', 'Lovelace').toJson(), 201);
          }
          return json({'participants': []});
        }),
        _addRoute,
        directory,
      ),
    );
    await tester.pumpAndSettle();
    await enterField(tester, 'first-name', 'Ada');
    await enterField(tester, 'last-name', 'Lovelace');
    await enterField(tester, 'email', 'ada@example.com');
    await leaveField(tester, 'email');
    await tester.pumpAndSettle();
    await tester.tap(find.text(_l10n.directoryUsePilotDetails));
    await tester.pumpAndSettle();
    await saveEditor(tester);
    await tester.pumpAndSettle();

    final copies = hosted.where((r) => r.method == 'POST').toList();
    final body = jsonDecode(copies.single.body) as Map<String, dynamic>;
    expect(body['entry_id'], _entryId.value);
  });

  testWidgets('edit mode: the offered update is applied through the client', (
    tester,
  ) async {
    useTallWindow(tester);
    final existing = profile('Ada', 'Lovelace', revision: 3);
    final requests = <http.Request>[];
    final client = clientFor((request) async {
      requests.add(request);
      return json(existing.toJson());
    });
    final applied = ParticipantProfile(
      id: existing.id,
      ownerAccountId: existing.ownerAccountId,
      firstName: 'Ada',
      lastName: 'Lovelace',
      email: 'ada@example.com',
      club: 'Tampa Bay Soaring',
      faiNumber: '12345',
      nationalOrgId: 'USA-678',
      city: 'Tampa',
      state: 'Florida',
      country: 'United States',
      createdAt: existing.createdAt,
      updatedAt: existing.updatedAt,
      revision: 4,
    );
    final directory = _FakeDirectory(
      outcome: DirectoryCheckResult.updated(_entry),
      localRequests: requests,
      localPut: (_) async => json(applied.toJson()),
    );
    await tester.pumpWidget(
      editorApp(client, _editUrl(existing.id.value), directory),
    );
    await tester.pumpAndSettle();

    expect(
      find.text(_l10n.directoryUpdateNotice('Ada Lovelace')),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('directory-notice')), findsOneWidget);

    await tester.tap(find.text(_l10n.directoryUsePilotDetails));
    await tester.pumpAndSettle();

    final put = requests.singleWhere((r) => r.method == 'PUT');
    final body = jsonDecode(put.body) as Map<String, dynamic>;
    expect(body['base_revision'], 3);
    expect(body['first_name'], 'Ada');
    expect(body['last_name'], 'Lovelace');
    // The profile's own email, not the entry's hidden one.
    expect(body['email'], 'ada@example.com');
    expect(body['club'], 'Tampa Bay Soaring');
    expect(body['fai_number'], '12345');
    expect(body['city'], 'Tampa');
    expect(body['state'], 'Florida');
    expect(body['country'], 'United States');
    expect(find.byKey(const ValueKey('directory-notice')), findsNothing);
    expect(_field(tester, 'club'), 'Tampa Bay Soaring');
  });

  testWidgets('edit mode: a stale apply runs the stale-revision flow', (
    tester,
  ) async {
    useTallWindow(tester);
    final existing = profile('Ada', 'Lovelace', revision: 3);
    final theirs = ParticipantProfile(
      id: existing.id,
      ownerAccountId: existing.ownerAccountId,
      firstName: existing.firstName,
      lastName: existing.lastName,
      email: existing.email,
      club: 'Orlando Soaring Society',
      createdAt: existing.createdAt,
      updatedAt: DateTime.utc(2026, 10),
      revision: existing.revision + 1,
    );
    final client = clientFor((request) async {
      if (request.method == 'PUT') {
        return errorResponse(409, 'stale_revision', 'It changed elsewhere.');
      }
      return json(theirs.toJson());
    });
    final directory = _FakeDirectory(
      outcome: DirectoryCheckResult.updated(_entry),
      localPut: (_) async =>
          errorResponse(409, 'stale_revision', 'It changed elsewhere.'),
    );
    await tester.pumpWidget(
      editorApp(client, _editUrl(existing.id.value), directory),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('directory-notice')), findsOneWidget);

    await tester.tap(find.text(_l10n.directoryUsePilotDetails));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('stale-revision')), findsOneWidget);
    expect(find.text(_l10n.participantEditorStaleTitle), findsOneWidget);
    expect(find.byKey(const ValueKey('directory-notice')), findsNothing);
  });
}
