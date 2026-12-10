import 'package:soar_score_core/soar_score_core.dart';
import 'package:test/test.dart';

void main() {
  test('the cap is 300 and the error is a state refusal with its own code', () {
    final error = PilotLimitError();

    expect(maxPilotsPerDirector, 300);
    expect(error, isA<ContestStateError>());
    expect(error.code, 'pilot_limit_reached');
    expect(error.message, contains('300'));
  });
}
