import 'package:drift/drift.dart';

import 'accounts_table.dart';

/// `ParticipantDirectoryEntry`: the table of participant directory entries, one column per model field.
@DataClassName('ParticipantDirectoryEntryData')
class ParticipantDirectoryEntries extends Table {
  TextColumn get id => text()();

  /// The account the entry is for.
  TextColumn get accountId => text().references(Accounts, #id)();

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

  /// Whether the pilot is listed in the public directory.
  BoolColumn get isListed => boolean()();

  /// Whether the pilot's email is visible to directors.
  BoolColumn get emailVisibleToDirectors => boolean()();

  /// The UTC instant the entry was created.
  TextColumn get createdAt => text()();

  /// The UTC instant the entry was last updated.
  TextColumn get updatedAt => text()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<Set<Column>> get uniqueKeys => [
    {accountId},
  ];
}

/// Columns of `participant_directory_entries` that hold JSON as text.
const participantDirectoryEntriesJsonColumns = <String>{};
