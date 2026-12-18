import 'package:soar_score_core/services/services.dart';
import 'package:soar_score_core/soar_score_core.dart' as core;
import 'package:soar_score_data/soar_score_data.dart';

/// Creates, configures and draws a duration contest of [pilots] pilots (four
/// by default) in [rounds] rounds of [groupsPerRound] groups (one by default),
/// owned by [actor]. The discipline is [disciplineProfileId] (F5J by default)
/// with [disciplineOptions] as the `discipline` part of the configuration
/// (`working_time` 600 for F5J, empty for the Thermal defaults).
/// [coreOptions] is the `core` part of the configuration.
Future<core.Id> drawnContest(
  Repository repository,
  core.Id actor, {
  String mutationPrefix = 'setup',
  int rounds = 2,
  int pilots = 4,
  int groupsPerRound = 1,
  Map<String, Object?> coreOptions = const {},
  core.Id? disciplineProfileId,
  Map<String, Object?> disciplineOptions = const {'working_time': 600},
  String name = 'Spring Open',
  DateTime? start,
  DateTime? end,
  String? host,
  String? city,
}) async {
  var n = 0;
  core.MutationMetadata meta() => core.MutationMetadata(
    clientMutationId: '$mutationPrefix-${n++}',
    authority: core.Authority.director,
    clientTime: DateTime.utc(2026, 10, 8),
    actorId: actor,
  );
  final contestId = core.Id.create();
  await ContestsService(repository).createContest(
    NewContest(
      id: contestId,
      timezone: 'America/Denver',
      details: ContestDetails(
        name: name,
        host: host,
        city: city,
        startDateTime: start ?? DateTime.utc(2026, 10, 17, 14),
        endDateTime: end ?? DateTime.utc(2026, 10, 18, 22),
      ),
    ),
    ownerAccountId: actor,
    metadata: meta(),
  );
  await ContestConfigurationService(repository).save(
    contestId,
    ConfigurationInput(
      baseRevisionNumber: 0,
      disciplineProfileId:
          disciplineProfileId ?? core.SystemDisciplineProfiles.f5jId,
      config: core.ContestConfig(
        core: coreOptions,
        discipline: disciplineOptions,
      ),
    ),
    createdBy: actor,
    metadata: meta(),
  );
  for (var i = 0; i < pilots; i++) {
    final profile = await ParticipantsService(repository).create(
      actor,
      core.Id.create(),
      ParticipantDetails(
        firstName: 'Pilot$i',
        lastName: 'Test',
        club: 'Club$i',
        faiNumber: 'FAI-$i',
        email: 'pilot$i@example.com',
      ),
      metadata: meta(),
    );
    await ParticipationsService(repository).add(
      contestId,
      actor,
      id: core.Id.create(),
      participantProfileId: profile.id,
      metadata: meta(),
    );
  }
  await MatrixService(repository).drawFirst(
    contestId,
    id: core.Id.create(),
    rounds: rounds,
    groupsPerRound: groupsPerRound,
    randomSeed: 7,
    actorId: actor,
    metadata: meta(),
  );
  return contestId;
}
