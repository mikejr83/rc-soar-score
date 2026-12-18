import 'package:drift/drift.dart';

import '../enum_values.dart';

/// `Account`: the table of accounts, one column per model field.
@DataClassName('AccountData')
class Accounts extends Table {
  TextColumn get id => text()();

  /// The account's first name.
  TextColumn get firstName => text()();

  /// The account's last name.
  TextColumn get lastName => text()();

  /// The account's email, when set.
  TextColumn get email => text().nullable()();

  /// Whether the account's email has been verified.
  BoolColumn get emailVerified => boolean()();

  /// The account's kind, for example pilot or director.
  TextColumn get kind => text().check(kind.isIn(accountKindValues))();

  /// The account's status, for example active or suspended.
  TextColumn get status => text().check(status.isIn(accountStatusValues))();

  /// The UTC instant the account was archived, or null.
  TextColumn get archivedAt => text().nullable()();

  /// Whether the account is a system administrator.
  BoolColumn get isSystemAdmin => boolean()();

  /// The account's preferred time zone, when set.
  TextColumn get preferredTimeZone => text().nullable()();

  /// The account's preferred locale, when set.
  TextColumn get preferredLocale => text().nullable()();

  /// The UTC instant the account's profile was last refreshed, or null.
  TextColumn get profileRefreshedAt => text().nullable()();

  /// The UTC instant the account was created.
  TextColumn get createdAt => text()();

  /// The UTC instant the account was last updated.
  TextColumn get updatedAt => text()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<Set<Column>> get uniqueKeys => [
    {email},
  ];

  @override
  List<String> get customConstraints => [
    'CHECK (email IS NULL OR email = lower(email))',
  ];
}

/// Columns of `accounts` that hold JSON as text.
const accountsJsonColumns = <String>{};
