import 'contest_state_error.dart';

/// The most pilots (participant profiles) one director's list can hold (#1073).
const maxPilotsPerDirector = 300;

/// The sentence a director reads when the list is full. One text for every
/// path (single add, directory copy, imports, sync).
const pilotLimitMessage =
    'Your pilot list is full: a director can hold at most '
    '$maxPilotsPerDirector pilots. Remove pilots you no longer need to add '
    'more.';

/// A new pilot was refused because the director's list already holds
/// [maxPilotsPerDirector] pilots. Updates and deletes never count against it.
///
/// A [ContestStateError] with the code `pilot_limit_reached`, so the API
/// answers 409 with that code.
class PilotLimitError extends ContestStateError {
  PilotLimitError({this.count = maxPilotsPerDirector})
    : super('pilot_limit_reached', pilotLimitMessage);

  /// How many pilots the list held when the add was refused.
  final int count;
}
