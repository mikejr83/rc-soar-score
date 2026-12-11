import 'package:equatable/equatable.dart';

import '../../models/contest/contest.dart';
import '../../enums/invitation_audience.dart';
import '../../models/id.dart';
import '../../models/participants/contest_participation.dart';
import '../../models/scores/invitation.dart';

/// What a verified guest session stands for: the one participation it was
/// opened on, checked against the stored invitation, participation and
/// contest at the time of the request.
class ParticipantAccess extends Equatable {
  const ParticipantAccess({
    required this.guestAccountId,
    required this.invitation,
    required this.participation,
    required this.contest,
    required this.readOnly,
    this.actor,
    this.signedIn = false,
  });

  /// The account that acts, and is recorded as the actor: the invitation's
  /// guest account, or the signed-in account linked to the pilot.
  final Id guestAccountId;

  /// The invitation the session was opened with; the access reference of
  /// every submission.
  final Invitation invitation;

  /// The subject: the pilot the request is about. For a pilot's own session it
  /// is the invitation's participation. For a helper's session it is the
  /// helper's own participation until [withSubject] names a pilot on their
  /// team.
  final ContestParticipation participation;
  final Contest contest;

  /// True when the session is a signed-in account linked to the pilot, not a
  /// guest on the invitation link.
  final bool signedIn;

  /// The helper acting for [participation], once a subject is chosen; null
  /// when the participant acts for themselves.
  final ContestParticipation? actor;

  /// True when the invitation is a helper's.
  bool get isHelper => invitation.audience == InvitationAudience.helper;

  /// True when [participation] is a pilot the session may act for: always for
  /// a pilot's session, and for a helper's once a subject is chosen.
  bool get hasPilotSubject => !isHelper || actor != null;

  /// The participation that acts: the helper, else the pilot themselves.
  ContestParticipation get actingParticipation => actor ?? participation;

  /// This helper's access, acting for [pilot].
  ParticipantAccess withSubject(ContestParticipation pilot) =>
      ParticipantAccess(
        guestAccountId: guestAccountId,
        invitation: invitation,
        participation: pilot,
        contest: contest,
        readOnly: readOnly,
        actor: actingParticipation,
        signedIn: signedIn,
      );

  /// True in the 24 hours after the contest completes, when the participant
  /// may read the overview and results but not submit.
  final bool readOnly;

  Id get contestId => contest.id;
  Id get participationId => participation.id;

  @override
  List<Object?> get props => [
    guestAccountId,
    invitation,
    participation,
    contest,
    readOnly,
    actor,
    signedIn,
  ];
}

/// A guest, or a signed-in linked account, opened a link: the session to keep, and what it opens.
class InvitationResolution {
  const InvitationResolution({
    required this.access,
    required this.sessionToken,
    required this.sessionExpiresAt,
  });

  final ParticipantAccess access;

  /// Sent back as the bearer token of participant requests. Long-lived: the
  /// service checks the invitation on every request, so replacing or
  /// revoking it ends the session.
  final String sessionToken;

  /// When the token stops working, at the latest.
  final DateTime sessionExpiresAt;
}

/// An invitation as issued: the stored row and the link's credential.
class IssuedInvitation {
  const IssuedInvitation({
    required this.invitation,
    required this.credential,
    required this.created,
  });

  final Invitation invitation;

  /// The raw credential for the link and QR code. Never log it.
  final String credential;

  /// False when the participation already had an active invitation (or the
  /// request was a retry), so the same link came back.
  final bool created;

  @override
  String toString() => 'IssuedInvitation(${invitation.id.value})';
}

/// An invitation that opens now, looked up without being redeemed.
class OpenedInvitation extends Equatable {
  const OpenedInvitation({
    required this.invitation,
    required this.participation,
    required this.contest,
    required this.readOnly,
  });

  final Invitation invitation;
  final ContestParticipation participation;
  final Contest contest;

  /// True once the contest is completed.
  final bool readOnly;

  @override
  List<Object?> get props => [invitation, participation, contest, readOnly];
}
