import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;

/// Arms the web E2E server over HTTP.
Future<void> armFailNextWrite() async {
  const apiBase = String.fromEnvironment('SOAR_SCORE_API_BASE_URL');
  final armed = await http.post(Uri.parse('$apiBase/__e2e/fail-next-write'));
  expect(armed.statusCode, 200);
}
