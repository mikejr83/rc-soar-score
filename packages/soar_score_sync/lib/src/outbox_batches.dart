import 'dart:convert';

import 'package:soar_score_core/soar_score_core.dart';
import 'package:soar_score_api/soar_score_api.dart';

import 'sync_mappers.dart';

/// Room left in a request for what changes between batches: the cursor's
/// digits and the first-upload flag.
const int exchangeEnvelopeMargin = 1024;

/// The outbox cut into exchanges that each fit the service's limits.
class OutboxBatches {
  const OutboxBatches(this.batches, this.oversized);

  /// Dependency-ordered batches; their concatenation is [pending] without the
  /// [oversized] mutations.
  final List<List<MutationRecord>> batches;

  /// Mutations that exceed the byte limit even alone. They can never be sent.
  final List<MutationRecord> oversized;
}

/// Cuts [pending] (already in dependency order) into batches of at most
/// [maxMutations] mutations whose whole request body stays within
/// [maxBytes].
///
/// [envelopeBytes] is the UTF-8 length of the request with no mutations (its
/// scope, versions and cursor). A batch's size is that plus the exact length
/// of each mutation as it is serialized and the commas between them, with
/// [exchangeEnvelopeMargin] to spare. Multibyte text counts in bytes.
///
/// A mutation is [oversized] only when the exact request that carries it
/// alone ([soloBytes]) exceeds [maxBytes]; one that fits only without the
/// margin goes in a batch of its own.
OutboxBatches splitOutbox(
  List<MutationRecord> pending, {
  required int envelopeBytes,
  required int Function(MutationRecord mutation) soloBytes,
  int maxBytes = syncExchangeMaxBodyBytes,
  int maxMutations = syncExchangeMaxMutations,
}) {
  final room = maxBytes - envelopeBytes - exchangeEnvelopeMargin;
  final batches = <List<MutationRecord>>[];
  final oversized = <MutationRecord>[];
  var current = <MutationRecord>[];
  var used = 0;

  int sizeOf(MutationRecord m) =>
      utf8.encode(jsonEncode(mutationToDto(m).toJson())).length;

  void flush() {
    if (current.isNotEmpty) batches.add(current);
    current = <MutationRecord>[];
    used = 0;
  }

  // The records of one operation (an aggregate) are one unit: the service
  // decides them together, so a request carries all of them or none. A unit
  // takes the place of its first record.
  final units = <List<MutationRecord>>[];
  final byAggregate = <Id, List<MutationRecord>>{};
  for (final mutation in pending) {
    final aggregate = mutation.aggregateId;
    final unit = aggregate == null ? null : byAggregate[aggregate];
    if (unit != null) {
      unit.add(mutation);
      continue;
    }
    final fresh = [mutation];
    units.add(fresh);
    if (aggregate != null) byAggregate[aggregate] = fresh;
  }

  for (final unit in units) {
    final sizes = [for (final m in unit) sizeOf(m)];
    if (unit.length == 1) {
      final mutation = unit.single;
      final size = sizes.single;
      if (size > room) {
        if (soloBytes(mutation) > maxBytes) {
          oversized.add(mutation);
        } else {
          flush();
          batches.add([mutation]);
        }
        continue;
      }
    } else {
      final total = sizes.fold(0, (sum, s) => sum + s) + sizes.length - 1;
      if (total > room || unit.length > maxMutations) {
        // Never split: the whole operation is held back, as one that can
        // never be sent.
        oversized.addAll(unit);
        continue;
      }
    }
    final total = sizes.fold(0, (sum, s) => sum + s) + sizes.length - 1;
    final next = used + total + (current.isEmpty ? 0 : 1);
    if (current.isNotEmpty &&
        (next > room || current.length + unit.length > maxMutations)) {
      flush();
    }
    used += total + (current.isEmpty ? 0 : 1);
    current.addAll(unit);
  }
  flush();
  return OutboxBatches(batches, oversized);
}
