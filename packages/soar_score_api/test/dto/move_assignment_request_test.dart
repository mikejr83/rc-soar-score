import 'package:soar_score_api/soar_score_api.dart';
import 'package:soar_score_core/soar_score_core.dart';
import 'package:test/test.dart';

void main() {
  group('MoveAssignmentRequest JSON round-trip', () {
    test('reason absent serializes to null', () {
      final request = MoveAssignmentRequest(
        id: Id.parse('019c0000-0000-7000-8000-000000000001'),
        group: 2,
      );
      final json = request.toJson();
      expect(json['reason'], isNull);
      expect(json['override_locks'], false);

      final decoded = MoveAssignmentRequest.fromJson(json);
      expect(decoded.reason, isNull);
      expect(decoded.overrideLocks, false);
    });

    test('empty string reason serializes to empty string', () {
      final request = MoveAssignmentRequest(
        id: Id.parse('019c0000-0000-7000-8000-000000000001'),
        group: 2,
        reason: '',
      );
      final json = request.toJson();
      expect(json['reason'], '');

      final decoded = MoveAssignmentRequest.fromJson(json);
      expect(decoded.reason, '');
    });

    test('overrideLocks serializes to override_locks', () {
      final request = MoveAssignmentRequest(
        id: Id.parse('019c0000-0000-7000-8000-000000000001'),
        group: 2,
        overrideLocks: true,
      );
      final json = request.toJson();
      expect(json['override_locks'], true);

      final decoded = MoveAssignmentRequest.fromJson(json);
      expect(decoded.overrideLocks, true);
    });
  });
}
