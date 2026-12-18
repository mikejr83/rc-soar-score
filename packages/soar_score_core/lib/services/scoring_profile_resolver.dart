import '../errors/contest_state_error.dart';
import '../errors/entity_not_found_error.dart';
import '../errors/unknown_scoring_profile_error.dart';
import '../models/contest/contest_configuration_revision.dart';
import '../repositories/repository.dart';
import '../scoring/profile/scoring_profile.dart';
import '../scoring/profile/scoring_profile_registry.dart';

/// The scoring profile for a contest, resolved from the contest's stored
/// discipline profile row.
///
/// The profile comes only from the stored discipline identifier and rules
/// version, never from labels or fields in a score submission
/// (`plan/architecture-requirements/discipline-scoring.md`).
///
/// Throws an [EntityNotFoundError] when the stored profile row is missing,
/// and a [ContestStateError] with code `discipline_not_supported` when no
/// scoring profile is registered for the stored discipline and rules
/// version. [notSupported] phrases the refusal for the calling surface.
String _resultsNotSupported(String name) =>
    'results are not available for $name yet';

Future<ScoringProfile> resolveContestProfile(
  Repository repository,
  ContestConfigurationRevision revision, {
  String Function(String name) notSupported = _resultsNotSupported,
}) async {
  final stored = await repository.disciplineProfileRepository.findHeadById(
    revision.disciplineProfileId,
  );
  if (stored == null) {
    throw EntityNotFoundError(
      entityType: 'DisciplineProfile',
      entityId: revision.disciplineProfileId,
    );
  }
  try {
    return ScoringProfileRegistry.standard().resolve(
      stored.type,
      stored.version,
    );
  } on UnknownScoringProfileError {
    throw ContestStateError(
      'discipline_not_supported',
      notSupported(stored.name),
    );
  }
}
