import 'package:drift/drift.dart';

/// `ModelCatalog`: the table of model catalogs, one column per model field.
@DataClassName('ModelCatalogData')
class ModelCatalogs extends Table {
  TextColumn get id => text()();

  /// The account the catalog belongs to.
  TextColumn get ownerAccountId => text()();

  /// The participant profile the catalog is for.
  TextColumn get participantProfileId => text()();

  /// The model's name.
  TextColumn get name => text()();

  /// The model's manufacturer, when set.
  TextColumn get manufacturer => text().nullable()();

  /// The model's identifying id, when set.
  TextColumn get modelId => text().nullable()();
  IntColumn get revision => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {id};
}

/// Columns of `model_catalogs` that hold JSON as text.
const modelCatalogsJsonColumns = <String>{};
