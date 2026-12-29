import 'package:flutter_test/flutter_test.dart';
import 'package:soar_score_self_score/services/flight_time_input.dart';

void main() {
  test('typed is the inverse of parse', () {
    for (final seconds in [0.0, 59.0, 390.4, 600.0, 1800.0, 725.3]) {
      expect(
        FlightTimeInput.parse(FlightTimeInput.typed(seconds)).seconds,
        seconds,
      );
    }
    expect(FlightTimeInput.typed(390.4), '630.4');
    expect(FlightTimeInput.typed(600), '1000');
  });

  test('reads compact minutes and seconds', () {
    expect(FlightTimeInput.parse('630').seconds, 390);
    expect(FlightTimeInput.parse('630.4').seconds, 390.4);
    expect(FlightTimeInput.parse('45').seconds, 45);
  });

  test('rejects seconds over 59 and non-numeric text', () {
    expect(FlightTimeInput.parse('675').isValid, false);
    expect(FlightTimeInput.parse('675').error, isNotNull);
    expect(FlightTimeInput.parse('6:30').error, isNotNull);
  });

  test('reads a decimal comma like a full stop', () {
    expect(FlightTimeInput.parse('630.4').seconds, 390.4);
    expect(FlightTimeInput.parse('630,4').seconds, 390.4);
    expect(FlightTimeInput.parse('630,25', decimals: 2).seconds, 390.25);
  });

  test('a comma time with too many decimals gets the precision error', () {
    for (final decimals in [0, 1, 2]) {
      final comma = FlightTimeInput.parse('630,456', decimals: decimals);
      final stop = FlightTimeInput.parse('630.456', decimals: decimals);
      expect(comma.isValid, false);
      expect(comma.error, contains('This contest times'));
      expect(comma.error, stop.error);
    }
  });

  test('rejects text with two separators', () {
    for (final text in ['6,30,4', '6.30.4', '6,30.4', '6.30,4', '630,,4']) {
      final input = FlightTimeInput.parse(text, decimals: 3);
      expect(input.isValid, false, reason: text);
      expect(input.error, isNotNull, reason: text);
    }
  });

  test('empty input is neither valid nor an error', () {
    final input = FlightTimeInput.parse(' ');
    expect(input.isValid, false);
    expect(input.error, isNull);
  });

  test('formats as m:ss with optional tenths', () {
    expect(FlightTimeInput.format(390), '6:30');
    expect(FlightTimeInput.format(390.4), '6:30.4');
  });
}
