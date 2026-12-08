import 'dart:convert' as convert;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:soar_score_api/soar_score_api.dart';
import 'package:soar_score_contest/api_client_provider.dart';
import 'package:soar_score_contest/l10n/app_localization_delegates.dart';
import 'package:soar_score_contest/l10n/app_localizations.dart';
import 'package:soar_score_contest/l10n/app_localizations_en.dart';
import 'package:soar_score_contest/services/new_contest/contest_draft.dart';
import 'package:soar_score_contest/services/new_contest/contest_draft_store.dart';
import 'package:soar_score_contest/services/new_contest/draft_participant.dart';
import 'package:soar_score_contest/services/new_contest/wizard_discipline.dart';
import 'package:soar_score_contest/services/participants/directory_updates.dart';
import 'package:soar_score_contest/services/participants/participant_option.dart';
import 'package:soar_score_contest/services/participants/participant_row.dart';
import 'package:soar_score_contest/widgets/new_contest/participants/participants_step.dart';
import 'package:soar_score_contest/widgets/participants/participant_source_label.dart';
import 'package:soar_score_core/soar_score_core.dart';

import '../support/participant_test_support.dart';
import '../support/participants_step_support.dart';

const _localId = '019c0000-0000-7000-8000-0000000000c1';
const _remoteId = '019c0000-0000-7000-8000-0000000000c2';
const _entryId = '019c0000-0000-7000-8000-0000000000a1';

Map<String, Object?> _match({
  String? city,
  String? fai,
  String? club,
  String? last,
}) => {
  'entry_id': _entryId,
  'first_name': 'Dana',
  'last_name': last ?? 'Remote',
  'club': club ?? 'Soar Club',
  'fai_number': fai ?? 'F1234',
  'national_org_id': null,
  'city': city,
  'state': null,
  'country': null,
  'email': null,
  'email_available': true,
};

DirectoryMatchDto _dto(Map<String, Object?> json) =>
    DirectoryMatchDto.fromJson(Map<String, dynamic>.from(json));

ParticipantProfile _profile(
  String id,
  String first,
  String last, {
  String? club,
  String? fai,
}) => ParticipantProfile(
  id: Id.parse(id),
  ownerAccountId: Id.parse(ownerId),
  firstName: first,
  lastName: last,
  email: '$first@club.org'.toLowerCase(),
  club: club,
  faiNumber: fai,
  createdAt: DateTime.utc(2026, 9),
  updatedAt: DateTime.utc(2026, 9),
  revision: 0,
);

/// A [DirectoryUpdates] the test drives: no knowledge of the local profile,
/// the remote profile remembered as a copy of the entry, [checkResult] as
/// the answer to every [check], and [applyError] as the failure of [apply]
/// (null: success, answering the profile with the entry's details).
class FakeUpdates extends DirectoryUpdates {
  /// The last request [apply] sent to the local client (null before one).
  late http.Request? localUpdate;

  final DirectoryCheckResult checkResult;
  final Object? applyError;

  FakeUpdates({required this.checkResult, this.applyError})
    : localUpdate = null,
      super(
        hosted: _hostedClient(),
        local: _localClient(),
        store: null,
        accountId: 'test',
      ) {
    _localClientRef = this;
  }

  @override
  Future<String?> entryIdForProfile(Id profileId) async =>
      profileId.value == _remoteId ? _entryId : null;

  @override
  Future<DirectoryCheckResult> check(ParticipantProfile profile) async =>
      checkResult;
}

ApiClient _hostedClient() => ApiClient(
  baseUrl: Uri.parse('http://hosted.invalid'),
  httpClient: MockClient((request) async {
    if (request.url.path.endsWith('/directory/refreshes')) {
      return _json(_match());
    }
    if (request.url.path.endsWith('/directory/lookups')) {
      return _json({
        'results': [_match()],
      });
    }
    return _json(_match());
  }),
);

/// The fake whose local client is being built; one at a time.
FakeUpdates? _localClientRef;

ApiClient _localClient() => ApiClient(
  baseUrl: Uri.parse('http://local.invalid'),
  httpClient: MockClient((request) async {
    final updates = _localClientRef;
    if (updates == null) throw StateError('no fake updates');
    updates.localUpdate = request;
    final error = updates.applyError;
    if (error != null) throw error;
    final body = convert.jsonDecode(request.body) as Map<String, dynamic>;
    final id = _remoteId;
    return _json({
      'id': id,
      'owner_account_id': ownerId,
      'first_name': body['first_name'] ?? 'Dana',
      'last_name': body['last_name'] ?? 'Remote',
      'club': body['club'] ?? 'Soar Club',
      'fai_number': body['fai_number'] ?? 'F1234',
      'national_org_id': body['national_org_id'],
      'city': body['city'],
      'state': body['state'],
      'country': body['country'],
      'email': body['email'] ?? 'dana@club.org',
      'revision': 1,
      'created_at': '2026-09-01T12:00:00Z',
      'updated_at': '2026-09-01T12:00:00Z',
    });
  }),
);

http.Response _json(Object body, [int status = 200]) => http.Response(
  convert.jsonEncode(body),
  status,
  headers: {'content-type': 'application/json; charset=utf-8'},
);

/// The wizard messages the step reports, in order.
final List<String> messages = [];

/// Pumps the participants step alone: profiles come from [profiles], roles
/// are answered by [stepApi], and the wizard's action button is hidden.
Future<void> pumpStep(
  WidgetTester tester, {
  required List<ParticipantProfile> profiles,
  required ContestDraft draft,
  required ValueChanged<ContestDraft> onChanged,
  required DirectoryUpdates? updates,
  bool offline = false,
}) async {
  messages.clear();
  tester.view.physicalSize = const Size(1280, 1000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final client = clientFor((request) async {
    if (request.url.path.endsWith('/participants')) {
      return json({
        'participants': [for (final p in profiles) p.toJson()],
      });
    }
    return stepApi(request);
  });
  await tester.pumpWidget(
    ApiClientInherited(
      client: client,
      child: MaterialApp(
        localizationsDelegates: appLocalizationDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: Builder(
            builder: (context) => ParticipantsStep(
              draft: draft,
              onChanged: onChanged,
              showErrors: false,
              offline: offline,
              narrow: false,
              updates: updates,
              onMessage: messages.add,
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Finder _label(String profileId) =>
    find.byKey(ValueKey('participant-source-$profileId'));

/// The step's directory update banner (title, the rate-limit line and the
/// use-details link).
Finder _banner() => find.byKey(const ValueKey('banner-directory-update'));

Finder _bannerLink(String name) =>
    find.descendant(of: _banner(), matching: find.text(name));

ContestDraft _draftAtStep4(List<DraftParticipant> participants) => ContestDraft(
  name: 'Gator Cup',
  venue: 'Hague Field',
  startDate: 'Nov 14, 2026',
  endDate: 'Nov 15, 2026',
  discipline: WizardDiscipline.f5j,
  options: const {
    ParticipantOption.classes,
    ParticipantOption.teams,
    ParticipantOption.roles,
  },
  teamPilotCount: '2',
  participants: participants,
  visitedThrough: 4,
);

void main() {
  testWidgets('a pilot copied from the directory is labelled Remote and an '
      'ordinary profile Local', (tester) async {
    final l10n = AppLocalizationsEn();
    final remote = _profile(_remoteId, 'Dana', 'Remote');
    final local = _profile(_localId, 'Mike', 'Gardner');
    final updates = FakeUpdates(checkResult: const DirectoryCheckResult.none());
    final draft = _draftAtStep4([
      DraftParticipant.fromProfile(remote, source: ParticipantSource.remote),
      DraftParticipant.fromProfile(local),
    ]);
    final store = ContestDraftStore();
    await store.update(draft);
    await pumpStep(
      tester,
      profiles: [local, remote],
      draft: draft,
      onChanged: (d) => store.update(d),
      updates: updates,
    );

    expect(
      find.descendant(of: _label(_remoteId), matching: find.byType(Text)),
      findsOneWidget,
    );
    expect(
      tester
          .widget<Text>(
            find.descendant(of: _label(_remoteId), matching: find.byType(Text)),
          )
          .data,
      l10n.participantsLabelRemote,
    );
    expect(
      tester
          .widget<Text>(
            find.descendant(of: _label(_localId), matching: find.byType(Text)),
          )
          .data,
      l10n.participantsLabelLocal,
    );
  });

  testWidgets('with a directory available but no copies every profile is '
      'labelled Local', (tester) async {
    final l10n = AppLocalizationsEn();
    final profiles = [
      _profile(_localId, 'Mike', 'Gardner'),
      _profile(_remoteId, 'Gary', 'Novak'),
    ];
    final updates = FakeUpdates(checkResult: const DirectoryCheckResult.none());
    final draft = _draftAtStep4([
      for (final p in profiles) DraftParticipant.fromProfile(p),
    ]);
    final store = ContestDraftStore();
    await store.update(draft);
    await pumpStep(
      tester,
      profiles: profiles,
      draft: draft,
      onChanged: (d) => store.update(d),
      updates: updates,
    );

    expect(find.byType(ParticipantSourceLabel), findsNWidgets(2));
    for (final p in profiles) {
      expect(
        tester
            .widget<Text>(
              find.descendant(
                of: _label(p.id.value),
                matching: find.byType(Text),
              ),
            )
            .data,
        l10n.participantsLabelLocal,
      );
    }
  });

  testWidgets('with no directory at all no source label is shown', (
    tester,
  ) async {
    final l10n = AppLocalizationsEn();
    final profiles = [
      _profile(_localId, 'Mike', 'Gardner'),
      _profile(_remoteId, 'Gary', 'Novak'),
    ];
    final draft = _draftAtStep4([
      for (final p in profiles) DraftParticipant.fromProfile(p),
    ]);
    final store = ContestDraftStore();
    await store.update(draft);
    await pumpStep(
      tester,
      profiles: profiles,
      draft: draft,
      onChanged: (d) => store.update(d),
      updates: null,
    );

    expect(find.byType(ParticipantSourceLabel), findsNothing);
    expect(find.text(l10n.participantsLabelLocal), findsNothing);
    expect(find.text(l10n.participantsLabelRemote), findsNothing);
  });

  testWidgets('a known Remote profile with newer details offers the '
      'banner; using them updates the profile and clears it', (tester) async {
    final l10n = AppLocalizationsEn();
    final local = _profile(_localId, 'Mike', 'Gardner');
    final remote = _profile(_remoteId, 'Dana', 'Remote', fai: 'F1234');
    final match = _dto(_match(city: 'Hague'));
    final updates = FakeUpdates(
      checkResult: DirectoryCheckResult.updated(match),
    );
    final draft = _draftAtStep4([
      DraftParticipant.fromProfile(local),
      DraftParticipant.fromProfile(remote),
    ]);
    final store = ContestDraftStore();
    await store.update(draft);
    await pumpStep(
      tester,
      profiles: [local, remote],
      draft: draft,
      onChanged: (d) => store.update(d),
      updates: updates,
    );

    expect(_banner(), findsOneWidget);
    expect(find.text(l10n.directoryUpdateBannerTitle), findsOneWidget);
    expect(
      _bannerLink(l10n.directoryUsePilotDetailsOf('Dana Remote')),
      findsOneWidget,
    );

    await tester.tap(
      _bannerLink(l10n.directoryUsePilotDetailsOf('Dana Remote')),
    );
    await tester.pumpAndSettle();

    final update = updates.localUpdate;
    expect(update, isNotNull);
    final body = convert.jsonDecode(update!.body) as Map<String, dynamic>;
    expect(body['first_name'], 'Dana');
    expect(body['last_name'], 'Remote');
    expect(body['city'], 'Hague');
    // The profile keeps its own email, never the entry's.
    expect(body['email'], 'dana@club.org');
    expect(_banner(), findsNothing);
  });

  testWidgets('using the directory details refreshes the draft participant, '
      'not only the profile', (tester) async {
    final l10n = AppLocalizationsEn();
    final remote = _profile(_remoteId, 'Dana', 'Remote');
    final updates = FakeUpdates(
      checkResult: DirectoryCheckResult.updated(_dto(_match(last: 'Renamed'))),
    );
    final draft = _draftAtStep4([DraftParticipant.fromProfile(remote)]);
    final store = ContestDraftStore();
    await store.update(draft);
    ContestDraft current = draft;
    await pumpStep(
      tester,
      profiles: [remote],
      draft: draft,
      onChanged: (d) {
        current = d;
        store.update(d);
      },
      updates: updates,
    );

    await tester.tap(
      _bannerLink(l10n.directoryUsePilotDetailsOf('Dana Remote')),
    );
    await tester.pumpAndSettle();

    expect(current.participants.single.name, 'Dana Renamed');
    expect(current.participants.single.email, 'dana@club.org');
  });

  testWidgets('a rate-limited check shows the rate-limit line beside the '
      'use-details link', (tester) async {
    final l10n = AppLocalizationsEn();
    final local = _profile(_localId, 'Mike', 'Gardner');
    final remote = _profile(_remoteId, 'Dana', 'Remote');
    final updates = FakeUpdates(
      checkResult: const DirectoryCheckResultRateLimited(),
    );
    final draft = _draftAtStep4([
      DraftParticipant.fromProfile(local),
      DraftParticipant.fromProfile(remote),
    ]);
    final store = ContestDraftStore();
    await store.update(draft);
    await pumpStep(
      tester,
      profiles: [local, remote],
      draft: draft,
      onChanged: (d) => store.update(d),
      updates: updates,
    );

    expect(_banner(), findsOneWidget);
    expect(find.text(l10n.searchDirectoryRateLimited), findsOneWidget);
  });

  testWidgets('a refused update keeps the banner link and reports the '
      'copy failure', (tester) async {
    final l10n = AppLocalizationsEn();
    final remote = _profile(_remoteId, 'Dana', 'Remote');
    final match = _dto(_match());
    final updates = FakeUpdates(
      checkResult: DirectoryCheckResult.updated(match),
      applyError: ApiHttpError(
        'stale revision',
        statusCode: 409,
        body: '{"error":{"code":"stale_revision","message":"changed"}}',
        requestUri: Uri.parse('http://local.invalid/api/v1/participants/1'),
      ),
    );
    final draft = _draftAtStep4([DraftParticipant.fromProfile(remote)]);
    final store = ContestDraftStore();
    await store.update(draft);
    await pumpStep(
      tester,
      profiles: [remote],
      draft: draft,
      onChanged: (d) => store.update(d),
      updates: updates,
    );

    expect(_banner(), findsOneWidget);
    await tester.tap(
      _bannerLink(l10n.directoryUsePilotDetailsOf('Dana Remote')),
    );
    await tester.pumpAndSettle();

    expect(messages.single, l10n.directoryCopyFailed('Dana Remote'));
    expect(
      _bannerLink(l10n.directoryUsePilotDetailsOf('Dana Remote')),
      findsOneWidget,
    );
  });
}
