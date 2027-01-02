import 'package:material_ui/material_ui.dart';
import 'package:soar_score_core/soar_score_core.dart';

import '../../l10n/app_localizations.dart';
import '../../services/attempt_changes.dart';
import '../../services/flight_time_input.dart';
import '../entry/attempt_fields.dart';
import '../entry/score_lines.dart';
import '../form_host.dart';
import 'review_area.dart';

/// The review of a round's attempts: the fields of score entry, prefilled, with
/// what was submitted beside each change and the raw score before and after.
class AttemptsReviewArea extends ReviewArea
    with F3kAttemptRules, AttemptFields {
  /// For a flight whose task this build knows (`EntryContext.formSupported`).
  AttemptsReviewArea(super.data, super.host, {required super.entered})
    : task = data.task!.rules!,
      options = {'fractional_seconds': data.timeDecimalPlaces};

  @override
  FormHost get form => host;

  @override
  final F3kTask task;

  @override
  final Map<String, Object?> options;

  bool _showMarkers = false;

  /// As many places as a stored time can have, so none is rounded unseen.
  static const _storedDecimals = 3;

  @override
  void load(Map<String, Object?> components) => fill([
    for (final time in timesOf(components))
      time == null
          ? ''
          : FlightTimeInput.typed(time, decimals: _storedDecimals),
  ]);

  List<AttemptChange> get _changes => attemptChanges(
    entered: timesOf(entered),
    now: [for (final attempt in typed) attempt.unread ?? attempt.time],
    anyOrder: anyOrder,
  );

  @override
  AttemptChange? changeOf(AttemptEntry row) =>
      _showMarkers ? _changes[row.index] : null;

  /// The form starts filled, so an empty attempt was emptied on purpose, and
  /// Send stays off until the gap is closed.
  @override
  bool showsGap(AttemptEntry row) => !isActive(row);

  @override
  String checkSays(AppLocalizations l10n) => l10n.reviewCheckSays;

  @override
  Map<String, Object?> get components => componentsOf(times);

  @override
  bool get isComplete => problemsOf(typed).isEmpty;

  @override
  bool get hasChange =>
      _changes.any((change) => change.kind == AttemptChangeKind.changed);

  @override
  String noChangeHint(AppLocalizations l10n) =>
      _changes.any((change) => change.kind == AttemptChangeKind.moved)
      ? l10n.reviewReorderedHint
      : super.noChangeHint(l10n);

  @override
  List<Widget> buildFields(
    BuildContext context, {
    required Map<String, Object?>? shown,
    required bool showMarkers,
  }) {
    _showMarkers = showMarkers;
    return [
      ...buildAttempts(context, isReadOnly: shown != null),
      const SizedBox(height: 16),
      _buildRaw(context, isReadOnly: shown != null),
    ];
  }

  /// The raw score of the score as entered and of what is asked for.
  Widget _buildRaw(BuildContext context, {required bool isReadOnly}) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    // All attempts empty is a request for a zero.
    final requested = problemsOf(closedUp).isEmpty
        ? rawScoreOf(componentsOf([for (final a in closedUp) a.time]))
        : null;
    final over = overTotal;
    final error = isReadOnly
        ? null
        : over != null
        ? overText(l10n, over)
        : hasBadAttempt && rows.any((row) => problemShown(row) != null)
        ? (isCredited ? l10n.creditedFix : l10n.attemptsFix)
        : null;
    Widget line(String label, double? raw, {FontWeight? weight}) {
      final style = theme.textTheme.bodyLarge?.copyWith(
        fontWeight: weight,
        fontFeatures: const [FontFeature.tabularFigures()],
      );
      return Wrap(
        alignment: WrapAlignment.spaceBetween,
        spacing: 12,
        children: [
          Text(label, style: style),
          Text(raw == null ? '–' : l10n.scorePoints(points(raw)), style: style),
        ],
      );
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.scoreRawLabel,
              style: theme.textTheme.titleMedium?.copyWith(
                fontSize: 17,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            line(
              l10n.reviewAsSubmitted,
              rawScoreOf(componentsOf(timesOf(entered))),
            ),
            const SizedBox(height: 8),
            line(l10n.reviewAsRequested, requested, weight: FontWeight.w700),
            if (error != null) ...[
              const SizedBox(height: 8),
              ScoreNote(icon: Icons.error_outline, text: error, isError: true),
            ],
          ],
        ),
      ),
    );
  }

  @override
  void dispose() => disposeRows();
}
