import 'package:equatable/equatable.dart';

/// One attempt of a flight that holds several (ADR 0009). Not a
/// `ScoreAttempt`, which is a whole submitted score.
class FlightAttempt extends Equatable {
  const FlightAttempt({required this.enteredTime, required this.countedTime});

  factory FlightAttempt.fromJson(Map<String, Object?> json) => FlightAttempt(
    enteredTime: (json['entered_time']! as num).toDouble(),
    countedTime: (json['counted_time']! as num).toDouble(),
  );

  /// The time the scorer entered, in seconds.
  final double enteredTime;

  /// The time that counts after the task's limits, in seconds.
  final double countedTime;

  /// An entered 0 is an attempt that was flown and scored zero.
  bool get isZero => enteredTime == 0;

  Map<String, Object?> toJson() => {
    'entered_time': enteredTime,
    'counted_time': countedTime,
  };

  @override
  List<Object?> get props => [enteredTime, countedTime];
}
