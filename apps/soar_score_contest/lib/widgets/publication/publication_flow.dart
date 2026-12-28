import 'package:material_ui/material_ui.dart';
import 'package:soar_score_core/soar_score_core.dart';

import '../../api_client_provider.dart';
import '../../auth/auth_session_inherited.dart';
import '../../l10n/app_localizations.dart';
import '../../services/publication/publication_actions.dart';
import '../../services/workspace/publication_facts.dart';
import 'publication_dialogs.dart';
import 'publication_text.dart';

/// The publish and visibility flows shared by the workspace card and the
/// Publication page: confirm, call the API, say what happened.
abstract final class PublicationFlow {
  static bool _signedIn(BuildContext context) =>
      authSessionOf(context)?.isSignedIn ?? false;

  /// Confirms and publishes [contest]; true when it was published.
  ///
  /// The dialog also offers to list the publication publicly, checked for a
  /// first publish and unchecked for an Unlisted publication, so an update
  /// never relists by itself. It is not offered for a Public publication or
  /// while a delisting request is pending. When publishing works but listing
  /// reports a failure, the message only says it is unconfirmed (the change
  /// may have been saved and its answer lost) and the result is still true,
  /// so the caller reads the publication again.
  static Future<bool> publish(
    BuildContext context, {
    required Contest contest,
    required PublicationFacts publication,
    required String policyText,
  }) async {
    final client = publicationClientOf(context);
    final signedIn = _signedIn(context);
    final messenger = ScaffoldMessenger.of(context);
    final l10n = AppLocalizations.of(context);
    if (client == null) {
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.publicationFailOther)),
      );
      return false;
    }
    final offerPublic =
        publication.visibility != PublicationVisibility.public &&
        !publication.delistPending;
    final choice = await confirmPublish(
      context,
      contest: contest,
      visibility: publication.visibility ?? PublicationVisibility.unlisted,
      policyText: policyText,
      listPublicly: offerPublic ? !publication.isPublished : null,
    );
    if (choice == null) {
      return false;
    }
    final actions = PublicationActions(client, signedIn: signedIn);
    final outcome = await actions.publish(
      contest,
      projectionRevision: publication.projection?.projectionRevision ?? 0,
    );
    if (!outcome.succeeded || !choice.listPublicly) {
      _report(messenger, l10n, outcome, l10n.publicationPublishedDone);
      return outcome.succeeded;
    }
    final listed = await actions.setVisibility(
      contest.id,
      PublicationVisibility.public,
    );
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          listed.succeeded
              ? l10n.publicationPublishedPublicDone
              : l10n.publicationPublishedListingUnconfirmed,
        ),
      ),
    );
    return true;
  }

  /// Switches the publication of [contestId] to [target]; asks first when it
  /// becomes Public. True when it changed.
  static Future<bool> changeVisibility(
    BuildContext context, {
    required Id contestId,
    required PublicationVisibility target,
  }) async {
    final client = publicationClientOf(context);
    final signedIn = _signedIn(context);
    final messenger = ScaffoldMessenger.of(context);
    final l10n = AppLocalizations.of(context);
    if (client == null) {
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.publicationFailOther)),
      );
      return false;
    }
    if (target == PublicationVisibility.public &&
        !await confirmMakePublic(context)) {
      return false;
    }
    final outcome = await PublicationActions(
      client,
      signedIn: signedIn,
    ).setVisibility(contestId, target);
    _report(
      messenger,
      l10n,
      outcome,
      l10n.publicationVisibilityDone(l10n.visibilityName(target)),
    );
    return outcome.succeeded;
  }

  /// Confirms and asks to delist the publication of [contestId]; true when
  /// the request was made.
  static Future<bool> requestDelisting(
    BuildContext context, {
    required Id contestId,
  }) async {
    final client = publicationClientOf(context);
    final signedIn = _signedIn(context);
    final messenger = ScaffoldMessenger.of(context);
    final l10n = AppLocalizations.of(context);
    if (client == null) {
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.publicationFailOther)),
      );
      return false;
    }
    final reason = await confirmRequestDelisting(context);
    if (reason == null) {
      return false;
    }
    final outcome = await PublicationActions(
      client,
      signedIn: signedIn,
    ).requestDelisting(contestId, reason: reason.isEmpty ? null : reason);
    _report(messenger, l10n, outcome, l10n.publicationDelistRequestedDone);
    return outcome.succeeded;
  }

  /// Withdraws the pending delisting request; true when it was withdrawn. A
  /// request that is no longer pending is reported and counts as a change,
  /// so the caller reads the publication again.
  static Future<bool> withdrawDelisting(
    BuildContext context, {
    required Id contestId,
  }) async {
    final client = publicationClientOf(context);
    final signedIn = _signedIn(context);
    final messenger = ScaffoldMessenger.of(context);
    final l10n = AppLocalizations.of(context);
    if (client == null) {
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.publicationFailOther)),
      );
      return false;
    }
    final outcome = await PublicationActions(
      client,
      signedIn: signedIn,
    ).withdrawDelisting(contestId);
    _report(messenger, l10n, outcome, l10n.publicationDelistWithdrawnDone);
    return outcome.succeeded ||
        outcome.failure == PublicationFailure.nothingPending;
  }

  static void _report(
    ScaffoldMessengerState messenger,
    AppLocalizations l10n,
    PublicationOutcome outcome,
    String done,
  ) {
    final failure = outcome.failure;
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          failure == null ? done : l10n.publicationFailure(failure),
        ),
      ),
    );
  }
}
