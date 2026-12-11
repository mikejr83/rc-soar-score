import 'package:soar_score_api/soar_score_api.dart';
import 'package:soar_score_core/soar_score_core.dart';
import 'package:soar_score_ui_storage/soar_score_ui_storage.dart';

import 'directory_pilot_source.dart';

/// The answer of one directory update check (#651).
sealed class DirectoryCheckResult {
  const DirectoryCheckResult();

  /// Nothing newer: the profile stands as it is.
  const factory DirectoryCheckResult.none() = DirectoryCheckResultNone;

  /// The listed entry carries newer details the director may take.
  factory DirectoryCheckResult.updated(DirectoryMatchDto match) =>
      DirectoryCheckResultUpdated(match);

  /// The server refused the lookup (too many, 429).
  const factory DirectoryCheckResult.rateLimited() =
      DirectoryCheckResultRateLimited;

  /// The check could not run; [error] is the failure.
  factory DirectoryCheckResult.unavailable(Object error) =>
      DirectoryCheckResultUnavailable(error);
}

/// The result of [DirectoryCheckResult.none]: nothing newer than the profile.
class DirectoryCheckResultNone extends DirectoryCheckResult {
  const DirectoryCheckResultNone();
}

/// The result of [DirectoryCheckResult.updated]: [match] carries newer details
/// the director may take.
class DirectoryCheckResultUpdated extends DirectoryCheckResult {
  const DirectoryCheckResultUpdated(this.match);

  final DirectoryMatchDto match;
}

/// The result of [DirectoryCheckResult.rateLimited]: the server refused the
/// lookup (too many, 429).
class DirectoryCheckResultRateLimited extends DirectoryCheckResult {
  const DirectoryCheckResultRateLimited();
}

/// The result of [DirectoryCheckResult.unavailable]: the check failed with
/// [error].
class DirectoryCheckResultUnavailable extends DirectoryCheckResult {
  const DirectoryCheckResultUnavailable(this.error);

  final Object error;
}

/// The directory update checks for a signed-in director's profiles (#651):
/// a stored profile is checked against the online pilot directory, and the
/// check for a profile being created, before it has an id.
class DirectoryUpdates {
  DirectoryUpdates({
    required this.hosted,
    required this.local,
    required this.store,
    required this.accountId,
  });

  /// The client of the hosted server (the directory lives there).
  ApiClient get hostedClient => hosted;

  /// The client of the hosted server (the directory lives there).
  final ApiClient hosted;

  /// The client of the director's own data.
  final ApiClient local;

  /// The UI-only store that holds the account's directory copies, or none.
  final LocalUiStore? store;

  final String accountId;

  /// The directory entry id this device knows [profileId] to be a copy of,
  /// or null. The knowledge lives in [DirectoryPilotSource.copiesKey]
  /// (entry id -> profile id, per account).
  Future<String?> entryIdForProfile(Id profileId) async {
    final copies = await store?.get(accountId, DirectoryPilotSource.copiesKey);
    for (final e in (copies ?? const <String, String>{}).entries) {
      if (e.value == profileId.value) return e.key;
    }
    return null;
  }

  /// Records the knowledge that [profileId] is a copy of [entryId], in the
  /// account's [DirectoryPilotSource.copiesKey].
  Future<void> recordEntryForProfile(Id entryId, Id profileId) =>
      _remember(entryId, profileId);

  /// The profile ids this device knows to be directory matches, for the
  /// Local/Remote labels: the values of the account's [DirectoryPilotSource
  /// .copiesKey]. Makes no network request.
  static Future<Set<String>> remoteProfileIds(
    LocalUiStore? store,
    String accountId,
  ) async {
    final copies = await store?.get(accountId, DirectoryPilotSource.copiesKey);
    return (copies ?? const <String, String>{}).values.toSet();
  }

  /// Checks the stored [profile] against the directory.
  ///
  /// A known entry (one [entryIdForProfile] names) is refreshed through the
  /// hosted server: a 404 keeps the knowledge and yields [DirectoryCheckResult
  /// .none]; a 429 yields [DirectoryCheckResult.rateLimited]; another failure
  /// yields [DirectoryCheckResult.unavailable].
  ///
  /// An unknown profile is looked up by every key it has (email, FAI number,
  /// national organization id), a listed entry is adopted only when its full
  /// name matches the profile's, and one adopted match is remembered in
  /// [DirectoryPilotSource.copiesKey] so the profile is Remote from then on.
  /// Two adopted matches (a shared ID held by pilots with the same name) are
  /// offered to no one and nothing is remembered.
  Future<DirectoryCheckResult> check(ParticipantProfile profile) async {
    final entryId = await entryIdForProfile(profile.id);
    if (entryId != null) {
      final DirectoryMatchDto fresh;
      try {
        fresh = await hosted.refreshDirectoryEntry(
          DirectoryCopyRequest(
            entryId: Id.parse(entryId),
            profileId: profile.id,
          ),
        );
      } on ApiHttpError catch (e) {
        // The entry is no longer listed, or the profile has not synced yet:
        // the knowledge stands.
        if (e.statusCode == 404) return const DirectoryCheckResult.none();
        return _failure(e);
      } on Object catch (e) {
        return DirectoryCheckResult.unavailable(e);
      }
      return detailsDiffer(profile, fresh)
          ? DirectoryCheckResult.updated(fresh)
          : const DirectoryCheckResult.none();
    }
    final outcome = await _lookUp(
      profile,
      profile.email,
      profile.faiNumber,
      profile.nationalOrgId,
    );
    return _resolve(outcome, record: true);
  }

  /// The check for a profile being created in the editor: find a listed
  /// entry by the typed keys and adopt it by name match as [check] does,
  /// without recording the knowledge (the profile id does not exist yet; the
  /// caller records it after the save).
  Future<DirectoryCheckResult> checkTyped({
    required String firstName,
    required String lastName,
    String? email,
    String? faiNumber,
    String? nationalOrgId,
  }) async {
    final outcome = await _lookUp(
      ParticipantProfile(
        id: Id.create(),
        ownerAccountId: Id.create(),
        firstName: firstName.trim(),
        lastName: lastName.trim(),
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
      email?.trim(),
      faiNumber?.trim(),
      nationalOrgId?.trim(),
    );
    return _resolve(outcome, record: false);
  }

  /// Looks [profile] up by every key that is present and resolves the
  /// matches: one name-matched listed entry is adopted, two or more
  /// name-matched entries are ambiguous, and a non-429 failure with nothing
  /// found is unavailable.
  Future<_Outcome> _lookUp(
    ParticipantProfile profile,
    String? email,
    String? faiNumber,
    String? nationalOrgId,
  ) async {
    final values = <DirectoryLookupKeyDto, String>{};
    final emailText = email ?? '';
    final faiText = faiNumber ?? '';
    final nationalText = nationalOrgId ?? '';
    if (emailText.trim().isNotEmpty) {
      values[DirectoryLookupKeyDto.email] = emailText;
    }
    if (faiText.trim().isNotEmpty) {
      values[DirectoryLookupKeyDto.faiNumber] = faiText;
    }
    if (nationalText.trim().isNotEmpty) {
      values[DirectoryLookupKeyDto.nationalOrgId] = nationalText;
    }
    if (values.isEmpty) return const _NotFound(null);
    final found = <DirectoryMatchDto>{};
    Object? failure;
    for (final e in values.entries) {
      final DirectoryLookupResponse response;
      try {
        response = await hosted.lookupDirectory(
          DirectoryLookupRequest(key: e.key, value: e.value),
        );
      } on Object catch (err) {
        failure = _worse(failure, err);
        if (_isRateLimit(err)) return const _RateLimited();
        continue;
      }
      found.addAll(response.results);
    }
    final adopted = [
      for (final entry in found)
        if (nameMatches(profile, entry)) entry,
    ];
    if (adopted.isEmpty) {
      if (failure != null && _isRateLimit(failure)) {
        return const _RateLimited();
      }
      return _NotFound(failure);
    }
    if (adopted.length > 1) return _NotFound(failure);
    return _Adopted(profile, adopted.single);
  }

  Future<void> _remember(Id entryId, Id profileId) async {
    final kept = store;
    if (kept == null) return;
    final copies = {
      ...await kept.get(accountId, DirectoryPilotSource.copiesKey),
    };
    copies[entryId.value] = profileId.value;
    await kept.set(accountId, DirectoryPilotSource.copiesKey, copies);
  }

  Future<DirectoryCheckResult> _resolve(
    _Outcome outcome, {
    required bool record,
  }) async {
    if (outcome is _RateLimited) {
      return const DirectoryCheckResult.rateLimited();
    }
    if (outcome is _Adopted) {
      if (record) {
        await _remember(outcome.entry.entryId, outcome.profile.id);
      }
      return detailsDiffer(outcome.profile, outcome.entry)
          ? DirectoryCheckResult.updated(outcome.entry)
          : const DirectoryCheckResult.none();
    }
    if (outcome is _NotFound) {
      final error = outcome.error;
      if (error != null) return DirectoryCheckResult.unavailable(error);
    }
    return const DirectoryCheckResult.none();
  }

  /// Details the entry and the profile are compared on: first name, last
  /// name, club, FAI number, national organization id, city, state, country.
  /// Each value trimmed; null and empty are equal; the comparison is
  /// case-insensitive. The email is never compared.
  static bool detailsDiffer(
    ParticipantProfile profile,
    DirectoryMatchDto entry,
  ) {
    return _differs(profile.firstName, entry.firstName) ||
        _differs(profile.lastName, entry.lastName) ||
        _differs(profile.club, entry.club) ||
        _differs(profile.faiNumber, entry.faiNumber) ||
        _differs(profile.nationalOrgId, entry.nationalOrgId) ||
        _differs(profile.city, entry.city) ||
        _differs(profile.state, entry.state) ||
        _differs(profile.country, entry.country);
  }

  /// Whether the listed entry's full name is the profile's: both trimmed and
  /// compared case-insensitively.
  static bool nameMatches(ParticipantProfile profile, DirectoryMatchDto entry) {
    return _normalized('${profile.firstName} ${profile.lastName}') ==
        _normalized('${entry.firstName} ${entry.lastName}');
  }

  /// Applies the [entry]'s details to [profile]: when [linked] is false, the
  /// pilot's account is linked to the profile first (idempotent) and the
  /// details it returns are used, then the profile is updated with the
  /// entry's details and its own email unchanged (never the entry's). A 409
  /// from the update is rethrown as-is so the caller can run its conflict
  /// flow.
  Future<ParticipantProfile> apply(
    ParticipantProfile profile,
    DirectoryMatchDto entry, {
    required bool linked,
  }) async {
    DirectoryMatchDto details = entry;
    if (!linked) {
      details = await hosted.copyDirectoryEntry(
        DirectoryCopyRequest(entryId: entry.entryId, profileId: profile.id),
      );
    }
    return local.updateParticipant(
      profile.id,
      UpdateParticipantRequest(
        baseRevision: profile.revision,
        firstName: details.firstName.trim(),
        lastName: details.lastName.trim(),
        email: profile.email,
        club: details.club?.trim(),
        faiNumber: details.faiNumber?.trim(),
        nationalOrgId: details.nationalOrgId?.trim(),
        city: details.city?.trim(),
        state: details.state?.trim(),
        country: details.country?.trim(),
      ),
    );
  }

  static String? _blank(String? value) {
    final trimmed = value?.trim();
    return trimmed == null || trimmed.isEmpty ? null : trimmed;
  }

  static String _normalized(String? value) =>
      _blank(value)?.toLowerCase() ?? '';

  static bool _differs(String? a, String? b) =>
      _normalized(a) != _normalized(b);

  static bool _isRateLimit(Object e) =>
      e is ApiHttpError && e.statusCode == 429;

  /// The failure worth reporting: a rate limit over any other.
  static Object _worse(Object? earlier, Object e) =>
      earlier != null && _isRateLimit(earlier) ? earlier : e;

  static DirectoryCheckResult _failure(Object e) => _isRateLimit(e)
      ? const DirectoryCheckResult.rateLimited()
      : DirectoryCheckResult.unavailable(e);
}

/// The outcome of a directory lookup for an unknown profile.
sealed class _Outcome {
  const _Outcome();
}

/// Nothing listed (or ambiguous); [error] is a non-429 failure that kept the
/// match from being reported.
class _NotFound extends _Outcome {
  const _NotFound(this.error);

  final Object? error;
}

/// A lookup was refused (too many, 429).
class _RateLimited extends _Outcome {
  const _RateLimited();
}

/// One listed entry whose name matches the profile.
class _Adopted extends _Outcome {
  const _Adopted(this.profile, this.entry);

  final ParticipantProfile profile;
  final DirectoryMatchDto entry;
}
