import 'package:flutter_test/flutter_test.dart';
import 'package:soar_score_contest/services/sync/sync_scope_summary.dart';

void main() {
  test('a local-only contest that never synced never reached the service', () {
    expect(const SyncScopeSummary(localOnly: true).neverReachedService, isTrue);
  });

  test('a contest that synced once and is skipped now did reach it', () {
    final summary = SyncScopeSummary(
      localOnly: true,
      lastSyncedAt: DateTime.utc(2026, 12, 1),
    );

    expect(summary.neverReachedService, isFalse);
  });

  test('a syncing contest that has not synced yet has an account', () {
    expect(const SyncScopeSummary().neverReachedService, isFalse);
  });
}
