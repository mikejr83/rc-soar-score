import 'package:soar_score_core/soar_score_core.dart';

import 'copy_mode.dart';
import 'copy_source.dart';
import 'draft_participant.dart';
import 'draw_settings.dart';
import '../participants/participant_option.dart';
import 'scoring_settings.dart';
import 'wizard_discipline.dart';

/// The values entered in the New Contest wizard so far.
///
/// A draft is not a contest: it is not listed with contests and does not
/// affect scoring or publication. Text fields keep what was typed, valid or
/// not, so nothing the user entered is lost.
class ContestDraft {
  const ContestDraft({
    this.name = '',
    this.venue = '',
    this.startDate = '',
    this.endDate = '',
    this.city = '',
    this.region = '',
    this.country = '',
    this.timeZone,
    this.copyMode = CopyMode.none,
    this.source,
    this.selectedPilots = const {},
    this.discipline,
    this.options = const {},
    this.optionsFromSource = const {},
    this.teamPilotCount = '',
    this.participants = const [],
    this.scoring,
    this.draw = const DrawSettings(),
    this.roundTasks = const {},
    this.tasksCopiedFrom,
    this.visitedThrough = 1,
  });

  final String name;
  final String venue;

  /// The start date as typed (`MMM d, yyyy`).
  final String startDate;

  /// The end date as typed (`MMM d, yyyy`).
  final String endDate;

  final String city;
  final String region;
  final String country;

  /// The chosen time zone; `null` means this device's.
  final String? timeZone;

  final CopyMode copyMode;
  final CopySource? source;

  /// The source pilots chosen for [CopyMode.selectedPilots], by profile id.
  final Set<String> selectedPilots;

  final WizardDiscipline? discipline;
  final Set<ParticipantOption> options;

  /// The options that were turned on by the copy source.
  final Set<ParticipantOption> optionsFromSource;

  /// The pilots counted for the team score, as typed.
  final String teamPilotCount;

  final List<DraftParticipant> participants;

  /// The step 5 values the user changed or copied; `null` means the
  /// discipline's defaults (see [scoringSettings]).
  final ScoringSettings? scoring;

  /// The step 6 values as entered (see [drawSettings]).
  final DrawSettings draw;

  /// The task codes chosen so far, by round number (F3K only). It may hold
  /// rounds beyond the current number of rounds; see `DraftTasks`.
  final Map<int, String> roundTasks;

  /// The name of the contest [roundTasks] were copied from, if any.
  final String? tasksCopiedFrom;

  /// The furthest step the user has reached (1-based).
  final int visitedThrough;

  /// Whether nothing has been entered yet, so the draft is no different from
  /// a new one.
  bool get isBlank =>
      name.isEmpty &&
      venue.isEmpty &&
      startDate.isEmpty &&
      endDate.isEmpty &&
      city.isEmpty &&
      region.isEmpty &&
      country.isEmpty &&
      timeZone == null &&
      copyMode == CopyMode.none &&
      source == null &&
      discipline == null &&
      options.isEmpty &&
      teamPilotCount.isEmpty &&
      participants.isEmpty &&
      scoring == null &&
      visitedThrough <= 1;

  bool has(ParticipantOption option) => options.contains(option);

  /// The step 5 values in effect.
  ScoringSettings get scoringSettings =>
      scoring ?? ScoringSettings.defaultsFor(discipline);

  /// The step 6 values in effect: team protection needs teams, and can't be
  /// combined with a seeded draw. A discipline whose rounds have tasks is
  /// always drawn Man on Man, and one without lanes assigns none.
  DrawSettings get drawSettings => draw.copyWith(
    teamProtection: draw.teamProtection && has(ParticipantOption.teams),
    drawMode: discipline?.usesTasks ?? false ? DrawMode.standardManOnMan : null,
    laneMode: discipline?.usesLanes ?? true ? null : LaneMode.none,
  );

  /// The discipline's step 5 defaults, for comparison and reset.
  ScoringSettings get scoringDefaults =>
      ScoringSettings.defaultsFor(discipline);

  static const Object _keep = Object();

  ContestDraft copyWith({
    String? name,
    String? venue,
    String? startDate,
    String? endDate,
    String? city,
    String? region,
    String? country,
    Object? timeZone = _keep,
    CopyMode? copyMode,
    Object? source = _keep,
    Set<String>? selectedPilots,
    Object? discipline = _keep,
    Set<ParticipantOption>? options,
    Set<ParticipantOption>? optionsFromSource,
    String? teamPilotCount,
    List<DraftParticipant>? participants,
    Object? scoring = _keep,
    DrawSettings? draw,
    Map<int, String>? roundTasks,
    Object? tasksCopiedFrom = _keep,
    int? visitedThrough,
  }) => ContestDraft(
    name: name ?? this.name,
    venue: venue ?? this.venue,
    startDate: startDate ?? this.startDate,
    endDate: endDate ?? this.endDate,
    city: city ?? this.city,
    region: region ?? this.region,
    country: country ?? this.country,
    timeZone: identical(timeZone, _keep) ? this.timeZone : timeZone as String?,
    copyMode: copyMode ?? this.copyMode,
    source: identical(source, _keep) ? this.source : source as CopySource?,
    selectedPilots: selectedPilots ?? this.selectedPilots,
    discipline: identical(discipline, _keep)
        ? this.discipline
        : discipline as WizardDiscipline?,
    options: options ?? this.options,
    optionsFromSource: optionsFromSource ?? this.optionsFromSource,
    teamPilotCount: teamPilotCount ?? this.teamPilotCount,
    participants: participants ?? this.participants,
    scoring: identical(scoring, _keep)
        ? this.scoring
        : scoring as ScoringSettings?,
    draw: draw ?? this.draw,
    roundTasks: roundTasks ?? this.roundTasks,
    tasksCopiedFrom: identical(tasksCopiedFrom, _keep)
        ? this.tasksCopiedFrom
        : tasksCopiedFrom as String?,
    visitedThrough: visitedThrough ?? this.visitedThrough,
  );
}
