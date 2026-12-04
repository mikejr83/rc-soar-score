import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soar_score_api/soar_score_api.dart';
import 'package:soar_score_core/soar_score_core.dart';

import '../../api_client_provider.dart';
import '../../l10n/app_localizations.dart';
import '../../router.dart';
import '../../services/api_failure.dart';
import '../../services/scoring/re_flight_repeat.dart';
import '../../services/scoring/scoring_page_data.dart';
import '../../services/scoring/scoring_row.dart';
import '../../services/workspace/next_step/next_step_text.dart';
import '../../widgets/discard_changes_dialog.dart';
import '../../widgets/matrix/team_badge.dart';
import '../../widgets/new_contest/wizard_footer.dart';
import '../../widgets/page_states/page_states.dart';
import '../../widgets/scoring/group_name.dart';
import '../../widgets/scoring/refly_created_earlier_view.dart';
import '../../widgets/sync/reload_on_sync.dart';
import '../../widgets/unsaved_changes_guard.dart';

/// Re-Flight Group Selection: which pilots of a group are granted a re-flight
/// of the whole group (`?round=3&group=2`,
/// `plan/business-requirements/flight-group-management/reflights.md`).
///
/// Nothing is stored until Create group; leaving with choices made asks first.
class ContestReFlightPage extends StatefulWidget {
  const ContestReFlightPage({
    super.key,
    required this.contestId,
    this.round,
    this.group,
    this.guard,
  });

  final String contestId;

  /// The round number the group flies in.
  final int? round;

  /// The group to re-fly (1 is group A).
  final int? group;

  /// Lets the route's `onExit` ask before leaving with choices made.
  final UnsavedChangesGuard? guard;

  @override
  State<ContestReFlightPage> createState() => _ContestReFlightPageState();
}

class _ContestReFlightPageState extends State<ContestReFlightPage> {
  ApiClient? _client;
  Id? _contestId;
  ScoringPageData? _data;
  Object? _loadError;

  /// The pilots granted the re-flight, by participation.
  final Set<Id> _granted = {};
  final TextEditingController _reason = TextEditingController();
  String? _defaultReason;

  /// One id for the page's life, so a repeated Create cannot make two groups.
  final Id _reFlightId = Id.create();
  bool _creating = false;
  ApiFailure? _failure;

  /// Set once the group is stored, so leaving no longer asks.
  bool _done = false;

  /// Set when the server holds a group from an earlier try, other than the one
  /// on the page. Nothing here can be saved after that.
  bool _createdEarlier = false;

  /// That group, or null when it could not be read.
  ReFlight? _earlier;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_defaultReason == null) {
      _defaultReason = AppLocalizations.of(context).reFlyWholeReason;
      _reason.text = _defaultReason!;
      _reason.addListener(_changed);
    }
    if (_client != null) return;
    final client = apiClientOf(context);
    if (client == null) return;
    try {
      _contestId = Id.parse(widget.contestId);
    } on ArgumentError {
      return;
    }
    _client = client;
    widget.guard?.attach(_confirmLeave, hasChanges: () => _dirty);
    unawaited(_load());
  }

  @override
  void dispose() {
    widget.guard?.detach(_confirmLeave);
    _reason.dispose();
    super.dispose();
  }

  void _changed() {
    if (mounted) setState(() {});
  }

  bool get _dirty =>
      !_done && (_granted.isNotEmpty || _reason.text != _defaultReason);

  /// A pending Create holds the page: the director has to learn whether the
  /// group exists.
  Future<bool> _confirmLeave() async {
    if (!mounted || !_dirty) return true;
    final words = AppLocalizations.of(context);
    if (_creating) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(words.reFlyStillCreating)));
      return false;
    }
    return confirmDiscard(
      context,
      title: UnsavedChangesGuard.closingApp
          ? UnsavedChangesGuard.closeTitle
          : words.reFlyLeaveTitle,
      body: words.reFlyLeaveBody,
      keepLabel: words.reFlyKeepEditing,
      discardLabel: words.reFlyLeave,
    );
  }

  /// Reads the contest. A reload keeps the choices that still apply.
  Future<void> _load() async {
    try {
      final data = await ScoringPageData.load(_client!, _contestId!);
      if (!mounted) return;
      setState(() {
        _data = data;
        _loadError = null;
        final claimable = {
          for (final row in _rows)
            if (data.canClaimReFlight(row))
              row.assignment.contestParticipationId,
        };
        _granted.retainWhere(claimable.contains);
      });
    } on Object catch (error) {
      if (mounted && _data == null) setState(() => _loadError = error);
    }
  }

  Round? get _round => _data?.roundByOrdinal(widget.round ?? 0);

  List<ScoringRow> get _rows {
    final data = _data;
    final round = _round;
    final group = widget.group;
    if (data == null || round == null || group == null) return const [];
    return data.rowsOf(round, group);
  }

  void _toScoring([int? group]) => context.go(
    contestScoringPath(
      widget.contestId,
      round: widget.round,
      group: group ?? widget.group,
    ),
  );

  Future<ReFlight?> _findEarlier() =>
      storedReFlight(_client!, _contestId!, _reFlightId);

  Future<void> _create() async {
    final round = _round!;
    final words = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() {
      _creating = true;
      _failure = null;
    });
    try {
      final reFlight = await _client!.reFlyGroup(
        _contestId!,
        ReFlyGroupRequest(
          id: _reFlightId,
          roundId: round.id,
          group: widget.group!,
          awardedParticipationIds: _granted.toList(),
          reason: _reason.text.trim(),
        ),
      );
      if (!mounted) return;
      _done = true;
      messenger
        ..clearSnackBars()
        ..showSnackBar(
          SnackBar(
            content: Text(
              words.reFlyCreated(
                words.reFlightDetailLine(
                  NextStepText.group(reFlight.sourceGroup),
                  reFlight.sequence,
                ),
              ),
            ),
          ),
        );
      _toScoring(reFlight.flownGroup);
    } on Object catch (error) {
      if (!mounted) return;
      messenger.clearSnackBars();
      if (createdByAnEarlierTry(error)) {
        // Only the stored re-flight says which group the earlier try made.
        final earlier = await _findEarlier();
        if (!mounted) return;
        setState(() {
          _creating = false;
          _done = true;
          _createdEarlier = true;
          _earlier = earlier;
        });
        return;
      }
      setState(() {
        _creating = false;
        _failure = ApiFailure.of(error);
      });
    }
  }

  @override
  Widget build(BuildContext context) => ReloadOnSync.contest(
    contestId: widget.contestId,
    onSynced: () {
      if (_client != null && !_creating) unawaited(_load());
    },
    child: Scaffold(body: _body(context)),
  );

  Widget _body(BuildContext context) {
    final words = AppLocalizations.of(context);
    final data = _data;
    if (_client == null) {
      return PageStateView.unavailable(title: words.scoreNoApiClient);
    }
    if (data == null) {
      final error = _loadError;
      if (error != null) {
        return loadFailedView(
          error,
          title: words.reFlyLoadFailed,
          onRetry: () {
            setState(() => _loadError = null);
            unawaited(_load());
          },
        );
      }
      return PageStateView.loading(label: words.reFlyLoading);
    }
    if (_createdEarlier) {
      return ReFlightCreatedEarlierView(
        keyPrefix: 'refly',
        stored: _earlier,
        find: _findEarlier,
        onOpen: (stored) => _toScoring(stored.flownGroup),
      );
    }
    final round = _round;
    final group = widget.group;
    final rows = _rows;
    final blocked = round == null || group == null || rows.isEmpty
        ? null
        : data.reFlyBlock(round, group);
    if (round == null || group == null || rows.isEmpty || blocked != null) {
      return PageStateView.empty(
        title: words.reFlyUnavailableTitle,
        body: switch (blocked) {
          ReFlyBlock.contestCompleted => words.reFlyNoteCompleted,
          ReFlyBlock.administrationLocked => words.reFlyNoteAdminLocked,
          ReFlyBlock.locked => words.reFlyNoteLocked,
          ReFlyBlock.notFlown => words.reFlyNoteNotFlown,
          ReFlyBlock.allReFlown => words.reFlyNoteAllReFlown,
          ReFlyBlock.scoresLocked => words.reFlyNoteScoresLocked,
          null => null,
        },
        primary: PageStateAction(
          key: const ValueKey('refly-back'),
          label: words.reFlyBack,
          onPressed: _toScoring,
        ),
      );
    }
    final name = scoringGroupName(words, data, round, group);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final failure = _failure;
    final noReason = _reason.text.trim().isEmpty;
    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 840),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (failure != null) ...[
                      PageBanner(
                        key: const ValueKey('refly-failed'),
                        kind: PageBannerKind.alert,
                        shape: PageBannerShape.card,
                        icon: Icons.error_outline,
                        title: words.reFlyFailedTitle,
                        text: failure.retryable
                            ? words.reFlyUnreachableBody(failure.message)
                            : words.reFlyFailedBody(failure.sentence),
                        actionLabel: failure.retryable
                            ? words.reFlyTryAgain
                            : words.reFlyReload,
                        // Leaving for the scoring page asks first: the
                        // choices are only here.
                        onAction: failure.retryable ? _create : _toScoring,
                      ),
                      const SizedBox(height: 16),
                    ],
                    Text(
                      words
                          .reFlyWholeEyebrow(round.ordinal, name)
                          .toUpperCase(),
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: scheme.primary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Semantics(
                      header: true,
                      child: Text(
                        words.reFlySelectionTitle,
                        style: theme.textTheme.headlineSmall,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(words.reFlyWholeIntro(name)),
                    const SizedBox(height: 24),
                    Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 12,
                      runSpacing: 4,
                      children: [
                        Text(
                          words.reFlyPilotsHeading(name),
                          style: theme.textTheme.titleMedium,
                        ),
                        Text(
                          words.reFlyGrantedCount(_granted.length, rows.length),
                          key: const ValueKey('refly-count'),
                          style: theme.textTheme.bodyMedium,
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Card.outlined(
                      margin: EdgeInsets.zero,
                      clipBehavior: Clip.antiAlias,
                      child: Column(
                        children: [
                          for (final (index, row) in rows.indexed) ...[
                            if (index > 0) const Divider(height: 1),
                            _pilotRow(words, data, row, name),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    TextField(
                      key: const ValueKey('refly-reason'),
                      controller: _reason,
                      enabled: !_creating,
                      minLines: 2,
                      maxLines: 4,
                      decoration: InputDecoration(
                        border: const OutlineInputBorder(),
                        labelText: words.reFlyReasonLabel,
                        helperText: words.reFlyReasonHelp,
                        helperMaxLines: 3,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        WizardFooter(
          primaryLabel: words.reFlyCreate,
          onPrimary: _create,
          onBack: _toScoring,
          backLabel: MaterialLocalizations.of(context).cancelButtonLabel,
          backIcon: Icons.close,
          showArrow: false,
          busy: _creating,
          blocked: _granted.isEmpty
              ? WizardBlockedReason(text: words.reFlyBlockedNoGrant)
              : noReason
              ? WizardBlockedReason(text: words.reFlyBlockedNoReason)
              : null,
        ),
      ],
    );
  }

  Widget _pilotRow(
    AppLocalizations words,
    ScoringPageData data,
    ScoringRow row,
    String groupName,
  ) {
    final theme = Theme.of(context);
    final id = row.assignment.contestParticipationId;
    final granted = _granted.contains(id);
    final claimable = data.canClaimReFlight(row);
    final number = row.pilot.number;
    final team = row.team;
    final sub = number == null
        ? words.reFlyPilotSub(groupName)
        : words.reFlyPilotNumberSub(number, groupName);
    final note = row.retired
        ? words.reFlyRetiredNote
        : data.isReFlown(row.assignment)
        ? words.reFlyAlreadyNote
        : claimable
        ? null
        : words.reFlyScoreLockedNote;
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    return Padding(
      key: ValueKey('refly-pilot-${row.pilot.name}'),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 16,
        runSpacing: 4,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (data.gridOptions.showTeams && team != null) ...[
                TeamBadge(marker: team),
                const SizedBox(width: 10),
              ],
              Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(row.pilot.name, style: theme.textTheme.bodyLarge),
                    Text(sub, style: muted),
                    if (note != null) Text(note, style: muted),
                  ],
                ),
              ),
            ],
          ),
          MergeSemantics(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                ExcludeSemantics(
                  child: Text(
                    words.reFlyGrantedLabel,
                    style: theme.textTheme.bodyMedium,
                  ),
                ),
                const SizedBox(width: 8),
                Semantics(
                  label: words.reFlyGrantedSemantic(row.pilot.name),
                  child: Switch(
                    key: ValueKey('refly-grant-${row.pilot.name}'),
                    value: granted,
                    onChanged: claimable && !_creating
                        ? (value) => setState(
                            () =>
                                value ? _granted.add(id) : _granted.remove(id),
                          )
                        : null,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
