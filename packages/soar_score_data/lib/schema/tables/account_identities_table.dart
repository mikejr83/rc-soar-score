import 'package:drift/drift.dart';

import 'accounts_table.dart';

/// `AccountIdentity`: the table of account identities, one column per model field.
@DataClassName('AccountIdentityData')
class AccountIdentities extends Table {
  TextColumn get id => text()();

  /// The account the identity belongs to.
  TextColumn get accountId => text().references(Accounts, #id)();

  /// The identity provider the identity comes from.
  TextColumn get issuer => text()();

  /// The provider's stable id for the account.
  TextColumn get subject => text()();

  /// The UTC instant the identity was created.
  TextColumn get createdAt => text()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<Set<Column>> get uniqueKeys => [
    {issuer, subject},
  ];
}

/// Columns of `account_identities` that hold JSON as text.
const accountIdentitiesJsonColumns = <String>{};
