import 'dart:async';

import 'package:flutter/semantics.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soar_score_api/soar_score_api.dart';
import 'package:soar_score_core/soar_score_core.dart';

import '../../api_client_provider.dart';
import '../../app_sync_provider.dart';
import '../../l10n/app_localizations.dart';
import '../../router.dart';
import '../../services/api_failure.dart';
import '../../services/matrix/matrix_pilot.dart';
import '../../services/scoring/re_flight_draw_draft.dart';
import '../../services/scoring/re_flight_repeat.dart';
import '../../services/scoring/scoring_page_data.dart';
import '../../services/sync/app_sync_state.dart';
import '../../services/sync/sync_problem.dart';
import '../../services/workspace/next_step/next_step_text.dart';
import '../../widgets/discard_changes_dialog.dart';
import '../../widgets/matrix/team_badge.dart';
import '../../widgets/new_contest/wizard_footer.dart';
import '../../widgets/page_states/page_states.dart';
import '../../widgets/scoring/refly_created_earlier_view.dart';
import '../../widgets/sync/reload_on_sync.dart';
import '../../widgets/unsaved_changes_guard.dart';

/// Re-Flight Group Selection for a drawn group (`?round=3&group=2`, with
/// `&pilot=<participation>` when opened from a pilot's row): the pilots
/// granted a re-flight and the ones drawn to fill the group
/// (`plan/business-requirements/flight-group-management/reflights.md`).
///
/// Everything stays on the page until Create group; leaving with changes asks
/// first.
class ContestReFlightDrawPage extends StatefulWidget {
  const ContestReFlightDrawPage({
    super.key,
    required this.contestId,
    this.round,
    this.group,
    this.pilot,
    this.guard,
    this.newSeed,
  });

  final String contestId;

  /// The round number the group is added to.
  final int? round;

  /// The group the page was opened from, which Cancel goes back to.
  final int? group;

  /// The participation of the pilot selected for the re-flight, if any.
  final String? pilot;

  /// Lets the route's `onExit` ask before leaving with changes.
  final UnsavedChangesGuard? guard;

  /// Makes the draw's seed; a secure random one when not given.
  final int Function()? newSeed;

  @override
  State<ContestReFlightDrawPage> createState() =>
      _ContestReFlightDrawPageState();
}

class _ContestReFlightDrawPageState extends State<ContestReFlightDrawPage> {
  ApiClient? _client;
  Id? _contestId;
  ScoringPageData? _data;
  ReFlightDrawDraft? _draft;
  Object? _loadError;

  /// Why the pilot of the row menu cannot be granted the re-flight.
  String? _pilotBlock;

  /// The group the pilot of the row menu could be moved to instead.
  int? _moveGroup;
  bool _deviationAccepted = false;

  final TextEditingController _search = TextEditingController();
  final TextEditingController _reason = TextEditingController();
  String? _defaultReason;
  final GlobalKey _exceptionKey = GlobalKey();
  final GlobalKey _deviationKey = GlobalKey();
  final Map<Id, GlobalKey> _rowKeys = {};

  /// One id for the page's life, so a repeated Create cannot make two groups.
  final Id _reFlightId = Id.create();
  late final int _seed = (widget.newSeed ?? MatrixService.secureSeed)();
  bool _creating = false;
  ApiFailure? _failure;

  /// Set when drawn pilots were removed because their picks no longer repeat.
  bool _redraw = false;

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
      _defaultReason = AppLocalizations.of(context).reFlyMoveReason;
      _reason.text = _defaultReason!;
      _reason.addListener(_changed);
      _search.addListener(_changed);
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
    _search.dispose();
    _reason.dispose();
    super.dispose();
  }

  void _changed() {
    if (mounted) setState(() {});
  }

  bool get _dirty {
    final draft = _draft;
    if (_done || draft == null) return false;
    return _creating ||
        draft.isChanged ||
        _deviationAccepted ||
        draft.exceptionConfirmed ||
        _reason.text != _defaultReason;
  }

  /// Whether the pilot of the row menu, who could have been moved, is still
  /// granted the re-flight, so drawing a group needs acknowledging.
  bool get _deviates {
    final draft = _draft;
    return _moveGroup != null &&
        draft != null &&
        draft.granted.any((e) => e.participationId.value == widget.pilot);
  }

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

  Round? get _round => _data?.roundByOrdinal(widget.round ?? 0);

  Future<void> _load() async {
    final client = _client!;
    final contestId = _contestId!;
    try {
      final data = await ScoringPageData.load(client, contestId);
      final round = data.roundByOrdinal(widget.round ?? 0);
      if (round == null) {
        if (mounted) setState(() => _data = data);
        return;
      }
      final view = await client.reFlightDrawContext(contestId, round.id);
      final pilots = [for (final p in view.pilots) p.toPilot()];
      var draft = _draft;
      int? moveGroup = _moveGroup;
      String? block = _pilotBlock;
      if (draft == null) {
        draft = ReFlightDrawDraft(
          seed: _seed,
          recommendedSize: view.recommendedSize,
          maximumSize: view.maximumSize,
          pilots: pilots,
        );
        final selected = _selectedPilot(draft);
        if (selected != null) {
          block = draft.grantBlock(selected);
          if (block == null) {
            draft.grant(selected, DraftSource.rowMenu);
            moveGroup = await _moveTarget(data, round, selected);
          }
        }
        draft.markOpened();
      } else {
        draft.update(
          recommended: view.recommendedSize,
          maximum: view.maximumSize,
          pilots: pilots,
        );
        if (draft.dropStaleDraws()) _redraw = true;
      }
      if (!mounted) return;
      setState(() {
        _data = data;
        _draft = draft;
        _moveGroup = moveGroup;
        _pilotBlock = block;
        _loadError = null;
      });
    } on Object catch (error) {
      if (mounted && _draft == null) setState(() => _loadError = error);
    }
  }

  Id? _selectedPilot(ReFlightDrawDraft draft) {
    final text = widget.pilot;
    if (text == null) return null;
    return draft.pilots
        .map((p) => p.participationId)
        .where((id) => id.value == text)
        .firstOrNull;
  }

  /// The group the selected pilot could be moved to instead of drawing.
  Future<int?> _moveTarget(ScoringPageData data, Round round, Id pilot) async {
    final group = widget.group;
    if (group == null) return null;
    final row = data
        .rowsOf(round, group)
        .where((r) => r.assignment.contestParticipationId == pilot)
        .firstOrNull;
    if (row == null) return null;
    final targets = await _client!.reFlightMoveTargets(_contestId!, row.id);
    final open = targets.where((t) => t.fit == ReFlightMoveFit.open);
    final other = targets.where((t) => t.fit == ReFlightMoveFit.notIdeal);
    return open.firstOrNull?.group ?? other.firstOrNull?.group;
  }

  void _toScoring([int? group]) => context.go(
    contestScoringPath(
      widget.contestId,
      round: widget.round,
      group: group ?? widget.group,
    ),
  );

  void _say(String text) => unawaited(
    SemanticsService.sendAnnouncement(
      View.of(context),
      text,
      Directionality.of(context),
    ),
  );

  void _edit(VoidCallback change) => setState(() {
    change();
    if (_failure?.retryable ?? false) _failure = null;
  });

  Future<ReFlight?> _findEarlier() =>
      storedReFlight(_client!, _contestId!, _reFlightId);

  Future<void> _create() async {
    final draft = _draft!;
    final round = _round!;
    final words = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() {
      _creating = true;
      _failure = null;
    });
    try {
      final reFlight = await _client!.createRandomDraw(
        _contestId!,
        CreateRandomDrawRequest(
          id: _reFlightId,
          roundId: round.id,
          history: [
            for (final action in draft.history) RandomDrawActionDto.of(action),
          ],
          seed: draft.seed,
          requestedGroupSize: draft.size,
          sizeExceptionConfirmed:
              draft.needsException && draft.exceptionConfirmed,
          reason: _reason.text.trim(),
          deviationAcknowledged: _deviates && _deviationAccepted,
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
      final failure = ApiFailure.of(error);
      // A refusal means the round is not what the page read: read it again,
      // keeping the group, so the director can see what to change.
      if (!failure.retryable) await _load();
      if (!mounted) return;
      setState(() {
        _creating = false;
        _failure = failure;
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
    if (_client == null) {
      return PageStateView.unavailable(title: words.scoreNoApiClient);
    }
    final data = _data;
    final draft = _draft;
    final round = _round;
    if (data == null || (round != null && draft == null)) {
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
        keyPrefix: 'draw',
        stored: _earlier,
        find: _findEarlier,
        onOpen: (stored) => _toScoring(stored.flownGroup),
      );
    }
    if (round == null || draft == null || _pilotBlock != null) {
      return PageStateView.empty(
        title: words.reFlyUnavailableTitle,
        body: _pilotBlock == null
            ? null
            : _blockText(words, _pilotBlock!, null),
        primary: PageStateAction(
          key: const ValueKey('refly-back'),
          label: words.reFlyBack,
          onPressed: _toScoring,
        ),
      );
    }
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final failure = _failure;
    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            key: const ValueKey('draw-scroll'),
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 840),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      words.reFlyDrawEyebrow(round.ordinal).toUpperCase(),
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
                    Text(words.reFlyDrawIntro(round.ordinal)),
                    if (failure != null) ...[
                      const SizedBox(height: 16),
                      _failureBanner(words, failure),
                    ],
                    if (_redraw) ...[
                      const SizedBox(height: 16),
                      PageBanner(
                        key: const ValueKey('draw-redraw'),
                        kind: PageBannerKind.info,
                        shape: PageBannerShape.card,
                        icon: Icons.casino_outlined,
                        title: words.reFlyDrawRedrawTitle,
                        text: words.reFlyDrawRedrawBody,
                      ),
                    ],
                    _offlineBanner(words),
                    if (_deviates) ...[
                      const SizedBox(height: 16),
                      _deviation(words, data, draft),
                    ],
                    const SizedBox(height: 24),
                    _sizeSection(words, draft, round),
                    const SizedBox(height: 24),
                    ..._pilotSection(words, data, draft, round),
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
          blocked: _blocked(words, draft),
        ),
      ],
    );
  }

  WizardBlockedReason? _blocked(
    AppLocalizations words,
    ReFlightDrawDraft draft,
  ) {
    WizardBlockedReason show(String text, GlobalKey? key) =>
        WizardBlockedReason(
          text: text,
          fixLabel: key == null ? null : words.reFlyDrawShow,
          onFix: key == null ? null : () => _reveal(key),
        );
    if (draft.counted.length < ReFlightService.minimumGroupSize) {
      return show(words.reFlyDrawBlockedTwo, null);
    }
    final unchosen = draft.unchosen;
    if (unchosen.isNotEmpty) {
      return show(
        words.reFlyDrawBlockedChoice(unchosen.length),
        _rowKeys[unchosen.first.participationId],
      );
    }
    if (draft.granted.isEmpty) return show(words.reFlyDrawBlockedGrant, null);
    for (final entry in draft.counted) {
      final id = entry.participationId;
      final problem = _problem(words, draft, entry);
      if (problem != null) {
        return show(
          words.reFlyDrawBlockedPilot(
            _data!.base.pilots[id]?.name ?? '',
            problem,
          ),
          _rowKeys[id],
        );
      }
    }
    if (_reason.text.trim().isEmpty) {
      return show(words.reFlyBlockedNoReason, null);
    }
    if (draft.needsException && !draft.exceptionConfirmed) {
      return show(words.reFlyDrawBlockedSmall, _exceptionKey);
    }
    if (_deviates && !_deviationAccepted) {
      return show(words.reFlyDrawBlockedDeviation, _deviationKey);
    }
    return null;
  }

  /// Why the group cannot be created with [entry] as it stands, or null. A
  /// pilot can stop being eligible while the page is open.
  String? _problem(
    AppLocalizations words,
    ReFlightDrawDraft draft,
    DraftEntry entry,
  ) {
    final id = entry.participationId;
    final pilot = draft.pilot(id);
    if (pilot?.exclusion == ExcludedReason.retired) {
      return words.reFlyDrawRetired;
    }
    if (pilot?.exclusion != null) return words.reFlyDrawNotFlying;
    if (entry.choice != ReFlightDrawChoice.granted) return null;
    final block = draft.grantBlock(id);
    return block == null ? null : _blockText(words, block, pilot?.reFlightId);
  }

  void _reveal(GlobalKey key) {
    final target = key.currentContext;
    if (target == null) return;
    unawaited(Scrollable.ensureVisible(target, alignment: 0.2));
  }

  Widget _failureBanner(AppLocalizations words, ApiFailure failure) =>
      PageBanner(
        key: const ValueKey('refly-failed'),
        kind: PageBannerKind.alert,
        shape: PageBannerShape.card,
        icon: Icons.error_outline,
        title: words.reFlyFailedTitle,
        text: failure.retryable
            ? words.reFlyUnreachableBody(failure.message)
            : words.reFlyDrawFailedBody(failure.sentence),
        actionLabel: failure.retryable
            ? words.reFlyTryAgain
            : words.reFlyReload,
        // Leaving for the scoring page asks first: the group is only here.
        onAction: failure.retryable ? _create : _toScoring,
      );

  /// Says a native installation without a connection can still create.
  Widget _offlineBanner(AppLocalizations words) {
    final sync = appSyncOf(context);
    if (!sync.available) return const SizedBox.shrink();
    return StreamBuilder<AppSyncState>(
      stream: sync.states,
      initialData: sync.state,
      builder: (context, snapshot) {
        final summary = snapshot.data?.of(ContestScopeKey(_contestId!));
        if (summary?.problem != SyncProblem.offline) {
          return const SizedBox.shrink();
        }
        return Padding(
          padding: const EdgeInsets.only(top: 16),
          child: PageBanner(
            key: const ValueKey('draw-offline'),
            kind: PageBannerKind.info,
            shape: PageBannerShape.card,
            icon: Icons.cloud_off,
            title: words.reFlyDrawOfflineTitle,
            text: words.reFlyDrawOfflineBody,
          ),
        );
      },
    );
  }

  Widget _confirmation({
    required Key key,
    required bool value,
    required String label,
    required ValueChanged<bool> onChanged,
  }) => CheckboxListTile(
    key: key,
    contentPadding: EdgeInsets.zero,
    controlAffinity: ListTileControlAffinity.leading,
    value: value,
    onChanged: _creating ? null : (v) => onChanged(v ?? false),
    title: Text(label),
  );

  Widget _notice(Widget child, {Key? key}) {
    final scheme = Theme.of(context).colorScheme;
    return Card.outlined(
      key: key,
      margin: EdgeInsets.zero,
      color: scheme.surfaceContainerHigh,
      child: Padding(padding: const EdgeInsets.all(16), child: child),
    );
  }

  Widget _deviation(
    AppLocalizations words,
    ScoringPageData data,
    ReFlightDrawDraft draft,
  ) {
    final selected = _selectedPilot(draft);
    final name = data.base.pilots[selected]?.name ?? '';
    return KeyedSubtree(
      key: _deviationKey,
      child: _notice(
        key: const ValueKey('draw-deviation'),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              words.reFlyDrawDevTitle,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 4),
            Text(words.reFlyDrawDevBody(name, NextStepText.group(_moveGroup!))),
            _confirmation(
              key: const ValueKey('draw-deviation-accept'),
              value: _deviationAccepted,
              label: words.reFlyDrawDevConfirm,
              onChanged: (v) => _edit(() => _deviationAccepted = v),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sizeSection(
    AppLocalizations words,
    ReFlightDrawDraft draft,
    Round round,
  ) {
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final ready =
        draft.counted.length >= ReFlightService.minimumGroupSize &&
        draft.unchosen.isEmpty;
    // A group that cannot be filled says so at once; one that is merely short
    // so far only once its pilots are settled.
    final confirmable = draft.needsException && ready;
    final showException = draft.cannotBeFilled || confirmable;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 16,
          runSpacing: 8,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  words.reFlyDrawSizeLabel,
                  style: theme.textTheme.titleMedium,
                ),
                Text(
                  words.reFlyDrawSizeHelp(
                    round.ordinal,
                    draft.recommendedSize,
                    draft.maximumSize,
                  ),
                  style: muted,
                ),
              ],
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton.outlined(
                  key: const ValueKey('draw-size-down'),
                  tooltip: words.reFlyDrawSmaller,
                  onPressed: draft.canShrink && !_creating
                      ? () => _edit(() => draft.size--)
                      : null,
                  icon: const Icon(Icons.remove),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Semantics(
                    liveRegion: true,
                    label: words.reFlyDrawSizeLabel,
                    child: Text(
                      '${draft.size}',
                      key: const ValueKey('draw-size'),
                      style: theme.textTheme.headlineSmall,
                    ),
                  ),
                ),
                IconButton.outlined(
                  key: const ValueKey('draw-size-up'),
                  tooltip: words.reFlyDrawLarger,
                  onPressed: draft.canGrow && !_creating
                      ? () => _edit(() => draft.size++)
                      : null,
                  icon: const Icon(Icons.add),
                ),
              ],
            ),
          ],
        ),
        if (draft.size != draft.recommendedSize && !draft.cannotBeFilled) ...[
          const SizedBox(height: 8),
          Text(
            words.reFlyDrawSizeNote(draft.recommendedSize, draft.size),
            key: const ValueKey('draw-size-note'),
            style: muted,
          ),
        ],
        if (showException) ...[
          const SizedBox(height: 12),
          KeyedSubtree(
            key: _exceptionKey,
            child: _notice(
              key: const ValueKey('draw-exception'),
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    draft.cannotBeFilled
                        ? words.reFlyDrawOverTitle(draft.achievableSize)
                        : draft.hasEmptyPlaces
                        ? words.reFlyDrawShortTitle(
                            draft.counted.length,
                            draft.size,
                          )
                        : words.reFlyDrawSmallTitle(
                            draft.counted.length,
                            draft.recommendedSize,
                          ),
                    style: theme.textTheme.titleSmall,
                  ),
                  if (draft.cannotBeFilled) Text(words.reFlyDrawOverBody),
                  if (confirmable)
                    _confirmation(
                      key: const ValueKey('draw-exception-accept'),
                      value: draft.exceptionConfirmed,
                      label: words.reFlyDrawSmallConfirm(
                        draft.counted.length,
                        draft.hasEmptyPlaces
                            ? draft.size
                            : draft.recommendedSize,
                      ),
                      onChanged: (v) =>
                          _edit(() => draft.exceptionConfirmed = v),
                    ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }

  List<Widget> _pilotSection(
    AppLocalizations words,
    ScoringPageData data,
    ReFlightDrawDraft draft,
    Round round,
  ) {
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final count = draft.counted.length;
    final canDraw = !draft.isFull && draft.candidates.isNotEmpty;
    final query = _search.text.trim();
    return [
      Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 12,
        runSpacing: 4,
        children: [
          Text(words.reFlyDrawListTitle, style: theme.textTheme.titleMedium),
          Semantics(
            liveRegion: true,
            child: Text(
              [
                words.reFlyDrawCount(count, draft.size),
                if (draft.declined > 0)
                  words.reFlyDrawDeclinedCount(draft.declined),
              ].join(' · '),
              key: const ValueKey('refly-count'),
            ),
          ),
        ],
      ),
      const SizedBox(height: 12),
      TextField(
        key: const ValueKey('draw-search'),
        controller: _search,
        enabled: !_creating,
        textInputAction: TextInputAction.search,
        onSubmitted: (_) {
          final first = _matches(
            data,
            draft,
          ).where((m) => _searchNote(words, draft, m) == null).firstOrNull;
          if (first != null) _addBySearch(words, draft, first);
        },
        decoration: InputDecoration(
          border: const OutlineInputBorder(),
          prefixIcon: const Icon(Icons.search),
          labelText: words.reFlyDrawSearchLabel,
          hintText: words.reFlyDrawSearchHint,
          suffixIcon: query.isEmpty
              ? null
              : IconButton(
                  key: const ValueKey('draw-search-clear'),
                  tooltip: MaterialLocalizations.of(context).clearButtonTooltip,
                  onPressed: _search.clear,
                  icon: const Icon(Icons.close),
                ),
        ),
      ),
      if (query.isNotEmpty) _results(words, data, draft, round, query),
      const SizedBox(height: 12),
      Align(
        alignment: AlignmentDirectional.centerStart,
        child: OutlinedButton.icon(
          key: const ValueKey('draw-random'),
          onPressed: canDraw && !_creating
              ? () {
                  Id? picked;
                  _edit(() {
                    picked = draft.addRandom();
                    _redraw = false;
                  });
                  final name = data.base.pilots[picked]?.name;
                  if (name != null) _say(words.reFlyDrawAddedRandom(name));
                }
              : null,
          icon: const Icon(Icons.casino_outlined),
          label: Text(words.reFlyDrawRandom),
        ),
      ),
      const SizedBox(height: 4),
      Text(
        draft.isFull
            ? words.reFlyDrawRandomFull
            : draft.candidates.isEmpty
            ? words.reFlyDrawRandomNone
            : words.reFlyDrawRandomHelp,
        style: muted,
      ),
      const SizedBox(height: 12),
      if (draft.entries.isEmpty)
        _notice(
          key: const ValueKey('draw-empty'),
          Column(
            children: [
              const Icon(Icons.person_search),
              const SizedBox(height: 8),
              Text(
                words.reFlyDrawEmptyTitle,
                style: theme.textTheme.titleSmall,
                textAlign: TextAlign.center,
              ),
              Text(words.reFlyDrawEmptyBody, textAlign: TextAlign.center),
            ],
          ),
        )
      else
        Card.outlined(
          margin: EdgeInsets.zero,
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              for (final (index, entry) in draft.entries.indexed) ...[
                if (index > 0) const Divider(height: 1),
                _entryRow(words, data, draft, entry),
              ],
            ],
          ),
        ),
      if (count < ReFlightService.minimumGroupSize) ...[
        const SizedBox(height: 8),
        Text(
          count == 0 ? words.reFlyDrawMinNone : words.reFlyDrawMinOne,
          key: const ValueKey('draw-minimum'),
          style: muted,
        ),
      ],
    ];
  }

  List<MatrixPilot> _matches(ScoringPageData data, ReFlightDrawDraft draft) {
    final query = _search.text.trim();
    if (query.isEmpty) return const [];
    return [
      for (final pilot in data.base.pilots.values)
        if (draft.pilot(pilot.participationId) != null && pilot.matches(query))
          pilot,
    ].take(6).toList();
  }

  /// Why a search result cannot be added, or null when it can.
  String? _searchNote(
    AppLocalizations words,
    ReFlightDrawDraft draft,
    MatrixPilot pilot,
  ) {
    final id = pilot.participationId;
    if (draft.listed.contains(id)) return words.reFlyDrawListed;
    final block = draft.grantBlock(id);
    if (block != null) {
      return _blockText(words, block, draft.pilot(id)?.reFlightId);
    }
    return draft.isFull ? words.reFlyDrawFull : null;
  }

  String _blockText(AppLocalizations words, String code, Id? reFlightId) =>
      switch (code) {
        'pilot_retired' => words.reFlyDrawRetired,
        'not_flying' => words.reFlyDrawNotFlying,
        'score_locked' => words.reFlyScoreLockedNote,
        'group_locked' || 'round_locked' => words.reFlyNoteLocked,
        // A flight in a re-flight group that waits to be flown.
        'group_not_flown' when reFlightId != null => words.reFlyRowNoteGranted,
        'group_not_flown' => words.reFlyNoteNotFlown,
        'already_re_flown' => words.reFlyRowNoteGranted,
        'draw_in_progress' => words.reFlyDrawOtherDraw,
        mixedReFlightsBlock => words.reFlyDrawMixed,
        _ => words.reFlyDrawCannotGrant,
      };

  void _addBySearch(
    AppLocalizations words,
    ReFlightDrawDraft draft,
    MatrixPilot pilot,
  ) {
    _edit(() => draft.grant(pilot.participationId, DraftSource.search));
    _search.clear();
    _say(words.reFlyDrawAddedSearch(pilot.name));
  }

  String _pilotLine(
    AppLocalizations words,
    ScoringPageData data,
    MatrixPilot pilot,
    String group,
  ) {
    final number = pilot.number;
    return number == null
        ? words.reFlyPilotSub(group)
        : words.reFlyPilotNumberSub(number, group);
  }

  /// The group of the round the pilot's latest flight is in.
  String _groupOf(ReFlightDrawDraft draft, Id id) {
    final group = draft.pilot(id)?.group;
    final round = _round;
    final data = _data;
    if (group == null || round == null || data == null) return '–';
    final reFlight = data.reFlightGroup(round, group);
    return NextStepText.group(reFlight?.sourceGroup ?? group);
  }

  Widget _results(
    AppLocalizations words,
    ScoringPageData data,
    ReFlightDrawDraft draft,
    Round round,
    String query,
  ) {
    final matches = _matches(data, draft);
    final teams = {
      for (final entry in draft.counted)
        entry.participationId: data.base.pilots[entry.participationId]?.teamId,
    };
    return Card.outlined(
      key: const ValueKey('draw-results'),
      margin: const EdgeInsets.only(top: 4),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (matches.isEmpty)
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(words.reFlyDrawNoMatch(query)),
            ),
          for (final pilot in matches)
            () {
              final note = _searchNote(words, draft, pilot);
              final mates = [
                for (final MapEntry(:key, :value) in teams.entries)
                  if (data.gridOptions.showTeams &&
                      pilot.teamId != null &&
                      value == pilot.teamId &&
                      key != pilot.participationId)
                    data.base.pilots[key]!.name,
              ];
              return ListTile(
                key: ValueKey('draw-result-${pilot.name}'),
                enabled: note == null && !_creating,
                leading: data.gridOptions.showTeams
                    ? TeamBadge(marker: data.base.markers.of(pilot.teamId))
                    : null,
                title: Text(pilot.name),
                subtitle: Text(
                  [
                    _pilotLine(
                      words,
                      data,
                      pilot,
                      _groupOf(draft, pilot.participationId),
                    ),
                    if (mates.isNotEmpty)
                      words.reFlyDrawTeammate(mates.join(', ')),
                    ?note,
                  ].join(' · '),
                ),
                onTap: () => _addBySearch(words, draft, pilot),
              );
            }(),
        ],
      ),
    );
  }

  Widget _entryRow(
    AppLocalizations words,
    ScoringPageData data,
    ReFlightDrawDraft draft,
    DraftEntry entry,
  ) {
    final theme = Theme.of(context);
    final id = entry.participationId;
    final pilot = data.base.pilots[id];
    if (pilot == null) return const SizedBox.shrink();
    final declined = !entry.counts;
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final how = switch (entry.source) {
      DraftSource.rowMenu => words.reFlyDrawHowRow,
      DraftSource.search => words.reFlyDrawHowSearch,
      DraftSource.random => words.reFlyDrawHowRandom,
    };
    final number = pilot.number;
    final grantBlock = draft.grantBlock(id);
    final note = declined
        ? words.reFlyDrawNoteDeclined
        : entry.choice == null
        ? words.reFlyDrawNoteChoose
        : null;
    final choices = [
      (ReFlightDrawChoice.granted, words.reFlyGrantedLabel, 'granted'),
      (ReFlightDrawChoice.accepts, words.reFlyDrawAccepts, 'accepts'),
      (ReFlightDrawChoice.declines, words.reFlyDrawDeclines, 'declines'),
    ];
    return Padding(
      key: _rowKeys.putIfAbsent(id, GlobalKey.new),
      padding: const EdgeInsets.fromLTRB(12, 8, 4, 8),
      child: Column(
        key: ValueKey('draw-pilot-${pilot.name}'),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (data.gridOptions.showTeams) ...[
                TeamBadge(marker: data.base.markers.of(pilot.teamId)),
                const SizedBox(width: 10),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      pilot.name,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        decoration: declined
                            ? TextDecoration.lineThrough
                            : null,
                      ),
                    ),
                    Text(
                      [
                        if (number != null) '#$number',
                        words.reFlyDrawOriginal(_groupOf(draft, id)),
                        how,
                      ].join(' · '),
                      style: muted,
                    ),
                  ],
                ),
              ),
              IconButton(
                key: ValueKey('draw-remove-${pilot.name}'),
                tooltip: words.reFlyDrawRemove(pilot.name),
                onPressed: _creating || !draft.canRemove(id)
                    ? null
                    : () {
                        _edit(() => draft.remove(id));
                        _say(words.reFlyDrawRemoved(pilot.name));
                      },
                icon: const Icon(Icons.close),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Semantics(
            container: true,
            explicitChildNodes: true,
            label: words.reFlyDrawChoiceFor(pilot.name),
            child: Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                for (final (choice, label, name) in choices)
                  ChoiceChip(
                    key: ValueKey('draw-choice-${pilot.name}-$name'),
                    label: Text(label),
                    selected: entry.choice == choice,
                    onSelected: !_creating && draft.canChoose(entry, choice)
                        ? (_) => _edit(() => draft.choose(id, choice))
                        : null,
                  ),
              ],
            ),
          ),
          if (note != null) Text(note, style: muted),
          if (!declined && grantBlock != null)
            Text(
              _blockText(words, grantBlock, draft.pilot(id)?.reFlightId),
              style: muted,
            ),
        ],
      ),
    );
  }
}
