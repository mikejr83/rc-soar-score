import 'dart:typed_data';

import 'package:file_selector/file_selector.dart';
import 'package:flutter/foundation.dart';
import 'package:soar_score_api/soar_score_api.dart' show ApiClient;
import 'package:soar_score_core/soar_score_core.dart';

/// A refused or unreadable pilot import, in a sentence for the director.
class PilotImportFailure implements Exception {
  const PilotImportFailure(this.message);

  final String message;

  @override
  String toString() => message;
}

/// What a pilot import reads its pilots from.
enum PilotImportSource {
  /// A GliderScore database (`.mdb`), read through the API of this
  /// installation. Native only.
  gliderScore,

  /// An RC Soar Score pilot CSV file, read in the app.
  csv,
}

/// Where the director's participants are read and saved for a pilot import.
/// The native build saves in its own database; the web build saves through
/// the API, which the web store of the CSV import provides.
abstract class PilotImportStore {
  /// The store of this build, or `null` when it has none. A test swaps in
  /// its own.
  static PilotImportStore? current;

  /// The sources this store can import. A web store reads CSV files only,
  /// since a GliderScore database cannot be read there.
  Set<PilotImportSource> get sources;

  /// The participants the director has now.
  Future<List<ParticipantProfile>> existing();

  /// Stores the chosen pilots in one transaction. [reviewedRevisions] holds
  /// the revision of every participant the review saw. Throws a
  /// [StaleRevisionError] when a chosen participant changed since the review,
  /// and a [PilotImportReviewChangedError] when any participant was added,
  /// removed or changed.
  Future<PilotImportOutcome> apply(
    List<PilotImportSelection> selections, {
    required Map<Id, int> reviewedRevisions,
    bool rememberLinks = true,
  });
}

/// This installation does not manage the remembered links, so a save that
/// remembers them is not allowed; the import must run without them.
class PilotImportLinksManagedElsewhere implements Exception {
  const PilotImportLinksManagedElsewhere();

  @override
  String toString() => 'The remembered pilot links are managed elsewhere';
}

/// Optional remembered-link capability of a pilot import store.
abstract interface class PilotImportLinkStore {
  Future<List<PilotImportLink>> existingLinks();

  /// The GliderScore pilot numbers whose link still waits for the director's
  /// decision in Account sync. An import holds those pilots back.
  Future<Set<int>> pilotsUnderReview();

  /// Whether another installation manages the remembered links of this
  /// director. This one then imports without them.
  Future<bool> linksManagedElsewhere();
}

/// What the wizard shows about a chosen file.
class GliderScoreFileFacts {
  const GliderScoreFileFacts({required this.bytes, required this.folder});

  final int bytes;

  /// The folder that holds the file.
  final String folder;
}

/// Optional capability of a store on the computer that holds the GliderScore
/// file. Kept off the stores so that `dart:io` stays out of the web build.
abstract interface class GliderScoreFileAccess {
  /// Whether GliderScore databases can be read on this computer.
  Future<bool> readerAvailable();

  /// The size and folder of the file at [path], or `null` when it is gone.
  Future<GliderScoreFileFacts?> factsOf(String path);
}

/// The system file dialog the import uses. A journey cannot drive it, so it
/// swaps in a recorder.
class GliderScoreFiles {
  const GliderScoreFiles({required this.choose, this.read});

  /// The chooser; answers the path of the `.mdb`, or `null` when the director
  /// cancelled.
  final Future<String?> Function() choose;

  /// Reads the `Pilots` table of the file at the path. `null` means through
  /// the API (the GliderScore reader of this installation); a journey sets it
  /// to answer from a fixture, since it has no `.mdb` to read.
  final Future<GliderScoreImportResult> Function(ApiClient client, String path)?
  read;

  static GliderScoreFiles current = const GliderScoreFiles(
    choose: _systemChoose,
  );

  /// Whether a GliderScore file can be read here through [store]. A stand-in
  /// [read] needs no reader, and a store that cannot tell is taken at its word.
  Future<bool> readerAvailable(PilotImportStore store) async {
    if (read != null || store is! GliderScoreFileAccess) return true;
    return (store as GliderScoreFileAccess).readerAvailable();
  }

  /// The facts of the file at [path], or `null` when they are not known. They
  /// are only shown, so a failure is not an error.
  static Future<GliderScoreFileFacts?> factsOf(
    PilotImportStore store,
    String path,
  ) async {
    if (store is! GliderScoreFileAccess) return null;
    try {
      return await (store as GliderScoreFileAccess).factsOf(path);
    } on Object {
      return null;
    }
  }
}

Future<String?> _systemChoose() async {
  final file = await openFile(
    acceptedTypeGroups: const [
      XTypeGroup(label: 'GliderScore database', extensions: ['mdb']),
    ],
  );
  return file?.path;
}

/// A CSV file the director chose: its name, and a way to read its bytes.
class CsvPilotFile {
  const CsvPilotFile({required this.name, required this.readBytes});

  final String name;

  /// The bytes of the file, at most [CsvPilotReader.maxBytes] + 1 of them: a
  /// longer file is refused as too large, so the rest is never read.
  final Future<List<int>> Function() readBytes;
}

/// The system file dialog the CSV import uses. A journey cannot drive it, so
/// it swaps in a recorder.
class CsvPilotFiles {
  const CsvPilotFiles({required this.choose});

  /// The chooser; answers the file, or `null` when the director cancelled.
  final Future<CsvPilotFile?> Function() choose;

  static CsvPilotFiles current = const CsvPilotFiles(choose: _systemChooseCsv);
}

Future<CsvPilotFile?> _systemChooseCsv() async {
  final file = await openFile(
    acceptedTypeGroups: const [
      XTypeGroup(
        label: 'CSV',
        extensions: ['csv', 'txt'],
        mimeTypes: ['text/csv', 'text/plain'],
        uniformTypeIdentifiers: [
          'public.comma-separated-values-text',
          'public.plain-text',
        ],
      ),
    ],
  );
  if (file == null) return null;
  return CsvPilotFile(
    name: file.name,
    readBytes: () async {
      final bytes = BytesBuilder(copy: false);
      await for (final chunk in file.openRead(0, CsvPilotReader.maxBytes + 1)) {
        bytes.add(chunk);
      }
      return bytes.takeBytes();
    },
  );
}

/// What reading a file found: the pilots, and how each relates to the
/// participants the director already has.
class PilotImportReview {
  const PilotImportReview({
    required this.draft,
    required this.matches,
    required this.existing,
  });

  final PilotImportDraft draft;
  final List<PilotMatch> matches;

  /// The participants the matches refer to.
  final List<ParticipantProfile> existing;

  ParticipantProfile? profile(Id id) {
    for (final p in existing) {
      if (p.id == id) return p;
    }
    return null;
  }
}

/// Where the import is.
enum PilotImportStep {
  /// Waiting for the first file.
  idle,

  /// Reading the file.
  reading,

  /// Showing what was found.
  review,

  /// Saving.
  applying,

  /// Saved.
  done,

  /// Reading or saving failed; see [PilotImportController.error].
  failed,
}

/// The state of one pilot import: choose a file, read it, review, save.
///
/// Holds no widgets, so it is tested on its own. [readFile] reads the pilots
/// of a `.mdb` through the API. A [PilotImportController.csv] reads a CSV
/// file in the app instead.
class PilotImportController extends ChangeNotifier {
  PilotImportController({
    required this.store,
    required Future<GliderScoreImportResult> Function(String path)
    this.readFile,
    GliderScoreFiles? files,
    this.pilotFilter,
  }) : source = PilotImportSource.gliderScore,
       _files = files ?? GliderScoreFiles.current,
       _csvFiles = null;

  /// An import of a pilot CSV file. Nothing is remembered between imports:
  /// a CSV has no stable pilot key, so a repeat import finds the same
  /// participants by email, FAI number or national ID.
  PilotImportController.csv({required this.store, CsvPilotFiles? files})
    : source = PilotImportSource.csv,
      readFile = null,
      pilotFilter = null,
      _files = null,
      _csvFiles = files ?? CsvPilotFiles.current;

  /// What the pilots are read from.
  final PilotImportSource source;

  /// When set, only the pilots it accepts are reviewed. The competition
  /// import uses it to review just the pilots of the competitions it chose.
  final bool Function(PilotDraft pilot)? pilotFilter;

  final PilotImportStore store;
  final Future<GliderScoreImportResult> Function(String path)? readFile;
  final GliderScoreFiles? _files;
  final CsvPilotFiles? _csvFiles;

  static const _mapper = GliderScorePilotMapper();
  static const _csvReader = CsvPilotReader();
  static const _matcher = PilotImportMatcher();

  PilotImportStep _step = PilotImportStep.idle;
  PilotImportStep get step => _step;

  String? _fileName;
  String? get fileName => _fileName;

  GliderScoreFileFacts? _fileFacts;

  /// The size and folder of the file, when the store knows them.
  GliderScoreFileFacts? get fileFacts => _fileFacts;

  DateTime? _readAt;

  /// When the file was read, or `null` before that.
  DateTime? get readAt => _readAt;

  /// The read in progress: a read that is not this one any more was cancelled
  /// or replaced, and its result is dropped.
  int _reading = 0;

  GliderScoreImportResult? _result;
  PilotImportDraft? _csvDraft;
  PilotImportReview? _review;
  PilotImportReview? get review => _review;

  List<PilotImportSelection> _selections = const [];
  List<PilotImportSelection> get selections => _selections;

  /// The pilots the director answered for, so their answers can be kept when
  /// the same file is reviewed again and are worth asking about on leaving.
  final Set<int> _answered = {};

  /// Whether the director changed what happens to any pilot.
  bool get answersChanged => _answered.isNotEmpty;

  List<PilotImportSelection> _applied = const [];

  /// The choices the last [apply] saved, with the pilots it left out skipped.
  List<PilotImportSelection> get applied => _applied;

  PilotImportOutcome? _outcome;
  PilotImportOutcome? get outcome => _outcome;

  Object? _error;

  bool _managedElsewhere = false;

  /// True when another installation manages the remembered links, so this
  /// import cannot reuse or change them.
  bool get linksManagedElsewhere => _managedElsewhere;

  /// True while the director still has to choose the one-time import before
  /// anything is saved, because another installation manages the links.
  bool get needsOneTimeChoice => _managedElsewhere && !_oneTime;

  bool _oneTime = false;

  /// True when the director chose to import without remembered links: every
  /// match is confirmed by hand and the saved links stay as they are.
  bool get importingWithoutLinks => _oneTime;

  /// Reviews the same file again without the remembered links.
  Future<void> importWithoutRememberedLinks() async {
    _oneTime = true;
    await reviewAgain();
  }

  /// What went wrong when [step] is [PilotImportStep.failed].
  Object? get error => _error;

  /// True when the failure is that a participant changed during the review.
  bool get changedDuringReview =>
      _error is StaleRevisionError ||
      _error is PilotImportReviewChangedError ||
      _error is PilotImportLinkReviewError ||
      _error is PilotImportLinksManagedElsewhere;

  /// True when the save was refused because another installation manages the
  /// remembered links and this import has not been made a one-time import.
  bool get managedElsewhereRefused =>
      _error is PilotImportLinksManagedElsewhere;

  /// True when the failure is that a pilot's link needs a decision in Account
  /// sync first.
  bool get linkReviewPending => _error is PilotImportLinkReviewError;

  /// True when nothing was read yet, so a failure can be retried by choosing
  /// a file again.
  bool get canChooseAgain => _result == null && _csvDraft == null;

  /// Asks for a file and reads it. Returns false when the director cancelled
  /// the chooser.
  Future<bool> chooseAndRead() async {
    if (source == PilotImportSource.csv) return _chooseAndReadCsv();
    final String? path;
    try {
      path = await _files!.choose();
    } on Object catch (e) {
      _fail(e);
      return true;
    }
    if (path == null) {
      return false;
    }
    _fileName = path.split(RegExp(r'[\\/]')).last;
    _fileFacts = await GliderScoreFiles.factsOf(store, path);
    await _read(path);
    return true;
  }

  /// Drops the read in progress. A result that arrives later is ignored.
  void cancelReading() {
    if (_step != PilotImportStep.reading) return;
    _reading++;
    _set(PilotImportStep.idle);
  }

  Future<bool> _chooseAndReadCsv() async {
    try {
      final file = await _csvFiles!.choose();
      if (file == null) return false;
      _fileName = file.name;
      _set(PilotImportStep.reading);
      _csvDraft = _csvReader.readBytes(await file.readBytes());
      await _prepare();
    } on Object catch (e) {
      _fail(e);
    }
    return true;
  }

  Future<void> _read(String path) async {
    final reading = ++_reading;
    _result = null;
    _review = null;
    _answered.clear();
    _set(PilotImportStep.reading);
    try {
      final result = await readFile!(path);
      if (reading != _reading) return;
      _result = result;
      _readAt = DateTime.now();
      await _prepare(reading: reading);
    } on Object catch (e) {
      if (reading == _reading) _fail(e);
    }
  }

  /// Reviews the pilots of a [result] already read, as if [fileName] had been
  /// chosen. The competition import reads the file once for both. The answers
  /// given for the same result are kept where they still make sense.
  Future<void> loadResult(
    GliderScoreImportResult result, {
    String? fileName,
  }) async {
    final same = identical(_result, result);
    _result = result;
    _fileName = fileName ?? result.sourceDbFile;
    _set(PilotImportStep.reading);
    try {
      await _prepare(keepAnswers: same);
    } on Object catch (e) {
      _fail(e);
    }
  }

  Future<void> _prepare({bool keepAnswers = false, int? reading}) async {
    final csv = source == PilotImportSource.csv;
    final draft = csv ? _csvDraft! : _mapper.map(_result!);
    final existing = await store.existing();
    final linkStore = store;
    // A CSV import has no remembered links to read, hold or manage.
    final linked = !csv && linkStore is PilotImportLinkStore
        ? linkStore as PilotImportLinkStore
        : null;
    _managedElsewhere = linked != null && await linked.linksManagedElsewhere();
    // A computer that does not manage the links never reads or reuses them.
    final useLinks = linked != null && !_oneTime && !_managedElsewhere;
    final links = useLinks ? await linked.existingLinks() : <PilotImportLink>[];
    // Pilots whose link is still being decided stay out of automatic matching
    // in every mode, so an unresolved link cannot lead to a duplicate.
    final held = linked == null ? <int>{} : await linked.pilotsUnderReview();
    final filter = pilotFilter;
    final matches = _matcher.match(
      filter == null ? draft.pilots : draft.pilots.where(filter).toList(),
      existing,
      links: links,
      pilotsUnderReview: held,
    );
    // Cancelled while the participants were read.
    if (reading != null && reading != _reading) return;
    final earlier = keepAnswers
        ? {
            for (final s in _selections)
              if (_answered.contains(s.match.draft.sourcePilotNo))
                s.match.draft.sourcePilotNo!: s,
          }
        : const <int, PilotImportSelection>{};
    if (!keepAnswers) _answered.clear();
    _review = PilotImportReview(
      draft: draft,
      matches: matches,
      existing: existing,
    );
    _selections = [
      for (final match in matches)
        _oneTime && match.candidateIds.isNotEmpty
            ? PilotImportSelection(
                match: match,
                choice: PilotImportChoice.skip,
                targetProfileId: match.candidateIds.length == 1
                    ? match.candidateIds.single
                    : null,
              )
            : PilotImportSelection.defaultFor(match),
    ];
    for (var i = 0; i < _selections.length; i++) {
      final match = _selections[i].match;
      final answer = earlier[match.draft.sourcePilotNo];
      if (answer == null || match.linkReview) continue;
      final target = answer.targetProfileId;
      final stands =
          answer.choice != PilotImportChoice.update ||
          match.candidateIds.contains(target) ||
          (match.remembered && existing.any((p) => p.id == target));
      if (!stands) {
        _answered.remove(match.draft.sourcePilotNo);
        continue;
      }
      _selections[i] = PilotImportSelection(
        match: match,
        choice: answer.choice,
        targetProfileId: target,
        newProfileId: answer.newProfileId,
      );
    }
    _set(PilotImportStep.review);
  }

  /// Reads the participants again and rebuilds the review from the same
  /// file, after a participant changed under it. With no file read yet (the
  /// chooser failed) it asks for a file again.
  Future<void> reviewAgain() async {
    if (_result == null && _csvDraft == null) {
      await chooseAndRead();
      return;
    }
    _set(PilotImportStep.reading);
    try {
      await _prepare();
    } on Object catch (e) {
      _fail(e);
    }
  }

  /// Sets what happens to the pilot at [index] of [PilotImportReview.matches].
  /// For an update, [target] names the participant (it defaults to the only
  /// candidate).
  void choose(int index, PilotImportChoice choice, {Id? target}) {
    final old = _selections[index];
    // A pilot whose link is under review stays out until it is decided.
    if (old.match.linkReview) return;
    final number = old.match.draft.sourcePilotNo;
    if (number != null) _answered.add(number);
    _selections = [..._selections]
      ..[index] = PilotImportSelection(
        match: old.match,
        choice: choice,
        targetProfileId:
            target ??
            (choice == PilotImportChoice.update &&
                    old.match.candidateIds.length == 1
                ? old.match.candidateIds.single
                : null),
        newProfileId: old.newProfileId,
      );
    notifyListeners();
  }

  /// How many pilots will be added, updated (with something to change) and
  /// left out if the import is applied now.
  ({int added, int updated, int unchanged, int skipped}) get plan => planFor();

  /// The [plan] when only the pilots [include] accepts are saved.
  ({int added, int updated, int unchanged, int skipped}) planFor({
    bool Function(PilotImportSelection selection)? include,
  }) {
    var added = 0, updated = 0, unchanged = 0, skipped = 0;
    for (final s in _only(include)) {
      switch (s.choice) {
        case PilotImportChoice.add:
          added++;
        case PilotImportChoice.update:
          if (s.match.isUnchanged) {
            unchanged++;
          } else {
            updated++;
          }
        case PilotImportChoice.skip:
          skipped++;
      }
    }
    return (
      added: added,
      updated: updated,
      unchanged: unchanged,
      skipped: skipped,
    );
  }

  /// Whether saving would change anything: a participant, or what is
  /// remembered about a GliderScore pilot. With [include], only for the
  /// pilots it accepts.
  bool savesAnything({
    bool Function(PilotImportSelection selection)? include,
  }) => _only(include).any((s) {
    final match = s.match;
    return switch (s.choice) {
      PilotImportChoice.skip => false,
      PilotImportChoice.add => true,
      PilotImportChoice.update => !match.isUnchanged || _savesLink(s),
    };
  });

  /// Whether saving [s] changes only what is remembered about its GliderScore
  /// pilot, with no participant detail to write: a first link, a corrected one
  /// or approved source details.
  bool _savesLink(PilotImportSelection s) {
    final match = s.match;
    if (!match.remembered) {
      return _remembersLinks && match.draft.sourcePilotNo != null;
    }
    return match.sourceChanged ||
        s.targetProfileId != null &&
            !match.candidateIds.contains(s.targetProfileId);
  }

  /// Whether [apply] saves which participant each GliderScore pilot is.
  bool get _remembersLinks =>
      source == PilotImportSource.gliderScore &&
      store is PilotImportLinkStore &&
      !_oneTime &&
      !_managedElsewhere;

  /// The review's choices, with every pilot [include] refuses skipped.
  List<PilotImportSelection> _only(
    bool Function(PilotImportSelection selection)? include,
  ) => include == null
      ? _selections
      : [
          for (final s in _selections)
            include(s)
                ? s
                : PilotImportSelection(
                    match: s.match,
                    choice: PilotImportChoice.skip,
                    newProfileId: s.newProfileId,
                  ),
        ];

  /// Saves the review's choices. With [include], the pilots it refuses are
  /// left as they are.
  Future<void> apply({
    bool Function(PilotImportSelection selection)? include,
  }) async {
    _set(PilotImportStep.applying);
    try {
      // Management can change while the review is open: check it again
      // before anything is saved.
      final linked =
          source == PilotImportSource.gliderScore &&
              store is PilotImportLinkStore
          ? store as PilotImportLinkStore
          : null;
      if (linked != null && !_oneTime && await linked.linksManagedElsewhere()) {
        _managedElsewhere = true;
        throw const PilotImportLinksManagedElsewhere();
      }
      _applied = _only(include);
      _outcome = await store.apply(
        _applied,
        reviewedRevisions: {
          for (final p in _review!.existing) p.id: p.revision,
        },
        rememberLinks: source == PilotImportSource.gliderScore && !_oneTime,
      );
      _set(PilotImportStep.done);
    } on Object catch (e) {
      _fail(e);
    }
  }

  void _fail(Object error) {
    _error = error;
    _set(PilotImportStep.failed);
  }

  void _set(PilotImportStep step) {
    _step = step;
    if (step != PilotImportStep.failed) {
      _error = null;
    }
    notifyListeners();
  }
}
