import 'package:drift/drift.dart';

import '../enum_values.dart';
import 'accounts_table.dart';

/// `ParticipantAccountLink`: the table of participant account links, one column per model field.
@DataClassName('ParticipantAccountLinkData')
class ParticipantAccountLinks extends Table {
  TextColumn get id => text()();

  /// The participant profile the link is for.
  TextColumn get participantProfileId => text()();

  /// The account the link is for.
  TextColumn get accountId => text().references(Accounts, #id)();

  /// The link's status, for example pending or confirmed.
  TextColumn get status =>
      text().check(status.isIn(participantLinkStatusValues))();

  /// How the link was created.
  TextColumn get origin =>
      text().check(origin.isIn(participantLinkOriginValues))();

  /// The UTC instant the link was created.
  TextColumn get createdAt => text()();

  /// The UTC instant the link was confirmed, or null.
  TextColumn get confirmedAt => text().nullable()();

  /// The UTC instant the link ended, or null.
  TextColumn get endedAt => text().nullable()();
  IntColumn get revision => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<Set<Column>> get uniqueKeys => [
    {participantProfileId, accountId},
  ];
}

/// Columns of `participant_account_links` that hold JSON as text.
const participantAccountLinksJsonColumns = <String>{};
