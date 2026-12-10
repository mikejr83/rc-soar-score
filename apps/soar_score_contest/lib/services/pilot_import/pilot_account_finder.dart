import 'package:flutter/foundation.dart';
import 'package:soar_score_api/soar_score_api.dart';
import 'package:soar_score_core/soar_score_core.dart';

import '../participants/directory_updates.dart';

/// A pilot of the director's list and the listed pilot account that is
/// probably the same person (#1154).
class PilotAccountMatch {
  const PilotAccountMatch({required this.profile, required this.entry});

  final ParticipantProfile profile;

  /// The listed directory entry: public details only, and the email only
  /// when the pilot chose to show it.
  final DirectoryMatchDto entry;
}

/// What a search of the directory found.
class PilotAccountSearch {
  const PilotAccountSearch({
    required this.matches,
    required this.notChecked,
    required this.skipped,
    this.rateLimited = false,
    this.unavailable = false,
  });

  /// The pilots a listed account was found for, one account each.
  final List<PilotAccountMatch> matches;

  /// The pilots left unchecked because the server refused more lookups
  /// ([rateLimited]) or could not be reached ([unavailable]). Searching them
  /// again later continues where this stopped.
  final List<ParticipantProfile> notChecked;

  /// How many pilots were not looked up at all: they hold no email, FAI
  /// number or national ID, or this device already knows them as linked.
  final int skipped;

  final bool rateLimited;
  final bool unavailable;
}

/// What linking the chosen accounts did.
class PilotAccountLinkResult {
  const PilotAccountLinkResult({
    required this.linked,
    required this.failed,
    required this.notTried,
  });

  final List<PilotAccountMatch> linked;

  /// Matches the server refused (the pilot stopped being listed, or the entry
  /// is linked elsewhere) or that failed.
  final List<PilotAccountMatch> failed;

  /// Matches left because the server refused more requests; choosing them
  /// again later continues.
  final List<PilotAccountMatch> notTried;
}

/// The optional "Find pilot accounts" step after a pilot import (#1154): looks
/// the imported pilots up in the pilot directory and links the ones the
/// director confirms.
///
/// It uses only the exact-key lookup of the directory (email, FAI number,
/// national ID), so the director learns of an account only when its pilot
/// chose to be listed. A listed entry counts when its full name is the
/// pilot's too (the rule of [DirectoryUpdates.check]). Linking is the
/// directory copy call alone; the director's own entry is never changed, and
/// newer details are offered later by the usual directory update notice.
///
/// The server limits how many lookups an account can make, so the search
/// tries the email first, stops at the first key that finds the pilot, and
/// reports the pilots it did not reach.
class PilotAccountFinder {
  PilotAccountFinder(this.updates);

  final DirectoryUpdates updates;

  ApiClient get _hosted => updates.hostedClient;

  static const _keys = [
    DirectoryLookupKeyDto.email,
    DirectoryLookupKeyDto.faiNumber,
    DirectoryLookupKeyDto.nationalOrgId,
  ];

  static String? _value(ParticipantProfile p, DirectoryLookupKeyDto key) {
    final raw = switch (key) {
      DirectoryLookupKeyDto.email => p.email,
      DirectoryLookupKeyDto.faiNumber => p.faiNumber,
      DirectoryLookupKeyDto.nationalOrgId => p.nationalOrgId,
    };
    final text = raw?.trim();
    return text == null || text.isEmpty ? null : text;
  }

  /// Whether [profile] holds a key the directory can be asked about.
  static bool hasKey(ParticipantProfile profile) =>
      _keys.any((k) => _value(profile, k) != null);

  /// Looks [profiles] up in the directory.
  Future<PilotAccountSearch> search(List<ParticipantProfile> profiles) async {
    final known = await DirectoryUpdates.remoteProfileIds(
      updates.store,
      updates.accountId,
    );
    final todo = <ParticipantProfile>[];
    var skipped = 0;
    for (final p in profiles) {
      if (hasKey(p) && !known.contains(p.id.value)) {
        todo.add(p);
      } else {
        skipped++;
      }
    }
    final found = <PilotAccountMatch>[];
    var rateLimited = false;
    var answered = false;
    Object? failure;
    var reached = 0;
    for (; reached < todo.length; reached++) {
      final profile = todo[reached];
      final outcome = await _lookUp(profile);
      if (outcome.rateLimited) {
        rateLimited = true;
        break;
      }
      if (outcome.answered) answered = true;
      if (outcome.failure != null) failure = outcome.failure;
      final entry = outcome.entry;
      if (entry != null) {
        found.add(PilotAccountMatch(profile: profile, entry: entry));
      }
    }
    // One account matched by two pilots says nothing about which is which.
    final byEntry = <String, int>{};
    for (final m in found) {
      byEntry.update(m.entry.entryId.value, (n) => n + 1, ifAbsent: () => 1);
    }
    final matches = [
      for (final m in found)
        if (byEntry[m.entry.entryId.value] == 1) m,
    ];
    final notChecked = todo.sublist(reached);
    return PilotAccountSearch(
      matches: matches,
      notChecked: notChecked,
      skipped: skipped,
      rateLimited: rateLimited,
      // Nothing could be asked at all: the directory cannot be reached.
      unavailable:
          !rateLimited && failure != null && !answered && todo.isNotEmpty,
    );
  }

  Future<_Lookup> _lookUp(ParticipantProfile profile) async {
    Object? failure;
    var answered = false;
    for (final key in _keys) {
      final value = _value(profile, key);
      if (value == null) continue;
      final DirectoryLookupResponse response;
      try {
        response = await _hosted.lookupDirectory(
          DirectoryLookupRequest(key: key, value: value),
        );
      } on ApiHttpError catch (e) {
        if (e.statusCode == 429) return const _Lookup.rateLimited();
        failure = e;
        continue;
      } on Object catch (e) {
        failure = e;
        continue;
      }
      answered = true;
      final adopted = [
        for (final entry in response.results)
          if (_adopts(profile, entry)) entry,
      ];
      if (adopted.isEmpty) continue;
      // Two listed pilots of the profile's name (a shared ID) are offered to
      // no one.
      if (adopted.length > 1) {
        return _Lookup(answered: true, failure: failure);
      }
      final entry = adopted.single;
      final copied = entry.copiedProfileId;
      if (copied != null) {
        // Already a copy of this director's: known from another device, so
        // this device learns it, and nothing is offered.
        if (copied == profile.id) {
          await updates.recordEntryForProfile(entry.entryId, profile.id);
        }
        return _Lookup(answered: true, failure: failure);
      }
      return _Lookup(answered: true, entry: entry);
    }
    return _Lookup(answered: answered, failure: failure);
  }

  /// A listed entry is the pilot's when the full names are the same, and
  /// when an ID several listed pilots hold (different countries) is not the
  /// only thing it rests on: the countries must not differ.
  static bool _adopts(ParticipantProfile profile, DirectoryMatchDto entry) {
    if (!DirectoryUpdates.nameMatches(profile, entry)) return false;
    final a = profile.country?.trim().toLowerCase();
    final b = entry.country?.trim().toLowerCase();
    final differ =
        a != null && b != null && a.isNotEmpty && b.isNotEmpty && a != b;
    return !(entry.sharedKey && differ);
  }

  /// Links the pilot accounts of [matches] to the director's entries, one
  /// directory copy each, and remembers them on this device so the entries
  /// show as remote.
  Future<PilotAccountLinkResult> link(List<PilotAccountMatch> matches) async {
    final linked = <PilotAccountMatch>[];
    final failed = <PilotAccountMatch>[];
    var index = 0;
    for (; index < matches.length; index++) {
      final m = matches[index];
      try {
        await _hosted.copyDirectoryEntry(
          DirectoryCopyRequest(
            entryId: m.entry.entryId,
            profileId: m.profile.id,
          ),
        );
      } on ApiHttpError catch (e) {
        if (e.statusCode == 429) break;
        failed.add(m);
        continue;
      } on Object {
        failed.add(m);
        continue;
      }
      await updates.recordEntryForProfile(m.entry.entryId, m.profile.id);
      linked.add(m);
    }
    return PilotAccountLinkResult(
      linked: linked,
      failed: failed,
      notTried: matches.sublist(index),
    );
  }
}

class _Lookup {
  const _Lookup({this.entry, this.failure, this.answered = false})
    : rateLimited = false;

  const _Lookup.rateLimited()
    : entry = null,
      failure = null,
      answered = false,
      rateLimited = true;

  final DirectoryMatchDto? entry;
  final Object? failure;
  final bool answered;
  final bool rateLimited;
}

/// Where the "Find pilot accounts" step is.
enum PilotAccountStage {
  /// The offer: nothing was asked yet.
  offer,
  searching,

  /// The search ended; see [PilotAccountStep.matches] and the notes.
  found,
  linking,

  /// Linking ended; see [PilotAccountStep.linkResult].
  linked,
}

/// The state of the "Find pilot accounts" step for the pilots [profiles] an
/// import saved. Holds no widgets, so it is tested on its own.
class PilotAccountStep extends ChangeNotifier {
  PilotAccountStep({required this.finder, required this.profiles})
    : _todo = profiles;

  final PilotAccountFinder finder;
  final List<ParticipantProfile> profiles;

  /// Whether any saved pilot has something the directory can be asked about.
  bool get offered => profiles.any(PilotAccountFinder.hasKey);

  List<ParticipantProfile> _todo;
  PilotAccountStage _stage = PilotAccountStage.offer;
  PilotAccountStage get stage => _stage;

  final List<PilotAccountMatch> _matches = [];
  List<PilotAccountMatch> get matches => List.unmodifiable(_matches);

  final Set<Id> _chosen = {};
  bool isChosen(PilotAccountMatch m) => _chosen.contains(m.profile.id);
  int get chosenCount => _chosen.length;

  List<ParticipantProfile> _notChecked = const [];

  /// Pilots the search did not reach.
  int get notChecked => _notChecked.length;

  int _skipped = 0;
  int get skipped => _skipped;

  bool _rateLimited = false;
  bool get rateLimited => _rateLimited;

  bool _unavailable = false;
  bool get unavailable => _unavailable;

  PilotAccountLinkResult? _linkResult;
  PilotAccountLinkResult? get linkResult => _linkResult;

  /// True while a request is running.
  bool get busy =>
      _stage == PilotAccountStage.searching ||
      _stage == PilotAccountStage.linking;

  bool _disposed = false;

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  void _set(PilotAccountStage stage) {
    _stage = stage;
    if (!_disposed) notifyListeners();
  }

  /// Searches the directory for the pilots not checked yet (all of them the
  /// first time).
  Future<void> search() async {
    if (busy) return;
    _set(PilotAccountStage.searching);
    final result = await finder.search(_todo);
    if (_disposed) return;
    for (final m in result.matches) {
      _matches.add(m);
      _chosen.add(m.profile.id);
    }
    _todo = result.notChecked;
    _notChecked = result.notChecked;
    _skipped += result.skipped;
    _rateLimited = result.rateLimited;
    _unavailable = result.unavailable;
    _set(PilotAccountStage.found);
  }

  void choose(PilotAccountMatch match, {required bool chosen}) {
    if (chosen) {
      _chosen.add(match.profile.id);
    } else {
      _chosen.remove(match.profile.id);
    }
    notifyListeners();
  }

  /// Links the chosen accounts. Those the server refused to take now stay
  /// listed so they can be tried again.
  Future<void> link() async {
    if (busy || _chosen.isEmpty) return;
    _set(PilotAccountStage.linking);
    final chosen = [
      for (final m in _matches)
        if (_chosen.contains(m.profile.id)) m,
    ];
    final result = await finder.link(chosen);
    if (_disposed) return;
    _linkResult = result;
    final done = {for (final m in result.linked) m.profile.id};
    _matches.removeWhere((m) => done.contains(m.profile.id));
    _chosen.removeAll(done);
    _set(PilotAccountStage.linked);
  }
}
