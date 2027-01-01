import 'package:material_ui/material_ui.dart';
import 'package:soar_score_core/soar_score_core.dart';

import '../../l10n/app_localizations.dart';
import '../../services/scoring/row_save.dart';
import '../../services/scoring/score_check.dart';
import '../../services/scoring/score_entry_area.dart';
import '../../services/scoring/score_entry_draft.dart';
import '../../services/scoring/scoring_controller.dart' show MarkOfficialSkip;
import '../../services/scoring/scoring_page_data.dart';
import '../../services/scoring/scoring_row.dart';
import '../matrix/matrix_colors.dart';
import '../matrix/team_badge.dart';
import 'menu_label.dart';
import 'entry/score_entry_fields.dart';
import 'score_entry_panel.dart';
import 'focus_step.dart';
import '../../services/scoring/score_grid_options.dart';
import 'score_grid_columns.dart';
import 're_flight_row_view.dart';
import 'status_chips.dart';

/// What a row's buttons do; the page owns the controller, the row only asks.
class ScoreRowActions {
  const ScoreRowActions({
    required this.onActivate,
    required this.onSave,
    required this.onMarkOfficial,
    required this.onRetryPromotion,
    required this.onRevert,
    required this.onKeepMine,
    required this.onTakeTheirs,
    required this.onRefresh,
    required this.onHistory,
    required this.onDiscard,
    required this.onRetire,
    required this.onReinstate,
    required this.onSelectReFlight,
    this.onReFlightDetails,
    this.onLock,
    this.onOpenReview,
    this.onNext,
  });

  /// Moves on from a row with nothing to save, or null to stay.
  final VoidCallback? onNext;

  final VoidCallback onActivate;
  final VoidCallback onSave;

  /// Accepts the pilot's waiting entry as the official score.
  final VoidCallback onMarkOfficial;

  /// Asks again for the Mark official or Confirm that failed.
  final VoidCallback onRetryPromotion;
  final VoidCallback onRevert;
  final VoidCallback onKeepMine;
  final VoidCallback onTakeTheirs;
  final VoidCallback onRefresh;

  /// Opens the score history of the row.
  final VoidCallback onHistory;
  final VoidCallback onDiscard;

  /// Retires the pilot from this round on, after asking.
  final VoidCallback onRetire;

  /// Takes a retirement back, after asking.
  final VoidCallback onReinstate;

  /// Starts awarding the pilot a re-flight.
  final VoidCallback onSelectReFlight;

  /// Opens the pilot's round with its re-flights; `null` when the pilot has
  /// no re-flight in this round.
  final VoidCallback? onReFlightDetails;

  /// Locks or unlocks this score, after asking; `null` for a flight with no
  /// score slot.
  final VoidCallback? onLock;

  /// Opens the review request of the row for the director to decide;
  /// `null` when the row has none.
  final VoidCallback? onOpenReview;
}

/// One pilot of the group: a grid row under the table heading. What is typed
/// stays in the row so the quick path never leaves the line; the active row
/// opens a band below with the rest of the entry area and the penalties.
///
/// The row is a frame around the fields of [entry]: it draws the pilot, the
/// results, the penalties and the status, and asks [ScoreEntryFields] for the
/// rest.
class ScoreRowTile extends StatefulWidget {
  const ScoreRowTile({
    super.key,
    required this.row,
    required this.entry,
    required this.draft,
    required this.save,
    required this.active,
    required this.block,
    required this.preview,
    required this.findings,
    required this.actions,
    required this.mode,
    this.medium = MediumColumns.design,
    required this.grid,
    this.focusOrder = false,
    this.theirs,
    this.focusField,
    this.retireBlocked,
    this.lockBlocked,
    this.reFlyBlocked,
    this.movedFrom,
    this.reFlight,
    this.markSkip,
    this.enteredBy,
    this.hasConflict = false,
    this.taskRound = 0,
    this.labelEntry = false,
    this.reenterFor,
  });

  /// The number of the round the score counts for.
  final int taskRound;

  /// Names each field of the entry area in the row, because the table's
  /// heading is for other fields.
  final bool labelEntry;

  /// The task the pilot's times have to be entered again for, after the
  /// round's task changed, or null.
  final String? reenterFor;

  final ScoringRow row;

  /// The fields of the round in view.
  final ScoreEntryArea entry;
  final ScoreEntryDraft draft;
  final RowSave save;
  final bool active;
  final EntryBlock? block;

  /// The raw score of the typed values, or null.
  final double? preview;

  final List<ScoreFinding> findings;
  final ScoreRowActions actions;
  final ScoreGridMode mode;

  /// The medium table's right block for the width the page has.
  final MediumColumns medium;

  /// Whether the grid shows a lane or number column and teams.
  final ScoreGridOptions grid;

  /// Draws the keyboard path numbers over the controls.
  final bool focusOrder;

  /// What another revision saved, for a stale row.
  final Map<String, Object?>? theirs;

  /// A field to put the cursor in, set by a Score check finding.
  final String? focusField;

  /// Why the pilot cannot be retired or reinstated now, or null.
  final String? retireBlocked;

  /// Why this score's own lock cannot be changed now (the words the menu
  /// shows), or null.
  final String? lockBlocked;

  /// Why the pilot cannot be selected for a re-flight now, or null.
  final ReFlyRowBlock? reFlyBlocked;

  /// The name of the group the pilot was moved from for this re-flight, or
  /// null for any other flight.
  final String? movedFrom;

  /// What the row shows about the re-flight its flight takes part in, or
  /// null.
  final ReFlightRowView? reFlight;

  /// Why Mark official cannot be used on this row now, or null when it can
  /// (see `ScoringController.markOfficialSkip`).
  final MarkOfficialSkip? markSkip;

  /// Who entered the waiting submission and when ("Entered by Sam · 10:42"),
  /// or null when the row has none or the service did not say (#1129).
  final String? enteredBy;

  /// Whether a participant entry the director's score won over waits to be
  /// acknowledged for this flight (#1129).
  final bool hasConflict;

  @override
  State<ScoreRowTile> createState() => _ScoreRowTileState();
}

class _ScoreRowTileState extends State<ScoreRowTile> implements ScoreEntryHost {
  late ScoreEntryFields _fields;
  late final TextEditingController _penalty;
  late final TextEditingController _cumulative;
  @override
  final FocusNode penaltyNode = FocusNode();
  final _cumulativeNode = FocusNode();

  @override
  ScoreGridMode get mode => widget.mode;
  @override
  bool get focusOrder => widget.focusOrder;
  @override
  bool get isEntered => widget.row.isEntered;
  @override
  bool get isSavedAsTyped => widget.row.isOfficial && !widget.draft.isDirty;
  @override
  String get pilotName => widget.row.pilot.name;
  @override
  int get taskRound => widget.taskRound;
  @override
  void activateRow() => widget.actions.onActivate();
  @override
  void submit() {
    if (_readOnly || widget.save.isBusy) return;
    if (isSavedAsTyped) return widget.actions.onNext?.call();
    final problem = widget.draft.problems.firstOrNull;
    if (problem != null) return _focusField(problem.field);
    widget.actions.onSave();
  }

  @override
  void rebuild() {
    if (mounted) setState(() {});
  }

  @override
  void initState() {
    super.initState();
    final draft = widget.draft;
    _fields = ScoreEntryFields.of(widget.entry, draft, this);
    _penalty = TextEditingController(text: draft.penaltyText);
    _cumulative = TextEditingController(text: draft.cumulativePenaltyText);
    draft.addListener(_onDraft);
    if (widget.active) _focusFirst();
  }

  @override
  void didUpdateWidget(ScoreRowTile old) {
    super.didUpdateWidget(old);
    if (old.draft != widget.draft) {
      old.draft.removeListener(_onDraft);
      widget.draft.addListener(_onDraft);
    }
    if (!_fields.update(widget.entry, widget.draft)) {
      _fields.dispose();
      _fields = ScoreEntryFields.of(widget.entry, widget.draft, this);
    }
    if (old.draft != widget.draft) _sync();
    if (!old.active && widget.active) _focusFirst();
    if (widget.focusField != null && widget.focusField != old.focusField) {
      _focusField(widget.focusField!);
    }
  }

  @override
  void dispose() {
    widget.draft.removeListener(_onDraft);
    _fields.dispose();
    _penalty.dispose();
    _cumulative.dispose();
    penaltyNode.dispose();
    _cumulativeNode.dispose();
    super.dispose();
  }

  void _onDraft() {
    _sync();
    if (mounted) setState(() {});
  }

  void _sync() {
    final d = widget.draft;
    _fields.sync();
    if (_penalty.text != d.penaltyText) _penalty.text = d.penaltyText;
    if (_cumulative.text != d.cumulativePenaltyText) {
      _cumulative.text = d.cumulativePenaltyText;
    }
  }

  void _focusFirst() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || widget.block != null) return;
      _fields.focusFirst();
    });
  }

  void _focusField(String field) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      switch (field) {
        case 'flight_penalty':
          penaltyNode.requestFocus();
        case 'cumulative_penalty':
          _cumulativeNode.requestFocus();
        default:
          _fields.focusField(field);
      }
    });
  }

  @override
  String keyOf(String name) => 'score-$name-${widget.row.id.value}';

  bool get _readOnly =>
      widget.block != null ||
      !widget.entry.takesScores ||
      widget.row.isLocked ||
      widget.row.retired ||
      widget.row.isClaimedOriginal ||
      widget.row.isAdoptionPending;

  // Cells.

  /// Space above a cell's content. The wide table sets its cells 12 px down
  /// so they sit level with the fields; the medium and compact tables start
  /// every cell at the top of its line (`cellTop` and `menuTop` in the design).
  double get _cellTop => widget.mode == ScoreGridMode.wide ? 12 : 0;
  double get _menuTop => widget.mode == ScoreGridMode.wide ? 6 : 0;

  /// A score column. While the row's values are not saved the number is a
  /// preview: muted and italic, so it does not rest on colour alone, with a
  /// tooltip that says so. [caption] is a short note under it.
  Widget _numberCell(
    BuildContext context,
    String label,
    bool labels,
    String value,
    bool dirty, {
    String? caption,
    bool struckThrough = false,
    bool counted = false,
  }) {
    final theme = Theme.of(context);
    // A value is right aligned; "–" is centered.
    final hasValue = value != '–';
    final preview = dirty && hasValue;
    Widget number = Text(
      value,
      style: theme.textTheme.titleMedium?.copyWith(
        fontWeight: FontWeight.w500,
        fontFeatures: const [FontFeature.tabularFigures()],
        // A flight that is not the pilot's round score is greyed and struck
        // through, so the state never rests on colour alone.
        color: dirty || struckThrough
            ? theme.colorScheme.onSurfaceVariant
            : null,
        fontStyle: preview ? FontStyle.italic : null,
        decoration: struckThrough ? TextDecoration.lineThrough : null,
      ),
    );
    if (struckThrough && hasValue) {
      number = Semantics(
        label: AppLocalizations.of(context).scoreNotCountedSemantic(value),
        excludeSemantics: true,
        child: number,
      );
    }
    if (preview) {
      number = Tooltip(
        message: AppLocalizations.of(context).scorePreviewTooltip,
        child: number,
      );
    }
    if (counted && hasValue) {
      // The one of two flights that counts: a check as well as the number.
      final meaning = AppLocalizations.of(context).reFlyCountsSemantic;
      number = Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Tooltip(
            message: meaning,
            child: Icon(
              Icons.check_circle,
              key: ValueKey(keyOf('counts')),
              size: 16,
              color: theme.colorScheme.primary,
              semanticLabel: meaning,
            ),
          ),
          const SizedBox(width: 4),
          Flexible(child: number),
        ],
      );
    }
    return Padding(
      padding: EdgeInsets.only(top: _cellTop),
      child: Column(
        // Under a heading the number is right aligned; with its own label
        // (medium, compact) everything starts at the left.
        crossAxisAlignment: labels
            ? CrossAxisAlignment.start
            : hasValue
            ? CrossAxisAlignment.end
            : CrossAxisAlignment.center,
        children: [
          scoreCellLabel(
            context,
            label,
            labels,
            labels
                ? TextAlign.start
                : hasValue
                ? TextAlign.end
                : TextAlign.center,
          ),
          number,
          if (caption != null)
            Text(
              caption,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                fontStyle: FontStyle.italic,
              ),
            ),
        ],
      ),
    );
  }

  Widget _penaltyCell(BuildContext context, bool labels) {
    final theme = Theme.of(context);
    final words = AppLocalizations.of(context);
    final muted = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final d = widget.draft;
    final flight = d.penalty ?? 0;
    final cumulative = d.cumulativePenalty;
    return Padding(
      padding: EdgeInsets.only(top: _cellTop),
      child: Column(
        crossAxisAlignment: labels
            ? CrossAxisAlignment.start
            : CrossAxisAlignment.center,
        children: [
          scoreCellLabel(
            context,
            words.scorePenaltiesLabel,
            labels,
            labels ? TextAlign.start : TextAlign.center,
          ),
          if (flight > 0)
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: labels ? Alignment.centerLeft : Alignment.center,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: labels
                    ? MainAxisAlignment.start
                    : MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.remove,
                    size: 15,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    words.scoreFlightPenalty(flight),
                    style: theme.textTheme.bodyMedium,
                  ),
                ],
              ),
            )
          else if (cumulative == null)
            Text(
              words.scorePenaltyNone,
              textAlign: labels ? TextAlign.start : TextAlign.center,
              style: muted,
            ),
          // A removal keeps its row: the value was applied earlier.
          if (cumulative == 0)
            Text(
              words.scorePenaltyRemoved,
              textAlign: labels ? TextAlign.start : TextAlign.center,
              style: muted,
            ),
          if (cumulative != null && cumulative > 0)
            Padding(
              padding: EdgeInsets.only(top: flight > 0 ? 4 : 0),
              // The cell is 108 px; scale the line down in the roomiest
              // test font instead of overflowing.
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: labels ? Alignment.centerLeft : Alignment.center,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: labels
                      ? MainAxisAlignment.start
                      : MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.push_pin_outlined,
                      size: 15,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      words.scoreCumulativePenalty(cumulative),
                      style: theme.textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  /// Where the score came from and whether a review waits. They describe the
  /// values, not their state, so they stay on an official row.
  Widget _indicatorCell(BuildContext context, bool labels) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final words = AppLocalizations.of(context);
    final row = widget.row;
    final chips = <Widget>[
      if (row.isPilotEntry)
        Tooltip(
          message: words.scorePilotEntryTooltip,
          child: StatusChip(
            key: ValueKey(keyOf('indicator-pilot-entry')),
            icon: Icons.smartphone,
            label: words.scorePilotEntryChip,
            background: scheme.surfaceContainerHigh,
            foreground: scheme.onSurface,
            dense: true,
          ),
        ),
      if (widget.hasConflict)
        Tooltip(
          message: words.scoreConflictTooltip,
          child: StatusChip(
            key: ValueKey(keyOf('indicator-conflict')),
            icon: Icons.compare_arrows,
            label: words.scoreConflictChip,
            background: scheme.errorContainer,
            foreground: scheme.onErrorContainer,
            dense: true,
          ),
        ),
      if (row.hasOpenReview)
        Tooltip(
          message: row.isLocked
              ? words.reviewChipTooltipLocked
              : words.reviewChipTooltip,
          child: InkWell(
            key: ValueKey(keyOf('indicator-review-open')),
            borderRadius: BorderRadius.circular(11),
            onTap: widget.actions.onOpenReview,
            child: StatusChip(
              key: ValueKey(keyOf('indicator-review')),
              icon: Icons.rate_review,
              label: row.isLocked
                  ? words.scoreReviewChipLocked
                  : words.scoreReviewChip,
              background: scheme.tertiaryContainer,
              foreground: scheme.onTertiaryContainer,
              dense: true,
            ),
          ),
        ),
    ];
    return Padding(
      padding: EdgeInsets.only(top: _cellTop),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          scoreCellLabel(context, words.scoreIndicatorsLabel, labels),
          if (chips.isEmpty)
            Text(
              '–',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            )
          else
            for (final (i, chip) in chips.indexed)
              Padding(
                padding: EdgeInsets.only(top: i == 0 ? 0 : 4),
                child: chip,
              ),
          if (widget.enteredBy case final enteredBy?)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                enteredBy,
                key: ValueKey(keyOf('entered-by')),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _statusCell(BuildContext context, bool labels, bool dirty) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final colors = MatrixColors.of(context);
    final words = AppLocalizations.of(context);
    final subs = <(IconData, String, Color?)>[
      // The Unsaved chip already says the values are not saved. Only a
      // mistake that blocks the save is added, and only on a row the director
      // has left: the open row lists its problems in the entry band.
      if (dirty && !widget.active && widget.draft.problems.isNotEmpty)
        (Icons.error, words.scoreFixToSave, scheme.error),
      if (widget.findings.where((f) => !f.isInformation).length case final n
          when n > 0)
        (Icons.help_outline, words.scoreCheckCount(n), colors.warn)
      else if (widget.findings.isNotEmpty)
        (Icons.info_outline, words.scoreCheckInformation, null),
      if (widget.reenterFor case final task? when widget.draft.fieldsAreBlank)
        (Icons.sync_problem, words.scoreReenterForTask(task), colors.warn),
      for (final (icon, text) in _fields.statusNotes(
        words,
        saved: isSavedAsTyped,
      ))
        (icon, text, null),
      if (widget.row.isAdoptionPending)
        (
          Icons.cloud_upload_outlined,
          widget.row.isAutomaticUnconfirmed
              ? words.scoreConfirmWaiting
              : words.scoreAdoptionWaiting,
          null,
        ),
      if (widget.row.retired)
        (
          Icons.person_off_outlined,
          words.scoreRetiredNote(widget.row.pilot.retiredAtRound!),
          null,
        ),
    ];
    final status = widget.row.status;
    final chip = RowStatusChip(
      status: status,
      unsaved: dirty,
      automatic: widget.row.isAutomaticUnconfirmed,
    );
    final lockReason = widget.block?.message;
    return Padding(
      padding: EdgeInsets.only(top: _cellTop),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (widget.row.isLocked && !dirty && lockReason != null)
            Tooltip(message: lockReason, child: chip)
          else
            chip,
          _markOfficial(context),
          for (final (icon, text, color) in subs)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(icon, size: 14, color: color ?? scheme.onSurfaceVariant),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      text,
                      style: theme.textTheme.bodySmall?.copyWith(color: color),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  /// The Mark official button under the status chip of a row whose pilot
  /// entry waits, with the reason it is off when it is.
  Widget _markOfficial(BuildContext context) {
    final skip = widget.markSkip;
    final row = widget.row;
    final words = AppLocalizations.of(context);
    if (row.isAutomaticUnconfirmed) return _confirmAutomatic(context, skip);
    if (!row.hasPendingSubmission ||
        skip == MarkOfficialSkip.noSubmission ||
        skip == MarkOfficialSkip.retired) {
      return const SizedBox.shrink();
    }
    final busy = widget.save.isBusy && widget.save.promotion;
    final why = switch (skip) {
      MarkOfficialSkip.edited => words.scoreMarkOfficialEdited,
      MarkOfficialSkip.closed => words.scoreMarkOfficialClosed,
      MarkOfficialSkip.waitingToSync => words.scoreMarkOfficialWaiting,
      _ => null,
    };
    // The reason it is off is the tooltip; no line is drawn under the button.
    return Padding(
      padding: const EdgeInsets.only(top: 2),
      child: Tooltip(
        message: why ?? words.scoreMarkOfficialTooltip(row.pilot.name),
        child: TextButton.icon(
          key: ValueKey(keyOf('mark-official')),
          onPressed: skip == null ? widget.actions.onMarkOfficial : null,
          icon: _quickIcon(busy),
          label: Text(
            busy ? words.scoreMarkOfficialMarking : words.scoreMarkOfficial,
          ),
          style: _quickStyle,
        ),
      ),
    );
  }

  /// The icon of a row's quick action: a spinner while its request is out.
  Widget _quickIcon(bool busy) => busy
      ? const SizedBox.square(
          dimension: 16,
          child: CircularProgressIndicator(strokeWidth: 2),
        )
      : const Icon(Icons.verified_outlined, size: 16);

  /// A quiet text button for the row's quick action, as in the design.
  static final ButtonStyle _quickStyle = TextButton.styleFrom(
    // 32 px at least; a label that wraps (Extra large text) makes the button
    // taller. Compact density would take 8 px off the minimum, so the density
    // stays standard.
    minimumSize: const Size(0, 32),
    padding: const EdgeInsets.symmetric(horizontal: 8),
    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
    visualDensity: VisualDensity.standard,
    textStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
    shape: const StadiumBorder(),
  );

  /// The Confirm button and its explanation under the "Official ·
  /// automatic" chip: the contest made this score when its round or
  /// group was fully scored, and confirming it records the director's
  /// decision and closes review without a second official version.
  Widget _confirmAutomatic(BuildContext context, MarkOfficialSkip? skip) {
    final words = AppLocalizations.of(context);
    final row = widget.row;
    // A retired pilot's score stays as it is: the service refuses a decision.
    if (skip == MarkOfficialSkip.retired) return const SizedBox.shrink();
    // A locked or queued row has nothing to confirm from here.
    if (skip == MarkOfficialSkip.closed ||
        skip == MarkOfficialSkip.waitingToSync) {
      return Padding(
        padding: const EdgeInsets.only(top: 4),
        child: Text(
          skip == MarkOfficialSkip.closed
              ? words.scoreAutomaticLocked
              : words.scoreConfirmQueuedNote,
          style: Theme.of(context).textTheme.bodySmall,
        ),
      );
    }
    final busy = widget.save.isBusy && widget.save.promotion;
    final why = skip == MarkOfficialSkip.edited
        ? words.scoreMarkOfficialEdited
        : null;
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            words.scoreAutomaticNote,
            key: ValueKey(keyOf('automatic-note')),
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 2),
          Tooltip(
            message: why ?? words.scoreConfirmTooltip(row.pilot.name),
            child: TextButton.icon(
              key: ValueKey(keyOf('confirm-automatic')),
              onPressed: skip == null ? widget.actions.onMarkOfficial : null,
              icon: _quickIcon(busy),
              label: Text(busy ? words.scoreConfirming : words.scoreConfirm),
              style: _quickStyle,
            ),
          ),
        ],
      ),
    );
  }

  String? _reFlyNote(AppLocalizations words) => switch (widget.reFlyBlocked) {
    ReFlyRowBlock.contestCompleted => words.reFlyNoteCompleted,
    ReFlyRowBlock.administrationLocked => words.reFlyNoteAdminLocked,
    ReFlyRowBlock.locked => words.reFlyNoteLocked,
    ReFlyRowBlock.retired => words.reFlyRetiredNote,
    ReFlyRowBlock.alreadyGranted => words.reFlyRowNoteGranted,
    ReFlyRowBlock.notFlown => words.reFlyNoteNotFlown,
    ReFlyRowBlock.scoreLocked => words.reFlyRowNoteScoreLocked,
    null => null,
  };

  /// Whether [row] is a flight of a finalized re-flight, which can no longer
  /// change, so its score cannot be discarded.
  bool _inFinalizedReFlight(ScoringRow row) =>
      row.assignment.reFlightId != null &&
      row.link?.reFlight.id == row.assignment.reFlightId &&
      row.link?.reFlight.status == ReFlightStatus.finalized;

  Widget _menuCell(BuildContext context) {
    final row = widget.row;
    final words = AppLocalizations.of(context);
    final retired = row.retired;
    final blocked = widget.retireBlocked;
    final round = row.pilot.retiredAtRound;
    return FocusStep(
      order: 12,
      child: Padding(
        padding: EdgeInsets.only(top: _menuTop),
        child: PopupMenuButton<String>(
          key: ValueKey('row-menu-${row.id.value}'),
          tooltip: words.scoreMoreTooltip(row.pilot.name),
          icon: const Icon(Icons.more_vert),
          onSelected: (value) => switch (value) {
            'history' => widget.actions.onHistory(),
            'select-reflight' => widget.actions.onSelectReFlight(),
            'cancel-reflight' => widget.reFlight?.onCancel?.call(),
            'reflight' => widget.actions.onReFlightDetails?.call(),
            'discard' => widget.actions.onDiscard(),
            'retire' => widget.actions.onRetire(),
            'reinstate' => widget.actions.onReinstate(),
            'lock' => widget.actions.onLock?.call(),
            _ => null,
          },
          itemBuilder: (context) => [
            PopupMenuItem<String>(
              key: const ValueKey('menu-history'),
              value: 'history',
              child: Text(words.scoreHistoryMenu),
            ),
            if (widget.actions.onReFlightDetails != null)
              PopupMenuItem<String>(
                key: const ValueKey('menu-reflight'),
                value: 'reflight',
                child: Text(words.scoreReFlightDetailsMenu),
              ),
            PopupMenuItem<String>(
              key: const ValueKey('menu-select-reflight'),
              value: 'select-reflight',
              enabled: widget.reFlyBlocked == null,
              child: MenuLabel(
                label: words.reFlyRowMenu,
                note: _reFlyNote(words),
                noteKey: const ValueKey('menu-select-reflight-note'),
                locked:
                    widget.reFlyBlocked == ReFlyRowBlock.locked ||
                    widget.reFlyBlocked == ReFlyRowBlock.scoreLocked,
              ),
            ),
            if (widget.reFlight case final view? when view.offersCancel)
              PopupMenuItem<String>(
                key: const ValueKey('menu-row-cancel-reflight'),
                value: 'cancel-reflight',
                enabled: view.onCancel != null,
                child: MenuLabel(
                  label: words.reFlyCancelMenu,
                  note: view.cancelNote,
                  noteKey: const ValueKey('menu-row-cancel-reflight-note'),
                  locked: view.cancelNoteLocked,
                ),
              ),
            if (row.isEntered &&
                !row.isClaimedOriginal &&
                !row.retired &&
                !row.isLocked &&
                !_inFinalizedReFlight(row) &&
                widget.block == null)
              PopupMenuItem<String>(
                key: const ValueKey('menu-discard-score'),
                value: 'discard',
                child: Text(words.scoreDiscardMenu),
              ),
            if (round == null || !retired)
              PopupMenuItem<String>(
                key: const ValueKey('menu-retire'),
                value: 'retire',
                enabled: blocked == null,
                child: Text(blocked ?? words.scoreRetireMenu),
              )
            else
              PopupMenuItem<String>(
                key: const ValueKey('menu-reinstate'),
                value: 'reinstate',
                enabled: blocked == null,
                child: Text(blocked ?? words.scoreReinstateMenu(round)),
              ),
            if (widget.actions.onLock != null)
              PopupMenuItem<String>(
                key: const ValueKey('menu-lock-score'),
                value: 'lock',
                enabled: widget.lockBlocked == null,
                child: MenuLabel(
                  label: row.slot?.placeholder.isLocked ?? false
                      ? words.scoreUnlockMenuScore
                      : words.scoreLockMenuScore,
                  note: widget.lockBlocked,
                  noteKey: const ValueKey('menu-lock-score-note'),
                  locked: widget.lockBlocked != null,
                ),
              ),
            PopupMenuItem<String>(
              enabled: false,
              child: Text(words.scoreLockedLater),
            ),
          ],
        ),
      ),
    );
  }

  Widget _laneCell(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Padding(
      padding: EdgeInsets.only(top: _cellTop),
      child: Column(
        children: [
          Container(
            constraints: const BoxConstraints(minWidth: 36),
            height: 28,
            padding: const EdgeInsets.symmetric(horizontal: 6),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              color: widget.active ? scheme.primary : null,
              border: Border.all(color: scheme.primary, width: 1.5),
            ),
            child: Text(
              '${(widget.grid.showsLanes ? widget.row.lane : widget.row.pilot.number) ?? ''}',
              style: theme.textTheme.labelLarge?.copyWith(
                color: widget.active ? scheme.onPrimary : scheme.primary,
              ),
            ),
          ),
          if (widget.active)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Icon(Icons.edit, size: 18, color: scheme.primary),
            ),
        ],
      ),
    );
  }

  Widget _pilotCell(BuildContext context) {
    final theme = Theme.of(context);
    final words = AppLocalizations.of(context);
    final row = widget.row;
    final struck =
        !widget.draft.isDirty &&
        !(row.reFlight?.granted ?? false) &&
        (row.reFlight?.struckThrough ?? false);
    final sub = [
      if (widget.grid.showTeams && row.team != null) row.team!.name,
      if (row.pilot.number != null && widget.grid.idLabel != 'No.')
        words.scorePilotNo(row.pilot.number!),
    ].join(' · ');
    return Padding(
      padding: EdgeInsets.only(top: _cellTop),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (widget.grid.showTeams) ...[
            Tooltip(
              message: row.team?.name ?? words.scoreNoTeam,
              child: TeamBadge(marker: row.team),
            ),
            const SizedBox(width: 8),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  row.pilot.name,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    fontSize: 15,
                    fontWeight: widget.active ? FontWeight.bold : null,
                    color: struck ? theme.colorScheme.onSurfaceVariant : null,
                    decoration: struck ? TextDecoration.lineThrough : null,
                  ),
                ),
                if (sub.isNotEmpty)
                  Text(
                    sub,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                if (widget.reFlight case ReFlightRowView(
                  :final mark?,
                  :final markIcon?,
                ))
                  Row(
                    key: ValueKey(keyOf('refly-mark')),
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        markIcon,
                        size: 14,
                        color: theme.colorScheme.primary,
                      ),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(mark, style: theme.textTheme.bodySmall),
                      ),
                    ],
                  ),
                if (widget.movedFrom case final from?)
                  Row(
                    key: ValueKey(keyOf('moved-from')),
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.replay,
                        size: 14,
                        color: theme.colorScheme.primary,
                      ),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          words.reFlyMovedMark(from),
                          style: theme.textTheme.bodySmall,
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// What a claimant's original flight shows in place of its score pieces.
  Widget _claimBox(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final words = AppLocalizations.of(context);
    return Padding(
      padding: EdgeInsets.only(top: _cellTop == 0 ? 0 : 4),
      child: Container(
        key: ValueKey(keyOf('claimed')),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: scheme.surfaceContainerHigh,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            Icon(Icons.replay, size: 20, color: scheme.primary),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    words.scoreReFlightGranted,
                    style: theme.textTheme.titleSmall,
                  ),
                  if (widget.reFlight?.claimWhere case final where?)
                    Text(where, style: theme.textTheme.bodySmall),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Tooltip(
              message: words.reFlyRowNotEditable,
              child: Icon(
                Icons.edit_off,
                size: 18,
                color: scheme.onSurfaceVariant,
                semanticLabel: words.reFlyRowNotEditable,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// The row of a claimant's original flight: the pilot and the claim, and
  /// the status only while a score or a submission is held for the flight.
  Widget _claimedGrid({
    required Widget lane,
    required Widget pilot,
    required Widget box,
    required Widget? status,
    required Widget menu,
  }) {
    const gap = SizedBox(width: ScoreGridColumns.gap);
    switch (widget.mode) {
      case ScoreGridMode.wide:
        final values =
            (_fields.hasOwnLine
                ? 0
                : ScoreGridColumns.time +
                      ScoreGridColumns.height +
                      ScoreGridColumns.land +
                      3 * ScoreGridColumns.gap) +
            ScoreGridColumns.raw +
            ScoreGridColumns.group +
            ScoreGridColumns.pen +
            ScoreGridColumns.ind +
            3 * ScoreGridColumns.gap;
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (widget.grid.showId) ...[
              SizedBox(width: ScoreGridColumns.lane, child: lane),
              gap,
            ],
            Expanded(child: pilot),
            gap,
            SizedBox(
              width: status == null
                  ? values + ScoreGridColumns.gap + ScoreGridColumns.stat
                  : values,
              child: box,
            ),
            if (status != null) ...[
              gap,
              SizedBox(width: ScoreGridColumns.stat, child: status),
            ],
            gap,
            SizedBox(width: ScoreGridColumns.menu, child: menu),
          ],
        );
      case ScoreGridMode.medium:
      case ScoreGridMode.compact:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (widget.grid.showId) ...[
                  SizedBox(width: 40, child: lane),
                  gap,
                ],
                Expanded(child: pilot),
                SizedBox(width: 44, child: menu),
              ],
            ),
            const SizedBox(height: 4),
            box,
            if (status != null) ...[const SizedBox(height: 4), status],
          ],
        );
    }
  }

  // Layout.

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final d = widget.draft;
    final dirty = d.isDirty;
    final saved = widget.row.result;
    final editable = !_readOnly && !widget.save.isBusy;
    // The score, penalty and indicator cells carry their own label wherever
    // there is no column heading over them (medium second line, compact); the
    // entry fields only in the compact card.
    final labels = widget.mode != ScoreGridMode.wide;
    final fieldLabels = widget.mode == ScoreGridMode.compact;
    final granted = widget.row.reFlight?.granted ?? false;
    // A flight that is not the pilot's round score reads as such across the
    // whole row (scores, pilot, row description); its controls stay usable.
    final notCounted =
        !dirty && !granted && (widget.row.reFlight?.struckThrough ?? false);
    // The original of a claimant reads "granted" in place of its score.
    final rawValue = dirty
        ? widget.preview
        : granted
        ? null
        : saved?.rawPoints;
    final groupValue = dirty ? null : saved?.groupScore;
    String number(double? v) => v == null ? '–' : v.toStringAsFixed(1);

    final words = AppLocalizations.of(context);
    final lane = _laneCell(context);
    final pilot = _pilotCell(context);
    final inputs = _fields.cells(
      context,
      widget.medium,
      labels: fieldLabels,
      editable: editable,
    );
    final leading = inputs.isEmpty ? inputs : inputs.take(inputs.length - 1);
    final ownLine = _fields.hasOwnLine
        ? _fields.line(
            context,
            labels: labels || widget.labelEntry,
            editable: editable,
          )
        : null;
    final raw = _numberCell(
      context,
      words.scoreRawLabel,
      labels,
      number(rawValue),
      dirty,
      // A partly typed row has no raw score yet.
      caption: dirty && rawValue == null && !d.isBlank && !_readOnly
          ? words.scoreIncomplete
          : _fields.rawNote(words, dirty: dirty),
      struckThrough: notCounted,
    );
    final grp = _numberCell(
      context,
      words.scoreGroupLabel,
      labels,
      granted && !dirty ? '–' : number(groupValue),
      dirty,
      caption: granted && !dirty ? words.scoreReFlightGranted : null,
      struckThrough: notCounted,
      counted: !dirty && widget.reFlight?.counts == true,
    );
    final pen = _penaltyCell(context, labels);
    final ind = _indicatorCell(context, labels);
    final stat = _statusCell(
      context,
      labels,
      d.editedSinceLoad || (dirty && !d.isUntouchedPrefill),
    );
    final menu = _menuCell(context);
    const gap = SizedBox(width: ScoreGridColumns.gap);
    const vgap = SizedBox(height: 4);

    final claimed = widget.row.isClaimedOriginal;
    final Widget values = switch (widget.mode) {
      ScoreGridMode.wide => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (widget.grid.showId) ...[
            SizedBox(width: ScoreGridColumns.lane, child: lane),
            gap,
          ],
          Expanded(child: pilot),
          gap,
          for (final input in inputs) ...[
            SizedBox(width: input.width, child: input.child),
            gap,
          ],
          SizedBox(width: ScoreGridColumns.raw, child: raw),
          gap,
          SizedBox(width: ScoreGridColumns.group, child: grp),
          gap,
          SizedBox(width: ScoreGridColumns.pen, child: pen),
          gap,
          SizedBox(width: ScoreGridColumns.ind, child: ind),
          gap,
          SizedBox(width: ScoreGridColumns.stat, child: stat),
          gap,
          SizedBox(width: ScoreGridColumns.menu, child: menu),
        ],
      ),
      // Two lines per pilot (the design's medium sheet): the pilot and the
      // input cells on the first; the score, penalty, indicator and status
      // cells on the second. The right block has the same width on both lines:
      // the indicators are under all input cells but the last, the status is
      // under the last one and the menu. So the second line's three score
      // cells share the pilot's width equally.
      ScoreGridMode.medium => Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (widget.grid.showId) ...[
                SizedBox(width: MediumColumns.lane, child: lane),
                gap,
              ],
              Expanded(child: pilot),
              gap,
              for (final input in inputs) ...[
                SizedBox(width: input.width, child: input.child),
                gap,
              ],
              SizedBox(width: MediumColumns.menu, child: menu),
            ],
          ),
          const SizedBox(height: 8),
          if (ownLine != null)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (widget.grid.showId) ...[
                  const SizedBox(width: MediumColumns.lane),
                  gap,
                ],
                Expanded(flex: 4, child: raw),
                gap,
                Expanded(flex: 4, child: grp),
                gap,
                Expanded(flex: 5, child: pen),
                gap,
                Expanded(flex: 5, child: ind),
                gap,
                Expanded(flex: 7, child: stat),
              ],
            )
          else
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (widget.grid.showId) ...[
                  const SizedBox(width: MediumColumns.lane),
                  gap,
                ],
                Expanded(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: raw),
                      gap,
                      Expanded(child: grp),
                      gap,
                      Expanded(child: pen),
                    ],
                  ),
                ),
                gap,
                SizedBox(
                  width:
                      leading.fold(0.0, (sum, input) => sum + input.width) +
                      ScoreGridColumns.gap * (leading.length - 1),
                  child: ind,
                ),
                gap,
                SizedBox(
                  width:
                      inputs.last.width +
                      ScoreGridColumns.gap +
                      MediumColumns.menu,
                  child: stat,
                ),
              ],
            ),
        ],
      ),
      ScoreGridMode.compact => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (widget.grid.showId) ...[
                SizedBox(width: 40, child: lane),
                gap,
              ],
              Expanded(child: pilot),
              SizedBox(width: 44, child: menu),
            ],
          ),
          stat,
          vgap,
          if (ownLine != null) ...[
            ownLine,
            vgap,
          ] else ...[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final (i, input) in leading.indexed) ...[
                  if (i > 0) gap,
                  Expanded(child: input.child),
                ],
              ],
            ),
            inputs.last.child,
          ],
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: raw),
              gap,
              Expanded(child: grp),
            ],
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: pen),
              gap,
              Expanded(child: ind),
            ],
          ),
        ],
      ),
    };

    final grid = claimed
        ? _claimedGrid(
            lane: lane,
            pilot: pilot,
            box: _claimBox(context),
            status: widget.row.countsAsScored ? stat : null,
            menu: menu,
          )
        : ownLine != null && widget.mode != ScoreGridMode.compact
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              values,
              const SizedBox(height: 6),
              Padding(
                padding: EdgeInsets.only(
                  left: !widget.grid.showId
                      ? 0
                      : ScoreGridColumns.gap +
                            (widget.mode == ScoreGridMode.wide
                                ? ScoreGridColumns.lane
                                : MediumColumns.lane),
                ),
                child: ownLine,
              ),
            ],
          )
        : values;

    final active = widget.active;
    final view = widget.reFlight;
    final spoken = [
      widget.row.pilot.name,
      _statusWord(dirty),
      if (claimed) words.scoreReFlightGranted,
      ?view?.mark,
      if (view?.counts == true) words.reFlyCountsSemantic,
    ].join(', ');
    return FocusTraversalGroup(
      policy: OrderedTraversalPolicy(),
      child: Semantics(
        container: true,
        label: spoken,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: widget.actions.onActivate,
          child: Container(
            key: ValueKey('score-row-${widget.row.id.value}'),
            padding: EdgeInsets.symmetric(
              horizontal: ScoreGridColumns.rowPadding,
              vertical: widget.mode == ScoreGridMode.medium ? 10 : 6,
            ),
            decoration: BoxDecoration(
              // The whole row, band included, is the highlighted block.
              color: active
                  ? (Theme.of(context).brightness == Brightness.dark
                        ? const Color(0xFF14283A)
                        : const Color(0xFFE4EFF8))
                  // A flight that is not the pilot's round score is greyed across
                  // the row; its controls stay usable.
                  : notCounted
                  ? scheme.surfaceContainerHighest.withValues(alpha: 0.6)
                  : null,
              border: active
                  ? Border.symmetric(
                      horizontal: BorderSide(color: scheme.primary, width: 2),
                    )
                  : Border(bottom: BorderSide(color: scheme.outlineVariant)),
            ),
            child: Column(
              children: [
                notCounted
                    ? Semantics(
                        container: true,
                        label: words.scoreRowNotCounted(widget.row.pilot.name),
                        child: grid,
                      )
                    : grid,
                if (active && view != null)
                  ReFlightBand(view: view, rowKey: keyOf),
                if (active && widget.entry.takesScores)
                  ScoreEntryPanel(
                    flightPenalty: widget.entry.hasFlightPenalty,
                    row: widget.row,
                    draft: d,
                    save: widget.save,
                    block: widget.block,
                    fields: _fields,
                    theirs: widget.theirs,
                    findings: widget.findings,
                    actions: widget.actions,
                    penaltyController: _penalty,
                    penaltyNode: penaltyNode,
                    cumulativePenaltyController: _cumulative,
                    cumulativePenaltyNode: _cumulativeNode,
                    readOnly: _readOnly,
                    keyOf: keyOf,
                    focusOrder: widget.focusOrder,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _statusWord(bool dirty) {
    final words = AppLocalizations.of(context);
    if (dirty) return words.scoreSemUnsaved;
    return switch (widget.row.status) {
      RowStatus.notEntered => words.scoreSemNotEntered,
      RowStatus.submitted => words.scoreSemSubmitted,
      RowStatus.official =>
        widget.row.isAutomaticUnconfirmed
            ? words.scoreSemAcceptedAuto
            : words.scoreSemOfficial,
      RowStatus.locked => words.scoreSemLocked,
      RowStatus.retired => words.scoreSemRetired,
    };
  }
}
