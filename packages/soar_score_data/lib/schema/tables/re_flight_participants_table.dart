import 'package:drift/drift.dart';

import '../../contests_table.dart';
import '../enum_values.dart';
import 'contest_participations_table.dart';
import 'matrix_assignments_table.dart';
import 're_flights_table.dart';

/// `ReFlightParticipant`: the table of re flight participants, one column per model field.
@DataClassName('ReFlightParticipantData')
class ReFlightParticipants extends Table {
  TextColumn get id => text()();
  TextColumn get contestId =>
      text().references(Contests, #id, onDelete: KeyAction.cascade)();
  TextColumn get reFlightId => text().references(ReFlights, #id)();
  TextColumn get contestParticipationId =>
      text().references(ContestParticipations, #id)();

  /// The participant's role, e.g. a flier or excluded.
  TextColumn get role =>
      text().check(role.isIn(reFlightParticipantRoleValues))();

  /// Why the participant is excluded, when they are.
  TextColumn get excludedReason =>
      text().nullable().check(excludedReason.isIn(excludedReasonValues))();

  /// The participant's position in a drawn group, or null.
  IntColumn get drawPosition => integer().nullable()();

  /// The participant's response to the re-flight.
  TextColumn get response =>
      text().check(response.isIn(reFlightResponseValues))();

  /// Who recorded the response, or null.
  TextColumn get respondedBy =>
      text().nullable().check(respondedBy.isIn(responseActorValues))();

  /// The UTC instant the response was recorded, or null.
  TextColumn get respondedAt => text().nullable()();

  /// Whether the participant has been notified.
  TextColumn get notificationState =>
      text().check(notificationState.isIn(notificationStateValues))();

  /// The UTC instant the participant was notified, or null.
  TextColumn get notifiedAt => text().nullable()();

  /// The UTC instant the participant acknowledged, or null.
  TextColumn get acknowledgedAt => text().nullable()();

  /// The assignment the participant's re-flight flight is, or null.
  TextColumn get assignmentId =>
      text().nullable().references(MatrixAssignments, #id)();
  IntColumn get revision => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<Set<Column>> get uniqueKeys => [
    {reFlightId, contestParticipationId},
  ];

  @override
  List<String> get customConstraints => [
    "CHECK ((role = 'Excluded') = (excluded_reason IS NOT NULL))",
  ];
}

/// Columns of `re_flight_participants` that hold JSON as text.
const reFlightParticipantsJsonColumns = <String>{};
