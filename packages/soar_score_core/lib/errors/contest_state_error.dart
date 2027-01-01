/// A change was refused because of the contest's current state, not because
/// the request was malformed.
///
/// [code] is a short stable name callers can switch on.
class ContestStateError extends Error {
  ContestStateError(this.code, this.message);

  /// The action is not allowed from the contest's lifecycle state or control
  /// value.
  ContestStateError.invalidTransition(String message)
    : this('invalid_transition', message);

  final String code;
  final String message;

  @override
  String toString() => 'ContestStateError($code): $message';
}

/// A score was entered for another task than its round has now
/// (`task_changed`). Nothing of it is stored.
class TaskChangedError extends ContestStateError {
  TaskChangedError({required this.currentTaskCode})
    : super(errorCode, 'The task of this round changed.');

  static const String errorCode = 'task_changed';

  /// The code of the task the round has now.
  final String currentTaskCode;
}
