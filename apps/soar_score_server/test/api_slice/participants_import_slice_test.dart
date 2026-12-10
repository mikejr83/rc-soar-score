import 'package:soar_score_core/soar_score_core.dart' as core;
import 'package:soar_score_data/soar_score_data.dart';
import 'package:test/test.dart';

import 'slice_client.dart';

const _path = '/participants/import';

/// `POST /participants/import` (#1154) over a real database: one transaction
/// for the whole import, the director's own profiles only.
void main() {
  final postgresMissing = PostgresConfig.fromEnvironment() == null;
  for (final backend in SliceBackend.values) {
    group(
      backend.name,
      () => _tests(backend),
      skip: backend == SliceBackend.postgres && postgresMissing
          ? 'no PostgreSQL instance configured (set DATABASE_URL or POSTGRES_PASSWORD)'
          : false,
    );
  }
}

void _tests(SliceBackend backend) {
  late SliceClient api;
  late core.Repository repository;

  setUp(() async {
    api = await SliceClient.open(backend);
    repository = Repository(api.database);
  });

  tearDown(() => api.close());

  Map<String, Object?> add(String first, {String? email, String? club}) => {
    'choice': 'add',
    'new_profile_id': core.Id.create().value,
    'pilot': {
      'first_name': first,
      'last_name': 'Pilot',
      'email': email,
      'club': club,
    },
  };

  Future<List<core.ParticipantProfile>> stored([core.Id? owner]) => repository
      .participantProfileRepository
      .listForOwner(owner ?? api.director);

  test('adds new profiles owned by the director', () async {
    final response = await api.send(
      'POST',
      _path,
      body: {
        'selections': [add('Ann', email: 'ANN@Example.com'), add('Bo')],
        'reviewed_revisions': <String, int>{},
      },
    );

    expect(response.status, 200);
    expect((response.body['added']! as List), hasLength(2));
    final profiles = await stored();
    expect(profiles.map((p) => p.firstName), unorderedEquals(['Ann', 'Bo']));
    expect(
      profiles.firstWhere((p) => p.firstName == 'Ann').email,
      'ann@example.com',
    );
  });

  test('repeating the request stores nothing twice', () async {
    final body = {
      'selections': [add('Ann')],
      'reviewed_revisions': <String, int>{},
    };
    await api.send('POST', _path, body: body);

    final again = await api.send(
      'POST',
      _path,
      body: {
        ...body,
        // The second try's review saw the first try's profile.
        'reviewed_revisions': {
          for (final p in await stored()) p.id.value: p.revision,
        },
      },
    );

    expect(again.status, 200);
    expect(await stored(), hasLength(1));
    expect(again.body['unchanged'], 1);
  });

  test('updates a profile with the non-blank values of the file', () async {
    final first = await api.send(
      'POST',
      _path,
      body: {
        'selections': [add('Ann', club: 'Old Club')],
        'reviewed_revisions': <String, int>{},
      },
    );
    final existing = core.ParticipantProfile.fromJson(
      (first.body['added']! as List).single as Map<String, Object?>,
    );

    final response = await api.send(
      'POST',
      _path,
      body: {
        'selections': [
          {
            'choice': 'update',
            'target_profile_id': existing.id.value,
            'expected_revision': existing.revision,
            'pilot': {
              'first_name': 'Other',
              'last_name': 'Name',
              'club': 'New Club',
              'city': 'Boulder',
            },
          },
        ],
        'reviewed_revisions': {existing.id.value: existing.revision},
      },
    );

    expect(response.status, 200);
    final updated = (await stored()).single;
    expect(updated.firstName, 'Ann', reason: 'names are never overwritten');
    expect(updated.club, 'New Club');
    expect(updated.city, 'Boulder');
  });

  for (final keep in [true, false]) {
    test('an update ${keep ? 'linked from the maybe list keeps' : 'replaces'} '
        'a stored FAI number', () async {
      final first = await api.send(
        'POST',
        _path,
        body: {
          'selections': [
            {
              'choice': 'add',
              'new_profile_id': core.Id.create().value,
              'pilot': {
                'first_name': 'Ann',
                'last_name': 'Pilot',
                'fai_number': 'F1',
              },
            },
          ],
          'reviewed_revisions': <String, int>{},
        },
      );
      final existing = core.ParticipantProfile.fromJson(
        (first.body['added']! as List).single as Map<String, Object?>,
      );

      final response = await api.send(
        'POST',
        _path,
        body: {
          'selections': [
            {
              'choice': 'update',
              'target_profile_id': existing.id.value,
              'expected_revision': existing.revision,
              'keep_registration_numbers': keep,
              'pilot': {
                'first_name': 'Ann',
                'last_name': 'Pilot',
                'fai_number': 'F2',
                'club': 'New Club',
              },
            },
          ],
          'reviewed_revisions': {existing.id.value: existing.revision},
        },
      );

      expect(response.status, 200);
      final updated = (await stored()).single;
      expect(updated.club, 'New Club');
      expect(updated.faiNumber, keep ? 'F1' : 'F2');
    });
  }

  test('a participant that changed since the review is a 409', () async {
    final first = await api.send(
      'POST',
      _path,
      body: {
        'selections': [add('Ann')],
        'reviewed_revisions': <String, int>{},
      },
    );

    // The review saw no participants, but there is one now.
    final response = await api.send(
      'POST',
      _path,
      body: {
        'selections': [add('Bo')],
        'reviewed_revisions': <String, int>{},
      },
    );

    expect(first.status, 200);
    expect(response.status, 409);
    expect((response.body['error']! as Map)['code'], 'import_review_changed');
    expect(await stored(), hasLength(1));
  });

  test('an update of a stale revision is a 409 and saves nothing', () async {
    final first = await api.send(
      'POST',
      _path,
      body: {
        'selections': [add('Ann')],
        'reviewed_revisions': <String, int>{},
      },
    );
    final existing = core.ParticipantProfile.fromJson(
      (first.body['added']! as List).single as Map<String, Object?>,
    );

    final response = await api.send(
      'POST',
      _path,
      body: {
        'selections': [
          add('Bo'),
          {
            'choice': 'update',
            'target_profile_id': existing.id.value,
            'expected_revision': existing.revision + 5,
            'pilot': {'first_name': 'Ann', 'last_name': 'Pilot', 'club': 'New'},
          },
        ],
        'reviewed_revisions': {existing.id.value: existing.revision},
      },
    );

    expect(response.status, 409);
    expect((response.body['error']! as Map)['code'], 'stale_revision');
    expect(await stored(), hasLength(1), reason: 'Bo was not added');
  });

  test('a bad row anywhere stores nothing', () async {
    final response = await api.send(
      'POST',
      _path,
      body: {
        'selections': [
          add('Ann'),
          {
            'choice': 'add',
            'new_profile_id': core.Id.create().value,
            'pilot': {'first_name': ' ', 'last_name': ' '},
          },
        ],
        'reviewed_revisions': <String, int>{},
      },
    );

    expect(response.status, 400);
    expect(await stored(), isEmpty);
  });

  test('more than 200 pilots is a 400', () async {
    final response = await api.send(
      'POST',
      _path,
      body: {
        'selections': [for (var i = 0; i < 201; i++) add('P$i')],
        'reviewed_revisions': <String, int>{},
      },
    );

    expect(response.status, 400);
    expect(await stored(), isEmpty);
  });

  test('200 pilots fit one request', () async {
    final response = await api.send(
      'POST',
      _path,
      body: {
        'selections': [for (var i = 0; i < 200; i++) add('P$i', club: 'C$i')],
        'reviewed_revisions': <String, int>{},
      },
    );

    expect(response.status, 200);
    expect(await stored(), hasLength(200));
  });

  test("another director's profile cannot be updated", () async {
    final other = core.Id.create();
    final now = DateTime.utc(2026, 12, 1);
    await repository.accountRepository.save(
      core.Account(
        id: other,
        firstName: 'Olga',
        lastName: 'Other',
        kind: core.AccountKind.registered,
        createdAt: now,
        updatedAt: now,
      ),
    );
    final theirs = core.ParticipantProfile(
      id: core.Id.create(),
      ownerAccountId: other,
      firstName: 'Zed',
      lastName: 'Theirs',
      createdAt: now,
      updatedAt: now,
    );
    await repository.participantProfileRepository.save(
      theirs,
      metadata: core.MutationMetadata(
        clientMutationId: 'seed',
        clientTime: now,
        actorId: other,
        authority: core.Authority.director,
      ),
    );

    final response = await api.send(
      'POST',
      _path,
      body: {
        'selections': [
          {
            'choice': 'update',
            'target_profile_id': theirs.id.value,
            'pilot': {
              'first_name': 'Zed',
              'last_name': 'Theirs',
              'club': 'Mine now',
            },
          },
        ],
        'reviewed_revisions': <String, int>{},
      },
    );

    expect(response.status, 404);
    expect((await stored(other)).single.club, isNull);
  });
}
