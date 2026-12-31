import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:soar_score_api/soar_score_api.dart';
import 'package:soar_score_core/soar_score_core.dart';

import '../../l10n/app_localizations.dart';
import '../../api_client_provider.dart';
import '../../router.dart';
import '../../services/configuration/config_phase.dart';
import '../../services/configuration/configuration_data.dart';
import '../../services/configuration/configuration_draft.dart';
import '../../services/configuration/configuration_values.dart';
import '../../services/configuration/draw_readiness.dart';
import '../../services/configuration/readiness_summary.dart';
import '../../services/configuration/section_id.dart';
import '../../services/configuration/section_status.dart';
import '../../services/configuration/setting_catalog.dart';
import '../../widgets/api_error_text.dart';
import '../../widgets/configuration/config_banner.dart';
import '../../widgets/configuration/config_save_bar.dart';
import '../../widgets/configuration/configuration_sections.dart';
import '../../widgets/configuration/field_registry.dart';
import '../../widgets/configuration/matrix_readiness_panel.dart';
import '../../widgets/configuration/save_confirm_dialog.dart';
import '../../widgets/configuration/section_nav.dart';
import '../../widgets/page_states/page_states.dart';
import '../../widgets/unsaved_changes_guard.dart';
import '../../widgets/sync/reload_on_sync.dart';

/// The configuration of one contest (`plan/ui/contest-administration/
/// contest-workspace.md`): the contest details and every option in sections
/// on one scrolling page, with a save bar that appears while there are
/// unsaved changes. Saving never draws a matrix.
class ContestConfigurationPage extends StatefulWidget {
  const ContestConfigurationPage({
    super.key,
    required this.contestId,
    this.guard,
  });

  final String contestId;

  /// Lets the router ask this page before it is left with unsaved changes.
  final UnsavedChangesGuard? guard;

  @override
  State<ContestConfigurationPage> createState() =>
      _ContestConfigurationPageState();
}

class _ContestConfigurationPageState extends State<ContestConfigurationPage> {
  /// The width from which the section list sits beside the page.
  static const _wideFrom = 900.0;

  /// How far below the top a section starts when it counts as the current one.
  static const _currentThreshold = 140.0;

  Future<ConfigurationData>? _loading;
  ConfigurationData? _data;
  ConfigurationDraft? _draft;
  bool _jumping = false;
  bool _saving = false;
  String? _saveError;

  final _registry = FieldRegistry();
  final _scrollKey = GlobalKey();
  final _scroll = ScrollController();
  final Map<SectionId, GlobalKey> _sectionKeys = {
    for (final id in SectionId.values) id: GlobalKey(),
  };
  SectionId _current = SectionId.details;

  /// The sections of this contest: a discipline scored without landings has
  /// no landing table section.
  List<SectionId> get _sections => [
    for (final id in SectionId.values)
      if (id != SectionId.landing || (_data?.usesLandingTable ?? true)) id,
  ];

  @override
  void initState() {
    super.initState();
    widget.guard?.attach(
      _confirmLeave,
      hasChanges: () => (_draft?.dirty ?? false) && _data?.readOnly != true,
    );
    _scroll.addListener(_followScroll);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _loading ??= _load();
  }

  @override
  void dispose() {
    widget.guard?.detach(_confirmLeave);
    _scroll.dispose();
    _registry.dispose();
    super.dispose();
  }

  Future<ConfigurationData> _load() async {
    final client = apiClientOf(context);
    if (client == null) {
      throw StateError('No API client is available.');
    }
    final Id id;
    try {
      id = Id.parse(widget.contestId);
    } on ArgumentError {
      throw StateError('"${widget.contestId}" is not an id.');
    }
    final data = await ConfigurationData.load(client, id);
    _show(data);
    return data;
  }

  /// Shows [data], with a fresh draft; [keep] are values to put back on it.
  void _show(ConfigurationData data, {Map<String, Object?> keep = const {}}) {
    _data = data;
    final revision = data.configuration;
    if (revision == null) {
      _draft = null;
      return;
    }
    final draft = ConfigurationDraft.fromSaved(
      contest: data.contest,
      revision: revision,
      catalog: SettingCatalog.forProfile(
        data.profile,
        l10n: AppLocalizations.of(context),
      ),
      phase: data.phase,
      lastDrawnRound: data.matrix?.lastRound,
    );
    _draft = draft..setAll(keep);
  }

  void _retry() {
    final loading = _load();
    setState(() {
      _loading = loading;
      _saveError = null;
    });
  }

  Future<bool> _confirmLeave() async {
    final draft = _draft;
    if (draft == null || !draft.dirty || _data?.readOnly == true) {
      return true;
    }
    final closing = UnsavedChangesGuard.closingApp;
    final leave = await showDialog<bool>(
      context: context,
      builder: (context) {
        final l10n = AppLocalizations.of(context);
        return AlertDialog(
          icon: const Icon(Icons.edit_note),
          title: Text(
            closing ? UnsavedChangesGuard.closeTitle : l10n.configLeaveTitle,
          ),
          content: Text(
            l10n.configLeaveBody(
              draft.changes.length,
              draft.changes.length == 1 ? 'change' : 'changes',
              ReadinessSummary.lowerList(_changedSections(draft)),
              closing ? l10n.configActionClosing : l10n.configActionLeaving,
            ),
          ),
          actions: [
            TextButton(
              autofocus: true,
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(l10n.configKeepEditing),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: Theme.of(context).colorScheme.error,
                foregroundColor: Theme.of(context).colorScheme.onError,
              ),
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(
                closing
                    ? l10n.configCloseAndDiscard
                    : l10n.configDiscardAndLeave,
              ),
            ),
          ],
        );
      },
    );
    return leave ?? false;
  }

  List<String> _changedSections(ConfigurationDraft draft) => [
    for (final id in SectionId.values)
      if (draft.changes.any((c) => c.def.section == id)) id.title,
  ];

  void _changed() => setState(() => _saveError = null);

  void _discard() {
    setState(() {
      _draft!.discard();
      _saveError = null;
    });
    _message(AppLocalizations.of(context).configChangesDiscarded);
  }

  void _message(String text) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));

  Future<void> _save() async {
    final data = _data!;
    final draft = _draft!;
    final client = apiClientOf(context);
    if (client == null || _saving || draft.errors.isNotEmpty || !draft.dirty) {
      return;
    }
    if ((draft.matrixChanges.isNotEmpty || draft.recalcChanges.isNotEmpty) &&
        !await _confirmSave(draft, data)) {
      return;
    }
    if (!mounted) {
      return;
    }
    setState(() {
      _saving = true;
      _saveError = null;
    });
    var current = data;
    String? recalculationWarning;
    final mine = {for (final c in draft.changes) c.def.key: draft[c.def.key]};
    try {
      if (draft.detailsChanged) {
        final contest = await client.updateContest(
          data.contest.id,
          ConfigurationValues.toUpdate(draft, data.contest),
        );
        current = current.withContest(contest);
      }
      if (draft.configurationChanged) {
        final revision = data.configuration!;
        final toSave = ConfigurationValues.toSave(draft, revision);
        final saved = await client.saveConfiguration(
          data.contest.id,
          SaveConfigurationRequest(
            baseRevisionNumber: revision.revisionNumber,
            disciplineProfileId: revision.disciplineProfileId,
            landingTableId: toSave.landingTableId,
            config: toSave.config,
          ),
        );
        current = current.withSaved(saved);
        recalculationWarning = saved.recalculationWarning;
      }
      if (!mounted) {
        return;
      }
      setState(() {
        _saving = false;
        _show(current);
      });
      final l10n = AppLocalizations.of(context);
      _message(
        draft.configurationChanged
            ? l10n.configSavedRevision(
                current.configuration!.revisionNumber,
                recalculationWarning == null ? '' : ' $recalculationWarning.',
              )
            : l10n.configDetailsSaved,
      );
    } on ApiHttpError catch (error) {
      if (!mounted) {
        return;
      }
      if (error.statusCode == 409) {
        await _reloadAfterConflict(client, mine);
      } else {
        setState(() {
          _saving = false;
          _saveError = apiErrorText(error);
          _show(current, keep: mine);
        });
      }
    } on Object catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        _saving = false;
        _saveError = apiErrorText(error);
        _show(current, keep: mine);
      });
    }
  }

  /// Removes the tasks stored for rounds that can't have one, and nothing
  /// else: the director's unsaved changes stay unsaved.
  Future<void> _removeTasksBeyondLimit() async {
    final data = _data!;
    final client = apiClientOf(context);
    if (client == null || _saving || data.readOnly) {
      return;
    }
    final revision = data.configuration!;
    final mine = {
      for (final c in _draft!.changes) c.def.key: _draft![c.def.key],
    };
    setState(() {
      _saving = true;
      _saveError = null;
    });
    try {
      final saved = await client.saveConfiguration(
        data.contest.id,
        SaveConfigurationRequest(
          baseRevisionNumber: revision.revisionNumber,
          disciplineProfileId: revision.disciplineProfileId,
          landingTableId: revision.landingTableId,
          config: data.configWithinTaskLimit,
        ),
      );
      if (!mounted) {
        return;
      }
      setState(() {
        _saving = false;
        _show(data.withSaved(saved), keep: mine);
      });
      _message(
        AppLocalizations.of(context)
            .configSavedRevision(saved.revision.revisionNumber, ''),
      );
    } on Object catch (error) {
      if (!mounted) {
        return;
      }
      if (error is ApiHttpError && error.statusCode == 409) {
        await _reloadAfterConflict(client, mine);
        return;
      }
      setState(() => _saving = false);
      _message(apiErrorText(error));
    }
  }

  Future<bool> _confirmSave(ConfigurationDraft draft, ConfigurationData data) =>
      showDialog<bool>(
        context: context,
        builder: (context) => SaveConfirmDialog(
          draft: draft,
          matrixRevision: data.matrix?.revisionNumber,
        ),
      ).then((confirmed) => confirmed ?? false);

  /// Another device saved first: show the latest version, keep the director's
  /// own edits on top of it and say so.
  Future<void> _reloadAfterConflict(
    ApiClient client,
    Map<String, Object?> mine,
  ) async {
    try {
      final fresh = await ConfigurationData.load(client, _data!.contest.id);
      if (!mounted) {
        return;
      }
      setState(() {
        _saving = false;
        _show(fresh, keep: mine);
      });
      await showDialog<void>(
        context: context,
        builder: (context) {
          final l10n = AppLocalizations.of(context);
          final revision = fresh.configuration?.revisionNumber;
          return AlertDialog(
            icon: const Icon(Icons.sync),
            title: Text(l10n.configUpdatedTitle),
            content: Text(
              revision == null
                  ? l10n.configUpdatedText
                  : l10n.configUpdatedRevision(revision),
            ),
            actions: [
              FilledButton(
                autofocus: true,
                onPressed: () => Navigator.of(context).pop(),
                child: Text(l10n.commonOk),
              ),
            ],
          );
        },
      );
    } on Object catch (error) {
      if (mounted) {
        setState(() {
          _saving = false;
          _saveError = apiErrorText(error);
        });
      }
    }
  }

  void _jump(SectionId id) {
    final context = _sectionKeys[id]?.currentContext;
    if (context == null) {
      return;
    }
    setState(() => _current = id);
    _jumping = true;
    Scrollable.ensureVisible(
      context,
      alignment: 0,
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOut,
    ).whenComplete(() {
      _jumping = false;
      _followScroll();
    });
  }

  /// Marks the section whose top has passed the top of the page as current.
  void _followScroll() {
    if (_jumping) {
      return;
    }

    final viewport = _scrollKey.currentContext?.findRenderObject();
    if (viewport is! RenderBox || !viewport.hasSize || !_scroll.hasClients) {
      return;
    }
    final top = viewport.localToGlobal(Offset.zero).dy;
    var current = _sections.first;
    for (final id in _sections) {
      final box = _sectionKeys[id]?.currentContext?.findRenderObject();
      if (box is RenderBox &&
          box.attached &&
          box.localToGlobal(Offset.zero).dy - top <= _currentThreshold) {
        current = id;
      }
    }
    if (_scroll.position.pixels >= _scroll.position.maxScrollExtent - 4) {
      current = _sections.last;
    }
    if (current != _current) {
      setState(() => _current = current);
    }
  }

  void _fix(BlockerFix fix) => context.go(switch (fix) {
    BlockerFix.configuration => contestConfigurationPath(widget.contestId),
    BlockerFix.workspace => contestWorkspacePath(widget.contestId),
    BlockerFix.participants => contestParticipantsPath(widget.contestId),
  });

  void _goToMatrix() => context.go(contestMatrixPath(widget.contestId));

  @override
  Widget build(BuildContext context) => ReloadOnSync.contest(
    contestId: widget.contestId,
    onSynced: () {
      if (!(_draft?.dirty ?? false) && !_saving) _retry();
    },
    child: _loaded(context),
  );

  Widget _loaded(BuildContext context) => FutureBuilder<ConfigurationData>(
    future: _loading,
    builder: (context, snapshot) {
      final l10n = AppLocalizations.of(context);
      if (snapshot.hasError) {
        return loadFailedView(
          snapshot.error!,
          title: l10n.configLoadFailed,
          onRetry: _retry,
        );
      }
      final data = _data;
      if (data == null) {
        return PageStateView.loading(label: l10n.configLoading);
      }
      return _page(context, data, _draft);
    },
  );

  Widget _page(
    BuildContext context,
    ConfigurationData data,
    ConfigurationDraft? draft,
  ) {
    final editable = !data.readOnly && !_saving;
    final showBar = draft != null && !data.readOnly && (draft.dirty || _saving);
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.keyS, control: true): () {
          if (showBar) _save();
        },
        const SingleActivator(LogicalKeyboardKey.keyS, meta: true): () {
          if (showBar) _save();
        },
      },
      child: Focus(
        autofocus: false,
        child: Column(
          children: [
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final wide = constraints.maxWidth >= _wideFrom;
                  return wide
                      ? _wideBody(context, data, draft, editable)
                      : _narrowBody(context, data, draft, editable);
                },
              ),
            ),
            if (showBar)
              ConfigSaveBar(
                draft: draft,
                saving: _saving,
                saveError: _saveError,
                onSave: _save,
                onDiscard: _discard,
                onShowError: _registry.reveal,
              ),
          ],
        ),
      ),
    );
  }

  Map<SectionId, SectionStatus> _statuses(
    ConfigurationData data,
    ConfigurationDraft draft,
  ) {
    final completed = data.phase == ConfigPhase.completed;
    return {
      for (final id in _sections)
        id: SectionStatus.of(
          id,
          draft,
          // The Participants section is marked read-only only when the contest
          // is completed, not while it is merely admin-locked.
          readOnly: switch (id) {
            SectionId.participants => completed,
            SectionId.scoringAccess || SectionId.adminLock => false,
            _ => data.readOnly,
          },
        ),
    };
  }

  Widget _wideBody(
    BuildContext context,
    ConfigurationData data,
    ConfigurationDraft? draft,
    bool editable,
  ) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      SizedBox(
        width: 256,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 24, 8, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (draft != null)
                Expanded(
                  child: SingleChildScrollView(
                    child: SectionNav(
                      layout: SectionNavLayout.list,
                      sections: _sections,
                      statuses: _statuses(data, draft),
                      current: _current,
                      onSelect: _jump,
                    ),
                  ),
                ),
              MatrixReadinessPanel(
                summary: ReadinessSummary.of(
                  data,
                  draft,
                  AppLocalizations.of(context),
                ),
                onFix: _fix,
                onGoToMatrix: _goToMatrix,
              ),
            ],
          ),
        ),
      ),
      Expanded(child: _content(context, data, draft, editable, inline: false)),
    ],
  );

  Widget _narrowBody(
    BuildContext context,
    ConfigurationData data,
    ConfigurationDraft? draft,
    bool editable,
  ) => Column(
    children: [
      if (draft != null)
        DecoratedBox(
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            border: Border(
              bottom: BorderSide(
                color: Theme.of(context).colorScheme.outlineVariant,
              ),
            ),
          ),
          child: SectionNav(
            layout: SectionNavLayout.chips,
            sections: _sections,
            statuses: _statuses(data, draft),
            current: _current,
            onSelect: _jump,
          ),
        ),
      Expanded(child: _content(context, data, draft, editable, inline: true)),
    ],
  );

  Widget _content(
    BuildContext context,
    ConfigurationData data,
    ConfigurationDraft? draft,
    bool editable, {
    required bool inline,
  }) {
    return SingleChildScrollView(
      key: _scrollKey,
      controller: _scroll,
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 48),
      child: Align(
        alignment: Alignment.topLeft,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 800),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final banner in _banners(data)) ...[
                const SizedBox(height: 20),
                banner,
              ],
              const SizedBox(height: 20),
              if (draft != null)
                Opacity(
                  opacity: _saving ? 0.6 : 1,
                  child: IgnorePointer(
                    ignoring: _saving,
                    child: ConfigurationSections(
                      data: data,
                      sections: _sections,
                      draft: draft,
                      registry: _registry,
                      sectionKeys: _sectionKeys,
                      editable: editable,
                      inlineReadiness: inline,
                      onChanged: _changed,
                      onFix: _fix,
                      onOpenLandings: () => context.go(landingsPath),
                      onOpenParticipants: () =>
                          context.go(contestParticipantsPath(widget.contestId)),
                      onGoToMatrix: _goToMatrix,
                      onRemoveTasksBeyondLimit: _removeTasksBeyondLimit,
                      onOpenWorkspace: () =>
                          context.go(contestWorkspacePath(widget.contestId)),
                    ),
                  ),
                )
              else if (inline)
                MatrixReadinessPanel(
                  summary: ReadinessSummary.of(
                    data,
                    null,
                    AppLocalizations.of(context),
                  ),
                  onFix: _fix,
                  onGoToMatrix: _goToMatrix,
                ),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _banners(ConfigurationData data) {
    final l10n = AppLocalizations.of(context);
    final contest = data.contest;
    return [
      if (contest.adminLock == AdminLock.locked)
        ConfigBanner(
          icon: Icons.lock_outline,
          title: l10n.configAdminLockedTitle,
          body: l10n.configAdminLockedBody,
          actionLabel: l10n.configGoToWorkspace,
          onAction: () => context.go(contestWorkspacePath(widget.contestId)),
        )
      else if (data.phase == ConfigPhase.completed)
        ConfigBanner(
          icon: Icons.flag_outlined,
          title: l10n.configCompletedTitle,
          body: l10n.configCompletedBody,
        ),
      if (data.configuration == null)
        ConfigBanner(
          icon: Icons.info_outline,
          info: true,
          title: l10n.configNotSavedTitle,
          body: l10n.configNotSavedBody,
        ),
      if (data.phase.isRunning && !data.readOnly)
        ConfigBanner(
          icon: Icons.play_circle_outline,
          title: l10n.configScoringStartedTitle,
          body: l10n.configScoringStartedBody,
        ),
    ];
  }
}
