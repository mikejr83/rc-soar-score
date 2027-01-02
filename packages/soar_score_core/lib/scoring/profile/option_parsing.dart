import '../../errors/scoring_validation_error.dart';
import 'scoring_issue.dart';

/// Collects option-parsing issues and reads values out of a raw options map.
///
/// Issues accumulate in call order, each with the `invalid_option` code and
/// the option key as its field id.
class OptionParsing {
  /// Reads and checks values out of [options].
  OptionParsing(this.options);

  /// The raw, unparsed contest options.
  final Map<String, Object?> options;

  final _issues = <ScoringIssue>[];

  /// Reads [key] as a finite number accepted by [ok], or records a
  /// violation of [rule] and returns null.
  num? number(String key, bool Function(num) ok, String rule) {
    final value = options[key];
    if (value is num && value.isFinite && ok(value)) return value;
    _bad(key, '"$key" must be $rule.');
    return null;
  }

  /// Reads [key] as an integer accepted by [ok], or records a violation of
  /// [rule] and returns null.
  int? whole(String key, bool Function(int) ok, String rule) {
    final value = options[key];
    if (value is int && ok(value)) return value;
    _bad(key, '"$key" must be $rule.');
    return null;
  }

  /// Reads [key] as the `json` text of one of [values], or records a
  /// disallowed-value issue and returns null.
  T? choice<T>(String key, List<T> values, String Function(T) text) {
    for (final value in values) {
      if (text(value) == options[key]) return value;
    }
    _bad(key, '"$key" has a value that is not allowed.');
    return null;
  }

  /// The issues collected so far, in call order.
  List<ScoringIssue> get issues => List.unmodifiable(_issues);

  /// Appends issues found by a rule spanning several options, keeping the
  /// call order.
  void addIssues(Iterable<ScoringIssue> found) => _issues.addAll(found);

  /// Throws [ScoringValidationError] carrying every recorded issue.
  void throwIfInvalid() {
    if (_issues.isNotEmpty) throw ScoringValidationError(_issues);
  }

  void _bad(String key, String message) => _issues.add(
    ScoringIssue(code: 'invalid_option', fieldId: key, message: message),
  );
}
