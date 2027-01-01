import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../contest_draft_provider.dart';
import '../l10n/app_localizations.dart';
import '../router.dart';
import '../services/gliderscore_import/import_wizard_status.dart';
import '../services/scoring/scoring_place.dart';
import '../services/tasks/round_task_text.dart';
import 'gliderscore_import/import_status_label.dart';
import 'new_contest/draft_status_label.dart';

/// The slim header at the top of the shell's content pane: a back arrow
/// below the main page (the participant pages have none; their root crumb
/// is the way back), a root
/// crumb (`Contests` or `Participants`) that returns to that page,
/// the selected contest's name in the contest scope, and plain-text crumbs
/// for deeper segments (go_router provides browser-history back on web).
///
/// In the New Contest wizard the crumbs read `Contests > New contest` and
/// the trailing end shows whether the draft is saved. The GliderScore import
/// wizards read `Contests > Import from GliderScore` (or `Participants >
/// Import pilots from GliderScore`), and the trailing end says that nothing is
/// written yet, that the import writes, or when it finished.
///
/// A centred page title names the selected page (with the contest's name
/// beneath it in the contest scope).
///
/// It spans the content pane only, leaving the rail full height and as much
/// vertical space as possible for the routed page.
class ShellHeader extends StatelessWidget {
  const ShellHeader({super.key, required this.path, this.contestName});

  final String path;

  /// The selected contest's name, once loaded; a generic word is shown until
  /// then.
  final String? contestName;

  static const double height = 64;

  /// Trailing segment standing for the `New` crumb.
  static const String _newSegment = 'new';

  /// Trailing segment standing for the `Edit` crumb.
  static const String _editSegment = 'edit';

  /// The least room each side of the title keeps.
  static const double _minSide = 72;

  /// Trailing segment standing for the `New contest` crumb.
  static const String _newContestSegment = 'new-contest';

  /// Trailing segments standing for the two GliderScore import crumbs.
  static const String _importSegment = 'import-competitions';
  static const String _pilotImportSegment = 'import-pilots';

  /// The text of a trailing [segment]: a page the rail names, one of the
  /// editor crumbs, else the segment capitalized.
  static String _label(AppLocalizations l10n, String segment) =>
      switch (segment) {
        _newSegment => l10n.shellCrumbNew,
        _editSegment => l10n.shellCrumbEdit,
        _newContestSegment => l10n.shellCrumbNewContest,
        _importSegment => l10n.importWizardTitle,
        _pilotImportSegment => l10n.pilotImportTitle,
        'workspace' => l10n.shellNavWorkspace,
        'configuration' => l10n.shellNavConfiguration,
        'participants' => l10n.shellNavParticipants,
        'matrix' => l10n.shellNavMatrix,
        'scoring' => l10n.shellNavScoring,
        're-flight' => l10n.shellCrumbReFlight,
        'reports' => l10n.shellNavReports,
        'publication' => l10n.shellNavPublication,
        'activity' => l10n.shellNavActivity,
        'sync' => l10n.shellNavSync,
        'settings' => l10n.shellNavSettings,
        _ =>
          segment.length > 1
              ? segment[0].toUpperCase() + segment.substring(1)
              : segment,
      };

  /// Whether [path] is the participant list or a page below it.
  static bool _isParticipants(String path) =>
      path == participantsPath || path.startsWith('$participantsPath/');

  /// The path, breadcrumb key suffix and label of the stub page (`Roles`,
  /// `Landings`, `Settings`) that [path] is, else `null`.
  static (String, String, String Function(AppLocalizations))? _stubRoot(
    String path,
  ) {
    if (path == landingsPath || path.startsWith('$landingsPath/')) {
      return (landingsPath, 'landings', (l10n) => l10n.shellNavLandings);
    }
    if (path == accountSyncPath) {
      return (
        accountSyncPath,
        'account-sync',
        (l10n) => l10n.shellNavAccountSync,
      );
    }
    if (path == settingsPath) {
      return (settingsPath, 'settings', (l10n) => l10n.shellNavSettings);
    }
    return path == rolesPath
        ? (rolesPath, 'roles', (l10n) => l10n.shellNavRoles)
        : null;
  }

  /// Path segments to show as plain crumbs after the root crumb (and the
  /// contest name in the contest scope). Participant ids are not shown;
  /// the editor reads `New` or `Edit`.
  static List<String> _trailingSegments(String path, String? contestId) {
    final String rest;
    if (_isParticipants(path)) {
      if (path == participantsPath) {
        return const [];
      }
      return [
        path == newParticipantPath
            ? _newSegment
            : path == pilotImportPath
            ? _pilotImportSegment
            : _editSegment,
      ];
    } else if (_stubRoot(path) != null) {
      return path == newLandingPath ? const [_newSegment] : const [];
    } else if (path == newContestPath) {
      return const [_newContestSegment];
    } else if (path == competitionImportPath) {
      return const [_importSegment];
    } else if (contestId != null) {
      rest = path.substring('$contestsPath/$contestId'.length);
    } else if (path.startsWith('$homePath/')) {
      rest = path.substring(homePath.length);
    } else {
      return const [];
    }
    return rest.split('/').where((segment) => segment.isNotEmpty).toList();
  }

  @override
  Widget build(BuildContext context) =>
      path == competitionImportPath || path == pilotImportPath
      ? ListenableBuilder(
          listenable: ImportWizardStatus.current,
          builder: (context, _) => _header(
            context,
            trailingStatus: const ImportStatusLabel(),
            // A finished import is left with Finish.
            rootIsLink:
                ImportWizardStatus.current.phase != ImportWizardPhase.finished,
          ),
        )
      : ListenableBuilder(
          listenable: ScoringPlace.current,
          builder: (context, _) => _header(
            context,
            place: path.endsWith('/scoring')
                ? ScoringPlace.current.value
                : null,
          ),
        );

  /// From this width the crumb of a round names its task; below it only the
  /// task's letter.
  static const double _fullTaskMin = 1140;

  static String _placeText(
    AppLocalizations l10n,
    ScoringPlace place, {
    required bool full,
  }) => [
    l10n.scoreCrumbRound(place.round),
    switch (place.task) {
      null => l10n.scorePickerNoTask,
      final task => full ? taskTitle(l10n, task) : task.letter,
    },
    place.groupName,
  ].join(' · ');

  Widget _header(
    BuildContext context, {
    Widget? trailingStatus,
    bool rootIsLink = true,
    ScoringPlace? place,
  }) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final contestFallback = l10n.shellContestFallback;
    final participants = _isParticipants(path);
    final stub = _stubRoot(path);
    final rootPath = participants ? participantsPath : stub?.$1 ?? homePath;
    final rootLabel = participants
        ? l10n.shellNavParticipants
        : stub?.$3(l10n) ?? l10n.shellNavContests;
    final rootKey = participants
        ? 'breadcrumb-participants'
        : stub != null
        ? 'breadcrumb-${stub.$2}'
        : 'breadcrumb-contests';
    final isRoot = path == rootPath;
    final contestId = contestIdFor(path);
    final draftStore = path == newContestPath
        ? contestDraftStoreOf(context)
        : null;
    final crumbStyle = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final separator = Icon(
      Icons.chevron_right,
      size: 18,
      color: theme.colorScheme.onSurfaceVariant,
    );

    final trailing = _trailingSegments(path, contestId);
    // The title names the selected page: the deepest segment, else the
    // contest's page or the root page itself.
    final title = trailing.isNotEmpty
        ? _label(l10n, trailing.last)
        : contestId != null
        ? l10n.shellNavWorkspace
        : rootLabel;
    final crumbs = trailing.isEmpty
        ? const <String>[]
        : trailing.sublist(0, trailing.length - 1);

    return SizedBox(
      height: height,
      child: Padding(
        padding: const EdgeInsetsDirectional.only(start: 8, end: 16),
        child: LayoutBuilder(
          builder: (context, constraints) => Row(
            children: [
              Expanded(
                child: Row(
                  children: [
                    Flexible(
                      child: !rootIsLink
                          ? Padding(
                              key: ValueKey(rootKey),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                              ),
                              child: Text(
                                rootLabel,
                                style: crumbStyle,
                                overflow: TextOverflow.ellipsis,
                              ),
                            )
                          : TextButton(
                              key: ValueKey(rootKey),
                              onPressed: isRoot
                                  ? null
                                  : () => GoRouter.of(context).go(rootPath),
                              child: Text(
                                rootLabel,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                    ),
                    if (contestId != null) ...[
                      separator,
                      Flexible(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          child: Text(
                            contestName ?? contestFallback,
                            key: const ValueKey('contest-title'),
                            style: crumbStyle,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                    ],
                    for (final segment in crumbs) ...[
                      separator,
                      Flexible(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          child: Text(
                            _label(l10n, segment),
                            style: crumbStyle,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                    ],
                    if (place != null) ...[
                      separator,
                      Flexible(
                        flex: 3,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          child: Text(
                            _placeText(
                              l10n,
                              place,
                              full: constraints.maxWidth >= _fullTaskMin,
                            ),
                            key: const ValueKey('breadcrumb-place'),
                            style: crumbStyle,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              // A long title gives way before the way back does.
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: math.max(0, constraints.maxWidth - 2 * _minSide),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      title,
                      key: const ValueKey('page-title'),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleLarge,
                    ),
                    if (contestId != null)
                      Text(
                        contestName ?? contestFallback,
                        key: const ValueKey('page-subtitle'),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                  ],
                ),
              ),
              Expanded(
                child: Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: draftStore == null
                      ? trailingStatus
                      : DraftStatusLabel(store: draftStore),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
