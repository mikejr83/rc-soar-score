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
    this.contested = const [],
    required this.notChecked,
    required this.skipped,
    this.rateLimited = false,
    this.unavailable = false,
  });

  /// The pilots a listed account was found for. An account can appear for
  /// more than one pilot; [PilotAccountStep] withdraws those across all
  /// searches of an import, since a rate limit can split them.
  final List<PilotAccountMatch> matches;

  /// Accounts a pilot fits among several, so it is offered none of them. They
  /// still count against another pilot that resolved to one of them.
  final List<PilotAccountMatch> contested;

  /// The pilots left unchecked because the server refused more lookups
  /// ([rateLimited]) or a lookup failed ([unavailable] when the directory
  /// answered nothing). Searching them again later continues where this
  /// stopped.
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
/// tries the email first, asks every key a pilot has (two keys that name
/// different accounts offer none), and reports the pilots it did not reach.
class PilotAccountFinder {
  PilotAccountFinder(this.updates);

  final DirectoryUpdates updates;

  ApiClient get _hosted => updates.hostedClient;

  /// The longest value the directory's lookup accepts.
  static const maxKeyLength = 254;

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
    // A value the directory refuses for ever (too long) is not asked: asking
    // again could never succeed, and the pilot would stay unchecked. Such a
    // pilot counts among those not looked up.
    return text == null || text.isEmpty || text.length > maxKeyLength
        ? null
        : text;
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
    final contested = <PilotAccountMatch>[];
    // Pilots a lookup failed for (or was cut short for) are checked again by
    // the next search, not taken for pilots without an account.
    final retry = <ParticipantProfile>[];
    var rateLimited = false;
    var answered = false;
    var unavailable = false;
    var reached = 0;
    for (; reached < todo.length; reached++) {
      final profile = todo[reached];
      final outcome = await _lookUp(profile);
      if (outcome.rateLimited) {
        rateLimited = true;
        break;
      }
      if (outcome.answered) answered = true;
      for (final candidate in outcome.contested) {
        contested.add(PilotAccountMatch(profile: profile, entry: candidate));
      }
      final entry = outcome.entry;
      if (entry != null) {
        found.add(PilotAccountMatch(profile: profile, entry: entry));
      } else if (outcome.failure != null) {
        retry.add(profile);
        // A directory that has answered nothing yet is down: stop here
        // instead of asking it for every other pilot.
        if (!answered) {
          unavailable = true;
          reached++;
          break;
        }
      }
    }
    final left = {...retry, ...todo.sublist(reached)};
    return PilotAccountSearch(
      matches: found,
      contested: contested,
      notChecked: [
        for (final p in todo)
          if (left.contains(p)) p,
      ],
      skipped: skipped,
      rateLimited: rateLimited,
      unavailable: unavailable,
    );
  }

  Future<_Lookup> _lookUp(ParticipantProfile profile) async {
    Object? failure;
    var answered = false;
    // Every identifier the pilot has is asked, so two identifiers that point
    // at different accounts are noticed instead of the first one winning. The
    // accounts of every successful lookup are kept, the ambiguous ones too.
    final distinct = <String, DirectoryMatchDto>{};
    var ambiguous = false;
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
        // The directory refuses this value for ever: asking again cannot
        // help, so it is left out instead of kept for a retry.
        if (e.statusCode == 400) continue;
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
      // Two listed pilots of the profile's name (a shared ID) are offered to
      // no one, but both still count against other pilots' matches.
      if (adopted.length > 1) ambiguous = true;
      for (final entry in adopted) {
        distinct[entry.entryId.value] = entry;
      }
    }
    // Identifiers that disagree on the account: offered to no one.
    if (ambiguous || distinct.length > 1) {
      return _Lookup(answered: true, contested: distinct.values.toList());
    }
    // An identifier that could not be asked may name a different account, so
    // nothing is offered yet: the pilot is kept to check again.
    if (distinct.isEmpty || failure != null) {
      return _Lookup(answered: answered, failure: failure);
    }
    final entry = distinct.values.single;
    final copied = entry.copiedProfileId;
    if (copied != null) {
      // Already a copy of this director's: known from another device, so
      // this device learns it, and nothing is offered.
      if (copied == profile.id) {
        await updates.recordEntryForProfile(entry.entryId, profile.id);
      }
      return const _Lookup(answered: true);
    }
    return _Lookup(answered: true, entry: entry);
  }

  /// A listed entry is the pilot's when the full names are the same, and
  /// when an ID several listed pilots hold (different countries) is not the
  /// only thing it rests on: the countries must not differ.
  static bool _adopts(ParticipantProfile profile, DirectoryMatchDto entry) {
    if (!DirectoryUpdates.nameMatches(profile, entry)) return false;
    final a = _country(profile.country);
    final b = _country(entry.country);
    // Only two countries both recognised, and different, tell pilots apart: a
    // value that cannot be read reliably never excludes an account.
    final differ = a != null && b != null && a != b;
    return !(entry.sharedKey && differ);
  }

  /// A country as one comparable value: a name ("United States"), an alias
  /// ("USA"), an IOC code ("HUN") or the ISO two-letter code ("US") are the
  /// same country. Null when the text is blank or no table knows the country.
  static String? _country(String? text) {
    final trimmed = text?.trim();
    if (trimmed == null || trimmed.isEmpty) return null;
    final name = resolveCountryName(trimmed) ?? trimmed;
    final code = CountryLocale.codeFor(trimmed) ?? CountryLocale.codeFor(name);
    if (code != null) return code;
    // Known to the import's country list but not to the locale list.
    return resolveCountryName(trimmed) == null ? null : name.toLowerCase();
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
  const _Lookup({
    this.entry,
    this.failure,
    this.answered = false,
    this.contested = const [],
  }) : rateLimited = false;

  const _Lookup.rateLimited()
    : entry = null,
      failure = null,
      answered = false,
      contested = const [],
      rateLimited = true;

  final DirectoryMatchDto? entry;
  final Object? failure;
  final bool answered;
  final bool rateLimited;

  /// Accounts the pilot fits but is offered none of, because it fits several.
  final List<DirectoryMatchDto> contested;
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

  /// Directory entry id -> the pilot it was offered for, kept across
  /// searches (also for linked ones) so an account two pilots of one import
  /// resolve to is offered for neither, even when a rate limit split their
  /// lookups.
  final Map<String, Id> _holders = {};
  final Set<String> _ambiguous = {};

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
    for (final m in result.contested) {
      final entry = m.entry.entryId.value;
      final holder = _holders[entry];
      if (holder != null && holder != m.profile.id) _ambiguous.add(entry);
      _holders.putIfAbsent(entry, () => m.profile.id);
    }
    for (final m in result.matches) {
      final entry = m.entry.entryId.value;
      final holder = _holders[entry];
      if (holder != null && holder != m.profile.id) {
        // Another pilot of this import already resolved to this account (in
        // this search or an earlier one): neither is known to be the pilot.
        _ambiguous.add(entry);
        continue;
      }
      _holders[entry] = m.profile.id;
      _matches.add(m);
      _chosen.add(m.profile.id);
    }
    // Withdraw what an account found twice had offered, unless it is linked.
    _matches.removeWhere((m) {
      final withdrawn = _ambiguous.contains(m.entry.entryId.value);
      if (withdrawn) _chosen.remove(m.profile.id);
      return withdrawn;
    });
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
