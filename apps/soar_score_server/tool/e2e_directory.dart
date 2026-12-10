import 'package:soar_score_core/soar_score_core.dart'
    show Account, AccountKind, Id, ParticipantDirectoryEntry;
import 'package:soar_score_data/soar_score_data.dart' show Repository;

/// The directory pilots the directory updates journeys exercise (#651):
/// listed entries owned by registered accounts, seeded only for the native
/// profile with `--publishing`, where the directory tables exist.
///
/// `a` is found by the participants editor's typed email, `b` by the
/// wizard's FAI number search. Their clubs and cities are what the journeys
/// expect before the `POST /__e2e/directory-update` hook changes them.
const e2eDirectoryPilotA = (
  email: 'wren.voss@example.com',
  first: 'Wren',
  last: 'Voss',
  club: 'Summit Soaring',
  fai: 'FAI-3071245',
  city: 'Fort Lupton',
  state: 'CO',
  country: 'US',
);
const e2eDirectoryPilotB = (
  email: 'remy.osei@example.com',
  first: 'Remy',
  last: 'Osei',
  club: 'Prairie Soaring',
  fai: 'FAI-4158692',
  city: 'Pueblo',
  state: 'CO',
  country: 'US',
);

/// The pilot the CSV pilot import's "Find pilot accounts" step finds by its
/// email (#1154). The journey's CSV file lists them, so nothing else adds
/// them to the director's pilot list.
const e2eDirectoryPilotC = (
  email: 'iris.lund@example.com',
  first: 'Iris',
  last: 'Lund',
  club: 'Pine Ridge Soaring',
  fai: 'FAI-5120934',
  city: 'Salida',
  state: 'CO',
  country: 'US',
);

/// Creates the registered pilots and their listed directory entries,
/// and answers each entry's id under its `pilot` key, for the
/// `POST /__e2e/directory-update` hook.
Future<Map<String, Id>> seedE2eDirectoryPilots(Repository repository) async {
  final now = DateTime.now().toUtc();
  Future<Id> pilot({
    required String email,
    required String first,
    required String last,
    required String club,
    required String fai,
    required String city,
    required String state,
    required String country,
  }) async {
    final accountId = Id.create();
    await repository.accountRepository.save(
      Account(
        id: accountId,
        firstName: first,
        lastName: last,
        email: email,
        emailVerified: true,
        kind: AccountKind.registered,
        createdAt: now,
        updatedAt: now,
      ),
    );
    final entry = ParticipantDirectoryEntry(
      id: Id.create(),
      accountId: accountId,
      firstName: first,
      lastName: last,
      club: club,
      faiNumber: fai,
      city: city,
      state: state,
      country: country,
      isListed: true,
      emailVisibleToDirectors: true,
      createdAt: now,
      updatedAt: now,
    );
    await repository.participantDirectoryEntryRepository.save(entry);
    return entry.id;
  }

  return {
    'a': await pilot(
      email: e2eDirectoryPilotA.email,
      first: e2eDirectoryPilotA.first,
      last: e2eDirectoryPilotA.last,
      club: e2eDirectoryPilotA.club,
      fai: e2eDirectoryPilotA.fai,
      city: e2eDirectoryPilotA.city,
      state: e2eDirectoryPilotA.state,
      country: e2eDirectoryPilotA.country,
    ),
    'b': await pilot(
      email: e2eDirectoryPilotB.email,
      first: e2eDirectoryPilotB.first,
      last: e2eDirectoryPilotB.last,
      club: e2eDirectoryPilotB.club,
      fai: e2eDirectoryPilotB.fai,
      city: e2eDirectoryPilotB.city,
      state: e2eDirectoryPilotB.state,
      country: e2eDirectoryPilotB.country,
    ),
    'c': await pilot(
      email: e2eDirectoryPilotC.email,
      first: e2eDirectoryPilotC.first,
      last: e2eDirectoryPilotC.last,
      club: e2eDirectoryPilotC.club,
      fai: e2eDirectoryPilotC.fai,
      city: e2eDirectoryPilotC.city,
      state: e2eDirectoryPilotC.state,
      country: e2eDirectoryPilotC.country,
    ),
  };
}
