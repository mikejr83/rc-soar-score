import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:soar_score_api/soar_score_api.dart';
import 'package:soar_score_self_score/data/api_self_score_repository.dart';
import 'package:soar_score_self_score/data/self_score_repository.dart';
import 'package:soar_score_self_score/models/guest_session.dart';
import 'package:soar_score_self_score/models/score_review.dart';
import 'package:soar_score_self_score/session/guest_session_store.dart';

http.Response _json(Object body, [int status = 200]) => http.Response(
  jsonEncode(body),
  status,
  headers: {'content-type': 'application/json; charset=utf-8'},
);

Map<String, Object?> _review({
  String status = 'submitted',
  String? decisionMessage,
}) => {
  'id': 'r1',
  'status': status,
  'components': {'time_flown': 570},
  'message': 'Timer started late',
  'base_score_revision': 7,
  'requested_by': 'helper',
  'requested_at': '2026-12-15T10:00:00Z',
  'decision_message': decisionMessage,
};

ApiSelfScoreRepository _repository(
  http.Response Function(http.Request request) respond, {
  String role = 'pilot',
}) {
  final sessions = MemoryGuestSessionStore()
    ..write(
      GuestSession(
        contestId: 'c',
        contestName: 'Summer Heater 2026',
        pilotId: '019c0000-0000-7000-8000-000000000001',
        pilotName: 'Alex Rivera',
        token: 'session-1',
        role: role,
        expiresAt: DateTime.utc(2099),
      ),
    );
  return ApiSelfScoreRepository(
    ApiClient(
      baseUrl: Uri.parse('http://localhost:8080'),
      httpClient: MockClient((request) async => respond(request)),
      tokenProvider: () async => 'session-1',
    ),
    sessions,
  );
}

const _submission = ReviewSubmission(
  contestId: 'c',
  pilotId: 'p',
  round: 2,
  clientMutationId: 'review-p-2-1',
  baseScoreRevision: 7,
  components: {'time_flown': 570},
  message: 'Timer started late',
);

void main() {
  group('scoreReview', () {
    test('maps an open request and the score it starts from', () async {
      String? path;
      final review = await _repository((request) {
        path = '${request.url.path}?${request.url.query}';
        return _json({
          'round': 2,
          'score_revision': 7,
          'components': {'time_flown': 540},
          'available': false,
          'unavailable_code': 'review_already_open',
          'review': _review(),
        });
      }).scoreReview('c', 'p', 2);
      expect(path, '/api/v1/self-scoring/rounds/2/review?flight=1');
      expect(review.scoreRevision, 7);
      expect(review.available, isFalse);
      expect(review.components, {'time_flown': 540});
      expect(review.request!.status, ReviewStatus.open);
      expect(review.request!.requestedBy, 'helper');
      expect(review.request!.message, 'Timer started late');
    });

    test('maps a locked score that still takes a request', () async {
      final review = await _repository(
        (_) => _json({
          'round': 2,
          'score_revision': 7,
          'components': {'time_flown': 540},
          'available': true,
          'locked': true,
        }),
      ).scoreReview('c', 'p', 2);
      expect(review.available, isTrue);
      expect(review.locked, isTrue);
      expect(review.unavailable, isNull);
    });

    test('an answer with no locked flag is not locked', () async {
      final review = await _repository(
        (_) => _json({
          'round': 2,
          'score_revision': 7,
          'components': {'time_flown': 540},
          'available': true,
        }),
      ).scoreReview('c', 'p', 2);
      expect(review.locked, isFalse);
    });

    test('maps the unavailable codes', () async {
      Future<ReviewUnavailable?> reason(String code) async =>
          (await _repository(
            (_) => _json({
              'round': 2,
              'score_revision': 7,
              'components': <String, Object?>{},
              'available': false,
              'unavailable_code': code,
            }),
          ).scoreReview('c', 'p', 2)).unavailable;
      expect(
        await reason('review_requests_disabled'),
        ReviewUnavailable.disabled,
      );
      expect(await reason('round_locked'), ReviewUnavailable.locked);
      expect(await reason('review_closed'), ReviewUnavailable.closed);
      expect(await reason('review_not_available'), ReviewUnavailable.noScore);
      expect(await reason('scoring_closed'), ReviewUnavailable.other);
    });

    test('a rejected request carries the director message', () async {
      final review = await _repository(
        (_) => _json({
          'round': 2,
          'score_revision': 7,
          'components': {'time_flown': 540},
          'available': false,
          'unavailable_code': 'review_closed',
          'review': _review(status: 'rejected', decisionMessage: 'No'),
        }),
      ).scoreReview('c', 'p', 2);
      expect(review.request!.status, ReviewStatus.rejected);
      expect(review.request!.decisionMessage, 'No');
    });

    test('a helper reads the review of the pilot they act for', () async {
      String? path;
      await _repository(
        (request) {
          path = request.url.path;
          return _json({
            'round': 2,
            'score_revision': 0,
            'components': <String, Object?>{},
            'available': true,
          });
        },
        role: 'helper',
      ).scoreReview('c', '019c0000-0000-7000-8000-000000000001', 2);
      expect(
        path,
        '/api/v1/self-scoring/pilots/019c0000-0000-7000-8000-000000000001'
        '/rounds/2/review',
      );
    });
  });

  group('requestReview', () {
    test('sends the id, revision, values, note and flight', () async {
      Map<String, Object?>? body;
      final result = await _repository((request) {
        body = jsonDecode(request.body) as Map<String, Object?>;
        return _json({'review': _review()}, 201);
      }).requestReview(_submission);
      expect(body, {
        'client_mutation_id': 'review-p-2-1',
        'base_score_revision': 7,
        'components': {'time_flown': 570},
        'message': 'Timer started late',
        'flight': 1,
      });
      expect(result, isA<ReviewAccepted>());
      expect((result as ReviewAccepted).request.status, ReviewStatus.open);
    });

    test('a refusal carries the server code', () async {
      final result = await _repository(
        (_) => _json({
          'error': {'code': 'review_already_open', 'message': 'open'},
        }, 409),
      ).requestReview(_submission);
      expect((result as ReviewRefused).code, 'review_already_open');
    });

    test('a validation refusal carries the fields the server named', () async {
      final result = await _repository(
        (_) => _json({
          'code': 'validation_failed',
          'message': 'the message is too long',
          'field_errors': [
            {'field': 'message', 'code': 'out_of_range'},
          ],
        }, 400),
      ).requestReview(_submission);
      expect((result as ReviewRefused).code, 'validation_failed');
      expect(result.fields, {'message'});
    });

    test('a refusal with no code is still a refusal', () async {
      final result = await _repository((_) => http.Response('Bad request', 400))
          .requestReview(_submission);
      expect(result, isA<ReviewRefused>());
    });

    test('a server fault or a lost connection is sent again', () async {
      await expectLater(
        _repository((_) => http.Response('', 503)).requestReview(_submission),
        throwsA(isA<SelfScoreOfflineException>()),
      );
      await expectLater(
        _repository((_) => throw http.ClientException('offline'))
            .requestReview(_submission),
        throwsA(isA<SelfScoreOfflineException>()),
      );
    });

    test('a 401 ends the session', () async {
      final result = await _repository((_) => http.Response('', 401))
          .requestReview(_submission);
      expect((result as ReviewRefused).code, 'session_invalid');
    });
  });
}
