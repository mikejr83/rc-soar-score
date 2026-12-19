import 'package:soar_score_core/soar_score_core.dart';
import 'package:test/test.dart';

/// The JSON shape of a stored calculated flight: `late_penalty` is emitted
/// for every discipline and read back nullably, so results stored before the
/// field existed still parse.
void main() {
  final scored = CalculatedFlight(
    outcome: FlightOutcome.scored,
    rawScore: 470,
    flightPoints: 500,
    landingBonus: 0,
    heightPenalty: 0,
    latePenalty: 30,
    flightPenalty: 0,
    lateLanding: true,
  );

  test('the JSON carries the late penalty and round-trips', () {
    final json = scored.toJson();
    expect(json['late_penalty'], 30);

    final parsed = CalculatedFlight.fromJson(json);
    expect(parsed, scored);
    expect(parsed.latePenalty, 30);
  });

  test('a stored result without the key parses with a zero late penalty', () {
    final legacy = scored.toJson()..remove('late_penalty');

    final parsed = CalculatedFlight.fromJson(legacy);
    expect(parsed.latePenalty, 0);
    expect(parsed, isNot(scored));
    // Everything else survives.
    expect(parsed.rawScore, scored.rawScore);
    expect(parsed.flightPoints, scored.flightPoints);
    expect(parsed.lateLanding, scored.lateLanding);
    expect(parsed.zeroReasons, scored.zeroReasons);
  });

  test('equality includes the late penalty', () {
    final withoutPenalty = CalculatedFlight(
      outcome: FlightOutcome.scored,
      rawScore: 470,
      flightPoints: 500,
      landingBonus: 0,
      flightPenalty: 0,
      lateLanding: true,
    );

    expect(withoutPenalty.latePenalty, 0);
    expect(withoutPenalty, isNot(scored));
    expect(scored, scored);
  });

  test('CalculatedFlight.from copies the late penalty of each result', () {
    // An F3J late landing carries its fixed 30 points into the calculated
    // flight.
    final f3j = F3jProfile().calculate({
      'time_flown': 500,
      'late_landing': true,
    }, landingBonus: 50);
    final fromF3j = CalculatedFlight.from(f3j);
    expect(fromF3j.latePenalty, 30);
    expect(fromF3j.lateLanding, isTrue);
    expect(fromF3j.rawScore, 470);
    expect(CalculatedFlight.fromJson(fromF3j.toJson()), fromF3j);

    // The other duration disciplines have no late landing penalty.
    final f5j = F5jProfile().calculate({
      'time_flown': 500,
      'late_landing': true,
      'launch_height': 1000,
    });
    expect(f5j.latePenalty, 0);
    expect(CalculatedFlight.from(f5j).latePenalty, 0);

    final ales = AlesProfile().calculate({'time_flown': 500});
    expect(ales.latePenalty, 0);
    expect(CalculatedFlight.from(ales).latePenalty, 0);

    final thermal = ThermalProfile().calculate({'time_flown': 500});
    expect(thermal.latePenalty, 0);
    expect(CalculatedFlight.from(thermal).latePenalty, 0);
  });
}
