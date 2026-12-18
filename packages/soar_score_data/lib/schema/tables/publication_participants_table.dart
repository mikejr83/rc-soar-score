import 'package:drift/drift.dart';

import 'account_public_profiles_table.dart';
import 'publication_identities_table.dart';

/// `PublicationParticipant`: the table of publication participants, one column per model field.
@DataClassName('PublicationParticipantData')
class PublicationParticipants extends Table {
  TextColumn get id => text()();

  /// The publication the participant is in.
  TextColumn get publicationId =>
      text().references(PublicationIdentities, #id)();

  /// The pilot's public key in the publication.
  TextColumn get pilotKey => text()();

  /// The participation the participant came from, or null.
  TextColumn get sourceParticipationId => text().nullable()();

  /// The pilot's published details as JSON, or null.
  TextColumn get details => text().nullable()();

  /// The pilot's public profile, or null.
  TextColumn get publicProfileId =>
      text().nullable().references(AccountPublicProfiles, #id)();

  /// The UTC instant the participant was redacted, or null.
  TextColumn get redactedAt => text().nullable()();

  /// The UTC instant the participant was created.
  TextColumn get createdAt => text()();

  /// The UTC instant the participant was last updated.
  TextColumn get updatedAt => text()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<Set<Column>> get uniqueKeys => [
    {publicationId, pilotKey},
  ];

  @override
  List<String> get customConstraints => [
    'CHECK (redacted_at IS NULL OR (details IS NULL AND public_profile_id IS NULL))',
  ];
}

/// Columns of `publication_participants` that hold JSON as text.
const publicationParticipantsJsonColumns = <String>{'details'};
