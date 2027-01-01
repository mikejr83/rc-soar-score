import 'package:flutter/foundation.dart';

import '../../l10n/app_localizations.dart';
import '../../l10n/app_localizations_en.dart';
import 'score_entry_draft.dart';
import 'score_entry_settings.dart';
import 'time_entry.dart';

export 'score_entry_draft.dart' show RowProblem;

/// What the director has typed for one flight of a duration discipline (time,
/// launch height, landing and the statuses), and the rules that follow from it
/// (`plan/ui/contest-administration/briefs/scoring.md`).
class ScoreRowDraft extends ScoreEntryDraft {
  ScoreRowDraft({required this.settings, super.saved, super.shown});

  final ScoreEntrySettings settings;

  String timeText = '';
  String heightText = '';
  String? landing;

  /// The table points typed in the landing field. Empty when the landing was
  /// chosen with a chip or loaded from a saved score, in which case the field
  /// shows the points of [landing].
  String landingText = '';
  bool lateLanding = false;

  /// The rules give the landing no bonus (F3L and F5L).
  bool noLandingBonus = false;
  bool motorRestart = false;
  bool outOfBounds = false;
  bool noAltitude = false;
  bool overflight = false;

  /// Over 30 seconds late (F3L and F5L).
  bool overThirty = false;

  /// Launch limiter invalid (F5L).
  bool limiterInvalid = false;

  @override
  void loadFields(Map<String, Object?> saved) {
    final time = saved['time_flown'];
    timeText = time is num ? TimeEntry.clock(time) : '';
    final height = saved['launch_height'];
    heightText = height is num ? '${height.toInt()}' : '';
    landing = saved['landing'] as String?;
    landingText = '';
    lateLanding = saved['late_landing'] == true;
    noLandingBonus = saved['no_landing_bonus'] == true;
    motorRestart = saved['motor_restart'] == true;
    outOfBounds = saved['out_of_bounds'] == true;
    noAltitude = saved['no_altitude_recorded'] == true;
    overflight = saved['overflight_gt_one_min'] == true;
    overThirty = saved['overflight_gt_30s'] == true;
    limiterInvalid = saved['limiter_invalid'] == true;
  }

  @override
  List<Object?> get fieldValues => [
    timeText,
    heightText,
    landing,
    landingText,
    lateLanding,
    noLandingBonus,
    motorRestart,
    outOfBounds,
    noAltitude,
    overflight,
    overThirty,
    limiterInvalid,
  ];

  @override
  VoidCallback keepFields() => _TypedFields(this).restoreTo(this);

  // Parsed values.

  /// The typed time. Every discipline checks the decimal places the contest
  /// allows; F5J and F3J cap the time at the working time as well, ALES and
  /// Thermal cap nothing.
  TimeEntry get time => settings.capsWorkingTime
      ? TimeEntry.parse(
          timeText,
          workingTimeSeconds: settings.workingTimeSeconds,
          timeDecimals: settings.timeDecimals,
        )
      : TimeEntry.parse(timeText, timeDecimals: settings.timeDecimals);

  /// The launch height in metres, or null when empty or not a whole number.
  int? get height => int.tryParse(heightText.trim());

  bool get heightMalformed =>
      heightText.trim().isNotEmpty && int.tryParse(heightText.trim()) == null;

  // Rules.

  /// Motor restart, out of bounds, no altitude recorded, an over-flight of
  /// more than a minute, over 30 seconds late or an invalid launch limiter:
  /// the flight scores zero and time, height and landing are not entered.
  bool get zeroing =>
      motorRestart ||
      outOfBounds ||
      noAltitude ||
      overflight ||
      overThirty ||
      limiterInvalid;

  static final AppLocalizations _english = AppLocalizationsEn();

  /// Why time and height are off, or null when they can be typed. In English;
  /// a widget asks [measurementsOffReasonIn] for the app's language.
  String? get measurementsOffReason => measurementsOffReasonIn(_english);

  /// [measurementsOffReason], with the F3L and F5L reasons from [words].
  String? measurementsOffReasonIn(AppLocalizations words) {
    if (noAltitude) return 'Scores 0: no altitude recorded';
    if (motorRestart) return 'Scores 0: motor restart';
    if (outOfBounds) return 'Scores 0: out of bounds';
    if (overflight) return 'Scores 0: over-flight of more than one minute';
    if (overThirty) return words.scoreZeroOverThirty;
    if (limiterInvalid) return words.scoreZeroLimiterInvalid;
    return null;
  }

  String? get landingOffReason => landingOffReasonIn(_english);

  /// [landingOffReason], with the F3L and F5L reasons from [words].
  String? landingOffReasonIn(AppLocalizations words) {
    if (zeroing) return measurementsOffReasonIn(words);
    if (lateLanding) return 'Late landing: the landing bonus is not given';
    if (noLandingBonus) return words.scoreLandingOffNoBonus;
    return null;
  }

  String? get lateLandingOffReason => lateLandingOffReasonIn(_english);

  /// [lateLandingOffReason], with the F3L and F5L reasons from [words].
  String? lateLandingOffReasonIn(AppLocalizations words) {
    if (noAltitude) return 'Off while no altitude is recorded';
    if (outOfBounds) return 'Off while out of bounds is on';
    if (overThirty) return words.scoreOffOverThirty;
    if (limiterInvalid) return words.scoreOffLimiterInvalid;
    return null;
  }

  /// Why "no landing bonus" is off, or null when it can be turned on. A late
  /// landing has no bonus already.
  String? noLandingBonusOffReasonIn(AppLocalizations words) =>
      lateLandingOffReasonIn(words) ??
      (lateLanding ? words.scoreOffLateLanding : null);

  /// Why "over 30 seconds late" is off, or null when it can be turned on. A
  /// late landing does not block it: choosing a zero condition clears it.
  String? overThirtyOffReasonIn(AppLocalizations words) {
    if (outOfBounds) return 'Off while out of bounds is on';
    if (limiterInvalid) return words.scoreOffLimiterInvalid;
    return null;
  }

  /// Why "launch limiter invalid" is off, or null when it can be turned on.
  String? limiterInvalidOffReasonIn(AppLocalizations words) {
    if (outOfBounds) return 'Off while out of bounds is on';
    if (overThirty) return words.scoreOffOverThirty;
    return null;
  }

  String? get motorRestartOffReason {
    if (noAltitude) return 'Off while no altitude is recorded';
    if (outOfBounds) return 'Off while out of bounds is on';
    if (overflight) return 'Off while over-flight is on';
    return null;
  }

  /// Whether the typed time is more than a minute past the target time while
  /// the over-flight status is off, so the editor suggests turning it on.
  /// Only ALES and Thermal have the status; the time is still scored as a
  /// plain over-the-target flight until the director turns it on.
  bool get overflightSuggested {
    if (!settings.overflightAvailable || overflight || zeroing) return false;
    final seconds = time.seconds;
    return time.isValid &&
        seconds != null &&
        seconds > settings.targetTimeSeconds + 60;
  }

  /// Why the over-flight status is off, or null when it can be turned on.
  String? get overflightOffReason {
    if (noAltitude) return 'Off while no altitude is recorded';
    if (motorRestart) return 'Off while motor restart is on';
    if (outOfBounds) return 'Off while out of bounds is on';
    return null;
  }

  String? get outOfBoundsOffReason => outOfBoundsOffReasonIn(_english);

  /// [outOfBoundsOffReason], with the F3L and F5L reasons from [words].
  String? outOfBoundsOffReasonIn(AppLocalizations words) {
    if (noAltitude) return 'Off while no altitude is recorded';
    if (motorRestart) return 'Off while motor restart is on';
    if (lateLanding && !settings.isRes) return 'Off while late landing is on';
    if (overflight) return 'Off while over-flight is on';
    if (overThirty) return words.scoreOffOverThirty;
    if (limiterInvalid) return words.scoreOffLimiterInvalid;
    return null;
  }

  String? get noAltitudeOffReason {
    if (motorRestart) return 'Off while motor restart is on';
    if (outOfBounds) return 'Off while out of bounds is on';
    return null;
  }

  // Changes.

  void setTime(String value) {
    timeText = value;
    changed();
  }

  void setHeight(String value) {
    heightText = value;
    changed();
  }

  /// Sets the landing from the keypad or a chip: [text] is what the field
  /// shows, [key] the table entry its points match (null when none does).
  void setLandingEntry(String text, String? key) {
    landingText = text;
    landing = key;
    changed();
  }

  void setLanding(String? key) {
    landing = key;
    landingText = '';
    changed();
  }

  void setLateLanding(bool on) {
    lateLanding = on;
    if (on) {
      landing = null;
      landingText = '';
      noLandingBonus = false;
    }
    changed();
  }

  void setNoLandingBonus(bool on) {
    noLandingBonus = on;
    if (on) {
      landing = null;
      landingText = '';
    }
    changed();
  }

  void setMotorRestart(bool on) {
    motorRestart = on;
    if (on) _zeroMeasurements();
    changed();
  }

  void setOutOfBounds(bool on) {
    outOfBounds = on;
    if (on) _zeroMeasurements();
    changed();
  }

  void setNoAltitude(bool on) {
    noAltitude = on;
    if (on) _zeroMeasurements();
    changed();
  }

  void setOverflight(bool on) {
    overflight = on;
    if (on) _zeroMeasurements();
    changed();
  }

  void setOverThirty(bool on) {
    overThirty = on;
    if (on) _zeroMeasurements();
    changed();
  }

  void setLimiterInvalid(bool on) {
    limiterInvalid = on;
    if (on) _zeroMeasurements();
    changed();
  }

  void _zeroMeasurements() {
    timeText = '';
    heightText = '';
    landing = null;
    landingText = '';
    lateLanding = false;
    noLandingBonus = false;
  }

  // State.

  @override
  bool get fieldsBlank =>
      timeText.trim().isEmpty &&
      heightText.trim().isEmpty &&
      landing == null &&
      !lateLanding &&
      !noLandingBonus &&
      !zeroing;

  /// Whether saving would record a zero that the director must acknowledge:
  /// nothing entered, a zeroing status, or a Late landing, No landing bonus or
  /// selected landing points without a flight time. Every duration profile
  /// scores such a flight zero before the landing counts.
  @override
  bool get needsZeroConfirmation =>
      isBlank ||
      zeroing ||
      ((lateLanding || noLandingBonus) && timeText.trim().isEmpty) ||
      (landing != null && timeText.trim().isEmpty);

  /// Whether time, height and landing hold something; a partly entered row.
  bool get isPartial =>
      !isBlank &&
      !zeroing &&
      (timeText.trim().isEmpty || (height == null && !heightMalformed));

  @override
  Map<String, Object?> get fieldComponents {
    final out = <String, Object?>{};
    if (noAltitude) {
      out['no_altitude_recorded'] = true;
    } else if (motorRestart) {
      out['motor_restart'] = true;
    } else if (outOfBounds) {
      out['out_of_bounds'] = true;
    } else if (overflight) {
      out['overflight_gt_one_min'] = true;
    } else if (overThirty) {
      out['overflight_gt_30s'] = true;
    } else if (limiterInvalid) {
      out['limiter_invalid'] = true;
    } else {
      final seconds = time.seconds;
      if (seconds != null) {
        out['time_flown'] = seconds == seconds.roundToDouble()
            ? seconds.toInt()
            : seconds;
      }
      final metres = height;
      if (settings.hasLaunchHeight && metres != null) {
        out['launch_height'] = metres;
      }
      if (lateLanding) {
        out['late_landing'] = true;
      } else if (noLandingBonus) {
        out['no_landing_bonus'] = true;
      } else if (landing != null) {
        out['landing'] = landing;
      }
    }
    return out;
  }

  /// [saved] as this form would send it: a zeroing flight keeps no time,
  /// height or landing, and a late landing or one without a bonus keeps no
  /// landing, because the form leaves those off. A score saved with both (seed
  /// data, an import) then compares equal to the untouched form instead of
  /// showing as unsaved.
  @override
  Map<String, Object?> asEntered(Map<String, Object?> saved) {
    const flags = [
      'no_altitude_recorded',
      'motor_restart',
      'out_of_bounds',
      'overflight_gt_one_min',
      'overflight_gt_30s',
      'limiter_invalid',
    ];
    const measured = [
      'time_flown',
      'launch_height',
      'landing',
      'late_landing',
      'no_landing_bonus',
    ];
    final zeroFlag = flags.where((f) => saved[f] == true).firstOrNull;
    final out = Map.of(saved);
    if (zeroFlag != null) {
      out.removeWhere((k, _) => flags.contains(k) || measured.contains(k));
      out[zeroFlag] = true;
    } else if (saved['late_landing'] == true ||
        saved['no_landing_bonus'] == true) {
      out.remove('landing');
    }
    return out;
  }

  /// Whether points were typed in the landing field that no table entry has.
  bool get landingBad =>
      !zeroing &&
      !lateLanding &&
      !noLandingBonus &&
      landingText.trim().isNotEmpty &&
      landing == null;

  @override
  List<RowProblem> get fieldProblems {
    final out = <RowProblem>[];
    if (landingBad) {
      out.add(
        const RowProblem(
          'landing',
          'Landing points must be one of the landing table’s.',
        ),
      );
    }
    if (!zeroing) {
      final t = time;
      if (t.error != null) out.add(RowProblem('time_flown', t.error!));
      // Only F5J records a launch height. The other duration disciplines
      // score from time and landing, so a height is neither asked for nor
      // checked here.
      if (settings.hasLaunchHeight) {
        if (heightMalformed) {
          out.add(
            const RowProblem(
              'launch_height',
              'Whole metres only, no decimals.',
            ),
          );
        } else if (height != null && height! <= 0) {
          out.add(
            const RowProblem(
              'launch_height',
              '0 m is not a launch height. Turn on No altitude recorded '
                  'instead.',
            ),
          );
        }
        if (t.isValid && height == null && !heightMalformed) {
          out.add(
            const RowProblem(
              'launch_height',
              'Launch height is needed with a time.',
            ),
          );
        }
        if (height != null && height! > 0 && timeText.trim().isEmpty) {
          out.add(
            const RowProblem(
              'time_flown',
              'Time flown is needed with a height.',
            ),
          );
        }
      }
    }
    return out;
  }

  /// Whether the launch height asks "Is this correct?".
  bool get heightUnusual => height != null && height! > settings.unusualHeight;

  /// Whether the height is 0, which saves as No altitude recorded.
  bool get heightZero => height != null && height! == 0;
}

/// The fields of a [ScoreRowDraft] as typed, kept while the draft's starting
/// values are replaced (see [ScoreEntryDraft.rebase]).
class _TypedFields {
  _TypedFields(ScoreRowDraft d)
    : timeText = d.timeText,
      heightText = d.heightText,
      landing = d.landing,
      landingText = d.landingText,
      lateLanding = d.lateLanding,
      noLandingBonus = d.noLandingBonus,
      motorRestart = d.motorRestart,
      outOfBounds = d.outOfBounds,
      noAltitude = d.noAltitude,
      overflight = d.overflight,
      overThirty = d.overThirty,
      limiterInvalid = d.limiterInvalid;

  final String timeText;
  final String heightText;
  final String? landing;
  final String landingText;
  final bool lateLanding;
  final bool noLandingBonus;
  final bool motorRestart;
  final bool outOfBounds;
  final bool noAltitude;
  final bool overflight;
  final bool overThirty;
  final bool limiterInvalid;

  VoidCallback restoreTo(ScoreRowDraft d) => () {
    d.timeText = timeText;
    d.heightText = heightText;
    d.landing = landing;
    d.landingText = landingText;
    d.lateLanding = lateLanding;
    d.noLandingBonus = noLandingBonus;
    d.motorRestart = motorRestart;
    d.outOfBounds = outOfBounds;
    d.noAltitude = noAltitude;
    d.overflight = overflight;
    d.overThirty = overThirty;
    d.limiterInvalid = limiterInvalid;
  };
}
