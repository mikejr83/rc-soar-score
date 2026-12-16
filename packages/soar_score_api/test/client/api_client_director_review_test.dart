import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:soar_score_api/soar_score_api.dart';
import 'package:soar_score_core/soar_score_core.dart';
import 'package:test/test.dart';

void main() {
  final contest = Id.create();
  final review = Id.create();
  late http.Request seen;

  ApiClient clientFor(http.Response Function(http.Request) respond) {
    final client = ApiClient(
      baseUrl: Uri.parse('http://localhost:8085'),
      httpClient: MockClient((request) async {
        seen = request;
        return respond(request);
      }),
    );
    addTearDown(client.close);
    return client;
  }

  const headers = {'content-type': 'application/json; charset=utf-8'};

  test('directorReviews GETs the open reviews of the contest', () async {
    final client = clientFor(
      (_) => http.Response(
        jsonEncode({'contest_id': contest.value, 'reviews': <Object?>[]}),
        200,
        headers: headers,
      ),
    );
    final answer = await client.directorReviews(contest);
    expect(seen.method, 'GET');
    expect(seen.url.path, '/api/v1/contests/${contest.value}/reviews');
    expect(answer.reviews, isEmpty);
  });

  test('decideReview POSTs the decision and reads the answer', () async {
    final client = clientFor(
      (_) => http.Response(
        jsonEncode({
          'id': review.value,
          'state': 'Rejected',
          'decided_at': '2026-12-14T22:00:00.000Z',
          'decision_message': 'Log shows 540.',
          'score_revision': 2,
          'official_score_id': null,
          'replayed': false,
          'public_update_warning': 'The public results are behind.',
        }),
        201,
        headers: headers,
      ),
    );
    final answer = await client.decideReview(
      contest,
      review,
      const DecideReviewRequest(
        decision: ReviewDecisionOutcome.reject,
        message: 'Log shows 540.',
      ),
    );
    expect(seen.method, 'POST');
    expect(
      seen.url.path,
      '/api/v1/contests/${contest.value}/reviews/${review.value}/decision',
    );
    expect(jsonDecode(seen.body), {
      'decision': 'reject',
      'message': 'Log shows 540.',
    });
    expect(answer.state, ReviewRequestState.rejected);
    expect(answer.decisionMessage, 'Log shows 540.');
    expect(answer.replayed, isFalse);
    expect(answer.publicUpdateWarning, 'The public results are behind.');
  });
}
