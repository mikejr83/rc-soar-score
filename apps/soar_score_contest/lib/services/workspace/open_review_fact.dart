import 'package:equatable/equatable.dart';
import 'package:soar_score_api/soar_score_api.dart';
import 'package:soar_score_core/soar_score_core.dart';

import '../matrix/matrix_pilot.dart';

/// One open score review request, reduced to what the needs-attention row
/// names: the round, the group and who flew.
class OpenReviewFact extends Equatable {
  const OpenReviewFact({
    required this.round,
    required this.group,
    required this.pilot,
    this.locked = false,
  });

  /// The reviews of [reviews] as facts, ordered by round, group and pilot.
  /// The pilot is named when the current matrix knows the assignment, else
  /// shown by number, else as "a pilot".
  static List<OpenReviewFact> listOf(
    List<DirectorReviewDto> reviews, {
    required List<MatrixAssignment> assignments,
    required Map<Id, MatrixPilot> pilots,
  }) {
    final participationOf = {
      for (final assignment in assignments)
        assignment.id: assignment.contestParticipationId,
    };
    final facts = [
      for (final review in reviews)
        OpenReviewFact(
          round: review.round,
          group: review.group,
          pilot:
              pilots[participationOf[review.assignmentId]]?.name ??
              (review.pilotNumber == null
                  ? 'a pilot'
                  : 'pilot ${review.pilotNumber}'),
          locked: review.locked,
        ),
    ];
    facts.sort((a, b) {
      final byRound = a.round.compareTo(b.round);
      if (byRound != 0) {
        return byRound;
      }
      final byGroup = a.group.compareTo(b.group);
      return byGroup != 0 ? byGroup : a.pilot.compareTo(b.pilot);
    });
    return List.unmodifiable(facts);
  }

  final int round;
  final int group;
  final String pilot;

  /// The score, its group or its round is locked, so approving needs the
  /// locks cleared first.
  final bool locked;

  @override
  List<Object?> get props => [round, group, pilot, locked];
}
