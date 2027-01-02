/// How one attempt of a review request stands against the score as entered.
enum AttemptChangeKind {
  same,

  /// The same time is in another place, which is no change in a task that
  /// takes the attempts in any order.
  moved,
  changed,
}

/// [was] is what was submitted in a changed attempt's place: null for not
/// flown.
typedef AttemptChange = ({AttemptChangeKind kind, double? was});

/// Compares the attempts asked for, [now], with the ones [entered], place by
/// place. An item of [now] is the time in seconds, null when not flown, or
/// anything else when what was typed is not a time.
///
/// In [anyOrder], a time counts as changed only when the entered times do not
/// have it at all. A changed attempt is then shown against its own place, or
/// against the first entered time that has no match when that one has moved.
List<AttemptChange> attemptChanges({
  required List<double?> entered,
  required List<Object?> now,
  required bool anyOrder,
}) {
  final left = [for (var i = 0; i < entered.length; i++) i];
  final kinds = List<AttemptChangeKind?>.filled(now.length, null);
  for (final (i, value) in now.indexed) {
    if (value == entered[i]) {
      kinds[i] = AttemptChangeKind.same;
      left.remove(i);
    }
  }
  if (anyOrder) {
    for (final (i, value) in now.indexed) {
      if (kinds[i] != null) continue;
      final match = left.where((j) => entered[j] == value).firstOrNull;
      if (match == null) continue;
      kinds[i] = AttemptChangeKind.moved;
      left.remove(match);
    }
  }
  return [
    for (final (i, kind) in kinds.indexed)
      if (kind != null)
        (kind: kind, was: null)
      else
        (
          kind: AttemptChangeKind.changed,
          was: entered[left.remove(i) ? i : left.removeAt(0)],
        ),
  ];
}
