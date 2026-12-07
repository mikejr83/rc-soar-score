import 'package:flutter_test/flutter_test.dart';
import 'package:http/testing.dart';
import 'package:soar_score_api/soar_score_api.dart';
import 'package:soar_score_contest/services/matrix/matrix_page_data.dart';

import '../../support/matrix_test_support.dart';

void main() {
  final id = contestId;

  MatrixServer serverWithReFlight() {
    final drawn = drawnMatrixWithReFlight();
    return MatrixServer(
      configuration: matrixConfiguration(),
      matrix: drawn.matrix,
    )..reFlights.add(drawn.reFlight);
  }

  ApiClient clientOf(MatrixServer server) => ApiClient(
    baseUrl: Uri.parse('http://localhost'),
    httpClient: MockClient(server.handle),
  );

  test('carries the contest\'s re-flights with the matrix', () async {
    final data = await MatrixPageData.load(clientOf(serverWithReFlight()), id);
    expect(data.reFlights, hasLength(1));
  });

  test(
    'a failed re-flight read fails the load, and a retry recovers',
    () async {
      final server = serverWithReFlight()..reFlightsStatus = 500;
      final client = clientOf(server);

      // Without the re-flights the matrix would read as one with none: its
      // re-flight groups as ordinary ones, a cancelled group as printable.
      await expectLater(
        MatrixPageData.load(client, id),
        throwsA(isA<ApiHttpError>()),
      );
      await expectLater(
        MatrixPageData.forContest(client, matrixContest()),
        throwsA(isA<ApiHttpError>()),
      );

      server.reFlightsStatus = 200;
      final data = await MatrixPageData.load(client, id);
      expect(data.reFlights, hasLength(1));
    },
  );
}
