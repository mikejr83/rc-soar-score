import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soar_score_api/soar_score_api.dart';
import 'package:soar_score_self_score/data/api_self_score_repository.dart';
import 'package:soar_score_self_score/data/score_changes.dart';
import 'package:soar_score_self_score/data/self_score_scope.dart';
import 'package:soar_score_self_score/l10n/app_localization_delegates.dart';
import 'package:soar_score_self_score/models/guest_session.dart';
import 'package:soar_score_self_score/pages/group_results_page.dart';
import 'package:soar_score_self_score/pages/pilot_overview_page.dart';
import 'package:soar_score_self_score/pages/score_entry_page.dart';
import 'package:soar_score_self_score/router.dart';
import 'package:soar_score_self_score/session/guest_session_scope.dart';
import 'package:soar_score_self_score/session/guest_session_store.dart';
import 'package:soar_score_self_score/session/key_value_store.dart';
import 'package:soar_score_self_score/session/score_draft_store.dart';

const _contest = 'c';
const _pilot = 'p';

Map<String, Object?> _fixture(String name) => jsonDecode(
  File('../../packages/soar_score_api/fixtures/self_scoring/$name.json')
      .readAsStringSync(),
) as Map<String, Object?>;

http.Response _json(Object? body) => http.Response(
  jsonEncode(body),
  200,
  headers: {'content-type': 'application/json; charset=utf-8'},
);

/// The re-flight fixtures, served the way the server answers them. The paths
/// and the `flight` query it was asked for are kept in [asked].
class _Server {
  _Server({Map<String, Object?>? overview}) : overview = overview ?? _overview;

  static final _overview = _fixture('participant_overview_reflight');

  final Map<String, Object?> overview;
  final asked = <Uri>[];

  http.Response call(http.Request request) {
    asked.add(request.url);
    final flight = request.url.queryParameters['flight'];
    return switch (request.url.path) {
      '/api/v1/self-scoring/overview' => _json(overview),
      '/api/v1/self-scoring/rounds/2/entry' => _json(
        _fixture('entry_context_reflight'),
      ),
      '/api/v1/self-scoring/rounds/1/entry' => _json(_scoredEntry(flight)),
      '/api/v1/self-scoring/rounds/1/group-results' =>
        flight == '1'
            ? _json(_fixture('group_results_original_with_reflight'))
            : _json(_fixture('group_results_reflight')),
      _ => http.Response('{}', 404),
    };
  }
}

/// The entry context of a round 1 flight that is already official: flight 1
/// is the original, any other a re-flight.
Map<String, Object?> _scoredEntry(String? flight) {
  final context = _fixture('entry_context');
  final reFlight = flight != null && flight != '1';
  return {
    ...context,
    'round': 1,
    'group': 'A',
    'state': 'official',
    'score_revision': 1,
    'flight': reFlight ? 2 : 1,
    're_flight': reFlight
        ? {
            ..._fixture('entry_context_reflight')['re_flight']! as Map,
            'state': 'official',
            'is_next_to_score': false,
          }
        : null,
    'submitted_score': {
      'assignment_id': context['assignment_id'],
      'round': 1,
      'state': 'official',
      'revision': 1,
      'components': {
        'time_flown': 590,
        'launch_height': 100,
        'landing': 'good_50',
      },
      'entered_by': 'Director',
      'entered_at': '2026-10-17T16:00:00Z',
      'flight_score': 900.0,
      'raw_score': 640.0,
      'round_score': 1000.0,
    },
  };
}

ApiSelfScoreRepository _repository(_Server server) {
  final sessions = MemoryGuestSessionStore()
    ..write(
      GuestSession(
        contestId: _contest,
        contestName: 'Summer Heater 2026',
        pilotId: _pilot,
        pilotName: 'Alex Rivera',
        pilotNumber: 7,
        token: 'session-1',
        expiresAt: DateTime.utc(2099),
      ),
    );
  return ApiSelfScoreRepository(
    ApiClient(
      baseUrl: Uri.parse('http://localhost:8080'),
      httpClient: MockClient((request) async => server(request)),
      tokenProvider: () async => 'session-1',
    ),
    sessions,
  );
}

GoRouter _router(String initial) => GoRouter(
  initialLocation: initial,
  routes: [
    GoRoute(
      path: '/contests/:contestId/pilots/:pilotId',
      builder: (context, state) =>
          const PilotOverviewPage(contestId: _contest, pilotId: _pilot),
      routes: [
        GoRoute(
          path: 'rounds/:roundId',
          builder: (context, state) => ScoreEntryPage(
            contestId: _contest,
            pilotId: _pilot,
            roundId: state.pathParameters['roundId']!,
            flight: int.tryParse(state.uri.queryParameters['flight'] ?? ''),
          ),
          routes: [
            GoRoute(
              path: 'group',
              builder: (context, state) => GroupResultsPage(
                contestId: _contest,
                pilotId: _pilot,
                roundId: state.pathParameters['roundId']!,
                flight: int.tryParse(state.uri.queryParameters['flight'] ?? ''),
              ),
            ),
          ],
        ),
      ],
    ),
  ],
);

Future<GoRouter> _pump(
  WidgetTester tester,
  _Server server,
  String initial,
) async {
  tester.view.physicalSize = const Size(800, 3200);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final router = _router(initial);
  await tester.pumpWidget(
    ScoreDraftScope(
      store: ScoreDraftStore(MemoryKeyValueStore()),
      child: SelfScoreScope(
        repository: _repository(server),
        child: MaterialApp.router(
          localizationsDelegates: appLocalizationDelegates,
          routerConfig: router,
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return router;
}

/// The card of round [round] on the pilot overview.
Finder _card(int round) =>
    find.ancestor(of: find.text('Round $round'), matching: find.byType(Card));

void main() {
  setUp(() => scoreChanges.value = 0);

  group('the pilot overview', () {
    testWidgets('says why each re-flight was granted, in the spec words', (
      tester,
    ) async {
      await _pump(tester, _Server(), pilotPath(_contest, _pilot));

      // Whole-group re-flight, claimant.
      expect(
        find.descendant(
          of: _card(1),
          matching: find.text('Re-Flight granted for Group A'),
        ),
        findsOneWidget,
      );
      // Move to a later group, claimant.
      expect(
        find.descendant(
          of: _card(2),
          matching: find.text('Re-Flight granted; flying Group D'),
        ),
        findsOneWidget,
      );
      // A draw still being arranged: claimant, with no group to fly yet.
      expect(
        find.descendant(
          of: _card(3),
          matching: find.text('Re-Flight granted for Group A'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: _card(3),
          matching: find.textContaining('still being arranged'),
        ),
        findsOneWidget,
      );
      // Selected for the re-flight group of another pilot's award.
      expect(
        find.descendant(
          of: _card(3),
          matching: find.text('Selected for re-flight of Group A.'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('names the re-flight group and the original group', (
      tester,
    ) async {
      await _pump(tester, _Server(), pilotPath(_contest, _pilot));

      expect(
        find.descendant(
          of: _card(1),
          matching: find.textContaining('Group A · Lane 3'),
        ),
        findsOneWidget,
      );
      // A group of its own is headed by its source group and number.
      expect(
        find.descendant(
          of: _card(1),
          matching: find.textContaining('Group A Re-Flight 1 · Lane 3'),
        ),
        findsOneWidget,
      );
      // A move flies in an ordinary group.
      expect(
        find.descendant(
          of: _card(2),
          matching: find.textContaining('Group D · Lane 1'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('each group has its own View Results button', (tester) async {
      final server = _Server();
      final router = await _pump(tester, server, pilotPath(_contest, _pilot));

      final buttons = find.descendant(
        of: _card(1),
        matching: find.text('View Results'),
      );
      expect(buttons, findsNWidgets(2));
      expect(
        find.bySemanticsLabel(RegExp(r'^View results of Group A$')),
        findsWidgets,
      );
      expect(
        find.bySemanticsLabel(RegExp(r'^View results of Group A Re-Flight 1$')),
        findsWidgets,
      );

      // The re-flight's button opens the re-flight group.
      await tester.tap(buttons.last);
      await tester.pumpAndSettle();
      expect(
        router.state.uri.toString(),
        groupResultsPath(_contest, _pilot, '1', flight: 2),
      );
      expect(server.asked.last.queryParameters, containsPair('flight', '2'));
      expect(find.text('Group A Re-Flight 1 results'), findsOneWidget);

      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();
      await tester.tap(
        find
            .descendant(of: _card(1), matching: find.text('View Results'))
            .first,
      );
      await tester.pumpAndSettle();
      // The original flight is asked for by name, so the page does not jump
      // to the re-flight the pilot is to score.
      expect(
        router.state.uri.toString(),
        groupResultsPath(_contest, _pilot, '1', flight: 1),
      );
      expect(find.text('Group A results'), findsOneWidget);
    });

    testWidgets('the re-flight to score next has Enter and opens its flight', (
      tester,
    ) async {
      final server = _Server();
      final router = await _pump(tester, server, pilotPath(_contest, _pilot));

      final enter = find.descendant(of: _card(2), matching: find.text('Enter'));
      expect(enter, findsOneWidget);
      // The original, replaced by the claim, has no Enter of its own.
      expect(
        find.descendant(of: _card(1), matching: find.text('Enter')),
        findsNothing,
      );
      await tester.tap(enter);
      await tester.pumpAndSettle();
      expect(
        router.state.uri.toString(),
        scoreEntryPath(_contest, _pilot, '2', flight: 2),
      );
    });

    testWidgets('the re-flight to score next also has its own View Results', (
      tester,
    ) async {
      final server = _Server();
      final router = await _pump(tester, server, pilotPath(_contest, _pilot));

      // Round 2's re-flight is next to score and not flown yet.
      final tile = find.descendant(of: _card(2), matching: find.text('Enter'));
      expect(tile, findsOneWidget);
      final results = find.descendant(
        of: _card(2),
        matching: find.text('View Results'),
      );
      expect(results, findsWidgets);
      await tester.tap(results.last);
      await tester.pumpAndSettle();
      expect(
        router.state.uri.toString(),
        groupResultsPath(_contest, _pilot, '2', flight: 2),
      );
    });

    testWidgets('an original that a claimed re-flight replaces is not owed', (
      tester,
    ) async {
      final overview = _fixture('participant_overview_reflight');
      final rounds = (overview['rounds']! as List).cast<Map<String, Object?>>();
      rounds[1]
        ..['state'] = 'not_entered'
        ..['entered_by'] = null
        ..['score_revision'] = 0;
      await _pump(
        tester,
        _Server(overview: overview),
        pilotPath(_contest, _pilot),
      );
      expect(
        find.descendant(of: _card(2), matching: find.text('Re-Flight granted')),
        findsOneWidget,
      );
      // It is neither next nor waiting for another round.
      expect(
        find.descendant(
          of: _card(2),
          matching: find.textContaining('Score round'),
        ),
        findsNothing,
      );
    });

    testWidgets('a provisional round score is labelled preliminary', (
      tester,
    ) async {
      await _pump(tester, _Server(), pilotPath(_contest, _pilot));
      expect(
        find.descendant(
          of: _card(1),
          matching: find.text('Round score 912.5 (preliminary) †'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: _card(1),
          matching: find.textContaining('† Re-flight result'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('an official round score has no preliminary label', (
      tester,
    ) async {
      final overview = _fixture('participant_overview_reflight');
      final round = (overview['rounds']! as List).first as Map<String, Object?>;
      round['round_score_preliminary'] = false;
      round['round_score_indicator'] = 'improved';
      await _pump(
        tester,
        _Server(overview: overview),
        pilotPath(_contest, _pilot),
      );
      expect(find.text('Round score 912.5 ‡'), findsOneWidget);
      expect(find.textContaining('‡ Improved by a re-flight'), findsOneWidget);
    });
  });

  group('the score entry page', () {
    testWidgets('says the flight is a re-flight and loads it by flight', (
      tester,
    ) async {
      final server = _Server();
      await _pump(
        tester,
        server,
        scoreEntryPath(_contest, _pilot, '2', flight: 2),
      );
      expect(
        server.asked.where((u) => u.path.endsWith('/rounds/2/entry')).single,
        isA<Uri>().having(
          (u) => u.queryParameters,
          'query',
          containsPair('flight', '2'),
        ),
      );
      expect(find.text('Re-Flight'), findsOneWidget);
      expect(find.text('Group A Re-Flight 1'), findsOneWidget);
      expect(find.textContaining('This flight is a re-flight'), findsOneWidget);
      expect(
        find.textContaining('Round 2 · Group A Re-Flight 1'),
        findsOneWidget,
      );
    });
  });

  group('the group results button of a scored flight', () {
    Future<void> openResults(
      WidgetTester tester,
      _Server server,
      int flight,
    ) async {
      await _pump(
        tester,
        server,
        scoreEntryPath(_contest, _pilot, '1', flight: flight),
      );
      final button = find.text('See group results');
      await tester.ensureVisible(button);
      await tester.tap(button);
      await tester.pumpAndSettle();
    }

    testWidgets('keeps the original flight, which a re-flight may outscore', (
      tester,
    ) async {
      final server = _Server();
      await openResults(tester, server, 1);
      final asked = server.asked
          .where((u) => u.path.endsWith('/rounds/1/group-results'))
          .single;
      expect(asked.queryParameters, containsPair('flight', '1'));
      expect(find.text('Group A results'), findsOneWidget);
    });

    testWidgets('keeps the re-flight', (tester) async {
      final server = _Server();
      await openResults(tester, server, 2);
      final asked = server.asked
          .where((u) => u.path.endsWith('/rounds/1/group-results'))
          .single;
      expect(asked.queryParameters, containsPair('flight', '2'));
      expect(find.text('Group A Re-Flight 1 results'), findsOneWidget);
    });
  });

  group('the group results', () {
    testWidgets('a re-flight group is headed by its source group', (
      tester,
    ) async {
      await _pump(
        tester,
        _Server(),
        groupResultsPath(_contest, _pilot, '1', flight: 2),
      );
      expect(find.text('Group A Re-Flight 1 results'), findsOneWidget);
      // The claimant's re-flight result and the improved pilot, each with its
      // indicator, and a legend for each.
      expect(find.text('545.5 †'), findsOneWidget);
      expect(find.text('1,000 ‡'), findsOneWidget);
      expect(find.textContaining('† Re-flight result'), findsOneWidget);
      expect(find.textContaining('‡ Improved by a re-flight'), findsOneWidget);
    });

    testWidgets('the original group greys what does not count', (tester) async {
      await _pump(
        tester,
        _Server(),
        groupResultsPath(_contest, _pilot, '1', flight: 1),
      );
      expect(find.text('Group A results'), findsOneWidget);
      // The claimant's original reads as granted, in place of its scores.
      expect(find.text('Re-Flight granted to pilot'), findsOneWidget);
      // The other pilot's original is not the round score: struck through,
      // with the words as well as the strike.
      expect(
        find.text(
          'This flight does not count: the pilot\'s round score is '
          'another flight.',
        ),
        findsOneWidget,
      );
      final struck = tester.widget<Text>(find.text('Sam Chen'));
      expect(struck.style?.decoration, TextDecoration.lineThrough);
      final counted = tester.widget<Text>(find.text('Alex Rivera'));
      expect(counted.style?.decoration, isNot(TextDecoration.lineThrough));
    });
  });

  group('the draft of a re-flight', () {
    test('is kept apart from the original flight\'s', () {
      final store = ScoreDraftStore(MemoryKeyValueStore());
      store.write(_contest, _pilot, 1, const ScoreDraft(time: '5:40'));
      store.write(
        _contest,
        _pilot,
        1,
        flight: 2,
        const ScoreDraft(time: '3:10'),
      );
      expect(store.read(_contest, _pilot, 1)?.time, '5:40');
      expect(store.read(_contest, _pilot, 1, flight: 2)?.time, '3:10');
      store.clear(_contest, _pilot, 1, flight: 2);
      expect(store.read(_contest, _pilot, 1, flight: 2), isNull);
      expect(store.read(_contest, _pilot, 1)?.time, '5:40');
    });
  });
}
