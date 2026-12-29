import 'package:equatable/equatable.dart';

/// The task a round is flown for, one entry of the `round_tasks` option.
class RoundTask extends Equatable {
  const RoundTask({required this.round, required this.task});

  /// The round number, 1 or more.
  final int round;

  /// A task code from the discipline's catalogue.
  final String task;

  Map<String, Object?> toJson() => {'round': round, 'task': task};

  @override
  List<Object?> get props => [round, task];
}
