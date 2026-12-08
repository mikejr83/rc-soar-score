import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:soar_score_api/soar_score_api.dart';
import 'package:soar_score_contest/api_client_provider.dart';
import 'package:soar_score_contest/auth/auth_session_inherited.dart';
import 'package:soar_score_contest/l10n/app_localization_delegates.dart';
import 'package:soar_score_contest/l10n/app_localizations.dart';
import 'package:soar_score_contest/l10n/app_localizations_en.dart';
import 'package:soar_score_contest/local_ui_store_provider.dart';
import 'package:soar_score_contest/pages/participants_page.dart';
import 'package:soar_score_contest/router.dart';
import 'package:soar_score_contest/services/participants/directory_pilot_source.dart';
import 'package:soar_score_contest/services/participants/directory_updates.dart';
import 'package:soar_score_contest/services/ui_account/ui_account.dart';
import 'package:soar_score_core/soar_score_core.dart';
import 'package:soar_score_ui_storage/soar_score_ui_storage.dart';

import '../support/fake_auth_session.dart';
import '../support/participant_test_support.dart';

/// A record of one [FakeDirectoryUpdates.apply] call.
class AppliedCall {
  AppliedCall(this.profileId, this.entry, this.linked);
  final Id profileId;
  final DirectoryMatchDto entry;
  final bool linked;
}

/// A [DirectoryUpdates] fake that records calls and answers with scripted
/// results. The hosted and local clients are dummies that record requests.
class FakeDirectoryUpdates extends DirectoryUpdates {
  FakeDirectoryUpdates({
    super.store,
    String? accountId,
    this.checkResults = const {},
    this.applyResults = const {},
    this.knownIds,
    List<http.Request>? hostedRequests,
    List<http.Request>? localRequests,
  }) : hostedRequests = hostedRequests ?? [],
       localRequests = localRequests ?? [],
       super(
         hosted: _dummy(hostedRequests ?? []),
         local: _dummy(localRequests ?? []),
         accountId: accountId ?? 'test-account',
       );

  /// Scripted check results keyed by profile id value.
  final Map<String, DirectoryCheckResult> checkResults;

  /// Scripted apply failures keyed by profile id value; a present value is
  /// thrown by [apply].
  final Map<String, Object> applyResults;

  /// The profile ids this device knows to be directory matches.
  final Set<String>? knownIds;

  final List<http.Request> hostedRequests;
  final List<http.Request> localRequests;

  final List<String> checkedIds = [];
  final List<AppliedCall> applied = [];

  static ApiClient _dummy(List<http.Request> requests) => ApiClient(
    baseUrl: Uri.parse('http://fake.invalid'),
    httpClient: MockClient((request) async {
      requests.add(request);
      return http.Response(
        '{"error":{"code":"not_found","message":"n/a"}}',
        404,
      );
    }),
  );

  @override
  Future<String?> entryIdForProfile(Id profileId) async {
    if (knownIds == null) return null;
    return knownIds!.contains(profileId.value)
        ? 'entry-${profileId.value}'
        : null;
  }

  @override
  Future<DirectoryCheckResult> check(ParticipantProfile profile) async {
    checkedIds.add(profile.id.value);
    return checkResults[profile.id.value] ?? const DirectoryCheckResult.none();
  }

  @override
  Future<ParticipantProfile> apply(
    ParticipantProfile profile,
    DirectoryMatchDto entry, {
    required bool linked,
  }) async {
    applied.add(AppliedCall(profile.id, entry, linked));
    final failure = applyResults[profile.id.value];
    if (failure != null) throw failure;
    return profile;
  }
}

/// A signed-in app shell with an [ApiClientInherited] and the given
/// [directory] passed to the page.
Widget directoryApp({
  required ApiClient client,
  required DirectoryUpdates? directory,
  LocalUiStore? store,
  bool signedIn = true,
  String initial = participantsPath,
}) {
  final router = GoRouter(
    initialLocation: initial,
    routes: [
      GoRoute(
        path: participantsPath,
        builder: (_, _) =>
            Scaffold(body: ParticipantsPage(directory: directory)),
      ),
    ],
  );
  Widget child = MaterialApp.router(
    routerConfig: router,
    localizationsDelegates: appLocalizationDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
  );
  child = AuthSessionInherited(
    session: FakeAuthSession(signedIn: signedIn, name: 'Test Director'),
    child: child,
  );
  if (store != null) {
    child = LocalUiStoreInherited(store: store, child: child);
  }
  return ApiClientInherited(client: client, child: child);
}

Finder _row(String name) => find.widgetWithText(ListTile, name);

DirectoryMatchDto _match({String? club, String? city, String? fai}) =>
    DirectoryMatchDto(
      entryId: Id.parse('019c0000-0000-7000-8000-0000000000a1'),
      firstName: 'Pat',
      lastName: 'Pilot',
      club: club ?? 'New Club',
      faiNumber: fai ?? 'FAI-9999',
      nationalOrgId: null,
      city: city ?? 'New City',
      state: null,
      country: null,
      email: null,
      emailAvailable: false,
    );

void main() {
  final l10n = AppLocalizationsEn();

  testWidgets(
    'directory available, empty store -> every row shows the Local label',
    (tester) async {
      final store = BackendLocalUiStore(MemoryLocalUiBackend());
      final client = clientFor(
        (_) async => json({
          'participants': [
            profile('Ada', 'Lovelace').toJson(),
            profile('Bo', 'Peep', n: 11).toJson(),
          ],
        }),
      );
      final fake = FakeDirectoryUpdates(store: store);
      await tester.pumpWidget(
        directoryApp(client: client, directory: fake, store: store),
      );
      await tester.pumpAndSettle();

      expect(find.text(l10n.participantsLabelLocal), findsNWidgets(2));
      expect(find.text(l10n.participantsLabelRemote), findsNothing);
    },
  );

  testWidgets('a profile id in the store -> that row shows the Remote label', (
    tester,
  ) async {
    final store = BackendLocalUiStore(MemoryLocalUiBackend());
    final adaId = profile('Ada', 'Lovelace').id;
    // Pre-populate the store with the copy knowledge so the page's
    // DirectoryUpdates.remoteProfileIds picks it up.
    await store.set(localUiAccountId, DirectoryPilotSource.copiesKey, {
      '019c0000-0000-7000-8000-0000000000a1': adaId.value,
    });
    final client = clientFor(
      (_) async => json({
        'participants': [
          profile('Ada', 'Lovelace').toJson(),
          profile('Bo', 'Peep', n: 11).toJson(),
        ],
      }),
    );
    final fake = FakeDirectoryUpdates(store: store, knownIds: {adaId.value});
    await tester.pumpWidget(
      directoryApp(client: client, directory: fake, store: store),
    );
    await tester.pumpAndSettle();

    expect(find.text(l10n.participantsLabelRemote), findsOneWidget);
    expect(find.text(l10n.participantsLabelLocal), findsOneWidget);
    final adaRow = find.byKey(ValueKey('participant-${adaId.value}'));
    expect(
      find.descendant(
        of: adaRow,
        matching: find.text(l10n.participantsLabelRemote),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: adaRow,
        matching: find.text(l10n.participantsLabelLocal),
      ),
      findsNothing,
    );
  });

  testWidgets('no directory -> no labels at all', (tester) async {
    final client = clientFor(
      (_) async => json({
        'participants': [profile('Ada', 'Lovelace').toJson()],
      }),
    );
    final router = GoRouter(
      initialLocation: participantsPath,
      routes: [
        GoRoute(
          path: participantsPath,
          builder: (_, _) => const Scaffold(body: ParticipantsPage()),
        ),
      ],
    );
    await tester.pumpWidget(
      ApiClientInherited(
        client: client,
        child: MaterialApp.router(
          routerConfig: router,
          localizationsDelegates: appLocalizationDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text(l10n.participantsLabelLocal), findsNothing);
    expect(find.text(l10n.participantsLabelRemote), findsNothing);
  });

  testWidgets(
    'check returns updated on load -> banner appears, tapping the action '
    'updates the profile and clears the banner',
    (tester) async {
      final store = BackendLocalUiStore(MemoryLocalUiBackend());
      final adaId = profile('Ada', 'Lovelace').id;
      final match = _match();
      final fake = FakeDirectoryUpdates(
        store: store,
        knownIds: {adaId.value},
        checkResults: {adaId.value: DirectoryCheckResult.updated(match)},
      );
      final client = clientFor(
        (_) async => json({
          'participants': [profile('Ada', 'Lovelace').toJson()],
        }),
      );
      await tester.pumpWidget(
        directoryApp(client: client, directory: fake, store: store),
      );
      await tester.pumpAndSettle();

      expect(
        find.byKey(const ValueKey('directory-update-banner')),
        findsOneWidget,
      );
      expect(find.text(l10n.directoryUpdateBannerTitle), findsOneWidget);
      final actionLabel = l10n.directoryUsePilotDetailsOf('Ada Lovelace');
      expect(find.text(actionLabel), findsOneWidget);

      await tester.tap(find.byKey(ValueKey('directory-update-${adaId.value}')));
      // The applied profile now matches the entry, so the recheck is quiet.
      fake.checkResults[adaId.value] = const DirectoryCheckResult.none();
      await tester.pumpAndSettle();

      expect(fake.applied, hasLength(1));
      final call = fake.applied.single;
      expect(call.profileId, adaId);
      expect(call.entry, same(match));
      expect(call.linked, isTrue);

      expect(
        find.byKey(const ValueKey('directory-update-banner')),
        findsNothing,
      );
      expect(_row('Ada Lovelace'), findsOneWidget);
    },
  );

  testWidgets('tapping the detail-pane refresh for a known-Remote profile -> '
      'fake check updated -> banner appears', (tester) async {
    final store = BackendLocalUiStore(MemoryLocalUiBackend());
    final adaId = profile('Ada', 'Lovelace').id;
    final boId = profile('Bo', 'Peep', n: 11).id;
    final match = _match();
    final fake = FakeDirectoryUpdates(
      store: store,
      knownIds: {adaId.value},
      checkResults: {
        adaId.value: DirectoryCheckResult.updated(match),
        boId.value: const DirectoryCheckResult.none(),
      },
    );
    final client = clientFor(
      (_) async => json({
        'participants': [
          profile('Ada', 'Lovelace').toJson(),
          profile('Bo', 'Peep', n: 11).toJson(),
        ],
      }),
    );
    await tester.pumpWidget(
      directoryApp(client: client, directory: fake, store: store),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('participant-refresh')), findsOneWidget);
    expect(
      find.byKey(const ValueKey('directory-update-banner')),
      findsOneWidget,
    );
    expect(find.text(l10n.directoryUpdateBannerTitle), findsOneWidget);
  });

  testWidgets(
    'fake check rateLimited -> the banner shows the rate-limit text',
    (tester) async {
      final store = BackendLocalUiStore(MemoryLocalUiBackend());
      final adaId = profile('Ada', 'Lovelace').id;
      final boId = profile('Bo', 'Peep', n: 11).id;
      final match = _match();
      final fake = FakeDirectoryUpdates(
        store: store,
        knownIds: {adaId.value, boId.value},
        checkResults: {
          adaId.value: DirectoryCheckResult.updated(match),
          boId.value: const DirectoryCheckResult.rateLimited(),
        },
      );
      final client = clientFor(
        (_) async => json({
          'participants': [
            profile('Ada', 'Lovelace').toJson(),
            profile('Bo', 'Peep', n: 11).toJson(),
          ],
        }),
      );
      await tester.pumpWidget(
        directoryApp(client: client, directory: fake, store: store),
      );
      await tester.pumpAndSettle();

      expect(
        find.byKey(const ValueKey('directory-update-banner')),
        findsOneWidget,
      );
      expect(find.text(l10n.searchDirectoryRateLimited), findsOneWidget);
      expect(find.text(l10n.directoryUpdateBannerTitle), findsOneWidget);
    },
  );
}
