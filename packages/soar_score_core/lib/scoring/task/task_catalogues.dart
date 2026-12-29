import '../../enums/discipline_type.dart';
import '../f3k/f3k_task_catalogue.dart';
import 'task_definition.dart';

/// The tasks a round of a [type] contest can be flown for; empty for a
/// discipline without tasks.
List<TaskDefinition> taskDefinitionsFor(DisciplineType type) => switch (type) {
  DisciplineType.f3k => [for (final task in f3kTaskCatalogue) task.definition],
  _ => const [],
};
