// ignore_for_file: deprecated_member_use
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('en')];

  /// Tooltip of the app bar button that opens the action menu.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get moreMenuTooltip;

  /// Action menu entry on the pilot overview that copies the pilot's invitation link.
  ///
  /// In en, this message translates to:
  /// **'Copy invitation link'**
  String get copyInvitationLink;

  /// Tooltip of the app bar button and text of the footer link that open the Application info page.
  ///
  /// In en, this message translates to:
  /// **'Application info'**
  String get appInfoLink;

  /// Title of the page that lists the licences, the Privacy Policy and the Terms.
  ///
  /// In en, this message translates to:
  /// **'Application info'**
  String get appInfoTitle;

  /// Tooltip of the back button on the Application info page.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get backLabel;

  /// Link to the public site page that lists the open source software this app uses.
  ///
  /// In en, this message translates to:
  /// **'Open source licences'**
  String get openSourceLicencesLink;

  /// Menu item that opens the licence list built into the app. It works without a network connection.
  ///
  /// In en, this message translates to:
  /// **'Licences in this app'**
  String get licencesInThisAppLink;

  /// Opens the support request form on the public site.
  ///
  /// In en, this message translates to:
  /// **'Get support'**
  String get supportLink;

  /// Link to the Privacy Policy on the public site.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get privacyPolicyLink;

  /// Link to the Terms of Service on the public site.
  ///
  /// In en, this message translates to:
  /// **'Terms'**
  String get termsLink;

  /// Snackbar when a link to the public site could not be opened.
  ///
  /// In en, this message translates to:
  /// **'Could not open the link. Check your network connection and try again.'**
  String get linkOpenFailed;

  /// Spoken label while the invitation link is checked.
  ///
  /// In en, this message translates to:
  /// **'Opening your link'**
  String get invitationOpening;

  /// Heading on the invitation page once the link is checked. The name is the pilot the link belongs to.
  ///
  /// In en, this message translates to:
  /// **'Hello, {name}'**
  String invitationHeading(String name);

  /// Explains what the invitation link does. Placeholder is the contest name.
  ///
  /// In en, this message translates to:
  /// **'You are scoring for {contest}. Continue as a guest to enter your scores. You can come back through the same link at any time.'**
  String invitationBody(String contest);

  /// Explains what a helper's invitation link does. Placeholder is the contest name.
  ///
  /// In en, this message translates to:
  /// **'You are helping your team in {contest}. Continue to see your team\'s pilots and enter scores for them. You can come back through the same link at any time.'**
  String invitationHelperBody(String contest);

  /// Hint on a pilot's overview when a helper has opened it. Placeholder is the pilot's name.
  ///
  /// In en, this message translates to:
  /// **'You are entering scores for {pilot}. Score a round in the order it is listed.'**
  String helperPilotHint(String pilot);

  /// Primary button on the invitation page for a helper's link.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueAsHelper;

  /// Primary button on the invitation page.
  ///
  /// In en, this message translates to:
  /// **'Continue as guest'**
  String get continueAsGuest;

  /// Button on the invitation page. Not connected yet.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signInButton;

  /// Button on the invitation page. Not connected yet.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get createAccountButton;

  /// Shown under the Sign in and Create account buttons while they are not connected.
  ///
  /// In en, this message translates to:
  /// **'Accounts are coming soon. For now, continue as a guest.'**
  String get accountsComingSoon;

  /// Explains the invitation page to a signed-in pilot. Placeholder is the contest name.
  ///
  /// In en, this message translates to:
  /// **'You are scoring for {contest}. Continue with your account to keep this pilot\'s scores with it, including any you entered as a guest.'**
  String invitationClaimBody(String contest);

  /// Primary button on the invitation page when the pilot is signed in. Placeholder is the account's name or email.
  ///
  /// In en, this message translates to:
  /// **'Continue as {name}'**
  String continueAsName(String name);

  /// Primary button on the invitation page when the pilot is signed in and the account has no name to show.
  ///
  /// In en, this message translates to:
  /// **'Continue with my account'**
  String get continueAsAccount;

  /// Hint under the Sign in and Create account buttons on the invitation page.
  ///
  /// In en, this message translates to:
  /// **'Sign in or create an account to keep your scores with it. Scores you enter as a guest come along.'**
  String get invitationKeepScores;

  /// Shown when a signed-in pilot opens an invitation link for a pilot that another account holds.
  ///
  /// In en, this message translates to:
  /// **'This pilot is already linked to another account. You can continue as a guest.'**
  String get claimAlreadyLinked;

  /// Shown when the invitation link stopped working while the pilot was signing in.
  ///
  /// In en, this message translates to:
  /// **'This link no longer works. Ask the contest director for a new one.'**
  String get claimInvalid;

  /// Shown when the account's sign-in was refused while claiming an invitation link.
  ///
  /// In en, this message translates to:
  /// **'Your sign-in has expired. Sign in again to continue with your account, or continue as a guest.'**
  String get claimSignInExpired;

  /// Shown when the server refuses to link the signed-in account to the pilot, for example when the account's email is not verified.
  ///
  /// In en, this message translates to:
  /// **'Your account cannot be linked to this pilot. You can continue as a guest.'**
  String get claimCannotLink;

  /// Shown when the invitation could not be claimed for the signed-in pilot.
  ///
  /// In en, this message translates to:
  /// **'Could not continue with your account. Try again, or continue as a guest.'**
  String get claimFailed;

  /// Heading when an invitation link is unknown, expired or replaced.
  ///
  /// In en, this message translates to:
  /// **'This link does not work'**
  String get invalidLinkTitle;

  /// Tells the person what to do about a link that does not work. Does not say why, on purpose.
  ///
  /// In en, this message translates to:
  /// **'The link may have expired or been replaced. Ask your contest director for your link.'**
  String get invalidLinkBody;

  /// Shown when the server could not be reached while checking an invitation link.
  ///
  /// In en, this message translates to:
  /// **'Could not open your link. Check your network connection and try again.'**
  String get invitationLoadFailed;

  /// Shown on the Submit button while the score is on its way.
  ///
  /// In en, this message translates to:
  /// **'Sending your score'**
  String get scoreSending;

  /// Heading when a score could not reach the server.
  ///
  /// In en, this message translates to:
  /// **'Not sent yet'**
  String get scoreQueuedTitle;

  /// Explains a score that has not reached the server.
  ///
  /// In en, this message translates to:
  /// **'Your score is saved on this phone and is not official yet. It will send again when the connection is back. You can also try now.'**
  String get scoreQueuedBody;

  /// Button that sends a waiting score again.
  ///
  /// In en, this message translates to:
  /// **'Try again now'**
  String get scoreRetryNow;

  /// Shown after the server accepted the score. The score is the server's calculation.
  ///
  /// In en, this message translates to:
  /// **'Official score: {score}'**
  String scoreAcceptedLine(String score);

  /// Shown after the server accepted the score, before it is official. The score is the server's calculation.
  ///
  /// In en, this message translates to:
  /// **'Score: {score}'**
  String scoreCalculatedLine(String score);

  /// The flight's score before normalising, from the server.
  ///
  /// In en, this message translates to:
  /// **'Raw score: {score}'**
  String scoreRawLine(String score);

  /// The pilot's score for the round, from the server.
  ///
  /// In en, this message translates to:
  /// **'Round score: {score}'**
  String scoreRoundLine(String score);

  /// The penalty points counted against the pilot so far, from the server.
  ///
  /// In en, this message translates to:
  /// **'Penalty so far: {score}'**
  String scorePenaltyLine(String score);

  /// Who entered the stored score.
  ///
  /// In en, this message translates to:
  /// **'Entered by {name}'**
  String scoreEnteredByLine(String name);

  /// On a round card: the person entered this score themselves.
  ///
  /// In en, this message translates to:
  /// **'Entered by you'**
  String get enteredByYou;

  /// On a round card: the person entered this score themselves, at a time of day.
  ///
  /// In en, this message translates to:
  /// **'Entered by you at {time}'**
  String enteredByYouAt(String time);

  /// Who entered a stored score, and at what time of day.
  ///
  /// In en, this message translates to:
  /// **'Entered by {name} at {time}'**
  String enteredByNameAt(String name, String time);

  /// Shown after the server accepted the score but gave no calculated value.
  ///
  /// In en, this message translates to:
  /// **'Your score was received.'**
  String get scoreAcceptedNoValue;

  /// Shown when the server already had a score for the flight.
  ///
  /// In en, this message translates to:
  /// **'This flight already has a score. The stored score stands.'**
  String get scoreAlreadyThere;

  /// Shown when the server already had a score for the flight. The score is the stored one.
  ///
  /// In en, this message translates to:
  /// **'This flight already has a score: {score}. The stored score stands.'**
  String scoreAlreadyThereWith(String score);

  /// Tooltip of the back button on the pilot overview, which goes to the team overview.
  ///
  /// In en, this message translates to:
  /// **'Back to pilots'**
  String get backToPilots;

  /// Button on a round card of the pilot overview, once a score was entered; opens the results of the pilot's group for that round.
  ///
  /// In en, this message translates to:
  /// **'Flight Results'**
  String get flightResults;

  /// Button shown after a score is submitted; opens the results of the pilot's group for that round.
  ///
  /// In en, this message translates to:
  /// **'See group results'**
  String get seeGroupResults;

  /// Shown when the entry form opens for a flight that is already scored.
  ///
  /// In en, this message translates to:
  /// **'This flight already has a score, so it is read-only. See the group results for the score.'**
  String get scoreExistingReadOnly;

  /// Shown when the server refused the values.
  ///
  /// In en, this message translates to:
  /// **'Check your entries. The score was not sent.'**
  String get scoreRejectedValidation;

  /// Shown when the contest or round no longer takes scores.
  ///
  /// In en, this message translates to:
  /// **'Scoring is closed for this flight. Ask your contest director.'**
  String get scoreRejectedClosed;

  /// Shown when this one score is locked on its own.
  ///
  /// In en, this message translates to:
  /// **'This score is locked. Ask your contest director.'**
  String get scoreRejectedLocked;

  /// Shown when an earlier round has no score yet.
  ///
  /// In en, this message translates to:
  /// **'Score the earlier round first.'**
  String get scoreRejectedOutOfOrder;

  /// Shown when the draw changed after the form was opened.
  ///
  /// In en, this message translates to:
  /// **'The draw changed. Go back to your rounds and open this round again.'**
  String get scoreRejectedStaleDraw;

  /// Shown when the guest session is no longer valid.
  ///
  /// In en, this message translates to:
  /// **'Your session has ended. Open your invitation link again.'**
  String get scoreRejectedSession;

  /// Shown for any other refusal.
  ///
  /// In en, this message translates to:
  /// **'The score was not accepted. Ask your contest director.'**
  String get scoreRejectedOther;

  /// Shown under a field the server refused when a score was submitted.
  ///
  /// In en, this message translates to:
  /// **'The server did not accept this value.'**
  String get scoreFieldRefused;

  /// Heading when an invitation link is valid but for a role this release does not support.
  ///
  /// In en, this message translates to:
  /// **'This link is not for scoring yet'**
  String get unsupportedRoleTitle;

  /// Explains a link for a role (such as a helper) that the app does not support yet.
  ///
  /// In en, this message translates to:
  /// **'Your link works, but this version of the app only supports pilots entering their own scores. Ask your contest director.'**
  String get unsupportedRoleBody;

  /// Button on a page whose session ended. Goes to the start page, where the person opens their link again.
  ///
  /// In en, this message translates to:
  /// **'Back to start'**
  String get backToStart;

  /// The contest is taking scores.
  ///
  /// In en, this message translates to:
  /// **'Scoring open'**
  String get scoringOpen;

  /// Scoring has not opened.
  ///
  /// In en, this message translates to:
  /// **'Scoring not open yet'**
  String get scoringNotStarted;

  /// The contest is not taking scores now.
  ///
  /// In en, this message translates to:
  /// **'Scoring closed'**
  String get scoringClosed;

  /// The contest is over.
  ///
  /// In en, this message translates to:
  /// **'Contest completed'**
  String get scoringCompleted;

  /// Tooltip of the button that ends the guest session and returns to the start page.
  ///
  /// In en, this message translates to:
  /// **'End session'**
  String get endSession;

  /// No description provided for @refreshResults.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get refreshResults;

  /// No description provided for @refreshingResults.
  ///
  /// In en, this message translates to:
  /// **'Refreshing…'**
  String get refreshingResults;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading'**
  String get loading;

  /// No description provided for @resultsRefreshHint.
  ///
  /// In en, this message translates to:
  /// **'Refresh to see the latest scores'**
  String get resultsRefreshHint;

  /// Local time of the last successful results fetch, not the score submission time.
  ///
  /// In en, this message translates to:
  /// **'Last refreshed: {time}'**
  String resultsLastRefreshed(String time);

  /// Shown when a results refresh fails but an earlier successful fetch is available.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t refresh; last updated {time}'**
  String resultsRefreshFailed(String time);

  /// Shown after the pilot's invitation link was copied to the clipboard.
  ///
  /// In en, this message translates to:
  /// **'Invitation link copied'**
  String get invitationLinkCopied;

  /// Shown when the pilot's invitation link could not be fetched to copy.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t copy the invitation link. Check your connection and try again.'**
  String get invitationLinkCopyFailed;

  /// Title of the dialog that shows the invitation link when the browser would not copy it.
  ///
  /// In en, this message translates to:
  /// **'Your invitation link'**
  String get invitationLinkDialogTitle;

  /// Explains why the invitation link is shown instead of copied.
  ///
  /// In en, this message translates to:
  /// **'Your browser would not copy it. Select the link and copy it yourself.'**
  String get invitationLinkDialogBody;

  /// Button that closes the invitation link dialog.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get invitationLinkDialogClose;

  /// Primary button at the bottom of the pilot overview that opens the contest results.
  ///
  /// In en, this message translates to:
  /// **'Results'**
  String get currentResults;

  /// Button at the bottom of the pilot overview that starts retiring the pilot.
  ///
  /// In en, this message translates to:
  /// **'Retire pilot'**
  String get retirePilot;

  /// Title of the dialog in which a pilot confirms retiring.
  ///
  /// In en, this message translates to:
  /// **'Retire from this contest?'**
  String get retireDialogTitle;

  /// What retiring does when the pilot has scores in earlier rounds. round is the round the retirement starts at, previous the round before it.
  ///
  /// In en, this message translates to:
  /// **'Your retirement starts at round {round}. Your scores up to round {previous} stay and count. Round {round} and the rounds after it are retired: no score is expected, and each counts as 0. Entry will be locked. The contest director can reinstate you.'**
  String retireDialogBody(int round, int previous);

  /// What retiring does when the pilot has no scores yet.
  ///
  /// In en, this message translates to:
  /// **'Your retirement starts at round 1. You have no scores yet, so every round is retired: no score is expected, and each counts as 0. Entry will be locked. The contest director can reinstate you.'**
  String get retireDialogBodyNoScores;

  /// Shown instead of the confirmation when the pilot is already retired. round is the round the retirement starts at.
  ///
  /// In en, this message translates to:
  /// **'You are already retired from round {round}.'**
  String retireDialogAlreadyRetired(int round);

  /// Retiring refused: the contest is complete or locked, or scoring is not open to pilots.
  ///
  /// In en, this message translates to:
  /// **'Scoring is closed for this contest, so you cannot retire now.'**
  String get retireDialogClosed;

  /// Retiring refused: the contest has no draw yet.
  ///
  /// In en, this message translates to:
  /// **'This contest is not taking scores yet, so you cannot retire now.'**
  String get retireDialogNotAvailable;

  /// Retiring refused: the pilot has an entry in every round.
  ///
  /// In en, this message translates to:
  /// **'Every round already has an entry, so there is nothing left to retire from.'**
  String get retireDialogNoRoundsLeft;

  /// Button that confirms retiring.
  ///
  /// In en, this message translates to:
  /// **'Retire'**
  String get retireDialogConfirm;

  /// Button that closes the retire dialog without retiring.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get retireDialogCancel;

  /// Button that closes the retire dialog when there is nothing to confirm.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get retireDialogClose;

  /// Button in the retire dialog that repeats a request that failed.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get retireDialogTryAgain;

  /// Chip on the pilot overview of a retired pilot. round is the round the retirement starts at.
  ///
  /// In en, this message translates to:
  /// **'Retired from round {round}'**
  String scoringRetired(int round);

  /// Chip on the pilot overview of a retired pilot when the round is not known.
  ///
  /// In en, this message translates to:
  /// **'Retired'**
  String get scoringRetiredPlain;

  /// Note under the results: a pilot's own scores are preliminary; used when the contest's official-score rule is unknown.
  ///
  /// In en, this message translates to:
  /// **'Scores are preliminary until the contest makes them official. Until then they can change.'**
  String get preliminaryNoteGeneral;

  /// Note under the results when scores become official at the end of the round.
  ///
  /// In en, this message translates to:
  /// **'These scores are preliminary. Each score becomes official when all required scores for its round have been submitted. Until then it can change.'**
  String get preliminaryNoteEndOfRound;

  /// Note under the results when scores become official at the end of the group.
  ///
  /// In en, this message translates to:
  /// **'These scores are preliminary. Each score becomes official when all required scores for its group have been submitted. Until then it can change.'**
  String get preliminaryNoteEndOfGroup;

  /// Note under the results when only the director makes scores official.
  ///
  /// In en, this message translates to:
  /// **'These scores are preliminary. Each score becomes official when the director makes it official. Until then it can change.'**
  String get preliminaryNoteManual;

  /// Added to the preliminary note when a review is open, or may be opened.
  ///
  /// In en, this message translates to:
  /// **'A score under review is held: it stays as entered and is not made official until the review is decided.'**
  String get preliminaryNoteReviewHold;

  /// On the group results of a round with a task, what the numbers are.
  ///
  /// In en, this message translates to:
  /// **'Raw is the points from the attempts. Score is the round score that counts. A dash means no value yet.'**
  String get groupTaskExplained;

  /// Column heading of the group results of a round with a task.
  ///
  /// In en, this message translates to:
  /// **'Pilot and attempts'**
  String get groupPilotAndAttempts;

  /// Column heading for the raw score.
  ///
  /// In en, this message translates to:
  /// **'Raw'**
  String get groupRawColumn;

  /// Column heading for the round score.
  ///
  /// In en, this message translates to:
  /// **'Score'**
  String get groupScoreColumn;

  /// After the reader's own name in the group results.
  ///
  /// In en, this message translates to:
  /// **'(you)'**
  String get groupYou;

  /// Under a raw score the working time limits: what the attempts add up to.
  ///
  /// In en, this message translates to:
  /// **'from {sum}'**
  String groupRawFrom(String sum);

  /// Screen reader text of a raw score in the group results.
  ///
  /// In en, this message translates to:
  /// **'Raw score {points} points'**
  String groupRawSays(String points);

  /// Screen reader text of a round score in the group results.
  ///
  /// In en, this message translates to:
  /// **'Score {score}'**
  String groupScoreSays(String score);

  /// Screen reader text of a missing raw score.
  ///
  /// In en, this message translates to:
  /// **'No raw score yet'**
  String get groupNoRaw;

  /// Chip of a pilot without a score in the group results.
  ///
  /// In en, this message translates to:
  /// **'No score yet'**
  String get groupNoScoreYet;

  /// Beside the No score yet chip.
  ///
  /// In en, this message translates to:
  /// **'Not in the standings for this round.'**
  String get groupNoScoreNote;

  /// Beside the Retired chip in the group results.
  ///
  /// In en, this message translates to:
  /// **'No flight expected after retirement.'**
  String get groupRetiredNote;

  /// Chip of a pilot whose score is under review.
  ///
  /// In en, this message translates to:
  /// **'Pending review'**
  String get groupReviewPending;

  /// Beside the Pending review chip.
  ///
  /// In en, this message translates to:
  /// **'The review keeps the original entry.'**
  String get groupReviewNote;

  /// Key of the group results: a time over the most.
  ///
  /// In en, this message translates to:
  /// **'The time was over the most an attempt can score, so this is what counts'**
  String get groupKeyCapped;

  /// Key of the group results: a zero.
  ///
  /// In en, this message translates to:
  /// **'Flown, scored zero'**
  String get groupKeyZero;

  /// Key of the group results: a dash.
  ///
  /// In en, this message translates to:
  /// **'Not flown'**
  String get groupKeyNotFlown;

  /// Screen reader label of a pilot in the team overview, whose button opens the pilot's rounds.
  ///
  /// In en, this message translates to:
  /// **'{details}. Open rounds.'**
  String teamPilotOpens(String details);

  /// Chip on a group results row whose flight scored zero with no reason code.
  ///
  /// In en, this message translates to:
  /// **'Zero recorded'**
  String get groupZeroRecorded;

  /// Chip on a group results row whose flight scored zero. The reason is a label such as out of bounds.
  ///
  /// In en, this message translates to:
  /// **'Zero: {reason}'**
  String groupZeroWithReason(String reason);

  /// Zero reason: the flight left the field boundary. Follows 'Zero: '.
  ///
  /// In en, this message translates to:
  /// **'out of bounds'**
  String get zeroReasonOutOfBounds;

  /// Zero reason: the motor was restarted. Follows 'Zero: '.
  ///
  /// In en, this message translates to:
  /// **'motor restart'**
  String get zeroReasonMotorRestart;

  /// Zero reason: no launch altitude was recorded. Follows 'Zero: '.
  ///
  /// In en, this message translates to:
  /// **'no altitude recorded'**
  String get zeroReasonNoAltitudeRecorded;

  /// Zero reason: the flight overran the window by more than a minute. Follows 'Zero: '.
  ///
  /// In en, this message translates to:
  /// **'overflight over one minute'**
  String get zeroReasonOverflight;

  /// Zero reason of F3L and F5L: the model landed more than 30 seconds after the working time ended. Follows 'Zero: '.
  ///
  /// In en, this message translates to:
  /// **'over 30 seconds late'**
  String get zeroReasonOver30Late;

  /// Zero reason of F5L: the launch limiter was not set as the rules require. Follows 'Zero: '.
  ///
  /// In en, this message translates to:
  /// **'launch limiter invalid'**
  String get zeroReasonLimiterInvalid;

  /// Headline of the landing page.
  ///
  /// In en, this message translates to:
  /// **'Score your flights at the field'**
  String get homeHeadline;

  /// Intro text of the landing page.
  ///
  /// In en, this message translates to:
  /// **'This is the self-scoring app for RC Soar Score. Open the link your contest director sent you to start scoring.'**
  String get homeIntro;

  /// Landing page button that opens the sign-up page of the identity provider.
  ///
  /// In en, this message translates to:
  /// **'Sign up'**
  String get homeSignUpButton;

  /// Landing page note shown in a build where signing in is not available.
  ///
  /// In en, this message translates to:
  /// **'Sign in and sign up are coming in a future release, when pilots can create accounts that track their results over time.'**
  String get homeAccountsComingSoon;

  /// Screen reader hint of the landing page's disabled sign-in buttons.
  ///
  /// In en, this message translates to:
  /// **'Sign in and sign up are not available yet. Use the link your contest director sent you.'**
  String get homeAccountsUnavailableHint;

  /// Landing page line for a signed-in pilot. The placeholder is their name or email.
  ///
  /// In en, this message translates to:
  /// **'Signed in as {name}'**
  String homeSignedInAs(String name);

  /// Landing page line for a signed-in pilot whose name is not known.
  ///
  /// In en, this message translates to:
  /// **'You are signed in.'**
  String get homeSignedIn;

  /// Title of the signed-in pilot's contests page.
  ///
  /// In en, this message translates to:
  /// **'Contests'**
  String get contestsTitle;

  /// Contests page when nobody is signed in.
  ///
  /// In en, this message translates to:
  /// **'Sign in to see the contests you are in.'**
  String get contestsSignedOutMessage;

  /// Heading of the contests page when the signed-in pilot has no contest.
  ///
  /// In en, this message translates to:
  /// **'No contests yet'**
  String get contestsEmptyTitle;

  /// Explains how a contest gets onto the empty contests page.
  ///
  /// In en, this message translates to:
  /// **'When a contest director invites you, the contest shows up here. You can also open the link or scan the QR code on your score card.'**
  String get contestsEmptyBody;

  /// Section heading and status of a contest that has not started running.
  ///
  /// In en, this message translates to:
  /// **'Invited'**
  String get contestPhaseInvited;

  /// Section heading and status of a running contest.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get contestPhaseInProgress;

  /// Section heading and status of a finished contest.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get contestPhaseCompleted;

  /// Under the Completed heading on the contests page.
  ///
  /// In en, this message translates to:
  /// **'Completed contests stay on this list for a day.'**
  String get contestsCompletedNote;

  /// Heading of the list of the signed-in pilot's finished contests on the account page.
  ///
  /// In en, this message translates to:
  /// **'Past contests'**
  String get pastContestsTitle;

  /// Under the Past contests heading: when a finished contest leaves the contests page and appears here.
  ///
  /// In en, this message translates to:
  /// **'Contests move here a day after they finish.'**
  String get pastContestsNote;

  /// Past contests list when the pilot has no finished contest.
  ///
  /// In en, this message translates to:
  /// **'No finished contests yet. They show up here after they end.'**
  String get pastContestsEmpty;

  /// Past contests list when loading a page failed.
  ///
  /// In en, this message translates to:
  /// **'Could not load your past contests.'**
  String get pastContestsLoadFailed;

  /// Button that loads the past contests again after a failure.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get pastContestsRetry;

  /// Button that loads the next page of past contests.
  ///
  /// In en, this message translates to:
  /// **'Show more'**
  String get pastContestsShowMore;

  /// The first and last day of a contest. The placeholders are dates already formatted for the language.
  ///
  /// In en, this message translates to:
  /// **'{start} to {end}'**
  String contestDatesRange(String start, String end);

  /// Button on a contest in the list that opens its results on the public site.
  ///
  /// In en, this message translates to:
  /// **'Public results'**
  String get contestPublicResults;

  /// Snackbar when opening a contest from the list failed.
  ///
  /// In en, this message translates to:
  /// **'Could not open this contest. Check your connection and try again.'**
  String get contestOpenFailed;

  /// Snackbar when the contest the pilot tapped has left their list.
  ///
  /// In en, this message translates to:
  /// **'This contest is no longer on your list.'**
  String get contestNotOnList;

  /// Snackbar when opening a contest failed because the sign-in is no longer accepted.
  ///
  /// In en, this message translates to:
  /// **'Your sign-in has ended. Sign in again to open this contest.'**
  String get contestSignInEnded;

  /// Button that starts a new sign-in after the server stopped accepting the old one.
  ///
  /// In en, this message translates to:
  /// **'Sign in again'**
  String get signInAgainButton;

  /// Snackbar or message when an account action failed because the sign-in is no longer accepted.
  ///
  /// In en, this message translates to:
  /// **'Your sign-in has ended. Sign in again to continue.'**
  String get accountSignInEnded;

  /// Screen reader label of the large brand lockup on the landing and invitation pages.
  ///
  /// In en, this message translates to:
  /// **'RC Soar Score, glider contest scoring'**
  String get brandLogoLabel;

  /// Screen reader label of the brand mark in the top bar.
  ///
  /// In en, this message translates to:
  /// **'Soar Score'**
  String get appBarLogoLabel;

  /// Tooltip and label of the top bar button that opens the account page.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get appBarAccountTooltip;

  /// Tooltip and label of the top bar's default back button.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get appBarBackTooltip;

  /// Shown on a page that failed to load for a reason with no message of its own.
  ///
  /// In en, this message translates to:
  /// **'Could not load this page. Check your connection and try again.'**
  String get loadFailedGeneric;

  /// Screen reader label of a pilot's Unlink button on the account page.
  ///
  /// In en, this message translates to:
  /// **'Unlink {pilot}'**
  String accountUnlinkFor(String pilot);

  /// Screen reader label of a contest's Public results button.
  ///
  /// In en, this message translates to:
  /// **'Public results for {contest}'**
  String contestPublicResultsFor(String contest);

  /// Landing page button that opens the signed-in pilot's contest list.
  ///
  /// In en, this message translates to:
  /// **'My contests'**
  String get homeMyContests;

  /// Landing page button that signs the pilot out.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get homeSignOutButton;

  /// Landing page message when the sign-in redirect could not start.
  ///
  /// In en, this message translates to:
  /// **'Sign-in could not be started. Try again.'**
  String get homeSignInFailed;

  /// Landing page hint for a pilot who lost their invitation link.
  ///
  /// In en, this message translates to:
  /// **'Lost your link? Ask your contest director to send your link again.'**
  String get homeLostLink;

  /// Landing page message when signing out failed.
  ///
  /// In en, this message translates to:
  /// **'Sign-out could not be completed. Try again.'**
  String get homeSignOutFailed;

  /// Title of the card that asks a signed-in pilot to confirm the pilot their email matches.
  ///
  /// In en, this message translates to:
  /// **'Is this you?'**
  String get isThisYouTitle;

  /// Body of the Is this you card. The placeholder is the pilot name as the contest director typed it.
  ///
  /// In en, this message translates to:
  /// **'The email on your account matches the pilot {name}.'**
  String isThisYouMatches(String name);

  /// One contest line of the Is this you card.
  ///
  /// In en, this message translates to:
  /// **'{contest}, {dates}'**
  String isThisYouContest(String contest, String dates);

  /// Is this you card button that links the account to the pilot.
  ///
  /// In en, this message translates to:
  /// **'Yes, that\'s me'**
  String get isThisYouConfirm;

  /// Is this you card button that says the pilot is someone else; the match is not offered again.
  ///
  /// In en, this message translates to:
  /// **'Not me'**
  String get isThisYouDecline;

  /// Is this you card message when the answer could not be sent.
  ///
  /// In en, this message translates to:
  /// **'Could not save your answer. Try again.'**
  String get isThisYouFailed;

  /// Is this you card message when another account holds the pilot.
  ///
  /// In en, this message translates to:
  /// **'This pilot is already linked to another account.'**
  String get isThisYouAlreadyLinked;

  /// Is this you card message when the match no longer exists.
  ///
  /// In en, this message translates to:
  /// **'This match is no longer available.'**
  String get isThisYouNoLongerAvailable;

  /// Contests page note when the Is this you matches could not be loaded.
  ///
  /// In en, this message translates to:
  /// **'Could not check for matching pilots.'**
  String get isThisYouLoadFailed;

  /// Button that loads the Is this you matches again.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get isThisYouRetry;

  /// Title of the page where a pilot says what contest directors may find.
  ///
  /// In en, this message translates to:
  /// **'Your details'**
  String get detailsTitle;

  /// Intro under the details page title.
  ///
  /// In en, this message translates to:
  /// **'Check your name and choose what contest directors can see. You can change this later.'**
  String get detailsIntro;

  /// Label of the first name field on the details page.
  ///
  /// In en, this message translates to:
  /// **'First name'**
  String get detailsFirstName;

  /// Label of the last name field on the details page.
  ///
  /// In en, this message translates to:
  /// **'Last name'**
  String get detailsLastName;

  /// Error under a blank name field on the details page.
  ///
  /// In en, this message translates to:
  /// **'Enter your name'**
  String get detailsNameRequired;

  /// Checkbox on the details page that lists the pilot in the directory.
  ///
  /// In en, this message translates to:
  /// **'Let contest directors find me'**
  String get detailsListedTitle;

  /// Help under the 'find me' checkbox.
  ///
  /// In en, this message translates to:
  /// **'A director can look you up and add you to a contest without typing your details. They never see whether you are unlisted.'**
  String get detailsListedHelp;

  /// Checkbox on the details page; ticked means directors do not see the email.
  ///
  /// In en, this message translates to:
  /// **'Keep my email private'**
  String get detailsEmailPrivateTitle;

  /// Help under the 'keep my email private' checkbox.
  ///
  /// In en, this message translates to:
  /// **'Directors are only told that an email is available to the system.'**
  String get detailsEmailPrivateHelp;

  /// Heading of the collapsed section with the optional directory fields.
  ///
  /// In en, this message translates to:
  /// **'More details (optional)'**
  String get detailsMoreHeading;

  /// Label of the optional FAI number field.
  ///
  /// In en, this message translates to:
  /// **'FAI number'**
  String get detailsFaiNumber;

  /// Label of the optional national organization ID field.
  ///
  /// In en, this message translates to:
  /// **'National ID'**
  String get detailsNationalId;

  /// Label of the optional club field.
  ///
  /// In en, this message translates to:
  /// **'Club'**
  String get detailsClub;

  /// Label of the optional country field.
  ///
  /// In en, this message translates to:
  /// **'Country'**
  String get detailsCountry;

  /// Button that saves the details and goes to the contests.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get detailsContinue;

  /// Shown when saving the details page failed.
  ///
  /// In en, this message translates to:
  /// **'Your details could not be saved. Check your connection and try again.'**
  String get detailsSaveFailed;

  /// Title of the card on the contests page that asks a pilot with no entry to set their details.
  ///
  /// In en, this message translates to:
  /// **'Let directors find you'**
  String get detailsPromptTitle;

  /// Body of the details prompt card.
  ///
  /// In en, this message translates to:
  /// **'Choose whether contest directors can find you, so they can add you to a contest.'**
  String get detailsPromptBody;

  /// Button on the details prompt card.
  ///
  /// In en, this message translates to:
  /// **'Set your details'**
  String get detailsPromptAction;

  /// Button on the details page that saves and returns to the account page.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get detailsSave;

  /// Title of the account page.
  ///
  /// In en, this message translates to:
  /// **'Your account'**
  String get accountTitle;

  /// Heading of the directory details section on the account page.
  ///
  /// In en, this message translates to:
  /// **'Your details'**
  String get accountDetailsHeading;

  /// Shown on the account page when the pilot has no directory entry.
  ///
  /// In en, this message translates to:
  /// **'Contest directors cannot find you yet. Set your details to let them add you to a contest.'**
  String get accountNoEntry;

  /// Button on the account page that opens the details form.
  ///
  /// In en, this message translates to:
  /// **'Edit details'**
  String get accountEditDetails;

  /// Button on the account page when there is no directory entry.
  ///
  /// In en, this message translates to:
  /// **'Set your details'**
  String get accountSetDetails;

  /// Account page line when the pilot is listed.
  ///
  /// In en, this message translates to:
  /// **'Contest directors can find you'**
  String get accountListed;

  /// Account page line when the pilot is not listed.
  ///
  /// In en, this message translates to:
  /// **'Contest directors cannot find you'**
  String get accountUnlisted;

  /// Account page line when the email is private.
  ///
  /// In en, this message translates to:
  /// **'Your email is private'**
  String get accountEmailPrivate;

  /// Account page line when the email is visible to directors.
  ///
  /// In en, this message translates to:
  /// **'Contest directors can see your email'**
  String get accountEmailShared;

  /// Button on the account page that deletes the directory entry.
  ///
  /// In en, this message translates to:
  /// **'Remove me from the directory'**
  String get accountRemoveEntry;

  /// Title of the dialog confirming removal of the directory entry.
  ///
  /// In en, this message translates to:
  /// **'Remove your directory entry?'**
  String get accountRemoveTitle;

  /// Body of the dialog confirming removal of the directory entry.
  ///
  /// In en, this message translates to:
  /// **'Directors will no longer be able to find you. Nothing already published changes.'**
  String get accountRemoveBody;

  /// Confirm button in the remove-entry dialog.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get accountRemoveConfirm;

  /// Snack bar when removing the directory entry failed.
  ///
  /// In en, this message translates to:
  /// **'Your entry could not be removed. Check your connection and try again.'**
  String get accountRemoveFailed;

  /// Heading of the linked pilots section on the account page.
  ///
  /// In en, this message translates to:
  /// **'Pilots linked to your account'**
  String get accountLinksHeading;

  /// Shown when the account has no confirmed links.
  ///
  /// In en, this message translates to:
  /// **'No pilots are linked to your account.'**
  String get accountLinksEmpty;

  /// Button that ends a link to a pilot.
  ///
  /// In en, this message translates to:
  /// **'Unlink'**
  String get accountUnlink;

  /// Title of the unlink dialog.
  ///
  /// In en, this message translates to:
  /// **'Unlink this pilot?'**
  String get accountUnlinkTitle;

  /// Body of the unlink dialog.
  ///
  /// In en, this message translates to:
  /// **'This removes the contests of this pilot from your list and ends access through your account. Nothing already published changes, and later results use the name the contest director typed. Your invitation link still works without signing in.'**
  String get accountUnlinkBody;

  /// Confirm button in the unlink dialog.
  ///
  /// In en, this message translates to:
  /// **'Unlink'**
  String get accountUnlinkConfirm;

  /// Snack bar when ending a link failed.
  ///
  /// In en, this message translates to:
  /// **'The link could not be ended. Check your connection and try again.'**
  String get accountUnlinkFailed;

  /// Cancel button in the account page dialogs.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get accountCancel;

  /// Tooltip of the back arrow on the account page.
  ///
  /// In en, this message translates to:
  /// **'Back to contests'**
  String get accountBackToContests;

  /// Card text on the pilot overview for the pilot awarded a re-flight that is flown by moving to a later group of the same round. {group} is the letter of the group they fly.
  ///
  /// In en, this message translates to:
  /// **'Re-Flight granted; flying Group {group}'**
  String reFlightCardMove(String group);

  /// Card text on the pilot overview for the pilot awarded a re-flight of a drawn group or of the whole group. {group} is the letter of the group that is re-flown.
  ///
  /// In en, this message translates to:
  /// **'Re-Flight granted for Group {group}'**
  String reFlightCardClaimed(String group);

  /// Card text on the pilot overview for a pilot who flies a re-flight group without having been awarded the re-flight. {group} is the letter of the group that is re-flown.
  ///
  /// In en, this message translates to:
  /// **'Selected for re-flight of Group {group}.'**
  String reFlightCardSelected(String group);

  /// Heading of a group of its own that flies a re-flight: the re-flown group and the re-flight's number.
  ///
  /// In en, this message translates to:
  /// **'Group {group} Re-Flight {number}'**
  String reFlightGroupHeading(String group, int number);

  /// Heading of an ordinary group a pilot flies a re-flight in.
  ///
  /// In en, this message translates to:
  /// **'Group {group}'**
  String reFlightGroupName(String group);

  /// Short label of a flight that is a re-flight, on the pilot overview and the score entry page.
  ///
  /// In en, this message translates to:
  /// **'Re-Flight'**
  String get reFlightChip;

  /// Status chip of an original flight that the pilot was granted a re-flight of: it does not have to be scored.
  ///
  /// In en, this message translates to:
  /// **'Re-Flight granted'**
  String get reFlightGrantedChip;

  /// Note on the score entry page when the flight is a re-flight.
  ///
  /// In en, this message translates to:
  /// **'This flight is a re-flight. Enter its score the way you would for any round.'**
  String get reFlightEntryNotice;

  /// Note on the pilot overview under a granted re-flight whose group does not exist yet (a draw in progress).
  ///
  /// In en, this message translates to:
  /// **'The group for the re-flight is still being arranged. Your director will tell you when to fly it.'**
  String get reFlightPendingNote;

  /// Button on the pilot overview under a group of a round that has a re-flight; opens the results of that group.
  ///
  /// In en, this message translates to:
  /// **'View Results'**
  String get viewResults;

  /// Screen reader label of a View Results button; {group} names the group, such as Group B or Group B Re-Flight 1.
  ///
  /// In en, this message translates to:
  /// **'View results of {group}'**
  String viewResultsSemantics(String group);

  /// The pilot's round score on a round with a re-flight.
  ///
  /// In en, this message translates to:
  /// **'Round score {score}'**
  String reFlightRoundScore(String score);

  /// The pilot's round score on a round with a re-flight while it rests on scores that are not official yet.
  ///
  /// In en, this message translates to:
  /// **'Round score {score} (preliminary)'**
  String reFlightRoundScorePreliminary(String score);

  /// Shown in the group results in place of the score pieces for a flight the pilot was granted a re-flight of.
  ///
  /// In en, this message translates to:
  /// **'Re-Flight granted to pilot'**
  String get reFlightGrantedToPilot;

  /// Note under a flight in the group results that the pilot's round score does not use (shown struck through).
  ///
  /// In en, this message translates to:
  /// **'This flight does not count: the pilot\'s round score is another flight.'**
  String get reFlightNotCounted;

  /// Legend of the dagger indicator under the standings and the group results.
  ///
  /// In en, this message translates to:
  /// **'† Re-flight result: the pilot claimed the re-flight and its score is the round score.'**
  String get roundIndicatorClaimedLegend;

  /// Legend of the double dagger indicator under the standings and the group results.
  ///
  /// In en, this message translates to:
  /// **'‡ Improved by a re-flight: the pilot did not claim it, and the re-flight score was higher and counted.'**
  String get roundIndicatorImprovedLegend;

  /// Screen reader label of the dagger next to a score in the standings; {rounds} lists the round numbers.
  ///
  /// In en, this message translates to:
  /// **'Re-flight result, rounds {rounds}'**
  String roundIndicatorClaimedSemantics(String rounds);

  /// Screen reader label of the double dagger next to a score in the standings; {rounds} lists the round numbers.
  ///
  /// In en, this message translates to:
  /// **'Improved by a re-flight, rounds {rounds}'**
  String roundIndicatorImprovedSemantics(String rounds);

  /// Title of the helper page that lists the helper's team and its standing.
  ///
  /// In en, this message translates to:
  /// **'Team overview'**
  String get teamOverviewTitle;

  /// Line under the team name on the team overview.
  ///
  /// In en, this message translates to:
  /// **'Your pilots. Who flies next, and who needs a score.'**
  String get teamOverviewIntro;

  /// Heading of the list of team pilots.
  ///
  /// In en, this message translates to:
  /// **'Pilots'**
  String get teamPilotsHeading;

  /// Pilot number under a name on the team overview.
  ///
  /// In en, this message translates to:
  /// **'Pilot {number}'**
  String teamPilotNumber(int number);

  /// A flight on the team overview.
  ///
  /// In en, this message translates to:
  /// **'Round {round} · Group {group} · Lane {lane}'**
  String teamFlightSlot(int round, String group, int lane);

  /// A flight on the team overview when the group has no lanes.
  ///
  /// In en, this message translates to:
  /// **'Round {round} · Group {group}'**
  String teamFlightSlotNoLane(int round, String group);

  /// Chip on a team pilot who is flying now, by entered scores.
  ///
  /// In en, this message translates to:
  /// **'Up now'**
  String get teamUpNow;

  /// Chip on a team pilot who flies next, by entered scores.
  ///
  /// In en, this message translates to:
  /// **'Up next'**
  String get teamUpNext;

  /// Chip on a team pilot who flew in the latest scored group and has no score yet.
  ///
  /// In en, this message translates to:
  /// **'Just flown'**
  String get teamJustFlown;

  /// Chip on a retired team pilot.
  ///
  /// In en, this message translates to:
  /// **'Retired'**
  String get teamRetired;

  /// Line on a retired team pilot.
  ///
  /// In en, this message translates to:
  /// **'Not flying. Future rounds count as zero.'**
  String get teamRetiredNote;

  /// Note under the team pilot list.
  ///
  /// In en, this message translates to:
  /// **'These labels use entered scores, so they can lag what is happening on the field.'**
  String get teamIndicatorsNote;

  /// Shown when no team pilot has another flight in the draw.
  ///
  /// In en, this message translates to:
  /// **'No further flight is drawn for your team.'**
  String get teamNoFurtherFlight;

  /// Heading of the standings of all teams.
  ///
  /// In en, this message translates to:
  /// **'Team standings'**
  String get teamStandingsHeading;

  /// Name column header of the team standings.
  ///
  /// In en, this message translates to:
  /// **'Team'**
  String get teamColumn;

  /// Marks the helper's own team in the team standings.
  ///
  /// In en, this message translates to:
  /// **'(your team)'**
  String get teamYourTeam;

  /// Button on the team overview that opens the results page.
  ///
  /// In en, this message translates to:
  /// **'See all results'**
  String get teamSeeAllResults;

  /// Note under the team standings when overall results are hidden after a round.
  ///
  /// In en, this message translates to:
  /// **'Standings are held at round {round} while the director hides results.'**
  String teamStandingsHeld(int round);

  /// Line on a just-flown team pilot. The flight is the one that needs a score, for example "Round 3 · Group A · Lane 2".
  ///
  /// In en, this message translates to:
  /// **'No score entered yet for {flight}.'**
  String teamNoScoreYetFor(String flight);

  /// Button on a just-flown team pilot that opens the score form. The flight is the one that needs a score.
  ///
  /// In en, this message translates to:
  /// **'Enter score for {flight}'**
  String teamEnterScoreFor(String flight);

  /// Note on the review card and page when the score, its group or its round is locked, but a review can still be requested.
  ///
  /// In en, this message translates to:
  /// **'This score is locked. You can still ask for a review. The director will see your request and can unlock the score to approve it.'**
  String get reviewLockedNote;

  /// Button that opens the review request form for a submitted score.
  ///
  /// In en, this message translates to:
  /// **'Request review'**
  String get reviewRequestAction;

  /// Button that opens a review request that was already sent.
  ///
  /// In en, this message translates to:
  /// **'View review request'**
  String get reviewViewAction;

  /// Heading of the review card under a submitted score.
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get reviewSectionTitle;

  /// Text above the Request review button.
  ///
  /// In en, this message translates to:
  /// **'If something in this score looks wrong, you can ask the contest director to review it. Your score stays as entered until the director decides.'**
  String get reviewSectionIntro;

  /// Title of the review request page.
  ///
  /// In en, this message translates to:
  /// **'Request a review'**
  String get reviewPageTitle;

  /// Back button label on the review request page.
  ///
  /// In en, this message translates to:
  /// **'Back to the score'**
  String get reviewBackToScore;

  /// Explains the review request form.
  ///
  /// In en, this message translates to:
  /// **'The form starts from the score as entered. Change the values you think are wrong, and add a note for the director. Send is available once a value changes.'**
  String get reviewFormIntro;

  /// Label of the note field on the review request form.
  ///
  /// In en, this message translates to:
  /// **'Message to the director (optional)'**
  String get reviewMessageLabel;

  /// Hint of the note field on the review request form.
  ///
  /// In en, this message translates to:
  /// **'Say what you think is wrong. At most 500 characters.'**
  String get reviewMessageHint;

  /// Button that sends a review request.
  ///
  /// In en, this message translates to:
  /// **'Send review request'**
  String get reviewSubmit;

  /// Shown on the send button while the request is on its way.
  ///
  /// In en, this message translates to:
  /// **'Sending your request'**
  String get reviewSending;

  /// Shown under the send button until a value is changed.
  ///
  /// In en, this message translates to:
  /// **'Change a value to send a request.'**
  String get reviewNoChangeHint;

  /// Under Send in a review request, when the attempts were only put in another order and the task takes them in any order.
  ///
  /// In en, this message translates to:
  /// **'The same times in a different order are not a change in this task. Change a value to send a request.'**
  String get reviewReorderedHint;

  /// In a review request, what was entered where the value is changed.
  ///
  /// In en, this message translates to:
  /// **'Submitted: {value}'**
  String reviewSubmittedValue(String value);

  /// In a review request, before the raw score of the score as entered.
  ///
  /// In en, this message translates to:
  /// **'As submitted'**
  String get reviewAsSubmitted;

  /// In a review request, before the raw score of the values asked for.
  ///
  /// In en, this message translates to:
  /// **'As requested'**
  String get reviewAsRequested;

  /// Screen reader label of the Check button above the keyboard, in a review request.
  ///
  /// In en, this message translates to:
  /// **'Go to the raw score and Send'**
  String get reviewCheckSays;

  /// Heading when a review request could not reach the server.
  ///
  /// In en, this message translates to:
  /// **'Not sent yet'**
  String get reviewQueuedTitle;

  /// Explains a review request that has not reached the server.
  ///
  /// In en, this message translates to:
  /// **'Your request is waiting on this page and has not reached the director. It will send again when the connection is back. Keep this page open, or try now.'**
  String get reviewQueuedBody;

  /// Button that sends a waiting review request again.
  ///
  /// In en, this message translates to:
  /// **'Try again now'**
  String get reviewRetryNow;

  /// Marker next to a value that differs from the score as entered.
  ///
  /// In en, this message translates to:
  /// **'Changed'**
  String get reviewChangedMarker;

  /// Spoken label of a changed value.
  ///
  /// In en, this message translates to:
  /// **'{label}, changed'**
  String reviewChangedSemantics(String label);

  /// Heading of a review request waiting for the director.
  ///
  /// In en, this message translates to:
  /// **'Review requested'**
  String get reviewPendingTitle;

  /// Explains an open review request.
  ///
  /// In en, this message translates to:
  /// **'The director has not decided yet. Your score stays as entered until then, and the values below are what was asked for.'**
  String get reviewPendingBody;

  /// Who sent the review request.
  ///
  /// In en, this message translates to:
  /// **'{by, select, helper{Requested by a helper} other{Requested by the pilot}}'**
  String reviewRequestedBy(String by);

  /// The note sent with the request.
  ///
  /// In en, this message translates to:
  /// **'Message: {message}'**
  String reviewYourMessage(String message);

  /// Heading of a review request the director approved.
  ///
  /// In en, this message translates to:
  /// **'Review approved'**
  String get reviewApprovedTitle;

  /// Explains an approved review request.
  ///
  /// In en, this message translates to:
  /// **'The director accepted the new values. They are now the official score.'**
  String get reviewApprovedBody;

  /// Heading of a review request the director rejected.
  ///
  /// In en, this message translates to:
  /// **'Review rejected'**
  String get reviewRejectedTitle;

  /// Explains a rejected review request.
  ///
  /// In en, this message translates to:
  /// **'The director kept the score as it was.'**
  String get reviewRejectedBody;

  /// The director's explanation of a rejection.
  ///
  /// In en, this message translates to:
  /// **'Message from the director: {message}'**
  String reviewDirectorMessage(String message);

  /// Heading of a review request closed without a decision.
  ///
  /// In en, this message translates to:
  /// **'Review closed'**
  String get reviewSupersededTitle;

  /// Explains a review request closed without a decision.
  ///
  /// In en, this message translates to:
  /// **'The director settled this score another way, so the request was closed.'**
  String get reviewSupersededBody;

  /// Heading of the read-only values of a review request.
  ///
  /// In en, this message translates to:
  /// **'Values asked for'**
  String get reviewValuesTitle;

  /// Shown when review requests are switched off.
  ///
  /// In en, this message translates to:
  /// **'The contest director does not take review requests in this contest.'**
  String get reviewRefusedDisabled;

  /// Shown when another request is already open.
  ///
  /// In en, this message translates to:
  /// **'A review of this score is already waiting for the director.'**
  String get reviewRefusedOpen;

  /// Shown when the director decided the score.
  ///
  /// In en, this message translates to:
  /// **'The director already decided this score, so it cannot be reviewed.'**
  String get reviewRefusedClosed;

  /// Shown when the score, group, round or contest is locked.
  ///
  /// In en, this message translates to:
  /// **'This score is locked. Ask your contest director.'**
  String get reviewRefusedLocked;

  /// Shown when the score changed under the form.
  ///
  /// In en, this message translates to:
  /// **'The score changed since you opened this page. Go back to the score and look at it again.'**
  String get reviewRefusedChanged;

  /// Shown when the request changes nothing.
  ///
  /// In en, this message translates to:
  /// **'Nothing is different from the score as entered. Change a value first.'**
  String get reviewRefusedNoChange;

  /// Shown when the server refused the values.
  ///
  /// In en, this message translates to:
  /// **'Check your values. The request was not sent.'**
  String get reviewRefusedValidation;

  /// Shown when scoring is closed.
  ///
  /// In en, this message translates to:
  /// **'Scoring is closed for this flight. Ask your contest director.'**
  String get reviewRefusedClosedScoring;

  /// Shown when the guest session is no longer valid.
  ///
  /// In en, this message translates to:
  /// **'Your session has ended. Open your invitation link again.'**
  String get reviewRefusedSession;

  /// Shown for any other refusal.
  ///
  /// In en, this message translates to:
  /// **'The request was not accepted. Ask your contest director.'**
  String get reviewRefusedOther;

  /// Shown on the review page when no request can be made and none exists.
  ///
  /// In en, this message translates to:
  /// **'A review cannot be requested for this flight now.'**
  String get reviewUnavailableNotice;

  /// Marker on an overall standings row of a pilot with an open review.
  ///
  /// In en, this message translates to:
  /// **'Review pending'**
  String get standingsReviewPending;

  /// Legend under overall standings with a pending review.
  ///
  /// In en, this message translates to:
  /// **'A pilot marked Review pending has a score under review. The standings use the score as entered until the review is decided.'**
  String get standingsReviewPendingLegend;

  /// Button on the review page that loads the score and its review again after a refusal.
  ///
  /// In en, this message translates to:
  /// **'Look at the score again'**
  String get reviewReload;

  /// Shown beside the note field of the review request form when the note is over the limit.
  ///
  /// In en, this message translates to:
  /// **'The note is too long. Keep it to {max} characters or fewer.'**
  String reviewNoteTooLong(int max);

  /// Shown beside the launch height field of the review request form when the value is not a whole number above zero.
  ///
  /// In en, this message translates to:
  /// **'Enter whole metres above zero.'**
  String get reviewHeightInvalid;

  /// Shown beside the penalty field of the review request form when the value is not a whole number of zero or more.
  ///
  /// In en, this message translates to:
  /// **'Enter whole points, zero or more.'**
  String get reviewPenaltyInvalid;

  /// Review page header line: the pilot's name and pilot number.
  ///
  /// In en, this message translates to:
  /// **'{name}, pilot {number}'**
  String reviewContextPilot(String name, int number);

  /// Review page header line: the round the review is about.
  ///
  /// In en, this message translates to:
  /// **'Round {round}'**
  String reviewContextRound(int round);

  /// Shown in the review card under a submitted score when its review status could not be loaded.
  ///
  /// In en, this message translates to:
  /// **'Could not check whether this score can be reviewed. Check your connection and try again.'**
  String get reviewStatusLoadFailed;

  /// Button in the review card that loads the review status again.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get reviewStatusRetry;

  /// Hint under the time-flown field when the contest times whole seconds only.
  ///
  /// In en, this message translates to:
  /// **'Type 630 for 6:30. This contest times whole seconds.'**
  String get entryTimeHintWhole;

  /// Hint under the time-flown field when the contest times fractions of a second. The placeholders are an example of the digits typed and how the form reads them.
  ///
  /// In en, this message translates to:
  /// **'Type 630 for 6:30. Type {typed} for {read}.'**
  String entryTimeHintDecimals(String typed, String read);

  /// Hint under the time-flown field once a valid time is typed. The placeholder is the time as minutes and seconds.
  ///
  /// In en, this message translates to:
  /// **'Reads as {time}.'**
  String entryTimeReadsAs(String time);

  /// Switch on the score entry and review forms of ALES and Thermal Duration: the flight ended more than a minute past the target time.
  ///
  /// In en, this message translates to:
  /// **'Over-flight of more than one minute'**
  String get entryOverflightLabel;

  /// Explanation under the over-flight switch.
  ///
  /// In en, this message translates to:
  /// **'Flew more than a minute past the target time. The flight scores zero.'**
  String get entryOverflightHint;

  /// Shown under the over-flight switch, and in the refusal banner, when the server refused a score because its time is over the target by more than a minute and over-flight is off.
  ///
  /// In en, this message translates to:
  /// **'The time is more than a minute past the target. Switch on over-flight of more than one minute; the flight then scores zero.'**
  String get entryOverflightRefused;

  /// Follows the hint on how to type a time on the entry and review forms of F3L and F5L, while no time is typed. The placeholder is the maximum flight time as minutes and seconds.
  ///
  /// In en, this message translates to:
  /// **'Maximum flight time {maximum}: each second over it is taken off.'**
  String entryTimeMaximum(String maximum);

  /// Follows "Reads as 6:05." on the entry and review forms of F3L and F5L when the typed time is over the maximum flight time: each second over is taken off the maximum. The placeholders are times as minutes and seconds.
  ///
  /// In en, this message translates to:
  /// **'Past the maximum flight time of {maximum}, so it counts as {counted}.'**
  String entryTimePastMaximum(String maximum, String counted);

  /// Error under the time-flown field of F3L and F5L when the typed time is the working time or more. The placeholder is the working time as minutes and seconds.
  ///
  /// In en, this message translates to:
  /// **'The time must be under the working time of {time}.'**
  String entryTimeNotUnderWorkingTime(String time);

  /// Switch on the score entry and review forms of F3L and F5L: the rules give the landing no bonus. Also read out for the tick in the group results.
  ///
  /// In en, this message translates to:
  /// **'No landing bonus'**
  String get entryNoLandingBonusLabel;

  /// Explanation under the no landing bonus switch of F3L.
  ///
  /// In en, this message translates to:
  /// **'The nose stuck in with the tail off the ground, a part came off, or the model was touched before it was measured. The flight time counts.'**
  String get entryNoLandingBonusHintF3l;

  /// Explanation under the no landing bonus switch of F5L, whose rules do not name a nose stuck in the ground.
  ///
  /// In en, this message translates to:
  /// **'A part came off, or the model was touched before it was measured. The flight time counts.'**
  String get entryNoLandingBonusHintF5l;

  /// Column of the F3L and F5L group results with a tick for a flight whose landing the rules gave no bonus. Very narrow; it may take two lines.
  ///
  /// In en, this message translates to:
  /// **'No bonus'**
  String get groupNoBonusColumn;

  /// Why the landing field is disabled while the no landing bonus switch is on.
  ///
  /// In en, this message translates to:
  /// **'No landing bonus is on, so landing is cleared.'**
  String get landingClearedNoBonus;

  /// Explanation under the late landing switch of F3L and F5L.
  ///
  /// In en, this message translates to:
  /// **'Landed up to 30 seconds after the working time ended. The flight time counts; the landing scores zero.'**
  String get entryLateLandingHint;

  /// Explanation under the out of bounds switch of F3L and F5L, where the director sets the landing zone.
  ///
  /// In en, this message translates to:
  /// **'Landed outside the landing zone set by the contest director. The flight scores zero.'**
  String get entryOutOfBoundsZoneHint;

  /// Switch on the score entry and review forms of F3L and F5L: the model landed more than 30 seconds after the working time ended.
  ///
  /// In en, this message translates to:
  /// **'Over 30 seconds late'**
  String get entryOver30LateLabel;

  /// Explanation under the over 30 seconds late switch.
  ///
  /// In en, this message translates to:
  /// **'Landed more than 30 seconds after the working time ended. The flight scores zero.'**
  String get entryOver30LateHint;

  /// Switch on the score entry and review forms of F5L: the launch limiter (the logger that stops the motor) was not set as the rules require.
  ///
  /// In en, this message translates to:
  /// **'Launch limiter invalid'**
  String get entryLimiterInvalidLabel;

  /// Explanation under the launch limiter invalid switch.
  ///
  /// In en, this message translates to:
  /// **'The launch limiter was not set as the rules require. The flight scores zero.'**
  String get entryLimiterInvalidHint;

  /// The name of F3K Task A, without its letter.
  ///
  /// In en, this message translates to:
  /// **'Last flight'**
  String get f3kTaskNameA;

  /// The name of F3K Task B, without its letter.
  ///
  /// In en, this message translates to:
  /// **'Last two flights'**
  String get f3kTaskNameB;

  /// The name of F3K Task C, without its letter.
  ///
  /// In en, this message translates to:
  /// **'All up, last down'**
  String get f3kTaskNameC;

  /// The name of F3K Task D, without its letter.
  ///
  /// In en, this message translates to:
  /// **'Two flights'**
  String get f3kTaskNameD;

  /// The name of F3K Task E, without its letter.
  ///
  /// In en, this message translates to:
  /// **'Poker'**
  String get f3kTaskNameE;

  /// The name of F3K Task F, without its letter.
  ///
  /// In en, this message translates to:
  /// **'Three longest of six'**
  String get f3kTaskNameF;

  /// The name of F3K Task G, without its letter.
  ///
  /// In en, this message translates to:
  /// **'Five longest flights'**
  String get f3kTaskNameG;

  /// The name of F3K Task H, without its letter.
  ///
  /// In en, this message translates to:
  /// **'One, two, three, four'**
  String get f3kTaskNameH;

  /// The name of F3K Task I, without its letter.
  ///
  /// In en, this message translates to:
  /// **'Three longest flights'**
  String get f3kTaskNameI;

  /// The name of F3K Task J, without its letter.
  ///
  /// In en, this message translates to:
  /// **'Last three flights'**
  String get f3kTaskNameJ;

  /// The name of F3K Task K, without its letter.
  ///
  /// In en, this message translates to:
  /// **'Big Ladder'**
  String get f3kTaskNameK;

  /// The name of F3K Task L, without its letter.
  ///
  /// In en, this message translates to:
  /// **'One flight'**
  String get f3kTaskNameL;

  /// The name of F3K Task M, without its letter.
  ///
  /// In en, this message translates to:
  /// **'Huge Ladder'**
  String get f3kTaskNameM;

  /// The name of F3K Task N, without its letter.
  ///
  /// In en, this message translates to:
  /// **'Best flight'**
  String get f3kTaskNameN;

  /// What F3K Task A asks for. The wording is settled in plan/business-requirements/disciplines/f3k.md.
  ///
  /// In en, this message translates to:
  /// **'Any number of launches in {time}. Only the last attempt counts, up to 5:00. Each new launch cancels the time before it.'**
  String f3kTaskDescriptionA(String time);

  /// What F3K Task B asks for. The wording is settled in plan/business-requirements/disciplines/f3k.md.
  ///
  /// In en, this message translates to:
  /// **'Any number of launches in {time}. Only the last two attempts count, up to {max} each.'**
  String f3kTaskDescriptionB(String time, String max);

  /// What F3K Task C asks for. The wording is settled in plan/business-requirements/disciplines/f3k.md.
  ///
  /// In en, this message translates to:
  /// **'The whole group launches together, {launches} times. Each launch must be within 3 seconds after the signal starts; an early or late launch scores zero. Every attempt counts, up to 3:00.'**
  String f3kTaskDescriptionC(String launches);

  /// What F3K Task D asks for. The wording is settled in plan/business-requirements/disciplines/f3k.md.
  ///
  /// In en, this message translates to:
  /// **'Two launches in 10:00. Both attempts count, up to 5:00 each.'**
  String get f3kTaskDescriptionD;

  /// What F3K Task E asks for. The wording is settled in plan/business-requirements/disciplines/f3k.md.
  ///
  /// In en, this message translates to:
  /// **'Call a target time before launching. Reaching it scores the target time, and the next target can be called; a missed target must be tried again and cannot be changed. Up to three targets count in {time}. The last call may be \"end of working time\": one launch only, which scores the time flown if the model is still flying at the end.'**
  String f3kTaskDescriptionE(String time);

  /// What F3K Task F asks for. The wording is settled in plan/business-requirements/disciplines/f3k.md.
  ///
  /// In en, this message translates to:
  /// **'Up to six launches in 10:00. The three longest attempts count, up to 3:00 each.'**
  String get f3kTaskDescriptionF;

  /// What F3K Task G asks for. The wording is settled in plan/business-requirements/disciplines/f3k.md.
  ///
  /// In en, this message translates to:
  /// **'Any number of launches in 10:00. The five longest attempts count, up to 2:00 each.'**
  String get f3kTaskDescriptionG;

  /// What F3K Task H asks for. The wording is settled in plan/business-requirements/disciplines/f3k.md.
  ///
  /// In en, this message translates to:
  /// **'Any number of launches in 10:00, in any order. The four longest attempts count: the longest up to 4:00, the next up to 3:00, then 2:00 and 1:00.'**
  String get f3kTaskDescriptionH;

  /// What F3K Task I asks for. The wording is settled in plan/business-requirements/disciplines/f3k.md.
  ///
  /// In en, this message translates to:
  /// **'Any number of launches in 10:00. The three longest attempts count, up to 3:20 each.'**
  String get f3kTaskDescriptionI;

  /// What F3K Task J asks for. The wording is settled in plan/business-requirements/disciplines/f3k.md.
  ///
  /// In en, this message translates to:
  /// **'Any number of launches in 10:00. Only the last three attempts count, up to 3:00 each.'**
  String get f3kTaskDescriptionJ;

  /// What F3K Task K asks for. The wording is settled in plan/business-requirements/disciplines/f3k.md.
  ///
  /// In en, this message translates to:
  /// **'Five launches in 10:00, with targets of 1:00, 1:30, 2:00, 2:30 and 3:00 in that order. Each attempt scores the time flown, up to its target. The target does not have to be reached.'**
  String get f3kTaskDescriptionK;

  /// What F3K Task L asks for. The wording is settled in plan/business-requirements/disciplines/f3k.md.
  ///
  /// In en, this message translates to:
  /// **'One launch in {time}. It counts up to {max}.'**
  String f3kTaskDescriptionL(String time, String max);

  /// What F3K Task M asks for. The wording is settled in plan/business-requirements/disciplines/f3k.md.
  ///
  /// In en, this message translates to:
  /// **'Three launches in 15:00, with targets of 3:00, 5:00 and 7:00 in that order. Each attempt scores the time flown, up to its target. The target does not have to be reached.'**
  String get f3kTaskDescriptionM;

  /// What F3K Task N asks for. The wording is settled in plan/business-requirements/disciplines/f3k.md.
  ///
  /// In en, this message translates to:
  /// **'Any number of launches in 10:00. Only the longest attempt counts, up to 9:59.'**
  String get f3kTaskDescriptionN;

  /// A task by its letter and name, such as "G: Five longest flights".
  ///
  /// In en, this message translates to:
  /// **'{letter}: {name}'**
  String taskTitle(String letter, String name);

  /// A task by its letter alone, where there is little room.
  ///
  /// In en, this message translates to:
  /// **'Task {letter}'**
  String taskShort(String letter);

  /// Screen reader label of the button that opens the description of a task. The task is its letter, or its letter and name.
  ///
  /// In en, this message translates to:
  /// **'About Task {task}'**
  String taskAbout(String task);

  /// Chip beside a task that is meant for fly-off rounds (F3K Task M).
  ///
  /// In en, this message translates to:
  /// **'For fly-offs'**
  String get taskForFlyOffs;

  /// Closes the description of a task.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get taskSheetClose;

  /// Which attempts to type on the score entry form: the last ones flown.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{Enter the last attempt} other{Enter the last {count} attempts, in the order flown}}'**
  String taskEnterLast(int count);

  /// Which attempts to type on the score entry form: the longest ones.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{Enter the longest attempt} other{Enter the {count} longest attempts, in any order}}'**
  String taskEnterLongest(int count);

  /// Which attempts to type on the score entry form: every one.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{Enter the one attempt} =2{Enter both attempts, in the order flown} other{Enter all {count} attempts, in the order flown}}'**
  String taskEnterAll(int count);

  /// Which times to type for poker (F3K Task E).
  ///
  /// In en, this message translates to:
  /// **'Enter one credited time for each target met'**
  String get taskEnterTargets;

  /// Label before the most that each attempt can score, such as 2:00.
  ///
  /// In en, this message translates to:
  /// **'Most for each'**
  String get taskMostEach;

  /// Label before the most that the only attempt can score.
  ///
  /// In en, this message translates to:
  /// **'Most it can score'**
  String get taskMostOne;

  /// Follows "Most for each" in poker: an attempt scores the target that was called.
  ///
  /// In en, this message translates to:
  /// **'the target'**
  String get taskMostTarget;

  /// Label before the time in which the group may fly.
  ///
  /// In en, this message translates to:
  /// **'Working time'**
  String get taskWorkingTime;

  /// Replaces the working time for F3K Task C, where the group launches together several times.
  ///
  /// In en, this message translates to:
  /// **'No single working time: each launch has its own window'**
  String get taskWorkingTimeNone;

  /// What to type for poker (F3K Task E).
  ///
  /// In en, this message translates to:
  /// **'Type the credited time: the target that was called and met, not the time flown. For a last call of \"end of working time\", type the time flown to the end.'**
  String get taskCreditedHint;

  /// Heading or line for a round whose task the contest director has not chosen.
  ///
  /// In en, this message translates to:
  /// **'Task not set yet'**
  String get taskNotSetTitle;

  /// Why a round cannot be scored yet.
  ///
  /// In en, this message translates to:
  /// **'The contest director has not set the task for this round yet.'**
  String get taskNotSetBody;

  /// What to expect when a round has no task yet.
  ///
  /// In en, this message translates to:
  /// **'You can enter the score here once it is set. Rounds open in order, so later rounds wait too.'**
  String get taskNotSetNote;

  /// Chip on the card of the next round to score while it has no task.
  ///
  /// In en, this message translates to:
  /// **'Waiting for task'**
  String get taskWaitingChip;

  /// The name of one attempt: one launch and landing.
  ///
  /// In en, this message translates to:
  /// **'Attempt {number}'**
  String attemptLabel(int number);

  /// The name of one time in poker (F3K Task E).
  ///
  /// In en, this message translates to:
  /// **'Credited time {number}'**
  String creditedLabel(int number);

  /// Beside an attempt that has a target of its own, such as 1:30.
  ///
  /// In en, this message translates to:
  /// **'target {time}'**
  String attemptTarget(String time);

  /// Under an attempt while its time is typed: how the digits are read.
  ///
  /// In en, this message translates to:
  /// **'Reads {time}'**
  String attemptReads(String time);

  /// Under an attempt while a time over the most it can score is typed.
  ///
  /// In en, this message translates to:
  /// **'Reads {time}, counts {most}'**
  String attemptReadsCounts(String time, String most);

  /// Under an attempt with a time over the most it can score.
  ///
  /// In en, this message translates to:
  /// **'Counts {most}'**
  String attemptCounts(String most);

  /// Under an attempt of F3K Task H: the target its time is matched to.
  ///
  /// In en, this message translates to:
  /// **'Matched to {most}'**
  String attemptMatched(String most);

  /// Under an attempt of F3K Task H whose time is over its target.
  ///
  /// In en, this message translates to:
  /// **'Matched to {most} · counts {most}'**
  String attemptMatchedCounts(String most);

  /// Under an attempt that was flown and scores nothing.
  ///
  /// In en, this message translates to:
  /// **'Scored zero'**
  String get attemptScoredZero;

  /// Screen reader text for an empty attempt, after its name.
  ///
  /// In en, this message translates to:
  /// **'not flown'**
  String get attemptSaysNotFlown;

  /// Screen reader text for an empty credited time, after its name.
  ///
  /// In en, this message translates to:
  /// **'empty'**
  String get attemptSaysEmpty;

  /// Screen reader text for an attempt that scores nothing, after its name.
  ///
  /// In en, this message translates to:
  /// **'scored zero'**
  String get attemptSaysZero;

  /// An attempt over the most it can score: the time flown and what it counts for.
  ///
  /// In en, this message translates to:
  /// **'{time}, counts {most}'**
  String attemptSaysCounts(String time, String most);

  /// Screen reader text for an attempt of F3K Task H, after its time.
  ///
  /// In en, this message translates to:
  /// **'matched to {most}'**
  String attemptSaysMatched(String most);

  /// Screen reader text of a changed attempt in a review request.
  ///
  /// In en, this message translates to:
  /// **'changed, submitted as {value}'**
  String attemptSaysChanged(String value);

  /// Under the attempts on the score entry form.
  ///
  /// In en, this message translates to:
  /// **'Type {digits} for {time}. {count, plural, one{Leave it empty if it was not flown.} other{Leave an attempt empty if it was not flown.}} Type 0 if it was flown but does not count.'**
  String attemptsHint(String digits, String time, int count);

  /// Under the credited times of poker on the score entry form.
  ///
  /// In en, this message translates to:
  /// **'Type {digits} for {time}. Leave a target that was not met empty. 0 is not accepted.'**
  String creditedHint(String digits, String time);

  /// Error under an attempt whose text is not a time.
  ///
  /// In en, this message translates to:
  /// **'Type minutes and seconds as digits, for example {digits} for {time}.'**
  String attemptUnreadable(String digits, String time);

  /// Error under an attempt longer than the working time.
  ///
  /// In en, this message translates to:
  /// **'Longer than the {limit} working time. Check the time.'**
  String attemptTooLong(String limit);

  /// Error under an attempt of F3K Task C that is longer than one launch can last.
  ///
  /// In en, this message translates to:
  /// **'Longer than {limit}, from the launch signal to the end of the landing window. Check the time.'**
  String attemptTooLongLaunch(String limit);

  /// Error under a credited time of 0.
  ///
  /// In en, this message translates to:
  /// **'Poker does not take 0. Leave a target that was not met empty.'**
  String get creditedZeroRefused;

  /// Error under an attempt left empty before a filled one.
  ///
  /// In en, this message translates to:
  /// **'Empty before a later attempt. Move the later times up, or type 0 if it was flown but does not count.'**
  String get attemptGap;

  /// Error under a credited time left empty before a filled one.
  ///
  /// In en, this message translates to:
  /// **'Empty before a later time. Move the later times up.'**
  String get creditedGap;

  /// Error when the attempts together are longer than the working time.
  ///
  /// In en, this message translates to:
  /// **'The attempts add up to {total}, more than the {limit} working time. Check your times.'**
  String attemptsOverTotal(String total, String limit);

  /// Error when the credited times together are longer than the working time.
  ///
  /// In en, this message translates to:
  /// **'The times add up to {total}, more than the {limit} working time. Check your times.'**
  String creditedOverTotal(String total, String limit);

  /// In the summary, while an attempt has an error.
  ///
  /// In en, this message translates to:
  /// **'Fix the marked attempt to see the raw score.'**
  String get attemptsFix;

  /// In the summary, while a credited time has an error.
  ///
  /// In en, this message translates to:
  /// **'Fix the marked time to see the raw score.'**
  String get creditedFix;

  /// Above Submit after it was pressed with an error in an attempt.
  ///
  /// In en, this message translates to:
  /// **'Not sent. Fix the marked attempt, then submit.'**
  String get attemptsNotSentFix;

  /// Above Submit after it was pressed with an error in a credited time.
  ///
  /// In en, this message translates to:
  /// **'Not sent. Fix the marked time, then submit.'**
  String get creditedNotSentFix;

  /// Above Submit after it was pressed with times that cannot be sent. The reason is a sentence.
  ///
  /// In en, this message translates to:
  /// **'Not sent. {reason}'**
  String attemptsNotSent(String reason);

  /// An attempt of zero in the list of how a score adds up.
  ///
  /// In en, this message translates to:
  /// **'0, scored zero'**
  String get attemptZeroLine;

  /// An attempt without a time in a submitted score.
  ///
  /// In en, this message translates to:
  /// **'Not flown'**
  String get attemptNotFlownLine;

  /// A score with its unit.
  ///
  /// In en, this message translates to:
  /// **'{points} points'**
  String scorePoints(String points);

  /// Label before a raw score.
  ///
  /// In en, this message translates to:
  /// **'Raw score'**
  String get scoreRawLabel;

  /// Label before a round score.
  ///
  /// In en, this message translates to:
  /// **'Round score'**
  String get scoreRoundLabel;

  /// Says that the limit on the total took points off a raw score.
  ///
  /// In en, this message translates to:
  /// **'{sum} counted, limited to {raw}'**
  String attemptsLimited(String sum, String raw);

  /// Explains the limit on the total of a raw score.
  ///
  /// In en, this message translates to:
  /// **'The {time} working time, less 1 second for {count, plural, one{the attempt} other{each of the {count} attempts}} that scored.'**
  String attemptsLimitedWhy(String time, int count);

  /// Explains the limit on the total of a raw score in poker.
  ///
  /// In en, this message translates to:
  /// **'The {time} working time, less 1 second for {count, plural, one{the time} other{each of the {count} times}} that scored.'**
  String creditedLimitedWhy(String time, int count);

  /// In the summary, when some attempts are empty.
  ///
  /// In en, this message translates to:
  /// **'{entered} of {total} attempts entered. {missing, plural, one{The other one counts} other{The other {missing} count}} as not flown.'**
  String attemptsFewer(int entered, int total, int missing);

  /// In the summary of a form without attempts.
  ///
  /// In en, this message translates to:
  /// **'No attempts entered yet.'**
  String get attemptsNone;

  /// In the summary of a poker form without times.
  ///
  /// In en, this message translates to:
  /// **'No credited time entered yet.'**
  String get creditedNone;

  /// Chip on a submitted score of zero without attempts.
  ///
  /// In en, this message translates to:
  /// **'Zero recorded'**
  String get attemptsZeroRecorded;

  /// Beside the "Zero recorded" chip.
  ///
  /// In en, this message translates to:
  /// **'No attempts entered'**
  String get attemptsNoneEntered;

  /// Beside the "Zero recorded" chip, for poker.
  ///
  /// In en, this message translates to:
  /// **'No credited time entered'**
  String get creditedNoneEntered;

  /// Says that the raw score on the form is not the server's.
  ///
  /// In en, this message translates to:
  /// **'Worked out on this phone and not sent yet.'**
  String get scoreWorkedOutHere;

  /// Before the Submit button of a score with attempts.
  ///
  /// In en, this message translates to:
  /// **'Submit is final. After you submit, this score is read-only.'**
  String get scoreSubmitFinal;

  /// On a submitted score with attempts.
  ///
  /// In en, this message translates to:
  /// **'This score is read-only.'**
  String get scoreReadOnly;

  /// Asks for confirmation before a zero is submitted.
  ///
  /// In en, this message translates to:
  /// **'No attempts are entered. {pilot} scores zero for this round.'**
  String scoreZeroNoAttempts(String pilot);

  /// Asks for confirmation before a zero is submitted.
  ///
  /// In en, this message translates to:
  /// **'Every attempt is a zero. {pilot} scores zero for this round.'**
  String scoreZeroAllZeros(String pilot);

  /// Asks for confirmation before a zero is submitted in poker.
  ///
  /// In en, this message translates to:
  /// **'No credited time is entered. {pilot} scores zero for this round.'**
  String scoreZeroNoCredited(String pilot);

  /// Button that leaves the confirmation of a zero.
  ///
  /// In en, this message translates to:
  /// **'Go back to the attempts'**
  String get scoreZeroBack;

  /// The Submit button once it asks for confirmation of a zero.
  ///
  /// In en, this message translates to:
  /// **'Submit a zero'**
  String get scoreZeroSubmit;

  /// On the bar above the keyboard.
  ///
  /// In en, this message translates to:
  /// **'Raw score {points} points'**
  String typingRaw(String points);

  /// On the bar above the keyboard, without a raw score.
  ///
  /// In en, this message translates to:
  /// **'Raw score –'**
  String get typingRawNone;

  /// On the bar above the keyboard, when the times are too long together.
  ///
  /// In en, this message translates to:
  /// **'Adds up to {total}, over the {limit} working time'**
  String typingOver(String total, String limit);

  /// Screen reader label of the button that goes to the next field.
  ///
  /// In en, this message translates to:
  /// **'Next: {field}'**
  String typingNext(String field);

  /// Button above the keyboard, on the last field. Goes to the summary and never submits.
  ///
  /// In en, this message translates to:
  /// **'Check'**
  String get typingCheck;

  /// Screen reader label of the Check button.
  ///
  /// In en, this message translates to:
  /// **'Go to the check before you submit'**
  String get typingCheckSays;

  /// Heading of the notice that the round has another task than the times were typed for.
  ///
  /// In en, this message translates to:
  /// **'The task has changed'**
  String get taskChangedTitle;

  /// Heading of the same notice when Submit had been pressed.
  ///
  /// In en, this message translates to:
  /// **'The task has changed. No score was sent.'**
  String get taskChangedNotSentTitle;

  /// Under the heading, for the pilot.
  ///
  /// In en, this message translates to:
  /// **'Your score for Task {task} was waiting on this phone. It did not reach the contest director.'**
  String taskChangedNotSentYours(String task);

  /// Under the heading, for a helper.
  ///
  /// In en, this message translates to:
  /// **'{pilot}\'s score for Task {task} was waiting on this phone. It did not reach the contest director.'**
  String taskChangedNotSentOther(String pilot, String task);

  /// What changed. The tasks are letters.
  ///
  /// In en, this message translates to:
  /// **'Round {round} is now Task {now} (it was Task {was}).'**
  String taskChangedNow(int round, String now, String was);

  /// What changed, when the director took the task away.
  ///
  /// In en, this message translates to:
  /// **'Round {round} has no task now (it was Task {was}).'**
  String taskChangedRemoved(int round, String was);

  /// The times typed for the old task, for the pilot.
  ///
  /// In en, this message translates to:
  /// **'Your {count, plural, one{time for Task {task} was} other{times for Task {task} were}} {times}.'**
  String taskChangedTimesYours(int count, String task, String times);

  /// The times typed for the old task, for a helper.
  ///
  /// In en, this message translates to:
  /// **'{pilot}\'s {count, plural, one{time for Task {task} was} other{times for Task {task} were}} {times}.'**
  String taskChangedTimesOther(
    String pilot,
    int count,
    String task,
    String times,
  );

  /// Replaces the old times, for a zero without attempts.
  ///
  /// In en, this message translates to:
  /// **'No times were entered for Task {task}.'**
  String taskChangedNoTimes(String task);

  /// What to do after the task changed.
  ///
  /// In en, this message translates to:
  /// **'Enter the times for Task {task}.'**
  String taskChangedEnter(String task);

  /// Shown when the server refused a score for its task without naming the new one.
  ///
  /// In en, this message translates to:
  /// **'The task has changed. No score was sent. Go back to all rounds and open this round again to see the new task.'**
  String get taskChangedReopen;

  /// Joins the last two items of a list; the first part can hold several, with commas.
  ///
  /// In en, this message translates to:
  /// **'{first} and {last}'**
  String listAnd(String first, String last);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
