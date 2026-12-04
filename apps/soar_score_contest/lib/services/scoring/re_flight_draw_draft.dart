import 'dart:math';

import 'package:soar_score_core/soar_score_core.dart';

/// How a pilot came to be listed on the draw page.
enum DraftSource { rowMenu, search, random }

/// One pilot listed on the draw page.
class DraftEntry {
  const DraftEntry(
    this.participationId,
    this.source, {
    this.choice,
    this.drawPosition,
  });

  final Id participationId;
  final DraftSource source;

  /// Null until the director chooses, as for a pilot just drawn.
  final ReFlightDrawChoice? choice;

  /// The "Add Random" call that listed the pilot.
  final int? drawPosition;

  /// Whether the pilot takes a place in the group.
  bool get counts => choice != ReFlightDrawChoice.declines;

  DraftEntry withChoice(ReFlightDrawChoice choice) => DraftEntry(
    participationId,
    source,
    choice: choice,
    drawPosition: drawPosition,
  );
}

/// The code of a pilot who cannot be granted the re-flight because their
/// flight comes from another re-flight than the pilots already granted it.
const String mixedReFlightsBlock = 'mixed_re_flights';

/// A drawn re-flight group while the director puts it together. Nothing in it
/// is stored until the group is created.
class ReFlightDrawDraft {
  ReFlightDrawDraft({
    required this.seed,
    required this.recommendedSize,
    required this.maximumSize,
    required Iterable<ReFlightDrawPilot> pilots,
  }) : _pilots = {for (final p in pilots) p.participationId: p} {
    size = _startingSize;
  }

  /// The seed every "Add Random" call of this page derives its own from.
  final int seed;
  int recommendedSize;
  int maximumSize;
  Map<Id, ReFlightDrawPilot> _pilots;

  final List<DraftEntry> entries = [];

  /// Everything done to the list, from empty, which is what creating the group
  /// sends.
  final List<ReFlightDrawAction> history = [];

  /// The list as the page opened with it.
  Map<Id, ReFlightDrawChoice?> _opened = const {};

  int get _drawCount =>
      history.where((a) => a.kind == ReFlightDrawActionKind.drawn).length;

  /// The places in the group.
  late int size;

  /// The group size and pilot count the director confirmed as an exception.
  (int, int)? _confirmed;

  int get _startingSize =>
      max(ReFlightService.minimumGroupSize, min(recommendedSize, maximumSize));

  Map<Id, ReFlightDrawChoice?> get _choices => {
    for (final e in entries) e.participationId: e.choice,
  };

  /// Takes the list as it stands for the one the page opened with.
  void markOpened() => _opened = _choices;

  /// Whether the director changed anything since the page opened: who is
  /// listed, a choice, a draw (even one removed again) or the size.
  bool get isChanged {
    final choices = _choices;
    return _drawCount > 0 ||
        size != _startingSize ||
        choices.length != _opened.length ||
        choices.entries.any(
          (e) => !_opened.containsKey(e.key) || _opened[e.key] != e.value,
        );
  }

  ReFlightDrawPilot? pilot(Id id) => _pilots[id];

  Iterable<ReFlightDrawPilot> get pilots => _pilots.values;

  Set<Id> get listed => {for (final e in entries) e.participationId};

  List<DraftEntry> get counted => [
    for (final e in entries)
      if (e.counts) e,
  ];

  List<DraftEntry> get granted => [
    for (final e in entries)
      if (e.choice == ReFlightDrawChoice.granted) e,
  ];

  List<DraftEntry> get unchosen => [
    for (final e in entries)
      if (e.choice == null) e,
  ];

  int get declined => entries.length - counted.length;

  bool get isFull => counted.length >= size;

  /// The pilots who declined at any point, even if the choice was changed.
  Set<Id> get _everDeclined => {
    for (final a in history)
      if (a.choice == ReFlightDrawChoice.declines) a.participationId,
  };

  /// The pilots "Add Random" can pick now.
  List<Id> get candidates => reFlightDrawCandidates(
    pilots,
    listed: {...listed, ..._everDeclined},
    counted: {for (final e in counted) e.participationId},
  );

  /// The most pilots the group can have with the pilots left to draw.
  int get achievableSize =>
      min(maximumSize, counted.length + candidates.length);

  /// Whether the places asked for cannot all be filled.
  bool get cannotBeFilled => size > achievableSize;

  /// Whether the group has fewer pilots than the places asked for.
  bool get hasEmptyPlaces => counted.length < size;

  /// Whether the director has to confirm the group as it stands: it leaves
  /// places empty or is smaller than a group should be.
  bool get needsException => hasEmptyPlaces || counted.length < recommendedSize;

  bool get exceptionConfirmed => _confirmed == (size, counted.length);

  set exceptionConfirmed(bool value) =>
      _confirmed = value ? (size, counted.length) : null;

  bool get canShrink =>
      size > max(ReFlightService.minimumGroupSize, counted.length);

  bool get canGrow => size < maximumSize;

  /// Why the pilot [id] cannot be granted the re-flight, as a code, or null.
  String? grantBlock(Id id) {
    final pilot = _pilots[id];
    if (pilot == null) return 'not_flying';
    final block = pilot.claimBlock;
    if (block != null) return block;
    for (final entry in granted) {
      if (entry.participationId != id &&
          _pilots[entry.participationId]?.reFlightId != pilot.reFlightId) {
        return mixedReFlightsBlock;
      }
    }
    return null;
  }

  /// Whether [choice] can be made for [entry].
  bool canChoose(DraftEntry entry, ReFlightDrawChoice choice) {
    if (choice == ReFlightDrawChoice.declines) return true;
    // A pilot who declined takes a place again.
    if (!entry.counts && isFull) return false;
    final pilot = _pilots[entry.participationId];
    if (pilot == null || pilot.exclusion != null) return false;
    return choice != ReFlightDrawChoice.granted ||
        grantBlock(entry.participationId) == null;
  }

  void grant(Id id, DraftSource source) {
    history.add(ReFlightDrawAction.added(id));
    entries.add(DraftEntry(id, source, choice: ReFlightDrawChoice.granted));
  }

  /// Draws one pilot, or null when the group is full or nobody is left.
  Id? addRandom() {
    final pool = candidates;
    if (isFull || pool.isEmpty) return null;
    final position = _drawCount + 1;
    final picked = reFlightDrawPick(pool, reFlightDrawSeed(seed, position));
    history.add(ReFlightDrawAction.drawn(picked));
    entries.add(DraftEntry(picked, DraftSource.random, drawPosition: position));
    return picked;
  }

  void choose(Id id, ReFlightDrawChoice choice) {
    final at = entries.indexWhere((e) => e.participationId == id);
    if (at < 0 || entries[at].choice == choice) return;
    history.add(ReFlightDrawAction.chose(id, choice));
    entries[at] = entries[at].withChoice(choice);
  }

  /// Whether the pilot [id] can be taken off the list: one who declined stays.
  bool canRemove(Id id) =>
      entries.any((e) => e.participationId == id && e.counts);

  void remove(Id id) {
    if (!canRemove(id)) return;
    history.add(ReFlightDrawAction.removed(id));
    entries.removeWhere((e) => e.participationId == id);
  }

  /// Forgets the "Add Random" calls when one of them no longer picks the same
  /// pilot from the pilots who can be drawn now, since the group could not be
  /// created with it. Pilots the director granted or who declined stay listed
  /// as added by hand; the others drawn are removed. True when some were.
  bool dropStaleDraws() {
    if (_repeats()) return false;
    final before = entries.length;
    entries.removeWhere(
      (e) =>
          e.drawPosition != null &&
          (e.choice == null || e.choice == ReFlightDrawChoice.accepts),
    );
    for (final (index, e) in entries.indexed) {
      if (e.drawPosition == null) continue;
      entries[index] = DraftEntry(
        e.participationId,
        DraftSource.search,
        choice: e.choice,
      );
    }
    _restartHistory();
    return entries.length < before;
  }

  /// Whether the history still plays through: every pilot in it is known and
  /// every "Add Random" call picks the same pilot.
  bool _repeats() {
    if (history.any((a) => !_pilots.containsKey(a.participationId))) {
      return false;
    }
    try {
      replayReFlightDraw(
        history,
        pilots: pilots,
        seed: seed,
        maximumSize: maximumSize,
        finished: false,
      );
    } on ContestStateError {
      return false;
    }
    return true;
  }

  /// The history of the list as it stands, with every pilot added by hand. It
  /// still records who declined, so those pilots are not drawn again.
  void _restartHistory() {
    final declinedBefore = _everDeclined;
    history.clear();
    void declines(Id id) =>
        history.add(ReFlightDrawAction.chose(id, ReFlightDrawChoice.declines));
    for (final e in entries) {
      final id = e.participationId;
      history.add(ReFlightDrawAction.added(id));
      final choice = e.choice;
      if (declinedBefore.contains(id) &&
          choice != ReFlightDrawChoice.declines) {
        declines(id);
        if (choice != null) {
          history.add(ReFlightDrawAction.chose(id, choice));
        }
      } else if (choice != null && choice != ReFlightDrawChoice.granted) {
        history.add(ReFlightDrawAction.chose(id, choice));
      }
    }
    // Pilots who declined and were taken off after the choice was changed.
    for (final id in declinedBefore.difference(listed)) {
      if (!_pilots.containsKey(id)) continue;
      history.add(ReFlightDrawAction.added(id));
      declines(id);
      history
        ..add(ReFlightDrawAction.chose(id, ReFlightDrawChoice.accepts))
        ..add(ReFlightDrawAction.removed(id));
    }
  }

  /// Takes a newer reading of the round, keeping what still applies.
  void update({
    required int recommended,
    required int maximum,
    required Iterable<ReFlightDrawPilot> pilots,
  }) {
    final untouched = size == _startingSize;
    recommendedSize = recommended;
    maximumSize = maximum;
    _pilots = {for (final p in pilots) p.participationId: p};
    entries.removeWhere((e) => !_pilots.containsKey(e.participationId));
    size = untouched
        ? max(_startingSize, counted.length)
        : max(min(size, maximumSize), counted.length);
  }
}
