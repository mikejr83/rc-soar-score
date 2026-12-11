import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:shelf/shelf.dart';
import 'package:soar_score_contest/server/fail_next_write.dart';

void main() {
  late FailNextWrite fault;
  late List<String> reached;
  late Handler handler;

  setUp(() {
    fault = FailNextWrite();
    reached = [];
    handler = fault.middleware((request) {
      reached.add(request.method);
      return Response.ok('done');
    });
  });

  Future<Response> send(String method) async => await handler(
    Request(method, Uri.parse('http://127.0.0.1/api/v1/landing-tables')),
  );

  test('passes every write until armed', () async {
    for (final method in ['POST', 'PUT', 'PATCH', 'DELETE']) {
      expect((await send(method)).statusCode, 200);
    }
    expect(reached, ['POST', 'PUT', 'PATCH', 'DELETE']);
  });

  for (final method in ['POST', 'PUT', 'PATCH', 'DELETE']) {
    test('fails exactly one $method once armed', () async {
      fault.arm();

      final failed = await send(method);

      expect(failed.statusCode, 503);
      final body = jsonDecode(await failed.readAsString()) as Map;
      expect((body['error'] as Map)['code'], 'unavailable');
      expect(reached, isEmpty);
      expect((await send(method)).statusCode, 200);
      expect(reached, [method]);
    });
  }

  test('passes reads while armed, and still fails the next write', () async {
    fault.arm();

    for (final method in ['GET', 'HEAD', 'OPTIONS']) {
      expect((await send(method)).statusCode, 200);
    }

    expect((await send('POST')).statusCode, 503);
  });
}
