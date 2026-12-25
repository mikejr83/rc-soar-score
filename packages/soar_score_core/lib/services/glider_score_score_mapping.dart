import '../models/imports/draw_import_draft.dart';
import '../models/imports/restore_plan.dart';
import '../models/landing/system_landing_tables.dart';
import 'glider_score_landing.dart';

/// The class-specific part of the score mapping, behind the [ClassMapper]
/// registry. The restore mapper knows nothing about F5J: it asks the score
/// mapper of the competition's class for the landing table and for the
/// values of each scored flight.
abstract class ClassScoreMapper {
  const ClassScoreMapper();

  /// The landing table the competition used and how each landing value
  /// resolves in Soar Score.
  ///
  /// [tableRows] are the `LndgPoints` rows of the competition's table
  /// (`Distance` is the value a scorer picks, `Points` what it awards);
  /// [observed] are the non-zero landing values found in its scored flights.
  /// A value can have a fraction (0.2 m); both use [landingValue]'s form.
  /// [openFlights] says that drawn flights have no score yet, so the contest
  /// can still need the values nobody has landed on.
  LandingSelection selectLanding({
    required int? sourceTableNo,
    required String? sourceTableName,
    required List<LandingRow> tableRows,
    required Set<num> observed,
    required bool openFlights,
  });

  /// Whether GliderScore's `RawScore` of this class is rounded to the group
  /// score decimals, so the check against it rounds Soar Score's the same way.
  bool get sourceRoundsRawScore => false;

  /// One scored flight's values, or the reason it cannot be represented.
  FlightValues mapFlight(FlightDraft flight, ScoreMappingContext context);
}

/// What a flight is mapped against.
class ScoreMappingContext {
  const ScoreMappingContext({
    required this.restartOption,
    required this.workingTimeSeconds,
    required this.landing,
  });

  /// `F5JMotorRestartOption`: 0 not allowed, 1 and 2 allowed (the flag zeroes
  /// the flight); null in files that predate it.
  final int? restartOption;

  /// The working time of the class, or the target time of a class that has
  /// only that (Thermal Duration and ALES).
  final num workingTimeSeconds;
  final LandingSelection landing;
}

/// The mapped values of one scored flight.
class FlightValues {
  const FlightValues({
    required this.kind,
    required this.components,
    required this.rawComponents,
    this.warnings = const [],
    this.refusal,
    this.refusalDetail,
  });

  final RestoredFlightKind kind;
  final Map<String, Object?> components;
  final Map<String, Object?> rawComponents;
  final List<RestoreWarning> warnings;

  /// A [FlightRefusal] code when the flight cannot be represented.
  final String? refusal;
  final String? refusalDetail;

  bool get isRefused => refusal != null;
}

/// GliderScore's values of [flight] as they are kept in the raw components of
/// the restored attempt; a value the file does not have is left out.
Map<String, Object?> rawComponentsOf(FlightDraft flight) => {
  'time_1_mins': flight.time1Mins,
  'time_1_secs': flight.time1Secs,
  'time_2_mins': flight.time2Mins,
  'time_2_secs': flight.time2Secs,
  'flight_score_deduction': flight.flightScoreDeduction,
  'landing': flight.landing,
  'penalty': flight.penalty,
  'motor_restarted': flight.motorRestarted,
  'helper': flight.helper,
  'laps': flight.laps,
  'landing_over_75m': flight.landingOver75m,
  'draw_frequency': flight.drawFrequency,
  'scores_checked': flight.scoresChecked,
  'original_round_no': flight.originalRoundNo,
  'raw_score': flight.rawScore,
  'normalised_score': flight.normalisedScore,
}..removeWhere((_, v) => v == null);

/// The whole seconds of a packed `M:SS` time: 1458 is 14 minutes 58 seconds.
/// No time is 0. Null when [packed] is negative, has a fraction or has more
/// than 59 seconds.
int? unpackSeconds(num? packed) {
  final value = packed ?? 0;
  if (value < 0 || value != value.truncate() || value % 100 >= 60) return null;
  return (value ~/ 100) * 60 + (value % 100).toInt();
}

/// The seconds of a packed `M:SS` time that can have a fraction: 555.4 is
/// 5 minutes 55.4 seconds. GliderScore writes one when the competition times
/// with decimals. Three decimals are kept, the most it offers; a whole value
/// stays an `int`. Null when [packed] is negative or has 60 seconds or more.
num? unpackFractionalSeconds(num? packed) {
  // Whole thousandths, so 555.4 does not become 355.39999999999998.
  final thousandths = ((packed ?? 0) * 1000).round();
  final rest = thousandths % 100000;
  if (thousandths < 0 || rest >= 60000) return null;
  final total = (thousandths ~/ 100000) * 60000 + rest;
  return total % 1000 == 0 ? total ~/ 1000 : total / 1000;
}

/// F5J: duration, launch height, landing, penalty and motor restart.
///
/// Mapping rules: ADR 0006 amendment 2 and mapping plan 5.5.4.
class F5jScoreMapper extends ClassScoreMapper {
  const F5jScoreMapper();

  @override
  LandingSelection selectLanding({
    required int? sourceTableNo,
    required String? sourceTableName,
    required List<LandingRow> tableRows,
    required Set<num> observed,
    required bool openFlights,
  }) => selectLandingTable(
    shipped: {
      'f5jStandard': SystemLandingTables.f5jStandard,
      'f5jDistance': SystemLandingTables.f5jDistance,
    },
    sourceTableNo: sourceTableNo,
    sourceTableName: sourceTableName,
    tableRows: tableRows,
    observed: observed,
  );

  @override
  FlightValues mapFlight(FlightDraft flight, ScoreMappingContext context) {
    final raw = rawComponentsOf(flight);

    FlightValues refused(String code, [String? detail]) => FlightValues(
      kind: RestoredFlightKind.entered,
      components: const {},
      rawComponents: raw,
      refusal: code,
      refusalDetail: detail,
    );

    final seconds = unpackSeconds(flight.time1Mins);
    if (seconds == null) {
      return refused(FlightRefusal.timeInvalid, '${flight.time1Mins}');
    }
    final height = flight.flightScoreDeduction ?? 0;
    if (height < 0 || height != height.truncate()) {
      return refused(FlightRefusal.heightNotWhole, '$height');
    }
    final penalty = flight.penalty ?? 0;
    if (penalty < 0 || penalty != penalty.truncate()) {
      return refused(FlightRefusal.penaltyNotWhole, '$penalty');
    }
    final landing = landingValue(flight.landing ?? 0);
    final restartFlag = (flight.motorRestarted ?? 0) != 0;
    final restartZero =
        restartFlag &&
        (context.restartOption == 1 || context.restartOption == 2);

    if ((seconds > 0) != (height > 0)) {
      return refused(
        FlightRefusal.timeHeightMismatch,
        'time ${seconds}s height $height',
      );
    }
    if (!restartZero && seconds >= context.workingTimeSeconds) {
      return refused(FlightRefusal.timeOverWorkingTime, '${seconds}s');
    }

    final warnings = <RestoreWarning>[];
    final components = <String, Object?>{};
    final keys = context.landing.entryKeys;
    if (seconds > 0) {
      components['time_flown'] = seconds;
      components['launch_height'] = height.toInt();
    }
    if (landing != 0) {
      final key = keys[landing];
      if (key == null) {
        warnings.add(
          RestoreWarning(
            RestoreWarning.landingUnresolved,
            round: flight.roundNo,
            group: flight.groupNo,
            sourcePilotNo: flight.sourcePilotNo,
            detail: '$landing',
          ),
        );
      } else {
        components['landing'] = key;
      }
    }
    if (penalty > 0) {
      components['flight_penalty'] = penalty.toInt();
    }

    if (restartZero) {
      components['motor_restart'] = true;
      return FlightValues(
        kind: RestoredFlightKind.restartZero,
        components: components,
        rawComponents: raw,
        warnings: warnings,
      );
    }
    if (restartFlag) {
      warnings.add(
        RestoreWarning(
          RestoreWarning.motorRestartKept,
          round: flight.roundNo,
          group: flight.groupNo,
          sourcePilotNo: flight.sourcePilotNo,
          detail: 'option ${context.restartOption}',
        ),
      );
    }
    final allZero = seconds == 0 && landing == 0 && penalty == 0;
    if (allZero && !restartFlag) {
      warnings.add(
        RestoreWarning(
          RestoreWarning.allZeroFlight,
          round: flight.roundNo,
          group: flight.groupNo,
          sourcePilotNo: flight.sourcePilotNo,
        ),
      );
    }
    return FlightValues(
      kind: restartFlag
          ? RestoredFlightKind.restartKept
          : allZero
          ? RestoredFlightKind.allZero
          : RestoredFlightKind.entered,
      components: components,
      rawComponents: raw,
      warnings: warnings,
    );
  }
}
