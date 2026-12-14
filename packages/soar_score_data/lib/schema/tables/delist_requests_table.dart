import 'package:drift/drift.dart';

import '../enum_values.dart';
import 'accounts_table.dart';
import 'publication_identities_table.dart';

/// `DelistRequest`: the table of delist requests, one column per model field.
@DataClassName('DelistRequestData')
class DelistRequests extends Table {
  TextColumn get id => text()();

  /// The publication the request is for.
  TextColumn get publicationId =>
      text().references(PublicationIdentities, #id)();

  /// The account that requested the delisting.
  TextColumn get requestedBy => text().references(Accounts, #id)();

  /// What triggered the delisting request.
  TextColumn get trigger => text().check(trigger.isIn(delistTriggerValues))();

  /// The reason for the delisting request, when set.
  TextColumn get reason => text().nullable()();

  /// The UTC instant the request was made.
  TextColumn get requestedAt => text()();

  /// The request's state, for example pending or decided.
  TextColumn get state => text().check(state.isIn(delistStateValues))();

  /// The account that decided the request, or null.
  TextColumn get decidedBy => text().nullable().references(Accounts, #id)();

  /// The UTC instant the decision was made, or null.
  TextColumn get decidedAt => text().nullable()();

  /// The note on the decision, when set.
  TextColumn get decisionNote => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Columns of `delist_requests` that hold JSON as text.
const delistRequestsJsonColumns = <String>{};
