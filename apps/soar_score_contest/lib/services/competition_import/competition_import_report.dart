import 'package:soar_score_core/soar_score_core.dart';

import 'competition_import.dart';

/// What became of one competition of an import.
enum CompetitionOutcome { imported, replaced, unchanged, refused, failed }

/// One competition of the import summary.
class CompetitionReport {
  const CompetitionReport({
    required this.plan,
    required this.outcome,
    this.target,
    this.restored,
    this.failure,
    this.refusalCode,
    this.added = const [],
    this.updated = const [],
    this.leftOut = const [],
    this.unusable = 0,
  });

  final RestorePlan plan;
  final CompetitionOutcome outcome;

  /// The contest an earlier import made, for a competition that replaced it,
  /// left it as it was or could not replace it.
  final RestoreTarget? target;

  /// What was written, for an imported or replaced competition.
  final CompetitionRestored? restored;
  final CompetitionRestoreFailed? failure;

  /// A [RestoreRefusal] code, for a refused competition.
  final String? refusalCode;

  /// The names of this competition's pilots the import added and updated.
  final List<String> added;
  final List<String> updated;

  /// The names of its pilots the director left out.
  final List<String> leftOut;

  /// Its participants the file gives no usable pilot for, test pilots
  /// included.
  final int unusable;
}

/// The final report of a [CompetitionImportController]: each competition with
/// its outcome, and the totals.
class CompetitionImportReport {
  const CompetitionImportReport._({
    required this.competitions,
    required this.dropped,
    required this.skipped,
    required this.participantsAdded,
    required this.participantsUpdated,
    required this.participantsLeftOut,
  });

  /// Reads what [c] did; only meaningful once it is done.
  factory CompetitionImportReport.of(CompetitionImportController c) {
    final review = c.pilots.review;
    final outcome = c.pilots.outcome;
    final names = {
      for (final p in review?.draft.pilots ?? const <PilotDraft>[])
        if (p.sourcePilotNo != null)
          p.sourcePilotNo!: '${p.firstName} ${p.lastName}'.trim(),
    };
    final addedIds = {for (final p in outcome?.added ?? const []) p.id};
    final updatedIds = {for (final p in outcome?.updated ?? const []) p.id};
    final added = <int>{};
    final updated = <int>{};
    for (final s in c.pilots.applied) {
      final number = s.match.draft.sourcePilotNo;
      if (number == null) continue;
      switch (s.choice) {
        case PilotImportChoice.add:
          if (addedIds.contains(s.newProfileId)) added.add(number);
        case PilotImportChoice.update:
          final target = s.targetProfileId ?? s.match.candidateIds.firstOrNull;
          if (updatedIds.contains(target)) updated.add(number);
        case PilotImportChoice.skip:
          break;
      }
    }

    List<String> named(RestorePlan plan, bool Function(int number) where) => [
      for (final p in plan.contest.participants)
        if (where(p.sourcePilotNo))
          names[p.sourcePilotNo] ?? '${p.sourcePilotNo}',
    ];

    CompetitionReport report(RestoreImportResult result) {
      final plan = c.planOf(result.sourceCompNo)!;
      final target = c.replacedBy(result.sourceCompNo);
      return switch (result) {
        CompetitionRestored() => CompetitionReport(
          plan: plan,
          outcome: result.updated
              ? CompetitionOutcome.replaced
              : CompetitionOutcome.imported,
          target: target,
          restored: result,
          added: named(plan, added.contains),
          updated: named(plan, updated.contains),
          leftOut: named(plan, result.skippedParticipants.contains),
          unusable: plan.contest.skippedParticipants.length,
        ),
        CompetitionUnchanged() => CompetitionReport(
          plan: plan,
          outcome: CompetitionOutcome.unchanged,
          target: target,
        ),
        CompetitionRefused(:final code) => CompetitionReport(
          plan: plan,
          outcome: CompetitionOutcome.refused,
          target: target,
          refusalCode: code,
        ),
        CompetitionRestoreFailed() => CompetitionReport(
          plan: plan,
          outcome: CompetitionOutcome.failed,
          target: target,
          failure: result,
        ),
      };
    }

    final draft = review?.draft;
    return CompetitionImportReport._(
      competitions: [
        for (final result in c.results) report(result),
        for (final plan in c.refusedInFile)
          CompetitionReport(
            plan: plan,
            outcome: CompetitionOutcome.refused,
            target: c.replacedBy(plan.sourceCompNo),
            refusalCode: c.refusalOf(plan.sourceCompNo),
          ),
      ],
      dropped: c.droppedPlans,
      skipped: [
        for (final plan in c.listed)
          if (!plan.isImportable) plan,
      ],
      participantsAdded: outcome?.added.length ?? 0,
      participantsUpdated: outcome?.updated.length ?? 0,
      participantsLeftOut:
          (outcome?.skipped ?? 0) +
          (draft?.excludedTestUsers ?? 0) +
          (draft?.skipped.length ?? 0),
    );
  }

  /// The competitions the import tried, then the refused ones of the file
  /// that could not be chosen.
  final List<CompetitionReport> competitions;

  /// Chosen competitions that were not imported because a pilot they need was
  /// skipped.
  final List<RestorePlan> dropped;

  /// The competitions of the file that cannot be imported at all.
  final List<RestorePlan> skipped;

  final int participantsAdded;
  final int participantsUpdated;

  /// Pilots skipped in the review, test pilots and unusable rows.
  final int participantsLeftOut;

  int count(CompetitionOutcome outcome) =>
      competitions.where((c) => c.outcome == outcome).length;

  /// Contests written: imported or replaced.
  int get written =>
      count(CompetitionOutcome.imported) + count(CompetitionOutcome.replaced);

  /// Scored flights the import restored.
  int get flights =>
      competitions.fold(0, (sum, c) => sum + (c.restored?.flightCount ?? 0));

  /// Contests written as Completed.
  int get completed => competitions
      .where((c) => c.restored?.finalState == RestoreFinalState.completed)
      .length;
}
