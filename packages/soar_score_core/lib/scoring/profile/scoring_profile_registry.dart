import '../../enums/discipline_type.dart';
import '../../errors/unknown_scoring_profile_error.dart';
import '../ales/ales_profile.dart';
import '../f3j/f3j_profile.dart';
import '../f3k/f3k_profile.dart';
import '../f5j/f5j_profile.dart';
import '../res/f3l_profile.dart';
import '../res/f5l_profile.dart';
import '../thermal/thermal_profile.dart';
import 'scoring_profile.dart';

/// Resolves scoring profiles by discipline and rules version.
///
/// A profile is selected only from a contest's stored discipline and rules
/// version, never from labels or fields in a score submission.
class ScoringProfileRegistry {
  /// Creates a registry; any [profiles] are registered immediately.
  ScoringProfileRegistry([Iterable<ScoringProfile> profiles = const []]) {
    profiles.forEach(register);
  }

  /// The profiles supported by the server today, one per discipline.
  ///
  /// A new discipline joins here in its own change; the services
  /// never branch on the discipline themselves.
  factory ScoringProfileRegistry.standard() => ScoringProfileRegistry([
    F5jProfile(),
    F3jProfile(),
    AlesProfile(),
    ThermalProfile(),
    F3lProfile(),
    F5lProfile(),
    F3kProfile(),
  ]);

  final Map<(DisciplineType, int), ScoringProfile> _profiles = {};

  /// Registers [profile]; a discipline and version can be registered once.
  void register(ScoringProfile profile) {
    final key = (profile.discipline, profile.rulesVersion);
    if (_profiles.containsKey(key)) {
      throw StateError(
        'A profile for ${profile.discipline.name} rules version '
        '${profile.rulesVersion} is already registered.',
      );
    }
    _profiles[key] = profile;
  }

  /// Throws [UnknownScoringProfileError] when nothing is registered.
  ScoringProfile resolve(DisciplineType discipline, int rulesVersion) =>
      _profiles[(discipline, rulesVersion)] ??
      (throw UnknownScoringProfileError(discipline, rulesVersion));

  /// All registered profiles.
  Iterable<ScoringProfile> get profiles => _profiles.values;
}
