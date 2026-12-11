# ParticipantAccountLink

**Relationship to architecture-requirements:** plan/architecture-requirements/data/participants.md  
**Purpose:** Relates a director's participant profile back to the account of the person it describes. It is how a participant who creates an account can track their results across contests held by different directors, and how a published result reaches the participant's public profile. It does not share the profile. Several accounts can be linked to one profile over time, so a changed email or replacement account never rewrites contest history.  
**Identifier:** `id` (UUIDv7)  
**Parent entity:** None (join entity)  
**Child entities:** None

## Relationships

- Joins one [ParticipantProfile](participant_profile.md) (`participant_profile_id`) and one Account (`account_id`)
- The account may belong to a participant, a director, or both. A director who also takes part in another director's contest is linked like any participant

## Fields/Properties

| Field                    | Type        | Required | Default | Description                                                                                                                                                                              |
| ------------------------ | ----------- | -------- | ------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `id`                     | UUIDv7      | Yes      | —       | Primary key for the link                                                                                                                                                                 |
| `participant_profile_id` | UUIDv7      | Yes      | —       | Foreign key to ParticipantProfile                                                                                                                                                        |
| `account_id`             | UUIDv7      | Yes      | —       | Foreign key to Account                                                                                                                                                                   |
| `status`                 | Enum        | Yes      | —       | `Confirmed` or `Ended` (replaced or withdrawn). A suggested match is not stored: it is computed on read                                                                                  |
| `origin`                 | Enum        | Yes      | —       | How the link arose: `EmailMatch` (a verified account email equals the profile's email), `DirectoryPull` (a director copied the participant's directory entry), or `InvitationRedemption` |
| `created_at`             | timestamptz | Yes      | now     | When the link was created                                                                                                                                                                |
| `confirmed_at`           | timestamptz | No       | null    | When the link became `Confirmed`                                                                                                                                                         |
| `ended_at`               | timestamptz | No       | null    | When the link ended                                                                                                                                                                      |
| `revision`               | Integer     | Yes      | 0       | Revision counter for optimistic locking                                                                                                                                                  |

## Invariants and Constraints

- (`participant_profile_id`, `account_id`) is unique
- A profile has at most one `Confirmed` link at a time. Linking a replacement account ends the earlier link
- A verified email match is a suggestion computed on read; no `Candidate` row is stored. It becomes a `Confirmed` link only when the participant confirms it, and a participant who declines it is recorded as an `Ended` row. A `DirectoryPull` link is `Confirmed` on creation, because listing in the directory is the participant's consent. An `InvitationRedemption` link is `Confirmed` on creation, because the director's invitation identifies the person
- An email match uses a verified account email only. A director never learns from a `Candidate` that the person has an account
- Linking never copies account data into the profile, and never merges or rewrites the profile or any contest participation
- Confirming a link and claiming the entries of the profile's guest accounts (score attempts, the invitations they opened, their audit events and mutation records) is one transaction, so a claim never leaves a Confirmed link with entries unclaimed at that moment, or claimed entries without the link. The claimed columns are listed in `guestAccountReferences` (`packages/soar_score_data/lib/schema/guest_account_references.dart`): `score_attempts.actor_id`, `invitations.redeemed_by_account_id`, `audit_events.actor_id`, `review_requests.requester_id` and `mutation_records.actor_id`. The guest account rows are kept. A guest that opens an invitation of the profile after the link was confirmed is claimed the next time the account opens a contest from its list; claiming is idempotent
- Ending a link hands the invitations the account holds back to the guest accounts they came from (to nobody when no guest ever held them), in one transaction. The account's score attempts stay attributed to it. Nothing published changes
- Re-linking an `Ended` pair re-opens the same row. A candidate the participant declined (`Ended`, never confirmed) or a link they ended is not offered as a candidate again

## Lifecycle

- A link is `Confirmed` -> `Ended`. A suggested match the participant declines is stored as `Ended`
- Ended links are kept, so history stays explainable. They are deleted only when the account is erased, as described in the Account entity

## Privacy and Scope

- Backend only. Never synchronized to installations
- Contains no personal data itself; it references other entities
- Visible to the account holder and to system administrators

## Audit and Synchronization

- Creating, confirming, and ending a link are recorded in application logs and, where they affect a publication, as publication events
- Creating a link is idempotent for the same (`participant_profile_id`, `account_id`) pair
- Not synced. The installation learns only what it needs through the directory pull

## Implementation & Tests

- [`packages/soar_score_core/lib/models/accounts/participant_account_link.dart`](../../../packages/soar_score_core/lib/models/accounts/participant_account_link.dart)
- [`packages/soar_score_core/lib/repositories/participant_account_link_repository.dart`](../../../packages/soar_score_core/lib/repositories/participant_account_link_repository.dart)
- [`packages/soar_score_data/lib/repositories/participant_account_link_repository.dart`](../../../packages/soar_score_data/lib/repositories/participant_account_link_repository.dart)
- [`packages/soar_score_data/lib/schema/tables/participant_account_links_table.dart`](../../../packages/soar_score_data/lib/schema/tables/participant_account_links_table.dart)
