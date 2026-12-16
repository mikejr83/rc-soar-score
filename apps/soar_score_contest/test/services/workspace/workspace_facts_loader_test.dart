import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:soar_score_api/soar_score_api.dart';
import 'package:soar_score_contest/services/exchange/contest_exchange.dart';
import 'package:soar_score_contest/services/workspace/activity/activity_entry.dart';
import 'package:soar_score_contest/services/workspace/activity/activity_facts.dart';
import 'package:soar_score_contest/services/workspace/publication_facts.dart';
import 'package:soar_score_contest/services/workspace/workspace_fact_source.dart';
import 'package:soar_score_contest/services/workspace/workspace_facts.dart';
import 'package:soar_score_contest/services/workspace/workspace_facts_loader.dart';
import 'package:soar_score_core/soar_score_core.dart';

import '../../support/configuration_fixtures.dart';
import '../../support/matrix_test_support.dart';
import '../../support/workspace_checklist_support.dart';
import '../../support/workspace_facts_support.dart';

http.Response _json(Object body, [int status = 200]) => http.Response(
  jsonEncode(body),
  status,
  headers: {'content-type': 'application/json; charset=utf-8'},
);

/// The matrix fake server plus scores and publication, which each answer with
/// [scoresStatus] and [publication].
Future<WorkspaceFacts> _load({
  int scoresStatus = 200,
  int publicationStatus = 404,
  String publicationErrorCode = 'x',
  int landingTablesStatus = 200,
  int reviewsStatus = 200,
  Map<String, Object?> publication = const {},
  bool offline = false,
  List<String>? requests,
  Contest? contest,
  int auditStatus = 200,
  String? failingAuditAction,
  List<Map<String, Object?>> auditEvents = const [],
  String? actingAccountId,
  ApiClient? publicationClient,
}) {
  final matrix = drawnMatrix();
  final server = MatrixServer(configuration: configRevision(3), matrix: matrix);
  final client = ApiClient(
    baseUrl: Uri.parse('http://localhost'),
    httpClient: MockClient((request) async {
      requests?.add(request.url.toString());
      final path = request.url.path;
      if (path.endsWith('/audit-events')) {
        final failing =
            auditStatus != 200 ||
            request.url.queryParameters['action'] == failingAuditAction;
        return !failing
            ? _json({
                'audit_events': [
                  for (final event in auditEvents)
                    if (request.url.queryParameters['action'] == null ||
                        request.url.queryParameters['action'] ==
                            event['action'])
                      event,
                ],
              })
            : _json({
                'error': {'code': 'boom', 'message': 'Broken.'},
              }, auditStatus == 200 ? 500 : auditStatus);
      }
      if (path.endsWith('/scores')) {
        return scoresStatus == 200
            ? _json(scoresFor(matrix, {(1, 1): at(0)}).toJson())
            : _json({
                'error': {'code': 'boom', 'message': 'Broken.'},
              }, scoresStatus);
      }
      if (path.endsWith('/landing-tables')) {
        return landingTablesStatus == 200
            ? _json({
                'landing_tables': [
                  landingTableView(f5jLandingTableId, 'F5J default').toJson(),
                ],
              })
            : _json({
                'error': {'code': 'boom', 'message': 'Broken.'},
              }, landingTablesStatus);
      }
      if (path.endsWith('/reviews')) {
        return reviewsStatus == 200
            ? _json({'contest_id': matrixContestId, 'reviews': <Object>[]})
            : _json({
                'error': {'code': 'boom', 'message': 'Broken.'},
              }, reviewsStatus);
      }
      if (path.endsWith('/publication')) {
        return _json(
          publicationStatus == 200
              ? publication
              : {
                  'error': {
                    'code': publicationErrorCode,
                    'message': 'No publication.',
                  },
                },
          publicationStatus,
        );
      }
      return server.handle(request);
    }),
  );
  return WorkspaceFactsLoader.load(
    client,
    contest ?? matrixContest(state: LifecycleState.running),
    publicationClient: publicationClient,
    isOffline: offline,
    actingAccountId: actingAccountId,
  );
}

/// An exchange that only knows which contests are inspection copies.
class _InspectionExchange implements ContestExchange {
  _InspectionExchange(this.ids, {this.fails = false});

  final Set<String> ids;
  final bool fails;

  @override
  Future<Set<Id>> inspectionContests() async {
    if (fails) {
      throw StateError('markers unreadable');
    }
    return {for (final i in ids) Id.parse(i)};
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  test('loads the facts without fetching the contest again', () async {
    final requests = <String>[];
    final facts = await _load(requests: requests);
    expect(facts.hasMatrix, isTrue);
    expect(facts.latestScore?.roundOrdinal, 1);
    expect(facts.publication, PublicationFacts.notPublished);
    expect(facts.unavailable, isEmpty);
    expect(facts.landingTableName, 'F5J default');
    expect(facts.disciplineLabel, 'F5J');
    expect(facts.isOffline, isFalse);
    expect(
      requests.where((path) => path.endsWith('/contests/$matrixContestId')),
      isEmpty,
    );
  });

  group('publication events come from the publication client', () {
    ApiClient hosted(List<String> requests, int status) => ApiClient(
      baseUrl: Uri.parse('http://hosted'),
      httpClient: MockClient((request) async {
        requests.add(request.url.toString());
        return status == 200
            ? _json({'audit_events': <Object>[]})
            : _json({
                'error': {'code': 'x', 'message': 'no'},
              }, status);
      }),
    );

    test('only the publication audit read goes to the hosted client', () async {
      final hostedRequests = <String>[];
      final localRequests = <String>[];
      final facts = await _load(
        requests: localRequests,
        publicationClient: hosted(hostedRequests, 200),
      );
      final hostedUris = hostedRequests.map(Uri.parse).toList();
      // The hosted client is asked for the publication, its events and the
      // open reviews, which it holds.
      expect(
        hostedUris.map((uri) => uri.path.split('/').skip(5).join('/')),
        unorderedEquals(['publication', 'audit-events', 'reviews']),
      );
      final hostedAudit = hostedUris.singleWhere(
        (uri) => uri.path.endsWith('/audit-events'),
      );
      expect(hostedAudit.queryParameters['action'], 'PublicationAttempt');
      // The local client is not asked for them.
      final localAudit = localRequests
          .map(Uri.parse)
          .where((uri) => uri.path.endsWith('/audit-events'));
      expect(localAudit, isNotEmpty);
      expect(
        localAudit.map((uri) => uri.queryParameters['action']),
        isNot(contains('PublicationAttempt')),
      );
      expect(facts.activity, isNot(ActivityFacts.unavailable));
    });

    for (final status in [401, 404]) {
      test('a $status there is no events, not an unavailable card', () async {
        final facts = await _load(
          publicationClient: hosted(<String>[], status),
        );
        expect(facts.activity, isNot(ActivityFacts.unavailable));
      });
    }

    test('another failure there makes the activity unavailable', () async {
      final facts = await _load(publicationClient: hosted(<String>[], 500));
      expect(facts.activity, ActivityFacts.unavailable);
    });
  });

  test('reads a publication', () async {
    final facts = await _load(
      publicationStatus: 200,
      publication: const {
        'visibility': 'Unlisted',
        'published_at': '2026-10-18T12:00:00.000Z',
      },
      offline: true,
    );
    expect(facts.publication.visibility, PublicationVisibility.unlisted);
    expect(facts.isOffline, isTrue);
  });

  test('a failed review read is listed, not read as no requests', () async {
    final facts = await _load(reviewsStatus: 500);
    expect(facts.unavailable, {WorkspaceFactSource.reviews});
    expect(facts.openReviews, isEmpty);
    expect(facts.hasMatrix, isTrue);
  });

  test('a contest the service does not know has no reviews', () async {
    final facts = await _load(reviewsStatus: 404);
    expect(facts.unavailable, isEmpty);
    expect(facts.openReviews, isEmpty);
  });

  test(
    'an inspection copy reads no live reviews and is not unavailable',
    () async {
      ContestExchange.current = _InspectionExchange({matrixContestId});
      addTearDown(() => ContestExchange.current = null);
      final requests = <String>[];

      final facts = await _load(reviewsStatus: 500, requests: requests);

      expect(requests.where((path) => path.endsWith('/reviews')), isEmpty);
      expect(facts.unavailable, isEmpty);
      expect(facts.openReviews, isEmpty);
    },
  );

  test(
    'a contest that is not an inspection copy still reads its reviews',
    () async {
      ContestExchange.current = _InspectionExchange({Id.create().value});
      addTearDown(() => ContestExchange.current = null);

      final facts = await _load(reviewsStatus: 500);

      expect(facts.unavailable, {WorkspaceFactSource.reviews});
    },
  );

  test('unreadable inspection markers make no hosted review read', () async {
    ContestExchange.current = _InspectionExchange({}, fails: true);
    addTearDown(() => ContestExchange.current = null);
    final requests = <String>[];

    final facts = await _load(requests: requests);

    expect(requests.where((path) => path.endsWith('/reviews')), isEmpty);
    expect(facts.unavailable, {WorkspaceFactSource.reviews});
    expect(facts.openReviews, isEmpty);
  });

  test('a normal contest makes exactly one hosted review read', () async {
    ContestExchange.current = _InspectionExchange({});
    addTearDown(() => ContestExchange.current = null);
    final requests = <String>[];

    await _load(requests: requests);

    expect(requests.where((path) => path.endsWith('/reviews')), hasLength(1));
  });

  test('a 401 on the review read is unavailable, not no reviews', () async {
    final facts = await _load(reviewsStatus: 401);
    expect(facts.unavailable, {WorkspaceFactSource.reviews});
    expect(facts.openReviews, isEmpty);
  });

  test('a failed scores read is listed and the rest still loads', () async {
    final facts = await _load(scoresStatus: 500);
    expect(facts.unavailable, {WorkspaceFactSource.scores});
    expect(facts.rounds, isEmpty);
    expect(facts.hasMatrix, isTrue);
  });

  test(
    'a 401 publication read asks for a sign-in, not a failed read',
    () async {
      final facts = await _load(publicationStatus: 401);
      expect(facts.publication, PublicationFacts.signInRequired);
      expect(facts.publication.needsSignIn, isTrue);
    },
  );

  test('a failed publication read is unknown, not unpublished', () async {
    final facts = await _load(publicationStatus: 500);
    expect(facts.unavailable, {WorkspaceFactSource.publication});
    expect(facts.publication, PublicationFacts.unknown);
  });

  test(
    'a 409 publishing_not_available is unsupported, not a failed read',
    () async {
      final facts = await _load(
        publicationStatus: 409,
        publicationErrorCode: 'publishing_not_available',
      );
      expect(facts.publication, PublicationFacts.unsupported);
      expect(facts.unavailable, isEmpty);
      expect(facts.nextStepFactsUnavailable, isFalse);
    },
  );

  test('another 409 on the publication read is still a failed read', () async {
    final facts = await _load(
      publicationStatus: 409,
      publicationErrorCode: 'stale_results',
    );
    expect(facts.publication, PublicationFacts.unknown);
    expect(facts.unavailable, {WorkspaceFactSource.publication});
    expect(facts.nextStepFactsUnavailable, isTrue);
  });

  test(
    'a failed landing-table read is listed and the rest still loads',
    () async {
      final facts = await _load(landingTablesStatus: 500);
      expect(facts.unavailable, {WorkspaceFactSource.landingTables});
      expect(facts.landingTableName, isNull);
      expect(facts.disciplineLabel, 'F5J');
      expect(facts.hasMatrix, isTrue);
    },
  );

  group('audit trail', () {
    final director = '019c0000-0000-7000-8000-0000000000b1';
    Map<String, Object?> event(String transition, String at) => {
      'id': Id.create().value,
      'entity_type': 'Contest',
      'entity_id': matrixContestId,
      'action': 'StateTransition',
      'transition': transition,
      'actor_id': director,
      'authority': 'Director',
      'server_timestamp': at,
      'outcome': 'Success',
    };

    test('a locked contest gets the lock time and "you"', () async {
      final facts = await _load(
        contest: matrixContest(
          state: LifecycleState.running,
          lock: AdminLock.locked,
        ),
        auditEvents: [event('lock', '2026-10-18T15:00:00.000Z')],
        actingAccountId: director,
      );

      expect(facts.lockedAt, DateTime.utc(2026, 10, 18, 15));
      expect(facts.lockedBy, 'you');
      expect(facts.unavailable, isEmpty);
    });

    test(
      'a failed audit read leaves the facts null and the rest loads',
      () async {
        final facts = await _load(
          contest: matrixContest(
            state: LifecycleState.running,
            lock: AdminLock.locked,
          ),
          auditStatus: 500,
          actingAccountId: director,
        );

        expect(facts.lockedAt, isNull);
        expect(facts.lockedBy, isNull);
        expect(facts.unavailable, isEmpty);
        expect(facts.hasMatrix, isTrue);
      },
    );

    test(
      'an open, running contest reads the trail by action for transitions and '
      'activity',
      () async {
        final requests = <String>[];
        await _load(requests: requests);

        final uris = requests.map(Uri.parse).toList();
        final auditReads = uris
            .where((u) => u.path.endsWith('/audit-events'))
            .toList();
        expect(auditReads, hasLength(5));
        expect(
          {for (final u in auditReads) u.queryParameters['action']},
          {
            'StateTransition',
            'ConfigurationSaved',
            'MatrixDrawn',
            'ScoreAttempt',
            'PublicationAttempt',
          },
        );
      },
    );

    test('the newest events become activity lines', () async {
      final facts = await _load(
        auditEvents: [
          event('lock', '2026-10-18T15:00:00.000Z'),
          event('openScoring', '2026-10-18T09:00:00.000Z'),
        ],
        actingAccountId: director,
      );

      expect(facts.activity.failed, isFalse);
      expect(facts.activity.entries.map((e) => e.kind), [
        ActivityKind.lock,
        ActivityKind.openScoring,
      ]);
      expect(facts.activity.entries.every((e) => e.byYou), isTrue);
    });

    for (final action in [
      'ConfigurationSaved',
      'MatrixDrawn',
      'ScoreAttempt',
    ]) {
      test('a failed $action read fails the activity but keeps the transition '
          'facts', () async {
        final facts = await _load(
          contest: matrixContest(
            state: LifecycleState.running,
            lock: AdminLock.locked,
          ),
          auditEvents: [event('lock', '2026-10-18T15:00:00.000Z')],
          failingAuditAction: action,
          actingAccountId: director,
        );

        expect(facts.lockedAt, DateTime.utc(2026, 10, 18, 15));
        expect(facts.activity, ActivityFacts.unavailable);
        expect(facts.unavailable, isEmpty);
      });
    }

    test('a failed publication read keeps the transition facts and fails the '
        'activity', () async {
      final facts = await _load(
        contest: matrixContest(
          state: LifecycleState.running,
          lock: AdminLock.locked,
        ),
        auditEvents: [event('lock', '2026-10-18T15:00:00.000Z')],
        failingAuditAction: 'PublicationAttempt',
        actingAccountId: director,
      );

      expect(facts.lockedAt, DateTime.utc(2026, 10, 18, 15));
      expect(facts.lockedBy, 'you');
      expect(facts.activity, ActivityFacts.unavailable);
      expect(facts.unavailable, isEmpty);
    });

    test('a failed audit read marks only the activity as failed', () async {
      final facts = await _load(auditStatus: 500);

      expect(facts.activity, ActivityFacts.unavailable);
      expect(facts.unavailable, isEmpty);
      expect(facts.hasMatrix, isTrue);
    });
  });
}
