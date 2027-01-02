// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get moreMenuTooltip => 'More';

  @override
  String get copyInvitationLink => 'Copy invitation link';

  @override
  String get appInfoLink => 'Application info';

  @override
  String get appInfoTitle => 'Application info';

  @override
  String get backLabel => 'Back';

  @override
  String get openSourceLicencesLink => 'Open source licences';

  @override
  String get licencesInThisAppLink => 'Licences in this app';

  @override
  String get supportLink => 'Get support';

  @override
  String get privacyPolicyLink => 'Privacy Policy';

  @override
  String get termsLink => 'Terms';

  @override
  String get linkOpenFailed =>
      'Could not open the link. Check your network connection and try again.';

  @override
  String get invitationOpening => 'Opening your link';

  @override
  String invitationHeading(String name) {
    return 'Hello, $name';
  }

  @override
  String invitationBody(String contest) {
    return 'You are scoring for $contest. Continue as a guest to enter your scores. You can come back through the same link at any time.';
  }

  @override
  String invitationHelperBody(String contest) {
    return 'You are helping your team in $contest. Continue to see your team\'s pilots and enter scores for them. You can come back through the same link at any time.';
  }

  @override
  String helperPilotHint(String pilot) {
    return 'You are entering scores for $pilot. Score a round in the order it is listed.';
  }

  @override
  String get continueAsHelper => 'Continue';

  @override
  String get continueAsGuest => 'Continue as guest';

  @override
  String get signInButton => 'Sign in';

  @override
  String get createAccountButton => 'Create account';

  @override
  String get accountsComingSoon =>
      'Accounts are coming soon. For now, continue as a guest.';

  @override
  String invitationClaimBody(String contest) {
    return 'You are scoring for $contest. Continue with your account to keep this pilot\'s scores with it, including any you entered as a guest.';
  }

  @override
  String continueAsName(String name) {
    return 'Continue as $name';
  }

  @override
  String get continueAsAccount => 'Continue with my account';

  @override
  String get invitationKeepScores =>
      'Sign in or create an account to keep your scores with it. Scores you enter as a guest come along.';

  @override
  String get claimAlreadyLinked =>
      'This pilot is already linked to another account. You can continue as a guest.';

  @override
  String get claimInvalid =>
      'This link no longer works. Ask the contest director for a new one.';

  @override
  String get claimSignInExpired =>
      'Your sign-in has expired. Sign in again to continue with your account, or continue as a guest.';

  @override
  String get claimCannotLink =>
      'Your account cannot be linked to this pilot. You can continue as a guest.';

  @override
  String get claimFailed =>
      'Could not continue with your account. Try again, or continue as a guest.';

  @override
  String get invalidLinkTitle => 'This link does not work';

  @override
  String get invalidLinkBody =>
      'The link may have expired or been replaced. Ask your contest director for your link.';

  @override
  String get invitationLoadFailed =>
      'Could not open your link. Check your network connection and try again.';

  @override
  String get scoreSending => 'Sending your score';

  @override
  String get scoreQueuedTitle => 'Not sent yet';

  @override
  String get scoreQueuedBody =>
      'Your score is saved on this phone and is not official yet. It will send again when the connection is back. You can also try now.';

  @override
  String get scoreRetryNow => 'Try again now';

  @override
  String scoreAcceptedLine(String score) {
    return 'Official score: $score';
  }

  @override
  String scoreCalculatedLine(String score) {
    return 'Score: $score';
  }

  @override
  String scoreRawLine(String score) {
    return 'Raw score: $score';
  }

  @override
  String scoreRoundLine(String score) {
    return 'Round score: $score';
  }

  @override
  String scorePenaltyLine(String score) {
    return 'Penalty so far: $score';
  }

  @override
  String scoreEnteredByLine(String name) {
    return 'Entered by $name';
  }

  @override
  String get enteredByYou => 'Entered by you';

  @override
  String enteredByYouAt(String time) {
    return 'Entered by you at $time';
  }

  @override
  String enteredByNameAt(String name, String time) {
    return 'Entered by $name at $time';
  }

  @override
  String get scoreAcceptedNoValue => 'Your score was received.';

  @override
  String get scoreAlreadyThere =>
      'This flight already has a score. The stored score stands.';

  @override
  String scoreAlreadyThereWith(String score) {
    return 'This flight already has a score: $score. The stored score stands.';
  }

  @override
  String get backToPilots => 'Back to pilots';

  @override
  String get flightResults => 'Flight Results';

  @override
  String get seeGroupResults => 'See group results';

  @override
  String get scoreExistingReadOnly =>
      'This flight already has a score, so it is read-only. See the group results for the score.';

  @override
  String get scoreRejectedValidation =>
      'Check your entries. The score was not sent.';

  @override
  String get scoreRejectedClosed =>
      'Scoring is closed for this flight. Ask your contest director.';

  @override
  String get scoreRejectedLocked =>
      'This score is locked. Ask your contest director.';

  @override
  String get scoreRejectedOutOfOrder => 'Score the earlier round first.';

  @override
  String get scoreRejectedStaleDraw =>
      'The draw changed. Go back to your rounds and open this round again.';

  @override
  String get scoreRejectedSession =>
      'Your session has ended. Open your invitation link again.';

  @override
  String get scoreRejectedOther =>
      'The score was not accepted. Ask your contest director.';

  @override
  String get scoreFieldRefused => 'The server did not accept this value.';

  @override
  String get unsupportedRoleTitle => 'This link is not for scoring yet';

  @override
  String get unsupportedRoleBody =>
      'Your link works, but this version of the app only supports pilots entering their own scores. Ask your contest director.';

  @override
  String get backToStart => 'Back to start';

  @override
  String get scoringOpen => 'Scoring open';

  @override
  String get scoringNotStarted => 'Scoring not open yet';

  @override
  String get scoringClosed => 'Scoring closed';

  @override
  String get scoringCompleted => 'Contest completed';

  @override
  String get endSession => 'End session';

  @override
  String get refreshResults => 'Refresh';

  @override
  String get refreshingResults => 'Refreshing…';

  @override
  String get loading => 'Loading';

  @override
  String get resultsRefreshHint => 'Refresh to see the latest scores';

  @override
  String resultsLastRefreshed(String time) {
    return 'Last refreshed: $time';
  }

  @override
  String resultsRefreshFailed(String time) {
    return 'Couldn\'t refresh; last updated $time';
  }

  @override
  String get invitationLinkCopied => 'Invitation link copied';

  @override
  String get invitationLinkCopyFailed =>
      'Couldn\'t copy the invitation link. Check your connection and try again.';

  @override
  String get invitationLinkDialogTitle => 'Your invitation link';

  @override
  String get invitationLinkDialogBody =>
      'Your browser would not copy it. Select the link and copy it yourself.';

  @override
  String get invitationLinkDialogClose => 'Close';

  @override
  String get currentResults => 'Results';

  @override
  String get retirePilot => 'Retire pilot';

  @override
  String get retireDialogTitle => 'Retire from this contest?';

  @override
  String retireDialogBody(int round, int previous) {
    return 'Your retirement starts at round $round. Your scores up to round $previous stay and count. Round $round and the rounds after it are retired: no score is expected, and each counts as 0. Entry will be locked. The contest director can reinstate you.';
  }

  @override
  String get retireDialogBodyNoScores =>
      'Your retirement starts at round 1. You have no scores yet, so every round is retired: no score is expected, and each counts as 0. Entry will be locked. The contest director can reinstate you.';

  @override
  String retireDialogAlreadyRetired(int round) {
    return 'You are already retired from round $round.';
  }

  @override
  String get retireDialogClosed =>
      'Scoring is closed for this contest, so you cannot retire now.';

  @override
  String get retireDialogNotAvailable =>
      'This contest is not taking scores yet, so you cannot retire now.';

  @override
  String get retireDialogNoRoundsLeft =>
      'Every round already has an entry, so there is nothing left to retire from.';

  @override
  String get retireDialogConfirm => 'Retire';

  @override
  String get retireDialogCancel => 'Cancel';

  @override
  String get retireDialogClose => 'Close';

  @override
  String get retireDialogTryAgain => 'Try again';

  @override
  String scoringRetired(int round) {
    return 'Retired from round $round';
  }

  @override
  String get scoringRetiredPlain => 'Retired';

  @override
  String get preliminaryNoteGeneral =>
      'Scores are preliminary until the contest makes them official. Until then they can change.';

  @override
  String get preliminaryNoteEndOfRound =>
      'These scores are preliminary. Each score becomes official when all required scores for its round have been submitted. Until then it can change.';

  @override
  String get preliminaryNoteEndOfGroup =>
      'These scores are preliminary. Each score becomes official when all required scores for its group have been submitted. Until then it can change.';

  @override
  String get preliminaryNoteManual =>
      'These scores are preliminary. Each score becomes official when the director makes it official. Until then it can change.';

  @override
  String get preliminaryNoteReviewHold =>
      'A score under review is held: it stays as entered and is not made official until the review is decided.';

  @override
  String get groupTaskExplained =>
      'Raw is the points from the attempts. Score is the round score that counts. A dash means no value yet.';

  @override
  String get groupPilotAndAttempts => 'Pilot and attempts';

  @override
  String get groupRawColumn => 'Raw';

  @override
  String get groupScoreColumn => 'Score';

  @override
  String get groupYou => '(you)';

  @override
  String groupRawFrom(String sum) {
    return 'from $sum';
  }

  @override
  String groupRawSays(String points) {
    return 'Raw score $points points';
  }

  @override
  String groupScoreSays(String score) {
    return 'Score $score';
  }

  @override
  String get groupNoRaw => 'No raw score yet';

  @override
  String get groupNoScoreYet => 'No score yet';

  @override
  String get groupNoScoreNote => 'Not in the standings for this round.';

  @override
  String get groupRetiredNote => 'No flight expected after retirement.';

  @override
  String get groupReviewPending => 'Pending review';

  @override
  String get groupReviewNote => 'The review keeps the original entry.';

  @override
  String get groupKeyCapped =>
      'The time was over the most an attempt can score, so this is what counts';

  @override
  String get groupKeyZero => 'Flown, scored zero';

  @override
  String get groupKeyNotFlown => 'Not flown';

  @override
  String teamPilotOpens(String details) {
    return '$details. Open rounds.';
  }

  @override
  String get groupZeroRecorded => 'Zero recorded';

  @override
  String groupZeroWithReason(String reason) {
    return 'Zero: $reason';
  }

  @override
  String get zeroReasonOutOfBounds => 'out of bounds';

  @override
  String get zeroReasonMotorRestart => 'motor restart';

  @override
  String get zeroReasonNoAltitudeRecorded => 'no altitude recorded';

  @override
  String get zeroReasonOverflight => 'overflight over one minute';

  @override
  String get zeroReasonOver30Late => 'over 30 seconds late';

  @override
  String get zeroReasonLimiterInvalid => 'launch limiter invalid';

  @override
  String get homeHeadline => 'Score your flights at the field';

  @override
  String get homeIntro =>
      'This is the self-scoring app for RC Soar Score. Open the link your contest director sent you to start scoring.';

  @override
  String get homeSignUpButton => 'Sign up';

  @override
  String get homeAccountsComingSoon =>
      'Sign in and sign up are coming in a future release, when pilots can create accounts that track their results over time.';

  @override
  String get homeAccountsUnavailableHint =>
      'Sign in and sign up are not available yet. Use the link your contest director sent you.';

  @override
  String homeSignedInAs(String name) {
    return 'Signed in as $name';
  }

  @override
  String get homeSignedIn => 'You are signed in.';

  @override
  String get contestsTitle => 'Contests';

  @override
  String get contestsSignedOutMessage =>
      'Sign in to see the contests you are in.';

  @override
  String get contestsEmptyTitle => 'No contests yet';

  @override
  String get contestsEmptyBody =>
      'When a contest director invites you, the contest shows up here. You can also open the link or scan the QR code on your score card.';

  @override
  String get contestPhaseInvited => 'Invited';

  @override
  String get contestPhaseInProgress => 'In progress';

  @override
  String get contestPhaseCompleted => 'Completed';

  @override
  String get contestsCompletedNote =>
      'Completed contests stay on this list for a day.';

  @override
  String get pastContestsTitle => 'Past contests';

  @override
  String get pastContestsNote => 'Contests move here a day after they finish.';

  @override
  String get pastContestsEmpty =>
      'No finished contests yet. They show up here after they end.';

  @override
  String get pastContestsLoadFailed => 'Could not load your past contests.';

  @override
  String get pastContestsRetry => 'Try again';

  @override
  String get pastContestsShowMore => 'Show more';

  @override
  String contestDatesRange(String start, String end) {
    return '$start to $end';
  }

  @override
  String get contestPublicResults => 'Public results';

  @override
  String get contestOpenFailed =>
      'Could not open this contest. Check your connection and try again.';

  @override
  String get contestNotOnList => 'This contest is no longer on your list.';

  @override
  String get contestSignInEnded =>
      'Your sign-in has ended. Sign in again to open this contest.';

  @override
  String get signInAgainButton => 'Sign in again';

  @override
  String get accountSignInEnded =>
      'Your sign-in has ended. Sign in again to continue.';

  @override
  String get brandLogoLabel => 'RC Soar Score, glider contest scoring';

  @override
  String get appBarLogoLabel => 'Soar Score';

  @override
  String get appBarAccountTooltip => 'Account';

  @override
  String get appBarBackTooltip => 'Back';

  @override
  String get loadFailedGeneric =>
      'Could not load this page. Check your connection and try again.';

  @override
  String accountUnlinkFor(String pilot) {
    return 'Unlink $pilot';
  }

  @override
  String contestPublicResultsFor(String contest) {
    return 'Public results for $contest';
  }

  @override
  String get homeMyContests => 'My contests';

  @override
  String get homeSignOutButton => 'Sign out';

  @override
  String get homeSignInFailed => 'Sign-in could not be started. Try again.';

  @override
  String get homeLostLink =>
      'Lost your link? Ask your contest director to send your link again.';

  @override
  String get homeSignOutFailed => 'Sign-out could not be completed. Try again.';

  @override
  String get isThisYouTitle => 'Is this you?';

  @override
  String isThisYouMatches(String name) {
    return 'The email on your account matches the pilot $name.';
  }

  @override
  String isThisYouContest(String contest, String dates) {
    return '$contest, $dates';
  }

  @override
  String get isThisYouConfirm => 'Yes, that\'s me';

  @override
  String get isThisYouDecline => 'Not me';

  @override
  String get isThisYouFailed => 'Could not save your answer. Try again.';

  @override
  String get isThisYouAlreadyLinked =>
      'This pilot is already linked to another account.';

  @override
  String get isThisYouNoLongerAvailable => 'This match is no longer available.';

  @override
  String get isThisYouLoadFailed => 'Could not check for matching pilots.';

  @override
  String get isThisYouRetry => 'Try again';

  @override
  String get detailsTitle => 'Your details';

  @override
  String get detailsIntro =>
      'Check your name and choose what contest directors can see. You can change this later.';

  @override
  String get detailsFirstName => 'First name';

  @override
  String get detailsLastName => 'Last name';

  @override
  String get detailsNameRequired => 'Enter your name';

  @override
  String get detailsListedTitle => 'Let contest directors find me';

  @override
  String get detailsListedHelp =>
      'A director can look you up and add you to a contest without typing your details. They never see whether you are unlisted.';

  @override
  String get detailsEmailPrivateTitle => 'Keep my email private';

  @override
  String get detailsEmailPrivateHelp =>
      'Directors are only told that an email is available to the system.';

  @override
  String get detailsMoreHeading => 'More details (optional)';

  @override
  String get detailsFaiNumber => 'FAI number';

  @override
  String get detailsNationalId => 'National ID';

  @override
  String get detailsClub => 'Club';

  @override
  String get detailsCountry => 'Country';

  @override
  String get detailsContinue => 'Continue';

  @override
  String get detailsSaveFailed =>
      'Your details could not be saved. Check your connection and try again.';

  @override
  String get detailsPromptTitle => 'Let directors find you';

  @override
  String get detailsPromptBody =>
      'Choose whether contest directors can find you, so they can add you to a contest.';

  @override
  String get detailsPromptAction => 'Set your details';

  @override
  String get detailsSave => 'Save';

  @override
  String get accountTitle => 'Your account';

  @override
  String get accountDetailsHeading => 'Your details';

  @override
  String get accountNoEntry =>
      'Contest directors cannot find you yet. Set your details to let them add you to a contest.';

  @override
  String get accountEditDetails => 'Edit details';

  @override
  String get accountSetDetails => 'Set your details';

  @override
  String get accountListed => 'Contest directors can find you';

  @override
  String get accountUnlisted => 'Contest directors cannot find you';

  @override
  String get accountEmailPrivate => 'Your email is private';

  @override
  String get accountEmailShared => 'Contest directors can see your email';

  @override
  String get accountRemoveEntry => 'Remove me from the directory';

  @override
  String get accountRemoveTitle => 'Remove your directory entry?';

  @override
  String get accountRemoveBody =>
      'Directors will no longer be able to find you. Nothing already published changes.';

  @override
  String get accountRemoveConfirm => 'Remove';

  @override
  String get accountRemoveFailed =>
      'Your entry could not be removed. Check your connection and try again.';

  @override
  String get accountLinksHeading => 'Pilots linked to your account';

  @override
  String get accountLinksEmpty => 'No pilots are linked to your account.';

  @override
  String get accountUnlink => 'Unlink';

  @override
  String get accountUnlinkTitle => 'Unlink this pilot?';

  @override
  String get accountUnlinkBody =>
      'This removes the contests of this pilot from your list and ends access through your account. Nothing already published changes, and later results use the name the contest director typed. Your invitation link still works without signing in.';

  @override
  String get accountUnlinkConfirm => 'Unlink';

  @override
  String get accountUnlinkFailed =>
      'The link could not be ended. Check your connection and try again.';

  @override
  String get accountCancel => 'Cancel';

  @override
  String get accountBackToContests => 'Back to contests';

  @override
  String reFlightCardMove(String group) {
    return 'Re-Flight granted; flying Group $group';
  }

  @override
  String reFlightCardClaimed(String group) {
    return 'Re-Flight granted for Group $group';
  }

  @override
  String reFlightCardSelected(String group) {
    return 'Selected for re-flight of Group $group.';
  }

  @override
  String reFlightGroupHeading(String group, int number) {
    return 'Group $group Re-Flight $number';
  }

  @override
  String reFlightGroupName(String group) {
    return 'Group $group';
  }

  @override
  String get reFlightChip => 'Re-Flight';

  @override
  String get reFlightGrantedChip => 'Re-Flight granted';

  @override
  String get reFlightEntryNotice =>
      'This flight is a re-flight. Enter its score the way you would for any round.';

  @override
  String get reFlightPendingNote =>
      'The group for the re-flight is still being arranged. Your director will tell you when to fly it.';

  @override
  String get viewResults => 'View Results';

  @override
  String viewResultsSemantics(String group) {
    return 'View results of $group';
  }

  @override
  String reFlightRoundScore(String score) {
    return 'Round score $score';
  }

  @override
  String reFlightRoundScorePreliminary(String score) {
    return 'Round score $score (preliminary)';
  }

  @override
  String get reFlightGrantedToPilot => 'Re-Flight granted to pilot';

  @override
  String get reFlightNotCounted =>
      'This flight does not count: the pilot\'s round score is another flight.';

  @override
  String get roundIndicatorClaimedLegend =>
      '† Re-flight result: the pilot claimed the re-flight and its score is the round score.';

  @override
  String get roundIndicatorImprovedLegend =>
      '‡ Improved by a re-flight: the pilot did not claim it, and the re-flight score was higher and counted.';

  @override
  String roundIndicatorClaimedSemantics(String rounds) {
    return 'Re-flight result, rounds $rounds';
  }

  @override
  String roundIndicatorImprovedSemantics(String rounds) {
    return 'Improved by a re-flight, rounds $rounds';
  }

  @override
  String get teamOverviewTitle => 'Team overview';

  @override
  String get teamOverviewIntro =>
      'Your pilots. Who flies next, and who needs a score.';

  @override
  String get teamPilotsHeading => 'Pilots';

  @override
  String teamPilotNumber(int number) {
    return 'Pilot $number';
  }

  @override
  String teamFlightSlot(int round, String group, int lane) {
    return 'Round $round · Group $group · Lane $lane';
  }

  @override
  String teamFlightSlotNoLane(int round, String group) {
    return 'Round $round · Group $group';
  }

  @override
  String get teamUpNow => 'Up now';

  @override
  String get teamUpNext => 'Up next';

  @override
  String get teamJustFlown => 'Just flown';

  @override
  String get teamRetired => 'Retired';

  @override
  String get teamRetiredNote => 'Not flying. Future rounds count as zero.';

  @override
  String get teamIndicatorsNote =>
      'These labels use entered scores, so they can lag what is happening on the field.';

  @override
  String get teamNoFurtherFlight => 'No further flight is drawn for your team.';

  @override
  String get teamStandingsHeading => 'Team standings';

  @override
  String get teamColumn => 'Team';

  @override
  String get teamYourTeam => '(your team)';

  @override
  String get teamSeeAllResults => 'See all results';

  @override
  String teamStandingsHeld(int round) {
    return 'Standings are held at round $round while the director hides results.';
  }

  @override
  String teamNoScoreYetFor(String flight) {
    return 'No score entered yet for $flight.';
  }

  @override
  String teamEnterScoreFor(String flight) {
    return 'Enter score for $flight';
  }

  @override
  String get reviewLockedNote =>
      'This score is locked. You can still ask for a review. The director will see your request and can unlock the score to approve it.';

  @override
  String get reviewRequestAction => 'Request review';

  @override
  String get reviewViewAction => 'View review request';

  @override
  String get reviewSectionTitle => 'Review';

  @override
  String get reviewSectionIntro =>
      'If something in this score looks wrong, you can ask the contest director to review it. Your score stays as entered until the director decides.';

  @override
  String get reviewPageTitle => 'Request a review';

  @override
  String get reviewBackToScore => 'Back to the score';

  @override
  String get reviewFormIntro =>
      'The form starts from the score as entered. Change the values you think are wrong, and add a note for the director. Send is available once a value changes.';

  @override
  String get reviewMessageLabel => 'Message to the director (optional)';

  @override
  String get reviewMessageHint =>
      'Say what you think is wrong. At most 500 characters.';

  @override
  String get reviewSubmit => 'Send review request';

  @override
  String get reviewSending => 'Sending your request';

  @override
  String get reviewNoChangeHint => 'Change a value to send a request.';

  @override
  String get reviewReorderedHint =>
      'The same times in a different order are not a change in this task. Change a value to send a request.';

  @override
  String reviewSubmittedValue(String value) {
    return 'Submitted: $value';
  }

  @override
  String get reviewAsSubmitted => 'As submitted';

  @override
  String get reviewAsRequested => 'As requested';

  @override
  String get reviewCheckSays => 'Go to the raw score and Send';

  @override
  String get reviewQueuedTitle => 'Not sent yet';

  @override
  String get reviewQueuedBody =>
      'Your request is waiting on this page and has not reached the director. It will send again when the connection is back. Keep this page open, or try now.';

  @override
  String get reviewRetryNow => 'Try again now';

  @override
  String get reviewChangedMarker => 'Changed';

  @override
  String reviewChangedSemantics(String label) {
    return '$label, changed';
  }

  @override
  String get reviewPendingTitle => 'Review requested';

  @override
  String get reviewPendingBody =>
      'The director has not decided yet. Your score stays as entered until then, and the values below are what was asked for.';

  @override
  String reviewRequestedBy(String by) {
    String _temp0 = intl.Intl.selectLogic(by, {
      'helper': 'Requested by a helper',
      'other': 'Requested by the pilot',
    });
    return '$_temp0';
  }

  @override
  String reviewYourMessage(String message) {
    return 'Message: $message';
  }

  @override
  String get reviewApprovedTitle => 'Review approved';

  @override
  String get reviewApprovedBody =>
      'The director accepted the new values. They are now the official score.';

  @override
  String get reviewRejectedTitle => 'Review rejected';

  @override
  String get reviewRejectedBody => 'The director kept the score as it was.';

  @override
  String reviewDirectorMessage(String message) {
    return 'Message from the director: $message';
  }

  @override
  String get reviewSupersededTitle => 'Review closed';

  @override
  String get reviewSupersededBody =>
      'The director settled this score another way, so the request was closed.';

  @override
  String get reviewValuesTitle => 'Values asked for';

  @override
  String get reviewRefusedDisabled =>
      'The contest director does not take review requests in this contest.';

  @override
  String get reviewRefusedOpen =>
      'A review of this score is already waiting for the director.';

  @override
  String get reviewRefusedClosed =>
      'The director already decided this score, so it cannot be reviewed.';

  @override
  String get reviewRefusedLocked =>
      'This score is locked. Ask your contest director.';

  @override
  String get reviewRefusedChanged =>
      'The score changed since you opened this page. Go back to the score and look at it again.';

  @override
  String get reviewRefusedNoChange =>
      'Nothing is different from the score as entered. Change a value first.';

  @override
  String get reviewRefusedValidation =>
      'Check your values. The request was not sent.';

  @override
  String get reviewRefusedClosedScoring =>
      'Scoring is closed for this flight. Ask your contest director.';

  @override
  String get reviewRefusedSession =>
      'Your session has ended. Open your invitation link again.';

  @override
  String get reviewRefusedOther =>
      'The request was not accepted. Ask your contest director.';

  @override
  String get reviewUnavailableNotice =>
      'A review cannot be requested for this flight now.';

  @override
  String get standingsReviewPending => 'Review pending';

  @override
  String get standingsReviewPendingLegend =>
      'A pilot marked Review pending has a score under review. The standings use the score as entered until the review is decided.';

  @override
  String get reviewReload => 'Look at the score again';

  @override
  String reviewNoteTooLong(int max) {
    return 'The note is too long. Keep it to $max characters or fewer.';
  }

  @override
  String get reviewHeightInvalid => 'Enter whole metres above zero.';

  @override
  String get reviewPenaltyInvalid => 'Enter whole points, zero or more.';

  @override
  String reviewContextPilot(String name, int number) {
    return '$name, pilot $number';
  }

  @override
  String reviewContextRound(int round) {
    return 'Round $round';
  }

  @override
  String get reviewStatusLoadFailed =>
      'Could not check whether this score can be reviewed. Check your connection and try again.';

  @override
  String get reviewStatusRetry => 'Try again';

  @override
  String get entryTimeHintWhole =>
      'Type 630 for 6:30. This contest times whole seconds.';

  @override
  String entryTimeHintDecimals(String typed, String read) {
    return 'Type 630 for 6:30. Type $typed for $read.';
  }

  @override
  String entryTimeReadsAs(String time) {
    return 'Reads as $time.';
  }

  @override
  String get entryOverflightLabel => 'Over-flight of more than one minute';

  @override
  String get entryOverflightHint =>
      'Flew more than a minute past the target time. The flight scores zero.';

  @override
  String get entryOverflightRefused =>
      'The time is more than a minute past the target. Switch on over-flight of more than one minute; the flight then scores zero.';

  @override
  String entryTimeMaximum(String maximum) {
    return 'Maximum flight time $maximum: each second over it is taken off.';
  }

  @override
  String entryTimePastMaximum(String maximum, String counted) {
    return 'Past the maximum flight time of $maximum, so it counts as $counted.';
  }

  @override
  String entryTimeNotUnderWorkingTime(String time) {
    return 'The time must be under the working time of $time.';
  }

  @override
  String get entryNoLandingBonusLabel => 'No landing bonus';

  @override
  String get entryNoLandingBonusHintF3l =>
      'The nose stuck in with the tail off the ground, a part came off, or the model was touched before it was measured. The flight time counts.';

  @override
  String get entryNoLandingBonusHintF5l =>
      'A part came off, or the model was touched before it was measured. The flight time counts.';

  @override
  String get groupNoBonusColumn => 'No bonus';

  @override
  String get landingClearedNoBonus =>
      'No landing bonus is on, so landing is cleared.';

  @override
  String get entryLateLandingHint =>
      'Landed up to 30 seconds after the working time ended. The flight time counts; the landing scores zero.';

  @override
  String get entryOutOfBoundsZoneHint =>
      'Landed outside the landing zone set by the contest director. The flight scores zero.';

  @override
  String get entryOver30LateLabel => 'Over 30 seconds late';

  @override
  String get entryOver30LateHint =>
      'Landed more than 30 seconds after the working time ended. The flight scores zero.';

  @override
  String get entryLimiterInvalidLabel => 'Launch limiter invalid';

  @override
  String get entryLimiterInvalidHint =>
      'The launch limiter was not set as the rules require. The flight scores zero.';

  @override
  String get f3kTaskNameA => 'Last flight';

  @override
  String get f3kTaskNameB => 'Last two flights';

  @override
  String get f3kTaskNameC => 'All up, last down';

  @override
  String get f3kTaskNameD => 'Two flights';

  @override
  String get f3kTaskNameE => 'Poker';

  @override
  String get f3kTaskNameF => 'Three longest of six';

  @override
  String get f3kTaskNameG => 'Five longest flights';

  @override
  String get f3kTaskNameH => 'One, two, three, four';

  @override
  String get f3kTaskNameI => 'Three longest flights';

  @override
  String get f3kTaskNameJ => 'Last three flights';

  @override
  String get f3kTaskNameK => 'Big Ladder';

  @override
  String get f3kTaskNameL => 'One flight';

  @override
  String get f3kTaskNameM => 'Huge Ladder';

  @override
  String get f3kTaskNameN => 'Best flight';

  @override
  String f3kTaskDescriptionA(String time) {
    return 'Any number of launches in $time. Only the last attempt counts, up to 5:00. Each new launch cancels the time before it.';
  }

  @override
  String f3kTaskDescriptionB(String time, String max) {
    return 'Any number of launches in $time. Only the last two attempts count, up to $max each.';
  }

  @override
  String f3kTaskDescriptionC(String launches) {
    return 'The whole group launches together, $launches times. Each launch must be within 3 seconds after the signal starts; an early or late launch scores zero. Every attempt counts, up to 3:00.';
  }

  @override
  String get f3kTaskDescriptionD =>
      'Two launches in 10:00. Both attempts count, up to 5:00 each.';

  @override
  String f3kTaskDescriptionE(String time) {
    return 'Call a target time before launching. Reaching it scores the target time, and the next target can be called; a missed target must be tried again and cannot be changed. Up to three targets count in $time. The last call may be \"end of working time\": one launch only, which scores the time flown if the model is still flying at the end.';
  }

  @override
  String get f3kTaskDescriptionF =>
      'Up to six launches in 10:00. The three longest attempts count, up to 3:00 each.';

  @override
  String get f3kTaskDescriptionG =>
      'Any number of launches in 10:00. The five longest attempts count, up to 2:00 each.';

  @override
  String get f3kTaskDescriptionH =>
      'Any number of launches in 10:00, in any order. The four longest attempts count: the longest up to 4:00, the next up to 3:00, then 2:00 and 1:00.';

  @override
  String get f3kTaskDescriptionI =>
      'Any number of launches in 10:00. The three longest attempts count, up to 3:20 each.';

  @override
  String get f3kTaskDescriptionJ =>
      'Any number of launches in 10:00. Only the last three attempts count, up to 3:00 each.';

  @override
  String get f3kTaskDescriptionK =>
      'Five launches in 10:00, with targets of 1:00, 1:30, 2:00, 2:30 and 3:00 in that order. Each attempt scores the time flown, up to its target. The target does not have to be reached.';

  @override
  String f3kTaskDescriptionL(String time, String max) {
    return 'One launch in $time. It counts up to $max.';
  }

  @override
  String get f3kTaskDescriptionM =>
      'Three launches in 15:00, with targets of 3:00, 5:00 and 7:00 in that order. Each attempt scores the time flown, up to its target. The target does not have to be reached.';

  @override
  String get f3kTaskDescriptionN =>
      'Any number of launches in 10:00. Only the longest attempt counts, up to 9:59.';

  @override
  String taskTitle(String letter, String name) {
    return '$letter: $name';
  }

  @override
  String taskShort(String letter) {
    return 'Task $letter';
  }

  @override
  String taskAbout(String task) {
    return 'About Task $task';
  }

  @override
  String get taskForFlyOffs => 'For fly-offs';

  @override
  String get taskSheetClose => 'Close';

  @override
  String taskEnterLast(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Enter the last $count attempts, in the order flown',
      one: 'Enter the last attempt',
    );
    return '$_temp0';
  }

  @override
  String taskEnterLongest(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Enter the $count longest attempts, in any order',
      one: 'Enter the longest attempt',
    );
    return '$_temp0';
  }

  @override
  String taskEnterAll(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Enter all $count attempts, in the order flown',
      two: 'Enter both attempts, in the order flown',
      one: 'Enter the one attempt',
    );
    return '$_temp0';
  }

  @override
  String get taskEnterTargets => 'Enter one credited time for each target met';

  @override
  String get taskMostEach => 'Most for each';

  @override
  String get taskMostOne => 'Most it can score';

  @override
  String get taskMostTarget => 'the target';

  @override
  String get taskWorkingTime => 'Working time';

  @override
  String get taskWorkingTimeNone =>
      'No single working time: each launch has its own window';

  @override
  String get taskCreditedHint =>
      'Type the credited time: the target that was called and met, not the time flown. For a last call of \"end of working time\", type the time flown to the end.';

  @override
  String get taskNotSetTitle => 'Task not set yet';

  @override
  String get taskNotSetBody =>
      'The contest director has not set the task for this round yet.';

  @override
  String get taskNotSetNote =>
      'You can enter the score here once it is set. Rounds open in order, so later rounds wait too.';

  @override
  String get taskWaitingChip => 'Waiting for task';

  @override
  String attemptLabel(int number) {
    return 'Attempt $number';
  }

  @override
  String creditedLabel(int number) {
    return 'Credited time $number';
  }

  @override
  String attemptTarget(String time) {
    return 'target $time';
  }

  @override
  String attemptReads(String time) {
    return 'Reads $time';
  }

  @override
  String attemptReadsCounts(String time, String most) {
    return 'Reads $time, counts $most';
  }

  @override
  String attemptCounts(String most) {
    return 'Counts $most';
  }

  @override
  String attemptMatched(String most) {
    return 'Matched to $most';
  }

  @override
  String attemptMatchedCounts(String most) {
    return 'Matched to $most · counts $most';
  }

  @override
  String get attemptScoredZero => 'Scored zero';

  @override
  String get attemptSaysNotFlown => 'not flown';

  @override
  String get attemptSaysEmpty => 'empty';

  @override
  String get attemptSaysZero => 'scored zero';

  @override
  String attemptSaysCounts(String time, String most) {
    return '$time, counts $most';
  }

  @override
  String attemptSaysMatched(String most) {
    return 'matched to $most';
  }

  @override
  String attemptSaysChanged(String value) {
    return 'changed, submitted as $value';
  }

  @override
  String attemptsHint(String digits, String time, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Leave an attempt empty if it was not flown.',
      one: 'Leave it empty if it was not flown.',
    );
    return 'Type $digits for $time. $_temp0 Type 0 if it was flown but does not count.';
  }

  @override
  String creditedHint(String digits, String time) {
    return 'Type $digits for $time. Leave a target that was not met empty. 0 is not accepted.';
  }

  @override
  String attemptUnreadable(String digits, String time) {
    return 'Type minutes and seconds as digits, for example $digits for $time.';
  }

  @override
  String attemptTooLong(String limit) {
    return 'Longer than the $limit working time. Check the time.';
  }

  @override
  String attemptTooLongLaunch(String limit) {
    return 'Longer than $limit, from the launch signal to the end of the landing window. Check the time.';
  }

  @override
  String get creditedZeroRefused =>
      'Poker does not take 0. Leave a target that was not met empty.';

  @override
  String get attemptGap =>
      'Empty before a later attempt. Move the later times up, or type 0 if it was flown but does not count.';

  @override
  String get creditedGap =>
      'Empty before a later time. Move the later times up.';

  @override
  String attemptsOverTotal(String total, String limit) {
    return 'The attempts add up to $total, more than the $limit working time. Check your times.';
  }

  @override
  String creditedOverTotal(String total, String limit) {
    return 'The times add up to $total, more than the $limit working time. Check your times.';
  }

  @override
  String get attemptsFix => 'Fix the marked attempt to see the raw score.';

  @override
  String get creditedFix => 'Fix the marked time to see the raw score.';

  @override
  String get attemptsNotSentFix =>
      'Not sent. Fix the marked attempt, then submit.';

  @override
  String get creditedNotSentFix =>
      'Not sent. Fix the marked time, then submit.';

  @override
  String attemptsNotSent(String reason) {
    return 'Not sent. $reason';
  }

  @override
  String get attemptZeroLine => '0, scored zero';

  @override
  String get attemptNotFlownLine => 'Not flown';

  @override
  String scorePoints(String points) {
    return '$points points';
  }

  @override
  String get scoreRawLabel => 'Raw score';

  @override
  String get scoreRoundLabel => 'Round score';

  @override
  String attemptsLimited(String sum, String raw) {
    return '$sum counted, limited to $raw';
  }

  @override
  String attemptsLimitedWhy(String time, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'each of the $count attempts',
      one: 'the attempt',
    );
    return 'The $time working time, less 1 second for $_temp0 that scored.';
  }

  @override
  String creditedLimitedWhy(String time, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'each of the $count times',
      one: 'the time',
    );
    return 'The $time working time, less 1 second for $_temp0 that scored.';
  }

  @override
  String attemptsFewer(int entered, int total, int missing) {
    String _temp0 = intl.Intl.pluralLogic(
      missing,
      locale: localeName,
      other: 'The other $missing count',
      one: 'The other one counts',
    );
    return '$entered of $total attempts entered. $_temp0 as not flown.';
  }

  @override
  String get attemptsNone => 'No attempts entered yet.';

  @override
  String get creditedNone => 'No credited time entered yet.';

  @override
  String get attemptsZeroRecorded => 'Zero recorded';

  @override
  String get attemptsNoneEntered => 'No attempts entered';

  @override
  String get creditedNoneEntered => 'No credited time entered';

  @override
  String get scoreWorkedOutHere => 'Worked out on this phone and not sent yet.';

  @override
  String get scoreSubmitFinal =>
      'Submit is final. After you submit, this score is read-only.';

  @override
  String get scoreReadOnly => 'This score is read-only.';

  @override
  String scoreZeroNoAttempts(String pilot) {
    return 'No attempts are entered. $pilot scores zero for this round.';
  }

  @override
  String scoreZeroAllZeros(String pilot) {
    return 'Every attempt is a zero. $pilot scores zero for this round.';
  }

  @override
  String scoreZeroNoCredited(String pilot) {
    return 'No credited time is entered. $pilot scores zero for this round.';
  }

  @override
  String get scoreZeroBack => 'Go back to the attempts';

  @override
  String get scoreZeroSubmit => 'Submit a zero';

  @override
  String typingRaw(String points) {
    return 'Raw score $points points';
  }

  @override
  String get typingRawNone => 'Raw score –';

  @override
  String typingOver(String total, String limit) {
    return 'Adds up to $total, over the $limit working time';
  }

  @override
  String typingNext(String field) {
    return 'Next: $field';
  }

  @override
  String get typingCheck => 'Check';

  @override
  String get typingCheckSays => 'Go to the check before you submit';

  @override
  String get taskChangedTitle => 'The task has changed';

  @override
  String get taskChangedNotSentTitle =>
      'The task has changed. No score was sent.';

  @override
  String taskChangedNotSentYours(String task) {
    return 'Your score for Task $task was waiting on this phone. It did not reach the contest director.';
  }

  @override
  String taskChangedNotSentOther(String pilot, String task) {
    return '$pilot\'s score for Task $task was waiting on this phone. It did not reach the contest director.';
  }

  @override
  String taskChangedNow(int round, String now, String was) {
    return 'Round $round is now Task $now (it was Task $was).';
  }

  @override
  String taskChangedRemoved(int round, String was) {
    return 'Round $round has no task now (it was Task $was).';
  }

  @override
  String taskChangedTimesYours(int count, String task, String times) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'times for Task $task were',
      one: 'time for Task $task was',
    );
    return 'Your $_temp0 $times.';
  }

  @override
  String taskChangedTimesOther(
    String pilot,
    int count,
    String task,
    String times,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'times for Task $task were',
      one: 'time for Task $task was',
    );
    return '$pilot\'s $_temp0 $times.';
  }

  @override
  String taskChangedNoTimes(String task) {
    return 'No times were entered for Task $task.';
  }

  @override
  String taskChangedEnter(String task) {
    return 'Enter the times for Task $task.';
  }

  @override
  String get taskChangedReopen =>
      'The task has changed. No score was sent. Go back to all rounds and open this round again to see the new task.';

  @override
  String listAnd(String first, String last) {
    return '$first and $last';
  }
}
