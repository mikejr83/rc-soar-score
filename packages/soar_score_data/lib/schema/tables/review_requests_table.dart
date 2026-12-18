import 'package:drift/drift.dart';

import '../../contests_table.dart';
import '../enum_values.dart';
import 'score_attempts_table.dart';
import 'score_placeholders_table.dart';

/// `ReviewRequest`: the table of review requests, one column per model field.
@DataClassName('ReviewRequestData')
class ReviewRequests extends Table {
  TextColumn get id => text()();
  TextColumn get contestId =>
      text().references(Contests, #id, onDelete: KeyAction.cascade)();

  /// The score placeholder the request is for.
  TextColumn get scorePlaceholderId =>
      text().references(ScorePlaceholders, #id)();

  /// The proposed score components as JSON.
  TextColumn get proposedComponents => text()();

  /// The message the participant included, when set.
  TextColumn get participantMessage => text().nullable()();

  /// The account that requested the review.
  TextColumn get requesterId => text()();

  /// `Account`, `GuestPilot` or `GuestHelper` (v6).
  TextColumn get requesterKind => text()
      .withDefault(const Constant('Account'))
      .check(requesterKind.isIn(reviewRequesterKindValues))();

  /// The invitation a guest requester used (v6); set exactly when the requester is a guest.
  TextColumn get invitationId => text().nullable().check(
    const CustomExpression<bool>(
      "(requester_kind = 'Account') = (invitation_id IS NULL)",
    ),
  )();

  /// The caller's retry key, unique per contest (v6); null before v6.
  TextColumn get clientMutationId => text().nullable()();

  /// The score revision the request was based on.
  IntColumn get baseScoreRevision => integer()();

  /// The UTC instant the request was made.
  TextColumn get requestedAt => text()();

  /// The request's state, for example submitted or decided.
  TextColumn get state => text().check(state.isIn(reviewRequestStateValues))();

  /// The account that decided the request, or null.
  TextColumn get decisionActorId => text().nullable()();

  /// The UTC instant the decision was made, or null.
  TextColumn get decisionTime => text().nullable()();

  /// The message on the decision, when set.
  TextColumn get decisionMessage => text().nullable()();

  /// The attempt the request produced, when one does.
  TextColumn get resultingAttemptId =>
      text().nullable().references(ScoreAttempts, #id)();
  IntColumn get revision => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<String> get customConstraints => [
    "CHECK (state <> 'Submitted' OR (decision_actor_id IS NULL AND decision_time IS NULL AND resulting_attempt_id IS NULL))",
  ];
}

/// Columns of `review_requests` that hold JSON as text.
const reviewRequestsJsonColumns = <String>{'proposed_components'};
