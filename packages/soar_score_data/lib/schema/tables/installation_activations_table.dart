import 'package:drift/drift.dart';

import '../enum_values.dart';
import 'accounts_table.dart';
import 'installations_table.dart';

/// `InstallationActivation`: the table of installation activations, one column per model field.
@DataClassName('InstallationActivationData')
class InstallationActivations extends Table {
  TextColumn get id => text()();

  /// The contest the activation is for.
  TextColumn get contestId => text()();

  /// The installation the activation is for.
  TextColumn get installationId => text().references(Installations, #id)();

  /// The account that activated the installation.
  TextColumn get activatedBy => text().references(Accounts, #id)();

  /// The kind of activation.
  TextColumn get kind => text().check(kind.isIn(activationKindValues))();

  /// The UTC instant the installation was activated.
  TextColumn get activatedAt => text()();

  /// The UTC instant the activation ended, or null.
  TextColumn get endedAt => text().nullable()();

  /// Whether score uploads are open for the activation.
  BoolColumn get uploadOpen => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}

/// Columns of `installation_activations` that hold JSON as text.
const installationActivationsJsonColumns = <String>{};
