import 'package:soar_score_core/soar_score_core.dart';
import 'package:test/test.dart';

import 'handler_test_support.dart';

final _account = Id.parse('019c0000-0000-7000-8000-000000000001');
final _contestId = Id.parse('019c0000-0000-7000-8000-00000000c001');
final _conflictId = Id.parse('019c0000-0000-7000-8000-00000000d001');

void main() {
  group('a director who does not own the contest', () {
    late TwoAccountApi two;
    setUp(() => two = TwoAccountApi()..storeContest(_contestId));

    test(
      'cannot read waiting submissions',
      () => two.expectDenied(
        two.outsiderApi,
        'GET',
        '/contests/${_contestId.value}/submissions/waiting',
      ),
    );

    test(
      'cannot read kept submissions',
      () => two.expectDenied(
        two.outsiderApi,
        'GET',
        '/contests/${_contestId.value}/submissions/conflicts',
      ),
    );

    test(
      'cannot acknowledge one',
      () => two.expectDenied(
        two.outsiderApi,
        'POST',
        '/contests/${_contestId.value}/submissions/conflicts/${_conflictId.value}/acknowledge',
      ),
    );
  });

  test('an unknown contest is a 404', () async {
    final api = HandlerHarness(_account);

    final response = await api.send(
      'GET',
      '/contests/${_contestId.value}/submissions/waiting',
    );

    expect(response.statusCode, 404);
  });
}
