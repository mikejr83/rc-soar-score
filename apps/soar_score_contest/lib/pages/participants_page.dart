import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:soar_score_api/soar_score_api.dart';
import 'package:soar_score_core/soar_score_core.dart';

import '../api_client_provider.dart';
import '../auth/auth_session_inherited.dart';
import '../l10n/app_localizations.dart';
import '../local_ui_store_provider.dart';
import '../router.dart';
import '../services/participants/directory_updates.dart';
import '../services/pilot_import/pilot_import.dart';
import '../ui_account_provider.dart';
import '../widgets/api_error_text.dart';
import '../widgets/master_detail.dart';
import '../widgets/page_states/page_states.dart';
import '../widgets/pilot_import/pilot_import_dialog.dart';
import '../widgets/participant_detail_pane.dart';
import '../widgets/participant_list_pane.dart';
import '../widgets/participants/directory_source.dart';
import '../widgets/sync/reload_on_sync.dart';

/// A participant whose directory entry has newer details, with the entry.
class _DirectoryUpdate {
  _DirectoryUpdate(this.profile, this.match);

  final ParticipantProfile profile;
  final DirectoryMatchDto match;
}

/// The director's reusable participant list and detail (system scope,
/// `plan/ui/contest-administration/participant-data.md`).
///
/// Wide windows show the list beside the selected participant's detail;
/// narrow ones show the list, then the detail with a way back. Edit opens
/// the editor; Delete asks for confirmation and shows the server's reason
/// when a participant cannot be removed. Adding is the shell rail's action.
class ParticipantsPage extends StatefulWidget {
  const ParticipantsPage({super.key, this.directory});

  /// The directory update checks to use, or null for the one the tree
  /// provides; tests pass a fake here.
  final DirectoryUpdates? directory;

  @override
  State<ParticipantsPage> createState() => _ParticipantsPageState();
}

class _ParticipantsPageState extends State<ParticipantsPage> {
  Future<List<ParticipantProfile>>? _participants;
  String _search = '';
  Id? _selectedId;
  bool _showDetail = false;
  List<_DirectoryUpdate> _updates = [];
  bool _rateLimited = false;
  Future<void>? _checking;
  Object? _checkedFor;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _participants ??= _load();
  }

  DirectoryUpdates? get _directory =>
      widget.directory ?? directoryUpdatesOf(context);

  Future<List<ParticipantProfile>> _load() {
    final client = apiClientOf(context);
    if (client == null) {
      return Future.error(StateError('No API client is available.'));
    }
    return client.participants().then(_sorted);
  }

  /// The API lists profiles in creation order; the list shows them by last
  /// name, then first name, ignoring case.
  static List<ParticipantProfile> _sorted(List<ParticipantProfile> profiles) =>
      [...profiles]..sort((a, b) {
        final byLast = a.lastName.toLowerCase().compareTo(
          b.lastName.toLowerCase(),
        );
        return byLast != 0
            ? byLast
            : a.firstName.toLowerCase().compareTo(b.firstName.toLowerCase());
      });

  void _reload() {
    final participants = _load();
    setState(() {
      _participants = participants;
      _updates = [];
      _rateLimited = false;
      _checking = null;
      _checkedFor = null;
    });
  }

  Future<void> _importPilots(PilotImportSource source) async {
    final changed = await importPilots(context, source: source);
    if (changed && mounted) {
      _reload();
    }
  }

  /// The pilot imports this build offers: GliderScore on native only, CSV
  /// wherever a pilot import store is.
  Set<PilotImportSource> get _importSources =>
      PilotImportStore.current?.sources ?? const {};

  List<Widget> _importButtons() {
    final l10n = AppLocalizations.of(context);
    return [
      if (_importSources.contains(PilotImportSource.gliderScore))
        TextButton.icon(
          key: const ValueKey('import-pilots'),
          onPressed: () => _importPilots(PilotImportSource.gliderScore),
          icon: const Icon(Icons.file_upload_outlined, size: 18),
          label: Text(l10n.pilotImportButton),
        ),
      if (_importSources.contains(PilotImportSource.csv))
        TextButton.icon(
          key: const ValueKey('import-pilots-csv'),
          onPressed: () => _importPilots(PilotImportSource.csv),
          icon: const Icon(Icons.table_chart_outlined, size: 18),
          label: Text(l10n.pilotImportCsvButton),
        ),
    ];
  }

  /// [body] with the import actions above it, where this build has any.
  Widget _withImport(Widget body) {
    if (_importSources.isEmpty) return body;
    return Column(
      children: [
        Align(
          alignment: Alignment.centerRight,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
            child: Wrap(spacing: 8, children: _importButtons()),
          ),
        ),
        Expanded(child: body),
      ],
    );
  }

  /// The id values of the participants this device knows to be directory
  /// matches, once per load; empty when there is no store.
  Future<Set<String>?> _remoteIds() async {
    final l10nStore = localUiStoreOf(context);
    final accountId = uiAccountIdOf(context);
    return DirectoryUpdates.remoteProfileIds(l10nStore, accountId);
  }

  /// Checks every known-Remote profile against the directory after the list
  /// loads, quietly updating the banner when it settles.
  Future<void> _directoryCheckAll(List<ParticipantProfile> profiles) async {
    final directory = _directory;
    if (directory == null) return;
    if (!mounted) return;
    _checking = () async {
      final collected = <_DirectoryUpdate>[];
      var rateLimited = false;
      for (final profile in profiles) {
        if (await directory.entryIdForProfile(profile.id) == null) continue;
        final result = await directory.check(profile);
        if (!mounted) return;
        if (result is DirectoryCheckResultUpdated) {
          collected.add(_DirectoryUpdate(profile, result.match));
        } else if (result is DirectoryCheckResultRateLimited) {
          rateLimited = true;
        }
      }
      if (!mounted) return;
      setState(() {
        _updates = collected;
        _rateLimited = rateLimited;
        _checking = null;
      });
    }();
    await _checking;
  }

  /// One detail-pane refresh: checks the profile and folds the result into
  /// the banner state (or a snackbar for a rate limit or failure).
  Future<void> _directoryCheckOne(ParticipantProfile profile) async {
    final directory = _directory;
    if (directory == null) return;
    final result = await directory.check(profile);
    if (!mounted) return;
    if (result is DirectoryCheckResultUpdated) {
      final kept = [
        for (final u in _updates)
          if (u.profile.id != profile.id) u,
      ];
      setState(() {
        _updates = [...kept, _DirectoryUpdate(profile, result.match)];
      });
    } else if (result is DirectoryCheckResultRateLimited) {
      setState(() => _rateLimited = true);
      _snackbar(AppLocalizations.of(context).searchDirectoryRateLimited);
    } else if (result is DirectoryCheckResultUnavailable) {
      _snackbar(apiErrorText(result.error));
    }
  }

  void _snackbar(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _applyUpdate(_DirectoryUpdate update) async {
    final directory = _directory;
    if (directory == null) return;
    final linked = await directory.entryIdForProfile(update.profile.id) != null;
    try {
      await directory.apply(update.profile, update.match, linked: linked);
    } on Object catch (error) {
      _snackbar(apiErrorText(error));
      return;
    }
    if (!mounted) return;
    setState(() {
      _updates = [
        for (final u in _updates)
          if (u.profile.id != update.profile.id) u,
      ];
    });
    _reload();
  }

  /// The banner over the list when directory checks found newer details.
  Widget? _directoryBanner() {
    if (_updates.isEmpty) return null;
    final l10n = AppLocalizations.of(context);
    final actions = [
      for (final update in _updates)
        PageBannerAction(
          l10n.directoryUsePilotDetailsOf(
            '${update.profile.firstName} ${update.profile.lastName}',
          ),
          () => _applyUpdate(update),
          key: ValueKey('directory-update-${update.profile.id.value}'),
        ),
    ];
    final text = _rateLimited ? l10n.searchDirectoryRateLimited : '';
    return PageBanner(
      key: const ValueKey('directory-update-banner'),
      kind: PageBannerKind.info,
      icon: Icons.public_outlined,
      title: l10n.directoryUpdateBannerTitle,
      text: text,
      actions: actions,
    );
  }

  Future<void> _delete(ParticipantProfile profile) async {
    final l10n = AppLocalizations.of(context);
    final name = '${profile.firstName} ${profile.lastName}';
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.participantsDeleteTitle),
        content: Text(l10n.participantsDeleteContent(name)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.participantsDeleteCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.participantsDeleteConfirm),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) {
      return;
    }
    final messenger = ScaffoldMessenger.of(context);
    try {
      await apiClientOf(context)!.deleteParticipant(profile.id);
      if (mounted) {
        setState(() {
          _selectedId = null;
          _showDetail = false;
        });
        _reload();
      }
    } on Object catch (error) {
      messenger.showSnackBar(SnackBar(content: Text(apiErrorText(error))));
    }
  }

  @override
  Widget build(BuildContext context) =>
      ReloadOnSync.account(onSynced: _reload, child: _content(context));

  Widget _content(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return FutureBuilder<List<ParticipantProfile>>(
      future: _participants,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return loadFailedView(
            snapshot.error!,
            title: l10n.participantsLoadFailed,
            onRetry: _reload,
          );
        }
        final all = snapshot.data;
        if (all == null) {
          return PageStateView.loading(label: l10n.participantsLoading);
        }
        if (all.isEmpty) {
          return _withImport(
            PageStateView.empty(
              title: l10n.participantsEmpty,
              body: _importSources.contains(PilotImportSource.csv)
                  ? l10n.participantsEmptyImportHint
                  : null,
            ),
          );
        }
        final hasDirectory =
            (authSessionOf(context)?.isSignedIn ?? false) &&
            publicationClientOf(context) != null;
        final directory = _directory;
        return FutureBuilder<Set<String>?>(
          future: hasDirectory ? _remoteIds() : Future.value(null),
          builder: (context, labels) {
            // The first participant is selected until one is chosen (or when
            // the chosen one is gone).
            final selected = all.firstWhere(
              (profile) => profile.id == _selectedId,
              orElse: () => all.first,
            );
            if (directory != null &&
                _checking == null &&
                !identical(_checkedFor, all)) {
              _checkedFor = all;
              _directoryCheckAll(all);
            }
            final banner = _directoryBanner();
            final masterDetail = MasterDetail(
              showDetail: _showDetail,
              list: (context, wide) => ParticipantListPane(
                participants: all,
                search: _search,
                onSearch: (value) => setState(() => _search = value),
                selectedId: selected.id,
                highlight: wide,
                remoteIds: labels.data,
                onSelect: (profile) => setState(() {
                  _selectedId = profile.id;
                  _showDetail = true;
                }),
              ),
              detail: (context, wide) => ParticipantDetailPane(
                profile: selected,
                onBack: wide ? null : () => setState(() => _showDetail = false),
                onEdit: () => context.go(participantPath(selected.id.value)),
                onRefresh: directory == null
                    ? null
                    : () => _directoryCheckOne(selected),
                refreshTooltip: directory == null
                    ? null
                    : l10n.participantsRefreshDetailsTooltip(
                        '${selected.firstName} ${selected.lastName}',
                      ),
                onDelete: () => _delete(selected),
              ),
            );
            final body = banner == null
                ? masterDetail
                : Column(
                    children: [
                      banner,
                      Expanded(child: masterDetail),
                    ],
                  );
            return _withImport(body);
          },
        );
      },
    );
  }
}
