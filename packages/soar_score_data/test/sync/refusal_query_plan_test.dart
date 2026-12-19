import 'package:soar_score_data/soar_score_data.dart';
import 'package:test/test.dart';

/// The status of a refusal (#499) is one probe of the accepted history per
/// open refusal, not a scan of it: the sync page and the status chip ask on
/// every refresh, and an offline installation's history only grows.
void main() {
  test('the superseded probe uses the partial index, not a scan', () async {
    final db = createInMemoryDatabase();
    addTearDown(db.close);
    final plan = await db
        .customSelect(
          'EXPLAIN QUERY PLAN SELECT id FROM mutation_records '
          "WHERE outcome = 'Rejected' AND contest_id = 'c' "
          'AND acknowledged_at IS NULL AND ${DriftSyncStore.supersededBySql}',
        )
        .get();
    final details = [for (final row in plan) row.read<String>('detail')];
    // The probe is the correlated subquery, aliased n.
    final probe = details.where(
      (d) => RegExp(r'^(SEARCH|SCAN) n\b').hasMatch(d),
    );
    expect(
      probe.any((d) => d.contains('mutation_records_entity_accepted')),
      isTrue,
      reason: details.join('\n'),
    );
    expect(probe, isNotEmpty);
    expect(probe.any((d) => d.startsWith('SCAN')), isFalse);
  });
}
