import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../../../services/scoring/score_entry_area.dart';
import '../../../services/scoring/task_change.dart';
import '../../../services/tasks/round_task_text.dart';
import '../../page_states/page_banner.dart';

/// Says that the round's task changed while its scores were being entered, and
/// lists the unsaved times that were cleared so they can be entered again.
class TaskChangeBanner extends StatelessWidget {
  const TaskChangeBanner({
    super.key,
    required this.change,
    required this.onEnter,
    required this.onClose,
  });

  final TaskChange change;

  /// Opens the row of the first pilot whose times were cleared.
  final ValueChanged<ClearedAttempts> onEnter;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    String? name(ScoreEntryArea? area) =>
        area is AttemptsEntryArea ? taskTitle(words, area.task) : null;
    final now = name(change.now);
    final was = name(change.was);
    final cleared = change.cleared;
    final text = now == null
        ? words.scoreTaskChangedToNone(change.round, was ?? '–')
        : was == null
        ? words.scoreTaskChangedFromNone(change.round, now)
        : words.scoreTaskChanged(change.round, now, was);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: PageBanner(
        key: const ValueKey('score-task-changed'),
        kind: PageBannerKind.status,
        shape: PageBannerShape.card,
        icon: Icons.sync_problem,
        text: text,
        actions: [
          if (cleared.isNotEmpty && now != null)
            PageBannerAction(
              words.scoreTaskChangedEnter(cleared.first.pilot),
              () => onEnter(cleared.first),
              emphasis: PageBannerEmphasis.filled,
              key: const ValueKey('score-task-changed-enter'),
            ),
          PageBannerAction(
            words.commonClose,
            onClose,
            key: const ValueKey('score-task-changed-close'),
          ),
        ],
        child: cleared.isEmpty
            ? null
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(words.scoreTaskChangedCleared),
                  for (final pilot in cleared)
                    Text(
                      words.scoreTaskChangedRow(
                        pilot.pilot,
                        pilot.times.join(' · '),
                      ),
                    ),
                ],
              ),
      ),
    );
  }
}
