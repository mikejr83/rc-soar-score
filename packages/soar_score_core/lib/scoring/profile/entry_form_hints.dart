/// What the score-entry form needs to know before the pilot types values.
class EntryFormHints {
  const EntryFormHints({
    required this.motorRestartAllowed,
    required this.timeDecimals,
    this.targetTimeSeconds,
    this.workingTimeSeconds,
  });

  /// Whether a motor restart may be recorded; null when the discipline
  /// always allows one and has no mode to forbid it.
  final bool? motorRestartAllowed;

  /// The number of fractional digits the flight-time field accepts.
  final int timeDecimals;

  /// The time a flight aims for, past which each second loses points. Only a
  /// discipline whose form explains that deduction names it (F3L, F5L).
  final double? targetTimeSeconds;

  /// The working time, which a flown time must stay below. Only a discipline
  /// whose form names it to the pilot sets it (F3L, F5L).
  final double? workingTimeSeconds;
}
