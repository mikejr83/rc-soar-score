import 'package:equatable/equatable.dart';
import 'package:shelf/shelf.dart';
import 'package:soar_score_core/soar_score_core.dart';

/// Request context key under which the guest session layer stores the
/// [ParticipantPrincipal].
const String participantPrincipalContextKey = 'soar_score.participant';

/// Who a participant request acts as, for one participation: a guest opened
/// through an invitation link, or the signed-in account linked to the pilot.
///
/// It is a different type, under a different context key, from the director
/// [Principal]: a participant route reads this one, and a director route
/// (`requirePrincipal`) never sees it, so a guest session can never act as a
/// director. It is rebuilt from the stored invitation on every request.
class ParticipantPrincipal extends Equatable {
  const ParticipantPrincipal(this.access);

  /// The invitation access this request acts through.
  final ParticipantAccess access;

  /// The guest account that opened the invitation.
  Id get guestAccountId => access.guestAccountId;

  /// The contest the participation is in.
  Id get contestId => access.contestId;

  /// The participation this request acts through.
  Id get participationId => access.participationId;

  /// The invitation the guest opened.
  Id get invitationId => access.invitation.id;

  /// The metadata for a score the guest submits: authority Participant (Helper
  /// for a helper's session), the guest as the actor.
  MutationMetadata mutationMetadata({
    required String clientMutationId,
    required DateTime clientTime,
  }) => MutationMetadata(
    clientMutationId: clientMutationId,
    authority: access.isHelper ? Authority.helper : Authority.participant,
    clientTime: clientTime,
    actorId: guestAccountId,
  );

  @override
  List<Object?> get props => [access];
}

/// The [ParticipantPrincipal] of [request], or null if the guest session
/// layer set none.
ParticipantPrincipal? participantPrincipalOf(Request request) =>
    request.context[participantPrincipalContextKey] as ParticipantPrincipal?;

/// The [ParticipantPrincipal] of [request].
///
/// Throws a [StateError] when none is set: participant routes sit behind
/// `guestSessionAuth`, so a missing one is a wiring mistake.
ParticipantPrincipal requireParticipant(Request request) =>
    participantPrincipalOf(request) ??
    (throw StateError(
      'No participant on the request: auth layer not applied.',
    ));
