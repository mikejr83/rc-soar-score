import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soar_score_core/soar_score_core.dart';

import '../../l10n/app_localizations.dart';
import '../../services/competition_import/competition_import.dart';
import '../contest_status_chip.dart';

/// One note about a competition: something the import adjusts or assumes.
typedef CompetitionNote = ({IconData icon, String title, String text});

/// The words of the competition import: names, reasons and notes.
abstract final class CompetitionImportTexts {
  /// The name of the competition, or its class when it has none.
  static String name(RestorePlan plan) => switch (plan.contest.name) {
    final name? when name.isNotEmpty => name,
    _ => plan.contest.sourceClass,
  };

  static String date(BuildContext context, RestorePlan plan) =>
      plan.contest.startDate == null
      ? AppLocalizations.of(context).importWizardNoDate
      : _day(AppLocalizations.of(context), plan.contest.startDate!);

  /// The date an earlier import stored, written like the other dates.
  static String earlierDate(AppLocalizations l10n, String? stored) =>
      switch (DateTime.tryParse(stored ?? '')) {
        final date? => _day(l10n, date),
        null => stored ?? l10n.importWizardNoDate,
      };

  // With the year: a GliderScore file holds the competitions of many.
  static String _day(AppLocalizations l10n, DateTime date) =>
      DateFormat.yMMMd(l10n.localeName).format(date);

  /// The state the contest ends in, in words.
  static String state(AppLocalizations l10n, RestoreFinalState state) =>
      ContestStatusChip.label(l10n, switch (state) {
        RestoreFinalState.ready => LifecycleState.ready,
        RestoreFinalState.running => LifecycleState.running,
        RestoreFinalState.completed => LifecycleState.completed,
      });

  /// What was changed in Soar Score since the import, as parts of a sentence.
  static List<String> changes(AppLocalizations l10n, ContestChanges changes) =>
      [
        if (changes.scoresEntered > 0)
          l10n.importWizardChangeScores(changes.scoresEntered),
        if (changes.participantsChanged) l10n.importWizardChangeParticipants,
        if (changes.drawChanged) l10n.importWizardChangeDraw,
        if (changes.configurationChanged) l10n.importWizardChangeSettings,
      ];

  /// Why a competition cannot be imported at all.
  static String reason(
    AppLocalizations l10n,
    RestorePlan plan,
  ) => switch (plan.reason) {
    ContestImportReason.classNotSupportedYet ||
    RestoreReason.classNotSupported ||
    DrawImportReason.classNotSupported =>
      l10n.competitionImportReasonClassNotSupportedYet,
    ContestImportReason.classOutOfScope =>
      l10n.competitionImportReasonClassOutOfScope,
    ContestImportReason.classUnknown =>
      l10n.competitionImportReasonClassUnknown,
    ContestImportReason.configMissing =>
      l10n.competitionImportReasonConfigMissing,
    ContestImportReason.dateMissing => l10n.competitionImportReasonDateMissing,
    ContestImportReason.configInvalid =>
      l10n.competitionImportReasonConfigInvalid,
    ContestImportReason.noParticipants =>
      l10n.competitionImportReasonNoParticipants,
    DrawImportReason.scoresUnavailable => l10n.competitionImportReasonNoScores,
    DrawImportReason.creditMoved => l10n.competitionImportReasonMoved,
    RestoreReason.reflightNotWholeGroup =>
      l10n.competitionImportReasonReflights,
    RestoreReason.flightNotRepresentable => l10n.competitionImportReasonFlights(
      plan.reasonDetail ?? '',
    ),
    DrawImportReason.taskRangesOverlap ||
    DrawImportReason.taskRangesGapped ||
    DrawImportReason.duplicateFlight ||
    DrawImportReason.reflightWithoutOriginal ||
    DrawImportReason.pilotWithoutParticipation ||
    DrawImportReason.noDraw ||
    DrawImportReason.keyMissing => l10n.competitionImportReasonRounds,
    _ => l10n.competitionImportReasonOther,
  };

  /// Why the contest an earlier import made cannot be replaced.
  static String refusal(
    AppLocalizations l10n,
    String? code,
    String contestName,
  ) => switch (code) {
    RestoreRefusal.contestSynced => l10n.importWizardRefusedSynced(contestName),
    RestoreRefusal.resultsPublished => l10n.importWizardRefusedPublished(
      contestName,
    ),
    RestoreRefusal.needsConfirmation => l10n.competitionImportRefuseConfirm,
    RestoreRefusal.notRestorable => l10n.competitionImportRefuseNotRestorable,
    _ => l10n.competitionImportFailOther,
  };

  /// Why a restore failed, and that nothing of the competition was kept.
  static String failure(AppLocalizations l10n, CompetitionRestoreFailed r) =>
      switch (r.code) {
        RestoreFailure.comparisonFailed => l10n.importWizardLeadComparison(
          r.mismatchCount,
        ),
        RestoreFailure.noAccount => _kept(
          l10n,
          l10n.competitionImportFailNoAccount,
        ),
        RestoreFailure.notImportable => _kept(
          l10n,
          l10n.competitionImportFailNotImportable,
        ),
        RestoreFailure.profileUnavailable => _kept(
          l10n,
          l10n.competitionImportFailProfileUnavailable,
        ),
        RestoreFailure.configInvalid => _kept(
          l10n,
          l10n.competitionImportFailConfigInvalid,
        ),
        RestoreFailure.profileMissing => _kept(
          l10n,
          l10n.competitionImportFailProfileMissing,
        ),
        RestoreFailure.drawParticipantMissing => _kept(
          l10n,
          l10n.competitionImportFailDrawParticipant(r.detail ?? ''),
        ),
        _ => l10n.competitionImportFailOther,
      };

  static String _kept(AppLocalizations l10n, String reason) =>
      '$reason ${l10n.importWizardNothingKept}';

  /// The notes about [plan]: what the import adjusts, assumes or adds.
  static List<CompetitionNote> notes(AppLocalizations l10n, RestorePlan plan) {
    final draft = plan.contest;
    bool has(String code) => draft.warnings.any((w) => w.code == code);
    int count(String code) => plan.warnings.where((w) => w.code == code).length;
    final retired = count(RestoreWarning.retirementInferred);
    final restarts = count(RestoreWarning.motorRestartKept);
    final partly = count(RestoreWarning.roundPartlyFlown);
    final zeros = count(RestoreWarning.allZeroFlight);
    final landings = count(RestoreWarning.landingUnresolved);
    final other = adjustments(l10n, plan).length;
    return [
      if (has(ContestImportWarning.workingTimeAssumed))
        (
          icon: Icons.timer_outlined,
          title: l10n.importWizardNoteWorkingTime,
          text: l10n.competitionImportWarningWorkingTime,
        ),
      if (has(ContestImportWarning.dropsDifferFromRules))
        (
          icon: Icons.rule,
          title: l10n.importWizardNoteDrops,
          text: l10n.competitionImportWarningDrops,
        ),
      if (has(ContestImportWarning.teamNamesGenerated))
        (
          icon: Icons.groups_outlined,
          title: l10n.importWizardNoteTeams,
          text: l10n.competitionImportWarningTeamNames,
        ),
      if (retired > 0)
        (
          icon: Icons.person_off_outlined,
          title: l10n.importWizardNoteRetired,
          text: l10n.competitionImportWarningRetirement(retired),
        ),
      if (plan.reflights.isNotEmpty)
        (
          icon: Icons.replay,
          title: l10n.importWizardNoteReflights,
          text: l10n.competitionImportWarningReflights(plan.reflights.length),
        ),
      if (restarts > 0)
        (
          icon: Icons.restart_alt,
          title: l10n.importWizardNoteRestarts,
          text: l10n.competitionImportWarningRestart(restarts),
        ),
      if (partly > 0)
        (
          icon: Icons.timelapse,
          title: l10n.importWizardNotePartly,
          text: l10n.competitionImportWarningUnflown(partly),
        ),
      if (zeros > 0)
        (
          icon: Icons.exposure_zero,
          title: l10n.importWizardNoteZeros,
          text: l10n.competitionImportWarningZero(zeros),
        ),
      if (landings > 0)
        (
          icon: Icons.flight_land,
          title: l10n.importWizardNoteLanding,
          text: l10n.competitionImportWarningLanding(landings),
        ),
      if (other > 0)
        (
          icon: Icons.tune,
          title: l10n.importWizardNoteOther,
          text: l10n.importWizardNoteOtherBody(other),
        ),
    ];
  }

  /// Every other setting of [plan] the import adjusted, one sentence each.
  static List<String> adjustments(AppLocalizations l10n, RestorePlan plan) =>
      {for (final w in plan.contest.warnings) ?_adjustment(l10n, w)}.toList();

  static String? _adjustment(
    AppLocalizations l10n,
    ContestImportWarning w,
  ) => switch (w.code) {
    // Said by a note of their own, or by the pilots left out.
    ContestImportWarning.workingTimeAssumed ||
    ContestImportWarning.dropsDifferFromRules ||
    ContestImportWarning.teamNamesGenerated ||
    ContestImportWarning.retiredKeptActive ||
    ContestImportWarning.landingTableNotImported ||
    ContestImportWarning.participantPilotMissing ||
    ContestImportWarning.participantPilotUnusable ||
    ContestImportWarning.participantTestPilot ||
    ContestImportWarning.duplicateParticipation => null,
    ContestImportWarning.nameMissing => l10n.importWizardAdjustName,
    ContestImportWarning.prelimNotImported => l10n.importWizardAdjustPrelim,
    ContestImportWarning.scoresLockedNotImported => l10n.importWizardAdjustLock,
    ContestImportWarning.dropsDiscarded => l10n.importWizardAdjustDrops,
    ContestImportWarning.dropInvalid => l10n.importWizardAdjustDropInvalid,
    ContestImportWarning.teamPilotCountDefaulted =>
      l10n.importWizardAdjustTeamCount,
    ContestImportWarning.teamIgnored => l10n.importWizardAdjustTeamIgnored,
    ContestImportWarning.omitFromTeamScoreDropped =>
      l10n.importWizardAdjustOmitTeam,
    ContestImportWarning.rolesPresentFlagOff => l10n.importWizardAdjustRolesOff,
    ContestImportWarning.roleComposite => l10n.importWizardAdjustRoleComposite,
    ContestImportWarning.roleUnknown => l10n.importWizardAdjustRoleUnknown,
    ContestImportWarning.roleConflictIsPilot =>
      l10n.importWizardAdjustRoleConflict,
    ContestImportWarning.startNumberDuplicate =>
      l10n.importWizardAdjustStartNumber,
    ContestImportWarning.modelsDisabledDropped => l10n.importWizardAdjustModels,
    ContestImportWarning.classesDisabledDropped =>
      l10n.importWizardAdjustClasses,
    ContestImportWarning.lanesCountKept => l10n.importWizardAdjustLanes,
    ContestImportWarning.motorRestartUnset =>
      l10n.importWizardAdjustMotorRestart,
    ContestImportWarning.settingOutOfRange => l10n.importWizardAdjustOutOfRange(
      w.detail ?? '?',
    ),
    ContestImportWarning.settingRounded => l10n.importWizardAdjustRounded(
      w.detail ?? '?',
    ),
    _ => l10n.importWizardAdjustOther(w.code),
  };

  /// `Ann, Ben and 4 more` for a long list.
  static String names(AppLocalizations l10n, List<String> names) =>
      names.length <= 6
      ? names.join(', ')
      : l10n.importWizardNamesMore(names.take(5).join(', '), names.length - 5);
}

/// The groups the competitions of a file are listed in.
enum CompetitionGroup {
  /// Becomes a new contest, or asks whether it is an earlier one.
  ready,

  /// An earlier import made a contest of it.
  before,

  /// Cannot be imported at all.
  cannot;

  static CompetitionGroup of(CompetitionImportController c, RestorePlan plan) =>
      !plan.isImportable
      ? cannot
      : c.targetOf(plan.sourceCompNo)?.kind == RestoreTargetKind.same
      ? before
      : ready;
}
