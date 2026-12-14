import 'package:drift/drift.dart';

import '../../contests_table.dart';
import '../enum_values.dart';
import 'contest_participations_table.dart';

/// `Invitation`: the table of invitations, one column per model field.
@DataClassName('InvitationData')
class Invitations extends Table {
  TextColumn get id => text()();
  TextColumn get contestId =>
      text().references(Contests, #id, onDelete: KeyAction.cascade)();

  /// The participation the invitation is for.
  TextColumn get contestParticipationId =>
      text().references(ContestParticipations, #id)();

  /// The kind of invitation.
  TextColumn get type => text().check(type.isIn(invitationTypeValues))();

  /// The secret credential in the invitation link.
  TextColumn get protectedCredential => text()();

  /// The invitation's revision, from 1.
  IntColumn get invitationRevision => integer()();

  /// The invitation's state, for example active or revoked.
  TextColumn get state => text().check(state.isIn(invitationStateValues))();

  /// Who the invitation is for.
  TextColumn get audience =>
      text().check(audience.isIn(invitationAudienceValues))();

  /// The account that issued the invitation.
  TextColumn get issuedBy => text()();

  /// The UTC instant the invitation was issued.
  TextColumn get issuedAt => text()();

  /// The UTC instant the invitation expires, or null.
  TextColumn get expiresAt => text().nullable()();

  /// The UTC instant the invitation was first used, or null.
  TextColumn get firstUsedAt => text().nullable()();

  /// The UTC instant the invitation was last used, or null.
  TextColumn get lastUsedAt => text().nullable()();

  /// The UTC instant the invitation was revoked, or null.
  TextColumn get revokedAt => text().nullable()();

  /// The invitation this one replaces, or null.
  TextColumn get replacesInvitationId =>
      text().nullable().references(Invitations, #id)();

  /// The account that redeemed the invitation, or null.
  TextColumn get redeemedByAccountId => text().nullable()();

  /// The invitation's delivery outcomes as JSON.
  TextColumn get deliveryOutcomes => text()();

  /// The idempotency key of the request that created the invitation.
  TextColumn get clientMutationId => text()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<Set<Column>> get uniqueKeys => [
    {contestParticipationId, invitationRevision},
    {contestId, clientMutationId},
  ];

  @override
  List<String> get customConstraints => [
    "CHECK (state <> 'Revoked' OR revoked_at IS NOT NULL)",
  ];
}

/// Columns of `invitations` that hold JSON as text.
const invitationsJsonColumns = <String>{'delivery_outcomes'};
