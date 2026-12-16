import 'package:soar_score_core/soar_score_core.dart';
import 'package:test/test.dart';

import 'handler_test_support.dart';

final _account = Id.parse('019c0000-0000-7000-8000-000000000001');
final _contestId = Id.parse('019c0000-0000-7000-8000-00000000c001');
final _reviewId = Id.parse('019c0000-0000-7000-8000-00000000d001');

/// The harness has a repository without the hosted-only tables, like the
/// embedded instance on a Windows installation.
void main() {
  for (final decision in ['approve', 'reject', 'supersede']) {
    test('$decision answers 409 backend_only on an installation', () async {
      final api = HandlerHarness(_account);
      api.contests.replace(
        Contest(
          id: _contestId,
          name: 'Summer Open',
          startDateTime: DateTime.utc(2026, 10, 17, 14),
          endDateTime: DateTime.utc(2026, 10, 18, 22),
          timezone: 'America/Denver',
          ownerAccountId: _account,
          createdAt: DateTime.utc(2026, 9),
          updatedAt: DateTime.utc(2026, 9),
        ),
      );
      final response = await api.send(
        'POST',
        '/contests/${_contestId.value}/reviews/${_reviewId.value}/decision',
        body: {'decision': decision},
      );

      expect(response.statusCode, 409);
      expect((await api.errorOf(response))['code'], 'backend_only');
    });
  }
}
