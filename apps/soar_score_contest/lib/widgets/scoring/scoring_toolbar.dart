import 'package:material_ui/material_ui.dart';
import 'package:soar_score_core/soar_score_core.dart';

import '../../l10n/app_localizations.dart';
import '../../services/scoring/score_lock_target.dart';
import '../../services/scoring/scoring_controller.dart';
import '../../services/tasks/round_task_text.dart';
import '../../services/workspace/next_step/next_step_text.dart';
import '../../services/scoring/scoring_page_data.dart';
import 'completeness_menu.dart';
import 'group_name.dart';
import 'menu_label.dart';
import 're_flight_row_view.dart';
import 'status_chips.dart';
import '../../services/scoring/re_flight_link.dart';

/// Round and group navigation on the left; on the right the group menu,
/// Score check and one primary action that follows the state of the group.
/// When entry is closed, the reason sits in a strip under the buttons.
class ScoringToolbar extends StatelessWidget {
  const ScoringToolbar({
    super.key,
    required this.controller,
    required this.onOpen,
    required this.onSaveAll,
    required this.onMarkAll,
    required this.onGroupHistory,
    required this.onReFlyGroup,
    required this.onCancelReFlight,
    required this.onLock,
  });

  final ScoringController controller;

  /// Asks the page to move to a round and group; the page handles unsaved
  /// edits before it calls the controller.
  final void Function(int round, int group) onOpen;
  final VoidCallback onSaveAll;

  /// Marks every valid waiting pilot entry of the group official.
  final VoidCallback onMarkAll;

  /// Opens the history of every row in the group.
  final VoidCallback onGroupHistory;

  /// Starts a re-flight of the whole group.
  final VoidCallback onReFlyGroup;

  /// Cancels the re-flight of the open re-flight group.
  final ValueChanged<ReFlight> onCancelReFlight;

  /// Asks to lock or unlock a group or a round, after the director confirms.
  final ValueChanged<ScoreLockTarget> onLock;

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    final data = controller.data!;
    final rounds = data.rounds;
    final round = controller.currentRound;
    final groups = round == null ? const <int>[] : data.groupNumbers(round);
    final roundIndex = rounds.indexWhere((r) => r.ordinal == controller.round);
    final groupIndex = groups.indexOf(controller.group);
    final dirty = controller.dirtyCount;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final block = controller.block;
    final rows = controller.rows;
    final reFlyBlock = round == null
        ? null
        : data.reFlyBlock(round, controller.group);
    final reFlyNote = switch (reFlyBlock) {
      null => null,
      ReFlyBlock.contestCompleted => words.reFlyNoteCompleted,
      ReFlyBlock.administrationLocked => words.reFlyNoteAdminLocked,
      ReFlyBlock.locked => words.reFlyNoteLocked,
      ReFlyBlock.notFlown => words.reFlyNoteNotFlown,
      ReFlyBlock.allReFlown => words.reFlyNoteAllReFlown,
      ReFlyBlock.scoresLocked => words.reFlyNoteScoresLocked,
    };
    final groupLock = controller.groupLockTarget;
    final roundLock = controller.roundLockTarget;
    final groupLockBlocked = controller.groupLockBlocked;
    final roundLockBlocked = controller.roundLockBlocked;
    String? lockNote(LockBlock? why) => switch (why) {
      null => null,
      LockBlock.administrationLocked => words.scoreLockNoteAdmin,
      LockBlock.unsavedRows => words.scoreLockNoteUnsavedRows,
      LockBlock.unsavedRow => words.scoreLockNoteUnsavedRow,
    };
    String groupName(Round r, int g) => scoringGroupName(words, data, r, g);
    final reGroup = round == null
        ? null
        : data.reFlightGroup(round, controller.group);
    final cancelBlock = reGroup == null ? null : data.cancelBlock(reGroup);

    Widget step(IconData icon, String tip, VoidCallback? onTap, String key) =>
        IconButton(
          key: ValueKey(key),
          icon: Icon(icon),
          tooltip: tip,
          onPressed: onTap,
          style: IconButton.styleFrom(minimumSize: const Size(48, 48)),
        );

    void toRound(int index) => onOpen(rounds[index].ordinal, 1);
    void toGroup(int index) => onOpen(controller.round, groups[index]);

    final roundNav = Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        step(
          Icons.first_page,
          words.scoreToolbarFirstRound,
          roundIndex > 0 ? () => toRound(0) : null,
          'round-first',
        ),
        step(
          Icons.chevron_left,
          words.scoreToolbarPrevRound,
          roundIndex > 0 ? () => toRound(roundIndex - 1) : null,
          'round-previous',
        ),
        KeyedSubtree(
          key: const ValueKey('round-picker'),
          child: CompletenessMenu(
            title: words.scoreToolbarRoundTitle(
              controller.round,
              rounds.length,
            ),
            trailing: switch (data.taskOfRound(controller.round)) {
              _ when !data.usesTasks => null,
              null => words.scorePickerNoTask,
              final task => taskTitle(words, task),
            },
            completeness: round == null
                ? data.roundCompleteness(rounds.first)
                : data.roundCompleteness(round),
            selected: controller.round,
            choices: [
              for (final r in rounds)
                PickerChoice(
                  value: r.ordinal,
                  label: [
                    words.scoreToolbarRoundChoice(r.ordinal),
                    if (data.usesTasks)
                      switch (data.taskOfRound(r.ordinal)) {
                        null => words.scorePickerNoTask,
                        final task => taskTitle(words, task),
                      },
                  ].join(' · '),
                  sub: !data.usesTasks
                      ? words.scoreToolbarGroups(r.groupCount)
                      : data.taskOfRound(r.ordinal) == null
                      ? words.scorePickerNoTaskNote
                      : [
                          words.scoreToolbarGroups(r.groupCount),
                          if (data.canChangeTask(r.ordinal))
                            words.scorePickerCanChange,
                        ].join(' · '),
                  completeness: data.roundCompleteness(r),
                ),
            ],
            onSelected: (ordinal) => onOpen(ordinal, 1),
          ),
        ),
        step(
          Icons.chevron_right,
          words.scoreToolbarNextRound,
          roundIndex >= 0 && roundIndex < rounds.length - 1
              ? () => toRound(roundIndex + 1)
              : null,
          'round-next',
        ),
        step(
          Icons.last_page,
          words.scoreToolbarLastRound,
          roundIndex >= 0 && roundIndex < rounds.length - 1
              ? () => toRound(rounds.length - 1)
              : null,
          'round-last',
        ),
      ],
    );

    final groupNav = Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        step(
          Icons.first_page,
          words.scoreToolbarFirstGroup,
          groupIndex > 0 ? () => toGroup(0) : null,
          'group-first',
        ),
        step(
          Icons.chevron_left,
          words.scoreToolbarPrevGroup,
          groupIndex > 0 ? () => toGroup(groupIndex - 1) : null,
          'group-previous',
        ),
        KeyedSubtree(
          key: const ValueKey('group-picker'),
          child: CompletenessMenu(
            title: round == null
                ? words.scoreToolbarGroupChoice('')
                : data.reFlightGroup(round, controller.group) == null
                ? words.scoreToolbarGroupTitle(
                    NextStepText.group(controller.group),
                    round.groupCount,
                  )
                : words.scoreToolbarGroupChoice(
                    groupName(round, controller.group),
                  ),
            trailing: words.scoreToolbarPilots(rows.length),
            completeness: round == null
                ? data.roundCompleteness(rounds.first)
                : data.groupCompleteness(round, controller.group),
            selected: controller.group,
            choices: [
              if (round != null)
                for (final g in groups)
                  PickerChoice(
                    value: g,
                    label: words.scoreToolbarGroupChoice(groupName(round, g)),
                    sub: words.scoreToolbarPilots(data.rowsOf(round, g).length),
                    completeness: data.groupCompleteness(round, g),
                    nested: data.reFlightGroup(round, g) != null,
                    chip: switch (data.reFlightGroup(round, g)) {
                      null => null,
                      final reFlight => ReFlightStatusChip(
                        status: reFlight.status,
                        dense: true,
                      ),
                    },
                  ),
            ],
            onSelected: (g) => onOpen(controller.round, g),
          ),
        ),
        step(
          Icons.chevron_right,
          words.scoreToolbarNextGroup,
          groupIndex >= 0 && groupIndex < groups.length - 1
              ? () => toGroup(groupIndex + 1)
              : null,
          'group-next',
        ),
        step(
          Icons.last_page,
          words.scoreToolbarLastGroup,
          groupIndex >= 0 && groupIndex < groups.length - 1
              ? () => toGroup(groups.length - 1)
              : null,
          'group-last',
        ),
      ],
    );

    // One primary action per state: Save N rows, else Lock… (not built), and
    // a disabled Save with the reason when entry is closed.
    final String primaryLabel;
    final IconData primaryIcon;
    final VoidCallback? primaryTap;
    final savingCount = controller.savingCount;
    final saving = savingCount > 0;
    if (saving) {
      primaryLabel = words.scoreSavingRows(savingCount);
      primaryIcon = Icons.save;
      primaryTap = null;
    } else if (block != null) {
      primaryLabel = words.scoreToolbarSave;
      primaryIcon = Icons.save;
      primaryTap = null;
    } else if (dirty > 0) {
      primaryLabel = words.scoreToolbarSaveRows(dirty);
      primaryIcon = Icons.save;
      primaryTap = onSaveAll;
    } else {
      primaryLabel = words.scoreToolbarLock;
      primaryIcon = Icons.lock_outline;
      primaryTap = groupLock == null || groupLockBlocked != null
          ? null
          : () => onLock(groupLock);
    }
    final lockHint = block == null && dirty == 0;

    Widget pill({
      required Key key,
      required IconData icon,
      required String label,
      required VoidCallback? onTap,
      bool filled = false,
      bool busy = false,
    }) {
      final leading = busy
          ? const SizedBox.square(
              dimension: 18,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : Icon(icon, size: 20);
      final style = ButtonStyle(
        minimumSize: const WidgetStatePropertyAll(Size(0, 48)),
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        ),
      );
      return filled
          ? FilledButton.icon(
              key: key,
              onPressed: onTap,
              icon: leading,
              label: Text(label),
              style: style,
            )
          : OutlinedButton.icon(
              key: key,
              onPressed: onTap,
              icon: leading,
              label: Text(label),
              style: style,
            );
    }

    final actions = Wrap(
      spacing: 8,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        PopupMenuButton<String>(
          key: const ValueKey('group-more'),
          tooltip: words.scoreToolbarMoreTooltip,
          icon: const Icon(Icons.more_vert),
          onSelected: (value) {
            if (value == 'focus-order') controller.toggleFocusOrder();
            if (value == 'group-history') onGroupHistory();
            if (value == 'refly-group') onReFlyGroup();
            if (value == 'cancel-reflight') onCancelReFlight(reGroup!);
            if (value == 'lock-group') onLock(groupLock!);
            if (value == 'lock-round') onLock(roundLock!);
          },
          itemBuilder: (context) => [
            CheckedPopupMenuItem<String>(
              key: const ValueKey('show-focus-order'),
              value: 'focus-order',
              checked: controller.showFocusOrder,
              child: Text(words.scoreToolbarShowFocusOrder),
            ),
            PopupMenuItem<String>(
              key: const ValueKey('menu-group-history'),
              value: 'group-history',
              child: Text(words.scoreToolbarGroupHistory),
            ),
            const PopupMenuDivider(),
            PopupMenuItem<String>(
              key: const ValueKey('menu-lock-group'),
              value: 'lock-group',
              enabled: groupLock != null && groupLockBlocked == null,
              child: MenuLabel(
                label: groupLock?.locks ?? true
                    ? words.scoreLockMenuGroup
                    : words.scoreUnlockMenuGroup,
                note: lockNote(groupLockBlocked),
                noteKey: const ValueKey('menu-lock-group-note'),
                locked: groupLockBlocked != null,
              ),
            ),
            PopupMenuItem<String>(
              key: const ValueKey('menu-lock-round'),
              value: 'lock-round',
              enabled: roundLock != null && roundLockBlocked == null,
              child: MenuLabel(
                label: roundLock?.locks ?? true
                    ? words.scoreLockMenuRound
                    : words.scoreUnlockMenuRound,
                note: lockNote(roundLockBlocked),
                noteKey: const ValueKey('menu-lock-round-note'),
                locked: roundLockBlocked != null,
              ),
            ),
            const PopupMenuDivider(),
            PopupMenuItem<String>(
              key: const ValueKey('menu-refly-group'),
              value: 'refly-group',
              enabled: round != null && reFlyBlock == null,
              child: MenuLabel(
                label: words.reFlyGroupMenu,
                note: reFlyNote,
                noteKey: const ValueKey('menu-refly-note'),
                locked:
                    reFlyBlock == ReFlyBlock.locked ||
                    reFlyBlock == ReFlyBlock.scoresLocked,
              ),
            ),
            if (reGroup != null)
              PopupMenuItem<String>(
                key: const ValueKey('menu-cancel-reflight'),
                value: 'cancel-reflight',
                enabled: cancelBlock == null,
                child: MenuLabel(
                  label: words.reFlyCancelMenu,
                  note: cancelReFlightNote(words, cancelBlock),
                  noteKey: const ValueKey('menu-cancel-reflight-note'),
                  locked:
                      cancelBlock == CancelReFlightBlock.locked ||
                      cancelBlock == CancelReFlightBlock.scoreLocked,
                ),
              ),
          ],
        ),
        if (controller.waitingCount > 0)
          Tooltip(
            message: controller.markAllRows.isEmpty
                ? words.scoreMarkAllNoneValid
                : '',
            child: pill(
              key: const ValueKey('score-mark-all-official'),
              icon: Icons.verified_outlined,
              label: words.scoreMarkAllOfficial,
              onTap: block == null && controller.markAllRows.isNotEmpty
                  ? onMarkAll
                  : null,
              busy: saving,
            ),
          ),
        pill(
          key: const ValueKey('score-check'),
          icon: Icons.fact_check_outlined,
          label: words.scoreToolbarScoreCheck,
          onTap:
              rows.isEmpty ||
                  (round != null &&
                      !data.entryOfGroup(round, controller.group).takesScores)
              ? null
              : controller.runCheck,
        ),
        Tooltip(
          message: lockHint ? words.scoreLockToolbarHint : '',
          child: pill(
            key: const ValueKey('score-save-all'),
            icon: primaryIcon,
            label: primaryLabel,
            onTap: primaryTap,
            filled: true,
            busy: saving,
          ),
        ),
      ],
    );

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          LayoutBuilder(
            builder: (context, box) {
              final nav = Wrap(
                spacing: 16,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [roundNav, groupNav],
              );
              // Navigation on the left, actions on the right.
              if (box.maxWidth < 760) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    nav,
                    const SizedBox(height: 8),
                    Align(alignment: Alignment.centerRight, child: actions),
                  ],
                );
              }
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: nav),
                  const SizedBox(width: 16),
                  actions,
                ],
              );
            },
          ),
          if (saving)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: LinearProgressIndicator(
                key: const ValueKey('score-saving-progress'),
                semanticsLabel: words.scoreSavingRows(savingCount),
              ),
            ),
          if (block != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Container(
                key: const ValueKey('score-reason'),
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
                decoration: BoxDecoration(
                  color: scheme.surfaceContainer,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Icon(Icons.lock_outline, color: scheme.onSurfaceVariant),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        block.message,
                        style: theme.textTheme.bodyMedium,
                      ),
                    ),
                    if (block == EntryBlock.roundLocked && roundLock != null)
                      TextButton(
                        key: const ValueKey('score-unlock-round'),
                        onPressed: () => onLock(roundLock),
                        child: Text(words.scoreUnlockMenuRound),
                      )
                    else if (block == EntryBlock.groupLocked &&
                        groupLock != null)
                      TextButton(
                        key: const ValueKey('score-unlock-group'),
                        onPressed: () => onLock(groupLock),
                        child: Text(words.scoreUnlockMenuGroup),
                      ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
