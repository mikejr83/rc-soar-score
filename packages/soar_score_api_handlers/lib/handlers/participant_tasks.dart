import 'package:soar_score_api/soar_score_api.dart';
import 'package:soar_score_core/soar_score_core.dart';

/// The task with [code] as the participant views send it, or null.
ParticipantTaskDto? participantTask(String? code) {
  final task = code == null ? null : f3kTaskForCode(code);
  return task == null ? null : ParticipantTaskDto.of(task);
}

/// The attempts of a score with a task as the participant is shown them,
/// numbered as their `attempt_n_time` components.
List<ParticipantAttemptDto> participantAttempts(List<FlightAttempt> attempts) =>
    [
      for (var i = 0; i < attempts.length; i++)
        ParticipantAttemptDto(
          number: i + 1,
          enteredSeconds: attempts[i].enteredTime,
          countedSeconds: attempts[i].countedTime,
        ),
    ];

/// The task of each round of a contest. For a discipline without tasks every
/// answer is null, so its responses do not change.
class ParticipantRoundTasks {
  const ParticipantRoundTasks(this._type, this._revision);

  /// The tasks under the latest configuration of [contestId].
  static Future<ParticipantRoundTasks> load(
    Repository repository,
    Id contestId,
  ) async => of(
    repository,
    await repository.contestConfigurationRevisionRepository.latestForContest(
      contestId,
    ),
  );

  /// The tasks under [revision].
  static Future<ParticipantRoundTasks> of(
    Repository repository,
    ContestConfigurationRevision? revision,
  ) async {
    final profile = revision == null
        ? null
        : await repository.disciplineProfileRepository.findById(
            revision.disciplineProfileId,
          );
    return ParticipantRoundTasks(profile?.profile.type, revision);
  }

  final DisciplineType? _type;
  final ContestConfigurationRevision? _revision;

  bool get _hasTasks => _type != null && taskDefinitionsFor(_type).isNotEmpty;

  /// The task of round [ordinal], or null when it has none.
  ParticipantTaskDto? forRound(int ordinal) => _hasTasks
      ? participantTask(_revision!.config.coreOptions.taskForRound(ordinal))
      : null;

  /// True when round [ordinal] still needs a task; null otherwise, which
  /// leaves the flag out of the answer.
  bool? notSet(int ordinal) =>
      _hasTasks && forRound(ordinal) == null ? true : null;
}
