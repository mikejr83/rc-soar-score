import 'package:equatable/equatable.dart';
import 'package:soar_score_core/soar_score_core.dart';

import 'score_check.dart';
import 'score_entry_draft.dart';
import 'score_entry_settings.dart';
import 'score_preview.dart';
import 'score_row_draft.dart';

/// The fields a round's flights are scored with, and the rules that follow
/// from them.
///
/// The scoring page is a frame (the table, the results, the status, saving,
/// locking, the penalties) around an entry area. The area is chosen for each
/// round ([ScoringPageData.entryOf]), so the frame asks it which fields there
/// are and never asks which discipline the contest flies. Its widgets are made
/// by `ScoreEntryFields.of`.
sealed class ScoreEntryArea extends Equatable {
  const ScoreEntryArea();

  /// A form for one flight. See [ScoreEntryDraft] for [saved] and [shown].
  ScoreEntryDraft newDraft({
    required Map<String, Object?> saved,
    Map<String, Object?>? shown,
  });

  /// The raw score of typed [components], or null while they do not make a
  /// valid flight. The service is the authority: a saved score replaces it.
  double? preview(Map<String, Object?> components);

  /// Looks over the rows of a group for missing and unlikely values.
  ScoreCheckResult check(Iterable<CheckInput> inputs);
}

/// One time, a landing and, in F5J, a launch height: the duration disciplines.
final class DurationEntryArea extends ScoreEntryArea {
  const DurationEntryArea({
    required this.settings,
    this.options = const {},
    this.landings = const [],
    this.landingTableName,
  });

  final ScoreEntrySettings settings;

  /// The contest's `discipline` options, as the profile reads them.
  final Map<String, Object?> options;

  /// The choices of the contest's landing table, in table order.
  final List<LandingResult> landings;
  final String? landingTableName;

  @override
  ScoreRowDraft newDraft({
    required Map<String, Object?> saved,
    Map<String, Object?>? shown,
  }) => ScoreRowDraft(settings: settings, saved: saved, shown: shown);

  @override
  double? preview(Map<String, Object?> components) => previewRawScore(
    components,
    discipline: options,
    landings: landings,
    disciplineType: settings.disciplineType,
  );

  /// The height penalty of a launch of [height] metres, or null when there is
  /// none to show.
  double? heightPenalty(int? height) => height == null || height <= 0
      ? null
      : previewHeightPenalty(
          height,
          discipline: options,
          disciplineType: settings.disciplineType,
        );

  @override
  ScoreCheckResult check(Iterable<CheckInput> inputs) => runScoreCheck(inputs);

  @override
  List<Object?> get props => [settings, options, landings, landingTableName];
}
