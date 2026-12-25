import 'package:flutter/foundation.dart';

import '../../l10n/app_localizations.dart';
import '../../l10n/app_localizations_en.dart';
import 'score_entry_settings.dart';
import 'time_entry.dart';

/// A problem that keeps a row from saving, tied to the field it belongs to.
class RowProblem {
  const RowProblem(this.field, this.message);

  /// The F5J field id, such as `time_flown`.
  final String field;
  final String message;
}

/// What the director has typed for one pilot's flight, and the rules that
/// follow from it (`plan/ui/contest-administration/briefs/scoring.md`).
///
/// Holds the raw text of each field, so a rejected value stays on screen
/// until it is corrected. [components] gives the request body of the save.
class ScoreRowDraft extends ChangeNotifier {
  /// [saved] is what the draft is compared to; [shown] (default [saved]) is
  /// what the fields start with. They differ for a waiting pilot submission,
  /// which fills the form without being saved.
  ScoreRowDraft({
    required this.settings,
    Map<String, Object?> saved = const {},
    Map<String, Object?>? shown,
  }) : _baseline = Map.of(saved) {
    _load(shown ?? saved);
    _markPrefill(saved, shown);
  }

  final ScoreEntrySettings settings;
  Map<String, Object?> _baseline;

  /// What the fields held right after they were filled from a waiting pilot
  /// submission (differing from the saved score), or null when they were not.
  Map<String, Object?>? _prefill;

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
  String penaltyText = '';
  String cumulativePenaltyText = '';

  /// True once the director confirmed that an empty or zeroing row is a zero.
  bool zeroConfirmed = false;

  void _load(Map<String, Object?> saved) {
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
    final penalty = saved['flight_penalty'];
    penaltyText = penalty is num && penalty > 0 ? '${penalty.toInt()}' : '';
    final cumulative = saved['cumulative_penalty'];
    cumulativePenaltyText = cumulative is num ? '${cumulative.toInt()}' : '';
    zeroConfirmed = false;
    _loadedFields = _fields;
  }

  /// Everything the fields hold, as text, to tell whether they were edited.
  String get _fields => [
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
    penaltyText,
    cumulativePenaltyText,
  ].join('\u0000');

  late String _loadedFields;

  /// Whether anything was typed or toggled since the fields were last filled
  /// from a score. Unlike [isDirty] this sees invalid text too, which parses
  /// to nothing and so compares equal to an empty row.
  bool get editedSinceLoad => _fields != _loadedFields;

  /// Whether Revert has anything to undo: the fields differ from the values
  /// the form started with (the saved score or the pilot's submission), or a
  /// zero was confirmed since. [isDirty] compares with the saved score only,
  /// so it stays true for an untouched pilot prefill.
  bool get canRevert => editedSinceLoad || zeroConfirmed;

  /// Replaces the draft with [saved], after a save or a reload. [shown]
  /// fills the fields instead when it is given (see the constructor).
  void resetTo(Map<String, Object?> saved, {Map<String, Object?>? shown}) {
    _baseline = Map.of(saved);
    _load(shown ?? saved);
    _markPrefill(saved, shown);
    notifyListeners();
  }

  void _markPrefill(Map<String, Object?> saved, Map<String, Object?>? shown) {
    _prefill = shown != null && !_same(shown, saved) ? components : null;
  }

  /// Whether the fields still hold exactly what a pilot submission filled
  /// in: the director has not changed anything since. Such a form can be
  /// replaced by a newer submission; once edited it is never overwritten.
  bool get isUntouchedPrefill =>
      _prefill != null && _same(components, _prefill!);

  /// Keeps what was typed and makes [saved] the baseline it is compared to.
  ///
  /// [shown] is what Revert would restore now (see [resetTo]). It becomes the
  /// starting values [editedSinceLoad] and [canRevert] compare to, while the
  /// typed fields and a zero confirmation stay as they are.
  void rebase(Map<String, Object?> saved, {Map<String, Object?>? shown}) {
    _baseline = Map.of(saved);
    _prefill = null;
    _retarget(saved, shown);
    notifyListeners();
  }

  /// Makes [shown] what Revert restores and compares to, keeping the typed
  /// fields, the saved baseline and a zero confirmation. For a row whose
  /// saved score moved on and is resolved with Keep mine or Take theirs.
  void retarget(Map<String, Object?> shown) {
    _retarget(_baseline, shown);
    notifyListeners();
  }

  void _retarget(Map<String, Object?> saved, Map<String, Object?>? shown) {
    final typed = _TypedFields(this);
    _load(shown ?? saved);
    // A refreshed pilot submission stays recognizable, so typing exactly its
    // values leaves the row as an untouched prefill, not a director entry.
    _markPrefill(saved, shown);
    final starting = _loadedFields;
    typed.restore(this);
    _loadedFields = starting;
  }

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

  int? get penalty => int.tryParse(penaltyText.trim());

  bool get penaltyMalformed =>
      penaltyText.trim().isNotEmpty && (penalty == null || penalty! < 0);

  /// The cumulative penalty: `null` when the field is empty (never applied),
  /// or the whole number typed, including `0` (a removal).
  int? get cumulativePenalty => cumulativePenaltyText.trim().isEmpty
      ? null
      : int.tryParse(cumulativePenaltyText.trim());

  bool get cumulativePenaltyMalformed =>
      cumulativePenaltyText.trim().isNotEmpty &&
      (cumulativePenalty == null || cumulativePenalty! < 0);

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

  void _changed() {
    zeroConfirmed = false;
    notifyListeners();
  }

  void setTime(String value) {
    timeText = value;
    _changed();
  }

  void setHeight(String value) {
    heightText = value;
    _changed();
  }

  /// Sets the landing from the keypad or a chip: [text] is what the field
  /// shows, [key] the table entry its points match (null when none does).
  void setLandingEntry(String text, String? key) {
    landingText = text;
    landing = key;
    _changed();
  }

  void setLanding(String? key) {
    landing = key;
    landingText = '';
    _changed();
  }

  void setPenalty(String value) {
    penaltyText = value;
    _changed();
  }

  void setCumulativePenalty(String value) {
    cumulativePenaltyText = value;
    _changed();
  }

  void setLateLanding(bool on) {
    lateLanding = on;
    if (on) {
      landing = null;
      landingText = '';
      noLandingBonus = false;
    }
    _changed();
  }

  void setNoLandingBonus(bool on) {
    noLandingBonus = on;
    if (on) {
      landing = null;
      landingText = '';
    }
    _changed();
  }

  void setMotorRestart(bool on) {
    motorRestart = on;
    if (on) _zeroMeasurements();
    _changed();
  }

  void setOutOfBounds(bool on) {
    outOfBounds = on;
    if (on) _zeroMeasurements();
    _changed();
  }

  void setNoAltitude(bool on) {
    noAltitude = on;
    if (on) _zeroMeasurements();
    _changed();
  }

  void setOverflight(bool on) {
    overflight = on;
    if (on) _zeroMeasurements();
    _changed();
  }

  void setOverThirty(bool on) {
    overThirty = on;
    if (on) _zeroMeasurements();
    _changed();
  }

  void setLimiterInvalid(bool on) {
    limiterInvalid = on;
    if (on) _zeroMeasurements();
    _changed();
  }

  void confirmZero() {
    zeroConfirmed = true;
    notifyListeners();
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

  /// Nothing entered at all: no values, no status, no penalty.
  bool get isBlank =>
      timeText.trim().isEmpty &&
      heightText.trim().isEmpty &&
      landing == null &&
      !lateLanding &&
      !noLandingBonus &&
      !zeroing &&
      penaltyText.trim().isEmpty &&
      cumulativePenaltyText.trim().isEmpty;

  /// Whether saving would record a zero that the director must acknowledge:
  /// nothing entered, a zeroing status, or a Late landing, No landing bonus or
  /// selected landing points without a flight time. Every duration profile
  /// scores such a flight zero before the landing counts.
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

  /// What the save would send. Fields that are off or empty are left out.
  Map<String, Object?> get components {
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
    final points = penalty;
    if (points != null && points > 0) out['flight_penalty'] = points;
    final cumulative = cumulativePenalty;
    if (cumulative != null) {
      // Unlike the flight penalty, 0 is a real value: an applied penalty
      // that was removed. It is stored, not dropped.
      out['cumulative_penalty'] = cumulative;
    }
    return out;
  }

  /// Whether the typed values differ from what is saved.
  bool get isDirty => !_same(components, _asEntered(_baseline));

  /// [saved] as this form would send it: a zeroing flight keeps no time,
  /// height or landing, and a late landing or one without a bonus keeps no
  /// landing, because the form leaves those off. A score saved with both (seed
  /// data, an import) then compares equal to the untouched form instead of
  /// showing as unsaved.
  static Map<String, Object?> _asEntered(Map<String, Object?> saved) {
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

  static bool _same(Map<String, Object?> a, Map<String, Object?> b) {
    Map<String, Object?> clean(Map<String, Object?> m) => {
      for (final e in m.entries)
        if (e.value != null &&
            e.value != false &&
            (e.value != 0 || e.key == 'cumulative_penalty'))
          e.key: e.value is num ? (e.value! as num).toDouble() : e.value,
    };
    final x = clean(a);
    final y = clean(b);
    if (x.length != y.length) return false;
    for (final key in x.keys) {
      if (x[key] != y[key]) return false;
    }
    return true;
  }

  /// Whether points were typed in the landing field that no table entry has.
  bool get landingBad =>
      !zeroing &&
      !lateLanding &&
      !noLandingBonus &&
      landingText.trim().isNotEmpty &&
      landing == null;

  /// Why this row cannot be saved yet. Empty when it can.
  List<RowProblem> get problems {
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
    if (penaltyMalformed) {
      out.add(
        const RowProblem(
          'flight_penalty',
          'A whole number of points, 0 or more.',
        ),
      );
    }
    if (cumulativePenaltyMalformed) {
      out.add(
        const RowProblem(
          'cumulative_penalty',
          'A whole number of points, 0 or more.',
        ),
      );
    }
    return out;
  }

  /// Whether the launch height asks "Is this correct?".
  bool get heightUnusual => height != null && height! > settings.unusualHeight;

  /// Whether the height is 0, which saves as No altitude recorded.
  bool get heightZero => height != null && height! == 0;
}

/// The fields of a [ScoreRowDraft] as typed, kept while the draft's starting
/// values are replaced (see [ScoreRowDraft.rebase]).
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
      limiterInvalid = d.limiterInvalid,
      penaltyText = d.penaltyText,
      cumulativePenaltyText = d.cumulativePenaltyText,
      zeroConfirmed = d.zeroConfirmed;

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
  final String penaltyText;
  final String cumulativePenaltyText;
  final bool zeroConfirmed;

  void restore(ScoreRowDraft d) {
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
    d.penaltyText = penaltyText;
    d.cumulativePenaltyText = cumulativePenaltyText;
    d.zeroConfirmed = zeroConfirmed;
  }
}
