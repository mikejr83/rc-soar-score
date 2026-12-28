import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:soar_score_api/soar_score_api.dart' show ApiClient;
import 'package:soar_score_core/soar_score_core.dart';

import '../pilot_import/pilot_import.dart';

/// Where imported competitions are written. The native build has it; the web
/// build holds no local data and has none.
///
/// It is also the [PilotImportStore] of the pilots the chosen competitions
/// use, so one review serves both.
abstract class CompetitionImportStore implements PilotImportStore {
  /// The store of this build, or `null` when it has none. A test swaps in
  /// its own.
  static CompetitionImportStore? current;

  /// A hash of the file at [path] and its name, the same for every
  /// competition of one run (ADR 0006).
  Future<String> fingerprint(String path);

  /// Stamps the profiles the run created or updated.
  Future<void> stampProfiles({
    required Id operationId,
    required String fingerprint,
    required List<ProfileStampEntry> entries,
  });

  /// What restoring the competition with [identity] would meet: the contest
  /// an earlier import made of it, if any (ADR 0006, amendment 2).
  Future<RestoreTarget> restoreTarget(RestoreIdentity identity);

  /// Restores one competition: its contest, participants, draw, scores,
  /// re-flights, retirements and final state, in one transaction. Never throws
  /// for a problem of the competition itself; the result says what happened.
  Future<RestoreImportResult> importRestore({
    required RestorePlan plan,
    required Map<int, Id> profileIds,
    required Id operationId,
    required String fingerprint,
    required bool completed,
    required bool confirmedReplace,
    Id? updateContestId,
  });

  /// What the import left in [contestId], or `null` when the contest was not
  /// imported.
  Future<ImportedContestNote?> noteFor(Id contestId);
}

/// A file read and mapped: one restore plan per competition.
class MappedGliderScoreFile {
  const MappedGliderScoreFile(this.plans);

  final List<RestorePlan> plans;
}

/// Maps every competition of [result]. Pure and made of plain data, so it can
/// run on a background isolate.
MappedGliderScoreFile mapGliderScoreFile(GliderScoreImportResult result) =>
    MappedGliderScoreFile(const GliderScoreRestoreMapper().map(result));

/// Maps [result] without blocking the UI isolate on a large file.
Future<MappedGliderScoreFile> mapGliderScoreFileInBackground(
  GliderScoreImportResult result,
) => compute(mapGliderScoreFile, result);

/// What the reading of a file is doing, in order.
enum CompetitionReadStage {
  /// The reader opens the database and reads its tables.
  opening,

  /// The competitions are mapped.
  mapping,

  /// Earlier imports of the competitions are looked up.
  checking,
}

/// Where the writing of one competition is.
enum CompetitionProgress {
  waiting,
  writing,

  /// Imported, replaced, or already up to date.
  written,

  /// Refused or failed; nothing of it was kept.
  failed,
}

/// Where the competition import is.
enum CompetitionImportStep {
  /// On the file: none chosen yet, or back from the competitions.
  idle,

  /// Reading and mapping the file, off the UI thread.
  reading,

  /// Choosing which competitions to import.
  competitions,

  /// Reviewing the pilots of the chosen competitions.
  pilots,

  /// Looking over what will happen.
  confirm,

  /// Writing.
  applying,

  /// Finished; see [CompetitionImportController.results].
  done,

  /// The file could not be read; see [CompetitionImportController.error]. A
  /// failure after that stays on its step, with the error to show there.
  failed,
}

/// The state of one competition import: choose a file, read it, choose
/// competitions, review pilots, confirm, restore.
///
/// Holds no widgets, so it is tested on its own. The pilot review is the
/// Phase A [PilotImportController], limited to the pilots the chosen
/// competitions use.
class CompetitionImportController extends ChangeNotifier {
  CompetitionImportController({
    required this.store,
    required this.readFile,
    GliderScoreFiles? files,
    Id Function()? newId,
    Future<MappedGliderScoreFile> Function(GliderScoreImportResult)? mapFile,
  }) : _files = files ?? GliderScoreFiles.current,
       _newId = newId ?? Id.create,
       _mapFile = mapFile ?? mapGliderScoreFileInBackground {
    pilots = PilotImportController(
      store: store,
      readFile: (_) async => throw StateError('the file is read once'),
      files: _files,
      pilotFilter: (pilot) => _usedPilots.contains(pilot.sourcePilotNo),
    );
    // The pilots step shows the inner controller's choices, so its changes
    // must redraw the dialog that listens to this one.
    pilots.addListener(notifyListeners);
  }

  /// The tables a competition import reads, all of which the mappers use.
  ///
  /// `Scores` holds the drawn and the scored flights.
  static const tables = [
    'Pilots',
    'Comps',
    'CompPilots',
    'Dur',
    'Scores',
    'DBParams',
  ];

  /// The tables without the optional `DBParams`, for a file that lacks it.
  static const tablesWithoutDbParams = [
    'Pilots',
    'Comps',
    'CompPilots',
    'Dur',
    'Scores',
  ];

  /// Reads the tables the import needs of the file at a path.
  static Future<GliderScoreImportResult> read(
    ApiClient client,
    String path,
  ) async {
    final custom = GliderScoreFiles.current.read;
    if (custom != null) return custom(client, path);
    try {
      return await client.importGliderScore(path, tables: tables);
    } on Object catch (error) {
      if ('$error'.contains('DBParams')) {
        return client.importGliderScore(path, tables: tablesWithoutDbParams);
      }
      rethrow;
    }
  }

  final CompetitionImportStore store;
  final Future<GliderScoreImportResult> Function(String path) readFile;
  final GliderScoreFiles _files;
  final Id Function() _newId;
  final Future<MappedGliderScoreFile> Function(GliderScoreImportResult)
  _mapFile;

  /// The review of the pilots the chosen competitions use.
  late final PilotImportController pilots;

  CompetitionImportStep _step = CompetitionImportStep.idle;
  CompetitionImportStep get step => _step;

  String? _fileName;
  String? get fileName => _fileName;

  GliderScoreFileFacts? _fileFacts;

  /// The size and folder of the file, when the store knows them.
  GliderScoreFileFacts? get fileFacts => _fileFacts;

  DateTime? _readAt;

  /// When the file was read, or null before that.
  DateTime? get readAt => _readAt;

  CompetitionReadStage _readStage = CompetitionReadStage.opening;
  CompetitionReadStage get readStage => _readStage;

  /// The read in progress: a read that is not this one any more was cancelled
  /// or replaced, and its result is dropped.
  int _reading = 0;

  /// How many pilots the file holds, test pilots left out.
  int _pilotTotal = 0;
  int get pilotTotal => _pilotTotal;

  GliderScoreImportResult? _result;
  List<RestorePlan> _plans = const [];
  String? _fingerprint;

  /// What each importable competition would meet in this installation.
  Map<int, RestoreTarget> _targets = const {};

  final Set<int> _chosen = {};
  Set<int> get chosen => Set.unmodifiable(_chosen);

  final Map<int, bool> _completed = {};

  /// Competitions without a `CompID` that the director said are the contest
  /// of an earlier import with the same number.
  final Set<int> _sameAs = {};

  /// The competitions whose replacing the director confirmed.
  final Set<int> _confirmed = {};

  Set<int> get _usedPilots => _pilotsOf(chosenPlans);

  static Set<int> _pilotsOf(Iterable<RestorePlan> plans) => {
    for (final plan in plans)
      for (final p in plan.contest.participants) p.sourcePilotNo,
  };

  /// The furthest step the director has been on.
  CompetitionImportStep _furthest = CompetitionImportStep.idle;

  bool _loadingPilots = false;

  /// True while the pilots of the chosen competitions are matched.
  bool get loadingPilots => _loadingPilots;

  /// The competitions the pilot review was made for.
  Set<int>? _reviewedFor;

  /// Whether the pilot review is of the competitions chosen now.
  bool get pilotsReviewed =>
      pilots.review != null && setEquals(_reviewedFor, _chosen);

  bool _savingPilots = false;

  /// True while the pilots are written, before the first competition.
  bool get savingPilots => _savingPilots;

  Map<int, CompetitionProgress> _progress = const {};

  /// Where the writing of [compNo] is.
  CompetitionProgress progressOf(int compNo) =>
      _progress[compNo] ?? CompetitionProgress.waiting;

  DateTime? _finishedAt;

  /// When the import finished, or null before that.
  DateTime? get finishedAt => _finishedAt;

  List<RestoreImportResult> _results = const [];

  /// What happened to each chosen competition, in `CompNo` order.
  List<RestoreImportResult> get results => _results;

  Object? _error;

  /// What went wrong: with the file when [step] is
  /// [CompetitionImportStep.failed], otherwise with what the director asked
  /// for on the current step.
  Object? get error => _error;

  /// True when the failure is that a participant changed during the review.
  bool get changedDuringReview => pilots.changedDuringReview;

  /// Whether a file was read, so its competitions can be shown.
  bool get fileRead => _result != null;

  /// Asks for a file and reads it. Returns false when the director cancelled
  /// the chooser.
  Future<bool> chooseAndRead() async {
    final String? path;
    try {
      path = await _files.choose();
    } on Object catch (e) {
      _error = e;
      _step = CompetitionImportStep.failed;
      notifyListeners();
      return true;
    }
    if (path == null) return false;
    _fileName = path.split(RegExp(r'[\\/]')).last;
    final reading = ++_reading;
    // A director who cancelled while the file was read wants none of it.
    bool cancelled() => reading != _reading;
    _forgetFile();
    _readStage = CompetitionReadStage.opening;
    _set(CompetitionImportStep.reading);
    try {
      _fileFacts = await GliderScoreFiles.factsOf(store, path);
      final result = await readFile(path);
      final fingerprint = await store.fingerprint(path);
      if (cancelled()) return true;
      _readStage = CompetitionReadStage.mapping;
      notifyListeners();
      final mapped = await _mapFile(result);
      if (cancelled()) return true;
      _readStage = CompetitionReadStage.checking;
      notifyListeners();
      final targets = await _findTargets(mapped.plans);
      if (cancelled()) return true;
      _result = result;
      _fingerprint = fingerprint;
      _plans = mapped.plans;
      _targets = targets;
      _pilotTotal = const GliderScorePilotMapper().map(result).pilots.length;
      _readAt = DateTime.now();
      _set(CompetitionImportStep.competitions);
    } on Object catch (e) {
      if (!cancelled()) {
        _error = e;
        _step = CompetitionImportStep.failed;
        notifyListeners();
      }
    }
    return true;
  }

  /// Drops the file read before and every choice made for it.
  void _forgetFile() {
    _result = null;
    _fileFacts = null;
    _readAt = null;
    _plans = const [];
    _targets = const {};
    _pilotTotal = 0;
    _chosen.clear();
    _completed.clear();
    _sameAs.clear();
    _confirmed.clear();
    _reviewedFor = null;
    _furthest = CompetitionImportStep.idle;
  }

  /// What an earlier import of each importable competition left. A
  /// competition whose lookup fails is treated as new.
  Future<Map<int, RestoreTarget>> _findTargets(List<RestorePlan> plans) async {
    final targets = <int, RestoreTarget>{};
    for (final plan in plans) {
      if (!plan.isImportable) continue;
      try {
        final target = await store.restoreTarget(plan.identity);
        if (target.exists) targets[plan.sourceCompNo] = target;
      } on Object {
        continue;
      }
    }
    return targets;
  }

  /// Drops the read in progress. A result that arrives later is ignored.
  void cancelReading() {
    if (_step == CompetitionImportStep.reading) {
      _reading++;
      _set(CompetitionImportStep.idle);
    }
  }

  /// The competitions of the file as the wizard lists them: the most recent
  /// start first, undated ones last. Ties go by name (A to Z), then `CompNo`.
  List<RestorePlan> get listed {
    final all = [..._plans];
    all.sort((a, b) {
      final x = a.contest.startDate;
      final y = b.contest.startDate;
      if (x != y) {
        if (x == null) return 1;
        if (y == null) return -1;
        return y.compareTo(x);
      }
      final byName = (a.contest.name ?? a.contest.sourceClass)
          .toLowerCase()
          .compareTo((b.contest.name ?? b.contest.sourceClass).toLowerCase());
      return byName != 0 ? byName : a.sourceCompNo.compareTo(b.sourceCompNo);
    });
    return all;
  }

  RestorePlan? planOf(int compNo) {
    for (final plan in _plans) {
      if (plan.sourceCompNo == compNo) return plan;
    }
    return null;
  }

  /// What the earlier import of [compNo] left, or null for a new competition.
  RestoreTarget? targetOf(int compNo) => _targets[compNo];

  /// The contest [compNo] replaces, or null when it makes a new one.
  RestoreTarget? replacedBy(int compNo) {
    final target = _targets[compNo];
    if (target == null) return null;
    return switch (target.kind) {
      RestoreTargetKind.same => target,
      RestoreTargetKind.numberMatch => _sameAs.contains(compNo) ? target : null,
      RestoreTargetKind.none => null,
    };
  }

  /// A [RestoreRefusal] code when the competition cannot be restored over the
  /// contest it would replace, else null.
  String? refusalOf(int compNo) {
    final target = replacedBy(compNo);
    if (target == null) return null;
    if (target.published) return RestoreRefusal.resultsPublished;
    if (target.synced) return RestoreRefusal.contestSynced;
    return null;
  }

  /// The competitions of the file that can be chosen.
  List<RestorePlan> get importable => [
    for (final plan in _plans)
      if (plan.isImportable && refusalOf(plan.sourceCompNo) == null) plan,
  ];

  /// Chooses or drops competition [compNo]. Only an importable one can be
  /// chosen.
  void toggle(int compNo) {
    if (!importable.any((p) => p.sourceCompNo == compNo)) return;
    if (!_chosen.remove(compNo)) {
      _chosen.add(compNo);
      _completed.putIfAbsent(compNo, () => planOf(compNo)!.completedByDefault);
    }
    notifyListeners();
  }

  /// Chooses every importable competition, or none.
  void setAll(bool chosen) {
    _chosen.clear();
    if (chosen) {
      for (final plan in importable) {
        _chosen.add(plan.sourceCompNo);
        _completed.putIfAbsent(
          plan.sourceCompNo,
          () => plan.completedByDefault,
        );
      }
    }
    notifyListeners();
  }

  /// Whether [compNo] ends Completed: the director's checkbox, preselected
  /// from the file.
  bool completed(int compNo) =>
      _completed[compNo] ?? planOf(compNo)?.completedByDefault ?? false;

  void setCompleted(int compNo, bool value) {
    if (completed(compNo) == value && _completed.containsKey(compNo)) return;
    _completed[compNo] = value;
    notifyListeners();
  }

  /// Whether the director said [compNo] is the competition of the earlier
  /// contest with the same number.
  bool isSameAs(int compNo) => _sameAs.contains(compNo);

  void setSameAs(int compNo, bool value) {
    if (value ? !_sameAs.add(compNo) : !_sameAs.remove(compNo)) return;
    if (!importable.any((p) => p.sourceCompNo == compNo)) {
      _chosen.remove(compNo);
    }
    notifyListeners();
  }

  /// The chosen competitions, in `CompNo` order.
  List<RestorePlan> get chosenPlans => [
    for (final plan in importable)
      if (_chosen.contains(plan.sourceCompNo)) plan,
  ];

  /// Competitions chosen so far.
  int get chosenTotal => _chosen.length;

  /// The refused competitions of the file: importable, but the contest an
  /// earlier import made of them cannot be replaced.
  List<RestorePlan> get refusedInFile => [
    for (final plan in listed)
      if (plan.isImportable && refusalOf(plan.sourceCompNo) != null) plan,
  ];

  /// The pilots [plan] cannot do without that the review leaves out, by
  /// GliderScore number: everyone drawn, scored or in a re-flight needs a
  /// participant. Empty until the pilots of the chosen competitions are
  /// reviewed.
  List<int> skippedNeeded(RestorePlan plan) {
    if (!pilotsReviewed) return const [];
    final saved = {
      for (final s in pilots.selections)
        if (s.choice != PilotImportChoice.skip) s.match.draft.sourcePilotNo,
    };
    final needed = plan.neededPilots;
    return [
      for (final p in plan.contest.participants)
        if (needed.contains(p.sourcePilotNo) &&
            !saved.contains(p.sourcePilotNo))
          p.sourcePilotNo,
    ]..sort();
  }

  /// The chosen competitions that will not be imported because a pilot they
  /// need is skipped.
  List<RestorePlan> get droppedPlans => [
    for (final plan in chosenPlans)
      if (skippedNeeded(plan).isNotEmpty) plan,
  ];

  /// The chosen competitions the import writes: those not dropped.
  List<RestorePlan> get effectivePlans => [
    for (final plan in chosenPlans)
      if (skippedNeeded(plan).isEmpty) plan,
  ];

  /// Whether importing [plan] would change nothing.
  bool isUnchanged(RestorePlan plan) =>
      replacedBy(plan.sourceCompNo)
          ?.isUnchanged(plan.contentHash, completed(plan.sourceCompNo)) ??
      false;

  /// What the director is asked to confirm: contests replaced that were
  /// changed in Soar Score after the import.
  List<RestorePlan> get changedPlans => [
    for (final plan in effectivePlans)
      if (replacedBy(plan.sourceCompNo) case final target?)
        if (target.changes.any && !isUnchanged(plan)) plan,
  ];

  /// Whether the director must tick "replace" before importing.
  bool get needsReplaceConfirmation => changedPlans.isNotEmpty;

  /// Whether every contest the import replaces after changes was confirmed.
  bool get replaceConfirmed =>
      changedPlans.every((p) => _confirmed.contains(p.sourceCompNo));

  void setReplaceConfirmed(bool value) {
    _confirmed.clear();
    if (value) _confirmed.addAll(changedPlans.map((p) => p.sourceCompNo));
    notifyListeners();
  }

  /// From the competitions to the pilots of the chosen ones.
  Future<void> continueToPilots() async {
    if (_chosen.isEmpty || _loadingPilots) return;
    await _loadPilots(() => pilots.loadResult(_result!, fileName: _fileName));
  }

  Future<void> _loadPilots(Future<void> Function() load) async {
    final chosen = {..._chosen};
    _loadingPilots = true;
    _error = null;
    notifyListeners();
    await load();
    _loadingPilots = false;
    if (pilots.step == PilotImportStep.review) {
      _reviewedFor = chosen;
      _set(CompetitionImportStep.pilots);
    } else {
      _error = pilots.error ?? StateError('the pilot review did not open');
      notifyListeners();
    }
  }

  /// Back to the file; what was read and chosen stays.
  void backToFile() => _set(CompetitionImportStep.idle);

  /// To the competitions of the file already read.
  void backToCompetitions() {
    if (fileRead) _set(CompetitionImportStep.competitions);
  }

  /// Whether the pilots are settled, so the director can go on to look over
  /// the import.
  bool get canConfirm =>
      pilotsReviewed &&
      !pilots.changedDuringReview &&
      !pilots.needsOneTimeChoice &&
      effectivePlans.isNotEmpty;

  /// From the pilots to the summary.
  void continueToConfirm() {
    if (canConfirm) _set(CompetitionImportStep.confirm);
  }

  /// Back from the summary to the pilots.
  void backToPilots() => _set(CompetitionImportStep.pilots);

  /// Reads the participants again and rebuilds the pilot review after a
  /// participant changed under it.
  Future<void> reviewAgain() => _loadPilots(pilots.reviewAgain);

  /// Whether the director has been on [step] and it still belongs to what is
  /// chosen now, so it can be opened from the step list. The pilots and what
  /// follows are out of date once other competitions are chosen.
  bool visited(CompetitionImportStep step) {
    if (step.index > _furthest.index) return false;
    return step.index < CompetitionImportStep.pilots.index || pilotsReviewed;
  }

  /// Accepts the pilots the import saves: those of a competition it writes. A
  /// pilot only a dropped competition uses is neither added nor updated.
  bool Function(PilotImportSelection) _usedByEffective() {
    final used = _pilotsOf(effectivePlans);
    return (s) => used.contains(s.match.draft.sourcePilotNo);
  }

  /// Whether importing would write nothing at all.
  bool get nothingToWrite {
    final s = summary;
    return s.created + s.replaced == 0 &&
        !pilots.savesAnything(include: _usedByEffective());
  }

  /// What the import will do. Competitions already up to date are only
  /// counted as unchanged.
  ({
    int created,
    int replaced,
    int unchanged,
    int flights,
    int completed,
    int newPilots,
    int updatedPilots,
    int skippedPilots,
  })
  get summary {
    var created = 0;
    var replaced = 0;
    var unchanged = 0;
    var flights = 0;
    var closed = 0;
    for (final plan in effectivePlans) {
      if (isUnchanged(plan)) {
        unchanged++;
        continue;
      }
      if (replacedBy(plan.sourceCompNo) == null) {
        created++;
      } else {
        replaced++;
      }
      flights += plan.flights.length;
      if (completed(plan.sourceCompNo) && plan.hasScoredFlights) closed++;
    }
    final p = pilots.planFor(include: _usedByEffective());
    return (
      created: created,
      replaced: replaced,
      unchanged: unchanged,
      flights: flights,
      completed: closed,
      newPilots: _chosen.isEmpty ? 0 : p.added,
      updatedPilots: _chosen.isEmpty ? 0 : p.updated,
      skippedPilots: _chosen.isEmpty ? 0 : p.skipped,
    );
  }

  /// Saves the pilots, stamps them, then restores each chosen competition.
  /// One competition failing does not undo the others.
  ///
  /// When the pilots cannot be saved nothing is written: the import goes back
  /// to the pilots if the participants changed during the review, and
  /// otherwise stays on the summary with the [error].
  Future<void> apply() async {
    final plans = effectivePlans;
    _progress = {
      for (final p in plans) p.sourceCompNo: CompetitionProgress.waiting,
    };
    _savingPilots = true;
    _set(CompetitionImportStep.applying);
    final operation = _newId();
    try {
      final results = await _applyContests(operation, plans);
      if (results != null) {
        _results = results;
        _finishedAt = DateTime.now();
        _set(CompetitionImportStep.done);
        return;
      }
      _error = pilots.error ?? StateError('the pilots were not saved');
    } on Object catch (e) {
      _error = e;
    }
    _savingPilots = false;
    _step = pilots.changedDuringReview
        ? CompetitionImportStep.pilots
        : CompetitionImportStep.confirm;
    notifyListeners();
  }

  void _setProgress(int compNo, CompetitionProgress progress) {
    _progress = {..._progress, compNo: progress};
    notifyListeners();
  }

  /// Saves and stamps the pilots, then restores the chosen competitions.
  /// Null when the pilots were not saved.
  Future<List<RestoreImportResult>?> _applyContests(
    Id operation,
    List<RestorePlan> plans,
  ) async {
    // What was confirmed, fixed before the pilots are saved.
    final confirmed = {
      for (final p in changedPlans)
        if (_confirmed.contains(p.sourceCompNo)) p.sourceCompNo,
    };
    await pilots.apply(include: _usedByEffective());
    if (pilots.step != PilotImportStep.done) return null;
    final profileIds = <int, Id>{};
    final entries = <ProfileStampEntry>[];
    final outcome = pilots.outcome!;
    final created = {for (final p in outcome.added) p.id};
    final updated = {for (final p in outcome.updated) p.id};
    for (final selection in pilots.applied) {
      final number = selection.match.draft.sourcePilotNo;
      if (number == null) continue;
      final Id? id = switch (selection.choice) {
        PilotImportChoice.add => selection.newProfileId,
        PilotImportChoice.update =>
          selection.targetProfileId ??
              (selection.match.candidateIds.length == 1
                  ? selection.match.candidateIds.single
                  : null),
        PilotImportChoice.skip => null,
      };
      if (id == null) continue;
      profileIds[number] = id;
      if (created.contains(id) || updated.contains(id)) {
        entries.add(
          ProfileStampEntry(
            sourcePilotNo: number,
            profileId: id,
            created: created.contains(id),
          ),
        );
      }
    }
    await store.stampProfiles(
      operationId: operation,
      fingerprint: _fingerprint!,
      entries: entries,
    );
    _savingPilots = false;
    final results = <RestoreImportResult>[];
    for (final plan in plans) {
      final replaced = replacedBy(plan.sourceCompNo);
      _setProgress(plan.sourceCompNo, CompetitionProgress.writing);
      try {
        results.add(
          await store.importRestore(
            plan: plan,
            profileIds: profileIds,
            operationId: operation,
            fingerprint: _fingerprint!,
            completed: completed(plan.sourceCompNo),
            confirmedReplace: confirmed.contains(plan.sourceCompNo),
            updateContestId: replaced?.kind == RestoreTargetKind.numberMatch
                ? replaced!.contestId
                : null,
          ),
        );
      } on Object catch (e) {
        results.add(
          CompetitionRestoreFailed(
            plan.sourceCompNo,
            RestoreFailure.failed,
            detail: '$e',
          ),
        );
      }
      _setProgress(plan.sourceCompNo, switch (results.last) {
        CompetitionRestored() ||
        CompetitionUnchanged() => CompetitionProgress.written,
        CompetitionRefused() ||
        CompetitionRestoreFailed() => CompetitionProgress.failed,
      });
    }
    return results;
  }

  /// True when at least one contest was written.
  bool get anyImported => _results.any((r) => r is CompetitionRestored);

  void _set(CompetitionImportStep step) {
    _step = step;
    _error = null;
    if (step != CompetitionImportStep.reading &&
        step != CompetitionImportStep.applying) {
      _furthest =
          CompetitionImportStep.values[math.max(_furthest.index, step.index)];
    }
    notifyListeners();
  }

  @override
  void dispose() {
    pilots.removeListener(notifyListeners);
    pilots.dispose();
    super.dispose();
  }
}
