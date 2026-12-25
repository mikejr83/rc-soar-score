import '../models/imports/contest_import_draft.dart';
import '../models/imports/draw_import_draft.dart';
import '../models/imports/restore_plan.dart';
import '../models/landing/landing_table_with_results.dart';
import '../models/landing/system_landing_tables.dart';
import 'glider_score_contest_mapper.dart';
import 'glider_score_landing.dart';
import 'glider_score_score_mapping.dart';

/// F3J, Thermal Duration and ALES: the `Dur` row (ADR 0006, amendment 4).
///
/// GliderScore's target time is the working time in F3J and the target time in
/// the other two classes.
abstract class DurationClassMapper extends ClassMapper {
  const DurationClassMapper();

  /// The profile field `durTargetTime` fills.
  String get timeKey;

  @override
  DisciplineMapping mapDiscipline(Map<String, Object?> row) {
    final settings = <String, Object?>{};
    final defaulted = <String>[];
    final warnings = <ContestImportWarning>[];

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

    read('durTargetTime', timeKey, (v) => whole(v, 1, 3599));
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

    return DisciplineMapping(
      settings: settings,
      defaulted: defaulted,
      warnings: warnings,
      sourceLandingTableNo: landingTableNo,
    );
  }
}

/// The GliderScore class `F3J`.
class F3jClassMapper extends DurationClassMapper {
  const F3jClassMapper();

  @override
  String get sourceClass => 'F3J';

  @override
  String get disciplineType => 'F3J';

  @override
  String get timeKey => 'working_time';

  @override
  ClassScoreMapper get scoreMapper => const F3jScoreMapper();
}

/// The GliderScore class `DurGeneral`: Thermal Duration.
class ThermalClassMapper extends DurationClassMapper {
  const ThermalClassMapper();

  @override
  String get sourceClass => 'DurGeneral';

  @override
  String get disciplineType => 'ThermalDuration';

  @override
  String get timeKey => 'target_time';

  @override
  ClassScoreMapper get scoreMapper => const ThermalScoreMapper();
}

/// The GliderScore class `DurALES`.
class AlesClassMapper extends DurationClassMapper {
  const AlesClassMapper();

  @override
  String get sourceClass => 'DurALES';

  @override
  String get disciplineType => 'ALES';

  @override
  String get timeKey => 'target_time';

  @override
  ClassScoreMapper get scoreMapper => const AlesScoreMapper();
}

/// The flight mapping shared by F3J, Thermal Duration and ALES: duration,
/// landing, penalty and the class's status flags.
abstract class DurationScoreMapper extends ClassScoreMapper {
  const DurationScoreMapper();

  /// The shipped landing tables of the class, the default first, by their
  /// `SystemLandingTables` field names.
  Map<String, LandingTableWithResults> get shippedTables;

  /// The status components of [flight], or a refusal.
  ({Map<String, Object?> flags, String? refusal, String? detail}) statusOf(
    FlightDraft flight,
    ScoreMappingContext context,
    num seconds,
  );

  /// GliderScore stores the raw score rounded to the group score decimals.
  @override
  bool get sourceRoundsRawScore => true;

  @override
  LandingSelection selectLanding({
    required int? sourceTableNo,
    required String? sourceTableName,
    required List<LandingRow> tableRows,
    required Set<num> observed,
    required bool openFlights,
  }) => selectLandingTable(
    shipped: shippedTables,
    sourceTableNo: sourceTableNo,
    sourceTableName: sourceTableName,
    tableRows: tableRows,
    observed: observed,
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
    final penalty = flight.penalty ?? 0;
    if (penalty < 0 || penalty != penalty.truncate()) {
      return refused(FlightRefusal.penaltyNotWhole, '$penalty');
    }
    final status = statusOf(flight, context, seconds);
    final refusal = status.refusal;
    if (refusal != null) {
      return refused(refusal, status.detail!);
    }

    final landing = landingValue(flight.landing ?? 0);
    // 0 is "no landing", also when the table has an entry for 0 m.
    final landingKey = landing == 0 ? null : context.landing.entryKeys[landing];
    final allZero =
        seconds == 0 && landing == 0 && penalty == 0 && status.flags.isEmpty;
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
        ...status.flags,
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

/// F3J: a `FlightScoreDeduction` of 30 is the late landing.
class F3jScoreMapper extends DurationScoreMapper {
  const F3jScoreMapper();

  /// The deduction GliderScore holds for a late landing.
  static const lateDeduction = 30;

  @override
  Map<String, LandingTableWithResults> get shippedTables => {
    'f3jStandard': SystemLandingTables.f3jStandard,
    'f3jDistance': SystemLandingTables.f3jDistance,
  };

  @override
  ({Map<String, Object?> flags, String? refusal, String? detail}) statusOf(
    FlightDraft flight,
    ScoreMappingContext context,
    num seconds,
  ) {
    ({Map<String, Object?> flags, String? refusal, String? detail}) refused(
      String code,
      String detail,
    ) => (flags: const {}, refusal: code, detail: detail);

    if (seconds >= context.workingTimeSeconds) {
      return refused(FlightRefusal.timeOverWorkingTime, '${seconds}s');
    }
    final deduction = flight.flightScoreDeduction ?? 0;
    final late = deduction == lateDeduction;
    // A late landing earns no landing points. GliderScore was only seen
    // without a landing there, so one with a landing is not guessed at.
    if (deduction != 0 && (!late || (flight.landing ?? 0) != 0)) {
      return refused(FlightRefusal.deductionNotSupported, '$deduction');
    }
    return (
      flags: {
        if (late) 'late_landing': true,
        if ((flight.landingOver75m ?? 0) != 0) 'out_of_bounds': true,
      },
      refusal: null,
      detail: null,
    );
  }
}

/// Thermal Duration: the over-flight status follows from the target time.
class ThermalScoreMapper extends DurationScoreMapper {
  const ThermalScoreMapper();

  /// How far past the target time a flight scores zero.
  static const overflightLimitSeconds = 60;

  @override
  Map<String, LandingTableWithResults> get shippedTables => {
    'thermalStandard': SystemLandingTables.thermalStandard,
  };

  /// Whether the class records a motor restart.
  bool get hasMotorRestart => false;

  @override
  ({Map<String, Object?> flags, String? refusal, String? detail}) statusOf(
    FlightDraft flight,
    ScoreMappingContext context,
    num seconds,
  ) {
    final deduction = flight.flightScoreDeduction ?? 0;
    if (deduction != 0) {
      return (
        flags: const {},
        refusal: FlightRefusal.deductionNotSupported,
        detail: '$deduction',
      );
    }
    // Only one of the zero statuses may be set.
    final restart = hasMotorRestart && (flight.motorRestarted ?? 0) != 0;
    final outOfBounds = !restart && (flight.landingOver75m ?? 0) != 0;
    final overflight =
        !restart &&
        !outOfBounds &&
        seconds > context.workingTimeSeconds + overflightLimitSeconds;
    return (
      flags: {
        if (restart) 'motor_restart': true,
        if (outOfBounds) 'out_of_bounds': true,
        if (overflight) 'overflight_gt_one_min': true,
      },
      refusal: null,
      detail: null,
    );
  }
}

/// ALES: as Thermal Duration, with a motor restart.
class AlesScoreMapper extends ThermalScoreMapper {
  const AlesScoreMapper();

  @override
  bool get hasMotorRestart => true;

  @override
  Map<String, LandingTableWithResults> get shippedTables => {
    'alesStandard': SystemLandingTables.alesStandard,
  };
}
