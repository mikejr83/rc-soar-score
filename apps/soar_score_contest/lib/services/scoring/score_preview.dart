import 'package:soar_score_core/soar_score_core.dart';

/// The raw score of typed values, worked out here so the director sees it
/// before saving. The preview follows the contest's discipline through the
/// standard registry: any registered duration discipline is previewed, and
/// any other discipline has no preview. The server is the authority: a saved
/// value replaces this.
///
/// [disciplineType] is the contest's discipline. Omitting it, or giving
/// [DisciplineType.f5j], scores with the F5J profile exactly as before.
///
/// Returns null when the values do not make a valid flight yet.
double? previewRawScore(
  Map<String, Object?> components, {
  required Map<String, Object?> discipline,
  required List<LandingResult> landings,
  DisciplineType? disciplineType,
}) {
  final type = disciplineType ?? DisciplineType.f5j;
  final profile = _profile(type);
  if (profile == null) return null;
  try {
    var bonus = 0.0;
    final key = components['landing'];
    if (key != null) {
      for (final landing in landings) {
        if (landing.entryKey == key) bonus = landing.pointValue.toDouble();
      }
    }
    final flight = profile.calculate(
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

/// The standard-registry profile for [type], or null when it is not a
/// duration discipline (or not registered at all).
DurationScoringProfile? _profile(DisciplineType type) {
  for (final profile in ScoringProfileRegistry.standard().profiles) {
    if (profile.discipline == type &&
        profile is DurationScoringProfile) {
      return profile;
    }
  }
  return null;
}
