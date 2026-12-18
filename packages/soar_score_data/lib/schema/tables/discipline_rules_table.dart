import 'package:drift/drift.dart';

import '../enum_values.dart';
import 'discipline_profiles_table.dart';

/// `DisciplineRule`: the table of discipline rules, one column per model field.
@DataClassName('DisciplineRuleData')
class DisciplineRules extends Table {
  TextColumn get id => text()();
  TextColumn get disciplineProfileId =>
      text().references(DisciplineProfiles, #id)();

  /// The rule's stable key within the profile.
  TextColumn get ruleKey => text()();

  /// The kind of rule.
  TextColumn get ruleType => text().check(ruleType.isIn(ruleTypeValues))();

  /// When the rule applies, as JSON.
  TextColumn get condition => text().nullable()();

  /// What the rule does, as JSON.
  TextColumn get effect => text().nullable()();

  /// The fields the rule applies to, as JSON.
  TextColumn get appliesTo => text().nullable()();

  /// The rules this one depends on, as JSON.
  TextColumn get dependsOn => text()();

  /// The rule's display name, when set.
  TextColumn get displayName => text().nullable()();

  /// The rule's description, when set.
  TextColumn get description => text().nullable()();

  /// Whether the rule automatically zeroes the score.
  BoolColumn get autoScoreZero => boolean()();

  /// The fields the rule affects, as JSON.
  TextColumn get affectsOtherFields => text()();

  /// The rule's order in the list.
  IntColumn get displayOrder => integer()();

  /// The UTC instant the rule was created.
  TextColumn get createdAt => text()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<Set<Column>> get uniqueKeys => [
    {disciplineProfileId, ruleKey},
  ];
}

/// Columns of `discipline_rules` that hold JSON as text.
const disciplineRulesJsonColumns = <String>{
  'applies_to',
  'depends_on',
  'affects_other_fields',
};
