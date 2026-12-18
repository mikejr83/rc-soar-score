import 'package:drift/drift.dart';

/// `ParticipantProfile`: the table of participant profiles, one column per model field.
@DataClassName('ParticipantProfileData')
class ParticipantProfiles extends Table {
  TextColumn get id => text()();

  /// The account that owns the profile.
  TextColumn get ownerAccountId => text()();

  /// The pilot's first name.
  TextColumn get firstName => text()();

  /// The pilot's last name.
  TextColumn get lastName => text()();

  /// The pilot's club, when set.
  TextColumn get club => text().nullable()();

  /// The pilot's FAI number, when set.
  TextColumn get faiNumber => text().nullable()();

  /// The pilot's national organization id, when set.
  TextColumn get nationalOrgId => text().nullable()();

  /// The pilot's city, when set.
  TextColumn get city => text().nullable()();

  /// The pilot's state or region, when set.
  TextColumn get state => text().nullable()();

  /// The pilot's country, when set.
  TextColumn get country => text().nullable()();

  /// The pilot's email, when set.
  TextColumn get email => text().nullable()();

  /// The UTC instant the profile was created.
  TextColumn get createdAt => text()();

  /// The UTC instant the profile was last updated.
  TextColumn get updatedAt => text()();
  IntColumn get revision => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {id};
}

/// Columns of `participant_profiles` that hold JSON as text.
const participantProfilesJsonColumns = <String>{};
