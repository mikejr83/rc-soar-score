import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:soar_score_api/soar_score_api.dart';
import 'package:soar_score_core/soar_score_core.dart';
import 'package:soar_score_ui_storage/soar_score_ui_storage.dart';
import 'package:soar_score_contest/services/participants/directory_pilot_source.dart';
import 'package:soar_score_contest/services/participants/directory_updates.dart';

final _entryA = Id.parse('019c0000-0000-7000-8000-0000000000a1');
final _entryB = Id.parse('019c0000-0000-7000-8000-0000000000b1');
final _profileId = Id.parse('019c0000-0000-7000-8000-0000000000c1');
final _profileId2 = Id.parse('019c0000-0000-7000-8000-0000000000c2');

Map<String, Object?> _match(
  Id id,
  String first, {
  String? email,
  String? club,
  String? city,
}) => {
  'entry_id': id.value,
  'first_name': first,
  'last_name': 'Pilot',
  'club': club ?? 'Soar Club',
  'fai_number': 'F1',
  'national_org_id': null,
  'city': city,
  'state': null,
  'country': null,
  'email': email,
  'email_available': true,
};

DirectoryMatchDto _dto(Map<String, Object?> json) =>
    DirectoryMatchDto.fromJson(Map<String, dynamic>.from(json));

String _stateOf(DirectoryCheckResult result) {
  if (result is DirectoryCheckResultUpdated) {
    return 'updated ${result.match.entryId.value}';
  }
  if (result is DirectoryCheckResultRateLimited) return 'rateLimited';
  if (result is DirectoryCheckResultUnavailable) {
    return 'unavailable ${result.error}';
  }
  return 'none';
}

DirectoryMatchDto? _matchOf(DirectoryCheckResult result) =>
    result is DirectoryCheckResultUpdated ? result.match : null;

/// The directory update checks for stored profiles and the editor (#651),
/// against a canned server.
void main() {
  late List<http.Request> hostedRequests;
  late List<http.Request> localRequests;
  late Map<String, List<Map<String, Object?>>> byKey;
  late Map<String, int> failKeys; // lookup key -> status to answer with
  late Map<String, Object?> refreshJson;
  late int refreshStatus; // 0: answers, else the status to fail with
  late Object? updateRefusal;

  DirectoryUpdates updates({LocalUiStore? store}) => DirectoryUpdates(
    hosted: ApiClient(
      baseUrl: Uri.parse('http://hosted.invalid'),
      tokenProvider: () async => 'token',
      httpClient: MockClient((request) async {
        hostedRequests.add(request);
        final path = request.url.path;
        if (path.endsWith('/directory/lookups')) {
          final body = jsonDecode(request.body) as Map<String, Object?>;
          final failure = failKeys[body['key']];
          if (failure != null) {
            return http.Response(
              jsonEncode({
                'error': {'code': 'rate_limited', 'message': 'slow down'},
              }),
              failure,
              headers: {'content-type': 'application/json'},
            );
          }
          return http.Response(
            jsonEncode({'results': byKey[body['key']] ?? const []}),
            200,
            headers: {'content-type': 'application/json'},
          );
        }
        if (path.endsWith('/directory/refreshes')) {
          if (refreshStatus != 0) {
            return http.Response(
              jsonEncode({
                'error': {'code': 'link_not_found', 'message': 'gone'},
              }),
              refreshStatus,
              headers: {'content-type': 'application/json'},
            );
          }
          return http.Response(
            jsonEncode(refreshJson),
            200,
            headers: {'content-type': 'application/json'},
          );
        }
        if (path.endsWith('/directory/copies')) {
          return http.Response(
            jsonEncode(_match(_entryA, 'Pat', email: 'pat@example.com')),
            200,
            headers: {'content-type': 'application/json'},
          );
        }
        return http.Response('unexpected path $path', 404);
      }),
    ),
    local: ApiClient(
      baseUrl: Uri.parse('http://local.invalid'),
      httpClient: MockClient((request) async {
        localRequests.add(request);
        final refusal = updateRefusal;
        if (request.method == 'PUT' && refusal != null) {
          updateRefusal = null;
          return http.Response(
            jsonEncode(refusal),
            409,
            headers: {'content-type': 'application/json'},
          );
        }
        final body = jsonDecode(request.body) as Map<String, Object?>;
        return http.Response(
          jsonEncode({
            'id': _profileId.value,
            'owner_account_id': Id.create().value,
            'first_name': body['first_name'],
            'last_name': body['last_name'],
            'club': body['club'],
            'fai_number': body['fai_number'],
            'national_org_id': body['national_org_id'],
            'city': body['city'],
            'state': body['state'],
            'country': body['country'],
            'email': body['email'],
            'revision': 1,
            'created_at': '2026-11-26T12:00:00Z',
            'updated_at': '2026-11-26T12:00:00Z',
          }),
          200,
          headers: {'content-type': 'application/json'},
        );
      }),
    ),
    store: store,
    accountId: 'dana',
  );

  ParticipantProfile profile({
    String? email,
    String? fai,
    String? national,
    String? club,
    String? city,
    Id? id,
  }) => ParticipantProfile(
    id: id ?? _profileId,
    ownerAccountId: Id.create(),
    firstName: 'Pat',
    lastName: 'Pilot',
    email: email,
    faiNumber: fai,
    nationalOrgId: national,
    club: club ?? 'Soar Club',
    city: city,
    createdAt: DateTime.utc(2026, 11, 1),
    updatedAt: DateTime.utc(2026, 11, 1),
  );

  List<String> keysAsked() => [
    for (final r in hostedRequests)
      if (r.url.path.endsWith('/directory/lookups'))
        (jsonDecode(r.body) as Map<String, Object?>)['key']! as String,
  ];

  setUp(() {
    hostedRequests = [];
    localRequests = [];
    byKey = {};
    failKeys = {};
    refreshJson = _match(_entryA, 'Pat');
    refreshStatus = 0;
    updateRefusal = null;
  });

  test('a known entry with newer details is offered', () async {
    final store = BackendLocalUiStore(MemoryLocalUiBackend());
    await store.set('dana', DirectoryPilotSource.copiesKey, {
      _entryA.value: _profileId.value,
    });
    final s = updates(store: store);
    // The pilot changed their club since the copy was made.
    refreshJson = {...refreshJson, 'club': 'New Club'};

    final result = await s.check(profile());

    expect(_stateOf(result), 'updated ${_entryA.value}');
    final updated = _matchOf(result)!;
    expect(updated.entryId, _entryA);
    expect(updated.firstName, 'Pat');
    expect(updated.club, 'New Club');
    // The refresh named the known entry and the profile.
    final refresh = hostedRequests.single;
    expect(refresh.url.path, endsWith('/directory/refreshes'));
    expect(jsonDecode(refresh.body), {
      'entry_id': _entryA.value,
      'profile_id': _profileId.value,
    });
  });

  test('a known entry with equal details is none', () async {
    final store = BackendLocalUiStore(MemoryLocalUiBackend());
    await store.set('dana', DirectoryPilotSource.copiesKey, {
      _entryA.value: _profileId.value,
    });
    final s = updates(store: store);
    // The profile mirrors the refreshed entry (FAI matches).
    final result = await s.check(profile(fai: 'F1'));

    expect(_stateOf(result), 'none');
    expect(hostedRequests.map((r) => r.url.path), hasLength(1));
    expect(hostedRequests.single.url.path, endsWith('/directory/refreshes'));
  });

  test(
    'a known entry that is no longer listed is none, knowledge kept',
    () async {
      final store = BackendLocalUiStore(MemoryLocalUiBackend());
      await store.set('dana', DirectoryPilotSource.copiesKey, {
        _entryA.value: _profileId.value,
      });
      final s = updates(store: store);
      refreshStatus = 404;

      final result = await s.check(profile());

      expect(_stateOf(result), 'none');
      expect(await s.entryIdForProfile(profile().id), _entryA.value);
    },
  );

  test('a known entry refused is rate limited', () async {
    final store = BackendLocalUiStore(MemoryLocalUiBackend());
    await store.set('dana', DirectoryPilotSource.copiesKey, {
      _entryA.value: _profileId.value,
    });
    final s = updates(store: store);
    refreshStatus = 429;

    final result = await s.check(profile());

    expect(_stateOf(result), 'rateLimited');
  });

  test('a known entry with a failed refresh is unavailable', () async {
    final store = BackendLocalUiStore(MemoryLocalUiBackend());
    await store.set('dana', DirectoryPilotSource.copiesKey, {
      _entryA.value: _profileId.value,
    });
    final s = updates(store: store);
    refreshStatus = 500;

    final result = await s.check(profile());

    expect(_stateOf(result), startsWith('unavailable'));
  });

  test('an unknown profile with one name-matching entry is adopted', () async {
    final store = BackendLocalUiStore(MemoryLocalUiBackend());
    byKey['email'] = [_match(_entryA, 'Pat')];
    final s = updates(store: store);

    // The profile's club is stale, so the listed entry differs.
    final result = await s.check(
      profile(email: 'pat@example.com', club: 'Old Club'),
    );

    expect(_stateOf(result), 'updated ${_entryA.value}');
    expect(await s.entryIdForProfile(profile().id), _entryA.value);
    expect(keysAsked(), ['email']);
  });

  test(
    'an unknown profile with one name-matching equal entry is none',
    () async {
      final store = BackendLocalUiStore(MemoryLocalUiBackend());
      byKey['email'] = [_match(_entryA, 'Pat')];
      final s = updates(store: store);

      // The profile mirrors the entry (email is never compared).
      final result = await s.check(
        profile(email: 'pat@example.com', fai: 'F1', club: 'Soar Club'),
      );

      expect(_stateOf(result), 'none');
      expect(await s.entryIdForProfile(profile().id), _entryA.value);
    },
  );

  test('a profile without a key makes no request', () async {
    final s = updates();

    final result = await s.check(profile());

    expect(_stateOf(result), 'none');
    expect(hostedRequests, isEmpty);
  });

  test(
    'two name-matching entries are ambiguous and nothing is recorded',
    () async {
      final store = BackendLocalUiStore(MemoryLocalUiBackend());
      byKey['fai_number'] = [
        _match(_entryA, 'Pat'),
        {..._match(_entryB, 'Pat'), 'club': 'Other Club'},
      ];
      final s = updates(store: store);

      final result = await s.check(profile(fai: 'F1'));

      expect(_stateOf(result), 'none');
      expect(await s.entryIdForProfile(profile().id), isNull);
      expect(keysAsked(), ['fai_number']);
    },
  );

  test('a lookup that finds nothing is none', () async {
    final store = BackendLocalUiStore(MemoryLocalUiBackend());
    final s = updates(store: store);

    final result = await s.check(profile(email: 'nobody@example.com'));

    expect(_stateOf(result), 'none');
    expect(await s.entryIdForProfile(profile().id), isNull);
    expect(keysAsked(), ['email']);
  });

  test('a refused lookup is rate limited', () async {
    failKeys['email'] = 429;
    final s = updates();

    final result = await s.check(profile(email: 'pat@example.com'));

    expect(_stateOf(result), 'rateLimited');
    expect(keysAsked(), ['email']);
  });

  test('a failed lookup with nothing found is unavailable', () async {
    failKeys['email'] = 500;
    final s = updates();

    final result = await s.check(profile(email: 'pat@example.com'));

    expect(_stateOf(result), startsWith('unavailable'));
  });

  test('a network error on a lookup is unavailable', () async {
    final s = DirectoryUpdates(
      hosted: ApiClient(
        baseUrl: Uri.parse('http://hosted.invalid'),
        httpClient: MockClient(
          (request) async => throw http.ClientException('offline', request.url),
        ),
      ),
      local: ApiClient(
        baseUrl: Uri.parse('http://local.invalid'),
        httpClient: MockClient(
          (request) async => throw http.ClientException('offline', request.url),
        ),
      ),
      store: BackendLocalUiStore(MemoryLocalUiBackend()),
      accountId: 'dana',
    );

    final result = await s.check(profile(email: 'pat@example.com'));

    expect(_stateOf(result), startsWith('unavailable'));
  });

  test('the typed check finds and does not record', () async {
    final store = BackendLocalUiStore(MemoryLocalUiBackend());
    byKey['email'] = [_match(_entryA, 'Pat')];
    final s = updates(store: store);

    final result = await s.checkTyped(
      firstName: 'Pat',
      lastName: 'Pilot',
      email: 'pat@example.com',
    );

    expect(_stateOf(result), 'updated ${_entryA.value}');
    expect(await DirectoryUpdates.remoteProfileIds(store, 'dana'), isEmpty);
    expect(keysAsked(), ['email']);
  });

  test('the typed check with no keys makes no request', () async {
    final s = updates();

    final result = await s.checkTyped(firstName: 'Pat', lastName: 'Pilot');

    expect(_stateOf(result), 'none');
    expect(hostedRequests, isEmpty);
  });

  test('apply without a link links first, then updates', () async {
    final s = updates();
    final before = profile(email: 'old@example.com');
    final entry = _dto(refreshJson);

    final after = await s.apply(before, entry, linked: false);

    final copy = hostedRequests.firstWhere(
      (r) => r.url.path.endsWith('/directory/copies'),
    );
    expect(jsonDecode(copy.body), {
      'entry_id': _entryA.value,
      'profile_id': _profileId.value,
    });
    final update = localRequests.single;
    expect(update.url.path, contains('/participants/${_profileId.value}'));
    final sent = jsonDecode(update.body) as Map<String, Object?>;
    expect(sent['email'], 'old@example.com');
    expect(sent['first_name'], 'Pat');
    expect(sent['club'], 'Soar Club');
    expect(after.email, 'old@example.com');
    expect(after.club, 'Soar Club');
    expect(after.firstName, 'Pat');
  });

  test('apply with a link updates only', () async {
    final s = updates();
    final before = profile(email: 'old@example.com');
    final entry = _dto(refreshJson);

    final after = await s.apply(before, entry, linked: true);

    expect(hostedRequests, isEmpty);
    final sent = jsonDecode(localRequests.single.body) as Map<String, Object?>;
    expect(sent['email'], 'old@example.com');
    expect(sent['first_name'], 'Pat');
    expect(after.email, 'old@example.com');
  });

  test('apply rethrows a stale revision refusal', () async {
    final s = updates();
    final before = profile(email: 'old@example.com');
    final entry = _dto(refreshJson);
    updateRefusal = {
      'error': {'code': 'stale_revision', 'message': 'changed'},
    };

    await expectLater(
      s.apply(before, entry, linked: true),
      throwsA(
        isA<ApiHttpError>().having((e) => e.statusCode, 'statusCode', 409),
      ),
    );
  });

  test('the remote profiles are the stored copies, else none', () async {
    final store = BackendLocalUiStore(MemoryLocalUiBackend());
    expect(await DirectoryUpdates.remoteProfileIds(store, 'dana'), isEmpty);
    await store.set('dana', DirectoryPilotSource.copiesKey, {
      _entryA.value: _profileId.value,
      _entryB.value: _profileId2.value,
    });
    expect(await DirectoryUpdates.remoteProfileIds(store, 'dana'), {
      _profileId.value,
      _profileId2.value,
    });
    // Another account's copies are not these.
    expect(await DirectoryUpdates.remoteProfileIds(store, 'sam'), isEmpty);
    expect(await DirectoryUpdates.remoteProfileIds(null, 'dana'), isEmpty);
  });

  test('details and names compare trimmed and case-insensitively', () {
    ParticipantProfile variant({String? email, String? city}) =>
        ParticipantProfile(
          id: _profileId,
          ownerAccountId: Id.create(),
          firstName: ' Pat ',
          lastName: 'pilot',
          club: null,
          faiNumber: ' f1 ',
          city: city ?? '  ',
          email: email,
          createdAt: DateTime.utc(2026, 11, 1),
          updatedAt: DateTime.utc(2026, 11, 1),
        );
    final base = variant();
    DirectoryMatchDto entry({String? city, String? club}) => DirectoryMatchDto(
      entryId: _entryA,
      firstName: 'pat',
      lastName: 'Pilot',
      club: club ?? '',
      faiNumber: 'F1',
      city: city,
      emailAvailable: true,
    );

    expect(DirectoryUpdates.nameMatches(base, entry()), isTrue);
    expect(DirectoryUpdates.detailsDiffer(base, entry()), isFalse);
    // A differing email never counts.
    expect(
      DirectoryUpdates.detailsDiffer(variant(email: 'a@example.com'), entry()),
      isFalse,
    );
    // A different city counts.
    expect(DirectoryUpdates.detailsDiffer(base, entry(city: 'Other')), isTrue);
    // A different club counts.
    expect(
      DirectoryUpdates.detailsDiffer(base, entry(club: 'Elsewhere')),
      isTrue,
    );
  });
}
