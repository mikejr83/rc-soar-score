import 'dart:convert';

import 'key_value_store.dart';

/// A score send that has not been answered yet. Its id is reused for every
/// retry, so the server never stores the score twice.
class PendingSubmission {
  const PendingSubmission({
    required this.mutationId,
    required this.matrixRevision,
    this.taskCode,
    this.components,
  });

  factory PendingSubmission.fromJson(Map<String, Object?> json) =>
      PendingSubmission(
        mutationId: json['mutationId']! as String,
        matrixRevision: json['matrixRevision']! as int,
        taskCode: json['taskCode'] as String?,
        components: (json['components'] as Map?)?.cast<String, Object?>(),
      );

  final String mutationId;
  final int matrixRevision;

  /// The task the score was entered for, null without one. A retry keeps it,
  /// whatever the round's task is by then, so the server can refuse the score.
  final String? taskCode;

  /// What a score with a [taskCode] sends, so a retry sends exactly the same
  /// even when the contest's settings changed meanwhile.
  final Map<String, Object?>? components;

  Map<String, Object?> toJson() => {
    'mutationId': mutationId,
    'matrixRevision': matrixRevision,
    'taskCode': ?taskCode,
    'components': ?components,
  };
}

/// Attempts typed for a task the round no longer has, kept to be read until
/// the score for the new task is in.
class ReplacedAttempts {
  const ReplacedAttempts({
    required this.taskCode,
    required this.attempts,
    this.wasSent = false,
  });

  factory ReplacedAttempts.fromJson(Map<String, Object?> json) =>
      ReplacedAttempts(
        taskCode: json['taskCode']! as String,
        attempts: (json['attempts']! as List).cast<String>(),
        wasSent: json['wasSent'] as bool? ?? false,
      );

  final String taskCode;

  /// As typed, by attempt; empty text was not flown.
  final List<String> attempts;

  /// Submit had been pressed, so the pilot may think the score was sent.
  final bool wasSent;

  Map<String, Object?> toJson() => {
    'taskCode': taskCode,
    'attempts': attempts,
    'wasSent': wasSent,
  };
}

/// What the pilot has typed for one flight, kept so a reload or a dead
/// connection loses nothing. Not a score: nothing here is official.
class ScoreDraft {
  const ScoreDraft({
    this.time = '',
    this.height = '',
    this.penalty = '0',
    this.landingId,
    this.noLandingBonus = false,
    this.lateLanding = false,
    this.motorRestart = false,
    this.outOfBounds = false,
    this.noAltitude = false,
    this.overflight = false,
    this.over30Late = false,
    this.limiterInvalid = false,
    this.attempts = const [],
    this.taskCode,
    this.replaced,
    this.pending,
  });

  factory ScoreDraft.fromJson(Map<String, Object?> json) => ScoreDraft(
    time: json['time'] as String? ?? '',
    height: json['height'] as String? ?? '',
    penalty: json['penalty'] as String? ?? '0',
    landingId: json['landingId'] as String?,
    noLandingBonus: json['noLandingBonus'] as bool? ?? false,
    lateLanding: json['lateLanding'] as bool? ?? false,
    motorRestart: json['motorRestart'] as bool? ?? false,
    outOfBounds: json['outOfBounds'] as bool? ?? false,
    noAltitude: json['noAltitude'] as bool? ?? false,
    overflight: json['overflight'] as bool? ?? false,
    over30Late: json['over30Late'] as bool? ?? false,
    limiterInvalid: json['limiterInvalid'] as bool? ?? false,
    attempts: (json['attempts'] as List?)?.cast<String>() ?? const [],
    taskCode: json['taskCode'] as String?,
    replaced: json['replaced'] == null
        ? null
        : ReplacedAttempts.fromJson(
            (json['replaced']! as Map).cast<String, Object?>(),
          ),
    pending: json['pending'] == null
        ? null
        : PendingSubmission.fromJson(
            (json['pending']! as Map).cast<String, Object?>(),
          ),
  );

  final String time;
  final String height;
  final String penalty;
  final String? landingId;

  /// The pilot said the landing earns no bonus, so no [landingId] is missing.
  final bool noLandingBonus;
  final bool lateLanding;
  final bool motorRestart;
  final bool outOfBounds;
  final bool noAltitude;
  final bool overflight;
  final bool over30Late;
  final bool limiterInvalid;

  /// The attempts as typed, in order; empty text was not flown.
  final List<String> attempts;

  /// The task [attempts] were typed for, null without one.
  final String? taskCode;

  /// What was typed for the task before this one.
  final ReplacedAttempts? replaced;

  /// Set once the pilot has pressed Submit and until the server answers.
  final PendingSubmission? pending;

  Map<String, Object?> toJson() => {
    'time': time,
    'height': height,
    'penalty': penalty,
    'landingId': landingId,
    'noLandingBonus': noLandingBonus,
    'lateLanding': lateLanding,
    'motorRestart': motorRestart,
    'outOfBounds': outOfBounds,
    'noAltitude': noAltitude,
    'overflight': overflight,
    'over30Late': over30Late,
    'limiterInvalid': limiterInvalid,
    if (attempts.isNotEmpty) 'attempts': attempts,
    'taskCode': ?taskCode,
    'replaced': ?replaced?.toJson(),
    'pending': pending?.toJson(),
  };

  /// This draft with [replaced], which the form keeps and its fields do not.
  ScoreDraft withReplaced(ReplacedAttempts? replaced) => replaced == null
      ? this
      : ScoreDraft(
          attempts: attempts,
          taskCode: taskCode,
          replaced: replaced,
          pending: pending,
        );

  /// This draft for a round that now has the task [code], null for none.
  ///
  /// Attempts belong to the task they were typed for, so they are never carried
  /// over: they move to [replaced]. [wasSent] says Submit had been pressed for
  /// them, and [wasShown] that the pilot has the old task on screen, so a
  /// change is worth telling even when nothing was typed. A task that comes
  /// back gets its attempts back.
  ScoreDraft forTask(
    String? code, {
    bool wasSent = false,
    bool wasShown = false,
  }) {
    if (code == taskCode) return this;
    final isTyped = wasSent || attempts.any((a) => a.trim().isNotEmpty);
    ReplacedAttempts? old() => taskCode == null
        ? null
        : ReplacedAttempts(
            taskCode: taskCode!,
            attempts: attempts,
            wasSent: wasSent,
          );
    final kept = isTyped ? old() : replaced ?? (wasShown ? old() : null);
    return kept != null && kept.taskCode == code
        ? ScoreDraft(taskCode: code, attempts: kept.attempts)
        : ScoreDraft(taskCode: code, replaced: kept);
  }
}

/// Keeps one [ScoreDraft] per flight.
class ScoreDraftStore {
  const ScoreDraftStore(this._store);

  final KeyValueStore _store;

  /// A re-flight has a draft of its own, apart from the original flight's;
  /// the original's key is the one drafts have always had.
  static String _key(String contestId, String pilotId, int round, int flight) =>
      'soar_score_self_score.draft.$contestId.$pilotId.$round'
      '${flight == 1 ? '' : '.flight$flight'}';

  ScoreDraft? read(
    String contestId,
    String pilotId,
    int round, {
    int flight = 1,
  }) {
    try {
      final raw = _store.read(_key(contestId, pilotId, round, flight));
      if (raw == null) return null;
      return ScoreDraft.fromJson(
        (jsonDecode(raw) as Map).cast<String, Object?>(),
      );
    } on Object {
      // A damaged or blocked entry counts as no draft.
      return null;
    }
  }

  void write(
    String contestId,
    String pilotId,
    int round,
    ScoreDraft draft, {
    int flight = 1,
  }) {
    try {
      _store.write(
        _key(contestId, pilotId, round, flight),
        jsonEncode(draft.toJson()),
      );
    } on Object {
      // Storage can be blocked. The form still works until the page closes.
    }
  }

  void clear(String contestId, String pilotId, int round, {int flight = 1}) {
    try {
      _store.remove(_key(contestId, pilotId, round, flight));
    } on Object {
      // See write.
    }
  }
}
