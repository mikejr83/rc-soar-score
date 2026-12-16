import 'package:soar_score_core/soar_score_core.dart';

/// The raw score of typed values, worked out here so the director sees it
/// before saving. The preview follows the contest's discipline: F5J, F3J
/// and ALES score differently, and other disciplines have no preview. The
/// server is the authority: a saved value replaces this.
///
/// [disciplineType] is the contest's discipline. Omitting it, or giving
/// [DisciplineType.f5j], scores with the F5J profile exactly as before.
/// [DisciplineType.ales] scores with the ALES profile and [DisciplineType.f3j]
/// with the F3J profile; neither has a launch height, so their previews use
/// the same time and landing components. Any other discipline returns null:
/// the preview cannot be worked out.
///
/// Returns null when the values do not make a valid flight yet.
double? previewRawScore(
  Map<String, Object?> components, {
  required Map<String, Object?> discipline,
  required List<LandingResult> landings,
  DisciplineType? disciplineType,
}) {
  if (disciplineType != null && disciplineType != DisciplineType.f5j) {
    final double Function(Map<String, Object?> components, double bonus) score;
    if (disciplineType == DisciplineType.ales) {
      score = (components, bonus) => AlesProfile().calculate(
        components,
        overrides: discipline,
        landingBonus: bonus,
      ).rawScore;
    } else if (disciplineType == DisciplineType.f3j) {
      score = (components, bonus) => F3jProfile().calculate(
        components,
        overrides: discipline,
        landingBonus: bonus,
      ).rawScore;
    } else {
      return null;
    }
    try {
      var bonus = 0.0;
      final key = components['landing'];
      if (key != null) {
        for (final landing in landings) {
          if (landing.entryKey == key) bonus = landing.pointValue.toDouble();
        }
      }
      return score(components, bonus);
    } on Object {
      return null;
    }
  }
  try {
    var bonus = 0.0;
    final key = components['landing'];
    if (key != null) {
      for (final landing in landings) {
        if (landing.entryKey == key) bonus = landing.pointValue.toDouble();
      }
    }
    final flight = F5jProfile().calculate(
      components,
      overrides: discipline,
      landingBonus: bonus,
    );
    return flight.rawScore;
  } on Object {
    return null;
  }
}

/// The height penalty of a launch of [height] metres under the contest's
/// options, or null when it cannot be worked out.
///
/// The launch height penalty is an F5J concept; ALES has no launch height, so
/// [DisciplineType.ales] (and any other non-F5J discipline) returns null.
/// The server is the authority: a saved value replaces this.
double? previewHeightPenalty(
  int height, {
  required Map<String, Object?> discipline,
  DisciplineType? disciplineType,
}) {
  if (disciplineType != null && disciplineType != DisciplineType.f5j) {
    return null;
  }
  try {
    return F5jProfile().calculate({
      'time_flown': 1,
      'launch_height': height,
    }, overrides: discipline).heightPenalty;
  } on Object {
    return null;
  }
}
