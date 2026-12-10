import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:soar_score_api/soar_score_api.dart';
import 'package:soar_score_contest/services/participants/directory_pilot_source.dart';
import 'package:soar_score_contest/services/participants/directory_updates.dart';
import 'package:soar_score_contest/services/pilot_import/pilot_account_finder.dart';
import 'package:soar_score_core/soar_score_core.dart';
import 'package:soar_score_ui_storage/soar_score_ui_storage.dart';

Id _entry(int n) => Id.parse('019c0000-0000-7000-8000-0000000000e$n');

Map<String, Object?> _listed(
  int n,
  String first,
  String last, {
  String? country,
  bool shared = false,
  Id? copiedProfileId,
}) => {
  'entry_id': _entry(n).value,
  'first_name': first,
  'last_name': last,
  'club': 'Soar Club',
  'fai_number': null,
  'national_org_id': null,
  'city': null,
  'state': null,
  'country': country,
  'email': null,
  'email_available': false,
  'shared_key': shared,
  'copied_profile_id': copiedProfileId?.value,
};

ParticipantProfile _pilot(
  String first,
  String last, {
  String? email,
  String? fai,
  String? country,
}) => ParticipantProfile(
  id: Id.create(),
  ownerAccountId: Id.create(),
  firstName: first,
  lastName: last,
  email: email,
  faiNumber: fai,
  country: country,
  createdAt: DateTime.utc(2026, 12),
  updatedAt: DateTime.utc(2026, 12),
);

/// The "Find pilot accounts" step after a CSV pilot import (#1154), against a
/// canned directory.
void main() {
  late List<({String key, String value})> lookups;
  late List<Map<String, Object?>> copies;
  late Map<String, List<Map<String, Object?>>> byValue;
  late int lookupStatus; // 0 answers; else the status of every lookup
  late int lookupsBeforeLimit; // lookups answered before a 429
  late Map<String, int> copyStatus; // entry id -> status to answer with
  late LocalUiStore store;
  late Set<String> failValues; // lookup values answered with 503

  PilotAccountFinder finder() => PilotAccountFinder(
    DirectoryUpdates(
      hosted: ApiClient(
        baseUrl: Uri.parse('http://hosted.invalid'),
        tokenProvider: () async => 'token',
        httpClient: MockClient((request) async {
          http.Response json(Object body, int status) => http.Response(
            jsonEncode(body),
            status,
            headers: {'content-type': 'application/json'},
          );
          final body = jsonDecode(request.body) as Map<String, Object?>;
          if (request.url.path.endsWith('/directory/lookups')) {
            lookups.add((
              key: body['key']! as String,
              value: body['value']! as String,
            ));
            if (lookupsBeforeLimit >= 0 &&
                lookups.length > lookupsBeforeLimit) {
              return json({
                'error': {'code': 'rate_limited', 'message': 'slow'},
              }, 429);
            }
            if (lookupStatus != 0 || failValues.contains(body['value'])) {
              return json({
                'error': {'code': 'boom', 'message': 'boom'},
              }, lookupStatus == 0 ? 503 : lookupStatus);
            }
            return json({'results': byValue[body['value']] ?? const []}, 200);
          }
          copies.add(body);
          final status = copyStatus[body['entry_id']] ?? 200;
          if (status != 200) {
            return json({
              'error': {'code': 'x', 'message': 'x'},
            }, status);
          }
          return json(_listed(1, 'A', 'B'), 200);
        }),
      ),
      local: ApiClient(
        baseUrl: Uri.parse('http://local.invalid'),
        tokenProvider: () async => 'token',
        httpClient: MockClient((_) async => http.Response('{}', 500)),
      ),
      store: store,
      accountId: 'dana',
    ),
  );

  setUp(() {
    lookups = [];
    copies = [];
    byValue = {};
    lookupStatus = 0;
    failValues = {};
    lookupsBeforeLimit = -1;
    copyStatus = {};
    store = BackendLocalUiStore(MemoryLocalUiBackend());
  });

  test('a listed pilot with the same name and email is found', () async {
    final pat = _pilot('Pat', 'Pilot', email: 'pat@example.com');
    byValue['pat@example.com'] = [_listed(1, 'Pat', 'Pilot')];
    final result = await finder().search([pat]);
    expect(result.matches.single.profile, pat);
    expect(result.matches.single.entry.entryId, _entry(1));
    expect(result.notChecked, isEmpty);
    expect(result.rateLimited, isFalse);
  });

  test('every key is asked, and one account found twice is offered', () async {
    final pat = _pilot('Pat', 'Pilot', email: 'pat@example.com', fai: 'F1');
    byValue['pat@example.com'] = [_listed(1, 'Pat', 'Pilot')];
    byValue['F1'] = [_listed(1, 'Pat', 'Pilot')];
    final result = await finder().search([pat]);
    expect(lookups.map((l) => l.key), ['email', 'fai_number']);
    expect(result.matches, hasLength(1));
  });

  test('keys that point at different accounts offer none', () async {
    final pat = _pilot('Pat', 'Pilot', email: 'pat@example.com', fai: 'F1');
    byValue['pat@example.com'] = [_listed(1, 'Pat', 'Pilot')];
    byValue['F1'] = [_listed(2, 'Pat', 'Pilot')];
    final result = await finder().search([pat]);
    expect(result.matches, isEmpty);
    expect(result.notChecked, isEmpty);
  });

  test('a pilot the email does not find is asked by the other keys', () async {
    final pat = _pilot('Pat', 'Pilot', email: 'pat@example.com', fai: 'F1');
    byValue['F1'] = [_listed(1, 'Pat', 'Pilot')];
    final result = await finder().search([pat]);
    expect(lookups.map((l) => l.key), ['email', 'fai_number']);
    expect(result.matches, hasLength(1));
  });

  test('USA and United States are the same country for a shared ID', () async {
    final pat = _pilot(
      'Pat',
      'Pilot',
      email: 'pat@example.com',
      country: 'United States',
    );
    byValue['pat@example.com'] = [
      _listed(1, 'Pat', 'Pilot', country: 'USA', shared: true),
      _listed(2, 'Pat', 'Pilot', country: 'United States', shared: true),
    ];
    final result = await finder().search([pat]);
    // Both candidates stay in the ambiguity check, so none is offered.
    expect(result.matches, isEmpty);
    expect(result.contested, hasLength(2));
  });

  test(
    'an email match with a failed FAI lookup is kept to check again',
    () async {
      final pat = _pilot('Pat', 'Pilot', email: 'pat@example.com', fai: 'F1');
      byValue['pat@example.com'] = [_listed(1, 'Pat', 'Pilot')];
      failValues = {'F1'};
      final result = await finder().search([pat]);
      expect(result.matches, isEmpty);
      expect(result.notChecked, [pat]);
      failValues = {};
      final again = await finder().search([pat]);
      expect(again.matches, hasLength(1));
    },
  );

  test('a value longer than the directory accepts is not asked', () async {
    final long = 'N' * 255;
    final pat = _pilot('Pat', 'Pilot', email: 'pat@example.com');
    final lee = ParticipantProfile(
      id: Id.create(),
      ownerAccountId: Id.create(),
      firstName: 'Lee',
      lastName: 'Long',
      nationalOrgId: long,
      createdAt: DateTime.utc(2026, 12),
      updatedAt: DateTime.utc(2026, 12),
    );
    byValue['pat@example.com'] = [_listed(1, 'Pat', 'Pilot')];
    final result = await finder().search([pat, lee]);
    expect(lookups.map((l) => l.value), ['pat@example.com']);
    expect(result.skipped, 1);
    expect(result.notChecked, isEmpty);
    expect(result.matches, hasLength(1));
  });

  test('US and United States are the same country for a shared ID', () async {
    final pat = _pilot(
      'Pat',
      'Pilot',
      email: 'pat@example.com',
      country: 'United States',
    );
    byValue['pat@example.com'] = [
      _listed(1, 'Pat', 'Pilot', country: 'US', shared: true),
      _listed(2, 'Pat', 'Pilot', country: 'USA', shared: true),
    ];
    final result = await finder().search([pat]);
    expect(result.matches, isEmpty);
    expect(result.contested, hasLength(2));
  });

  test('an account found by email still counts when a later key is '
      'ambiguous', () async {
    final a = _pilot('Pat', 'Pilot', email: 'a@example.com');
    final b = _pilot('Pat', 'Pilot', email: 'b@example.com', fai: 'F1');
    byValue['a@example.com'] = [_listed(1, 'Pat', 'Pilot')];
    byValue['b@example.com'] = [_listed(1, 'Pat', 'Pilot')];
    byValue['F1'] = [_listed(2, 'Pat', 'Pilot'), _listed(3, 'Pat', 'Pilot')];
    final step = PilotAccountStep(finder: finder(), profiles: [a, b]);
    addTearDown(step.dispose);
    await step.search();
    expect(step.matches, isEmpty);
    expect(step.chosenCount, 0);
  });

  test('HUN and Hungary are the same country for a shared ID', () async {
    final pat = _pilot(
      'Pat',
      'Pilot',
      email: 'pat@example.com',
      country: 'Hungary',
    );
    byValue['pat@example.com'] = [
      _listed(1, 'Pat', 'Pilot', country: 'HUN', shared: true),
      _listed(2, 'Pat', 'Pilot', shared: true),
    ];
    final result = await finder().search([pat]);
    expect(result.matches, isEmpty);
    expect(result.contested, hasLength(2));
  });

  test('a country no list knows never excludes an account', () async {
    final pat = _pilot(
      'Pat',
      'Pilot',
      email: 'pat@example.com',
      country: 'Narnia',
    );
    byValue['pat@example.com'] = [
      _listed(1, 'Pat', 'Pilot', country: 'Atlantis', shared: true),
    ];
    final result = await finder().search([pat]);
    expect(result.matches, hasLength(1));
  });

  test('another name on the listed entry is not the pilot', () async {
    final pat = _pilot('Pat', 'Pilot', email: 'pat@example.com');
    byValue['pat@example.com'] = [_listed(1, 'Sam', 'Someone')];
    final result = await finder().search([pat]);
    expect(result.matches, isEmpty);
  });

  test(
    'two listed pilots of the pilot\'s name are offered to no one',
    () async {
      final pat = _pilot('Pat', 'Pilot', fai: 'F1');
      byValue['F1'] = [
        _listed(1, 'Pat', 'Pilot', country: 'US', shared: true),
        _listed(2, 'Pat', 'Pilot', country: 'CA', shared: true),
      ];
      expect((await finder().search([pat])).matches, isEmpty);
    },
  );

  test('an ID several pilots hold does not cross countries', () async {
    final pat = _pilot('Pat', 'Pilot', fai: 'F1', country: 'Canada');
    byValue['F1'] = [
      _listed(1, 'Pat', 'Pilot', country: 'United States', shared: true),
    ];
    expect((await finder().search([pat])).matches, isEmpty);
  });

  test(
    'pilots without a key or already known as linked are not asked',
    () async {
      final nokey = _pilot('No', 'Key');
      final known = _pilot('Kay', 'Known', email: 'k@example.com');
      await store.set('dana', DirectoryPilotSource.copiesKey, {
        _entry(9).value: known.id.value,
      });
      final fresh = _pilot('Pat', 'Pilot', email: 'pat@example.com');
      final result = await finder().search([nokey, known, fresh]);
      expect(result.skipped, 2);
      expect(lookups.map((l) => l.value), ['pat@example.com']);
    },
  );

  test(
    'an account already linked from another device is only learned',
    () async {
      final pat = _pilot('Pat', 'Pilot', email: 'pat@example.com');
      byValue['pat@example.com'] = [
        _listed(1, 'Pat', 'Pilot', copiedProfileId: pat.id),
      ];
      final result = await finder().search([pat]);
      expect(result.matches, isEmpty);
      final copiesOnDevice = await store.get(
        'dana',
        DirectoryPilotSource.copiesKey,
      );
      expect(copiesOnDevice[_entry(1).value], pat.id.value);
    },
  );

  test('a refused lookup stops the search and names the pilots left', () async {
    final pilots = [
      for (var i = 0; i < 4; i++)
        _pilot('P$i', 'Pilot', email: 'p$i@example.com'),
    ];
    for (var i = 0; i < 4; i++) {
      byValue['p$i@example.com'] = [_listed(i + 1, 'P$i', 'Pilot')];
    }
    lookupsBeforeLimit = 2;
    final result = await finder().search(pilots);
    expect(result.matches.map((m) => m.profile), pilots.take(2));
    expect(result.rateLimited, isTrue);
    expect(result.notChecked, pilots.skip(2));
    // The rest is checked on a later search.
    lookupsBeforeLimit = -1;
    final rest = await finder().search(result.notChecked);
    expect(rest.matches, hasLength(2));
    expect(rest.rateLimited, isFalse);
  });

  test(
    'a directory that cannot be reached is unavailable and retried',
    () async {
      lookupStatus = 503;
      final pilots = [
        for (var i = 0; i < 3; i++)
          _pilot('P$i', 'Pilot', email: 'p$i@example.com'),
      ];
      final result = await finder().search(pilots);
      expect(result.unavailable, isTrue);
      expect(result.matches, isEmpty);
      // It stops after the first failure and keeps every pilot to check again.
      expect(lookups, hasLength(1));
      expect(result.notChecked, pilots);
    },
  );

  test('a pilot whose lookup failed is kept to check again', () async {
    final a = _pilot('Ann', 'Pilot', email: 'a@example.com');
    final b = _pilot('Bea', 'Pilot', email: 'b@example.com');
    byValue['a@example.com'] = [_listed(1, 'Ann', 'Pilot')];
    failValues.add('b@example.com');
    final result = await finder().search([a, b]);
    expect(result.matches.single.profile, a);
    expect(result.notChecked, [b]);
    expect(result.unavailable, isFalse);
  });

  group('linking', () {
    Future<List<PilotAccountMatch>> found(List<ParticipantProfile> p) async {
      for (var i = 0; i < p.length; i++) {
        byValue['${p[i].email}'] = [
          _listed(i + 1, p[i].firstName, p[i].lastName),
        ];
      }
      return (await finder().search(p)).matches;
    }

    test('copies each account to its pilot and remembers it', () async {
      final a = _pilot('Pat', 'Pilot', email: 'a@example.com');
      final b = _pilot('Bea', 'Pilot', email: 'b@example.com');
      final matches = await found([a, b]);
      final result = await finder().link(matches);
      expect(result.linked, hasLength(2));
      expect(copies.map((c) => c['profile_id']), [a.id.value, b.id.value]);
      final known = await store.get('dana', DirectoryPilotSource.copiesKey);
      expect(known.values, containsAll([a.id.value, b.id.value]));
    });

    test('a refused copy fails that pilot and goes on', () async {
      final a = _pilot('Pat', 'Pilot', email: 'a@example.com');
      final b = _pilot('Bea', 'Pilot', email: 'b@example.com');
      final matches = await found([a, b]);
      copyStatus[_entry(1).value] = 404;
      final result = await finder().link(matches);
      expect(result.failed.single.profile, a);
      expect(result.linked.single.profile, b);
    });

    test('a rate limit stops linking and keeps the rest', () async {
      final a = _pilot('Pat', 'Pilot', email: 'a@example.com');
      final b = _pilot('Bea', 'Pilot', email: 'b@example.com');
      final matches = await found([a, b]);
      copyStatus[_entry(1).value] = 429;
      final result = await finder().link(matches);
      expect(result.linked, isEmpty);
      expect(result.notTried.map((m) => m.profile), [a, b]);
    });
  });

  group('step', () {
    test(
      'every found account starts chosen; only chosen ones are linked',
      () async {
        final a = _pilot('Pat', 'Pilot', email: 'a@example.com');
        final b = _pilot('Bea', 'Pilot', email: 'b@example.com');
        byValue['a@example.com'] = [_listed(1, 'Pat', 'Pilot')];
        byValue['b@example.com'] = [_listed(2, 'Bea', 'Pilot')];
        final step = PilotAccountStep(finder: finder(), profiles: [a, b]);
        addTearDown(step.dispose);
        expect(step.offered, isTrue);
        await step.search();
        expect(step.stage, PilotAccountStage.found);
        expect(step.chosenCount, 2);
        step.choose(step.matches.last, chosen: false);
        await step.link();
        expect(step.stage, PilotAccountStage.linked);
        expect(step.linkResult!.linked.single.profile, a);
        expect(copies, hasLength(1));
        // The one left out stays on offer.
        expect(step.matches.single.profile, b);
      },
    );

    test('an account two pilots resolve to is offered for neither', () async {
      final a = _pilot('Pat', 'Pilot', email: 'a@example.com');
      final b = _pilot('Pat', 'Pilot', email: 'b@example.com');
      byValue['a@example.com'] = [_listed(1, 'Pat', 'Pilot')];
      byValue['b@example.com'] = [_listed(1, 'Pat', 'Pilot')];
      final step = PilotAccountStep(finder: finder(), profiles: [a, b]);
      addTearDown(step.dispose);
      await step.search();
      expect(step.matches, isEmpty);
    });

    test('an ambiguous row still counts against an account another row '
        'resolved to', () async {
      final a = _pilot('Pat', 'Pilot', email: 'a@example.com');
      final b = _pilot('Pat', 'Pilot', email: 'b@example.com');
      byValue['a@example.com'] = [_listed(1, 'Pat', 'Pilot')];
      byValue['b@example.com'] = [
        _listed(1, 'Pat', 'Pilot'),
        _listed(2, 'Pat', 'Pilot'),
      ];
      final step = PilotAccountStep(finder: finder(), profiles: [a, b]);
      addTearDown(step.dispose);
      await step.search();
      expect(step.matches, isEmpty);
      expect(step.chosenCount, 0);
    });

    // Three same-name pilots on one account, split by a rate limit after
    // `first` lookups: 1 + 2 and 2 + 1.
    for (final first in [1, 2]) {
      test('three pilots on one account stay ambiguous across a split '
          'of $first + ${3 - first}', () async {
        final pilots = [
          for (final c in ['a', 'b', 'c'])
            _pilot('Pat', 'Pilot', email: '$c@example.com'),
        ];
        for (final p in pilots) {
          byValue[p.email!] = [_listed(1, 'Pat', 'Pilot')];
        }
        final step = PilotAccountStep(finder: finder(), profiles: pilots);
        addTearDown(step.dispose);
        lookupsBeforeLimit = first;
        await step.search();
        expect(step.rateLimited, isTrue);
        lookupsBeforeLimit = -1;
        await step.search();
        expect(step.matches, isEmpty);
        expect(step.chosenCount, 0);
      });
    }

    test(
      'an account two pilots resolve to is withdrawn across searches',
      () async {
        final a = _pilot('Pat', 'Pilot', email: 'a@example.com');
        final b = _pilot('Pat', 'Pilot', email: 'b@example.com');
        byValue['a@example.com'] = [_listed(1, 'Pat', 'Pilot')];
        byValue['b@example.com'] = [_listed(1, 'Pat', 'Pilot')];
        final step = PilotAccountStep(finder: finder(), profiles: [a, b]);
        addTearDown(step.dispose);
        lookupsBeforeLimit = 1;
        await step.search();
        expect(step.rateLimited, isTrue);
        expect(step.matches.single.profile, a);
        lookupsBeforeLimit = -1;
        await step.search();
        expect(step.matches, isEmpty);
        expect(step.chosenCount, 0);
      },
    );

    test('is not offered when no pilot has a key', () {
      final step = PilotAccountStep(
        finder: finder(),
        profiles: [_pilot('No', 'Key')],
      );
      addTearDown(step.dispose);
      expect(step.offered, isFalse);
    });
  });
}
