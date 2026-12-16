import 'package:equatable/equatable.dart';

import '../enums/authority.dart';
import '../enums/round_status.dart';
import '../enums/score_placeholder_state.dart';
import '../models/id.dart';
import '../models/matrix/matrix_assignment.dart';
import '../models/matrix/round.dart';
import '../models/participants/contest_participation.dart';
import '../models/scores/official_score.dart';
import '../models/scores/pending_promotion.dart';
import '../models/scores/score_attempt.dart';
import '../models/scores/score_placeholder.dart';

/// One slot of the matrix with the score entered for it, if any.
class ScoreSlot extends Equatable {
  const ScoreSlot({
    required this.placeholder,
    this.officialScore,
    this.pendingAttempt,
    this.pendingPromotion,
    this.officialAttemptAuthority,
  });

  factory ScoreSlot.fromJson(Map<String, Object?> json) {
    final official = json['official_score'] as Map<String, Object?>?;
    final pending = json['pending_attempt'] as Map<String, Object?>?;
    final promotion = json['pending_promotion'] as Map<String, Object?>?;
    return ScoreSlot(
      placeholder: ScorePlaceholder.fromJson(
        json['placeholder']! as Map<String, Object?>,
      ),
      officialScore: official == null ? null : OfficialScore.fromJson(official),
      pendingAttempt: pending == null ? null : ScoreAttempt.fromJson(pending),
      pendingPromotion: promotion == null
          ? null
          : PendingPromotion.fromJson(promotion),
      officialAttemptAuthority: switch (json['official_attempt_authority']) {
        final String text => Authority.values.firstWhere(
          (a) => _authorityText(a) == text,
          orElse: () => Authority.director,
        ),
        _ => null,
      },
    );
  }

  final ScorePlaceholder placeholder;

  /// The current official score, null until one is entered.
  final OfficialScore? officialScore;

  /// The newest attempt while the slot is `Submitted` or `InReview`: a
  /// pilot's preliminary score, not official until the director enters one.
  final ScoreAttempt? pendingAttempt;

  /// The director's mark-official that waits for the service (an installation
  /// whose contest syncs), or null. It is the pending projection of the
  /// adoption: the slot is not official yet, and results do not count it.
  final PendingPromotion? pendingPromotion;

  /// The authority the current official score's attempt was entered under:
  /// a participant or helper when the score came from a submission, the
  /// director when they entered it themselves. Null while there is no
  /// official score. It says who first entered the values, whoever made them
  /// official (see `OfficialScore.selectionOrigin` for that).
  final Authority? officialAttemptAuthority;

  Map<String, Object?> toJson() => {
    'placeholder': placeholder.toJson(),
    'official_score': officialScore?.toJson(),
    'pending_attempt': pendingAttempt?.toJson(),
    'pending_promotion': pendingPromotion?.toJson(),
    'official_attempt_authority': officialAttemptAuthority == null
        ? null
        : _authorityText(officialAttemptAuthority!),
  };

  @override
  List<Object?> get props => [
    placeholder,
    officialScore,
    pendingAttempt,
    pendingPromotion,
    officialAttemptAuthority,
  ];
}

/// The serialized text of [authority], as in `plan/data-model/enumerations.md`.
String _authorityText(Authority authority) => switch (authority) {
  Authority.director => 'Director',
  Authority.participant => 'Participant',
  Authority.helper => 'Helper',
  Authority.system => 'System',
  Authority.administrator => 'Administrator',
};

/// How far a round has been scored.
class RoundProgress extends Equatable {
  const RoundProgress({
    required this.roundId,
    required this.ordinal,
    required this.scored,
    required this.total,
    this.locked = false,
    this.lockedGroups = const [],
  });

  factory RoundProgress.fromJson(Map<String, Object?> json) => RoundProgress(
    roundId: Id.parse(json['round_id']! as String),
    ordinal: json['ordinal']! as int,
    scored: json['scored']! as int,
    total: json['total']! as int,
    locked: json['locked'] as bool? ?? false,
    lockedGroups: [
      for (final group in json['locked_groups'] as List<Object?>? ?? const [])
        group! as int,
    ],
  );

  /// Counts [round] from its live [assignments].
  ///
  /// A slot counts when it has a placeholder. It is scored when the
  /// placeholder is past `NotEntered`. A slot of a pilot who retired at or
  /// before the round and has no score is left out of both counts: nobody
  /// can enter it, so it is not missing. A retired pilot's slot that does
  /// hold a score still counts, as scored.
  factory RoundProgress.count(
    Round round,
    Iterable<MatrixAssignment> assignments, {
    required Map<Id, ScorePlaceholder> placeholders,
    required Map<Id, ContestParticipation> participations,
    Set<Id> excused = const {},
    Iterable<int> lockedGroups = const [],
  }) {
    var scored = 0;
    var total = 0;
    for (final assignment in assignments) {
      final placeholder = placeholders[assignment.id];
      if (placeholder == null) continue;
      final isScored = placeholder.state != ScorePlaceholderState.notEntered;
      final retired =
          participations[assignment.contestParticipationId]?.hasRetiredBy(
            round.ordinal,
          ) ??
          false;
      if ((retired || excused.contains(assignment.id)) && !isScored) continue;
      total++;
      if (isScored) scored++;
    }
    return RoundProgress(
      roundId: round.id,
      ordinal: round.ordinal,
      scored: scored,
      total: total,
      locked: round.status == RoundStatus.locked,
      lockedGroups: (lockedGroups.toList()..sort()),
    );
  }

  final Id roundId;
  final int ordinal;

  /// The slots of the round that have a score.
  final int scored;

  /// The slots of the round that can still be, or have been, scored.
  final int total;

  /// Whether the round itself is locked.
  final bool locked;

  /// The numbers of the round's groups that are locked on their own.
  final List<int> lockedGroups;

  bool get isComplete => total > 0 && scored == total;
  bool get isStarted => scored > 0;

  Map<String, Object?> toJson() => {
    'round_id': roundId.value,
    'ordinal': ordinal,
    'scored': scored,
    'total': total,
    'locked': locked,
    'locked_groups': lockedGroups,
  };

  @override
  List<Object?> get props => [
    roundId,
    ordinal,
    scored,
    total,
    locked,
    lockedGroups,
  ];
}

/// Every score slot of a contest's current matrix, with the progress of each
/// round.
class ContestScores extends Equatable {
  ContestScores({
    Iterable<ScoreSlot> slots = const [],
    Iterable<RoundProgress> rounds = const [],
  }) : slots = List.unmodifiable(slots),
       rounds = List.unmodifiable(rounds);

  factory ContestScores.fromJson(Map<String, Object?> json) => ContestScores(
    slots: [
      for (final slot in json['scores']! as List<Object?>)
        ScoreSlot.fromJson(slot! as Map<String, Object?>),
    ],
    rounds: [
      for (final round in json['rounds']! as List<Object?>)
        RoundProgress.fromJson(round! as Map<String, Object?>),
    ],
  );

  final List<ScoreSlot> slots;
  final List<RoundProgress> rounds;

  Map<String, Object?> toJson() => {
    'scores': [for (final slot in slots) slot.toJson()],
    'rounds': [for (final round in rounds) round.toJson()],
  };

  @override
  List<Object?> get props => [slots, rounds];
}
