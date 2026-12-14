import 'package:drift/drift.dart';

import '../../contests_table.dart';
import '../enum_values.dart';
import 'contest_configuration_revisions_table.dart';
import 'rounds_table.dart';

/// `ReFlight`: the table of re flights, one column per model field.
@DataClassName('ReFlightData')
class ReFlights extends Table {
  TextColumn get id => text()();
  TextColumn get contestId =>
      text().references(Contests, #id, onDelete: KeyAction.cascade)();
  TextColumn get creditedRoundId => text().references(Rounds, #id)();
  TextColumn get sourceRoundId => text().references(Rounds, #id)();

  /// The group the original flights came from.
  IntColumn get sourceGroup => integer()();

  /// Whether the re-flight is a group re-flight, a move, or a draw.
  TextColumn get type => text().check(type.isIn(reFlightTypeValues))();

  /// The re-flight's sequence within its source round and group.
  IntColumn get sequence => integer()();

  /// The earlier re-flight this one supersedes, or null.
  TextColumn get previousReflightId =>
      text().nullable().references(ReFlights, #id)();

  /// The re-flight's status, e.g. created, flown, or cancelled.
  TextColumn get status => text().check(status.isIn(reFlightStatusValues))();

  /// Why the re-flight was made.
  TextColumn get reason => text()();

  /// The round the re-flight is scheduled to fly in.
  TextColumn get scheduledRoundId => text().references(Rounds, #id)();

  /// The group the re-flight was actually flown in.
  IntColumn get flownGroup => integer()();

  /// Whether the director acknowledged a deviation from the plan.
  BoolColumn get deviationAcknowledged => boolean()();

  /// The group size requested for a draw, or null.
  IntColumn get requestedGroupSize => integer().nullable()();

  /// The largest group the round can take, or null.
  IntColumn get achievableMaxSize => integer().nullable()();

  /// Whether an out-of-band group size was confirmed.
  BoolColumn get sizeExceptionConfirmed => boolean()();

  /// The seed a drawn re-flight used, or null.
  IntColumn get randomSeed => integer().nullable()();

  /// The draw algorithm version used, or null.
  TextColumn get algorithmVersion => text().nullable()();
  TextColumn get configRevisionId =>
      text().references(ContestConfigurationRevisions, #id)();

  /// The account that created the re-flight.
  TextColumn get createdBy => text()();

  /// The UTC instant the re-flight was created.
  TextColumn get createdAt => text()();

  /// The account that finalized the flown group, or null.
  TextColumn get groupFinalizedBy => text().nullable()();

  /// The UTC instant the flown group was finalized, or null.
  TextColumn get groupFinalizedAt => text().nullable()();

  /// The account that finalized the re-flight, or null.
  TextColumn get finalizedBy => text().nullable()();

  /// The UTC instant the re-flight was finalized, or null.
  TextColumn get finalizedAt => text().nullable()();

  /// The account that cancelled the re-flight, or null.
  TextColumn get cancelledBy => text().nullable()();

  /// The UTC instant the re-flight was cancelled, or null.
  TextColumn get cancelledAt => text().nullable()();

  /// Why the re-flight was cancelled, or null.
  TextColumn get cancelReason => text().nullable()();
  IntColumn get revision => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<Set<Column>> get uniqueKeys => [
    {sourceRoundId, sourceGroup, sequence},
  ];
}

/// Columns of `re_flights` that hold JSON as text.
const reFlightsJsonColumns = <String>{};
