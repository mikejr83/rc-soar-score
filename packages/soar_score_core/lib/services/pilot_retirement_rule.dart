/// Rule R: the round a pilot's own retirement starts at.
///
/// A pilot who retires expects to fly no round that has no score yet, and
/// every entry already made, official or waiting, stays valid. So the
/// retirement starts at the round after the pilot's last entry, or at round 1
/// when there is none. Rounds before it that have no entry are missed;
/// rounds from it on are retired. The client never sends a round: the server
/// works it out from what is stored, inside the contest score gate.
abstract final class PilotRetirementRule {
  /// The retirement round for a pilot with entries in [entryRounds] (the
  /// round each official or waiting entry is credited to, in any order, with
  /// repeats for re-flights).
  static int roundAfterLastEntry(Iterable<int> entryRounds) {
    var last = 0;
    for (final round in entryRounds) {
      if (round > last) last = round;
    }
    return last + 1;
  }

  /// The round of the last entry, or null when there is none.
  static int? lastEntryRound(Iterable<int> entryRounds) {
    final round = roundAfterLastEntry(entryRounds) - 1;
    return round == 0 ? null : round;
  }
}
