import 'package:drift/drift.dart';

import '../../contests_table.dart';
import '../enum_values.dart';
import 'account_public_profiles_table.dart';

/// `PublicationIdentity`: the table of publication identities, one column per model field.
@DataClassName('PublicationIdentityData')
class PublicationIdentities extends Table {
  TextColumn get id => text()();

  /// The contest the identity is for, or null.
  TextColumn get contestId => text().nullable().references(
    Contests,
    #id,
    onDelete: KeyAction.setNull,
  )();

  /// The owner's public profile, or null.
  TextColumn get ownerPublicProfileId =>
      text().nullable().references(AccountPublicProfiles, #id)();

  /// The identity's claim status.
  TextColumn get claimStatus =>
      text().check(claimStatus.isIn(claimStatusValues))();

  /// The email used to verify the identity, when set.
  TextColumn get verificationEmail => text().nullable()();

  /// How visible the identity is.
  TextColumn get visibility =>
      text().check(visibility.isIn(publicationVisibilityValues))();

  /// The UTC instant the identity was published, or null.
  TextColumn get publishedAt => text().nullable()();

  /// The identity's current projection, or null.
  TextColumn get currentProjectionId => text().nullable()();

  /// The round results are hidden through, when hidden.
  IntColumn get resultsHiddenThroughRound => integer().nullable()();

  /// The UTC instant results were hidden, when hidden.
  TextColumn get resultsHiddenAt => text().nullable()();

  /// The contest's name, when set.
  TextColumn get contestName => text().nullable()();

  /// The contest's start instant, when set.
  TextColumn get contestStartsAt => text().nullable()();

  /// The contest's end instant, when set.
  TextColumn get contestEndsAt => text().nullable()();

  /// The contest's venue, when set.
  TextColumn get venue => text().nullable()();
  IntColumn get revision => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<String> get customConstraints => [
    'CHECK ((results_hidden_at IS NULL) = (results_hidden_through_round IS NULL))',
  ];
}

/// Columns of `publication_identities` that hold JSON as text.
const publicationIdentitiesJsonColumns = <String>{};
