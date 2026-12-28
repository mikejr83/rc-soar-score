import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:soar_score_api/soar_score_api.dart';
import 'package:soar_score_contest/api_client_provider.dart';
import 'package:soar_score_contest/app_sync_provider.dart';
import 'package:soar_score_contest/services/sync/app_sync_state.dart';
import 'package:soar_score_contest/services/sync/sync_scope_summary.dart';
import 'package:soar_score_contest/widgets/contest_name_loader.dart';
import 'package:soar_score_core/soar_score_core.dart';

import 'support/fake_app_sync.dart';

const _id = '019c0000-0000-7000-8000-000000000017';

Contest _contest(int revision) => Contest(
  id: Id.parse(_id),
  name: 'Front Range ALES Open',
  startDateTime: DateTime.utc(2026, 10, 17, 14),
  endDateTime: DateTime.utc(2026, 10, 18, 14),
  timezone: 'America/Denver',
  host: 'Front Range Soaring',
  revision: revision,
  createdAt: DateTime.utc(2026, 9),
  updatedAt: DateTime.utc(2026, 9),
);

/// The stored contest, which a test changes behind the loader's back.
class _Server {
  int revision = 1;
  bool fails = false;

  Future<http.Response> handle(http.Request request) async => http.Response(
    jsonEncode(
      fails
          ? {
              'error': {'code': 'boom', 'message': 'Server broke.'},
            }
          : _contest(revision).toJson(),
    ),
    fails ? 500 : 200,
    headers: {'content-type': 'application/json'},
  );
}

Future<void> _pump(
  WidgetTester tester,
  _Server server, {
  required String location,
  FakeAppSync? sync,
  ApiClient? client,
}) async {
  Widget loader = ContestNameLoader(
    contestId: _id,
    location: location,
    builder: (context, contest) =>
        Text('revision ${contest?.revision}', textDirection: TextDirection.ltr),
  );
  if (sync != null) {
    loader = AppSyncInherited(sync: sync, child: loader);
  }
  await tester.pumpWidget(
    ApiClientInherited(
      client:
          client ??
          ApiClient(
            baseUrl: Uri.parse('http://localhost'),
            httpClient: MockClient(server.handle),
          ),
      child: loader,
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('another page of the contest loads the contest again', (
    tester,
  ) async {
    final server = _Server();
    final client = ApiClient(
      baseUrl: Uri.parse('http://localhost'),
      httpClient: MockClient(server.handle),
    );
    await _pump(tester, server, location: '/matrix', client: client);
    server.revision = 2;

    await _pump(tester, server, location: '/matrix', client: client);
    expect(find.text('revision 1'), findsOneWidget);

    await _pump(tester, server, location: '/workspace', client: client);
    expect(find.text('revision 2'), findsOneWidget);
  });

  testWidgets('a sync that changed data loads the contest again', (
    tester,
  ) async {
    final server = _Server();
    final sync = FakeAppSync();
    await _pump(tester, server, location: '/sync', sync: sync);
    server.revision = 2;

    sync.state = AppSyncState(
      scopes: {
        ContestScopeKey(Id.parse(_id)): const SyncScopeSummary(dataRevision: 1),
      },
    );
    await tester.pumpAndSettle();

    expect(find.text('revision 2'), findsOneWidget);
  });

  testWidgets('a failed quiet reload keeps the contest on screen', (
    tester,
  ) async {
    final server = _Server();
    final client = ApiClient(
      baseUrl: Uri.parse('http://localhost'),
      httpClient: MockClient(server.handle),
    );
    await _pump(tester, server, location: '/matrix', client: client);
    server.fails = true;

    await _pump(tester, server, location: '/workspace', client: client);

    expect(find.text('revision 1'), findsOneWidget);
  });
}
