import 'dart:async';

import 'package:soar_score_api/soar_score_api.dart';
import 'package:soar_score_core/soar_score_core.dart';
import 'package:soar_score_contest/services/reports/pilot_cards/pilot_invitations.dart';

class FakePilotInvitationSource implements PilotInvitationSource {
  FakePilotInvitationSource({
    this.links = const {},
    this.reason,
    this.failSend = false,
    this.failRegenerate = false,
    Set<String> unreproducible = const {},
    this.failReadAfterSend = false,
    this.readGate,
    this.sendGate,
    this.email,
    this.emailStatus = const {},
  }) : unreproducible = {...unreproducible};

  /// What the email step reports, by participation id; `null` means no email
  /// was attempted. Called with the ids that were sent.
  final InvitationEmailReport Function(List<Id> ids)? email;

  /// Stored email statuses the read returns, by participation id.
  Map<String, String> emailStatus;

  final Completer<void>? readGate;
  final Completer<void>? sendGate;

  Map<String, String> links;
  final String? reason;
  final bool failSend;
  final bool failRegenerate;

  /// Participations with an active invitation whose link cannot be shown.
  final Set<String> unreproducible;
  final bool failReadAfterSend;

  /// The participations whose link was regenerated, in order.
  final regenerated = <Id>[];
  final sent = <List<Id>>[];
  var _sentOnce = false;

  @override
  Future<PilotInvitations> read(ApiClient client, Id contestId) async {
    await readGate?.future;
    if (failReads) return const PilotInvitations(loadFailed: true);
    if (failReadAfterSend && _sentOnce) {
      return const PilotInvitations(loadFailed: true);
    }
    return PilotInvitations(
      links: Map.of(links),
      unreproducible: {...unreproducible},
      sendUnavailable: unreproducible.isEmpty
          ? null
          : SendUnavailable.linksUnreproducible,
      emailStatus: Map.of(emailStatus),
      sendUnavailableReason: reason,
    );
  }

  @override
  Future<InvitationEmailReport> send(
    ApiClient client,
    Id contestId,
    List<Id> ids,
  ) async {
    await sendGate?.future;
    if (failSend) throw StateError('no');
    _sentOnce = true;
    sent.add(ids);
    links = {
      ...links,
      for (final id in ids) id.value: 'https://x.test/${id.value}',
    };
    return email?.call(ids) ?? const InvitationEmailReport.none();
  }

  @override
  Future<String> regenerate(
    ApiClient client,
    Id contestId,
    Id participation,
    String requestId,
  ) async {
    if (refuseNextRegenerateStatus != null) {
      // Refused before the service: nothing is applied or replayed.
      final status = refuseNextRegenerateStatus!;
      refuseNextRegenerateStatus = null;
      throw ApiHttpError(
        'refused',
        statusCode: status,
        body: '',
        requestUri: Uri.parse('https://x.test/regenerate'),
      );
    }
    if (failRegenerate) {
      // The server refuses: nothing changed.
      throw ApiHttpError(
        'refused',
        statusCode: 409,
        body: '',
        requestUri: Uri.parse('https://x.test/regenerate'),
      );
    }
    if (conflictNextRegenerate) {
      // Another client replaced the link first (or ended it, with no link).
      conflictNextRegenerate = false;
      if (conflictLeavesLink) {
        links = {
          ...links,
          participation.value: 'https://x.test/${participation.value}/other',
        };
      } else {
        links = {...links}..remove(participation.value);
      }
      throw ApiHttpError(
        'conflict',
        statusCode: 409,
        body:
            '{"error":{"code":"invitation_changed","message":"changed",'
            '"requestId":"r"}}',
        requestUri: Uri.parse('https://x.test/regenerate'),
      );
    }
    requestIds.add(requestId);
    // A repeated request id returns the first result and replaces nothing.
    if (!_replayable.containsKey(requestId)) {
      regenerated.add(participation);
      _replayable[requestId] =
          'https://x.test/${participation.value}/'
          '${regenerated.length + 1}';
      links = {...links, participation.value: _replayable[requestId]!};
      unreproducible.remove(participation.value);
    }
    if (loseNextRegenerateAnswer) {
      loseNextRegenerateAnswer = false;
      throw StateError('the answer was lost');
    }
    return links[participation.value]!;
  }

  /// The request ids each regenerate call carried, in order.
  final requestIds = <String>[];
  final _replayable = <String, String>{};

  /// The next regenerate takes effect, then fails as a lost answer would.
  bool loseNextRegenerateAnswer = false;

  /// The next regenerate loses to another client's replacement: the server
  /// answers 409 `invitation_changed`. [conflictLeavesLink] says whether that
  /// other client left a new link or ended the invitation.
  bool conflictNextRegenerate = false;
  bool conflictLeavesLink = true;

  /// The next regenerate is refused with this status before it is applied.
  int? refuseNextRegenerateStatus;

  /// Reads fail while this is set (a failed read-back after a mutation).
  bool failReads = false;
}
