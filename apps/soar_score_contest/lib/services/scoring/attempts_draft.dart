import 'package:flutter/foundation.dart';
import 'package:soar_score_core/soar_score_core.dart';

import '../../l10n/app_localizations.dart';
import '../../l10n/app_localizations_en.dart';
import 'score_entry_area.dart';
import 'score_entry_draft.dart';
import 'time_entry.dart';

/// A problem with the typed attempts, worded for the reader's language by
/// [textIn].
class AttemptProblem extends RowProblem {
  AttemptProblem(this.kind, this.area, {this.number, this.total})
    : super(
        number == null ? attemptsTotalField : attemptField(number),
        _message(AppLocalizationsEn(), kind, area, total),
      );

  final AttemptProblemKind kind;
  final AttemptsEntryArea area;

  /// The attempt it belongs to, from 1, or null for the whole row.
  final int? number;

  /// What the times add up to, for [AttemptProblemKind.total].
  final double? total;

  String textIn(AppLocalizations words) => _message(words, kind, area, total);

  static String _message(
    AppLocalizations words,
    AttemptProblemKind kind,
    AttemptsEntryArea area,
    double? total,
  ) {
    String limit() => TimeEntry.clock(area.longestSeconds);
    return switch (kind) {
      AttemptProblemKind.unreadable => words.scoreAttemptUnreadable,
      AttemptProblemKind.secondsTooHigh => words.scoreAttemptSecondsTooHigh,
      AttemptProblemKind.tooPrecise =>
        area.timeDecimals == 0
            ? words.scoreAttemptWholeSeconds
            : words.scoreAttemptTooPrecise(area.timeDecimals),
      AttemptProblemKind.zeroRefused => words.scoreAttemptZeroRefused,
      AttemptProblemKind.tooLong =>
        area.workingTimeSeconds == null
            ? words.scoreAttemptTooLongWindow(limit())
            : words.scoreAttemptTooLong(limit()),
      AttemptProblemKind.gap => words.scoreAttemptGap,
      AttemptProblemKind.total => words.scoreAttemptsTotalTooLong(
        area.clock(total!),
        limit(),
      ),
    };
  }
}

/// The attempts typed for one flight of a round with a task.
///
/// Three states stay apart throughout: an empty attempt was not flown, a 0
/// was flown and scores nothing, and a time.
class AttemptsDraft extends ScoreEntryDraft {
  AttemptsDraft({required this.area, super.saved, super.shown});

  final AttemptsEntryArea area;

  List<String> _texts = const [];

  /// The text of each attempt of the task, in entry order.
  List<String> get texts => List.unmodifiable(_texts);

  TimeEntry entryAt(int index) =>
      TimeEntry.parse(_texts[index], timeDecimals: area.timeDecimals);

  /// The valid time of each attempt, or null for one that is empty or can't
  /// be read.
  List<double?> get times => [
    for (var i = 0; i < _texts.length; i++) _seconds(entryAt(i)),
  ];

  /// The parser adds minutes and fraction; rounding gives the double nearest
  /// to what was typed, so equal times compare equal.
  static double? _seconds(TimeEntry entry) => switch (entry.seconds) {
    final value? => (value * 1000).round() / 1000,
    null => null,
  };

  /// How many attempts hold something, a 0 included.
  int get filled => _texts.where((t) => t.trim().isNotEmpty).length;

  @override
  void loadFields(Map<String, Object?> saved) {
    _texts = [
      for (var i = 1; i <= area.attemptCount; i++)
        switch (saved[attemptField(i)]) {
          final num seconds when seconds == 0 => '0',
          final num seconds => area.clock(seconds),
          _ => '',
        },
    ];
  }

  @override
  List<Object?> get fieldValues => _texts;

  @override
  VoidCallback keepFields() {
    final typed = _texts;
    return () => _texts = typed;
  }

  void setAttempt(int index, String text) {
    _texts = [..._texts]..[index] = text;
    changed();
  }

  /// Empties every attempt. A penalty stays.
  void clearAttempts() {
    _texts = [for (final _ in _texts) ''];
    changed();
  }

  @override
  Map<String, Object?> get fieldComponents => area.componentsOf(times);

  @override
  bool get fieldsBlank => _texts.every((t) => t.trim().isEmpty);

  @override
  bool zeroIsValue(String key) => isAttemptField(key) || super.zeroIsValue(key);

  /// No attempts or only zeros score 0, which the director acknowledges.
  @override
  bool get needsZeroConfirmation => times.every((t) => t == null || t == 0);

  @override
  List<AttemptProblem> get fieldProblems => [
    for (final issue in area.problemsOf([
      for (var i = 0; i < _texts.length; i++) _typedAt(i),
    ]))
      AttemptProblem(
        issue.kind,
        area,
        number: issue.number,
        total: issue.total,
      ),
  ];

  TypedAttempt _typedAt(int index) {
    final entry = entryAt(index);
    final time = _seconds(entry);
    return (
      time: time,
      unread: time != null || entry.isEmpty ? null : _unreadKind(entry.display),
    );
  }

  /// Why text read as [shown] is not a time.
  static AttemptProblemKind _unreadKind(String? shown) {
    if (shown == null) return AttemptProblemKind.unreadable;
    final seconds = int.parse(shown.split(':').last.split('.').first);
    return seconds > 59
        ? AttemptProblemKind.secondsTooHigh
        : AttemptProblemKind.tooPrecise;
  }

  /// The problem of the attempt at [index], or null.
  AttemptProblem? problemAt(int index) =>
      fieldProblems.where((p) => p.number == index + 1).firstOrNull;

  /// The problem of the attempts together, or null.
  AttemptProblem? get rowProblem =>
      fieldProblems.where((p) => p.number == null).firstOrNull;
}
