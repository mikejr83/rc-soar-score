import '../models/discipline/system_discipline_profiles.dart';
import '../models/discipline/discipline_profile_with_rules.dart';
import '../models/imports/contest_import_draft.dart';
import '../models/imports/draw_import_draft.dart';
import '../models/imports/restore_plan.dart';
import '../models/landing/system_landing_tables.dart';
import 'glider_score_contest_mapper.dart';
import 'glider_score_landing.dart';
import 'glider_score_score_mapping.dart';

/// F3L and F5L: the `Dur` row (ADR 0006, amendment 3).
///
/// GliderScore scores both classes as a general duration contest. It has a
/// target time and no working time, so the FAI working time is assumed and
/// reported.
abstract class ResClassMapper extends ClassMapper {
  const ResClassMapper();

  /// The FAI working time of both classes, in seconds.
  static const assumedWorkingTime = 540;

  /// The system profile of the class, for its dropped round.
  DisciplineProfileWithRules get profile;

  @override
  String get sourceClass => disciplineType;

  @override
  ClassScoreMapper get scoreMapper => const ResScoreMapper();

  @override
  List<int> get officialDropAfterRounds =>
      (profile.profile.defaultOptions!['drop_after_rounds']! as List)
          .cast<int>();

  @override
  DisciplineMapping mapDiscipline(Map<String, Object?> row) {
    final settings = <String, Object?>{'working_time': assumedWorkingTime};
    final defaulted = <String>[];
    final warnings = <ContestImportWarning>[
      const ContestImportWarning(
        ContestImportWarning.workingTimeAssumed,
        detail: '$assumedWorkingTime',
      ),
    ];

    // A missing value stays at the profile default without a warning; one
    // that cannot be used stays there with a warning.
    void read(String column, String key, Object? Function(num value) convert) {
      final value = GliderScoreContestMapper.number(row[column]);
      if (value == null) {
        defaulted.add(key);
        return;
      }
      final converted = convert(value);
      if (converted == null) {
        warnings.add(
          ContestImportWarning(
            ContestImportWarning.settingOutOfRange,
            detail: '$key=$value',
          ),
        );
        defaulted.add(key);
        return;
      }
      settings[key] = converted;
    }

    int? whole(num value, int min, int max) =>
        value == value.truncate() && value >= min && value <= max
        ? value.toInt()
        : null;

    read('durTargetTime', 'target_time', (v) => whole(v, 1, 3599));
    read(
      'DurPointsPerSecond',
      'points_per_second',
      (v) => v > 0 ? v.toDouble() : null,
    );
    read('durDecimalsForTiming', 'fractional_seconds', (v) => whole(v, 0, 3));

    final landing = GliderScoreContestMapper.number(row['durLndg'])?.toInt();
    final landingTableNo = landing == 0 ? null : landing;
    if (landingTableNo != null) {
      warnings.add(
        ContestImportWarning(
          ContestImportWarning.landingTableNotImported,
          detail: '$landingTableNo',
        ),
      );
    }
    defaulted.add('landing_table');

    // The file's own value, before a value the setting cannot hold becomes a
    // default: a target of 3600 must not turn into 360.
    final target = GliderScoreContestMapper.number(row['durTargetTime']);
    return DisciplineMapping(
      settings: settings,
      defaulted: defaulted,
      warnings: warnings,
      sourceLandingTableNo: landingTableNo,
      invalid: target != null && target > assumedWorkingTime
          ? 'target_time=$target is above working_time=$assumedWorkingTime'
          : null,
    );
  }
}

/// The GliderScore class `F3L`.
class F3lClassMapper extends ResClassMapper {
  const F3lClassMapper();

  @override
  String get disciplineType => 'F3L';

  @override
  DisciplineProfileWithRules get profile => SystemDisciplineProfiles.f3l;
}

/// The GliderScore class `F5L`.
class F5lClassMapper extends ResClassMapper {
  const F5lClassMapper();

  @override
  String get disciplineType => 'F5L';

  @override
  DisciplineProfileWithRules get profile => SystemDisciplineProfiles.f5l;
}

/// F3L and F5L flights: duration, landing and penalty.
///
/// GliderScore has no late landing, out of bounds or limiter flag for these
/// classes. The director typed a zero there, so the zero is imported and the
/// reason is not known.
class ResScoreMapper extends ClassScoreMapper {
  const ResScoreMapper();

  @override
  LandingSelection selectLanding({
    required int? sourceTableNo,
    required String? sourceTableName,
    required List<LandingRow> tableRows,
    required Set<num> observed,
    required bool openFlights,
  }) => selectLandingTable(
    shipped: {
      'resStandard': SystemLandingTables.resStandard,
      'resDistance': SystemLandingTables.resDistance,
    },
    // A director may have typed centimetres or mixed points and metres. The
    // points are the FAI ones then, so the standard table still fits.
    pointsFallback: 'resStandard',
    sourceTableNo: sourceTableNo,
    sourceTableName: sourceTableName,
    tableRows: tableRows,
    observed: observed,
    // Later flights use the rest of the table too.
    keepWholeTable: openFlights || observed.isEmpty,
  );

  @override
  FlightValues mapFlight(FlightDraft flight, ScoreMappingContext context) {
    final raw = rawComponentsOf(flight);
    FlightValues refused(String code, String detail) => FlightValues(
      kind: RestoredFlightKind.entered,
      components: const {},
      rawComponents: raw,
      refusal: code,
      refusalDetail: detail,
    );

    final seconds = unpackFractionalSeconds(flight.time1Mins);
    if (seconds == null) {
      return refused(FlightRefusal.timeInvalid, '${flight.time1Mins}');
    }
    if (seconds >= context.workingTimeSeconds) {
      return refused(FlightRefusal.timeOverWorkingTime, '${seconds}s');
    }
    final deduction = flight.flightScoreDeduction ?? 0;
    if (deduction != 0) {
      return refused(FlightRefusal.deductionNotSupported, '$deduction');
    }
    final penalty = flight.penalty ?? 0;
    if (penalty < 0 || penalty != penalty.truncate()) {
      return refused(FlightRefusal.penaltyNotWhole, '$penalty');
    }

    final landing = landingValue(flight.landing ?? 0);
    // 0 is "no landing", also when the table has an entry for 0 m.
    final landingKey = landing == 0 ? null : context.landing.entryKeys[landing];
    final allZero = seconds == 0 && landing == 0 && penalty == 0;
    RestoreWarning warning(String code, [String? detail]) => RestoreWarning(
      code,
      round: flight.roundNo,
      group: flight.groupNo,
      sourcePilotNo: flight.sourcePilotNo,
      detail: detail,
    );
    return FlightValues(
      kind: allZero ? RestoredFlightKind.allZero : RestoredFlightKind.entered,
      components: {
        // A flight with no time is a zero in Soar Score, even with a landing.
        // GliderScore counts the landing, so a time of 0 is written for it.
        if (seconds > 0 || landingKey != null) 'time_flown': seconds,
        'landing': ?landingKey,
        // GliderScore takes the penalty of a general duration contest off the
        // total, not off the flight.
        if (penalty > 0) 'cumulative_penalty': penalty.toInt(),
      },
      rawComponents: raw,
      warnings: [
        if (landing != 0 && landingKey == null)
          warning(RestoreWarning.landingUnresolved, '$landing'),
        if (allZero) warning(RestoreWarning.allZeroFlight),
      ],
    );
  }
}
