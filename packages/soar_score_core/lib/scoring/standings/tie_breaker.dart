/// A value that can separate pilots with equal overall scores.
enum TieBreaker {
  /// The higher dropped-round score.
  droppedScore,

  /// The higher total of the discipline's raw scores.
  rawScore,
}
