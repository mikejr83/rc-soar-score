import 'package:flutter/foundation.dart';

/// A problem that keeps a row from saving, tied to the field it belongs to.
class RowProblem {
  const RowProblem(this.field, this.message);

  /// The id of the score field, such as `time_flown`.
  final String field;
  final String message;
}

/// What the director has typed for one pilot's flight: the part every kind of
/// score entry shares (`plan/ui/contest-administration/briefs/scoring.md`).
///
/// It compares what was typed with what is saved, keeps a waiting pilot
/// submission apart from the director's own input, and holds the penalties.
/// The fields of the flight itself belong to the subclass.
///
/// A draft holds the raw text of each field, so a rejected value stays on
/// screen until it is corrected. [components] gives the request body of the
/// save.
abstract class ScoreEntryDraft extends ChangeNotifier {
  /// [saved] is what the draft is compared to; [shown] (default [saved]) is
  /// what the fields start with. They differ for a waiting pilot submission,
  /// which fills the form without being saved.
  ScoreEntryDraft({
    Map<String, Object?> saved = const {},
    Map<String, Object?>? shown,
  }) : _baseline = Map.of(saved) {
    _load(shown ?? saved);
    _markPrefill(saved, shown);
  }

  Map<String, Object?> _baseline;

  /// What the fields held right after they were filled from a waiting pilot
  /// submission (differing from the saved score), or null when they were not.
  Map<String, Object?>? _prefill;

  String penaltyText = '';
  String cumulativePenaltyText = '';

  /// True once the director confirmed that an empty or zeroing row is a zero.
  bool zeroConfirmed = false;

  // What the subclass adds.

  /// Fills the flight's fields from the stored components [saved].
  @protected
  void loadFields(Map<String, Object?> saved);

  /// Everything the flight's fields hold, to tell whether they were edited.
  @protected
  List<Object?> get fieldValues;

  /// Remembers the flight's fields as typed and returns how to put them back.
  @protected
  VoidCallback keepFields();

  /// The components of the flight's fields, without the penalties.
  @protected
  Map<String, Object?> get fieldComponents;

  /// Why the flight's fields cannot be saved yet.
  @protected
  List<RowProblem> get fieldProblems;

  /// Whether the flight's fields hold nothing at all.
  @protected
  bool get fieldsBlank;

  /// [saved] as this form would send it, for a form that leaves out parts of
  /// some stored scores.
  @protected
  Map<String, Object?> asEntered(Map<String, Object?> saved) => saved;

  /// Whether a stored [value] of 0 for [key] says something an absent one
  /// does not.
  @protected
  bool zeroIsValue(String key) => key == 'cumulative_penalty';

  /// Whether saving would record a zero that the director must acknowledge.
  bool get needsZeroConfirmation;

  // Loading.

  void _load(Map<String, Object?> saved) {
    loadFields(saved);
    final penalty = saved['flight_penalty'];
    penaltyText = penalty is num && penalty > 0 ? '${penalty.toInt()}' : '';
    final cumulative = saved['cumulative_penalty'];
    cumulativePenaltyText = cumulative is num ? '${cumulative.toInt()}' : '';
    zeroConfirmed = false;
    _loadedCumulative = cumulativePenaltyText;
    _loadedFields = _fields;
  }

  String get _fields =>
      [...fieldValues, penaltyText, cumulativePenaltyText].join('\u0000');

  late String _loadedFields;

  /// Whether anything was typed or toggled since the fields were last filled
  /// from a score. Unlike [isDirty] this sees invalid text too, which parses
  /// to nothing and so compares equal to an empty row.
  bool get editedSinceLoad => _fields != _loadedFields;

  late String _loadedCumulative;

  /// Whether the cumulative penalty was typed over since the fields were last
  /// filled from a score.
  bool get cumulativePenaltyEdited =>
      cumulativePenaltyText != _loadedCumulative;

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
    _prefill = shown != null && !sameComponents(shown, saved)
        ? components
        : null;
  }

  /// Whether the fields still hold exactly what a pilot submission filled
  /// in: the director has not changed anything since. Such a form can be
  /// replaced by a newer submission; once edited it is never overwritten.
  bool get isUntouchedPrefill =>
      _prefill != null && sameComponents(components, _prefill!);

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
    final restoreFields = keepFields();
    final penalty = penaltyText;
    final cumulative = cumulativePenaltyText;
    final confirmed = zeroConfirmed;
    _load(shown ?? saved);
    // A refreshed pilot submission stays recognizable, so typing exactly its
    // values leaves the row as an untouched prefill, not a director entry.
    _markPrefill(saved, shown);
    final starting = _loadedFields;
    restoreFields();
    penaltyText = penalty;
    cumulativePenaltyText = cumulative;
    zeroConfirmed = confirmed;
    _loadedFields = starting;
  }

  // Penalties.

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

  void setPenalty(String value) {
    penaltyText = value;
    changed();
  }

  void setCumulativePenalty(String value) {
    cumulativePenaltyText = value;
    changed();
  }

  /// Tells the page about typed input, which takes back a zero confirmation.
  @protected
  void changed() {
    zeroConfirmed = false;
    notifyListeners();
  }

  void confirmZero() {
    zeroConfirmed = true;
    notifyListeners();
  }

  // State.

  /// Whether the flight's own fields hold nothing, whatever the penalties.
  bool get fieldsAreBlank => fieldsBlank;

  /// Nothing entered at all: no values, no status, no penalty.
  bool get isBlank =>
      fieldsBlank &&
      penaltyText.trim().isEmpty &&
      cumulativePenaltyText.trim().isEmpty;

  /// What the save would send. Fields that are off or empty are left out.
  Map<String, Object?> get components {
    final out = fieldComponents;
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
  bool get isDirty => !sameComponents(components, asEntered(_baseline));

  /// Whether [a] and [b] are the same score, whatever was left out of either.
  @protected
  bool sameComponents(Map<String, Object?> a, Map<String, Object?> b) {
    Map<String, Object?> clean(Map<String, Object?> m) => {
      for (final e in m.entries)
        if (e.value != null &&
            e.value != false &&
            (e.value != 0 || zeroIsValue(e.key)))
          e.key: e.value is num ? (e.value! as num).toDouble() : e.value,
    };
    return mapEquals(clean(a), clean(b));
  }

  /// Why this row cannot be saved yet. Empty when it can.
  List<RowProblem> get problems => [
    ...fieldProblems,
    if (penaltyMalformed)
      const RowProblem(
        'flight_penalty',
        'A whole number of points, 0 or more.',
      ),
    if (cumulativePenaltyMalformed)
      const RowProblem(
        'cumulative_penalty',
        'A whole number of points, 0 or more.',
      ),
  ];
}
