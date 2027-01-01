// ignore_for_file: deprecated_member_use
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_it.dart';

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
  static const List<Locale> supportedLocales = <Locale>[
    Locale('de'),
    Locale('en'),
    Locale('es'),
    Locale('fr'),
    Locale('it'),
  ];

  /// Heading of the Settings card with the version, licences and legal links.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get aboutHeading;

  /// Settings entry that shows the licences bundled with the app, which works without a network.
  ///
  /// In en, this message translates to:
  /// **'Licences on this device'**
  String get aboutLicencesOnThisDevice;

  /// Explains that the bundled licences page needs no network.
  ///
  /// In en, this message translates to:
  /// **'Works without a network connection'**
  String get aboutLicencesOnThisDeviceHint;

  /// Snackbar when a link in the About card could not be opened.
  ///
  /// In en, this message translates to:
  /// **'Could not open the link. Check your network connection and try again.'**
  String get aboutLinkFailed;

  /// Settings entry that opens the public site's open source licences page in the browser.
  ///
  /// In en, this message translates to:
  /// **'Open source licences'**
  String get aboutOpenSourceLicences;

  /// Explains that the open source licences entry opens the website.
  ///
  /// In en, this message translates to:
  /// **'Opens the list on the RC Soar Score website'**
  String get aboutOpenSourceLicencesHint;

  /// Settings entry that opens the Privacy Policy on the public site.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get aboutPrivacyPolicy;

  /// Settings entry that opens the source code repository; the app is licensed under the AGPL-3.0.
  ///
  /// In en, this message translates to:
  /// **'Source code (AGPL-3.0)'**
  String get aboutSourceCode;

  /// Settings entry that opens the support request form on the public site.
  ///
  /// In en, this message translates to:
  /// **'Get support'**
  String get aboutSupport;

  /// Settings entry that opens the Terms of Service on the public site.
  ///
  /// In en, this message translates to:
  /// **'Terms of Service'**
  String get aboutTermsOfService;

  /// Introduction under the Account sync heading.
  ///
  /// In en, this message translates to:
  /// **'Decisions your devices could not make on their own wait here.'**
  String get accountSyncIntro;

  /// Activity page: another account acted. id is the last characters of its account id, since the audit trail holds no name. Shown beside the time.
  ///
  /// In en, this message translates to:
  /// **'Account {id}'**
  String activityActorAccount(String id);

  /// Activity page: the system acted, not an account. Shown beside the time.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get activityActorSystem;

  /// Activity page: the acting account is the signed-in one. Shown beside the time.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get activityActorYou;

  /// Recent activity line: participant scoring was closed.
  ///
  /// In en, this message translates to:
  /// **'{actor, select, you{You closed participant scoring} other{Participant scoring was closed}}'**
  String activityCloseScoring(String actor);

  /// Recent activity line: the contest was completed. actor is "you" when the signed-in account did it.
  ///
  /// In en, this message translates to:
  /// **'{actor, select, you{You completed the contest. Participant scoring closed.} other{The contest was completed. Participant scoring closed.}}'**
  String activityComplete(String actor);

  /// Recent activity line: a configuration revision was saved.
  ///
  /// In en, this message translates to:
  /// **'{actor, select, you{You saved the contest configuration} other{The contest configuration was saved}}'**
  String activityConfigurationSaved(String actor);

  /// Recent activity card text when the contest has no events.
  ///
  /// In en, this message translates to:
  /// **'Nothing has happened yet'**
  String get activityEmpty;

  /// Recent activity card text when reading the events failed.
  ///
  /// In en, this message translates to:
  /// **'Recent activity could not be loaded.'**
  String get activityFailed;

  /// Activity page filter: every kind of event.
  ///
  /// In en, this message translates to:
  /// **'Everything'**
  String get activityFilterAll;

  /// Activity page filter: saved contest configurations.
  ///
  /// In en, this message translates to:
  /// **'Configuration'**
  String get activityFilterConfiguration;

  /// Activity page filter: contest actions (scoring opened or closed, lock, complete) and pilot retirements.
  ///
  /// In en, this message translates to:
  /// **'Contest and pilots'**
  String get activityFilterContest;

  /// Label of the filter on the Activity page that narrows the list to one kind of event.
  ///
  /// In en, this message translates to:
  /// **'Show'**
  String get activityFilterLabel;

  /// Activity page filter: matrix draws.
  ///
  /// In en, this message translates to:
  /// **'Matrix'**
  String get activityFilterMatrix;

  /// Activity page filter: published results.
  ///
  /// In en, this message translates to:
  /// **'Publication'**
  String get activityFilterPublication;

  /// Activity page filter: corrections of official scores.
  ///
  /// In en, this message translates to:
  /// **'Score corrections'**
  String get activityFilterScores;

  /// Heading of the workspace card that lists the latest events of the contest.
  ///
  /// In en, this message translates to:
  /// **'Recent activity'**
  String get activityHeading;

  /// Recent activity card text while the events load.
  ///
  /// In en, this message translates to:
  /// **'Loading recent activity…'**
  String get activityLoading;

  /// Recent activity line: administration was locked.
  ///
  /// In en, this message translates to:
  /// **'{actor, select, you{You locked administration} other{Administration was locked}}'**
  String activityLock(String actor);

  /// Recent activity line: the matrix was drawn or redrawn.
  ///
  /// In en, this message translates to:
  /// **'{actor, select, you{You drew the matrix} other{The matrix was drawn}}'**
  String activityMatrixDrawn(String actor);

  /// Recent activity line: participant scoring was opened.
  ///
  /// In en, this message translates to:
  /// **'{actor, select, you{You opened participant scoring} other{Participant scoring was opened}}'**
  String activityOpenScoring(String actor);

  /// Activity page title when the contest has no events.
  ///
  /// In en, this message translates to:
  /// **'Nothing has happened yet'**
  String get activityPageEmpty;

  /// Activity page title when the chosen filter matches no events.
  ///
  /// In en, this message translates to:
  /// **'No activity of this kind'**
  String get activityPageEmptyFiltered;

  /// Activity page text under the title when the chosen filter matches no events.
  ///
  /// In en, this message translates to:
  /// **'Choose another kind, or show everything.'**
  String get activityPageEmptyFilteredBody;

  /// Text under the last page of the Activity list.
  ///
  /// In en, this message translates to:
  /// **'That is everything'**
  String get activityPageEnd;

  /// Activity page title when reading the events failed.
  ///
  /// In en, this message translates to:
  /// **'Activity could not be loaded'**
  String get activityPageFailed;

  /// Banner on the Activity page when the server that publishes results did not answer; the rest of the list is shown. Retry reads the list again.
  ///
  /// In en, this message translates to:
  /// **'Published results could not be loaded, so publications may be missing from this list.'**
  String get activityPageIncomplete;

  /// Text under the heading of the Activity page.
  ///
  /// In en, this message translates to:
  /// **'Everything the contest\'s directors did, newest first. Times are in the contest\'s time zone.'**
  String get activityPageIntro;

  /// Button under the Activity list that reads the next page of events.
  ///
  /// In en, this message translates to:
  /// **'Load more'**
  String get activityPageLoadMore;

  /// Activity page text while the first events load.
  ///
  /// In en, this message translates to:
  /// **'Loading activity…'**
  String get activityPageLoading;

  /// Text under the Activity list when reading the next page of events failed.
  ///
  /// In en, this message translates to:
  /// **'More activity could not be loaded.'**
  String get activityPageMoreFailed;

  /// Activity page title when the contest does not exist.
  ///
  /// In en, this message translates to:
  /// **'This contest was not found'**
  String get activityPageNotFound;

  /// Banner on the Activity page when the device has no internet connection.
  ///
  /// In en, this message translates to:
  /// **'You are offline. Showing what was loaded; Retry works once you are back online.'**
  String get activityPageOffline;

  /// Button on the Activity page that clears the filter.
  ///
  /// In en, this message translates to:
  /// **'Show everything'**
  String get activityPageShowEverything;

  /// Recent activity line: a retired pilot was reinstated. actor is "you" when the signed-in account did it; pilot is the participant number, or "none" when the event names none.
  ///
  /// In en, this message translates to:
  /// **'{actor, select, you{You reinstated {pilot, select, none{a pilot} other{pilot {pilot}}}} other{{pilot, select, none{A pilot} other{Pilot {pilot}}} was reinstated}}'**
  String activityPilotReinstated(String actor, String pilot);

  /// Recent activity line: a pilot was retired from a round on. actor is "you" when the signed-in account did it; pilot is the participant number, or "none" when the event names none.
  ///
  /// In en, this message translates to:
  /// **'{actor, select, you{You retired {pilot, select, none{a pilot} other{pilot {pilot}}} from round {round}} other{{pilot, select, none{A pilot} other{Pilot {pilot}}} was retired from round {round}}}'**
  String activityPilotRetired(String actor, String pilot, int round);

  /// Recent activity line: the contest was published or its publication changed.
  ///
  /// In en, this message translates to:
  /// **'{actor, select, you{You updated the published results} other{The published results were updated}}'**
  String activityPublication(String actor);

  /// Button on the Recent activity card that reads the events again.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get activityRetry;

  /// Recent activity line: a director corrected an official score. actor is "you" when the signed-in account did it; pilot is the participant number, or "none" when the event names none.
  ///
  /// In en, this message translates to:
  /// **'{actor, select, you{You corrected a score for {pilot, select, none{a pilot} other{pilot {pilot}}} in round {round}} other{A score was corrected for {pilot, select, none{a pilot} other{pilot {pilot}}} in round {round}}}'**
  String activityScoreCorrected(String actor, String pilot, int round);

  /// Recent activity line: administration was unlocked.
  ///
  /// In en, this message translates to:
  /// **'{actor, select, you{You unlocked administration} other{Administration was unlocked}}'**
  String activityUnlock(String actor);

  /// Button on the Recent activity card that opens the full activity page.
  ///
  /// In en, this message translates to:
  /// **'View all'**
  String get activityViewAll;

  /// Explains the Appearance card on the Settings page.
  ///
  /// In en, this message translates to:
  /// **'Choose a light or dark look, or follow your device. This is saved on this device for your account and is not shared with other devices.'**
  String get appearanceDescription;

  /// Heading of the Settings card that picks the light or dark look.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearanceHeading;

  /// Button that closes the export or import dialog without acting.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancelButton;

  /// Label of the add-a-team button.
  ///
  /// In en, this message translates to:
  /// **'Add a team'**
  String get cardsAddTeam;

  /// Tooltip of the add-a-team button.
  ///
  /// In en, this message translates to:
  /// **'Add a team’s pilots to the selection'**
  String get cardsAddTeamHint;

  /// Label of the automatic cards-per-page choice.
  ///
  /// In en, this message translates to:
  /// **'Automatic'**
  String get cardsAutomatic;

  /// Accessible label of a pilot's scoring card.
  ///
  /// In en, this message translates to:
  /// **'Scoring card, {pilot}'**
  String cardsCardSemantics(String pilot);

  /// Deselect button while a search is active.
  ///
  /// In en, this message translates to:
  /// **'Clear shown'**
  String get cardsClearShown;

  /// Label of the four-cards-per-page choice.
  ///
  /// In en, this message translates to:
  /// **'Four per page'**
  String get cardsFourPerPage;

  /// Heading of the pilot cards group.
  ///
  /// In en, this message translates to:
  /// **'Cards'**
  String get cardsGroup;

  /// Choice help for the two-per-page choice.
  ///
  /// In en, this message translates to:
  /// **'Half-page cards'**
  String get cardsHalfPage;

  /// Label of the include-retired-pilots option.
  ///
  /// In en, this message translates to:
  /// **'Include retired pilots'**
  String get cardsIncludeRetired;

  /// Help when include retired pilots is on.
  ///
  /// In en, this message translates to:
  /// **'Retired pilots are marked “Retired” on their cards.'**
  String get cardsIncludeRetiredHelp;

  /// Label of a print margin choice.
  ///
  /// In en, this message translates to:
  /// **'{label} margin'**
  String cardsMarginLabel(String label);

  /// Label of the standard print margin.
  ///
  /// In en, this message translates to:
  /// **'Standard'**
  String get cardsMarginStandard;

  /// Help of the standard print margin.
  ///
  /// In en, this message translates to:
  /// **'6.35 mm (¼ in) from the paper’s edge.'**
  String get cardsMarginStandardHelp;

  /// Label of the wide print margin.
  ///
  /// In en, this message translates to:
  /// **'Wide'**
  String get cardsMarginWide;

  /// Help of the wide print margin.
  ///
  /// In en, this message translates to:
  /// **'10 mm from the paper’s edge, for a printer that cuts the cards off.'**
  String get cardsMarginWideHelp;

  /// Summary when no card is produced.
  ///
  /// In en, this message translates to:
  /// **'No cards'**
  String get cardsNoCards;

  /// Picker list when no pilot matches the search.
  ///
  /// In en, this message translates to:
  /// **'No pilot matches “{query}”.'**
  String cardsNoPilotMatches(String query);

  /// Picker list when the contest has no pilots.
  ///
  /// In en, this message translates to:
  /// **'No pilots in this contest yet.'**
  String get cardsNoPilotsYet;

  /// Cards message when the range holds no rounds.
  ///
  /// In en, this message translates to:
  /// **'No rounds in range.'**
  String get cardsNoRoundsInRange;

  /// Heading of the pilot cards options group.
  ///
  /// In en, this message translates to:
  /// **'Options'**
  String get cardsOptions;

  /// Accessible label of a printed page of cards.
  ///
  /// In en, this message translates to:
  /// **'Page {page}, {count} {count, plural, =1{card}other{cards}}'**
  String cardsPageLabel(int page, int count);

  /// Live count of the pilot picker.
  ///
  /// In en, this message translates to:
  /// **'{count} of {total} selected'**
  String cardsPilotCount(int count, int total);

  /// Accessible label of the pilot list.
  ///
  /// In en, this message translates to:
  /// **'Pilot list'**
  String get cardsPilotList;

  /// Heading of the pilot picker.
  ///
  /// In en, this message translates to:
  /// **'Pilots'**
  String get cardsPilotsHeading;

  /// Label of the pre-fill option.
  ///
  /// In en, this message translates to:
  /// **'Pre-fill'**
  String get cardsPrefill;

  /// Help when pre-fill is available.
  ///
  /// In en, this message translates to:
  /// **'Prints the scores already entered, so pilots can check them.'**
  String get cardsPrefillHelp;

  /// Help when pre-fill is unavailable.
  ///
  /// In en, this message translates to:
  /// **'No scores have been entered yet.'**
  String get cardsPrefillUnavailable;

  /// Accessible label of the card's QR code.
  ///
  /// In en, this message translates to:
  /// **'QR code, scan to enter scores'**
  String get cardsQrLabel;

  /// Choice help for the four-per-page choice.
  ///
  /// In en, this message translates to:
  /// **'Quarter-page cards'**
  String get cardsQuarterPage;

  /// Mark on a retired pilot.
  ///
  /// In en, this message translates to:
  /// **'Retired'**
  String get cardsRetired;

  /// Help when include retired pilots is off.
  ///
  /// In en, this message translates to:
  /// **'{count} retired {count, plural, =1{pilot is}other{pilots are}} left out.'**
  String cardsRetiredLeftOut(int count);

  /// Cards message when four per page fits.
  ///
  /// In en, this message translates to:
  /// **'{rounds} rounds fit four to a page (up to {max} at 8 mm rows).'**
  String cardsRoundsFitFour(int rounds, int max);

  /// Cards message when two per page is in force.
  ///
  /// In en, this message translates to:
  /// **'{rounds} rounds on half-page cards. Up to {max} fit.'**
  String cardsRoundsHalfPage(int rounds, int max);

  /// Cards message when four per page does not fit.
  ///
  /// In en, this message translates to:
  /// **'{rounds} rounds don’t fit four to a page; using two. Four holds up to {max}.'**
  String cardsRoundsNotFour(int rounds, int max);

  /// Choice help when four per page does not fit.
  ///
  /// In en, this message translates to:
  /// **'Rows would be under 8 mm'**
  String get cardsRowsUnderEight;

  /// Caption beside the card's QR code.
  ///
  /// In en, this message translates to:
  /// **'Scan to enter scores'**
  String get cardsScanToEnter;

  /// Lead of the banner above Pre-fill cards when the score of a re-flown round is left blank. rounds is the list of round numbers, for example 1, 3.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Scores not printed for round {rounds}.} other{Scores not printed for rounds {rounds}.}}'**
  String cardsScoresNotPrintedLead(int count, String rounds);

  /// Text of the banner above Pre-fill cards when the score of a re-flown round is left blank.
  ///
  /// In en, this message translates to:
  /// **'A re-flight counts there and which flight counts could not be confirmed (the results are being recalculated or could not be read). Open the report again in a moment; blank cards are not affected.'**
  String get cardsScoresNotPrintedText;

  /// Hint of the pilot picker search.
  ///
  /// In en, this message translates to:
  /// **'Search pilots'**
  String get cardsSearchPilots;

  /// Button that selects every listed pilot.
  ///
  /// In en, this message translates to:
  /// **'Select all'**
  String get cardsSelectAll;

  /// Button that deselects every listed pilot.
  ///
  /// In en, this message translates to:
  /// **'Select none'**
  String get cardsSelectNone;

  /// Select button while a search is active.
  ///
  /// In en, this message translates to:
  /// **'Select {count} shown'**
  String cardsSelectShown(int count);

  /// Summary of the cards and pages produced.
  ///
  /// In en, this message translates to:
  /// **'{cards} {cards, plural, =1{card}other{cards}} · {pages} {pages, plural, =1{page}other{pages}}'**
  String cardsSummary(int cards, int pages);

  /// Choice help when the rounds do not fit.
  ///
  /// In en, this message translates to:
  /// **'Too many rounds'**
  String get cardsTooManyRounds;

  /// Cards message when the rounds do not fit even a half page.
  ///
  /// In en, this message translates to:
  /// **'This contest has too many rounds for a scoring card. A half-page card holds up to {max} rounds at the minimum 8 mm row height.'**
  String cardsTooManyRoundsMessage(int max);

  /// Label of the two-cards-per-page choice.
  ///
  /// In en, this message translates to:
  /// **'Two per page'**
  String get cardsTwoPerPage;

  /// Choice help when automatic picks four per page.
  ///
  /// In en, this message translates to:
  /// **'Using four per page'**
  String get cardsUsingFourPerPage;

  /// Choice help when automatic picks two per page.
  ///
  /// In en, this message translates to:
  /// **'Using two per page'**
  String get cardsUsingTwoPerPage;

  /// Button that closes a dialog or panel.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get commonClose;

  /// Dialog button that keeps the app open instead of closing it.
  ///
  /// In en, this message translates to:
  /// **'Keep open'**
  String get commonKeepOpen;

  /// Generic confirm button label.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get commonOk;

  /// Button that saves the current values.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get commonSave;

  /// Button to undo a change.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get commonUndo;

  /// Button that stops reading the GliderScore file.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get competitionImportCancelReading;

  /// Number of competitions chosen so far.
  ///
  /// In en, this message translates to:
  /// **'{count} chosen'**
  String competitionImportChosenCount(int count);

  /// Checkbox on a chosen competition: finish the contest.
  ///
  /// In en, this message translates to:
  /// **'Mark the contest Completed'**
  String get competitionImportCompleted;

  /// Button that writes the chosen competitions.
  ///
  /// In en, this message translates to:
  /// **'Import'**
  String get competitionImportConfirm;

  /// Button that moves to the next step of the competition import.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get competitionImportContinue;

  /// Why a competition could not be imported: invalid settings.
  ///
  /// In en, this message translates to:
  /// **'Its settings are not valid for the scoring rules.'**
  String get competitionImportFailConfigInvalid;

  /// Why a competition could not be imported: pilots of the draw were skipped.
  ///
  /// In en, this message translates to:
  /// **'Pilots who flew or were drawn were not chosen in the pilot step (GliderScore pilot numbers {pilots}). Import again and add them.'**
  String competitionImportFailDrawParticipant(String pilots);

  /// Why a competition could not be imported: no account.
  ///
  /// In en, this message translates to:
  /// **'There is no account to own the contest.'**
  String get competitionImportFailNoAccount;

  /// Why a competition could not be imported: it is blocked or skipped.
  ///
  /// In en, this message translates to:
  /// **'This competition cannot be imported.'**
  String get competitionImportFailNotImportable;

  /// Why a competition could not be imported: any other reason.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong and nothing of this competition was kept.'**
  String get competitionImportFailOther;

  /// Why a competition could not be imported: a participant profile is gone.
  ///
  /// In en, this message translates to:
  /// **'A participant you chose is no longer in your list.'**
  String get competitionImportFailProfileMissing;

  /// Why a competition could not be imported: no discipline profile.
  ///
  /// In en, this message translates to:
  /// **'No scoring rules are available for this class.'**
  String get competitionImportFailProfileUnavailable;

  /// Shown when none of the competitions in the file can be imported.
  ///
  /// In en, this message translates to:
  /// **'This file has no competition that can be imported.'**
  String get competitionImportNothingImportable;

  /// Shown while the GliderScore file is read.
  ///
  /// In en, this message translates to:
  /// **'Reading {file}…'**
  String competitionImportReading(String file);

  /// Why a competition of a class that will be supported later cannot be chosen.
  ///
  /// In en, this message translates to:
  /// **'This class is not imported yet.'**
  String get competitionImportReasonClassNotSupportedYet;

  /// Why a competition of an unsupported class cannot be chosen.
  ///
  /// In en, this message translates to:
  /// **'Soar Score does not support this class.'**
  String get competitionImportReasonClassOutOfScope;

  /// Why a competition of an unknown class cannot be chosen.
  ///
  /// In en, this message translates to:
  /// **'This class is not known.'**
  String get competitionImportReasonClassUnknown;

  /// Why a competition with invalid settings cannot be chosen.
  ///
  /// In en, this message translates to:
  /// **'The settings of this competition are not valid.'**
  String get competitionImportReasonConfigInvalid;

  /// Why a competition without settings cannot be chosen.
  ///
  /// In en, this message translates to:
  /// **'The settings of this competition are missing from the file.'**
  String get competitionImportReasonConfigMissing;

  /// Why a competition without a date cannot be chosen.
  ///
  /// In en, this message translates to:
  /// **'This competition has no date.'**
  String get competitionImportReasonDateMissing;

  /// Reason: flights cannot be represented.
  ///
  /// In en, this message translates to:
  /// **'Some scores cannot be turned into Soar Score scores: {detail}'**
  String competitionImportReasonFlights(String detail);

  /// Reason: credit moved.
  ///
  /// In en, this message translates to:
  /// **'A flight was moved to another round in GliderScore. Moved flights cannot be imported.'**
  String get competitionImportReasonMoved;

  /// Why a competition without importable participants cannot be chosen.
  ///
  /// In en, this message translates to:
  /// **'Nobody in this competition can be imported.'**
  String get competitionImportReasonNoParticipants;

  /// Reason: scores table missing.
  ///
  /// In en, this message translates to:
  /// **'The scores of this competition are not in the file.'**
  String get competitionImportReasonNoScores;

  /// Why a competition for an unlisted reason cannot be chosen.
  ///
  /// In en, this message translates to:
  /// **'This competition cannot be imported.'**
  String get competitionImportReasonOther;

  /// Reason: a partial re-flight.
  ///
  /// In en, this message translates to:
  /// **'This competition has a re-flight that does not cover a whole group. Those cannot be imported.'**
  String get competitionImportReasonReflights;

  /// Reason: draw not importable.
  ///
  /// In en, this message translates to:
  /// **'The rounds or flights of this competition are not in a form that can be imported.'**
  String get competitionImportReasonRounds;

  /// Refusal: needs confirmation.
  ///
  /// In en, this message translates to:
  /// **'The contest was changed in Soar Score. Confirm the replace and try again.'**
  String get competitionImportRefuseConfirm;

  /// Refusal: not restorable.
  ///
  /// In en, this message translates to:
  /// **'The contest to replace is not one made by an import.'**
  String get competitionImportRefuseNotRestorable;

  /// Number of scored flights a competition has.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{no scored flights} =1{1 scored flight} other{{count} scored flights}}'**
  String competitionImportRowFlights(int count);

  /// Drops the choice of every competition.
  ///
  /// In en, this message translates to:
  /// **'Select none'**
  String get competitionImportSelectNone;

  /// Summary: explains the check.
  ///
  /// In en, this message translates to:
  /// **'Soar Score recalculates every flight and compares it with GliderScore\'s score. If one differs, nothing of that competition is kept.'**
  String get competitionImportSummaryCheck;

  /// Note on an F3L or F5L competition whose dropped rounds are not those of the FAI rules.
  ///
  /// In en, this message translates to:
  /// **'The dropped rounds of this competition differ from the FAI rule for the class. The contest keeps GliderScore\'s setting.'**
  String get competitionImportWarningDrops;

  /// Note on landing values that match no table entry.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 landing value is not in the landing table and is left out.} other{{count} landing values are not in the landing table and are left out.}}'**
  String competitionImportWarningLanding(int count);

  /// Note on a competition with re-flights.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 re-flight is imported as an extra group after the regular groups of its round.} other{{count} re-flights are imported as extra groups after the regular groups of their rounds.}}'**
  String competitionImportWarningReflights(int count);

  /// Note on motor restarts kept.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 flight has a motor restart that GliderScore did not count. Its score is kept.} other{{count} flights have a motor restart that GliderScore did not count. Their scores are kept.}}'**
  String competitionImportWarningRestart(int count);

  /// Note on a competition with retired pilots.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 pilot is marked retired. The round they retired from is taken from their last score.} other{{count} pilots are marked retired. The round they retired from is taken from their last score.}}'**
  String competitionImportWarningRetirement(int count);

  /// Note on a competition whose teams get generated names.
  ///
  /// In en, this message translates to:
  /// **'Teams are named Team 1, Team 2 and so on, because GliderScore has no team names. You can rename them afterwards.'**
  String get competitionImportWarningTeamNames;

  /// Note on rounds only partly flown.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 round has flights without a score.} other{{count} rounds have flights without a score.}}'**
  String competitionImportWarningUnflown(int count);

  /// Note on an F3L or F5L competition: the working time is assumed.
  ///
  /// In en, this message translates to:
  /// **'GliderScore records no working time for this class. The contest uses the FAI working time of 9:00.'**
  String get competitionImportWarningWorkingTime;

  /// Note on flights with nothing recorded.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 flight has no time, landing or penalty and is imported as a zero.} other{{count} flights have no time, landing or penalty and are imported as zeros.}}'**
  String competitionImportWarningZero(int count);

  /// Action that discards changes on app close.
  ///
  /// In en, this message translates to:
  /// **'Closing the app'**
  String get configActionClosing;

  /// Action that discards changes when leaving the page.
  ///
  /// In en, this message translates to:
  /// **'Leaving'**
  String get configActionLeaving;

  /// Body of the administration-locked banner.
  ///
  /// In en, this message translates to:
  /// **'The configuration is read-only while administration is locked. Unlock it from the Workspace.'**
  String get configAdminLockedBody;

  /// Title of the administration-locked banner.
  ///
  /// In en, this message translates to:
  /// **'Administration is locked'**
  String get configAdminLockedTitle;

  /// One error in the error summary.
  ///
  /// In en, this message translates to:
  /// **'{label}: {value}'**
  String configBarErrorItem(String label, String value);

  /// Save bar note when errors stop a save.
  ///
  /// In en, this message translates to:
  /// **'Fix {count, plural, =1{1 error} other{{count} errors}} to save'**
  String configBarFixErrors(int count);

  /// Chip when the change makes the drawn matrix out of date.
  ///
  /// In en, this message translates to:
  /// **'Makes the drawn matrix out of date'**
  String get configBarMatrixChip;

  /// Chip when the change has no effect.
  ///
  /// In en, this message translates to:
  /// **'No effect on the matrix or results'**
  String get configBarNoEffectChip;

  /// Chip when the change recalculates results.
  ///
  /// In en, this message translates to:
  /// **'Recalculates all results'**
  String get configBarRecalcChip;

  /// Save button label after a failed save.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get configBarRetry;

  /// Save bar title after a failed save.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t save the configuration'**
  String get configBarSaveFailed;

  /// Save bar note after a failed save.
  ///
  /// In en, this message translates to:
  /// **'{error} Every value you entered is kept.'**
  String configBarSaveFailedSub(String error);

  /// Save button label while saving.
  ///
  /// In en, this message translates to:
  /// **'Saving…'**
  String get configBarSaveShort;

  /// Save bar title while saving.
  ///
  /// In en, this message translates to:
  /// **'Saving configuration…'**
  String get configBarSaving;

  /// Save bar note while saving.
  ///
  /// In en, this message translates to:
  /// **'The page is locked until the save finishes.'**
  String get configBarSavingLocked;

  /// Semantics label of the progress bar while saving.
  ///
  /// In en, this message translates to:
  /// **'Saving configuration'**
  String get configBarSavingProgress;

  /// Error summary title.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 setting needs} other{{count} settings need}} fixing before you can save'**
  String configBarSettingsNeedFixing(int count);

  /// Save bar title with unsaved changes.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 unsaved change} other{{count} unsaved changes}}'**
  String configBarUnsaved(int count);

  /// Semantics label of the configuration save bar.
  ///
  /// In en, this message translates to:
  /// **'Unsaved changes'**
  String get configBarUnsavedLabel;

  /// Reason the seeded draw mode is blocked.
  ///
  /// In en, this message translates to:
  /// **'Not available while team protection is on. Seeded groups are formed by score, so teammates may have to fly together.'**
  String get configBlockedTeamProtection;

  /// Button to change a contest state in the Workspace.
  ///
  /// In en, this message translates to:
  /// **'Change in Workspace'**
  String get configChangeInWorkspace;

  /// Message after discarding configuration changes.
  ///
  /// In en, this message translates to:
  /// **'Changes discarded.'**
  String get configChangesDiscarded;

  /// Chip: the value cannot be saved.
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get configChipError;

  /// Chip: the value differs from the official profile.
  ///
  /// In en, this message translates to:
  /// **'House rule'**
  String get configChipHouseRule;

  /// Chip: the setting differs from the saved one.
  ///
  /// In en, this message translates to:
  /// **'Unsaved'**
  String get configChipUnsaved;

  /// Confirm button of the unsaved-changes dialog on app close.
  ///
  /// In en, this message translates to:
  /// **'Close and discard'**
  String get configCloseAndDiscard;

  /// Body of the completed-contest banner.
  ///
  /// In en, this message translates to:
  /// **'The configuration is read-only. Only score corrections remain, and those are made on the Scoring page.'**
  String get configCompletedBody;

  /// Title of the completed-contest banner.
  ///
  /// In en, this message translates to:
  /// **'Contest completed'**
  String get configCompletedTitle;

  /// Tooltip when every discipline option matches the profile default.
  ///
  /// In en, this message translates to:
  /// **'Every option matches the {label}'**
  String configDefaultMatches(String label);

  /// Message after saving only the contest details.
  ///
  /// In en, this message translates to:
  /// **'Contest details saved.'**
  String get configDetailsSaved;

  /// Confirm button of the unsaved-changes dialog.
  ///
  /// In en, this message translates to:
  /// **'Discard and leave'**
  String get configDiscardAndLeave;

  /// Line under the Draw options title on the configuration page of an F3K contest.
  ///
  /// In en, this message translates to:
  /// **'How the Matrix page puts pilots into groups, and the task of each round.'**
  String get configDrawPurposeTasks;

  /// Fix action to turn off team protection.
  ///
  /// In en, this message translates to:
  /// **'Turn off team protection'**
  String get configFixTurnOffTeamProtection;

  /// Label of a setting the contest state has locked.
  ///
  /// In en, this message translates to:
  /// **'Fixed'**
  String get configFixedChip;

  /// Accessible name of a locked setting.
  ///
  /// In en, this message translates to:
  /// **'Fixed: {reason}'**
  String configFixedChipSemantics(String reason);

  /// Button to open the Matrix page from the readiness panel.
  ///
  /// In en, this message translates to:
  /// **'Go to matrix'**
  String get configGoToMatrix;

  /// Action of the administration-locked banner.
  ///
  /// In en, this message translates to:
  /// **'Go to Workspace'**
  String get configGoToWorkspace;

  /// Chip naming the number of house rules.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 house rule} other{{count} house rules}}'**
  String configHouseRules(int count);

  /// Cancel button of the unsaved-changes dialog.
  ///
  /// In en, this message translates to:
  /// **'Keep editing'**
  String get configKeepEditing;

  /// Button to change the landing table.
  ///
  /// In en, this message translates to:
  /// **'Change table'**
  String get configLandingChange;

  /// Button to choose a landing table.
  ///
  /// In en, this message translates to:
  /// **'Choose table'**
  String get configLandingChoose;

  /// Label of the entries fact.
  ///
  /// In en, this message translates to:
  /// **'Entries'**
  String get configLandingEntries;

  /// Entry count in a landing table summary.
  ///
  /// In en, this message translates to:
  /// **'{count} entries'**
  String configLandingEntriesCount(int count);

  /// Accessible name of a landing entries table.
  ///
  /// In en, this message translates to:
  /// **'{name} entries'**
  String configLandingEntriesLabel(String name);

  /// Button to hide the entries table.
  ///
  /// In en, this message translates to:
  /// **'Hide entries'**
  String get configLandingHideEntries;

  /// Key column header for a feet table.
  ///
  /// In en, this message translates to:
  /// **'Distance (ft)'**
  String get configLandingKeyHeaderFeet;

  /// Key column header for a meters table.
  ///
  /// In en, this message translates to:
  /// **'Distance (m)'**
  String get configLandingKeyHeaderMeters;

  /// Key column header for a points table.
  ///
  /// In en, this message translates to:
  /// **'Landing key'**
  String get configLandingKeyHeaderPoints;

  /// Points range when a table has no entries.
  ///
  /// In en, this message translates to:
  /// **'No entries'**
  String get configLandingNoEntries;

  /// Error when no landing table is chosen.
  ///
  /// In en, this message translates to:
  /// **'No landing table chosen. Scorers can’t record landing bonuses until one is set.'**
  String get configLandingNoTable;

  /// The saved table when there is none.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get configLandingNone;

  /// Note when the table is not the profile default.
  ///
  /// In en, this message translates to:
  /// **'Not the {defaultLabel} ({name}). That’s fine; any table works for any discipline. The unit is {unit}.'**
  String configLandingNotDefault(String defaultLabel, String name, String unit);

  /// Warning when the change makes the drawn matrix out of date.
  ///
  /// In en, this message translates to:
  /// **'Saving makes the drawn matrix out of date.'**
  String get configLandingOutdatesMatrix;

  /// Label of the points range fact.
  ///
  /// In en, this message translates to:
  /// **'Points range'**
  String get configLandingPointsRange;

  /// Points range of a landing table.
  ///
  /// In en, this message translates to:
  /// **'{low}–{high} points'**
  String configLandingPointsRangeValue(int low, int high);

  /// Note of the saved table after a change.
  ///
  /// In en, this message translates to:
  /// **'Saved: {name}'**
  String configLandingSaved(String name);

  /// Button to show the entries table.
  ///
  /// In en, this message translates to:
  /// **'Show entries'**
  String get configLandingShowEntries;

  /// Label of the unit fact.
  ///
  /// In en, this message translates to:
  /// **'Unit'**
  String get configLandingUnit;

  /// Body of the unsaved-changes dialog.
  ///
  /// In en, this message translates to:
  /// **'You have {count} unsaved {changes} in {sections}. {action} discards them.'**
  String configLeaveBody(
    int count,
    String changes,
    String sections,
    String action,
  );

  /// Title of the unsaved-changes dialog.
  ///
  /// In en, this message translates to:
  /// **'Leave without saving?'**
  String get configLeaveTitle;

  /// Title of the load-failure state.
  ///
  /// In en, this message translates to:
  /// **'The configuration could not be loaded.'**
  String get configLoadFailed;

  /// Label of the loading state.
  ///
  /// In en, this message translates to:
  /// **'Loading the configuration'**
  String get configLoading;

  /// Heading and semantics label of the matrix readiness panel.
  ///
  /// In en, this message translates to:
  /// **'Matrix readiness'**
  String get configMatrixReadiness;

  /// Body of the not-saved banner.
  ///
  /// In en, this message translates to:
  /// **'This contest has no saved configuration, and its discipline can’t be chosen on this page. Create the contest again with the New contest wizard to set one.'**
  String get configNotSavedBody;

  /// Title of the not-saved banner.
  ///
  /// In en, this message translates to:
  /// **'Configuration not saved yet'**
  String get configNotSavedTitle;

  /// Note for a setting hidden and cleared by this one.
  ///
  /// In en, this message translates to:
  /// **'{label} ({saved}) is hidden and will be cleared when you save.'**
  String configNoteCleared(String label, String saved);

  /// Drop note for one dropped round.
  ///
  /// In en, this message translates to:
  /// **'Drop the worst round after round {round1}.'**
  String configNoteDropOne(String round1);

  /// Drop note for two dropped rounds.
  ///
  /// In en, this message translates to:
  /// **'Drop the worst round after round {round1}, and a second after round {round2}.'**
  String configNoteDropTwo(String round1, String round2);

  /// Note about drop rounds before the draw.
  ///
  /// In en, this message translates to:
  /// **'Checked against the rounds drawn on the Matrix page.'**
  String get configNoteDropsChecked;

  /// Note for a duration entered as minutes:seconds.
  ///
  /// In en, this message translates to:
  /// **'Entered as minutes:seconds. {display} = {seconds} s.'**
  String configNoteDuration(String display, int seconds);

  /// Example note for decimal places.
  ///
  /// In en, this message translates to:
  /// **'Example: 987.654 → {result} {mode}'**
  String configNoteExample(String result, String mode);

  /// House rule note naming the official value.
  ///
  /// In en, this message translates to:
  /// **'{label}: {official}{seconds}.'**
  String configNoteHouseRule(String label, String official, String seconds);

  /// Note about a non-droppable motor restart round.
  ///
  /// In en, this message translates to:
  /// **'A round with a motor restart can’t be dropped (Motor restart mode: Allowed, not dropped).'**
  String get configNoteMotorRestart;

  /// Drop note when no rounds are dropped.
  ///
  /// In en, this message translates to:
  /// **'No rounds are dropped.'**
  String get configNoteNoDrops;

  /// Note when the draw already assigns numbers.
  ///
  /// In en, this message translates to:
  /// **'Numbers assigned at the draw don’t change.'**
  String get configNoteNumbersFixed;

  /// Note when the change recalculates results.
  ///
  /// In en, this message translates to:
  /// **'Saving recalculates all results.'**
  String get configNoteRecalculates;

  /// Action to reset to the official value.
  ///
  /// In en, this message translates to:
  /// **'Reset to {label}'**
  String configNoteResetTo(String label);

  /// Example mode: rounded.
  ///
  /// In en, this message translates to:
  /// **'(rounded)'**
  String get configNoteRounded;

  /// Note of the saved value after a change.
  ///
  /// In en, this message translates to:
  /// **'Saved: {value}'**
  String configNoteSaved(String value);

  /// Note when team protection is off with seeded draw.
  ///
  /// In en, this message translates to:
  /// **'Not available with Seeded Man on Man. Seeded groups are formed by score, so teammates may have to fly together.'**
  String get configNoteTeamProtectionSeeded;

  /// Note about group sizes with team protection.
  ///
  /// In en, this message translates to:
  /// **'Groups per round, set on the Matrix page, must be at least the size of the largest team.'**
  String get configNoteTeamProtectionSize;

  /// Example mode: truncated.
  ///
  /// In en, this message translates to:
  /// **'(truncated)'**
  String get configNoteTruncated;

  /// Action to switch the draw mode.
  ///
  /// In en, this message translates to:
  /// **'Use Man on Man instead'**
  String get configNoteUseManOnMan;

  /// Button to open the Landings page.
  ///
  /// In en, this message translates to:
  /// **'Open Landings'**
  String get configOpenLandings;

  /// Button to open the Participants page.
  ///
  /// In en, this message translates to:
  /// **'Open Participants'**
  String get configOpenParticipants;

  /// Note under the Open Participants button.
  ///
  /// In en, this message translates to:
  /// **'Participants are edited there.'**
  String get configParticipantsEditedThere;

  /// Note when fewer than 2 scoring pilots.
  ///
  /// In en, this message translates to:
  /// **'A matrix needs at least 2 scoring pilots. This contest has {count}.'**
  String configParticipantsMinPilotsNote(int count);

  /// Label of the other participants count.
  ///
  /// In en, this message translates to:
  /// **'Other participants'**
  String get configParticipantsOther;

  /// Label of the scoring pilots count.
  ///
  /// In en, this message translates to:
  /// **'Scoring pilots'**
  String get configParticipantsScoringPilots;

  /// Label of the teams count.
  ///
  /// In en, this message translates to:
  /// **'Teams'**
  String get configParticipantsTeams;

  /// Confirm button in the save dialog.
  ///
  /// In en, this message translates to:
  /// **'Save configuration'**
  String get configSaveConfirm;

  /// Heading for matrix-affecting changes in the save dialog.
  ///
  /// In en, this message translates to:
  /// **'The drawn matrix becomes out of date'**
  String get configSaveMatrixHead;

  /// Matrix revision in the save dialog text.
  ///
  /// In en, this message translates to:
  /// **' (revision {revision})'**
  String configSaveMatrixRevision(int revision);

  /// Text for matrix-affecting changes in the save dialog.
  ///
  /// In en, this message translates to:
  /// **'{names} changed. The drawn matrix{revision} no longer matches; redraw unscored rounds on the Matrix page.'**
  String configSaveMatrixText(String names, String revision);

  /// Text for changes with no effect in the save dialog.
  ///
  /// In en, this message translates to:
  /// **'Also saving, with no effect on the matrix or results: {names}.'**
  String configSaveOtherText(String names);

  /// Title of the save-configuration confirmation dialog.
  ///
  /// In en, this message translates to:
  /// **'Save configuration?'**
  String get configSaveTitle;

  /// Message after saving configuration.
  ///
  /// In en, this message translates to:
  /// **'Configuration saved as revision {revision}.{warning}'**
  String configSavedRevision(int revision, String warning);

  /// Body of the scoring-started banner.
  ///
  /// In en, this message translates to:
  /// **'Structural settings, discipline options and the landing table are fixed. Scoring settings can still change; saving them recalculates all results.'**
  String get configScoringStartedBody;

  /// Title of the scoring-started banner.
  ///
  /// In en, this message translates to:
  /// **'Scoring has started'**
  String get configScoringStartedTitle;

  /// Detail under a locked administration.
  ///
  /// In en, this message translates to:
  /// **'The configuration, participants and matrix are read-only.'**
  String get configStateAdminLockedDetail;

  /// Detail under an unlocked administration.
  ///
  /// In en, this message translates to:
  /// **'The contest can be administered.'**
  String get configStateAdminUnlockedDetail;

  /// Detail under Closed scoring access.
  ///
  /// In en, this message translates to:
  /// **'Participants can’t submit scores.'**
  String get configStateScoringClosedDetail;

  /// Detail under Open scoring access.
  ///
  /// In en, this message translates to:
  /// **'Participants can submit scores.'**
  String get configStateScoringOpenDetail;

  /// Chip on the participants section: the list is a summary.
  ///
  /// In en, this message translates to:
  /// **'Summary only'**
  String get configSummaryOnly;

  /// Link from the read-only list of round tasks to the Matrix page.
  ///
  /// In en, this message translates to:
  /// **'Change on the Matrix page'**
  String get configTasksChange;

  /// Help under the heading of the read-only list of round tasks on the configuration page.
  ///
  /// In en, this message translates to:
  /// **'Each round is flown for one task. Tasks are chosen on the Matrix page.'**
  String get configTasksHelp;

  /// Shown when an F3K contest has no round tasks at all, on the configuration page and as a setup checklist row.
  ///
  /// In en, this message translates to:
  /// **'No tasks chosen yet'**
  String get configTasksNone;

  /// Heading of the read-only list of round tasks on the configuration page (F3K).
  ///
  /// In en, this message translates to:
  /// **'Round tasks'**
  String get configTasksTitle;

  /// Body when another device saved a revision.
  ///
  /// In en, this message translates to:
  /// **'Revision {revision} was saved from another device. This page now shows the latest version. Your unsaved changes are kept; check them before saving again.'**
  String configUpdatedRevision(int revision);

  /// Body when the contest has no saved configuration.
  ///
  /// In en, this message translates to:
  /// **'This contest was changed from another device. This page now shows the latest version. Your unsaved changes are kept.'**
  String get configUpdatedText;

  /// Title of the other-device-updated dialog.
  ///
  /// In en, this message translates to:
  /// **'Configuration updated'**
  String get configUpdatedTitle;

  /// Start and end dates of a contest that spans days.
  ///
  /// In en, this message translates to:
  /// **'{start} to {end}'**
  String contestDateRange(String start, String end);

  /// Number of contests beside the list heading.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 contest} other{{count} contests}}'**
  String contestListCount(int count);

  /// Heading of the contest list.
  ///
  /// In en, this message translates to:
  /// **'Contests'**
  String get contestListHeading;

  /// Title of the add-participant dialog after the draw.
  ///
  /// In en, this message translates to:
  /// **'Add after the draw?'**
  String get contestParticipantsAddAfterDrawTitle;

  /// Add-participant dialog body.
  ///
  /// In en, this message translates to:
  /// **'{name} will be added to the contest{asRole}.'**
  String contestParticipantsAddBody(String name, String asRole);

  /// Add-participant dialog body after the draw.
  ///
  /// In en, this message translates to:
  /// **'The draw has already been made. {name} will be added to the contest. Place them in a group from the Matrix page. A redraw is also possible.'**
  String contestParticipantsAddBodyLate(String name);

  /// Confirm button in the add-participant dialog.
  ///
  /// In en, this message translates to:
  /// **'Add participant'**
  String get contestParticipantsAddConfirm;

  /// Banner text after a failed add.
  ///
  /// In en, this message translates to:
  /// **'{failure} Nothing was added. Trying again won’t add them twice.'**
  String contestParticipantsAddFailedRetry(String failure);

  /// Banner text when the add needs room in the groups.
  ///
  /// In en, this message translates to:
  /// **'{failure} Nothing was added. Add them again once the groups are changed.'**
  String contestParticipantsAddFailedRoom(String failure);

  /// Banner title after a failed add.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t add {name}'**
  String contestParticipantsAddFailedTitle(String name);

  /// Label of the role dropdown in the add-participant dialog.
  ///
  /// In en, this message translates to:
  /// **'Role'**
  String get contestParticipantsAddRoleLabel;

  /// Title of the add-participant dialog.
  ///
  /// In en, this message translates to:
  /// **'Add {name}?'**
  String contestParticipantsAddTitle(String name);

  /// Note that role changes are made in the Configuration page.
  ///
  /// In en, this message translates to:
  /// **'Change in Configuration.'**
  String get contestParticipantsChangeInConfiguration;

  /// First sentence of the role-change confirmation dialog.
  ///
  /// In en, this message translates to:
  /// **'{roleName} is a non-flying role, so {name} {verb} no score rows{classCleared}.'**
  String contestParticipantsChangeRoleBody(
    String roleName,
    String name,
    String verb,
    String classCleared,
  );

  /// Confirm button in the role-change confirmation dialog.
  ///
  /// In en, this message translates to:
  /// **'Change role'**
  String get contestParticipantsChangeRoleConfirm;

  /// Note when the pilot has places in the draw.
  ///
  /// In en, this message translates to:
  /// **'Their places in the draw are removed when you save, and the draw will need redoing.'**
  String get contestParticipantsChangeRoleDrawNote;

  /// Title of the role-change confirmation dialog.
  ///
  /// In en, this message translates to:
  /// **'Change {name} to {roleName}?'**
  String contestParticipantsChangeRoleTitle(String name, String roleName);

  /// Final sentence of the role-change confirmation dialog.
  ///
  /// In en, this message translates to:
  /// **'You can still undo this before you save.'**
  String get contestParticipantsChangeRoleUndoNote;

  /// Suffix of the count line for non-flying participants.
  ///
  /// In en, this message translates to:
  /// **', {count} non-flying'**
  String contestParticipantsCountNonFlying(int count);

  /// Count line when the contest has no participants.
  ///
  /// In en, this message translates to:
  /// **'No participants'**
  String get contestParticipantsCountNone;

  /// Count line of pilots and non-flying participants.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 pilot} other{{count} pilots}}{nonFlying}'**
  String contestParticipantsCountPilots(int count, String nonFlying);

  /// Button to dismiss a banner.
  ///
  /// In en, this message translates to:
  /// **'Dismiss'**
  String get contestParticipantsDismiss;

  /// Save bar note under unsaved changes.
  ///
  /// In en, this message translates to:
  /// **'Each participant saves on its own.'**
  String get contestParticipantsEachSaves;

  /// Banner when exactly 2 scoring pilots.
  ///
  /// In en, this message translates to:
  /// **'With fewer than 3 pilots, use 1 group per round.'**
  String get contestParticipantsFewPilots;

  /// Save bar title when rows are invalid.
  ///
  /// In en, this message translates to:
  /// **'Fix {count, plural, =1{1 row} other{{count} rows}} before saving.'**
  String contestParticipantsFixRows(int count);

  /// Banner text when administration is locked.
  ///
  /// In en, this message translates to:
  /// **'Role, class and team feed the matrix, so they’re off while locked. Adding and removing people are off too.'**
  String get contestParticipantsLockedText;

  /// Banner title when administration is locked.
  ///
  /// In en, this message translates to:
  /// **'Administration is locked. Unlock to change.'**
  String get contestParticipantsLockedTitle;

  /// Banner when fewer than 2 scoring pilots.
  ///
  /// In en, this message translates to:
  /// **'Add at least 2 scoring pilots before the draw.'**
  String get contestParticipantsMinPilots;

  /// Banner line for a pilot without a class.
  ///
  /// In en, this message translates to:
  /// **'{name}: enter a class'**
  String contestParticipantsMissingClass(String name);

  /// Banner text for pilots without a class.
  ///
  /// In en, this message translates to:
  /// **'Results are grouped by class. This does not stop you saving, drawing or scoring.'**
  String get contestParticipantsMissingClassText;

  /// Banner title for pilots without a class.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 participant has} other{{count} participants have}} no class'**
  String contestParticipantsMissingClassTitle(int count);

  /// Save bar title when nothing is changed.
  ///
  /// In en, this message translates to:
  /// **'No changes to save.'**
  String get contestParticipantsNoChanges;

  /// Banner title when a pilot is not in every round.
  ///
  /// In en, this message translates to:
  /// **'{name} is not in every round'**
  String contestParticipantsNotPlacedEverywhere(String name);

  /// Banner title when a removal was refused.
  ///
  /// In en, this message translates to:
  /// **'Not removed'**
  String get contestParticipantsNotRemoved;

  /// Button to open the Matrix page.
  ///
  /// In en, this message translates to:
  /// **'Open Matrix'**
  String get contestParticipantsOpenMatrix;

  /// Button to open the Scoring page.
  ///
  /// In en, this message translates to:
  /// **'Open Scoring'**
  String get contestParticipantsOpenScoring;

  /// Name of the classes participant option.
  ///
  /// In en, this message translates to:
  /// **'classes'**
  String get contestParticipantsOptionClasses;

  /// Name of the pilot models participant option.
  ///
  /// In en, this message translates to:
  /// **'pilot models'**
  String get contestParticipantsOptionPilotModels;

  /// Name of the pilot numbers participant option.
  ///
  /// In en, this message translates to:
  /// **'pilot numbers'**
  String get contestParticipantsOptionPilotNumbers;

  /// Name of the roles participant option.
  ///
  /// In en, this message translates to:
  /// **'roles'**
  String get contestParticipantsOptionRoles;

  /// Name of the teams participant option.
  ///
  /// In en, this message translates to:
  /// **'teams'**
  String get contestParticipantsOptionTeams;

  /// Options line when no participant option is on.
  ///
  /// In en, this message translates to:
  /// **'No participant options are on.'**
  String get contestParticipantsOptionsNone;

  /// Options line naming the participant options that are on.
  ///
  /// In en, this message translates to:
  /// **'{options} {verb} on.'**
  String contestParticipantsOptionsOn(String options, String verb);

  /// Banner title when a removal was partial.
  ///
  /// In en, this message translates to:
  /// **'{removed} of {total} removed'**
  String contestParticipantsPartialRemoved(int removed, int total);

  /// Button to place unplaced pilots in all rounds.
  ///
  /// In en, this message translates to:
  /// **'Place in all rounds'**
  String get contestParticipantsPlaceAllRounds;

  /// Note when a pilot is not in every round.
  ///
  /// In en, this message translates to:
  /// **'Place them in those rounds from the Matrix page.'**
  String get contestParticipantsPlaceFromMatrix;

  /// Banner title when a pilot is placed in every round.
  ///
  /// In en, this message translates to:
  /// **'{name} is in every round'**
  String contestParticipantsPlacedEverywhere(String name);

  /// Line naming the rounds a pilot was placed in.
  ///
  /// In en, this message translates to:
  /// **'{name} was added to the last group that could take them in {count} {roundWord}.'**
  String contestParticipantsPlacedInRounds(
    String name,
    int count,
    String roundWord,
  );

  /// Banner when the contest is read-only.
  ///
  /// In en, this message translates to:
  /// **'This contest is completed. Participants can’t be changed.'**
  String get contestParticipantsReadOnlyText;

  /// Banner text after a change in a running contest.
  ///
  /// In en, this message translates to:
  /// **'{names} changed. All results will be recalculated.'**
  String contestParticipantsRecalculatedText(String names);

  /// Banner title after a change in a running contest.
  ///
  /// In en, this message translates to:
  /// **'Results are recalculated'**
  String get contestParticipantsRecalculatedTitle;

  /// Button to redo the draw.
  ///
  /// In en, this message translates to:
  /// **'Redo the draw'**
  String get contestParticipantsRedoDraw;

  /// Banner text when people left the draw.
  ///
  /// In en, this message translates to:
  /// **'{names} {wasWere} in the draw and {hasHave} no scores, so their places were removed from it. The groups are not balanced for the pilots who are left until the matrix is drawn again.'**
  String contestParticipantsRedoDrawText(
    String names,
    String wasWere,
    String hasHave,
  );

  /// Banner title when people left the draw.
  ///
  /// In en, this message translates to:
  /// **'The draw needs redoing'**
  String get contestParticipantsRedoDrawTitle;

  /// Body of the redraw-offer dialog.
  ///
  /// In en, this message translates to:
  /// **'No scores have been entered, so the matrix can be drawn again to include {name} fairly. Or keep the matrix as it is: {name} is then added to the last group of every round, within the contest’s group sizes and team protection.'**
  String contestParticipantsRedrawBody(String name);

  /// Button to redraw the matrix in the redraw-offer dialog.
  ///
  /// In en, this message translates to:
  /// **'Redraw'**
  String get contestParticipantsRedrawDo;

  /// Button to keep the matrix in the redraw-offer dialog.
  ///
  /// In en, this message translates to:
  /// **'Keep the matrix'**
  String get contestParticipantsRedrawKeep;

  /// Title of the redraw-offer dialog.
  ///
  /// In en, this message translates to:
  /// **'Redraw the matrix with {name}?'**
  String contestParticipantsRedrawTitle(String name);

  /// Link in the save bar to refresh a stale row.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get contestParticipantsRefresh;

  /// Line for a participant that was not removed.
  ///
  /// In en, this message translates to:
  /// **'{name} wasn’t: {reason}'**
  String contestParticipantsRefused(String name, String reason);

  /// Body of the remove confirmation dialog.
  ///
  /// In en, this message translates to:
  /// **'This removes them from {contestName} only. Their saved profiles stay, and you can add them again later.'**
  String contestParticipantsRemoveBody(String contestName);

  /// Confirm button in the remove confirmation dialog.
  ///
  /// In en, this message translates to:
  /// **'Remove {count}'**
  String contestParticipantsRemoveButton(int count);

  /// Note about draw places in the remove confirmation dialog.
  ///
  /// In en, this message translates to:
  /// **'{names} {verb} in the draw. Their places in it are removed too, and the draw will need redoing.'**
  String contestParticipantsRemoveInDraw(String names, String verb);

  /// Title of the remove confirmation dialog.
  ///
  /// In en, this message translates to:
  /// **'Remove {count, plural, =1{1 person} other{{count} people}} from this contest?'**
  String contestParticipantsRemoveTitle(int count);

  /// Line naming the participants removed.
  ///
  /// In en, this message translates to:
  /// **'{names} {verb} removed from this contest.'**
  String contestParticipantsRemovedFrom(String names, String verb);

  /// Note about retiring a pilot with scores.
  ///
  /// In en, this message translates to:
  /// **'To take a pilot with scores out of the results, retire them in Scoring.'**
  String get contestParticipantsRetireNote;

  /// One round named in a list.
  ///
  /// In en, this message translates to:
  /// **'Round {number}'**
  String contestParticipantsRound(String number);

  /// Line for a skipped round.
  ///
  /// In en, this message translates to:
  /// **'Round {round}: {reason}.'**
  String contestParticipantsRoundReason(int round, String reason);

  /// Several rounds named in a list.
  ///
  /// In en, this message translates to:
  /// **'Rounds {numbers}'**
  String contestParticipantsRounds(String numbers);

  /// Save bar note while saving.
  ///
  /// In en, this message translates to:
  /// **'Rows are locked until it finishes.'**
  String get contestParticipantsRowsLocked;

  /// Save button in the save bar.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get contestParticipantsSaveChanges;

  /// Button to discard unsaved rows in the save bar.
  ///
  /// In en, this message translates to:
  /// **'Discard changes'**
  String get contestParticipantsSaveDiscard;

  /// Summary of a save that left rows unsaved.
  ///
  /// In en, this message translates to:
  /// **'{saved} saved. {failed} not saved. Their typed values are kept.'**
  String contestParticipantsSavedSummary(int saved, int failed);

  /// Semantics label of the progress bar while saving.
  ///
  /// In en, this message translates to:
  /// **'Saving participants'**
  String get contestParticipantsSavingProgress;

  /// Save bar title while saving.
  ///
  /// In en, this message translates to:
  /// **'Saving {count, plural, =1{1 participant} other{{count} participants}}…'**
  String contestParticipantsSavingRows(int count);

  /// Save button label while saving.
  ///
  /// In en, this message translates to:
  /// **'Saving…'**
  String get contestParticipantsSavingShort;

  /// Link in the save bar to an invalid row.
  ///
  /// In en, this message translates to:
  /// **'Show row'**
  String get contestParticipantsShowRow;

  /// Save bar title when a row is stale.
  ///
  /// In en, this message translates to:
  /// **'Someone changed this participant. Refresh to continue.'**
  String get contestParticipantsStaleTitle;

  /// Button to retry a failed add.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get contestParticipantsTryAgain;

  /// Button to unlock administration.
  ///
  /// In en, this message translates to:
  /// **'Unlock'**
  String get contestParticipantsUnlock;

  /// Banner text for unplaced pilots.
  ///
  /// In en, this message translates to:
  /// **'Put them in the last group of every round, or place them from the Matrix page. A redraw is also possible.'**
  String get contestParticipantsUnplacedText;

  /// Banner title for unplaced pilots.
  ///
  /// In en, this message translates to:
  /// **'{names} {isnt} placed yet'**
  String contestParticipantsUnplacedTitle(String names, String isnt);

  /// Save bar title with unsaved changes.
  ///
  /// In en, this message translates to:
  /// **'Unsaved changes to {count, plural, =1{1 participant} other{{count} participants}}'**
  String contestParticipantsUnsavedChanges(int count);

  /// Line about rounds that were already scored.
  ///
  /// In en, this message translates to:
  /// **'{rounds} {wasWere} already scored, so they got a zero {where}. Correct the scores in Scoring if needed.'**
  String contestParticipantsZeroedRounds(
    String rounds,
    String wasWere,
    String where,
  );

  /// Shown on the main page when there are no contests.
  ///
  /// In en, this message translates to:
  /// **'No contests yet.'**
  String get contestsEmpty;

  /// Title of the error shown when the contest list fails to load.
  ///
  /// In en, this message translates to:
  /// **'Contests could not be loaded.'**
  String get contestsLoadFailed;

  /// Accessible name of the loading indicator on the main page.
  ///
  /// In en, this message translates to:
  /// **'Loading contests'**
  String get contestsLoading;

  /// Button that returns to the New Contest wizard while a draft is underway.
  ///
  /// In en, this message translates to:
  /// **'Continue configuration'**
  String get continueConfigurationLabel;

  /// Button that opens the New Contest wizard before a draft exists.
  ///
  /// In en, this message translates to:
  /// **'Create contest'**
  String get createContestLabel;

  /// Body of the request delisting dialog.
  ///
  /// In en, this message translates to:
  /// **'Delisting removes the publication from public view. A system administrator approves or denies the request, and you can withdraw it while it is pending. Nothing in the contest becomes read-only while a request is pending.'**
  String get delistDialogBody;

  /// Confirm button of the request delisting dialog.
  ///
  /// In en, this message translates to:
  /// **'Request delisting'**
  String get delistDialogConfirm;

  /// Label of the optional reason field in the request delisting dialog.
  ///
  /// In en, this message translates to:
  /// **'Reason (optional)'**
  String get delistDialogReasonLabel;

  /// Title of the confirmation dialog for requesting delisting.
  ///
  /// In en, this message translates to:
  /// **'Request delisting?'**
  String get delistDialogTitle;

  /// Message when copying a pilot from the directory into the director's list failed.
  ///
  /// In en, this message translates to:
  /// **'Could not add {name} from the directory. Try again.'**
  String directoryCopyFailed(String name);

  /// Declining the directory update.
  ///
  /// In en, this message translates to:
  /// **'Keep my details'**
  String get directoryKeepMyDetails;

  /// Notice for a listed entry.
  ///
  /// In en, this message translates to:
  /// **'{name} is listed in the pilot directory'**
  String directoryListedNotice(String name);

  /// Banner title.
  ///
  /// In en, this message translates to:
  /// **'Newer details in the pilot directory'**
  String get directoryUpdateBannerTitle;

  /// Notice for newer details.
  ///
  /// In en, this message translates to:
  /// **'{name} has newer details in the pilot directory'**
  String directoryUpdateNotice(String name);

  /// The one tap that adopts the pilot's details from the directory entry.
  ///
  /// In en, this message translates to:
  /// **'Use pilot\'s details'**
  String get directoryUsePilotDetails;

  /// The one tap naming a participant.
  ///
  /// In en, this message translates to:
  /// **'Use {name}\'s details'**
  String directoryUsePilotDetailsOf(String name);

  /// Confirm cancelling an unfinished entry and discarding the score.
  ///
  /// In en, this message translates to:
  /// **'Cancel entry and discard'**
  String get discardRecoveryConfirm;

  /// Shown when a discard recovery cannot be queued.
  ///
  /// In en, this message translates to:
  /// **'The discard could not be requested. Refresh and try again.'**
  String get discardRecoveryFailed;

  /// Explain cancelling an unfinished score entry before discarding.
  ///
  /// In en, this message translates to:
  /// **'An unfinished score entry is preventing this score from being discarded. Cancel that entry and discard the score? If the rest of the entry arrives later, it will be recorded as a conflict.'**
  String get discardRecoveryMessage;

  /// Confirmation after a discard recovery is queued.
  ///
  /// In en, this message translates to:
  /// **'Discard request queued.'**
  String get discardRecoveryQueued;

  /// Title when an unfinished score entry prevents a discard.
  ///
  /// In en, this message translates to:
  /// **'Unfinished score entry'**
  String get discardRecoveryTitle;

  /// Explain why a late score entry cannot replace a discarded score in conflict review.
  ///
  /// In en, this message translates to:
  /// **'This entry arrived after the score was discarded. Keep the accepted state to preserve the discard. If a score is needed, enter it on the scoring page.'**
  String get discardedScoreWriteExplanation;

  /// Button that stops a running matrix draw.
  ///
  /// In en, this message translates to:
  /// **'Cancel draw'**
  String get drawCancelButton;

  /// Shown beside the Cancel button when stopping a matrix draw failed several times in a row.
  ///
  /// In en, this message translates to:
  /// **'Cancel could not reach the server. The draw is still running. Try Cancel again.'**
  String get drawCancelFailed;

  /// Snackbar shown after a matrix draw was cancelled.
  ///
  /// In en, this message translates to:
  /// **'Draw cancelled. Nothing was changed.'**
  String get drawCancelled;

  /// Label of the cancel button after it was pressed, until the draw stopped.
  ///
  /// In en, this message translates to:
  /// **'Cancelling…'**
  String get drawCancelling;

  /// Progress line under the Draw matrix button while a draw runs, with the percent done and which seed is being improved.
  ///
  /// In en, this message translates to:
  /// **'Drawing the matrix: {percent}% (seed {seed} of {seedCount})'**
  String drawProgress(int percent, int seed, int seedCount);

  /// Progress line shown before the server has reported any progress of a draw.
  ///
  /// In en, this message translates to:
  /// **'Starting the draw…'**
  String get drawProgressStarting;

  /// Hint beside the progress of a running draw.
  ///
  /// In en, this message translates to:
  /// **'You can cancel the draw. Nothing changes until it finishes.'**
  String get drawRunningNote;

  /// Action on the directory-unavailable note that retries the remote match.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get editorDirectoryRetry;

  /// Title of the directory-unavailable note in the participant editor.
  ///
  /// In en, this message translates to:
  /// **'Remote matching is unavailable right now'**
  String get editorDirectoryUnavailable;

  /// Body of the directory-unavailable note in the participant editor.
  ///
  /// In en, this message translates to:
  /// **'Only your local profiles were checked. Saving is not affected.'**
  String get editorDirectoryUnavailableBody;

  /// Button on the contest detail pane that exports the contest to a file.
  ///
  /// In en, this message translates to:
  /// **'Export…'**
  String get exportContestButton;

  /// Explains what the export dialog saves.
  ///
  /// In en, this message translates to:
  /// **'Saves the whole contest to a .rcsoar file, for support or as a backup. Nothing is sent anywhere.'**
  String get exportDialogDescription;

  /// Title of the export dialog, with the name of the contest.
  ///
  /// In en, this message translates to:
  /// **'Export {name}'**
  String exportDialogTitle(String name);

  /// Snackbar shown when exporting failed and no reason is available.
  ///
  /// In en, this message translates to:
  /// **'The contest could not be exported.'**
  String get exportFailed;

  /// Snackbar shown when exporting failed, with the reason.
  ///
  /// In en, this message translates to:
  /// **'The contest could not be exported. {reason}'**
  String exportFailedWithReason(String reason);

  /// Snackbar shown when the chosen file dialog or file system failed, with the reason.
  ///
  /// In en, this message translates to:
  /// **'The contest could not be saved to a file. {reason}'**
  String exportFileSaveFailed(String reason);

  /// Explains that an export for support is not redacted and carries the app log.
  ///
  /// In en, this message translates to:
  /// **'For finding a problem. The file keeps email addresses and all other contest data and includes the app log and details of this installation.'**
  String get exportForSupportSubtitle;

  /// Checkbox that exports the contest together with the app log, for the developers to debug a problem.
  ///
  /// In en, this message translates to:
  /// **'Export for support'**
  String get exportForSupportTitle;

  /// Warning in the export dialog that the file is not encrypted.
  ///
  /// In en, this message translates to:
  /// **'The file is not encrypted. Anyone who has it can read the contest. Send it only to people you trust.'**
  String get exportNotice;

  /// Explains the effect of the redaction checkbox.
  ///
  /// In en, this message translates to:
  /// **'Turn this off for a full backup. Names, clubs and scores are kept either way.'**
  String get exportRedactionSubtitle;

  /// Checkbox that removes email addresses from the exported file.
  ///
  /// In en, this message translates to:
  /// **'Remove email addresses'**
  String get exportRedactionTitle;

  /// Button that exports the contest and saves it to a file.
  ///
  /// In en, this message translates to:
  /// **'Save file…'**
  String get exportSaveButton;

  /// Snackbar shown after the contest file was saved, with the file name.
  ///
  /// In en, this message translates to:
  /// **'Saved {name}'**
  String exportSaved(String name);

  /// What F3K task A asks of a pilot. Written for pilots, helpers and spectators: no "you" or "the pilot".
  ///
  /// In en, this message translates to:
  /// **'Any number of launches in {time}. Only the last attempt counts, up to 5:00. Each new launch cancels the time before it.'**
  String f3kTaskDescriptionA(String time);

  /// What F3K task B asks of a pilot. Written for pilots, helpers and spectators: no "you" or "the pilot".
  ///
  /// In en, this message translates to:
  /// **'Any number of launches in {time}. Only the last two attempts count, up to {max} each.'**
  String f3kTaskDescriptionB(String time, String max);

  /// What F3K task C asks of a pilot. Written for pilots, helpers and spectators: no "you" or "the pilot".
  ///
  /// In en, this message translates to:
  /// **'The whole group launches together, {launches} times. Each launch must be within 3 seconds after the signal starts; an early or late launch scores zero. Every attempt counts, up to 3:00.'**
  String f3kTaskDescriptionC(String launches);

  /// What F3K task D asks of a pilot. Written for pilots, helpers and spectators: no "you" or "the pilot".
  ///
  /// In en, this message translates to:
  /// **'Two launches in 10:00. Both attempts count, up to 5:00 each.'**
  String get f3kTaskDescriptionD;

  /// What F3K task E asks of a pilot. Written for pilots, helpers and spectators: no "you" or "the pilot".
  ///
  /// In en, this message translates to:
  /// **'Call a target time before launching. Reaching it scores the target time, and the next target can be called; a missed target must be tried again and cannot be changed. Up to three targets count in {time}. The last call may be \"end of working time\": one launch only, which scores the time flown if the model is still flying at the end.'**
  String f3kTaskDescriptionE(String time);

  /// What F3K task F asks of a pilot. Written for pilots, helpers and spectators: no "you" or "the pilot".
  ///
  /// In en, this message translates to:
  /// **'Up to six launches in 10:00. The three longest attempts count, up to 3:00 each.'**
  String get f3kTaskDescriptionF;

  /// What F3K task G asks of a pilot. Written for pilots, helpers and spectators: no "you" or "the pilot".
  ///
  /// In en, this message translates to:
  /// **'Any number of launches in 10:00. The five longest attempts count, up to 2:00 each.'**
  String get f3kTaskDescriptionG;

  /// What F3K task H asks of a pilot. Written for pilots, helpers and spectators: no "you" or "the pilot".
  ///
  /// In en, this message translates to:
  /// **'Any number of launches in 10:00, in any order. The four longest attempts count: the longest up to 4:00, the next up to 3:00, then 2:00 and 1:00.'**
  String get f3kTaskDescriptionH;

  /// What F3K task I asks of a pilot. Written for pilots, helpers and spectators: no "you" or "the pilot".
  ///
  /// In en, this message translates to:
  /// **'Any number of launches in 10:00. The three longest attempts count, up to 3:20 each.'**
  String get f3kTaskDescriptionI;

  /// What F3K task J asks of a pilot. Written for pilots, helpers and spectators: no "you" or "the pilot".
  ///
  /// In en, this message translates to:
  /// **'Any number of launches in 10:00. Only the last three attempts count, up to 3:00 each.'**
  String get f3kTaskDescriptionJ;

  /// What F3K task K asks of a pilot. Written for pilots, helpers and spectators: no "you" or "the pilot".
  ///
  /// In en, this message translates to:
  /// **'Five launches in 10:00, with targets of 1:00, 1:30, 2:00, 2:30 and 3:00 in that order. Each attempt scores the time flown, up to its target. The target does not have to be reached.'**
  String get f3kTaskDescriptionK;

  /// What F3K task L asks of a pilot. Written for pilots, helpers and spectators: no "you" or "the pilot".
  ///
  /// In en, this message translates to:
  /// **'One launch in {time}. It counts up to {max}.'**
  String f3kTaskDescriptionL(String time, String max);

  /// What F3K task M asks of a pilot. Written for pilots, helpers and spectators: no "you" or "the pilot".
  ///
  /// In en, this message translates to:
  /// **'Three launches in 15:00, with targets of 3:00, 5:00 and 7:00 in that order. Each attempt scores the time flown, up to its target. The target does not have to be reached.'**
  String get f3kTaskDescriptionM;

  /// What F3K task N asks of a pilot. Written for pilots, helpers and spectators: no "you" or "the pilot".
  ///
  /// In en, this message translates to:
  /// **'Any number of launches in 10:00. Only the longest attempt counts, up to 9:59.'**
  String get f3kTaskDescriptionN;

  /// Name of F3K task A. The letter is added by the app.
  ///
  /// In en, this message translates to:
  /// **'Last flight'**
  String get f3kTaskNameA;

  /// Name of F3K task B. The letter is added by the app.
  ///
  /// In en, this message translates to:
  /// **'Last two flights'**
  String get f3kTaskNameB;

  /// Name of F3K task C. The letter is added by the app.
  ///
  /// In en, this message translates to:
  /// **'All up, last down'**
  String get f3kTaskNameC;

  /// Name of F3K task D. The letter is added by the app.
  ///
  /// In en, this message translates to:
  /// **'Two flights'**
  String get f3kTaskNameD;

  /// Name of F3K task E. The letter is added by the app.
  ///
  /// In en, this message translates to:
  /// **'Poker'**
  String get f3kTaskNameE;

  /// Name of F3K task F. The letter is added by the app.
  ///
  /// In en, this message translates to:
  /// **'Three longest of six'**
  String get f3kTaskNameF;

  /// Name of F3K task G. The letter is added by the app.
  ///
  /// In en, this message translates to:
  /// **'Five longest flights'**
  String get f3kTaskNameG;

  /// Name of F3K task H. The letter is added by the app.
  ///
  /// In en, this message translates to:
  /// **'One, two, three, four'**
  String get f3kTaskNameH;

  /// Name of F3K task I. The letter is added by the app.
  ///
  /// In en, this message translates to:
  /// **'Three longest flights'**
  String get f3kTaskNameI;

  /// Name of F3K task J. The letter is added by the app.
  ///
  /// In en, this message translates to:
  /// **'Last three flights'**
  String get f3kTaskNameJ;

  /// Name of F3K task K. The letter is added by the app.
  ///
  /// In en, this message translates to:
  /// **'Big Ladder'**
  String get f3kTaskNameK;

  /// Name of F3K task L. The letter is added by the app.
  ///
  /// In en, this message translates to:
  /// **'One flight'**
  String get f3kTaskNameL;

  /// Name of F3K task M. The letter is added by the app.
  ///
  /// In en, this message translates to:
  /// **'Huge Ladder'**
  String get f3kTaskNameM;

  /// Name of F3K task N. The letter is added by the app.
  ///
  /// In en, this message translates to:
  /// **'Best flight'**
  String get f3kTaskNameN;

  /// Shown when a contest file could not be saved or opened and no system error message is available.
  ///
  /// In en, this message translates to:
  /// **'Choose another place and try again.'**
  String get fileOperationRetryHint;

  /// Button on the contests page that imports a contest file.
  ///
  /// In en, this message translates to:
  /// **'Import contest…'**
  String get importButton;

  /// Button that imports the contest in the chosen mode.
  ///
  /// In en, this message translates to:
  /// **'Import'**
  String get importConfirmButton;

  /// Title of the import dialog, with the name of the contest in the file.
  ///
  /// In en, this message translates to:
  /// **'Import {name}'**
  String importDialogTitle(String name);

  /// Snackbar shown after a contest was imported as an editable copy.
  ///
  /// In en, this message translates to:
  /// **'Imported as an editable copy.'**
  String get importDoneEditable;

  /// Snackbar shown after a contest was imported as an inspection copy.
  ///
  /// In en, this message translates to:
  /// **'Imported as a local copy. It is not synced.'**
  String get importDoneInspection;

  /// Snackbar shown when the import was refused, with the reason.
  ///
  /// In en, this message translates to:
  /// **'The contest was not imported. {reason}'**
  String importFailed(String reason);

  /// Snackbar shown when the file is not a contest file, with its name and the reason.
  ///
  /// In en, this message translates to:
  /// **'{name} cannot be imported. {reason}'**
  String importFileRefused(String name, String reason);

  /// Explains the editable import mode.
  ///
  /// In en, this message translates to:
  /// **'Owned by the account in use, like a contest made here. The original installation may still run the contest until it is moved here, and sync can be refused until then.'**
  String get importModeEditableNotice;

  /// Import mode that owns the contest in the account in use.
  ///
  /// In en, this message translates to:
  /// **'Import as an editable copy'**
  String get importModeEditableTitle;

  /// Explains the inspection import mode.
  ///
  /// In en, this message translates to:
  /// **'Kept on this computer only. Nothing you do with it is sent to the service, whoever is signed in.'**
  String get importModeInspectionNotice;

  /// Import mode that keeps a contest on this computer only.
  ///
  /// In en, this message translates to:
  /// **'Open as a local copy for inspection'**
  String get importModeInspectionTitle;

  /// Snackbar shown when the chosen file could not be opened, with the reason.
  ///
  /// In en, this message translates to:
  /// **'The file could not be opened. {reason}'**
  String importOpenFailed(String reason);

  /// Import dialog summary of the file, exported on the given date with no source, with contact details kept.
  ///
  /// In en, this message translates to:
  /// **'Exported {exportedAt}. {participants, plural, one{1 participant} other{{participants} participants}}, {rounds, plural, one{1 round} other{{rounds} rounds}}, {scores, plural, one{1 score} other{{scores} scores}}. Email addresses are included.'**
  String importPreviewIncluded(
    String exportedAt,
    num participants,
    num rounds,
    num scores,
  );

  /// Import dialog summary of the file, exported on the given date by the given source, with contact details kept.
  ///
  /// In en, this message translates to:
  /// **'Exported {exportedAt} from {source}. {participants, plural, one{1 participant} other{{participants} participants}}, {rounds, plural, one{1 round} other{{rounds} rounds}}, {scores, plural, one{1 score} other{{scores} scores}}. Email addresses are included.'**
  String importPreviewIncludedFromSource(
    String exportedAt,
    String source,
    num participants,
    num rounds,
    num scores,
  );

  /// Import dialog summary of the file, exported on the given date with no source, with contact details removed.
  ///
  /// In en, this message translates to:
  /// **'Exported {exportedAt}. {participants, plural, one{1 participant} other{{participants} participants}}, {rounds, plural, one{1 round} other{{rounds} rounds}}, {scores, plural, one{1 score} other{{scores} scores}}. Email addresses were removed.'**
  String importPreviewRedacted(
    String exportedAt,
    num participants,
    num rounds,
    num scores,
  );

  /// Import dialog summary of the file, exported on the given date by the given source, with contact details removed.
  ///
  /// In en, this message translates to:
  /// **'Exported {exportedAt} from {source}. {participants, plural, one{1 participant} other{{participants} participants}}, {rounds, plural, one{1 round} other{{rounds} rounds}}, {scores, plural, one{1 score} other{{scores} scores}}. Email addresses were removed.'**
  String importPreviewRedactedFromSource(
    String exportedAt,
    String source,
    num participants,
    num rounds,
    num scores,
  );

  /// An adjustment listed in the summary.
  ///
  /// In en, this message translates to:
  /// **'Pilot classes are not imported, because classes are turned off in the competition.'**
  String get importWizardAdjustClasses;

  /// An adjustment listed in the summary.
  ///
  /// In en, this message translates to:
  /// **'A dropped-round setting is not a usable round number and is ignored.'**
  String get importWizardAdjustDropInvalid;

  /// An adjustment listed in the summary.
  ///
  /// In en, this message translates to:
  /// **'Only the first two dropped-round settings are kept.'**
  String get importWizardAdjustDrops;

  /// An adjustment listed in the summary.
  ///
  /// In en, this message translates to:
  /// **'Lanes are assigned at random, because Soar Score has no lane count.'**
  String get importWizardAdjustLanes;

  /// An adjustment listed in the summary.
  ///
  /// In en, this message translates to:
  /// **'GliderScore’s score lock is not imported.'**
  String get importWizardAdjustLock;

  /// An adjustment listed in the summary.
  ///
  /// In en, this message translates to:
  /// **'Model names are not imported, because models are turned off in the competition.'**
  String get importWizardAdjustModels;

  /// An adjustment listed in the summary.
  ///
  /// In en, this message translates to:
  /// **'The motor restart rule is not set in the file, so the default is used.'**
  String get importWizardAdjustMotorRestart;

  /// An adjustment listed in the summary.
  ///
  /// In en, this message translates to:
  /// **'The competition has no name, so a placeholder is used.'**
  String get importWizardAdjustName;

  /// An adjustment listed in the summary.
  ///
  /// In en, this message translates to:
  /// **'Leaving single pilots out of the team score is not supported and is not imported.'**
  String get importWizardAdjustOmitTeam;

  /// An adjustment listed in the summary; names an internal code.
  ///
  /// In en, this message translates to:
  /// **'Another setting was adjusted ({setting}).'**
  String importWizardAdjustOther(String setting);

  /// An adjustment listed in the summary; names the GliderScore setting.
  ///
  /// In en, this message translates to:
  /// **'A setting is outside what Soar Score allows, so the default is used ({setting}).'**
  String importWizardAdjustOutOfRange(String setting);

  /// An adjustment listed in the summary.
  ///
  /// In en, this message translates to:
  /// **'Its link to a preliminary competition is not imported.'**
  String get importWizardAdjustPrelim;

  /// An adjustment listed in the summary.
  ///
  /// In en, this message translates to:
  /// **'Participants with a combined role are imported as pilots.'**
  String get importWizardAdjustRoleComposite;

  /// An adjustment listed in the summary.
  ///
  /// In en, this message translates to:
  /// **'A role and the pilot setting disagreed, so the pilot setting is used.'**
  String get importWizardAdjustRoleConflict;

  /// An adjustment listed in the summary.
  ///
  /// In en, this message translates to:
  /// **'A role that isn’t known was replaced.'**
  String get importWizardAdjustRoleUnknown;

  /// An adjustment listed in the summary.
  ///
  /// In en, this message translates to:
  /// **'Roles are set although the competition has them turned off.'**
  String get importWizardAdjustRolesOff;

  /// An adjustment listed in the summary; names the GliderScore setting.
  ///
  /// In en, this message translates to:
  /// **'A setting was rounded to a whole number ({setting}).'**
  String importWizardAdjustRounded(String setting);

  /// An adjustment listed in the summary.
  ///
  /// In en, this message translates to:
  /// **'A start number was used twice, so the later participant has a new one.'**
  String get importWizardAdjustStartNumber;

  /// An adjustment listed in the summary.
  ///
  /// In en, this message translates to:
  /// **'The number of pilots counted for a team was not set, so 1 is used.'**
  String get importWizardAdjustTeamCount;

  /// An adjustment listed in the summary.
  ///
  /// In en, this message translates to:
  /// **'Team numbers are ignored, because teams are turned off in the competition.'**
  String get importWizardAdjustTeamIgnored;

  /// Heading of the notes of a competition in the summary.
  ///
  /// In en, this message translates to:
  /// **'Adjustments that applied'**
  String get importWizardAdjustments;

  /// Why Continue is off.
  ///
  /// In en, this message translates to:
  /// **'Every competition you chose needs a skipped pilot.'**
  String get importWizardAllDropped;

  /// First sentence under the Completed checkbox.
  ///
  /// In en, this message translates to:
  /// **'Every flown round is scored in GliderScore.'**
  String get importWizardAllScored;

  /// Message when the director tries to leave while the import writes.
  ///
  /// In en, this message translates to:
  /// **'Importing. You can leave when it’s done.'**
  String get importWizardBusy;

  /// One change in a list of changes.
  ///
  /// In en, this message translates to:
  /// **'draw changed'**
  String get importWizardChangeDraw;

  /// One change in a list of changes.
  ///
  /// In en, this message translates to:
  /// **'participants changed'**
  String get importWizardChangeParticipants;

  /// One change in a list of changes.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 score entered} other{{count} scores entered}}'**
  String importWizardChangeScores(int count);

  /// One change in a list of changes.
  ///
  /// In en, this message translates to:
  /// **'settings changed'**
  String get importWizardChangeSettings;

  /// Banner text when the participants changed.
  ///
  /// In en, this message translates to:
  /// **'Review the pilots again so the import uses your current list. Nothing has been written.'**
  String get importWizardChangedBody;

  /// Why Continue is off.
  ///
  /// In en, this message translates to:
  /// **'Review the pilots again first.'**
  String get importWizardChangedReason;

  /// Note on a competition imported before; the changes are a list.
  ///
  /// In en, this message translates to:
  /// **'Changed in Soar Score since: {changes}. Importing replaces them.'**
  String importWizardChangedSince(String changes);

  /// Banner title when the participants changed.
  ///
  /// In en, this message translates to:
  /// **'Your participant list changed while you were reviewing'**
  String get importWizardChangedTitle;

  /// Names the choices of a pilot for screen readers.
  ///
  /// In en, this message translates to:
  /// **'What to do with {name}'**
  String importWizardChoiceLabel(String name);

  /// Choice that picks another participant for a pilot.
  ///
  /// In en, this message translates to:
  /// **'Someone else…'**
  String get importWizardChoiceOther;

  /// Spoken name of the checkbox of a competition or pilot.
  ///
  /// In en, this message translates to:
  /// **'Import {name}'**
  String importWizardChooseCompetition(String name);

  /// Button that opens the file chooser again.
  ///
  /// In en, this message translates to:
  /// **'Choose a different file…'**
  String get importWizardChooseDifferent;

  /// Why Continue is off.
  ///
  /// In en, this message translates to:
  /// **'Choose at least one competition.'**
  String get importWizardChooseOne;

  /// Button that leaves an import with nothing to write.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get importWizardClose;

  /// Column heading.
  ///
  /// In en, this message translates to:
  /// **'Competition'**
  String get importWizardColumnCompetition;

  /// Column heading, tile and label for flights with a score.
  ///
  /// In en, this message translates to:
  /// **'Scored flights'**
  String get importWizardColumnFlights;

  /// Column heading.
  ///
  /// In en, this message translates to:
  /// **'Pilots'**
  String get importWizardColumnPilots;

  /// Column heading for what importing a competition does.
  ///
  /// In en, this message translates to:
  /// **'Result'**
  String get importWizardColumnResult;

  /// Result of the comparison in the summary.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Nothing to compare: it has no scored flights.} =1{Checked against GliderScore: its 1 scored flight matches.} other{Checked against GliderScore: all {count} scored flights match.}}'**
  String importWizardCompared(int count);

  /// Result of the comparison in the summary.
  ///
  /// In en, this message translates to:
  /// **'Compared with GliderScore: {count} of {total} scored flights differ.'**
  String importWizardComparedDiffer(int count, int total);

  /// Above the list of competitions.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 competition in {file}} other{{count} competitions in {file}}}'**
  String importWizardCompetitionTotal(int count, String file);

  /// Second sentence under the Completed checkbox when it is not ticked.
  ///
  /// In en, this message translates to:
  /// **'Left unticked, it stays Running so you can keep scoring.'**
  String get importWizardCompletedOff;

  /// Second sentence under the Completed checkbox when it is ticked.
  ///
  /// In en, this message translates to:
  /// **'Completed locks the rounds and cancels any that weren’t flown.'**
  String get importWizardCompletedOn;

  /// Why Import is off.
  ///
  /// In en, this message translates to:
  /// **'Tick the confirmation to import.'**
  String get importWizardConfirmReason;

  /// Checkbox of the confirmation; lists of contest names and changes.
  ///
  /// In en, this message translates to:
  /// **'I understand this replaces {contests} and discards what changed since: {changes}.'**
  String importWizardConfirmText(String contests, String changes);

  /// Title of the confirmation.
  ///
  /// In en, this message translates to:
  /// **'Changes made in Soar Score will be lost'**
  String get importWizardConfirmTitle;

  /// Note on a pilot.
  ///
  /// In en, this message translates to:
  /// **'The country isn’t recognised, so it’s left blank. You can set it later.'**
  String get importWizardCountryBlank;

  /// Line of the review; a list of changes.
  ///
  /// In en, this message translates to:
  /// **'Discards what changed in Soar Score since the last import: {changes}.'**
  String importWizardDiscards(String changes);

  /// Under the headline of the summary.
  ///
  /// In en, this message translates to:
  /// **'Everything you chose was imported and saved on this computer. It syncs to your account when you’re signed in.'**
  String get importWizardDoneAll;

  /// Headline of the summary.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Import finished with 1 failure} other{Import finished with {count} failures}}'**
  String importWizardDoneFailed(int count);

  /// Under the headline of the summary.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{names} wasn’t imported, and nothing of it was kept.} other{These weren’t imported, and nothing of them was kept: {names}.}}'**
  String importWizardDoneFailedBody(int count, String names);

  /// After the failures under the headline of the summary.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{The other competition was imported and stays imported.} other{The other {count} competitions were imported and stay imported.}}'**
  String importWizardDoneOthers(int count);

  /// Headline of the summary of a pilot import.
  ///
  /// In en, this message translates to:
  /// **'Pilots imported'**
  String get importWizardDonePilots;

  /// Under the headline of the summary of a pilot import.
  ///
  /// In en, this message translates to:
  /// **'{added} added and {updated} updated in your participant list. The list syncs to your account when you’re signed in.'**
  String importWizardDonePilotsBody(int added, int updated);

  /// Under the headline of the summary.
  ///
  /// In en, this message translates to:
  /// **'What was imported is saved on this computer, and syncs to your account when you’re signed in. The rest is explained below.'**
  String get importWizardDoneSome;

  /// Headline of the summary.
  ///
  /// In en, this message translates to:
  /// **'Import finished'**
  String get importWizardDoneTitle;

  /// Line under the step markers on narrow windows.
  ///
  /// In en, this message translates to:
  /// **'Step {step} of {total} · {title} · {status}'**
  String importWizardDotCaption(
    int step,
    int total,
    String title,
    String status,
  );

  /// Under a pilot’s name; a list of competition names.
  ///
  /// In en, this message translates to:
  /// **'Drawn in {competitions}'**
  String importWizardDrawnIn(String competitions);

  /// Banner line: a competition and the names of its skipped pilots.
  ///
  /// In en, this message translates to:
  /// **'{competition}: {pilots} skipped.'**
  String importWizardDroppedLine(String competition, String pilots);

  /// Banner title when skipped pilots keep competitions out.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 competition won’t be imported} other{{count} competitions won’t be imported}}'**
  String importWizardDroppedTitle(int count);

  /// Heading of the detailed part of the summary.
  ///
  /// In en, this message translates to:
  /// **'Competition by competition'**
  String get importWizardEach;

  /// Text of the Contests page when there are no contests.
  ///
  /// In en, this message translates to:
  /// **'Create a contest, or bring finished competitions over from GliderScore to check Soar Score against results you already know.'**
  String get importWizardEmptyBody;

  /// Line under the buttons of the empty Contests page.
  ///
  /// In en, this message translates to:
  /// **'Reads a GliderScore .mdb file on this computer. The file is never changed.'**
  String get importWizardEmptyHint;

  /// The technical reason after an error text.
  ///
  /// In en, this message translates to:
  /// **'Details: {error}'**
  String importWizardErrorDetail(String error);

  /// Label in the summary.
  ///
  /// In en, this message translates to:
  /// **'Pilots added'**
  String get importWizardFactAdded;

  /// Label in the summary: the competition’s class.
  ///
  /// In en, this message translates to:
  /// **'Class'**
  String get importWizardFactClass;

  /// Label in the summary: the contest’s name.
  ///
  /// In en, this message translates to:
  /// **'Contest'**
  String get importWizardFactContest;

  /// Label in the summary.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get importWizardFactDate;

  /// Label in the summary: what the file holds of a failed competition.
  ///
  /// In en, this message translates to:
  /// **'In the file'**
  String get importWizardFactInFile;

  /// Second fact about the file.
  ///
  /// In en, this message translates to:
  /// **'The file is read on this computer and is never sent anywhere. What you import syncs to your account when you’re signed in.'**
  String get importWizardFactLocalBody;

  /// Second fact about the file.
  ///
  /// In en, this message translates to:
  /// **'The file stays here'**
  String get importWizardFactLocalTitle;

  /// Label in the summary.
  ///
  /// In en, this message translates to:
  /// **'Participants'**
  String get importWizardFactParticipants;

  /// Third fact about the pilot import.
  ///
  /// In en, this message translates to:
  /// **'You check every pilot before your list changes. Names are never changed.'**
  String get importWizardFactPilotsBody;

  /// Third fact about the pilot import.
  ///
  /// In en, this message translates to:
  /// **'You decide'**
  String get importWizardFactPilotsTitle;

  /// First fact about the file.
  ///
  /// In en, this message translates to:
  /// **'Soar Score never changes your GliderScore file.'**
  String get importWizardFactReadBody;

  /// First fact about the file.
  ///
  /// In en, this message translates to:
  /// **'Only read'**
  String get importWizardFactReadTitle;

  /// Label in the summary: the contest’s lifecycle state.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get importWizardFactStatus;

  /// Label in the summary.
  ///
  /// In en, this message translates to:
  /// **'Pilots updated'**
  String get importWizardFactUpdated;

  /// Third fact about the import.
  ///
  /// In en, this message translates to:
  /// **'Each competition is imported completely, or not at all.'**
  String get importWizardFactWholeBody;

  /// Third fact about the import.
  ///
  /// In en, this message translates to:
  /// **'Whole or nothing'**
  String get importWizardFactWholeTitle;

  /// Title of the card that explains the import.
  ///
  /// In en, this message translates to:
  /// **'What happens to your file'**
  String get importWizardFactsTitle;

  /// Part of the file card: how many competitions the file has.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 competition} other{{count} competitions}}'**
  String importWizardFileCompetitions(int count);

  /// Banner text when the chosen file could not be read.
  ///
  /// In en, this message translates to:
  /// **'It may not be a GliderScore database, or it may be damaged or open in GliderScore. GliderScore keeps competitions in a file ending in .mdb. Close GliderScore and try again. Nothing has been written.'**
  String get importWizardFileErrorBody;

  /// File card title when the chosen file could not be read.
  ///
  /// In en, this message translates to:
  /// **'{file} couldn’t be read'**
  String importWizardFileErrorCard(String file);

  /// Banner title when no file could be opened.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t open a file'**
  String get importWizardFileErrorNoName;

  /// Banner title when the chosen file could not be read.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t read “{file}”'**
  String importWizardFileErrorTitle(String file);

  /// A number of pilots.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 pilot} other{{count} pilots}}'**
  String importWizardFilePilots(int count);

  /// Part of the file card, after the size and folder.
  ///
  /// In en, this message translates to:
  /// **'read at {time}'**
  String importWizardFileReadAt(String time);

  /// The size of a file in kilobytes.
  ///
  /// In en, this message translates to:
  /// **'{size} KB'**
  String importWizardFileSizeKb(String size);

  /// The size of a file in megabytes.
  ///
  /// In en, this message translates to:
  /// **'{size} MB'**
  String importWizardFileSizeMb(String size);

  /// Filter of the competition list.
  ///
  /// In en, this message translates to:
  /// **'All ({count})'**
  String importWizardFilterAll(int count);

  /// Filter of the competition list.
  ///
  /// In en, this message translates to:
  /// **'Imported before ({count})'**
  String importWizardFilterBefore(int count);

  /// Filter of the competition list.
  ///
  /// In en, this message translates to:
  /// **'Can’t import ({count})'**
  String importWizardFilterCant(int count);

  /// Names the filter of the competition list for screen readers.
  ///
  /// In en, this message translates to:
  /// **'Show competitions'**
  String get importWizardFilterLabel;

  /// Filter of the competition list.
  ///
  /// In en, this message translates to:
  /// **'Ready ({count})'**
  String importWizardFilterReady(int count);

  /// Button that ends the import.
  ///
  /// In en, this message translates to:
  /// **'Finish'**
  String get importWizardFinish;

  /// Message on the Contests page after an import.
  ///
  /// In en, this message translates to:
  /// **'Import finished. Your contests are listed here.'**
  String get importWizardFinished;

  /// Message on the Participants page after a pilot import.
  ///
  /// In en, this message translates to:
  /// **'Import finished. Your participants are listed here.'**
  String get importWizardFinishedPilots;

  /// Under a pilot’s name; a list of competition names.
  ///
  /// In en, this message translates to:
  /// **'Flew in {competitions}'**
  String importWizardFlewIn(String competitions);

  /// Footer: what the chosen competitions do.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 new contest} other{{count} new contests}}'**
  String importWizardFooterNew(int count);

  /// Footer: what the chosen competitions do.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 replaces a contest} other{{count} replace contests}}'**
  String importWizardFooterReplace(int count);

  /// Footer: how many chosen competitions are up to date.
  ///
  /// In en, this message translates to:
  /// **'{count} unchanged'**
  String importWizardFooterUnchanged(int count);

  /// Explains two words, which are shown in bold.
  ///
  /// In en, this message translates to:
  /// **'{competition} means what is in GliderScore. {contest} means what Soar Score creates from it. Each competition you choose becomes one contest.'**
  String importWizardGlossary(String competition, String contest);

  /// Heading of a group of competitions.
  ///
  /// In en, this message translates to:
  /// **'Imported before'**
  String get importWizardGroupBefore;

  /// Under the heading of a group of competitions.
  ///
  /// In en, this message translates to:
  /// **'Importing again replaces that contest in place. It keeps its place in your list.'**
  String get importWizardGroupBeforeHint;

  /// Heading of a group of competitions.
  ///
  /// In en, this message translates to:
  /// **'Can’t import'**
  String get importWizardGroupCant;

  /// Under the heading of a group of competitions.
  ///
  /// In en, this message translates to:
  /// **'These stay in GliderScore. The reason is given for each.'**
  String get importWizardGroupCantHint;

  /// Heading of a group of competitions.
  ///
  /// In en, this message translates to:
  /// **'Ready to import'**
  String get importWizardGroupReady;

  /// Under the heading of a group of competitions.
  ///
  /// In en, this message translates to:
  /// **'Each one you choose becomes a new contest in your list.'**
  String get importWizardGroupReadyHint;

  /// Under the title of the competitions step.
  ///
  /// In en, this message translates to:
  /// **'Choose which competitions to bring in. Each one you choose becomes a contest in Soar Score. Nothing is chosen until you choose it.'**
  String get importWizardIntroCompetitions;

  /// Under the title of the file step.
  ///
  /// In en, this message translates to:
  /// **'Pick the GliderScore database that holds your competitions. Soar Score reads it and shows you everything before anything is written.'**
  String get importWizardIntroFile;

  /// Under the title of the file step of the pilot import.
  ///
  /// In en, this message translates to:
  /// **'Pick the GliderScore database that holds your pilots. Soar Score reads it and shows you everything before anything is written.'**
  String get importWizardIntroFilePilots;

  /// Under the title of the pilots step.
  ///
  /// In en, this message translates to:
  /// **'These are the pilots the chosen competitions use. Check who is new, who is already in your list, and answer for anyone who might be the same person.'**
  String get importWizardIntroPilots;

  /// Under the title of the pilots step of the pilot import.
  ///
  /// In en, this message translates to:
  /// **'These are the pilots in the file. Check who is new, who is already in your list, and answer for anyone who might be the same person.'**
  String get importWizardIntroPilotsOnly;

  /// Under the title of the review step.
  ///
  /// In en, this message translates to:
  /// **'This is everything the import will do. Nothing has been written yet.'**
  String get importWizardIntroReview;

  /// Under the title of the summary step.
  ///
  /// In en, this message translates to:
  /// **'What the import did, competition by competition.'**
  String get importWizardIntroSummary;

  /// Under the title of the summary step of the pilot import.
  ///
  /// In en, this message translates to:
  /// **'What the import changed in your participant list.'**
  String get importWizardIntroSummaryPilots;

  /// Button that stays in the import.
  ///
  /// In en, this message translates to:
  /// **'Keep reviewing'**
  String get importWizardKeepReviewing;

  /// Under the heading of a group of pilots.
  ///
  /// In en, this message translates to:
  /// **'Updated with new details from the file. Names never change.'**
  String get importWizardKnownHint;

  /// Heading of a group of pilots.
  ///
  /// In en, this message translates to:
  /// **'Already in your list'**
  String get importWizardKnownTitle;

  /// First line of a failed competition in the summary.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Scores didn’t match GliderScore for 1 flight, so nothing of this competition was kept. Check it in GliderScore, then import the competition again.} other{Scores didn’t match GliderScore for {count} flights, so nothing of this competition was kept. Check these flights in GliderScore, then import the competition again.}}'**
  String importWizardLeadComparison(int count);

  /// After the first line of a replaced competition; a list of changes.
  ///
  /// In en, this message translates to:
  /// **'Discarded what changed since the last import: {changes}.'**
  String importWizardLeadDiscarded(String changes);

  /// First line of a competition in the summary.
  ///
  /// In en, this message translates to:
  /// **'Imported as a new contest, “{name}”.'**
  String importWizardLeadImported(String name);

  /// First line of a competition in the summary.
  ///
  /// In en, this message translates to:
  /// **'Replaced “{name}” in place. It keeps its place in your list.'**
  String importWizardLeadReplaced(String name);

  /// First line of a competition in the summary.
  ///
  /// In en, this message translates to:
  /// **'Already up to date as “{name}”. Nothing was written.'**
  String importWizardLeadUnchanged(String name);

  /// What is lost when leaving.
  ///
  /// In en, this message translates to:
  /// **'Your pilot answers will be lost.'**
  String get importWizardLeaveAnswers;

  /// Text of the dialog when leaving.
  ///
  /// In en, this message translates to:
  /// **'Nothing has been written, and your GliderScore file isn’t changed.'**
  String get importWizardLeaveBody;

  /// What is lost when leaving.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Your choice of 1 competition will be lost.} other{Your choice of {count} competitions will be lost.}}'**
  String importWizardLeaveCompetitions(int count);

  /// Title of the dialog when leaving.
  ///
  /// In en, this message translates to:
  /// **'Leave the import?'**
  String get importWizardLeaveTitle;

  /// Label above the participant a pilot is linked to.
  ///
  /// In en, this message translates to:
  /// **'Linked to'**
  String get importWizardLinked;

  /// Note on the review step when only the links between GliderScore pilots and participants are saved.
  ///
  /// In en, this message translates to:
  /// **'No participant details change. The import saves which participant each GliderScore pilot is, so the next import recognises them.'**
  String get importWizardLinksOnly;

  /// Why Continue is off.
  ///
  /// In en, this message translates to:
  /// **'Choose how to import without the remembered links first.'**
  String get importWizardLinksReason;

  /// Banner title on the pilots step.
  ///
  /// In en, this message translates to:
  /// **'Another computer manages the remembered links'**
  String get importWizardLinksTitle;

  /// Spoken name of the Completed checkbox of a competition.
  ///
  /// In en, this message translates to:
  /// **'Mark {name} Completed'**
  String importWizardMarkCompleted(String name);

  /// Label above the participants a pilot may be.
  ///
  /// In en, this message translates to:
  /// **'Matches different people'**
  String get importWizardMatchesDifferent;

  /// Under the heading of a group of pilots.
  ///
  /// In en, this message translates to:
  /// **'These look like people already in your list. For each one, skip them, add them as someone new, or update the person you already have. Updating adds missing details; names and registration numbers are never overwritten.'**
  String get importWizardMaybeHint;

  /// Label above the participants a pilot may be.
  ///
  /// In en, this message translates to:
  /// **'Maybe the same person as'**
  String get importWizardMaybeSame;

  /// Heading of a group of pilots.
  ///
  /// In en, this message translates to:
  /// **'Maybe the same person'**
  String get importWizardMaybeTitle;

  /// Column of the table of differing flights.
  ///
  /// In en, this message translates to:
  /// **'Group'**
  String get importWizardMismatchGroup;

  /// Shown when one of the two programs gives no score.
  ///
  /// In en, this message translates to:
  /// **'No score'**
  String get importWizardMismatchNone;

  /// Column of the table of differing flights.
  ///
  /// In en, this message translates to:
  /// **'Pilot (GliderScore no.)'**
  String get importWizardMismatchPilot;

  /// Group of a differing flight that is a re-flight.
  ///
  /// In en, this message translates to:
  /// **'{group} (re-flight {reflight})'**
  String importWizardMismatchReflight(String group, int reflight);

  /// Column of the table of differing flights.
  ///
  /// In en, this message translates to:
  /// **'Round'**
  String get importWizardMismatchRound;

  /// Title of the table of differing flights.
  ///
  /// In en, this message translates to:
  /// **'Flights that didn’t match GliderScore'**
  String get importWizardMismatchTitle;

  /// A list of names that is cut short.
  ///
  /// In en, this message translates to:
  /// **'{names} and {count} more'**
  String importWizardNamesMore(String names, int count);

  /// Banner text on the pilots step.
  ///
  /// In en, this message translates to:
  /// **'If you skip one, the competition they flew in can’t be imported. Each row says which competition it affects.'**
  String get importWizardNeedPilotsBody;

  /// Banner title on the pilots step.
  ///
  /// In en, this message translates to:
  /// **'Pilots who flew or were drawn must be added or matched'**
  String get importWizardNeedPilotsTitle;

  /// Under the heading of a group of pilots.
  ///
  /// In en, this message translates to:
  /// **'Added to your participant list. Untick anyone you want to leave out.'**
  String get importWizardNewHint;

  /// Heading of a group of pilots.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get importWizardNewTitle;

  /// Shown for a competition without a date.
  ///
  /// In en, this message translates to:
  /// **'No date'**
  String get importWizardNoDate;

  /// Line under the title of the step list before a file is chosen.
  ///
  /// In en, this message translates to:
  /// **'No file chosen yet'**
  String get importWizardNoFile;

  /// File card title before a file is chosen.
  ///
  /// In en, this message translates to:
  /// **'No file chosen'**
  String get importWizardNoFileCard;

  /// File card text before a file is chosen.
  ///
  /// In en, this message translates to:
  /// **'GliderScore keeps all your competitions in one database file ending in .mdb.'**
  String get importWizardNoFileHint;

  /// Shown for a pilot whose details are all known.
  ///
  /// In en, this message translates to:
  /// **'No new details'**
  String get importWizardNoNewDetails;

  /// Why Continue is off.
  ///
  /// In en, this message translates to:
  /// **'Choose at least one pilot.'**
  String get importWizardNoPilotChosen;

  /// Value in the summary when there is nobody.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get importWizardNone;

  /// Shown when no competition is chosen.
  ///
  /// In en, this message translates to:
  /// **'None chosen'**
  String get importWizardNoneChosen;

  /// First sentence under the Completed checkbox.
  ///
  /// In en, this message translates to:
  /// **'Some flown rounds have flights without a score in GliderScore.'**
  String get importWizardNotAllScored;

  /// Result of the comparison in the summary.
  ///
  /// In en, this message translates to:
  /// **'Not compared: nothing was written.'**
  String get importWizardNotComparedNothing;

  /// Result of the comparison in the summary.
  ///
  /// In en, this message translates to:
  /// **'Not compared: the competition stopped before its scores were checked.'**
  String get importWizardNotComparedStopped;

  /// Heading at the end of the summary.
  ///
  /// In en, this message translates to:
  /// **'What wasn’t imported'**
  String get importWizardNotImportedTitle;

  /// State of a competition while the import writes.
  ///
  /// In en, this message translates to:
  /// **'Not imported'**
  String get importWizardNotWritten;

  /// Title of a note about a competition.
  ///
  /// In en, this message translates to:
  /// **'Dropped rounds differ from the rules'**
  String get importWizardNoteDrops;

  /// Title of a note about a competition.
  ///
  /// In en, this message translates to:
  /// **'Landing values not in the table'**
  String get importWizardNoteLanding;

  /// Title of a note about a competition.
  ///
  /// In en, this message translates to:
  /// **'Other settings adjusted'**
  String get importWizardNoteOther;

  /// Text of a note about a competition.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 setting was adjusted to fit Soar Score. The summary names it.} other{{count} settings were adjusted to fit Soar Score. The summary lists each change.}}'**
  String importWizardNoteOtherBody(int count);

  /// Title of a note about a competition.
  ///
  /// In en, this message translates to:
  /// **'Partly flown rounds'**
  String get importWizardNotePartly;

  /// Title of a note about a competition.
  ///
  /// In en, this message translates to:
  /// **'Re-flights become extra groups'**
  String get importWizardNoteReflights;

  /// Title of a note about a competition.
  ///
  /// In en, this message translates to:
  /// **'Motor restarts kept'**
  String get importWizardNoteRestarts;

  /// Title of a note about a competition.
  ///
  /// In en, this message translates to:
  /// **'Retired pilots'**
  String get importWizardNoteRetired;

  /// Title of a note about a competition.
  ///
  /// In en, this message translates to:
  /// **'Team names generated'**
  String get importWizardNoteTeams;

  /// Title of a note about a competition.
  ///
  /// In en, this message translates to:
  /// **'Working time assumed'**
  String get importWizardNoteWorkingTime;

  /// Title of a note about a competition.
  ///
  /// In en, this message translates to:
  /// **'Flights imported as zeros'**
  String get importWizardNoteZeros;

  /// Button that shows the notes of a competition.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 note about this import} other{{count} notes about this import}}'**
  String importWizardNotes(int count);

  /// Button that hides the notes of a competition.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Hide 1 note about this import} other{Hide {count} notes about this import}}'**
  String importWizardNotesHide(int count);

  /// Text when no competition can be imported.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{There are no competitions in {file}. Nothing has been written.} =1{The only competition in {file} is skipped or refused. The reason is given below. Nothing has been written.} other{All {count} competitions in {file} are skipped or refused. The reason for each is listed below. Nothing has been written.}}'**
  String importWizardNothingBody(int count, String file);

  /// After the reason a competition failed.
  ///
  /// In en, this message translates to:
  /// **'Nothing of this competition was kept.'**
  String get importWizardNothingKept;

  /// Banner text on the pilots step.
  ///
  /// In en, this message translates to:
  /// **'Your participant list already has everyone, with the same details.'**
  String get importWizardNothingNewBody;

  /// After the note on a competition imported before.
  ///
  /// In en, this message translates to:
  /// **'Nothing has been changed in it since the last import.'**
  String get importWizardNothingSince;

  /// Title when no competition can be imported.
  ///
  /// In en, this message translates to:
  /// **'Nothing in this file can be imported'**
  String get importWizardNothingTitle;

  /// Text when an import would write nothing.
  ///
  /// In en, this message translates to:
  /// **'Every competition you chose is unchanged since you last imported it, and no pilot details are new, so nothing would be written. Go back to choose other competitions, or close the import.'**
  String get importWizardNothingToDoBody;

  /// Text when a pilot import would write nothing.
  ///
  /// In en, this message translates to:
  /// **'No pilot is new and no details have changed, so nothing would be written. Go back to change your choices, or close the import.'**
  String get importWizardNothingToDoPilots;

  /// Title when an import would write nothing.
  ///
  /// In en, this message translates to:
  /// **'Nothing to import'**
  String get importWizardNothingToDoTitle;

  /// Question on a competition without an id.
  ///
  /// In en, this message translates to:
  /// **'A contest imported from competition number {number} already exists: “{name}”, {date}. Is it the same competition?'**
  String importWizardNumberMatch(int number, String name, String date);

  /// Line of the review.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 other competition in the file. It stays in GliderScore.} other{{count} other competitions in the file. They stay in GliderScore.}}'**
  String importWizardOthers(int count);

  /// After the reason a competition failed.
  ///
  /// In en, this message translates to:
  /// **'The other competitions aren’t affected.'**
  String get importWizardOthersFine;

  /// Name of the other competitions in the review.
  ///
  /// In en, this message translates to:
  /// **'Not chosen or can’t be imported'**
  String get importWizardOthersTitle;

  /// Names the outcome of a competition for screen readers.
  ///
  /// In en, this message translates to:
  /// **'Outcome'**
  String get importWizardOutcome;

  /// Outcome of a competition.
  ///
  /// In en, this message translates to:
  /// **'Imported'**
  String get importWizardOutcomeImported;

  /// A number of participants.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 participant} other{{count} participants}}'**
  String importWizardParticipants(int count);

  /// Shown when the search finds no participant.
  ///
  /// In en, this message translates to:
  /// **'Nobody in your list matches.'**
  String get importWizardPickerNone;

  /// Field of the dialog that picks a participant.
  ///
  /// In en, this message translates to:
  /// **'Search your participants'**
  String get importWizardPickerSearch;

  /// Title of the dialog that picks a participant.
  ///
  /// In en, this message translates to:
  /// **'Who is {name}?'**
  String importWizardPickerTitle(String name);

  /// What the import does with a pilot.
  ///
  /// In en, this message translates to:
  /// **'Added'**
  String get importWizardPilotAdded;

  /// Title of the card with notes about the pilots of the file.
  ///
  /// In en, this message translates to:
  /// **'Notes from the pilot list'**
  String get importWizardPilotNotes;

  /// Under a pilot’s name.
  ///
  /// In en, this message translates to:
  /// **'GliderScore pilot {number}'**
  String importWizardPilotNumber(int number);

  /// Names the state of a pilot for screen readers.
  ///
  /// In en, this message translates to:
  /// **'Result'**
  String get importWizardPilotResult;

  /// Under a pilot’s name: the row of the CSV file.
  ///
  /// In en, this message translates to:
  /// **'Row {row}'**
  String importWizardPilotRow(int row);

  /// What the import does with a pilot.
  ///
  /// In en, this message translates to:
  /// **'No change'**
  String get importWizardPilotSame;

  /// Names the row of pilot totals for screen readers.
  ///
  /// In en, this message translates to:
  /// **'Pilot totals'**
  String get importWizardPilotTotals;

  /// What the import does with a pilot.
  ///
  /// In en, this message translates to:
  /// **'Updated'**
  String get importWizardPilotUpdated;

  /// What the import does with a pilot.
  ///
  /// In en, this message translates to:
  /// **'Updates {name}'**
  String importWizardPilotUpdates(String name);

  /// Banner text when the pilots of the chosen competitions could not be matched.
  ///
  /// In en, this message translates to:
  /// **'Your participant list couldn’t be read. Try Continue again. Nothing has been written.'**
  String get importWizardPilotsFailedBody;

  /// Banner title when the pilots of the chosen competitions could not be matched.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t check the pilots'**
  String get importWizardPilotsFailedTitle;

  /// Title of the page that imports only pilots, and its import button.
  ///
  /// In en, this message translates to:
  /// **'Import pilots'**
  String get importWizardPilotsTitle;

  /// Title while the import writes.
  ///
  /// In en, this message translates to:
  /// **'Importing {index} of {total}'**
  String importWizardProgress(int index, int total);

  /// Text while the import writes.
  ///
  /// In en, this message translates to:
  /// **'This can’t be cancelled once it has started. Each competition is written whole or not at all, so if one fails the others stay imported.'**
  String get importWizardProgressNote;

  /// Text while the pilot import writes.
  ///
  /// In en, this message translates to:
  /// **'This can’t be cancelled once it has started. The pilots are saved together or not at all.'**
  String get importWizardProgressNotePilots;

  /// Note under the step list.
  ///
  /// In en, this message translates to:
  /// **'Nothing is written until you choose Import. Your GliderScore file is only read.'**
  String get importWizardRailNote;

  /// Note under the step list once competitions were imported.
  ///
  /// In en, this message translates to:
  /// **'This import is finished. To import again, start a new import from Contests.'**
  String get importWizardRailNoteDone;

  /// Note under the step list once pilots were imported.
  ///
  /// In en, this message translates to:
  /// **'This import is finished. To import again, start a new import from Participants.'**
  String get importWizardRailNoteDonePilots;

  /// What the reading of the file is doing.
  ///
  /// In en, this message translates to:
  /// **'Checking what you imported before…'**
  String get importWizardReadChecking;

  /// What the reading of the file is doing.
  ///
  /// In en, this message translates to:
  /// **'Working out the competitions…'**
  String get importWizardReadMapping;

  /// Note while the file is read.
  ///
  /// In en, this message translates to:
  /// **'Large files can take a minute. Nothing is written while reading. Cancel drops what has been read so far.'**
  String get importWizardReadNote;

  /// What the reading of the file is doing.
  ///
  /// In en, this message translates to:
  /// **'Opening the database…'**
  String get importWizardReadOpening;

  /// What the reading of the file is doing.
  ///
  /// In en, this message translates to:
  /// **'Reading the pilots…'**
  String get importWizardReadPilots;

  /// Message after the reading was cancelled.
  ///
  /// In en, this message translates to:
  /// **'Reading stopped. Nothing was written.'**
  String get importWizardReadStopped;

  /// Why Continue is off.
  ///
  /// In en, this message translates to:
  /// **'Reading the file…'**
  String get importWizardReadWait;

  /// Banner text when the GliderScore reader is not installed.
  ///
  /// In en, this message translates to:
  /// **'Soar Score reads GliderScore databases with a helper program that isn’t available here. Reinstall Soar Score for Windows to add it, then try again. Nothing has been read or changed.'**
  String get importWizardReaderMissingBody;

  /// File card title when the GliderScore reader is not installed.
  ///
  /// In en, this message translates to:
  /// **'No GliderScore reader on this computer'**
  String get importWizardReaderMissingCard;

  /// File card text when the GliderScore reader is not installed.
  ///
  /// In en, this message translates to:
  /// **'Choosing a file is turned off until the reader is available.'**
  String get importWizardReaderMissingHint;

  /// Why the Choose file button is off.
  ///
  /// In en, this message translates to:
  /// **'GliderScore files can’t be read here.'**
  String get importWizardReaderMissingReason;

  /// Banner title when the GliderScore reader is not installed.
  ///
  /// In en, this message translates to:
  /// **'GliderScore files can’t be read on this computer'**
  String get importWizardReaderMissingTitle;

  /// Why a competition cannot be imported again.
  ///
  /// In en, this message translates to:
  /// **'Can’t replace “{name}”: its results are published. Unpublish them on the contest’s Publication page, then choose this file again.'**
  String importWizardRefusedPublished(String name);

  /// Why a competition cannot be imported again.
  ///
  /// In en, this message translates to:
  /// **'Can’t replace “{name}”: it has already been synced to the server, and a synced contest can’t be replaced yet. A future release will let you delete the contest, so it can be imported again.'**
  String importWizardRefusedSynced(String name);

  /// Label of a pilot who is in the file twice.
  ///
  /// In en, this message translates to:
  /// **'Listed more than once'**
  String get importWizardRepeat;

  /// Line of the review; the state is the contest’s lifecycle state.
  ///
  /// In en, this message translates to:
  /// **'Replaces “{name}” in place, keeping its place in your list · {state}'**
  String importWizardReplacesLine(String name, String state);

  /// After the checkbox of the confirmation.
  ///
  /// In en, this message translates to:
  /// **'(required)'**
  String get importWizardRequired;

  /// Note on the review.
  ///
  /// In en, this message translates to:
  /// **'An import is a point-in-time restore. Each competition is brought in exactly as the file holds it now, whole or not at all. When you’re signed in, the contests then sync to your account, and a synced contest can’t be replaced by importing it again.'**
  String get importWizardRestoreNote;

  /// What importing a competition does.
  ///
  /// In en, this message translates to:
  /// **'New contest'**
  String get importWizardResultNew;

  /// State of a competition whose earlier contest cannot be replaced.
  ///
  /// In en, this message translates to:
  /// **'Refused'**
  String get importWizardResultRefused;

  /// What importing a competition does.
  ///
  /// In en, this message translates to:
  /// **'Replaces a contest'**
  String get importWizardResultReplaces;

  /// State of a competition that cannot be imported, or of a pilot left out.
  ///
  /// In en, this message translates to:
  /// **'Skipped'**
  String get importWizardResultSkipped;

  /// What importing a competition does or did: nothing.
  ///
  /// In en, this message translates to:
  /// **'Unchanged'**
  String get importWizardResultUnchanged;

  /// Error on a pilot; a list of competition names.
  ///
  /// In en, this message translates to:
  /// **'While {name} is skipped, this can’t be imported: {competitions}. GliderScore pilot {number} flew or was drawn there. Add or update this pilot to keep it.'**
  String importWizardRowDrops(String name, String competitions, int number);

  /// Switch that answers the question.
  ///
  /// In en, this message translates to:
  /// **'It is the same competition: replace “{name}”'**
  String importWizardSame(String name);

  /// Line of the review for a competition that is up to date.
  ///
  /// In en, this message translates to:
  /// **'Same as “{name}”. Nothing is written.'**
  String importWizardSameAs(String name);

  /// Under the switch when it is off.
  ///
  /// In en, this message translates to:
  /// **'Off: imported as a new contest next to it.'**
  String get importWizardSameOff;

  /// Under the switch when it is on.
  ///
  /// In en, this message translates to:
  /// **'It is replaced in place and keeps its place in your list.'**
  String get importWizardSameOn;

  /// Banner text when the import stopped after the pilots.
  ///
  /// In en, this message translates to:
  /// **'Your participants were saved, but no competition was imported. You can try again.'**
  String get importWizardSaveFailedAfter;

  /// Banner text when the pilots could not be saved.
  ///
  /// In en, this message translates to:
  /// **'Your participants couldn’t be saved, so nothing has been written. You can try again.'**
  String get importWizardSaveFailedBody;

  /// Banner title when the pilots could not be saved.
  ///
  /// In en, this message translates to:
  /// **'The import didn’t go through'**
  String get importWizardSaveFailedTitle;

  /// Button that chooses every competition that can be imported.
  ///
  /// In en, this message translates to:
  /// **'Select all ({count})'**
  String importWizardSelectAll(int count);

  /// Button that moves to what keeps the import from going on.
  ///
  /// In en, this message translates to:
  /// **'Show'**
  String get importWizardShow;

  /// Button that moves to a pilot.
  ///
  /// In en, this message translates to:
  /// **'Show {name}'**
  String importWizardShowName(String name);

  /// State of an earlier step once the import is finished.
  ///
  /// In en, this message translates to:
  /// **'Applied'**
  String get importWizardStatusApplied;

  /// State of the last step.
  ///
  /// In en, this message translates to:
  /// **'Finished'**
  String get importWizardStatusFinished;

  /// State of the review step while the import writes.
  ///
  /// In en, this message translates to:
  /// **'Importing…'**
  String get importWizardStatusImporting;

  /// State of the file step while the file is read.
  ///
  /// In en, this message translates to:
  /// **'Reading…'**
  String get importWizardStatusReading;

  /// Item of the list of what is never imported; GliderScore column names.
  ///
  /// In en, this message translates to:
  /// **'Pilot details Soar Score has no place for: {columns}'**
  String importWizardStaysColumns(String columns);

  /// Above the list of what is never imported.
  ///
  /// In en, this message translates to:
  /// **'Soar Score doesn’t keep these, so they aren’t imported:'**
  String get importWizardStaysHint;

  /// Item of the list of what is never imported.
  ///
  /// In en, this message translates to:
  /// **'Draw seeds'**
  String get importWizardStaysSeeds;

  /// Item of the list of what is never imported.
  ///
  /// In en, this message translates to:
  /// **'Team names (teams are named Team 1, Team 2 and so on)'**
  String get importWizardStaysTeams;

  /// Item of the list of what is never imported.
  ///
  /// In en, this message translates to:
  /// **'Test pilots (last name starting ZZ)'**
  String get importWizardStaysTest;

  /// Heading of what is never imported.
  ///
  /// In en, this message translates to:
  /// **'Stays in GliderScore'**
  String get importWizardStaysTitle;

  /// Title of the step that chooses competitions.
  ///
  /// In en, this message translates to:
  /// **'Competitions'**
  String get importWizardStepCompetitions;

  /// Title of the first import step.
  ///
  /// In en, this message translates to:
  /// **'Choose file'**
  String get importWizardStepFile;

  /// Title of the step that reviews pilots.
  ///
  /// In en, this message translates to:
  /// **'Pilots'**
  String get importWizardStepPilots;

  /// Title of the step that shows what the import will do.
  ///
  /// In en, this message translates to:
  /// **'Review and import'**
  String get importWizardStepReview;

  /// Title of the last import step.
  ///
  /// In en, this message translates to:
  /// **'Import summary'**
  String get importWizardStepSummary;

  /// Item at the end of the summary; a list of pilot names.
  ///
  /// In en, this message translates to:
  /// **'{competition}, because of pilots skipped in the review: {pilots}'**
  String importWizardSummaryDropped(String competition, String pilots);

  /// Item at the end of the summary.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 competition that can’t be imported: {names}} other{{count} competitions that can’t be imported: {names}}}'**
  String importWizardSummarySkipped(int count, String names);

  /// Tile of the review and the summary.
  ///
  /// In en, this message translates to:
  /// **'Participants added'**
  String get importWizardTileAdded;

  /// Under a tile of the review.
  ///
  /// In en, this message translates to:
  /// **'New to your list'**
  String get importWizardTileAddedSub;

  /// Tile of the review and the summary.
  ///
  /// In en, this message translates to:
  /// **'Marked Completed'**
  String get importWizardTileCompleted;

  /// Under a tile of the review.
  ///
  /// In en, this message translates to:
  /// **'Rounds locked'**
  String get importWizardTileCompletedSub;

  /// Tile of the review.
  ///
  /// In en, this message translates to:
  /// **'Contests created'**
  String get importWizardTileCreated;

  /// Tile of the summary.
  ///
  /// In en, this message translates to:
  /// **'Created'**
  String get importWizardTileCreatedShort;

  /// Under a tile of the review.
  ///
  /// In en, this message translates to:
  /// **'New in your list'**
  String get importWizardTileCreatedSub;

  /// Tile and outcome in the summary.
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get importWizardTileFailed;

  /// Tile of the summary.
  ///
  /// In en, this message translates to:
  /// **'Scored flights restored'**
  String get importWizardTileFlightsLong;

  /// Under a tile of the review.
  ///
  /// In en, this message translates to:
  /// **'Restored from GliderScore'**
  String get importWizardTileFlightsSub;

  /// Tile of the pilot review, and a label in the summary.
  ///
  /// In en, this message translates to:
  /// **'Left out'**
  String get importWizardTileLeftOut;

  /// Tile of the summary.
  ///
  /// In en, this message translates to:
  /// **'Participants left out'**
  String get importWizardTileLeftOutLong;

  /// Under a tile of the pilot review.
  ///
  /// In en, this message translates to:
  /// **'Skipped, test pilots and unusable rows'**
  String get importWizardTileLeftOutSub;

  /// Tile of the review.
  ///
  /// In en, this message translates to:
  /// **'Contests replaced'**
  String get importWizardTileReplaced;

  /// Tile and outcome in the summary.
  ///
  /// In en, this message translates to:
  /// **'Replaced'**
  String get importWizardTileReplacedShort;

  /// Under a tile of the review.
  ///
  /// In en, this message translates to:
  /// **'Kept in place'**
  String get importWizardTileReplacedSub;

  /// Under a tile of the review.
  ///
  /// In en, this message translates to:
  /// **'Nothing written'**
  String get importWizardTileUnchangedSub;

  /// Tile of the review and the summary.
  ///
  /// In en, this message translates to:
  /// **'Participants updated'**
  String get importWizardTileUpdated;

  /// Under a tile of the review.
  ///
  /// In en, this message translates to:
  /// **'Names never change'**
  String get importWizardTileUpdatedSub;

  /// Heading of a group of tiles.
  ///
  /// In en, this message translates to:
  /// **'Contests'**
  String get importWizardTilesContests;

  /// Heading of a group of tiles.
  ///
  /// In en, this message translates to:
  /// **'Participants and scores'**
  String get importWizardTilesPeople;

  /// Heading of a group of tiles.
  ///
  /// In en, this message translates to:
  /// **'Participants'**
  String get importWizardTilesPilots;

  /// Button, breadcrumb and title of the page that imports GliderScore competitions.
  ///
  /// In en, this message translates to:
  /// **'Import from GliderScore'**
  String get importWizardTitle;

  /// Total of test pilots and unusable rows.
  ///
  /// In en, this message translates to:
  /// **'{count} left out'**
  String importWizardTotalLeftOut(int count);

  /// Total of pilots to add.
  ///
  /// In en, this message translates to:
  /// **'{count} new'**
  String importWizardTotalNew(int count);

  /// Total of participants that stay as they are.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 with no changes} other{{count} with no changes}}'**
  String importWizardTotalSame(int count);

  /// Total of pilots the director skips.
  ///
  /// In en, this message translates to:
  /// **'{count} skipped'**
  String importWizardTotalSkipped(int count);

  /// Total of participants to update.
  ///
  /// In en, this message translates to:
  /// **'{count} updated'**
  String importWizardTotalUpdated(int count);

  /// Banner title on the pilots step.
  ///
  /// In en, this message translates to:
  /// **'Only part of the pilot table could be read'**
  String get importWizardTruncatedTitle;

  /// Header status while an import is being prepared.
  ///
  /// In en, this message translates to:
  /// **'File is read-only · nothing written yet'**
  String get importWizardTrust;

  /// Header status after the import, with the time.
  ///
  /// In en, this message translates to:
  /// **'Import finished · {time}'**
  String importWizardTrustDone(String time);

  /// Short header status on narrow windows.
  ///
  /// In en, this message translates to:
  /// **'Nothing written yet'**
  String get importWizardTrustShort;

  /// Header status while the import writes.
  ///
  /// In en, this message translates to:
  /// **'Writing to this computer…'**
  String get importWizardTrustWriting;

  /// Note on a competition that is up to date.
  ///
  /// In en, this message translates to:
  /// **'Unchanged since you imported it as “{name}”. Nothing will be written.'**
  String importWizardUnchangedReason(String name);

  /// Value in the summary: participants the file gives no usable pilot for.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 test pilot or unusable row} other{{count} test pilots or unusable rows}}'**
  String importWizardUnusable(int count);

  /// State of a competition while the import writes.
  ///
  /// In en, this message translates to:
  /// **'Waiting'**
  String get importWizardWaiting;

  /// Heading of a section of the review.
  ///
  /// In en, this message translates to:
  /// **'Will be created'**
  String get importWizardWillCreate;

  /// Note on a competition imported before.
  ///
  /// In en, this message translates to:
  /// **'Will replace “{name}”, keeping its place in your list.'**
  String importWizardWillReplace(String name);

  /// Heading of a section of the review.
  ///
  /// In en, this message translates to:
  /// **'Will replace'**
  String get importWizardWillReplaceTitle;

  /// Banner title on the pilots step.
  ///
  /// In en, this message translates to:
  /// **'Importing without remembered links'**
  String get importWizardWithoutLinksTitle;

  /// Heading of a section of the review.
  ///
  /// In en, this message translates to:
  /// **'Won’t be imported'**
  String get importWizardWontImport;

  /// Line of the review; a list of pilot names.
  ///
  /// In en, this message translates to:
  /// **'Not imported, because of pilots skipped on the Pilots step: {pilots}.'**
  String importWizardWontPilot(String pilots);

  /// The word for what GliderScore holds, shown in bold in importWizardGlossary.
  ///
  /// In en, this message translates to:
  /// **'Competition'**
  String get importWizardWordCompetition;

  /// The word for what Soar Score holds, shown in bold in importWizardGlossary.
  ///
  /// In en, this message translates to:
  /// **'Contest'**
  String get importWizardWordContest;

  /// State of a competition while the import writes.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Writing…} =1{Writing 1 flight…} other{Writing {count} flights…}}'**
  String importWizardWriting(int count);

  /// State of a competition while the import writes.
  ///
  /// In en, this message translates to:
  /// **'Written'**
  String get importWizardWritten;

  /// Chip on the detail of a contest that was imported from GliderScore.
  ///
  /// In en, this message translates to:
  /// **'Imported from GliderScore'**
  String get importedChipLabel;

  /// Tooltip of the imported chip.
  ///
  /// In en, this message translates to:
  /// **'Imported from GliderScore on {date}'**
  String importedChipTooltip(String date);

  /// Banner text: what an imported contest holds and what importing again does.
  ///
  /// In en, this message translates to:
  /// **'The draw, scores, re-flights and retirements are as GliderScore held them when the file was made. Importing the competition again replaces them.'**
  String get importedContestNoteBody;

  /// Banner text on an imported draw without lanes.
  ///
  /// In en, this message translates to:
  /// **'GliderScore used no lanes, so none are set.'**
  String get importedContestNoteNoLanes;

  /// Title of the banner on a contest that was imported from GliderScore.
  ///
  /// In en, this message translates to:
  /// **'Imported from GliderScore on {date}'**
  String importedContestNoteTitle(String date);

  /// Chip on the contest detail pane marking an imported inspection copy.
  ///
  /// In en, this message translates to:
  /// **'Imported copy, not synced'**
  String get inspectionChipLabel;

  /// Notice on the contest detail pane of an imported inspection copy.
  ///
  /// In en, this message translates to:
  /// **'This contest was imported for inspection. It stays on this computer: nothing in it is sent to the service, whoever is signed in.'**
  String get inspectionNotice;

  /// Snack bar when copying an invitation link to the clipboard failed.
  ///
  /// In en, this message translates to:
  /// **'The link could not be copied.'**
  String get invitationsCopyFailed;

  /// Workspace invitations card text when some pilots have no invitation.
  ///
  /// In en, this message translates to:
  /// **'{have} of {total, plural, =1{1 pilot has} other{{total} pilots have}} a QR code. Sending creates the rest and emails the pilots who have an address.'**
  String invitationsCoverage(int have, int total);

  /// Workspace invitations card text when every pilot has an invitation.
  ///
  /// In en, this message translates to:
  /// **'{total, plural, =1{The pilot has} other{All {total} pilots have}} a QR code. Print the pilot cards to hand them out, or send again to email the link again.'**
  String invitationsCoverageAll(int total);

  /// Why Send invitations is off for a helper who is on no team.
  ///
  /// In en, this message translates to:
  /// **'Add this helper to a team to send an invitation.'**
  String get invitationsHelperNeedsTeam;

  /// Why Send invitations is off for a helper when teams are not enabled.
  ///
  /// In en, this message translates to:
  /// **'Turn on teams to invite helpers.'**
  String get invitationsHelperTeamsOff;

  /// Snack bar after a pilot's invitation link was copied.
  ///
  /// In en, this message translates to:
  /// **'Link copied.'**
  String get invitationsLinkCopied;

  /// Reason Copy and Send are off for a pilot whose link was replaced by another request and could not be reloaded.
  ///
  /// In en, this message translates to:
  /// **'This pilot’s link was changed by someone else. Reload the page to see the current one.'**
  String get invitationsLinkStale;

  /// Reason Copy is off for a pilot whose invitation exists but whose link cannot be rebuilt.
  ///
  /// In en, this message translates to:
  /// **'This pilot’s link can’t be shown now. Regenerate it to get a new one.'**
  String get invitationsLinkUnavailable;

  /// Reason Copy and Send are off for a pilot whose regeneration answer was lost.
  ///
  /// In en, this message translates to:
  /// **'This pilot’s link may have just been replaced. Regenerate again to get the current one.'**
  String get invitationsLinkUncertain;

  /// Shown when the workspace invitations card could not load.
  ///
  /// In en, this message translates to:
  /// **'The invitations could not be loaded. Check the connection and retry.'**
  String get invitationsLoadFailed;

  /// Shown while the workspace invitations card loads.
  ///
  /// In en, this message translates to:
  /// **'Loading invitations…'**
  String get invitationsLoading;

  /// Participants toolbar button that opens the invitations menu.
  ///
  /// In en, this message translates to:
  /// **'Invitations'**
  String get invitationsMenu;

  /// Participants invitations menu item that sends invitations to the selected pilots: creates links for those who have none and emails every pilot with an address.
  ///
  /// In en, this message translates to:
  /// **'Send invitations'**
  String get invitationsMenuSend;

  /// Participants invitations menu item with the number of selected pilots it sends to.
  ///
  /// In en, this message translates to:
  /// **'Send invitations ({count})'**
  String invitationsMenuSendCount(int count);

  /// Reason the copy link item is off: the pilot has no invitation.
  ///
  /// In en, this message translates to:
  /// **'This pilot has no invitation yet. Send one first.'**
  String get invitationsNoLinkYet;

  /// Workspace invitations card text when the contest has no pilots.
  ///
  /// In en, this message translates to:
  /// **'Add pilots to the contest to send invitations.'**
  String get invitationsNoPilots;

  /// Reason the invitations menu is off until the invitations were read.
  ///
  /// In en, this message translates to:
  /// **'Invitations are still loading.'**
  String get invitationsNotReady;

  /// Reason invitations cannot be sent: the device is offline.
  ///
  /// In en, this message translates to:
  /// **'You’re offline, so invitations can’t be sent now.'**
  String get invitationsOffline;

  /// Reason the invitations menu is off: the selection holds no pilot or helper.
  ///
  /// In en, this message translates to:
  /// **'Only pilots and helpers get invitations.'**
  String get invitationsOnlyPilots;

  /// Button on the workspace invitations card that opens the pilot cards report.
  ///
  /// In en, this message translates to:
  /// **'Open pilot cards'**
  String get invitationsOpenCards;

  /// What regenerating a pilot’s invitation link does.
  ///
  /// In en, this message translates to:
  /// **'The old link stops working at once: so do any QR code or email that carries it, and anyone using it is signed out of self-scoring. A new link is created, but it is not emailed. Use Send invitations to send it, and reprint the pilot card if you printed it.'**
  String get invitationsRegenerateBody;

  /// Confirm button of the regenerate link dialog.
  ///
  /// In en, this message translates to:
  /// **'Regenerate'**
  String get invitationsRegenerateConfirm;

  /// Snack bar when another request replaced a pilot’s link first and the list could not be reloaded.
  ///
  /// In en, this message translates to:
  /// **'{name}’s link was just changed by someone else, so nothing was replaced here. The list could not be reloaded; reload the page to see the current link.'**
  String invitationsRegenerateConflictNotLoadedSnack(String name);

  /// Snack bar when another request replaced a pilot’s link first and the list was reloaded.
  ///
  /// In en, this message translates to:
  /// **'{name}’s link was just changed by someone else, so nothing was replaced here. The list now shows the current link.'**
  String invitationsRegenerateConflictSnack(String name);

  /// Snack bar when regenerating a pilot’s invitation link failed.
  ///
  /// In en, this message translates to:
  /// **'The link could not be regenerated. The old link still works. Try again.'**
  String get invitationsRegenerateFailedSnack;

  /// Title of the dialog that confirms regenerating a pilot’s invitation link.
  ///
  /// In en, this message translates to:
  /// **'Regenerate the link for {name}?'**
  String invitationsRegenerateTitle(String name);

  /// Snack bar when the answer to regenerating a pilot’s link was lost.
  ///
  /// In en, this message translates to:
  /// **'No answer came back for {name}. The link may already have been replaced, so the old one may not work. Choose Regenerate again to get the current link.'**
  String invitationsRegenerateUncertainSnack(String name);

  /// Snack bar after a link was regenerated but the invitations could not be read back.
  ///
  /// In en, this message translates to:
  /// **'New link created for {name}, but the list could not be reloaded. Reload the page to see it. The old link no longer works.'**
  String invitationsRegeneratedNotLoadedSnack(String name);

  /// Snack bar after a pilot’s invitation link was regenerated.
  ///
  /// In en, this message translates to:
  /// **'New link created for {name}. The old link no longer works. Use Send invitations to send the new one.'**
  String invitationsRegeneratedSnack(String name);

  /// Button that closes the send result dialog.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get invitationsResultClose;

  /// Lead of the dialog listing the pilots who were not emailed.
  ///
  /// In en, this message translates to:
  /// **'The links and QR codes are ready. Copy these pilots\' links or print their cards to hand them over.'**
  String get invitationsResultLead;

  /// Heading above the pilots who were not emailed because the hourly limit was reached.
  ///
  /// In en, this message translates to:
  /// **'Hourly limit of emails reached. Send again later'**
  String get invitationsResultLimit;

  /// Heading above the pilots who have no email address in the send result.
  ///
  /// In en, this message translates to:
  /// **'No email address on file'**
  String get invitationsResultNoAddress;

  /// Heading above the pilots whose email the mail service refused or could not send.
  ///
  /// In en, this message translates to:
  /// **'Email not sent'**
  String get invitationsResultNotSent;

  /// Dialog text when the server could not send email at all after the links were created.
  ///
  /// In en, this message translates to:
  /// **'Email could not be sent right now, so nobody was emailed. The links and QR codes are ready: copy them or print the cards, or send again later.'**
  String get invitationsResultServiceDown;

  /// Title of the dialog after sending when some pilots could not be emailed.
  ///
  /// In en, this message translates to:
  /// **'Some pilots were not emailed'**
  String get invitationsResultTitle;

  /// Heading above the pilots whose email has an unknown outcome.
  ///
  /// In en, this message translates to:
  /// **'May or may not have been sent'**
  String get invitationsResultUnknown;

  /// Shown in the send result dialog for pilots whose names are not known, so they are still counted.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 pilot whose name could not be loaded} other{{count} pilots whose names could not be loaded}}'**
  String invitationsResultUnnamed(int count);

  /// Title of the workspace card that sends pilot invitations.
  ///
  /// In en, this message translates to:
  /// **'Pilot invitations'**
  String get invitationsSectionTitle;

  /// Reason the copy link item is off: not exactly one pilot selected.
  ///
  /// In en, this message translates to:
  /// **'Select one pilot to copy a link.'**
  String get invitationsSelectOne;

  /// Reason the invitations menu cannot send: nothing selected.
  ///
  /// In en, this message translates to:
  /// **'Select pilots to send invitations.'**
  String get invitationsSelectPilots;

  /// Note in the send invitations confirmation when some pilots were already emailed.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 of these pilots was emailed before and will be emailed again.} other{{count} of these pilots were emailed before and will be emailed again.}}'**
  String invitationsSendAgainNote(int count);

  /// Note in the send invitations confirmation about how the email is sent and that the link never depends on it.
  ///
  /// In en, this message translates to:
  /// **'Pilots with an email address on file are emailed their link from the notifications address. Replies to that address are not read. The link and QR code work whatever happens to the email.'**
  String get invitationsSendEmailNote;

  /// Snack bar after creating invitations failed.
  ///
  /// In en, this message translates to:
  /// **'The invitations could not be created. Nothing was sent. Try again.'**
  String get invitationsSendFailedSnack;

  /// Workspace button that sends invitations to the pilots who have none and emails those who have an address.
  ///
  /// In en, this message translates to:
  /// **'Send invitations ({count})'**
  String invitationsSendMissing(int count);

  /// Heading above the names of the pilots in the send invitations confirmation.
  ///
  /// In en, this message translates to:
  /// **'Sending to'**
  String get invitationsSendNamesTitle;

  /// Added to the snack bar after sending when some pilots have no email address, so only their link exists.
  ///
  /// In en, this message translates to:
  /// **' {count, plural, =1{1 pilot has no email address on file.} other{{count} pilots have no email address on file.}}'**
  String invitationsSentNoAddressNote(int count);

  /// Snack bar after invitations were created but could not be read back.
  ///
  /// In en, this message translates to:
  /// **'The invitations were created, but could not be loaded back. Reload the page to see them.'**
  String get invitationsSentNotLoadedSnack;

  /// Snack bar after invitations were sent: how many pilots were sent one and how many were emailed.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 invitation sent} other{{count} invitations sent}}. {emailed, plural, =0{Nobody was emailed.} =1{1 pilot emailed.} other{{emailed} pilots emailed.}}'**
  String invitationsSentSnack(int count, int emailed);

  /// Snack bar after sending when the outcome of some emails is unknown.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 invitation sent} other{{count} invitations sent}}. {emailed} confirmed emailed, {unknown} not confirmed: they may or may not have been emailed, so check before sending again.'**
  String invitationsSentUnconfirmedSnack(int count, int emailed, int unknown);

  /// Reason invitations cannot be sent: the internet is up but the server is unreachable.
  ///
  /// In en, this message translates to:
  /// **'The server can’t be reached, so invitations can’t be sent now.'**
  String get invitationsServerUnreachable;

  /// Loading text while checking sign-in.
  ///
  /// In en, this message translates to:
  /// **'Checking sign-in…'**
  String get landingCheckingSignIn;

  /// Continue button on the landing page.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get landingContinue;

  /// Continue offline button on the landing page.
  ///
  /// In en, this message translates to:
  /// **'Continue offline'**
  String get landingContinueOffline;

  /// Create account button on the landing page.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get landingCreateAccount;

  /// Button to add another entry row.
  ///
  /// In en, this message translates to:
  /// **'Add entry'**
  String get landingEditorAddEntry;

  /// Cancel button in the landing editor.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get landingEditorCancel;

  /// Section header for the entries list.
  ///
  /// In en, this message translates to:
  /// **'Entries'**
  String get landingEditorEntries;

  /// Label for the entry label field.
  ///
  /// In en, this message translates to:
  /// **'Label'**
  String get landingEditorEntryLabel;

  /// Label for the entry points field.
  ///
  /// In en, this message translates to:
  /// **'Points'**
  String get landingEditorEntryPoints;

  /// Label for the name field in the landing editor.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get landingEditorName;

  /// Tooltip for the remove-entry button.
  ///
  /// In en, this message translates to:
  /// **'Remove entry {n}'**
  String landingEditorRemoveEntry(int n);

  /// Save button in the landing editor.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get landingEditorSave;

  /// Label for the unit dropdown in the landing editor.
  ///
  /// In en, this message translates to:
  /// **'What the keys mean'**
  String get landingEditorUnitLabel;

  /// Help button on the landing page.
  ///
  /// In en, this message translates to:
  /// **'Help'**
  String get landingHelp;

  /// Note about offline contests (native only).
  ///
  /// In en, this message translates to:
  /// **'Offline contests stay on this device unless you publish them or sign in to enable synchronization.'**
  String get landingOfflineNote;

  /// Cancel button in the external site dialog.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get landingOpenExternalCancel;

  /// Content of the external site dialog.
  ///
  /// In en, this message translates to:
  /// **'You are about to leave Soar Score and open \"{label}\" in a new browser tab. Any unsaved local work is not affected.'**
  String landingOpenExternalContent(String label);

  /// Snack bar when opening a link fails.
  ///
  /// In en, this message translates to:
  /// **'Could not open \"{label}\".'**
  String landingOpenExternalFailed(String label);

  /// Open button in the external site dialog.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get landingOpenExternalOpen;

  /// Title of the external site confirmation dialog.
  ///
  /// In en, this message translates to:
  /// **'Opening external site'**
  String get landingOpenExternalTitle;

  /// Button that opens the Landings page to create a table.
  ///
  /// In en, this message translates to:
  /// **'Create a table in Landings'**
  String get landingPickerCreateTable;

  /// Chip for the table the draft uses now.
  ///
  /// In en, this message translates to:
  /// **'Current'**
  String get landingPickerCurrent;

  /// Note under the picker title.
  ///
  /// In en, this message translates to:
  /// **'Any table works for any discipline. Check the unit matches how your scorers measure.'**
  String get landingPickerNote;

  /// Heading above the table preview.
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get landingPickerPreview;

  /// Chip for the profile's default table.
  ///
  /// In en, this message translates to:
  /// **'Profile default'**
  String get landingPickerProfileDefault;

  /// Title of the landing table picker.
  ///
  /// In en, this message translates to:
  /// **'Choose a landing table'**
  String get landingPickerTitle;

  /// Button that picks the highlighted table.
  ///
  /// In en, this message translates to:
  /// **'Use this table'**
  String get landingPickerUse;

  /// Link to the public contest site.
  ///
  /// In en, this message translates to:
  /// **'Public contest site'**
  String get landingPublicSite;

  /// Retry button after a failed sign-in check.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get landingRetry;

  /// Sign in button on the landing page.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get landingSignIn;

  /// Title when the identity provider is unreachable.
  ///
  /// In en, this message translates to:
  /// **'Sign-in unavailable'**
  String get landingSignInUnavailable;

  /// Detail text when the identity provider is unreachable.
  ///
  /// In en, this message translates to:
  /// **'The identity provider is currently unreachable: {error}.'**
  String landingSignInUnavailableDetail(String error);

  /// Sign out button on the landing page.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get landingSignOut;

  /// Label showing the signed-in user.
  ///
  /// In en, this message translates to:
  /// **'Signed in as {name}'**
  String landingSignedInAs(String name);

  /// Tagline under the brand logo.
  ///
  /// In en, this message translates to:
  /// **'Manage and score RC sailplane soaring contests.'**
  String get landingTagline;

  /// Tooltip for the back arrow in the detail pane.
  ///
  /// In en, this message translates to:
  /// **'Back to landings'**
  String get landingsBackToLandings;

  /// Number of landing tables.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 table} other{{count} tables}}'**
  String landingsCount(int count);

  /// Button label for creating a copy of a landing table.
  ///
  /// In en, this message translates to:
  /// **'Create copy'**
  String get landingsCreateCopy;

  /// Cancel button in the delete confirmation dialog.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get landingsDeleteCancel;

  /// Confirm button in the delete confirmation dialog.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get landingsDeleteConfirm;

  /// Content of the delete confirmation dialog.
  ///
  /// In en, this message translates to:
  /// **'{name} will be removed.'**
  String landingsDeleteConfirmContent(String name);

  /// Title of the delete confirmation dialog.
  ///
  /// In en, this message translates to:
  /// **'Delete landing table?'**
  String get landingsDeleteConfirmTitle;

  /// Tooltip for the delete button.
  ///
  /// In en, this message translates to:
  /// **'Delete {name}'**
  String landingsDeleteTooltip(String name);

  /// Empty state when no tables exist.
  ///
  /// In en, this message translates to:
  /// **'No landing tables yet.'**
  String get landingsEmpty;

  /// Number of entries in a landing table.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 entry} other{{count} entries}}'**
  String landingsEntries(int count);

  /// Column heading for entry labels.
  ///
  /// In en, this message translates to:
  /// **'Label'**
  String get landingsLabelHeading;

  /// Error title when landing tables fail to load.
  ///
  /// In en, this message translates to:
  /// **'Landing tables could not be loaded.'**
  String get landingsLoadFailed;

  /// Loading indicator label.
  ///
  /// In en, this message translates to:
  /// **'Loading landing tables'**
  String get landingsLoading;

  /// Reason a table in use cannot be deleted.
  ///
  /// In en, this message translates to:
  /// **'Locked: a contest uses this table, so it cannot be removed.'**
  String get landingsLockedInUse;

  /// Notice under a locked table.
  ///
  /// In en, this message translates to:
  /// **'{reason} A table never changes; create a copy to make a different one.'**
  String landingsLockedNote(String reason);

  /// Reason a system table cannot be deleted.
  ///
  /// In en, this message translates to:
  /// **'System tables are read-only and cannot be removed.'**
  String get landingsLockedSystem;

  /// Column heading for entry points.
  ///
  /// In en, this message translates to:
  /// **'Points'**
  String get landingsPointsHeading;

  /// Label for a system landing table.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get landingsSystem;

  /// Title of the Landings page list pane.
  ///
  /// In en, this message translates to:
  /// **'Landings'**
  String get landingsTitle;

  /// Landing input unit: feet.
  ///
  /// In en, this message translates to:
  /// **'Feet'**
  String get landingsUnitFeet;

  /// Landing input unit: meters.
  ///
  /// In en, this message translates to:
  /// **'Meters'**
  String get landingsUnitMeters;

  /// Landing input unit: points.
  ///
  /// In en, this message translates to:
  /// **'Points'**
  String get landingsUnitPoints;

  /// Label for a director-owned landing table.
  ///
  /// In en, this message translates to:
  /// **'Yours'**
  String get landingsYours;

  /// Contest lifecycle state "completed".
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get lifecycleCompleted;

  /// Contest lifecycle state "configuring".
  ///
  /// In en, this message translates to:
  /// **'Configuring'**
  String get lifecycleConfiguring;

  /// Contest lifecycle state "created".
  ///
  /// In en, this message translates to:
  /// **'Created'**
  String get lifecycleCreated;

  /// Contest lifecycle state "ready".
  ///
  /// In en, this message translates to:
  /// **'Ready'**
  String get lifecycleReady;

  /// Contest lifecycle state "running".
  ///
  /// In en, this message translates to:
  /// **'Running'**
  String get lifecycleRunning;

  /// Name of the de locale in the locale choice.
  ///
  /// In en, this message translates to:
  /// **'German'**
  String get localeDe;

  /// Explains the locale card on the Settings page.
  ///
  /// In en, this message translates to:
  /// **'Sets the language and how dates and numbers are written for you. This follows your account.'**
  String get localeDescription;

  /// Choice that clears the preferred locale so the device decides.
  ///
  /// In en, this message translates to:
  /// **'Use this device\'s language'**
  String get localeDevice;

  /// Name of the en-US locale in the locale choice.
  ///
  /// In en, this message translates to:
  /// **'English (United States)'**
  String get localeEnUs;

  /// Name of the es locale in the locale choice.
  ///
  /// In en, this message translates to:
  /// **'Spanish'**
  String get localeEs;

  /// Name of the fr locale in the locale choice.
  ///
  /// In en, this message translates to:
  /// **'French'**
  String get localeFr;

  /// Heading of the Settings card that sets the preferred locale.
  ///
  /// In en, this message translates to:
  /// **'Language and formats'**
  String get localeHeading;

  /// Name of the it locale in the locale choice.
  ///
  /// In en, this message translates to:
  /// **'Italian'**
  String get localeIt;

  /// Label of the locale choice on the Settings page.
  ///
  /// In en, this message translates to:
  /// **'Language and format'**
  String get localeLabel;

  /// Snackbar shown when the preferred locale could not be stored.
  ///
  /// In en, this message translates to:
  /// **'The language could not be saved. It applies until you close the app.'**
  String get localeSaveFailed;

  /// Why adding or redrawing rounds is off while the contest is locked.
  ///
  /// In en, this message translates to:
  /// **'Administration is locked. Unlock the contest to add or redraw rounds.'**
  String get matrixActionLocked;

  /// Why adding or redrawing rounds is off before the first draw or after completion.
  ///
  /// In en, this message translates to:
  /// **'Rounds can be added or redrawn from the first draw until the contest is complete.'**
  String get matrixActionNotEditable;

  /// Reason the draw button is off while there is a conflict.
  ///
  /// In en, this message translates to:
  /// **'Reload the contest before drawing.'**
  String get matrixActionReload;

  /// Submit button of the add rounds form.
  ///
  /// In en, this message translates to:
  /// **'Add rounds'**
  String get matrixAddAction;

  /// Submit button of the add rounds form while it works.
  ///
  /// In en, this message translates to:
  /// **'Adding rounds…'**
  String get matrixAddActionBusy;

  /// Title of the confirmation before rounds are added.
  ///
  /// In en, this message translates to:
  /// **'Add rounds?'**
  String get matrixAddConfirmTitle;

  /// Intro of the add rounds form.
  ///
  /// In en, this message translates to:
  /// **'The new rounds continue after round {last}. Pilots who already met are kept apart as in the first draw, and the fairness summary counts every round. Retired pilots are not drawn.'**
  String matrixAddIntro(int last);

  /// Button on the Matrix page that adds rounds after the last one.
  ///
  /// In en, this message translates to:
  /// **'Add rounds'**
  String get matrixAddRoundsButton;

  /// Note under the rounds field of the add rounds form.
  ///
  /// In en, this message translates to:
  /// **'Draws {span}.'**
  String matrixAddRoundsNote(String span);

  /// Heading of the form that adds rounds.
  ///
  /// In en, this message translates to:
  /// **'Add rounds'**
  String get matrixAddTitle;

  /// Help when additional pilot info is on.
  ///
  /// In en, this message translates to:
  /// **'Adds a column for each item you tick'**
  String get matrixAdditionalChosenHelp;

  /// Help when additional pilot info is off.
  ///
  /// In en, this message translates to:
  /// **'Club, FAI ID and National ID columns'**
  String get matrixAdditionalDefaultHelp;

  /// Label of the additional pilot info option.
  ///
  /// In en, this message translates to:
  /// **'Additional pilot info'**
  String get matrixAdditionalInfo;

  /// Note when the additional columns are kept during compact mode.
  ///
  /// In en, this message translates to:
  /// **'Kept as set. They apply again when Compact mode is off.'**
  String get matrixAdditionalKept;

  /// Help when additional pilot info is unavailable.
  ///
  /// In en, this message translates to:
  /// **'Not available in compact mode'**
  String get matrixAdditionalUnavailable;

  /// Snackbar when the advanced section choice cannot be saved.
  ///
  /// In en, this message translates to:
  /// **'The section choice could not be saved. It applies until you close the app.'**
  String get matrixAdvancedSaveFailed;

  /// Subtitle of the advanced section.
  ///
  /// In en, this message translates to:
  /// **'Random seed, attempts per round, seed count'**
  String get matrixAdvancedSubtitle;

  /// Title of the advanced section.
  ///
  /// In en, this message translates to:
  /// **'Advanced'**
  String get matrixAdvancedTitle;

  /// Filter option for every team.
  ///
  /// In en, this message translates to:
  /// **'All teams'**
  String get matrixAllTeams;

  /// Help of the attempts-per-round field.
  ///
  /// In en, this message translates to:
  /// **'Groupings the server tries for each round. More attempts can improve fairness.'**
  String get matrixAttemptsHelp;

  /// Label of the attempts-per-round field.
  ///
  /// In en, this message translates to:
  /// **'Attempts per round'**
  String get matrixAttemptsLabel;

  /// Label of the back-to-back row.
  ///
  /// In en, this message translates to:
  /// **'Back-to-back flights'**
  String get matrixBackToBackLabel;

  /// Note when back-to-back flights are avoided.
  ///
  /// In en, this message translates to:
  /// **'No pilot flies the last group of one round and the first group of the next.'**
  String get matrixBackToBackOffNote;

  /// Button that leaves the add rounds or redraw form.
  ///
  /// In en, this message translates to:
  /// **'Back to matrix'**
  String get matrixBackToMatrix;

  /// Visible label of a link to Configuration.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get matrixChange;

  /// Semantics label of a link to Configuration.
  ///
  /// In en, this message translates to:
  /// **'Change {label} in Configuration'**
  String matrixChangeInConfig(String label);

  /// Tooltip of the clear-highlight button.
  ///
  /// In en, this message translates to:
  /// **'Clear highlight (Esc)'**
  String get matrixClearHighlight;

  /// Tooltip of the clear-search button.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get matrixClearSearch;

  /// Tooltip of the clear-team-filter button.
  ///
  /// In en, this message translates to:
  /// **'Clear team filter'**
  String get matrixClearTeamFilter;

  /// Label of the club column option.
  ///
  /// In en, this message translates to:
  /// **'Club'**
  String get matrixClub;

  /// Heading of the draw matrix column group.
  ///
  /// In en, this message translates to:
  /// **'Columns'**
  String get matrixColumns;

  /// Help for the compact mode option.
  ///
  /// In en, this message translates to:
  /// **'Two columns per page, 9 pt text'**
  String get matrixCompactHelp;

  /// Label of the compact mode option.
  ///
  /// In en, this message translates to:
  /// **'Compact mode'**
  String get matrixCompactMode;

  /// Title of the banner when configuration changed after a draw.
  ///
  /// In en, this message translates to:
  /// **'Configuration changed since this draw'**
  String get matrixConfigChangedBanner;

  /// Heading of the read-only configuration rows.
  ///
  /// In en, this message translates to:
  /// **'From contest configuration'**
  String get matrixConfigFromTitle;

  /// Note under the read-only configuration rows.
  ///
  /// In en, this message translates to:
  /// **'Read-only here. Change these in Configuration.'**
  String get matrixConfigReadOnlyNote;

  /// Label of the configuration revision row.
  ///
  /// In en, this message translates to:
  /// **'Configuration revision'**
  String get matrixConfigRevisionLabel;

  /// Warning in the add rounds confirmation.
  ///
  /// In en, this message translates to:
  /// **'Rounds can be added again later. The new rounds can be redrawn until they have scores.'**
  String get matrixConfirmAddNote;

  /// Confirmation line naming the rounds that are added.
  ///
  /// In en, this message translates to:
  /// **'Adds {span}'**
  String matrixConfirmAdds(String span);

  /// Button that closes the add rounds or redraw confirmation without changing anything.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get matrixConfirmCancel;

  /// Confirmation line with the configuration revision; revision is a number or a dash.
  ///
  /// In en, this message translates to:
  /// **'Configuration revision {revision}'**
  String matrixConfirmConfiguration(String revision);

  /// Confirmation line with the groups of each drawn round and their sizes.
  ///
  /// In en, this message translates to:
  /// **'{groups} groups per round ({sizes} pilots)'**
  String matrixConfirmGroups(int groups, String sizes);

  /// Confirmation line with the number of pilots who are drawn.
  ///
  /// In en, this message translates to:
  /// **'{count} scoring pilots'**
  String matrixConfirmPilots(int count);

  /// Warning in the redraw confirmation.
  ///
  /// In en, this message translates to:
  /// **'The replaced rounds can’t be restored. Rounds with scores are not touched.'**
  String get matrixConfirmRedrawNote;

  /// Confirmation line naming the rounds that are replaced.
  ///
  /// In en, this message translates to:
  /// **'Redraws {span}'**
  String matrixConfirmReplaces(String span);

  /// Confirmation line with the revision of the matrix that is changed.
  ///
  /// In en, this message translates to:
  /// **'Current matrix revision {revision}'**
  String matrixConfirmRevision(int revision);

  /// Body of the conflict banner for the first draw.
  ///
  /// In en, this message translates to:
  /// **'A matrix has already been drawn for this contest, or the contest can no longer be drawn. Reload to see the current state. Your values stay until you reload.'**
  String get matrixConflictFirstBody;

  /// Title of the conflict banner.
  ///
  /// In en, this message translates to:
  /// **'This contest changed on the server'**
  String get matrixConflictTitle;

  /// Banner text under matrixContestSavedTitle.
  ///
  /// In en, this message translates to:
  /// **'The matrix isn’t drawn yet. Check the values below and draw it here.'**
  String get matrixContestSavedBody;

  /// Banner title on the matrix page when the draw started by the wizard did not finish.
  ///
  /// In en, this message translates to:
  /// **'Your contest is saved'**
  String get matrixContestSavedTitle;

  /// Suffix of a round or group row that continues on this page.
  ///
  /// In en, this message translates to:
  /// **' (continued)'**
  String get matrixContinued;

  /// Tooltip of the copy-seed button.
  ///
  /// In en, this message translates to:
  /// **'Copy random seed'**
  String get matrixCopySeedTooltip;

  /// Label in the draw details.
  ///
  /// In en, this message translates to:
  /// **'Algorithm'**
  String get matrixDetailAlgorithm;

  /// Label in the draw details.
  ///
  /// In en, this message translates to:
  /// **'Configuration revision'**
  String get matrixDetailConfigurationRevision;

  /// Label in the draw details.
  ///
  /// In en, this message translates to:
  /// **'Drawn'**
  String get matrixDetailDrawn;

  /// Label in the draw details.
  ///
  /// In en, this message translates to:
  /// **'Matrix revision'**
  String get matrixDetailMatrixRevision;

  /// Label in the draw details.
  ///
  /// In en, this message translates to:
  /// **'Random seed'**
  String get matrixDetailRandomSeed;

  /// Count when pilots fly more than once.
  ///
  /// In en, this message translates to:
  /// **'{distinct} of {total}'**
  String matrixDistinctOf(int distinct, int total);

  /// First-draw button label.
  ///
  /// In en, this message translates to:
  /// **'Draw matrix'**
  String get matrixDrawAction;

  /// First-draw button label while drawing.
  ///
  /// In en, this message translates to:
  /// **'Drawing matrix…'**
  String get matrixDrawActionBusy;

  /// Confirm button of the first-draw confirmation.
  ///
  /// In en, this message translates to:
  /// **'Draw matrix'**
  String get matrixDrawConfirmAction;

  /// Groups line of the first-draw confirmation.
  ///
  /// In en, this message translates to:
  /// **'{groups} groups per round ({sizes} pilots)'**
  String matrixDrawConfirmGroups(int groups, String sizes);

  /// Note when the draw assigns pilot numbers.
  ///
  /// In en, this message translates to:
  /// **'Contest pilot numbers are assigned by this draw.'**
  String get matrixDrawConfirmNumbers;

  /// Rounds line of the first-draw confirmation.
  ///
  /// In en, this message translates to:
  /// **'{count} {rounds}'**
  String matrixDrawConfirmRounds(int count, String rounds);

  /// Rounds word for a first draw.
  ///
  /// In en, this message translates to:
  /// **'rounds'**
  String get matrixDrawConfirmRoundsWord;

  /// Rounds word for a seeded first draw.
  ///
  /// In en, this message translates to:
  /// **'preliminary seeded rounds'**
  String get matrixDrawConfirmSeededRounds;

  /// Title of the first-draw confirmation.
  ///
  /// In en, this message translates to:
  /// **'Draw the matrix?'**
  String get matrixDrawConfirmTitle;

  /// Warning of the first-draw confirmation.
  ///
  /// In en, this message translates to:
  /// **'The matrix can’t be undone. Unscored rounds can be redrawn afterwards.'**
  String get matrixDrawConfirmWarning;

  /// Semantics label of the fairness panel.
  ///
  /// In en, this message translates to:
  /// **'Draw details'**
  String get matrixDrawDetails;

  /// Heading of the first-draw form.
  ///
  /// In en, this message translates to:
  /// **'Draw the first matrix'**
  String get matrixDrawFirstTitle;

  /// Snackbar after the first draw.
  ///
  /// In en, this message translates to:
  /// **'Matrix drawn.'**
  String get matrixDrawn;

  /// Body of the banner that says the contest configuration changed since the draw.
  ///
  /// In en, this message translates to:
  /// **'{differences} The matrix is unchanged. Redraw the unscored rounds to apply these changes; rounds with scores keep their draw.'**
  String matrixDriftBanner(String differences);

  /// Body of the configuration-changed banner when redrawing is not possible.
  ///
  /// In en, this message translates to:
  /// **'{differences} The matrix is unchanged. {reason}'**
  String matrixDriftBannerBlocked(String differences, String reason);

  /// Semantics for a round that starts a drop.
  ///
  /// In en, this message translates to:
  /// **'Drop {dropNumber} starts after this round'**
  String matrixDropSemantics(int dropNumber);

  /// Tooltip for a round that starts a drop.
  ///
  /// In en, this message translates to:
  /// **'Drop {dropNumber}: the lowest round score is dropped once this round is complete'**
  String matrixDropTooltip(int dropNumber);

  /// Chip on a field that differs from its configured value.
  ///
  /// In en, this message translates to:
  /// **'Edited'**
  String get matrixEdited;

  /// Body of the draw-error list.
  ///
  /// In en, this message translates to:
  /// **'Your values are kept. Nothing was drawn.'**
  String get matrixErrorsKept;

  /// Tooltip explaining the exactly-once check.
  ///
  /// In en, this message translates to:
  /// **'Every scoring pilot appears exactly once in this round'**
  String get matrixExactlyOnce;

  /// Label of the FAI ID column option.
  ///
  /// In en, this message translates to:
  /// **'FAI ID'**
  String get matrixFaiId;

  /// Compact fairness score line.
  ///
  /// In en, this message translates to:
  /// **'Fairness {score}'**
  String matrixFairnessCompact(String score);

  /// Compact fairness statistics line.
  ///
  /// In en, this message translates to:
  /// **'{unmet} unmet pairs · max {maxRepeats}× · MAD {mad}'**
  String matrixFairnessCompactStats(
    String unmet,
    String maxRepeats,
    String mad,
  );

  /// Title of the pairs histogram.
  ///
  /// In en, this message translates to:
  /// **'Pilot pairs by number of meetings'**
  String get matrixFairnessPairsTitle;

  /// Note under the fairness score.
  ///
  /// In en, this message translates to:
  /// **'0% is the average of random draws, 100% is the best possible.'**
  String get matrixFairnessScale;

  /// Heading of the fairness score.
  ///
  /// In en, this message translates to:
  /// **'FAIRNESS SCORE'**
  String get matrixFairnessScore;

  /// Search hint when pilot numbers are hidden.
  ///
  /// In en, this message translates to:
  /// **'Find pilot by name'**
  String get matrixFindName;

  /// Search hint when pilot numbers are shown.
  ///
  /// In en, this message translates to:
  /// **'Find pilot by name or number'**
  String get matrixFindNameOrNumber;

  /// Title of the draw-error list when fields must be fixed.
  ///
  /// In en, this message translates to:
  /// **'Fix {count} field{plural} before drawing'**
  String matrixFixFields(int count, String plural);

  /// Semantics label of a grid cell.
  ///
  /// In en, this message translates to:
  /// **'Round {round}, group {group}, {count} pilots'**
  String matrixGridCellSemantics(int round, String group, int count);

  /// Column heading of the matrix grid.
  ///
  /// In en, this message translates to:
  /// **'Groups'**
  String get matrixGridGroups;

  /// Semantics label of the matrix grid.
  ///
  /// In en, this message translates to:
  /// **'Matrix grid, scrolls in both directions'**
  String get matrixGridLabel;

  /// Group size when all groups are the same size.
  ///
  /// In en, this message translates to:
  /// **'{count} pilots'**
  String matrixGridPilots(int count);

  /// Group size when groups vary.
  ///
  /// In en, this message translates to:
  /// **'up to {count} pilots'**
  String matrixGridUpToPilots(int count);

  /// Heading of one group in the preview.
  ///
  /// In en, this message translates to:
  /// **'Group {letter}'**
  String matrixGroupLabel(String letter);

  /// Note of the team-protection minimum.
  ///
  /// In en, this message translates to:
  /// **'Minimum {min} groups. Team protection keeps teammates apart, and the largest team{team} has {min} scoring pilots.'**
  String matrixGroupMinimum(int min, String team);

  /// Pilot count of one group in the preview.
  ///
  /// In en, this message translates to:
  /// **'{count} pilot{plural}'**
  String matrixGroupPilots(int count, String plural);

  /// Heading of a group row in the draw matrix.
  ///
  /// In en, this message translates to:
  /// **'Group {label}'**
  String matrixGroupRow(String label);

  /// Note of the seeded preliminary rounds.
  ///
  /// In en, this message translates to:
  /// **'Seeded Man on Man: only the {rounds} preliminary rounds are drawn now. Seeded rounds are drawn later from the preliminary results.'**
  String matrixGroupSeeded(int rounds);

  /// Group size in the draw matrix row heading.
  ///
  /// In en, this message translates to:
  /// **'{size} {word}'**
  String matrixGroupSize(int size, String word);

  /// Title when no groups are entered yet.
  ///
  /// In en, this message translates to:
  /// **'Enter groups per round to see the group sizes.'**
  String get matrixGroupSizesEnter;

  /// Title when there are more groups than pilots.
  ///
  /// In en, this message translates to:
  /// **'More groups than scoring pilots'**
  String get matrixGroupSizesMore;

  /// Title of the group-size preview.
  ///
  /// In en, this message translates to:
  /// **'{groups} group{groupsPlural}: {sizes} pilot{pilotsPlural}'**
  String matrixGroupSizesTitle(
    int groups,
    String groupsPlural,
    String sizes,
    String pilotsPlural,
  );

  /// One problem in the draw error list.
  ///
  /// In en, this message translates to:
  /// **'Groups per round: {error}'**
  String matrixGroupsErrorLabel(String error);

  /// Note under the groups field when it is filled from the current matrix.
  ///
  /// In en, this message translates to:
  /// **'From round {round} of the current matrix.'**
  String matrixGroupsFromRound(int round);

  /// Label of the groups field.
  ///
  /// In en, this message translates to:
  /// **'Groups per round'**
  String get matrixGroupsLabel;

  /// Groups value text.
  ///
  /// In en, this message translates to:
  /// **'{count} groups per round'**
  String matrixGroupsText(int count);

  /// Button to hide the fairness summary.
  ///
  /// In en, this message translates to:
  /// **'Hide summary'**
  String get matrixHideSummary;

  /// Action to jump to the first pilot match.
  ///
  /// In en, this message translates to:
  /// **'Jump to first'**
  String get matrixJumpFirst;

  /// Label of the lane mode row.
  ///
  /// In en, this message translates to:
  /// **'Lane mode'**
  String get matrixLaneModeLabel;

  /// Lane mode value: none.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get matrixLaneNone;

  /// Note for the none lane mode.
  ///
  /// In en, this message translates to:
  /// **'Pilots are not given lanes.'**
  String get matrixLaneNoneNote;

  /// Lane mode value: random.
  ///
  /// In en, this message translates to:
  /// **'Random'**
  String get matrixLaneRandom;

  /// Note for the random lane mode.
  ///
  /// In en, this message translates to:
  /// **'Each pilot gets a lane in every group.'**
  String get matrixLaneRandomNote;

  /// Label of the lane uniformity figure.
  ///
  /// In en, this message translates to:
  /// **'Lane uniformity'**
  String get matrixLaneUniformityLabel;

  /// Sub of the lane uniformity figure.
  ///
  /// In en, this message translates to:
  /// **'spread of lane use, lower is more even; lanes are random within each group'**
  String get matrixLaneUniformitySub;

  /// Live region when a query has matches.
  ///
  /// In en, this message translates to:
  /// **'{count} pilots match.'**
  String matrixLiveMatches(int count);

  /// Live region when a query has no matches.
  ///
  /// In en, this message translates to:
  /// **'No pilot matches.'**
  String get matrixLiveNoMatches;

  /// Live region when a pilot is selected.
  ///
  /// In en, this message translates to:
  /// **'{name} highlighted in {rounds} rounds. Opponent panel open.'**
  String matrixLiveSelected(String name, int rounds);

  /// Live region when a team filter is active.
  ///
  /// In en, this message translates to:
  /// **'Showing {name} only: {count} pilots in each round.'**
  String matrixLiveTeamFilter(String name, int count);

  /// Title of the load-failure state.
  ///
  /// In en, this message translates to:
  /// **'The matrix could not be loaded.'**
  String get matrixLoadFailed;

  /// Text while the matrix loads.
  ///
  /// In en, this message translates to:
  /// **'Loading matrix…'**
  String get matrixLoading;

  /// Semantics label while the matrix loads.
  ///
  /// In en, this message translates to:
  /// **'Loading matrix'**
  String get matrixLoadingLabel;

  /// Label of the max repeats figure.
  ///
  /// In en, this message translates to:
  /// **'Max repeats'**
  String get matrixMaxRepeatsLabel;

  /// Sub of the max repeats figure.
  ///
  /// In en, this message translates to:
  /// **'most meetings of one pair'**
  String get matrixMaxRepeatsSub;

  /// Mean absolute deviation line of the histogram.
  ///
  /// In en, this message translates to:
  /// **'Mean absolute deviation {value}'**
  String matrixMeanAbsDeviation(String value);

  /// Sub when the pilot meets everyone.
  ///
  /// In en, this message translates to:
  /// **'Meets every other pilot at least once.'**
  String get matrixMeetsAll;

  /// Why a group the pilot is already part of cannot be chosen.
  ///
  /// In en, this message translates to:
  /// **'The pilot already flies in this group in round {round}.'**
  String matrixMoveBlockAlready(int round);

  /// Why the pilot's current group cannot be chosen.
  ///
  /// In en, this message translates to:
  /// **'The pilot flies in this group now.'**
  String get matrixMoveBlockCurrent;

  /// Why a locked group cannot be chosen.
  ///
  /// In en, this message translates to:
  /// **'This group is locked. Unlock the group first.'**
  String get matrixMoveBlockGroupLocked;

  /// Why a group of a locked round cannot be chosen.
  ///
  /// In en, this message translates to:
  /// **'This round is locked. Unlock the round first.'**
  String get matrixMoveBlockRoundLocked;

  /// Why a group with a teammate cannot be chosen when team protection is on.
  ///
  /// In en, this message translates to:
  /// **'Team protection is on and a teammate flies in this group.'**
  String get matrixMoveBlockTeam;

  /// Button that closes the move dialog.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get matrixMoveCancel;

  /// Shown in the move dialog when the server says the matrix changed.
  ///
  /// In en, this message translates to:
  /// **'The matrix or the contest changed since this page loaded. Nothing was moved. Reload to see the current matrix.'**
  String get matrixMoveChanged;

  /// Snackbar while the scores are read before the move dialog opens.
  ///
  /// In en, this message translates to:
  /// **'Checking scores…'**
  String get matrixMoveChecking;

  /// Button that moves the pilot.
  ///
  /// In en, this message translates to:
  /// **'Move pilot'**
  String get matrixMoveConfirm;

  /// Button that moves a pilot whose flight has a score.
  ///
  /// In en, this message translates to:
  /// **'Discard score and move'**
  String get matrixMoveConfirmDiscard;

  /// Where the pilot flies now, in the move dialog.
  ///
  /// In en, this message translates to:
  /// **'Now flying round {round}, group {group}.'**
  String matrixMoveFrom(int round, String group);

  /// Where the pilot flies now when the contest has lanes, in the move dialog.
  ///
  /// In en, this message translates to:
  /// **'Now flying round {round}, group {group}, lane {lane}.'**
  String matrixMoveFromLane(int round, String group, int lane);

  /// Heading of the group list in the move dialog.
  ///
  /// In en, this message translates to:
  /// **'Move to group'**
  String get matrixMoveGroupHeading;

  /// One group in the move dialog.
  ///
  /// In en, this message translates to:
  /// **'Group {group}'**
  String matrixMoveGroupLabel(String group);

  /// Error when no group is chosen in the move dialog.
  ///
  /// In en, this message translates to:
  /// **'Choose a group to move the pilot to.'**
  String get matrixMoveGroupRequired;

  /// Label of the lane picker in the move dialog.
  ///
  /// In en, this message translates to:
  /// **'Lane'**
  String get matrixMoveLane;

  /// One free lane in the lane picker.
  ///
  /// In en, this message translates to:
  /// **'Lane {lane}'**
  String matrixMoveLaneFree(int lane);

  /// Error when no lane is chosen in the move dialog.
  ///
  /// In en, this message translates to:
  /// **'Choose a lane.'**
  String get matrixMoveLaneRequired;

  /// One taken lane in the lane picker.
  ///
  /// In en, this message translates to:
  /// **'Lane {lane}, taken by {name}'**
  String matrixMoveLaneTaken(int lane, String name);

  /// Why moving a pilot is off while the contest is locked.
  ///
  /// In en, this message translates to:
  /// **'Administration is locked. Unlock the contest to move a pilot.'**
  String get matrixMoveLocked;

  /// Menu item and accessibility action that moves a pilot to another group.
  ///
  /// In en, this message translates to:
  /// **'Move'**
  String get matrixMoveMenu;

  /// Shown in the move dialog when the server cannot be reached.
  ///
  /// In en, this message translates to:
  /// **'Soar Score can\'t reach the server. Nothing was moved. Try again.'**
  String get matrixMoveNetwork;

  /// Why moving a pilot is off before the first draw or after completion.
  ///
  /// In en, this message translates to:
  /// **'Pilots can be moved once the matrix is drawn and until the contest is complete.'**
  String get matrixMoveNotEditable;

  /// Mark on a group that is allowed but a poor place to move a pilot to.
  ///
  /// In en, this message translates to:
  /// **'Not ideal'**
  String get matrixMoveNotIdeal;

  /// Why a group is not ideal as a move target.
  ///
  /// In en, this message translates to:
  /// **'Pilots in this group already have scores.'**
  String get matrixMoveReasonHasScores;

  /// Help under the reason field in the move dialog.
  ///
  /// In en, this message translates to:
  /// **'Required. Kept with the move in the history.'**
  String get matrixMoveReasonHelp;

  /// Label of the reason field in the move dialog.
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get matrixMoveReasonLabel;

  /// Error when the move reason is empty.
  ///
  /// In en, this message translates to:
  /// **'Enter a reason.'**
  String get matrixMoveReasonRequired;

  /// Why a group is not ideal as a move target.
  ///
  /// In en, this message translates to:
  /// **'This round appears to be completed.'**
  String get matrixMoveReasonRoundCompleted;

  /// Why a group is not ideal as a move target.
  ///
  /// In en, this message translates to:
  /// **'A teammate flies in this group.'**
  String get matrixMoveReasonTeammate;

  /// Mark on a group that is a good place to move a pilot to.
  ///
  /// In en, this message translates to:
  /// **'Recommended'**
  String get matrixMoveRecommended;

  /// Button that reloads the matrix after a move was refused because it changed.
  ///
  /// In en, this message translates to:
  /// **'Reload'**
  String get matrixMoveReload;

  /// Label of the round picker in the move dialog.
  ///
  /// In en, this message translates to:
  /// **'Round'**
  String get matrixMoveRound;

  /// One round in the move dialog's round picker.
  ///
  /// In en, this message translates to:
  /// **'Round {round}'**
  String matrixMoveRoundOption(int round);

  /// Warning in the move dialog when the pilot's flight has a score.
  ///
  /// In en, this message translates to:
  /// **'This flight has a score. Moving the pilot discards it: the score stays in the history as a reset and no longer counts. This is not the standard way to correct a flight, so check that you want this before you continue.'**
  String get matrixMoveScoredWarning;

  /// Snackbar when the scores could not be read before a move.
  ///
  /// In en, this message translates to:
  /// **'The scores could not be checked, so the pilot was not moved. {error}'**
  String matrixMoveScoresFailed(String error);

  /// Why a pilot cannot be moved out of a locked group.
  ///
  /// In en, this message translates to:
  /// **'The pilot\'s group is locked. Unlock the group before moving the pilot.'**
  String get matrixMoveSourceGroupLocked;

  /// Why a retired pilot cannot be moved.
  ///
  /// In en, this message translates to:
  /// **'This pilot has retired and cannot be moved.'**
  String get matrixMoveSourceRetired;

  /// Why a pilot with a locked score cannot be moved.
  ///
  /// In en, this message translates to:
  /// **'The pilot\'s score is locked. Unlock the score before moving the pilot.'**
  String get matrixMoveSourceScoreLocked;

  /// Title of the dialog that moves a pilot.
  ///
  /// In en, this message translates to:
  /// **'Move {name}'**
  String matrixMoveTitle(String name);

  /// Shown on the button while the move is sent.
  ///
  /// In en, this message translates to:
  /// **'Moving…'**
  String get matrixMoveWorking;

  /// Heading in the pilot panel of the moves of the pilot.
  ///
  /// In en, this message translates to:
  /// **'Moves'**
  String get matrixMovedHeading;

  /// Label on a pilot in the grid whom a director moved.
  ///
  /// In en, this message translates to:
  /// **'Moved'**
  String get matrixMovedLabel;

  /// One move of the pilot in the pilot panel, with the reason.
  ///
  /// In en, this message translates to:
  /// **'Round {round}: {reason}'**
  String matrixMovedLine(int round, String reason);

  /// Label of the National ID column option.
  ///
  /// In en, this message translates to:
  /// **'National ID'**
  String get matrixNationalId;

  /// Semantics label of an attention list.
  ///
  /// In en, this message translates to:
  /// **'Needs attention'**
  String get matrixNeedsAttention;

  /// Body of the network-failure banner for the first draw.
  ///
  /// In en, this message translates to:
  /// **'The matrix wasn’t drawn and the page hasn’t changed. Your values are kept.'**
  String get matrixNetworkFirstBody;

  /// Title of the network-failure banner.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t reach the server'**
  String get matrixNetworkTitle;

  /// Title of the never-meets section.
  ///
  /// In en, this message translates to:
  /// **'Never meets ({count})'**
  String matrixNeverMeets(int count);

  /// Sub when the pilot never meets some pilots.
  ///
  /// In en, this message translates to:
  /// **'Pilots in no group with {name}.'**
  String matrixNoGroupWith(String name);

  /// Intro of the first-draw card.
  ///
  /// In en, this message translates to:
  /// **'No flight matrix has been drawn for this contest. Draw the first matrix here; afterwards you can add rounds and redraw the rounds without scores.'**
  String get matrixNoMatrixIntro;

  /// Title of the first-draw card.
  ///
  /// In en, this message translates to:
  /// **'No matrix drawn yet'**
  String get matrixNoMatrixTitle;

  /// Result of the search when there are no matches.
  ///
  /// In en, this message translates to:
  /// **'No pilot matches “{query}”'**
  String matrixNoPilotMatches(String query);

  /// Team shown when the pilot has none.
  ///
  /// In en, this message translates to:
  /// **'No team'**
  String get matrixNoTeam;

  /// Note for non-flying participants excluded from the draw.
  ///
  /// In en, this message translates to:
  /// **'{count} non-flying participant{plural} excluded.'**
  String matrixNonFlyingExcluded(int count, String plural);

  /// Note when a field differs from the suggested value.
  ///
  /// In en, this message translates to:
  /// **'Differs from the suggested value ({configured}). Changing it here doesn’t change the contest configuration.'**
  String matrixNoteEdited(int configured);

  /// Note naming where a field value came from.
  ///
  /// In en, this message translates to:
  /// **'From {source}: {text}'**
  String matrixNoteFrom(String source, String text);

  /// Note when the configuration holds no value for a field.
  ///
  /// In en, this message translates to:
  /// **'Contest configuration has no value. Enter one here, or set it in Configuration.'**
  String get matrixNoteNoValue;

  /// Fallback link label to open a page.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get matrixOpen;

  /// Action to open the configuration page from a draw field.
  ///
  /// In en, this message translates to:
  /// **'Open Configuration'**
  String get matrixOpenConfiguration;

  /// Meeting count of one.
  ///
  /// In en, this message translates to:
  /// **'once'**
  String get matrixOpponentOnce;

  /// Meeting count of more than one.
  ///
  /// In en, this message translates to:
  /// **'{count} times'**
  String matrixOpponentTimes(int count);

  /// Title of the opponents section.
  ///
  /// In en, this message translates to:
  /// **'Opponents ({met} of {total})'**
  String matrixOpponentsCount(int met, int total);

  /// Semantics label of a pilot's opponents.
  ///
  /// In en, this message translates to:
  /// **'Opponents of {name}'**
  String matrixOpponentsOf(String name);

  /// Sub of the opponents section.
  ///
  /// In en, this message translates to:
  /// **'Most meetings first. Repeats are marked.'**
  String get matrixOpponentsSub;

  /// Tooltip of the menu button on the highlighted pilot in the matrix grid.
  ///
  /// In en, this message translates to:
  /// **'Pilot actions'**
  String get matrixPilotActions;

  /// Snackbar after a pilot was moved.
  ///
  /// In en, this message translates to:
  /// **'{name} moved.'**
  String matrixPilotMoved(String name);

  /// Pilot number in the panel header.
  ///
  /// In en, this message translates to:
  /// **'No. {number}'**
  String matrixPilotNo(String number);

  /// Label of the pilots-in-the-draw row.
  ///
  /// In en, this message translates to:
  /// **'Pilots in the draw'**
  String get matrixPilotsInDrawLabel;

  /// Value of the pilots-in-the-draw row.
  ///
  /// In en, this message translates to:
  /// **'{count} scoring pilot{plural}'**
  String matrixPilotsInDrawValue(int count, String plural);

  /// Result of the search when there are matches.
  ///
  /// In en, this message translates to:
  /// **'{count} pilot{plural} match{es}'**
  String matrixPilotsMatch(int count, String plural, String es);

  /// Count when every scoring pilot flies exactly once.
  ///
  /// In en, this message translates to:
  /// **'{count} pilots, each once'**
  String matrixPilotsOnce(int count);

  /// A pilot's place in a round and group.
  ///
  /// In en, this message translates to:
  /// **'R{round} · {group}'**
  String matrixPlace(int round, String group);

  /// A pilot's place with a lane.
  ///
  /// In en, this message translates to:
  /// **'{place} · L{lane}'**
  String matrixPlaceLane(String place, int lane);

  /// Heading of a re-flight group in the matrix: the group it re-flies and its re-flight number.
  ///
  /// In en, this message translates to:
  /// **'Group {letter}, re-flight {number}'**
  String matrixReFlightGroupLabel(String letter, int number);

  /// Short name of a re-flight group in the matrix, for spoken labels and places: the group it re-flies and its re-flight number.
  ///
  /// In en, this message translates to:
  /// **'{letter}, re-flight {number}'**
  String matrixReFlightGroupName(String letter, int number);

  /// Hint of the reason field.
  ///
  /// In en, this message translates to:
  /// **'Kept in the matrix history'**
  String get matrixReasonHint;

  /// Label of the optional reason field of the add rounds and redraw forms.
  ///
  /// In en, this message translates to:
  /// **'Reason (optional)'**
  String get matrixReasonLabel;

  /// Submit button of the redraw form.
  ///
  /// In en, this message translates to:
  /// **'Redraw rounds'**
  String get matrixRedrawAction;

  /// Submit button of the redraw form while it works.
  ///
  /// In en, this message translates to:
  /// **'Redrawing rounds…'**
  String get matrixRedrawActionBusy;

  /// Why Redraw unscored rounds is off when every round has a score.
  ///
  /// In en, this message translates to:
  /// **'Every round has scores, so there is nothing to redraw.'**
  String get matrixRedrawAllScored;

  /// Button on the Matrix page that draws the rounds without scores again.
  ///
  /// In en, this message translates to:
  /// **'Redraw unscored rounds'**
  String get matrixRedrawButton;

  /// Title of the confirmation before rounds are redrawn.
  ///
  /// In en, this message translates to:
  /// **'Redraw unscored rounds?'**
  String get matrixRedrawConfirmTitle;

  /// Why Redraw unscored rounds is off when a group to replace is locked.
  ///
  /// In en, this message translates to:
  /// **'A group of round {round} is locked. Unlock it before redrawing.'**
  String matrixRedrawGroupLocked(int round);

  /// Intro of the redraw form.
  ///
  /// In en, this message translates to:
  /// **'Replaces the unscored {span}. Earlier rounds stay as they are and count toward who has met whom. Retired pilots are not drawn. Each redraw uses a new random seed unless you set one under Advanced.'**
  String matrixRedrawIntro(String span);

  /// Why Redraw unscored rounds is off when a round to replace is locked.
  ///
  /// In en, this message translates to:
  /// **'Round {round} is locked. Unlock it before redrawing.'**
  String matrixRedrawRoundLocked(int round);

  /// Note under the rounds field of the redraw form.
  ///
  /// In en, this message translates to:
  /// **'Draws {span} in place of the unscored rounds.'**
  String matrixRedrawRoundsNote(String span);

  /// Note under the rounds field of the redraw form when fewer rounds are drawn than replaced; removed names the rounds that go.
  ///
  /// In en, this message translates to:
  /// **'Draws {span}. {removed} will be removed.'**
  String matrixRedrawRoundsRemoved(String span, String removed);

  /// Heading of the form that redraws the rounds without scores.
  ///
  /// In en, this message translates to:
  /// **'Redraw unscored rounds'**
  String get matrixRedrawTitle;

  /// Action of the conflict banner.
  ///
  /// In en, this message translates to:
  /// **'Reload'**
  String get matrixReload;

  /// Fallback reset label of a draw number field.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get matrixReset;

  /// Reset action label of a draw number field.
  ///
  /// In en, this message translates to:
  /// **'Reset to {value}'**
  String matrixResetTo(String value);

  /// Dropdown label of a drawn round.
  ///
  /// In en, this message translates to:
  /// **'Round {round}'**
  String matrixRoundLabel(int round);

  /// Dropdown label of a round the contest has not drawn.
  ///
  /// In en, this message translates to:
  /// **'Round {round} · not drawn'**
  String matrixRoundLabelNotDrawn(int round);

  /// Tooltip and semantics for a locked round.
  ///
  /// In en, this message translates to:
  /// **'Round locked'**
  String get matrixRoundLocked;

  /// Heading of a round row in the draw matrix.
  ///
  /// In en, this message translates to:
  /// **'Round {ordinal}'**
  String matrixRoundRow(int ordinal);

  /// A round or a run of rounds, in the middle of a sentence.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{round {first}} other{rounds {first} to {last}}}'**
  String matrixRoundSpan(int count, int first, int last);

  /// Title of a round column.
  ///
  /// In en, this message translates to:
  /// **'Round {round}'**
  String matrixRoundTitle(int round);

  /// Snackbar after rounds were added.
  ///
  /// In en, this message translates to:
  /// **'Rounds added.'**
  String get matrixRoundsAdded;

  /// Body of the banner when adding or redrawing rounds met a newer matrix.
  ///
  /// In en, this message translates to:
  /// **'The matrix changed on the server. Reload to see the current state. Your values stay until you reload.'**
  String get matrixRoundsConflict;

  /// Label of the rounds field.
  ///
  /// In en, this message translates to:
  /// **'Number of rounds'**
  String get matrixRoundsLabel;

  /// Body of the banner when the server could not be reached while adding or redrawing rounds.
  ///
  /// In en, this message translates to:
  /// **'The matrix wasn’t changed and the page hasn’t changed. Your values are kept.'**
  String get matrixRoundsNetworkFailure;

  /// Snackbar after rounds were redrawn.
  ///
  /// In en, this message translates to:
  /// **'Rounds redrawn.'**
  String get matrixRoundsRedrawn;

  /// Title of the banner when the server refused to add or redraw rounds.
  ///
  /// In en, this message translates to:
  /// **'The server did not change the matrix'**
  String get matrixRoundsRejected;

  /// Rounds value text.
  ///
  /// In en, this message translates to:
  /// **'{count} rounds'**
  String matrixRoundsText(int count);

  /// Label of the rounds field when adding rounds.
  ///
  /// In en, this message translates to:
  /// **'Rounds to add'**
  String get matrixRoundsToAdd;

  /// Label of the rounds field when redrawing.
  ///
  /// In en, this message translates to:
  /// **'Rounds to draw'**
  String get matrixRoundsToDraw;

  /// Semantics: a highlighted pilot.
  ///
  /// In en, this message translates to:
  /// **', highlighted'**
  String get matrixRowHighlighted;

  /// Semantics: a pilot's lane.
  ///
  /// In en, this message translates to:
  /// **', lane {lane}'**
  String matrixRowLane(int lane);

  /// Short lane label on a row.
  ///
  /// In en, this message translates to:
  /// **'L{lane}'**
  String matrixRowLaneShort(int lane);

  /// Semantics: a pilot matching the search.
  ///
  /// In en, this message translates to:
  /// **', search match'**
  String get matrixRowMatched;

  /// Semantics: a pilot with no team.
  ///
  /// In en, this message translates to:
  /// **'no team'**
  String get matrixRowNoTeam;

  /// Semantics: a pilot with a number.
  ///
  /// In en, this message translates to:
  /// **'Pilot {number}, {name}'**
  String matrixRowPilot(String number, String name);

  /// Semantics: a pilot's round and group.
  ///
  /// In en, this message translates to:
  /// **', round {round}, group {group}'**
  String matrixRowRoundGroup(int round, String group);

  /// Snackbar after copying the random seed.
  ///
  /// In en, this message translates to:
  /// **'Random seed copied.'**
  String get matrixSeedCopied;

  /// Help of the seed-count field.
  ///
  /// In en, this message translates to:
  /// **'Independent starts the server runs. The fairest result is kept.'**
  String get matrixSeedCountHelp;

  /// Label of the seed-count field.
  ///
  /// In en, this message translates to:
  /// **'Seed count'**
  String get matrixSeedCountLabel;

  /// Help of the random seed field.
  ///
  /// In en, this message translates to:
  /// **'Same seed and settings give the same matrix. Leave blank and the server picks one.'**
  String get matrixSeedHelp;

  /// Hint of the random seed field.
  ///
  /// In en, this message translates to:
  /// **'Pick one for me'**
  String get matrixSeedHint;

  /// Label of the random seed field.
  ///
  /// In en, this message translates to:
  /// **'Random seed'**
  String get matrixSeedLabel;

  /// Error when more than one seeded round is asked for.
  ///
  /// In en, this message translates to:
  /// **'Seeded rounds are drawn one at a time.'**
  String get matrixSeededOneRound;

  /// Note for the seeded draw mode.
  ///
  /// In en, this message translates to:
  /// **'Only the {count} preliminary rounds are drawn now.'**
  String matrixSeededPrelimNote(int count);

  /// Label of the rounds field for a seeded draw.
  ///
  /// In en, this message translates to:
  /// **'Preliminary seeded rounds'**
  String get matrixSeededRoundsLabel;

  /// Rounds value text for a seeded draw.
  ///
  /// In en, this message translates to:
  /// **'{count} preliminary seeded rounds'**
  String matrixSeededRoundsText(int count);

  /// Seeded contests: status line when the preliminary scores are complete.
  ///
  /// In en, this message translates to:
  /// **'Seeded Man on Man: {rounds} preliminary rounds, all scored. A seeded round also needs official scores and current standings; the server checks this when you draw.'**
  String matrixSeededStatusDone(int rounds);

  /// Seeded contests: status line when preliminary scores are missing.
  ///
  /// In en, this message translates to:
  /// **'Seeded Man on Man: {rounds} preliminary rounds, {missing} flights still need a score. A seeded round can be drawn once they are official.'**
  String matrixSeededStatusWaiting(int rounds, int missing);

  /// Note under the panel on a tablet.
  ///
  /// In en, this message translates to:
  /// **'Select the pilot again or press Esc to clear.'**
  String get matrixSelectAgain;

  /// Prefix of a server rejection message.
  ///
  /// In en, this message translates to:
  /// **'Server: '**
  String get matrixServerPrefix;

  /// Title of the draw-error list after a server rejection.
  ///
  /// In en, this message translates to:
  /// **'The server rejected the draw'**
  String get matrixServerRejected;

  /// Button that shows every drawn round.
  ///
  /// In en, this message translates to:
  /// **'Show all drawn rounds'**
  String get matrixShowAllDrawn;

  /// Button that shows every round.
  ///
  /// In en, this message translates to:
  /// **'Show all rounds'**
  String get matrixShowAllRounds;

  /// Button to show the fairness summary.
  ///
  /// In en, this message translates to:
  /// **'Show summary'**
  String get matrixShowSummary;

  /// Where the configured rounds came from.
  ///
  /// In en, this message translates to:
  /// **'contest configuration'**
  String get matrixSourceConfiguration;

  /// Where the configured groups came from.
  ///
  /// In en, this message translates to:
  /// **'the New Contest wizard'**
  String get matrixSourceWizard;

  /// Snackbar when the summary choice cannot be saved.
  ///
  /// In en, this message translates to:
  /// **'The summary choice could not be saved. It applies until you close the app.'**
  String get matrixSummarySaveFailed;

  /// Screen-reader name of a draw matrix table on one page.
  ///
  /// In en, this message translates to:
  /// **'Page {page}'**
  String matrixTableLabel(int page);

  /// Screen-reader name of a table in compact mode (two per page).
  ///
  /// In en, this message translates to:
  /// **'Page {page}, column {column}'**
  String matrixTableLabelColumn(int page, int column);

  /// Heading of the list of tasks in the confirmation before drawing or adding rounds.
  ///
  /// In en, this message translates to:
  /// **'Tasks, saved before the draw'**
  String get matrixTasksConfirmList;

  /// Heading of the list of tasks in the confirmation before a redraw.
  ///
  /// In en, this message translates to:
  /// **'These tasks stay'**
  String get matrixTasksConfirmStay;

  /// Title of the banner when the draw that follows the New Contest wizard did not happen.
  ///
  /// In en, this message translates to:
  /// **'Your contest and its tasks are saved'**
  String get matrixTasksContestSaved;

  /// Link that moves to the first round without a task.
  ///
  /// In en, this message translates to:
  /// **'Go to round {round}'**
  String matrixTasksGoToRound(int round);

  /// Text above the task list in the form that adds rounds.
  ///
  /// In en, this message translates to:
  /// **'The suggestions and warnings also take the rounds already in the matrix into account.'**
  String get matrixTasksIntroAdd;

  /// Text above the task list in the form that draws the first matrix.
  ///
  /// In en, this message translates to:
  /// **'The draw decides who flies with whom. The tasks decide what each round flies. When you draw, your tasks are saved first.'**
  String get matrixTasksIntroDraw;

  /// Text above the task list in the form that redraws rounds.
  ///
  /// In en, this message translates to:
  /// **'The groups are drawn again. The tasks stay, and you can still change them here.'**
  String get matrixTasksIntroRedraw;

  /// Title of the banner when adding rounds failed or was cancelled after the tasks were saved.
  ///
  /// In en, this message translates to:
  /// **'Your tasks are saved. The rounds were not added.'**
  String get matrixTasksKeptAdd;

  /// Text of the banner after the director cancelled a draw.
  ///
  /// In en, this message translates to:
  /// **'You cancelled the draw. Everything below is as you left it.'**
  String get matrixTasksKeptCancelled;

  /// Title of the banner when the draw failed or was cancelled after the tasks were saved.
  ///
  /// In en, this message translates to:
  /// **'Your tasks are saved. The matrix was not drawn.'**
  String get matrixTasksKeptDraw;

  /// Text of the banner after a draw failed.
  ///
  /// In en, this message translates to:
  /// **'Everything below is as you left it, so you can try again.'**
  String get matrixTasksKeptFailed;

  /// Text of the banner when the server could not be reached.
  ///
  /// In en, this message translates to:
  /// **'The server did not answer. Everything below is as you left it, so you can try again.'**
  String get matrixTasksKeptNoAnswer;

  /// Title of the banner when a redraw failed or was cancelled after the tasks were saved.
  ///
  /// In en, this message translates to:
  /// **'Your tasks are saved. The rounds were not redrawn.'**
  String get matrixTasksKeptRedraw;

  /// Text of the question when the director leaves the page with unsaved tasks.
  ///
  /// In en, this message translates to:
  /// **'The tasks you changed are not saved and will be lost.'**
  String get matrixTasksLeaveBody;

  /// Button that leaves the page and loses the unsaved tasks.
  ///
  /// In en, this message translates to:
  /// **'Leave without saving'**
  String get matrixTasksLeaveDiscard;

  /// Button that stays on the page.
  ///
  /// In en, this message translates to:
  /// **'Keep editing'**
  String get matrixTasksLeaveKeep;

  /// Title of the question when the director leaves the page with unsaved tasks.
  ///
  /// In en, this message translates to:
  /// **'Leave without saving the tasks?'**
  String get matrixTasksLeaveTitle;

  /// Shown instead of the task list while the number of rounds is empty or not valid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid number of rounds to choose their tasks.'**
  String get matrixTasksNeedRounds;

  /// Why the draw button is off. {rounds} is a list such as "5 and 6".
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Round {rounds} needs a task.} other{Rounds {rounds} need a task.}}'**
  String matrixTasksNeeded(int count, String rounds);

  /// Title of the banner when saving the tasks failed.
  ///
  /// In en, this message translates to:
  /// **'Your tasks were not saved'**
  String get matrixTasksNotSaved;

  /// Text of the banner when saving the tasks failed. {reason} is a full sentence from the server.
  ///
  /// In en, this message translates to:
  /// **'{reason} The tasks you chose are kept here.'**
  String matrixTasksNotSavedBody(String reason);

  /// Text of the banner when the tasks could not be saved because another device changed the contest.
  ///
  /// In en, this message translates to:
  /// **'The contest changed on the server. Reload to get the latest version. The tasks you chose are kept here.'**
  String get matrixTasksNotSavedChanged;

  /// Title of the banner when saving the tasks failed after the director pressed the draw button.
  ///
  /// In en, this message translates to:
  /// **'Your tasks were not saved, so nothing was drawn'**
  String get matrixTasksNotSavedDraw;

  /// Message after a redraw with fewer rounds.
  ///
  /// In en, this message translates to:
  /// **'The rounds were redrawn, but the tasks of the removed rounds could not be removed. They will be suggested when you add rounds.'**
  String get matrixTasksRemovalFailed;

  /// Heading of the tasks that go because the director lowered the number of rounds before the first draw.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Saving or drawing removes this task:} other{Saving or drawing removes these tasks:}}'**
  String matrixTasksRemovedDraw(int count);

  /// Text under the list of tasks that will be removed.
  ///
  /// In en, this message translates to:
  /// **'Raise the number of rounds again to undo this.'**
  String get matrixTasksRemovedHint;

  /// Heading of the rounds and tasks that go because a redraw has fewer rounds.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{The redraw removes this round and its task:} other{The redraw removes these rounds and their tasks:}}'**
  String matrixTasksRemovedRedraw(int count);

  /// Note under the number of rounds once it differs from the number of saved tasks.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{The saved tasks are for 1 round.} other{The saved tasks are for {count} rounds.}}'**
  String matrixTasksRoundsEdited(int count);

  /// Note under the number of rounds when no task is saved yet.
  ///
  /// In en, this message translates to:
  /// **'Each round gets a task below.'**
  String get matrixTasksRoundsEmpty;

  /// Note under the number of rounds, which starts at the number of saved tasks.
  ///
  /// In en, this message translates to:
  /// **'From the saved tasks: {count, plural, =1{1 round} other{{count} rounds}}'**
  String matrixTasksRoundsFromTasks(int count);

  /// Error in the Add rounds form of an F3K contest.
  ///
  /// In en, this message translates to:
  /// **'This contest already has {max} rounds, the most it can have.'**
  String matrixTasksRoundsFull(int max);

  /// Button that saves the task of each round without drawing the matrix.
  ///
  /// In en, this message translates to:
  /// **'Save tasks'**
  String get matrixTasksSave;

  /// Message after saving the tasks without drawing.
  ///
  /// In en, this message translates to:
  /// **'Tasks saved. The matrix is not drawn yet.'**
  String get matrixTasksSavedOnly;

  /// Label of the save button while the tasks are being saved.
  ///
  /// In en, this message translates to:
  /// **'Saving tasks…'**
  String get matrixTasksSaving;

  /// Shown beside the save button when there is nothing to save.
  ///
  /// In en, this message translates to:
  /// **'The tasks are saved'**
  String get matrixTasksStored;

  /// Shown beside the save button.
  ///
  /// In en, this message translates to:
  /// **'Your changes to the tasks are not saved yet'**
  String get matrixTasksUnsaved;

  /// Label of the team filter when a team is chosen.
  ///
  /// In en, this message translates to:
  /// **'Team: {name}'**
  String matrixTeamFilterLabel(String name);

  /// Note when team protection is on.
  ///
  /// In en, this message translates to:
  /// **'Teammates never fly in the same group.'**
  String get matrixTeamProtectionNote;

  /// Note when team protection is off because the draw is seeded.
  ///
  /// In en, this message translates to:
  /// **'Off because Seeded order is on.'**
  String get matrixTeamProtectionSeededOffNote;

  /// Note about outlined team markers.
  ///
  /// In en, this message translates to:
  /// **'Teams 13 and up use outlined markers. Their letters stay unique.'**
  String get matrixTeamsOutlinedNote;

  /// Action of the network-failure banner.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get matrixTryAgain;

  /// Body of the offline state.
  ///
  /// In en, this message translates to:
  /// **'Soar Score can’t reach the server, so the matrix can’t be shown. Nothing on this contest has changed.'**
  String get matrixUnavailableBody;

  /// Title of the offline state.
  ///
  /// In en, this message translates to:
  /// **'Matrix unavailable'**
  String get matrixUnavailableTitle;

  /// Label of the unmet opponents figure.
  ///
  /// In en, this message translates to:
  /// **'Unmet opponents'**
  String get matrixUnmetLabel;

  /// Sub of the unmet opponents figure.
  ///
  /// In en, this message translates to:
  /// **'pairs who never meet'**
  String get matrixUnmetSub;

  /// Value for a setting that is off.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get matrixValueOff;

  /// Value for a setting that is on.
  ///
  /// In en, this message translates to:
  /// **'On'**
  String get matrixValueOn;

  /// Button that opens the form to add a model.
  ///
  /// In en, this message translates to:
  /// **'Add a model'**
  String get modelsAddButton;

  /// Models cell of a pilot with several models: how many.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 model} other{{count} models}}'**
  String modelsCellCount(int count);

  /// Shown in the Models cell of a pilot who has no models. A notice only: the contest goes ahead without models.
  ///
  /// In en, this message translates to:
  /// **'No models entered'**
  String get modelsCellNone;

  /// Tooltip on the notice that a pilot has no models.
  ///
  /// In en, this message translates to:
  /// **'A pilot without a model is fine. Add models any time.'**
  String get modelsCellNoneTooltip;

  /// Detail line of a model: the identifier the director applied for this contest.
  ///
  /// In en, this message translates to:
  /// **'Contest {value}'**
  String modelsDetailContestId(String value);

  /// Detail line of a model: the identifier the pilot put on it.
  ///
  /// In en, this message translates to:
  /// **'ID {value}'**
  String modelsDetailModelId(String value);

  /// Shown in the models window when the pilot has no models.
  ///
  /// In en, this message translates to:
  /// **'No models yet. The contest can go ahead without them.'**
  String get modelsDialogEmpty;

  /// Title of the window where a pilot's models are added, edited and removed.
  ///
  /// In en, this message translates to:
  /// **'Models for {name}'**
  String modelsDialogTitle(String name);

  /// Button that closes the models window.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get modelsDone;

  /// Warning in the model form when the model matches one the pilot already has.
  ///
  /// In en, this message translates to:
  /// **'This pilot already has a model with the same name, manufacturer and ID.'**
  String get modelsDuplicate;

  /// Tooltip of the button that edits one model.
  ///
  /// In en, this message translates to:
  /// **'Edit {model}'**
  String modelsEditEntry(String model);

  /// Tooltip and accessible name of the button that opens a pilot's models.
  ///
  /// In en, this message translates to:
  /// **'Edit models for {name}'**
  String modelsEditTooltip(String name);

  /// Label of the optional field for the identifier the director applied for this contest.
  ///
  /// In en, this message translates to:
  /// **'Contest identifier'**
  String get modelsFieldContestId;

  /// Helper text under the Contest identifier field.
  ///
  /// In en, this message translates to:
  /// **'Applied by you for this contest, such as a serial number'**
  String get modelsFieldContestIdHelper;

  /// Label of the optional model manufacturer field.
  ///
  /// In en, this message translates to:
  /// **'Manufacturer'**
  String get modelsFieldManufacturer;

  /// Label of the optional field for the identifier the pilot put on the model.
  ///
  /// In en, this message translates to:
  /// **'Model ID'**
  String get modelsFieldModelId;

  /// Helper text under the Model ID field.
  ///
  /// In en, this message translates to:
  /// **'The marking the pilot put on the model'**
  String get modelsFieldModelIdHelper;

  /// Label of the required model name field.
  ///
  /// In en, this message translates to:
  /// **'Model name *'**
  String get modelsFieldName;

  /// Button that closes the model form without saving.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get modelsFormCancel;

  /// Error under the model name field when it is empty.
  ///
  /// In en, this message translates to:
  /// **'Enter a model name.'**
  String get modelsNameRequired;

  /// Hint under the profile model menu.
  ///
  /// In en, this message translates to:
  /// **'Or type a new one below'**
  String get modelsPickHint;

  /// Label of the menu that picks a model the person already has on their profile.
  ///
  /// In en, this message translates to:
  /// **'Pick one of their models'**
  String get modelsPickLabel;

  /// Button that tries again to load the pilot's saved models.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get modelsProfileRetry;

  /// Warning in the models form when the pilot's saved models could not be read, as opposed to there being none.
  ///
  /// In en, this message translates to:
  /// **'Their saved models could not be loaded. You can still type a model.'**
  String get modelsProfileUnavailable;

  /// Tooltip of the button that removes one model.
  ///
  /// In en, this message translates to:
  /// **'Remove {model}'**
  String modelsRemoveEntry(String model);

  /// Button that adds the model in the form.
  ///
  /// In en, this message translates to:
  /// **'Add model'**
  String get modelsSaveAdd;

  /// Button that saves changes to the model in the form.
  ///
  /// In en, this message translates to:
  /// **'Save model'**
  String get modelsSaveEdit;

  /// Shown when saving a model fails.
  ///
  /// In en, this message translates to:
  /// **'The model could not be saved. {error}'**
  String modelsSaveFailed(String error);

  /// Shown when a model change is refused because the model changed since it was read.
  ///
  /// In en, this message translates to:
  /// **'This pilot\'s models were changed elsewhere. Close this window to refresh them, then try again.'**
  String get modelsStale;

  /// Explains the Panels card on the Settings page.
  ///
  /// In en, this message translates to:
  /// **'Panels you hide or minimize, such as the matrix summary, stay that way on this device for your account, in every contest.'**
  String get panelsDescription;

  /// Heading of the Settings card that resets hidden or minimized panels.
  ///
  /// In en, this message translates to:
  /// **'Panels'**
  String get panelsHeading;

  /// Button that brings back every hidden or minimized panel.
  ///
  /// In en, this message translates to:
  /// **'Reset panels to defaults'**
  String get panelsResetButton;

  /// Snackbar shown after the panels were reset.
  ///
  /// In en, this message translates to:
  /// **'Panels are back to their defaults.'**
  String get panelsResetDone;

  /// Snackbar shown when the panel reset could not be stored on the device.
  ///
  /// In en, this message translates to:
  /// **'The reset could not be saved. It applies until you close the app.'**
  String get panelsResetSaveFailed;

  /// Participant menu action that copies one pilot’s invitation URL.
  ///
  /// In en, this message translates to:
  /// **'Copy invitation URL'**
  String get participantActionCopy;

  /// Participant menu action that replaces one pilot’s invitation URL with a new one.
  ///
  /// In en, this message translates to:
  /// **'Regenerate invitation URL'**
  String get participantActionRegenerate;

  /// Participant row menu action that removes this participant from the contest.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get participantActionRemove;

  /// Participant menu action that creates an invitation for one pilot.
  ///
  /// In en, this message translates to:
  /// **'Send invitation'**
  String get participantActionSend;

  /// Tooltip for the participant row three-dot menu.
  ///
  /// In en, this message translates to:
  /// **'Participant actions'**
  String get participantActions;

  /// A bulk menu with no choices yet.
  ///
  /// In en, this message translates to:
  /// **'Nothing entered yet'**
  String get participantBulkNothing;

  /// Why Remove is off for the selection.
  ///
  /// In en, this message translates to:
  /// **'The selection contains a pilot with flights.'**
  String get participantBulkSelectionHasFlights;

  /// A read-only row with no class.
  ///
  /// In en, this message translates to:
  /// **'No class'**
  String get participantClassNone;

  /// A non-flying row's class, and the hint for a non-scoring row.
  ///
  /// In en, this message translates to:
  /// **'Not scored'**
  String get participantClassNotScored;

  /// Hint in a scoring pilot's class cell.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get participantClassRequired;

  /// Accessibility label for a row's class cell.
  ///
  /// In en, this message translates to:
  /// **'Class for {name}'**
  String participantClassSemantics(String name);

  /// Header and card label for the class column.
  ///
  /// In en, this message translates to:
  /// **'Class *'**
  String get participantColumnClass;

  /// Header for the email column.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get participantColumnEmail;

  /// Header and card label for the models column.
  ///
  /// In en, this message translates to:
  /// **'Models'**
  String get participantColumnModels;

  /// Header for the name column.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get participantColumnName;

  /// Header and card label for the pilot number column.
  ///
  /// In en, this message translates to:
  /// **'Pilot no.'**
  String get participantColumnPilotNo;

  /// Header and card label for the role column.
  ///
  /// In en, this message translates to:
  /// **'Role'**
  String get participantColumnRole;

  /// Header for the status column.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get participantColumnStatus;

  /// Header and card label for the team column.
  ///
  /// In en, this message translates to:
  /// **'Team'**
  String get participantColumnTeam;

  /// Discard and leave in the leave-with-unsaved-changes dialog.
  ///
  /// In en, this message translates to:
  /// **'Discard and leave'**
  String get participantDiscardAndLeave;

  /// Header title and save label when creating a new participant.
  ///
  /// In en, this message translates to:
  /// **'Add participant'**
  String get participantEditorAddTitle;

  /// Save button in the participant editor opened from the New Contest wizard.
  ///
  /// In en, this message translates to:
  /// **'Add to contest'**
  String get participantEditorAddToContest;

  /// Snack bar after Save and add another.
  ///
  /// In en, this message translates to:
  /// **'{name} added'**
  String participantEditorAddedSnack(String name);

  /// Failed-load action when the editor was opened from the New Contest wizard.
  ///
  /// In en, this message translates to:
  /// **'Back to contest setup'**
  String get participantEditorBackToWizard;

  /// Cancel button in the participant editor action bar.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get participantEditorCancel;

  /// Button that returns to the form to change the email.
  ///
  /// In en, this message translates to:
  /// **'Change the email'**
  String get participantEditorChangeEmail;

  /// Status text in the editor action bar while a duplicate decision is open.
  ///
  /// In en, this message translates to:
  /// **'Choose an option above to continue.'**
  String get participantEditorChooseOption;

  /// Action on the kept-values banner that clears them.
  ///
  /// In en, this message translates to:
  /// **'Clear them'**
  String get participantEditorClearKept;

  /// Label of the country field.
  ///
  /// In en, this message translates to:
  /// **'Country'**
  String get participantEditorCountry;

  /// Discard action in the discard dialog when leaving the page.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get participantEditorDiscard;

  /// Discard action in the dialog when the app is closing.
  ///
  /// In en, this message translates to:
  /// **'Close and discard'**
  String get participantEditorDiscardAndClose;

  /// Discard-dialog text when leaving the page.
  ///
  /// In en, this message translates to:
  /// **'Your unsaved changes will be lost.'**
  String get participantEditorDiscardBody;

  /// Discard-dialog text when the app is closing.
  ///
  /// In en, this message translates to:
  /// **'Closing the app will lose your unsaved changes to this participant.'**
  String get participantEditorDiscardClosing;

  /// Title of the discard dialog when leaving the editor.
  ///
  /// In en, this message translates to:
  /// **'Discard changes?'**
  String get participantEditorDiscardTitle;

  /// Note under Use existing when opened from the wizard.
  ///
  /// In en, this message translates to:
  /// **'Adds {name} to this contest. Nothing new is created and what you typed here isn’t saved.'**
  String participantEditorDuplicateAdds(String name);

  /// Instruction under the duplicate-email title.
  ///
  /// In en, this message translates to:
  /// **'Compare the two and choose. Matching ignores upper and lower case.'**
  String get participantEditorDuplicateCompare;

  /// Heading of the typed-values tile.
  ///
  /// In en, this message translates to:
  /// **'What you entered'**
  String get participantEditorDuplicateEntered;

  /// Heading of the existing-profile tile.
  ///
  /// In en, this message translates to:
  /// **'Existing participant'**
  String get participantEditorDuplicateExisting;

  /// Lead line of the duplicate-email decision panel.
  ///
  /// In en, this message translates to:
  /// **'Decision needed. Nothing has been saved.'**
  String get participantEditorDuplicateLead;

  /// Note under Change the email.
  ///
  /// In en, this message translates to:
  /// **'Two participants cannot share an email. Go back and enter a different one for {name}.'**
  String participantEditorDuplicateNote(String name);

  /// Note under Use existing when opened from the list.
  ///
  /// In en, this message translates to:
  /// **'Opens {name}. Nothing new is created and what you typed here isn’t saved.'**
  String participantEditorDuplicateOpens(String name);

  /// Title of the duplicate-email decision panel.
  ///
  /// In en, this message translates to:
  /// **'Someone with this email already exists'**
  String get participantEditorDuplicateTitle;

  /// Semantics label for a masked email.
  ///
  /// In en, this message translates to:
  /// **'Email hidden, starts with {letter}'**
  String participantEditorEmailPrefix(String letter);

  /// Checkbox that keeps club and location for the next profile.
  ///
  /// In en, this message translates to:
  /// **'Keep club and location for the next participant'**
  String get participantEditorKeepClubLocation;

  /// Explanation under the keep-club-and-location checkbox.
  ///
  /// In en, this message translates to:
  /// **'Used by Save and add another, so a row of pilots from one club needs them once.'**
  String get participantEditorKeepClubLocationSub;

  /// Cancel action in the discard dialog.
  ///
  /// In en, this message translates to:
  /// **'Keep editing'**
  String get participantEditorKeepEditing;

  /// Banner after values were kept from a previous profile.
  ///
  /// In en, this message translates to:
  /// **'Club and location kept from {name}.'**
  String participantEditorKeptTitle(String name);

  /// Title of the failed-load view in the participant editor.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t load this participant'**
  String get participantEditorLoadFailedTitle;

  /// Semantics label of the editor loading skeleton.
  ///
  /// In en, this message translates to:
  /// **'Loading participant'**
  String get participantEditorLoading;

  /// Text in the editor loading skeleton.
  ///
  /// In en, this message translates to:
  /// **'Loading participant…'**
  String get participantEditorLoadingText;

  /// Header subtitle of an edit whose profile has no club.
  ///
  /// In en, this message translates to:
  /// **'No club'**
  String get participantEditorNoClub;

  /// Tile place when it is empty.
  ///
  /// In en, this message translates to:
  /// **'No location'**
  String get participantEditorNoLocation;

  /// Tile name when it is empty.
  ///
  /// In en, this message translates to:
  /// **'No name'**
  String get participantEditorNoName;

  /// Stale banner action that reloads the stored version.
  ///
  /// In en, this message translates to:
  /// **'Reload their version'**
  String get participantEditorReloadLatest;

  /// Status text in the editor action bar while a stale-revision conflict is open.
  ///
  /// In en, this message translates to:
  /// **'Resolve the conflict above to save.'**
  String get participantEditorResolveConflict;

  /// Header subtitle when creating a new participant.
  ///
  /// In en, this message translates to:
  /// **'Details are reused in every contest you add them to.'**
  String get participantEditorReuseDetails;

  /// Review action that saves the chosen values.
  ///
  /// In en, this message translates to:
  /// **'Save with these choices'**
  String get participantEditorReviewApply;

  /// Shown for an empty value in the review.
  ///
  /// In en, this message translates to:
  /// **'(blank)'**
  String get participantEditorReviewBlank;

  /// Instruction under the review panel title.
  ///
  /// In en, this message translates to:
  /// **'Choose the value to keep for each field that differs. Fields you changed start on your version; fields only they changed start on theirs.'**
  String get participantEditorReviewBody;

  /// Review action that reloads the stored version.
  ///
  /// In en, this message translates to:
  /// **'Reload their version'**
  String get participantEditorReviewReload;

  /// Stale banner action that opens the field-by-field review.
  ///
  /// In en, this message translates to:
  /// **'Review differences'**
  String get participantEditorReviewStart;

  /// Heading of the stored-value choice in the review.
  ///
  /// In en, this message translates to:
  /// **'Their version'**
  String get participantEditorReviewTheirVersion;

  /// Title of the field-by-field review panel.
  ///
  /// In en, this message translates to:
  /// **'Review differences'**
  String get participantEditorReviewTitle;

  /// Heading of the own-value choice in the review.
  ///
  /// In en, this message translates to:
  /// **'Your version'**
  String get participantEditorReviewYourVersion;

  /// Button that saves the profile and keeps the editor open for the next one.
  ///
  /// In en, this message translates to:
  /// **'Save and add another'**
  String get participantEditorSaveAnother;

  /// Save button in the participant editor when editing a stored profile.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get participantEditorSaveChanges;

  /// Note under the save-failed banner explaining the entries are safe.
  ///
  /// In en, this message translates to:
  /// **'Nothing was saved and your entries are kept, so it’s safe to try again.'**
  String get participantEditorSaveFailedKept;

  /// Title of the save-failed banner in the participant editor.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t save'**
  String get participantEditorSaveFailedTitle;

  /// Action on the save-failed banner that retries the save.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get participantEditorSaveFailedTry;

  /// Status text in the editor action bar while a save runs.
  ///
  /// In en, this message translates to:
  /// **'Saving…'**
  String get participantEditorSaving;

  /// Body of the stale-revision banner naming the changed fields.
  ///
  /// In en, this message translates to:
  /// **'{fields} {verb} changed elsewhere. Nothing was saved, and your edits are kept.'**
  String participantEditorStaleBody(String fields, String verb);

  /// Title of the stale-revision banner.
  ///
  /// In en, this message translates to:
  /// **'This participant was changed elsewhere since you opened it.'**
  String get participantEditorStaleTitle;

  /// Semantics label of the storage chip naming where a participant lives.
  ///
  /// In en, this message translates to:
  /// **'Storage: {storage}'**
  String participantEditorStorage(String storage);

  /// Fallback name when the typed name is empty.
  ///
  /// In en, this message translates to:
  /// **'this person'**
  String get participantEditorThisPerson;

  /// Status text in the editor action bar for a dirty edit.
  ///
  /// In en, this message translates to:
  /// **'Unsaved changes'**
  String get participantEditorUnsaved;

  /// Button that uses the existing profile.
  ///
  /// In en, this message translates to:
  /// **'Use existing participant'**
  String get participantEditorUseExisting;

  /// Verb for one changed field in the stale banner.
  ///
  /// In en, this message translates to:
  /// **'was'**
  String get participantEditorWas;

  /// Verb for several changed fields in the stale banner.
  ///
  /// In en, this message translates to:
  /// **'were'**
  String get participantEditorWere;

  /// Email cell of a participant row: the profile has an email address.
  ///
  /// In en, this message translates to:
  /// **'Has email'**
  String get participantEmailHas;

  /// Tooltip for the Has email status.
  ///
  /// In en, this message translates to:
  /// **'Email on the profile'**
  String get participantEmailHasExplanation;

  /// Email cell of a participant row: the profile has no email address.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get participantEmailNone;

  /// Tooltip for the None email status.
  ///
  /// In en, this message translates to:
  /// **'No email on the profile'**
  String get participantEmailNoneExplanation;

  /// Email cell of a participant row: the person has not allowed their email to be shown.
  ///
  /// In en, this message translates to:
  /// **'Private'**
  String get participantEmailPrivate;

  /// Tooltip for the Private email status.
  ///
  /// In en, this message translates to:
  /// **'This person hasn’t allowed their email to be shown.'**
  String get participantEmailPrivateExplanation;

  /// Body of the leave-with-unsaved-changes question.
  ///
  /// In en, this message translates to:
  /// **'You have unsaved changes to {count} participant{plural}. {action} discards them.'**
  String participantLeaveBody(int count, String plural, String action);

  /// The leaving action when the app is closing.
  ///
  /// In en, this message translates to:
  /// **'Closing the app'**
  String get participantLeaveClosing;

  /// The leaving action when leaving the page.
  ///
  /// In en, this message translates to:
  /// **'Leaving'**
  String get participantLeaveLeaving;

  /// Asking before leaving the participants page with unsaved changes.
  ///
  /// In en, this message translates to:
  /// **'Leave with unsaved changes?'**
  String get participantLeaveTitle;

  /// Title of the failed-load view.
  ///
  /// In en, this message translates to:
  /// **'The participants could not be loaded.'**
  String get participantLoadFailed;

  /// Loading label for the participants page.
  ///
  /// In en, this message translates to:
  /// **'Loading the participants'**
  String get participantLoading;

  /// Marker under a pilot's name when they have scores.
  ///
  /// In en, this message translates to:
  /// **'Has flights'**
  String get participantNameFlights;

  /// Row status naming what a row still needs.
  ///
  /// In en, this message translates to:
  /// **'Needs {issues}'**
  String participantNeeds(String issues);

  /// Page state when there is no API client.
  ///
  /// In en, this message translates to:
  /// **'No API client is available.'**
  String get participantNoApi;

  /// Row status for a ready participant.
  ///
  /// In en, this message translates to:
  /// **'Ready'**
  String get participantReady;

  /// Reason Remove is off in a participant row menu: the pilot has flights.
  ///
  /// In en, this message translates to:
  /// **'Pilots with flights can’t be removed.'**
  String get participantRemoveHasFlights;

  /// Reason Remove is off in a participant row menu: the contest is locked, completed or saving.
  ///
  /// In en, this message translates to:
  /// **'Participants can’t be removed from this contest now.'**
  String get participantRemoveUnavailable;

  /// A non-flying role a pilot with flights cannot take.
  ///
  /// In en, this message translates to:
  /// **'{role} (not available: has flights)'**
  String participantRoleNotAvailable(String role);

  /// Accessibility label for a row's role cell.
  ///
  /// In en, this message translates to:
  /// **'Role for {name}'**
  String participantRoleSemantics(String name);

  /// Accessibility label for a row's checkbox.
  ///
  /// In en, this message translates to:
  /// **'Select {name}'**
  String participantSelect(String name);

  /// Accessibility label for the select-all checkbox.
  ///
  /// In en, this message translates to:
  /// **'Select all'**
  String get participantSelectAll;

  /// Row status for a non-flying participant.
  ///
  /// In en, this message translates to:
  /// **'Non-flying'**
  String get participantStatusNonFlying;

  /// Keep editing in the leave-with-unsaved-changes dialog.
  ///
  /// In en, this message translates to:
  /// **'Stay'**
  String get participantStay;

  /// A read-only row with no team, and the picker's clear choice.
  ///
  /// In en, this message translates to:
  /// **'No team'**
  String get participantTeamNone;

  /// Accessibility label for a row's team cell.
  ///
  /// In en, this message translates to:
  /// **'Team for {name}'**
  String participantTeamSemantics(String name);

  /// Fallback contest name when it is not known.
  ///
  /// In en, this message translates to:
  /// **'this contest'**
  String get participantThisContest;

  /// Tooltip for the back arrow in the detail pane.
  ///
  /// In en, this message translates to:
  /// **'Back to participants'**
  String get participantsBackToParticipants;

  /// Label for the city field.
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get participantsCity;

  /// Label for the club field.
  ///
  /// In en, this message translates to:
  /// **'Club'**
  String get participantsClub;

  /// Number of participants.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 participant} other{{count} participants}}'**
  String participantsCount(int count);

  /// Filtered count of participants.
  ///
  /// In en, this message translates to:
  /// **'{shown} of {total}'**
  String participantsCountOf(int shown, int total);

  /// Label for the country field.
  ///
  /// In en, this message translates to:
  /// **'Country'**
  String get participantsCountry;

  /// Cancel button in the delete confirmation dialog.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get participantsDeleteCancel;

  /// Confirm button in the delete confirmation dialog.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get participantsDeleteConfirm;

  /// Content of the delete confirmation dialog.
  ///
  /// In en, this message translates to:
  /// **'{name} will be removed from your participant list.'**
  String participantsDeleteContent(String name);

  /// Title of the delete confirmation dialog.
  ///
  /// In en, this message translates to:
  /// **'Delete participant?'**
  String get participantsDeleteTitle;

  /// Tooltip for the delete button.
  ///
  /// In en, this message translates to:
  /// **'Delete {name}'**
  String participantsDeleteTooltip(String name);

  /// Edit button in the detail pane.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get participantsEdit;

  /// Label for the email field in the detail pane.
  ///
  /// In en, this message translates to:
  /// **'Email (private, used for matching only)'**
  String get participantsEmailPrivate;

  /// Empty state when no participants exist.
  ///
  /// In en, this message translates to:
  /// **'No participants yet.'**
  String get participantsEmpty;

  /// Hint under the empty participants list that points to the CSV pilot import.
  ///
  /// In en, this message translates to:
  /// **'Have a list of pilots? Import them from a CSV file.'**
  String get participantsEmptyImportHint;

  /// Text under the empty participants state.
  ///
  /// In en, this message translates to:
  /// **'Add people you’ve saved before, or create a new one.'**
  String get participantsEmptyText;

  /// Title of the empty participants state.
  ///
  /// In en, this message translates to:
  /// **'No participants yet'**
  String get participantsEmptyTitle;

  /// Label for the FAI number field.
  ///
  /// In en, this message translates to:
  /// **'FAI number'**
  String get participantsFaiNumber;

  /// A profile that is only in the director's list.
  ///
  /// In en, this message translates to:
  /// **'Local'**
  String get participantsLabelLocal;

  /// A profile that matches a pilot directory entry.
  ///
  /// In en, this message translates to:
  /// **'Remote'**
  String get participantsLabelRemote;

  /// Error title when participants fail to load.
  ///
  /// In en, this message translates to:
  /// **'Participants could not be loaded.'**
  String get participantsLoadFailed;

  /// Loading indicator label.
  ///
  /// In en, this message translates to:
  /// **'Loading participants'**
  String get participantsLoading;

  /// Label for the national organization ID field.
  ///
  /// In en, this message translates to:
  /// **'National organization ID'**
  String get participantsNationalOrgId;

  /// Empty state when search has no results.
  ///
  /// In en, this message translates to:
  /// **'No participants match.'**
  String get participantsNoMatch;

  /// Action to re-check the selected participant's directory details.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get participantsRefreshDetails;

  /// Tooltip for the refresh action.
  ///
  /// In en, this message translates to:
  /// **'Check {name}\'s details in the pilot directory'**
  String participantsRefreshDetailsTooltip(String name);

  /// Search field hint.
  ///
  /// In en, this message translates to:
  /// **'Search by name, email, FAI number or national ID'**
  String get participantsSearchHint;

  /// Section title: contact.
  ///
  /// In en, this message translates to:
  /// **'Contact'**
  String get participantsSectionContact;

  /// Section title: identification.
  ///
  /// In en, this message translates to:
  /// **'Identification'**
  String get participantsSectionIdentification;

  /// Section title: location.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get participantsSectionLocation;

  /// Label for the state/province field.
  ///
  /// In en, this message translates to:
  /// **'State/province'**
  String get participantsState;

  /// Accessibility label for the contest participants list.
  ///
  /// In en, this message translates to:
  /// **'Contest participants'**
  String get participantsTableLabel;

  /// Title of the Participants page list pane.
  ///
  /// In en, this message translates to:
  /// **'Participants'**
  String get participantsTitle;

  /// Button that continues a directory search that stopped early.
  ///
  /// In en, this message translates to:
  /// **'Check the rest'**
  String get pilotAccountsCheckRest;

  /// Button that looks the imported pilots up in the pilot directory.
  ///
  /// In en, this message translates to:
  /// **'Find pilot accounts'**
  String get pilotAccountsFindButton;

  /// Heading above the pilot accounts the directory search found.
  ///
  /// In en, this message translates to:
  /// **'Pilot accounts found: {count}'**
  String pilotAccountsFoundHeading(int count);

  /// Explains what linking a found pilot account does.
  ///
  /// In en, this message translates to:
  /// **'Linking connects the pilot’s account to your pilot entry. Your pilot’s details are not changed.'**
  String get pilotAccountsFoundHint;

  /// Button that links the chosen pilot accounts; count is how many are ticked.
  ///
  /// In en, this message translates to:
  /// **'Link {count} selected'**
  String pilotAccountsLinkButton(int count);

  /// Result after linking pilot accounts; count is how many failed.
  ///
  /// In en, this message translates to:
  /// **'Could not link: {count}. They may no longer be listed. You can try again.'**
  String pilotAccountsLinkFailed(int count);

  /// Result after linking pilot accounts; count is how many were linked.
  ///
  /// In en, this message translates to:
  /// **'Linked: {count}.'**
  String pilotAccountsLinked(int count);

  /// Shown while the chosen pilot accounts are linked.
  ///
  /// In en, this message translates to:
  /// **'Linking pilot accounts…'**
  String get pilotAccountsLinking;

  /// Shown when the directory search found no pilot account for the imported pilots.
  ///
  /// In en, this message translates to:
  /// **'No listed pilot account matched.'**
  String get pilotAccountsNoneFound;

  /// Shown when some imported pilots were not looked up because the directory failed.
  ///
  /// In en, this message translates to:
  /// **'Not checked yet: {count}.'**
  String pilotAccountsNotChecked(int count);

  /// Offer on the finished CSV pilot import to look the imported pilots up in the pilot directory.
  ///
  /// In en, this message translates to:
  /// **'Some of these pilots may already have an RC Soar Score account. You can look for them in the pilot directory and link them. Only pilots who chose to be listed are found.'**
  String get pilotAccountsOffer;

  /// Shown when the server refuses more directory requests; count is how many pilots are left.
  ///
  /// In en, this message translates to:
  /// **'Too many requests for now. Not done yet: {count}. Try again in a few minutes.'**
  String pilotAccountsRateLimited(int count);

  /// Shown while the imported pilots are looked up in the pilot directory.
  ///
  /// In en, this message translates to:
  /// **'Looking in the pilot directory…'**
  String get pilotAccountsSearching;

  /// Note on pilots the directory search did not look up.
  ///
  /// In en, this message translates to:
  /// **'Not looked up: {count} (no email, FAI number or national ID, or already linked).'**
  String pilotAccountsSkipped(int count);

  /// Shown when the pilot directory could not be reached.
  ///
  /// In en, this message translates to:
  /// **'The pilot directory could not be reached. Try again later.'**
  String get pilotAccountsUnavailable;

  /// Cancel button of the pilot cards dialogs.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get pilotCardsCancel;

  /// Dismiss button on the QR codes created banner.
  ///
  /// In en, this message translates to:
  /// **'Dismiss'**
  String get pilotCardsDismiss;

  /// Lead of the banner after creating QR codes failed.
  ///
  /// In en, this message translates to:
  /// **'QR codes could not be created.'**
  String get pilotCardsFailedLead;

  /// Text of the banner after creating QR codes failed.
  ///
  /// In en, this message translates to:
  /// **'No QR codes were added. Check the connection and try again, or print without QR codes.'**
  String get pilotCardsFailedText;

  /// Button that loads the QR codes again.
  ///
  /// In en, this message translates to:
  /// **'Load QR codes'**
  String get pilotCardsLoadCodes;

  /// Lead of the banner when the invitations could not be read.
  ///
  /// In en, this message translates to:
  /// **'QR codes could not be loaded.'**
  String get pilotCardsLoadFailedLead;

  /// Text of the banner when the invitations could not be read.
  ///
  /// In en, this message translates to:
  /// **'The cards print without QR codes until they load. Check the connection and retry.'**
  String get pilotCardsLoadFailedText;

  /// Banner text when no selected card has a QR code.
  ///
  /// In en, this message translates to:
  /// **'Some cards have no QR code. Send invitations to add them.'**
  String get pilotCardsMissingAll;

  /// Banner text when some selected cards have no QR code.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 card has} other{{count} cards have}} no QR code. Send invitations to add them.'**
  String pilotCardsMissingCount(int count);

  /// Lead of the banner for cards that have no QR code.
  ///
  /// In en, this message translates to:
  /// **'No QR code.'**
  String get pilotCardsMissingLead;

  /// Added to the banner text when invitations cannot be sent, with the reason.
  ///
  /// In en, this message translates to:
  /// **'{reason} You can still print without QR codes.'**
  String pilotCardsMissingReason(String reason);

  /// Lead of the banner when the codes were created but could not be loaded back.
  ///
  /// In en, this message translates to:
  /// **'QR codes were created.'**
  String get pilotCardsNotLoadedLead;

  /// Text of the banner when the codes were created but could not be loaded back.
  ///
  /// In en, this message translates to:
  /// **'The QR codes could not be loaded, so the cards do not show them yet. No need to create them again: they already exist.'**
  String get pilotCardsNotLoadedText;

  /// Lead of the banner when the device is offline.
  ///
  /// In en, this message translates to:
  /// **'Offline.'**
  String get pilotCardsOfflineLead;

  /// Text of the banner when the device is offline.
  ///
  /// In en, this message translates to:
  /// **'Connect to send invitations. QR codes already issued still print.'**
  String get pilotCardsOfflineText;

  /// How many QR codes will be created.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 QR code} other{{count} QR codes}}'**
  String pilotCardsQrCount(int count);

  /// Reminder body when none of the selected cards has a QR code.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{This card doesn’t have a QR code yet.} other{None of these {count} cards have a QR code yet.}} Pilots without one can’t scan to enter scores.'**
  String pilotCardsReminderNone(int count);

  /// Reason beside the print reminder when the device is offline.
  ///
  /// In en, this message translates to:
  /// **'You’re offline, so invitations can’t be sent now. QR codes already issued still print.'**
  String get pilotCardsReminderOffline;

  /// Button in the print reminder that creates the QR codes, then prints.
  ///
  /// In en, this message translates to:
  /// **'Send invitations and print'**
  String get pilotCardsReminderSend;

  /// Reminder body when some of the selected cards have no QR code.
  ///
  /// In en, this message translates to:
  /// **'{missing} of {selected, plural, =1{1 card} other{{selected} cards}} {missing, plural, =1{doesn’t} other{don’t}} have a QR code yet. Pilots without one can’t scan to enter scores.'**
  String pilotCardsReminderSome(int missing, int selected);

  /// Title of the reminder shown before printing cards that have no QR code.
  ///
  /// In en, this message translates to:
  /// **'Some cards will print without QR codes.'**
  String get pilotCardsReminderTitle;

  /// Reason beside the print reminder when the contest was organized offline and has not synchronized.
  ///
  /// In en, this message translates to:
  /// **'This contest hasn’t synchronized, so QR codes can’t be made yet.'**
  String get pilotCardsReminderUnsynced;

  /// Button in the print reminder that prints the cards as they are.
  ///
  /// In en, this message translates to:
  /// **'Print without QR codes'**
  String get pilotCardsReminderWithout;

  /// Lead of the banner shown when every selected pilot already has an invitation.
  ///
  /// In en, this message translates to:
  /// **'Every card has a QR code.'**
  String get pilotCardsResendLead;

  /// Text of the banner that offers to send invitations again to the selected pilots.
  ///
  /// In en, this message translates to:
  /// **'To email these pilots their link again, send invitations. Nothing new is created.'**
  String get pilotCardsResendText;

  /// Retry button on the pilot cards banners.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get pilotCardsRetry;

  /// Button on the banner that creates the QR codes.
  ///
  /// In en, this message translates to:
  /// **'Send invitations'**
  String get pilotCardsSendAction;

  /// Body of the confirmation before invitations are sent: links and QR codes are created, and pilots with an address are emailed.
  ///
  /// In en, this message translates to:
  /// **'A link and QR code will be created for each of these pilots who has none, so the cards can carry them. Pilots with an email address on file are also emailed their link.'**
  String get pilotCardsSendBody;

  /// Confirm button that creates the QR codes on the pilot cards.
  ///
  /// In en, this message translates to:
  /// **'Send invitations'**
  String get pilotCardsSendConfirm;

  /// Follows the QR code count in the confirmation.
  ///
  /// In en, this message translates to:
  /// **' — one per pilot, the same on every reprint.'**
  String get pilotCardsSendCountNote;

  /// Title of the dialog that confirms creating the QR codes on the pilot cards.
  ///
  /// In en, this message translates to:
  /// **'Send invitations?'**
  String get pilotCardsSendTitle;

  /// Lead of the banner while QR codes are being created.
  ///
  /// In en, this message translates to:
  /// **'Creating QR codes.'**
  String get pilotCardsSendingLead;

  /// Text of the banner while QR codes are being created.
  ///
  /// In en, this message translates to:
  /// **'Creating {count, plural, =1{1 QR code} other{{count} QR codes}}. Print is paused until the codes are ready; you can keep changing options.'**
  String pilotCardsSendingText(int count);

  /// Lead of the banner after the QR codes were created.
  ///
  /// In en, this message translates to:
  /// **'QR codes created.'**
  String get pilotCardsSentLead;

  /// Text of the banner after the QR codes were created.
  ///
  /// In en, this message translates to:
  /// **'The cards now carry them.'**
  String get pilotCardsSentText;

  /// Reason invitations cannot be sent: existing links cannot be reproduced.
  ///
  /// In en, this message translates to:
  /// **'Some invitations can’t be shown as QR codes because the server’s invitation secret changed after they were issued.'**
  String get pilotCardsUnavailableLinks;

  /// Reason invitations cannot be sent: the server issues none.
  ///
  /// In en, this message translates to:
  /// **'This server doesn’t issue invitations, so QR codes can’t be made.'**
  String get pilotCardsUnavailableServer;

  /// Reason invitations cannot be sent: nobody is signed in.
  ///
  /// In en, this message translates to:
  /// **'Sign in to send invitations.'**
  String get pilotCardsUnavailableSignIn;

  /// Reason invitations cannot be sent: this build has no invitation support.
  ///
  /// In en, this message translates to:
  /// **'Sending invitations isn’t available in this version of the app yet.'**
  String get pilotCardsUnavailableVersion;

  /// Lead of the banner for a contest that has not synchronized.
  ///
  /// In en, this message translates to:
  /// **'No QR codes yet.'**
  String get pilotCardsUnsyncedLead;

  /// Text of the banner for a contest that has not synchronized.
  ///
  /// In en, this message translates to:
  /// **'This contest was organized offline and hasn’t synchronized. Sync it first to create QR codes. Cards print without them.'**
  String get pilotCardsUnsyncedText;

  /// Button on the participants page that imports pilots from a GliderScore database file.
  ///
  /// In en, this message translates to:
  /// **'Import pilots from GliderScore…'**
  String get pilotImportButton;

  /// Shown when a participant was edited during the pilot import review.
  ///
  /// In en, this message translates to:
  /// **'Your participants changed while you were reviewing. Review again before importing.'**
  String get pilotImportChangedDuringReview;

  /// Choice for a pilot that might be an existing participant: add a new one.
  ///
  /// In en, this message translates to:
  /// **'Add as new'**
  String get pilotImportChoiceAdd;

  /// Choice for a pilot that might be an existing participant: leave out.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get pilotImportChoiceSkip;

  /// Choice for a pilot that might be an existing participant: update that participant with details they lack.
  ///
  /// In en, this message translates to:
  /// **'Update {name}'**
  String pilotImportChoiceUpdate(String name);

  /// Button that opens the file chooser again after it failed.
  ///
  /// In en, this message translates to:
  /// **'Choose a file again'**
  String get pilotImportChooseAgain;

  /// Button that opens the file chooser in the pilot import dialog.
  ///
  /// In en, this message translates to:
  /// **'Choose file…'**
  String get pilotImportChooseButton;

  /// Button that saves the pilot import.
  ///
  /// In en, this message translates to:
  /// **'Import'**
  String get pilotImportConfirm;

  /// Row text when the identifiers of a pilot point at different participants.
  ///
  /// In en, this message translates to:
  /// **'Their email and registration numbers match different people in your list.'**
  String get pilotImportConflict;

  /// Note on the pilot import review about pilots without a usable country.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 pilot has no recognised country.} other{{count} pilots have no recognised country.}}'**
  String pilotImportCountryNote(int count);

  /// Says which CSV rows had an invalid email address that was left blank.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{The email address in row {rows} is not valid and was left blank.} other{The email addresses in rows {rows} are not valid and were left blank.}}'**
  String pilotImportCsvBadEmails(int count, String rows);

  /// Button on the Participants page that imports pilots from a CSV file.
  ///
  /// In en, this message translates to:
  /// **'Import pilots from CSV…'**
  String get pilotImportCsvButton;

  /// Marks a CSV pilot who looks like another pilot earlier in the same file.
  ///
  /// In en, this message translates to:
  /// **'Looks like the pilot in row {row}.'**
  String pilotImportCsvDuplicateOfRow(int row);

  /// Shown when the CSV file has no rows.
  ///
  /// In en, this message translates to:
  /// **'The file is empty. Add a header row and one pilot per row.'**
  String get pilotImportCsvEmpty;

  /// Explains the CSV pilot import before a file is chosen.
  ///
  /// In en, this message translates to:
  /// **'Choose a CSV file with one pilot per row. The file is read here and you review the pilots before anything is saved.'**
  String get pilotImportCsvIntro;

  /// Shown when the browser could not open a link in the CSV import dialog.
  ///
  /// In en, this message translates to:
  /// **'The link could not be opened.'**
  String get pilotImportCsvLinkFailed;

  /// Shown when the CSV file lacks a required column; the placeholder names the columns.
  ///
  /// In en, this message translates to:
  /// **'The header row is missing: {columns}.'**
  String pilotImportCsvMissingColumn(String columns);

  /// Link to the page that describes the columns of the pilot CSV file.
  ///
  /// In en, this message translates to:
  /// **'How to format the file'**
  String get pilotImportCsvSchemaLink;

  /// Says which CSV rows were left out for a missing name.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Row {rows} has no first or last name and was left out.} other{Rows {rows} have no first or last name and were left out.}}'**
  String pilotImportCsvSkippedRows(int count, String rows);

  /// Link that downloads an example pilot CSV file.
  ///
  /// In en, this message translates to:
  /// **'Download the template'**
  String get pilotImportCsvTemplateLink;

  /// Title of the dialog that imports pilots from a CSV file.
  ///
  /// In en, this message translates to:
  /// **'Import pilots from CSV'**
  String get pilotImportCsvTitle;

  /// Shown when the CSV file is bigger than one import accepts.
  ///
  /// In en, this message translates to:
  /// **'The file is larger than {kb} KB. Split the file and import the parts.'**
  String pilotImportCsvTooLarge(int kb);

  /// Shown when the CSV file has more pilots than one import accepts.
  ///
  /// In en, this message translates to:
  /// **'The file has {count} pilots, but one import takes at most {max}. Split the file and import the parts.'**
  String pilotImportCsvTooManyRows(int count, int max);

  /// Shown when the CSV file is not valid UTF-8 text.
  ///
  /// In en, this message translates to:
  /// **'The file could not be read as UTF-8 text. Save it as CSV (UTF-8) and try again.'**
  String get pilotImportCsvUnreadable;

  /// Lists the CSV columns the pilot import ignores.
  ///
  /// In en, this message translates to:
  /// **'Columns not used: {columns}.'**
  String pilotImportCsvUnusedColumns(String columns);

  /// Result of a pilot import.
  ///
  /// In en, this message translates to:
  /// **'Added {added}, updated {updated}, unchanged {unchanged}, left out {skipped}.'**
  String pilotImportDone(int added, int updated, int unchanged, int skipped);

  /// Button that closes the finished pilot import.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get pilotImportDoneButton;

  /// Note on the pilot import review naming GliderScore columns that are not imported.
  ///
  /// In en, this message translates to:
  /// **'Not imported, because participants have no place for them: {columns}.'**
  String pilotImportDroppedDetails(String columns);

  /// Row text when a pilot is the same person as an earlier row of the file.
  ///
  /// In en, this message translates to:
  /// **'Looks like another pilot earlier in this file.'**
  String get pilotImportDuplicateInFile;

  /// Shown when the pilot import fails.
  ///
  /// In en, this message translates to:
  /// **'The import did not work. {reason}'**
  String pilotImportFailed(String reason);

  /// Name of a participant detail in the list of details an import updates.
  ///
  /// In en, this message translates to:
  /// **'city'**
  String get pilotImportFieldCity;

  /// Name of a participant detail in the list of details an import updates.
  ///
  /// In en, this message translates to:
  /// **'club'**
  String get pilotImportFieldClub;

  /// Name of a participant detail in the list of details an import updates.
  ///
  /// In en, this message translates to:
  /// **'country'**
  String get pilotImportFieldCountry;

  /// Name of a participant detail in the list of details an import updates.
  ///
  /// In en, this message translates to:
  /// **'email'**
  String get pilotImportFieldEmail;

  /// Name of a participant detail in the list of details an import updates.
  ///
  /// In en, this message translates to:
  /// **'FAI number'**
  String get pilotImportFieldFai;

  /// Name of the first-name field in a pilot import review.
  ///
  /// In en, this message translates to:
  /// **'first name'**
  String get pilotImportFieldFirstName;

  /// Name of the last-name field in a pilot import review.
  ///
  /// In en, this message translates to:
  /// **'last name'**
  String get pilotImportFieldLastName;

  /// Name of a participant detail in the list of details an import updates.
  ///
  /// In en, this message translates to:
  /// **'national ID'**
  String get pilotImportFieldNationalId;

  /// Name of a participant detail in the list of details an import updates.
  ///
  /// In en, this message translates to:
  /// **'state'**
  String get pilotImportFieldState;

  /// Row text for a GliderScore pilot whose remembered link is under review, so it cannot be imported yet.
  ///
  /// In en, this message translates to:
  /// **'Waiting for your decision in Account sync: two devices linked this pilot to different participants.'**
  String get pilotImportLinkReview;

  /// Shown when an import is stopped because a pilot's link needs a decision first.
  ///
  /// In en, this message translates to:
  /// **'A pilot in this import was linked to different participants on two devices. Decide the link in Account sync, then review again.'**
  String get pilotImportLinkReviewPending;

  /// Shown above the pilot review when another installation manages the remembered pilot links.
  ///
  /// In en, this message translates to:
  /// **'Another computer manages the remembered GliderScore pilot links for this account, so this import cannot reuse or change them. You can import without remembered links: you confirm each match yourself and the saved links stay as they are.'**
  String get pilotImportManagedElsewhere;

  /// Shown when a save was stopped because another installation manages the remembered pilot links.
  ///
  /// In en, this message translates to:
  /// **'Another computer now manages the remembered pilot links, so nothing was saved. Review again, then import without remembered links.'**
  String get pilotImportManagedElsewhereNow;

  /// Shown when the GliderScore file holds no pilots to import.
  ///
  /// In en, this message translates to:
  /// **'No pilots were found in this file.'**
  String get pilotImportNoPilots;

  /// Shown while the GliderScore file is read.
  ///
  /// In en, this message translates to:
  /// **'Reading {file}…'**
  String pilotImportReading(String file);

  /// Button that rebuilds the pilot import review.
  ///
  /// In en, this message translates to:
  /// **'Review again'**
  String get pilotImportReviewAgain;

  /// Shown while the pilots are saved.
  ///
  /// In en, this message translates to:
  /// **'Saving pilots…'**
  String get pilotImportSaving;

  /// Note on the pilot import review about rows that were skipped.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 row could not be used (no name or pilot number).} other{{count} rows could not be used (no name or pilot number).}}'**
  String pilotImportSkippedRows(int count);

  /// Explains why a remembered pilot needs approval again.
  ///
  /// In en, this message translates to:
  /// **'GliderScore details changed. Select to approve this import.'**
  String get pilotImportSourceChanged;

  /// A source pilot field changed since the last confirmed import.
  ///
  /// In en, this message translates to:
  /// **'{field}: {before} → {after}'**
  String pilotImportSourceFieldChange(
    String field,
    String before,
    String after,
  );

  /// Note on the pilot import review about GliderScore test pilots that were left out.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 GliderScore test pilot (last name starting ZZ) was left out.} other{{count} GliderScore test pilots (last name starting ZZ) were left out.}}'**
  String pilotImportTestPilots(int count);

  /// Title of the pilot import dialog.
  ///
  /// In en, this message translates to:
  /// **'Import pilots from GliderScore'**
  String get pilotImportTitle;

  /// Warning on the pilot import review when the file was too large to read fully.
  ///
  /// In en, this message translates to:
  /// **'The file has more pilots than could be read. Some are missing.'**
  String get pilotImportTruncated;

  /// Shown when the GliderScore reader is missing.
  ///
  /// In en, this message translates to:
  /// **'Importing from GliderScore is not available on this computer.'**
  String get pilotImportUnavailable;

  /// Row text naming the details an import adds to an existing participant.
  ///
  /// In en, this message translates to:
  /// **'Will update: {fields}'**
  String pilotImportWillUpdate(String fields);

  /// Button that reviews the same file without the remembered pilot links.
  ///
  /// In en, this message translates to:
  /// **'Import without remembered links'**
  String get pilotImportWithoutLinks;

  /// Shown above the pilot review during a one-time import without remembered links.
  ///
  /// In en, this message translates to:
  /// **'Importing without remembered links: confirm each match below. The saved links stay as they are.'**
  String get pilotImportWithoutLinksActive;

  /// Shown when the link under review changed before the decision arrived.
  ///
  /// In en, this message translates to:
  /// **'This pilot\'s link changed while you were reviewing. The comparison is refreshed; decide again.'**
  String get pilotLinkReviewChanged;

  /// Explains the pilot link review.
  ///
  /// In en, this message translates to:
  /// **'Two devices linked this pilot to different participants. Choose the participant this pilot is linked to on every device.'**
  String get pilotLinkReviewIntro;

  /// Button that keeps the account's link.
  ///
  /// In en, this message translates to:
  /// **'Keep {name}'**
  String pilotLinkReviewKeep(String name);

  /// The participant the account's link names.
  ///
  /// In en, this message translates to:
  /// **'Link the account has now: {name}'**
  String pilotLinkReviewKept(String name);

  /// Shown instead of a name when the participant is not in the list.
  ///
  /// In en, this message translates to:
  /// **'a participant who is not in your list'**
  String get pilotLinkReviewNoParticipant;

  /// The participant the other device's latest link names.
  ///
  /// In en, this message translates to:
  /// **'Link from the other device: {name}'**
  String pilotLinkReviewOther(String name);

  /// Label of the participant picker in the pilot link review.
  ///
  /// In en, this message translates to:
  /// **'Or choose another participant'**
  String get pilotLinkReviewPick;

  /// Shown when the participant picked for a pilot link was deleted before the choice was saved.
  ///
  /// In en, this message translates to:
  /// **'That participant is no longer available. Pick another participant.'**
  String get pilotLinkReviewPickRefused;

  /// Names the GliderScore pilot whose link is being reviewed.
  ///
  /// In en, this message translates to:
  /// **'GliderScore pilot {number}'**
  String pilotLinkReviewTitle(int number);

  /// Button that takes the other device's link.
  ///
  /// In en, this message translates to:
  /// **'Use {name}'**
  String pilotLinkReviewUse(String name);

  /// Button that links the pilot to the participant picked in the review.
  ///
  /// In en, this message translates to:
  /// **'Use this participant'**
  String get pilotLinkReviewUsePicked;

  /// Snackbar shown when a preference was changed while signed out, so it cannot be stored on an account.
  ///
  /// In en, this message translates to:
  /// **'Sign in to keep this on your account. It applies until you close the app.'**
  String get preferencesNeedSignIn;

  /// Body of the make public dialog.
  ///
  /// In en, this message translates to:
  /// **'The results will be listed on the public site, where anyone can find them.'**
  String get publicDialogBody;

  /// Confirm button of the make public dialog.
  ///
  /// In en, this message translates to:
  /// **'Make public'**
  String get publicDialogConfirm;

  /// Title of the confirmation dialog for making a publication Public.
  ///
  /// In en, this message translates to:
  /// **'Make results public?'**
  String get publicDialogTitle;

  /// Button that lists the publication on the public site.
  ///
  /// In en, this message translates to:
  /// **'Make public'**
  String get publicationActionMakePublic;

  /// Button that removes the publication from the public list but keeps its link working.
  ///
  /// In en, this message translates to:
  /// **'Make unlisted'**
  String get publicationActionMakeUnlisted;

  /// Button on the workspace card that opens the Publication page.
  ///
  /// In en, this message translates to:
  /// **'Open Publication page'**
  String get publicationActionOpenPage;

  /// Button that starts publishing a contest for the first time.
  ///
  /// In en, this message translates to:
  /// **'Publish results'**
  String get publicationActionPublish;

  /// Button that asks a system administrator to remove the publication from public view.
  ///
  /// In en, this message translates to:
  /// **'Request delisting'**
  String get publicationActionRequestDelisting;

  /// Button that reads the publication again after a failed read.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get publicationActionRetry;

  /// Button that publishes the contest's current results again.
  ///
  /// In en, this message translates to:
  /// **'Publish update'**
  String get publicationActionUpdate;

  /// Button that withdraws the pending delisting request.
  ///
  /// In en, this message translates to:
  /// **'Withdraw delisting request'**
  String get publicationActionWithdrawDelisting;

  /// Title of the publication card on the contest workspace and of the Publication page.
  ///
  /// In en, this message translates to:
  /// **'Publication'**
  String get publicationCardTitle;

  /// Link from the publication card to the configuration page where the update policy is set.
  ///
  /// In en, this message translates to:
  /// **'Change in Configuration'**
  String get publicationChangePolicy;

  /// Snackbar after a delisting request was made.
  ///
  /// In en, this message translates to:
  /// **'Delisting requested.'**
  String get publicationDelistRequestedDone;

  /// Snackbar after a delisting request was withdrawn.
  ///
  /// In en, this message translates to:
  /// **'Delisting request withdrawn.'**
  String get publicationDelistWithdrawnDone;

  /// Cancel button of the publication dialogs.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get publicationDialogCancel;

  /// Change refused because the publication is delisted.
  ///
  /// In en, this message translates to:
  /// **'This publication was delisted and can no longer change.'**
  String get publicationFailDelisted;

  /// Change failed because of a network error.
  ///
  /// In en, this message translates to:
  /// **'The server could not be reached. Check your connection and try again.'**
  String get publicationFailNetwork;

  /// Change refused because the caller is not the director.
  ///
  /// In en, this message translates to:
  /// **'Only the contest\'s director can publish it.'**
  String get publicationFailNotDirector;

  /// Delisting refused because the publication is not Public.
  ///
  /// In en, this message translates to:
  /// **'Delisting can only be requested for a Public publication.'**
  String get publicationFailNotPublic;

  /// Publish refused for another conflict.
  ///
  /// In en, this message translates to:
  /// **'The contest is not ready to publish yet.'**
  String get publicationFailNotReady;

  /// Shown when the hosted server does not know the contest because it has not synced.
  ///
  /// In en, this message translates to:
  /// **'The server does not have this contest yet. Wait for it to sync, then publish again.'**
  String get publicationFailNotSynced;

  /// Withdrawing refused because no request is pending.
  ///
  /// In en, this message translates to:
  /// **'There is no pending delisting request any more.'**
  String get publicationFailNothingPending;

  /// Change failed for an unknown reason.
  ///
  /// In en, this message translates to:
  /// **'Publishing failed. Try again.'**
  String get publicationFailOther;

  /// Shown when publishing was refused because nobody is signed in.
  ///
  /// In en, this message translates to:
  /// **'Sign in to publish this contest.'**
  String get publicationFailSignIn;

  /// Shown when the server refused a publication call although the director was signed in.
  ///
  /// In en, this message translates to:
  /// **'Your sign-in expired. Sign in again to publish this contest.'**
  String get publicationFailSignInExpired;

  /// Publish refused because the contest moved on.
  ///
  /// In en, this message translates to:
  /// **'The contest changed since you opened this page. Review it and publish again.'**
  String get publicationFailStaleContest;

  /// Publish refused because results are stale.
  ///
  /// In en, this message translates to:
  /// **'The results are out of date. Recalculate them and publish again.'**
  String get publicationFailStaleResults;

  /// Change refused because the server cannot publish.
  ///
  /// In en, this message translates to:
  /// **'This server does not publish contests.'**
  String get publicationFailUnavailable;

  /// Reason a publication action is disabled while offline.
  ///
  /// In en, this message translates to:
  /// **'Needs a connection.'**
  String get publicationNeedsConnection;

  /// Hint shown on the Publication page for a contest that is not completed.
  ///
  /// In en, this message translates to:
  /// **'You can publish at any time. Most directors publish once the contest is completed.'**
  String get publicationNotCompletedHint;

  /// Publication page: the projection revision.
  ///
  /// In en, this message translates to:
  /// **'Copy {number}'**
  String publicationPageCopyNumber(String number);

  /// Publication page: a delisting request is waiting.
  ///
  /// In en, this message translates to:
  /// **'Delisting requested {time}. A system administrator will decide.'**
  String publicationPageDelistPending(String time);

  /// Publication page: contest revision of the latest copy.
  ///
  /// In en, this message translates to:
  /// **'Made from contest revision {revision}'**
  String publicationPageFromRevision(String revision);

  /// History list: the update policy published this copy after a score.
  ///
  /// In en, this message translates to:
  /// **'Updated automatically'**
  String get publicationPageHistoryAutomatic;

  /// Publication history attribution when the publisher is not known to be the current account.
  ///
  /// In en, this message translates to:
  /// **'Published by a director'**
  String get publicationPageHistoryByDirector;

  /// History list: the director published this copy.
  ///
  /// In en, this message translates to:
  /// **'Published by you'**
  String get publicationPageHistoryByYou;

  /// One published copy in the history list.
  ///
  /// In en, this message translates to:
  /// **'Copy {number}, from contest revision {revision}, {time}'**
  String publicationPageHistoryEntry(
    String number,
    String revision,
    String time,
  );

  /// Shown instead of the history list when reading it failed.
  ///
  /// In en, this message translates to:
  /// **'The publication history could not be read.'**
  String get publicationPageHistoryFailed;

  /// Heading of the list of every published copy on the Publication page.
  ///
  /// In en, this message translates to:
  /// **'Publication history'**
  String get publicationPageHistoryTitle;

  /// Heading on the Publication page for the current projection.
  ///
  /// In en, this message translates to:
  /// **'Latest published copy'**
  String get publicationPageLatestCopy;

  /// Publication page: failure to load the contest.
  ///
  /// In en, this message translates to:
  /// **'The contest could not be loaded.'**
  String get publicationPageLoadFailed;

  /// Publication page: empty state before the first publish.
  ///
  /// In en, this message translates to:
  /// **'Nothing has been published yet.'**
  String get publicationPageNoCopy;

  /// Publication page: when the latest copy was made.
  ///
  /// In en, this message translates to:
  /// **'Published {time}'**
  String publicationPagePublishedAt(String time);

  /// The public update policy Automatic, read only.
  ///
  /// In en, this message translates to:
  /// **'Public updates: automatic after each score.'**
  String get publicationPolicyAutomatic;

  /// The public update policy Manual, read only.
  ///
  /// In en, this message translates to:
  /// **'Public updates: only when you publish.'**
  String get publicationPolicyManual;

  /// The public update policy RoundCompletion, read only.
  ///
  /// In en, this message translates to:
  /// **'Public updates: after each completed round.'**
  String get publicationPolicyRoundCompletion;

  /// Shown when the contest has no saved public update policy.
  ///
  /// In en, this message translates to:
  /// **'Public updates: not set yet.'**
  String get publicationPolicyUnknown;

  /// Shown instead of the public update policy when the contest's configuration could not be read.
  ///
  /// In en, this message translates to:
  /// **'Public updates: the policy could not be read.'**
  String get publicationPolicyUnreadable;

  /// Snackbar after a successful publish.
  ///
  /// In en, this message translates to:
  /// **'Results published.'**
  String get publicationPublishedDone;

  /// Snackbar when publishing worked but the request to make the publication Public got no success answer; it may or may not have taken effect. Make public is the button's label, Unlisted the visibility name.
  ///
  /// In en, this message translates to:
  /// **'Results published, but the app couldn\'t confirm the public listing. Check the visibility, and use Make public if it is still Unlisted.'**
  String get publicationPublishedListingUnconfirmed;

  /// Snackbar after publishing and making the publication Public.
  ///
  /// In en, this message translates to:
  /// **'Results published and listed publicly.'**
  String get publicationPublishedPublicDone;

  /// Publication card: when the results were last published.
  ///
  /// In en, this message translates to:
  /// **'Last published {time}.'**
  String publicationScopePublished(String time);

  /// What publishing does, shown on the publication card before the first publish.
  ///
  /// In en, this message translates to:
  /// **'Publishing puts a copy of the results on the public site. You choose whether to list it publicly or share it only by link.'**
  String get publicationScopeUnpublished;

  /// Reason publishing is disabled while nobody is signed in.
  ///
  /// In en, this message translates to:
  /// **'Sign in to publish. Publishing goes through the hosted server.'**
  String get publicationSignInReason;

  /// Current publication state: published with the given visibility.
  ///
  /// In en, this message translates to:
  /// **'Published, {visibility}'**
  String publicationStatePublished(String visibility);

  /// Current publication state: published with the given visibility and a delisting request waiting for a system administrator.
  ///
  /// In en, this message translates to:
  /// **'Published, {visibility}. Delisting requested.'**
  String publicationStatePublishedDelistPending(String visibility);

  /// Current publication state when nobody is signed in, so the hosted server cannot be asked.
  ///
  /// In en, this message translates to:
  /// **'Sign in required'**
  String get publicationStateSignIn;

  /// Current publication state when the server does not publish contests.
  ///
  /// In en, this message translates to:
  /// **'Not available'**
  String get publicationStateUnavailable;

  /// Current publication state when it could not be read.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get publicationStateUnknown;

  /// Current publication state: the contest was never published.
  ///
  /// In en, this message translates to:
  /// **'Unpublished'**
  String get publicationStateUnpublished;

  /// Reason publishing is disabled on an embedded server.
  ///
  /// In en, this message translates to:
  /// **'This server does not publish contests.'**
  String get publicationUnavailableReason;

  /// Reason publishing is disabled when reading the publication failed.
  ///
  /// In en, this message translates to:
  /// **'The publication could not be read, so its state is not shown.'**
  String get publicationUnknownReason;

  /// Visibility of a publication removed from public view.
  ///
  /// In en, this message translates to:
  /// **'Delisted'**
  String get publicationVisibilityDelisted;

  /// Snackbar after a visibility change.
  ///
  /// In en, this message translates to:
  /// **'Visibility is now {visibility}.'**
  String publicationVisibilityDone(String visibility);

  /// Visibility of a publication listed on the public site.
  ///
  /// In en, this message translates to:
  /// **'Public'**
  String get publicationVisibilityPublic;

  /// Visibility of a publication that only people with the link can see.
  ///
  /// In en, this message translates to:
  /// **'Unlisted'**
  String get publicationVisibilityUnlisted;

  /// First line of the publish confirmation dialog.
  ///
  /// In en, this message translates to:
  /// **'This copies the contest as it is now to the public site.'**
  String get publishDialogBody;

  /// Confirm button of the publish dialog.
  ///
  /// In en, this message translates to:
  /// **'Publish'**
  String get publishDialogConfirm;

  /// Publish dialog: checkbox that also makes the publication Public.
  ///
  /// In en, this message translates to:
  /// **'List publicly on the public site'**
  String get publishDialogListPublicly;

  /// Publish dialog: what the list publicly checkbox does.
  ///
  /// In en, this message translates to:
  /// **'Anyone can find the results.'**
  String get publishDialogListPubliclyHint;

  /// Publish dialog: the contest revision that will be published.
  ///
  /// In en, this message translates to:
  /// **'Contest revision: {revision}'**
  String publishDialogRevision(String revision);

  /// Title of the confirmation dialog for publishing.
  ///
  /// In en, this message translates to:
  /// **'Publish results?'**
  String get publishDialogTitle;

  /// Publish dialog: who can see the publication afterwards.
  ///
  /// In en, this message translates to:
  /// **'Visibility: {visibility}'**
  String publishDialogVisibility(String visibility);

  /// The pilot was awarded this re-flight.
  ///
  /// In en, this message translates to:
  /// **'Claimed the re-flight'**
  String get reFlightDetailClaimed;

  /// This flight supplies the pilot's round score.
  ///
  /// In en, this message translates to:
  /// **'Counts for the round'**
  String get reFlightDetailCounts;

  /// Heading over the pilot's flights in the re-flight detail view.
  ///
  /// In en, this message translates to:
  /// **'Flights this round'**
  String get reFlightDetailFlightsHeading;

  /// Names a re-flight by its source group and re-flight number.
  ///
  /// In en, this message translates to:
  /// **'Group {source}, Re-Flight {number}'**
  String reFlightDetailLine(String source, int number);

  /// The re-flight detail view when none of the pilot's flights has a calculated result.
  ///
  /// In en, this message translates to:
  /// **'No flight of this pilot has a result yet.'**
  String get reFlightDetailNoFlights;

  /// The pilot flew this re-flight without being awarded it.
  ///
  /// In en, this message translates to:
  /// **'Did not claim the re-flight'**
  String get reFlightDetailNotClaimed;

  /// This flight does not supply the pilot's round score.
  ///
  /// In en, this message translates to:
  /// **'Does not count'**
  String get reFlightDetailNotCounted;

  /// A pilot's first flight of the round in the re-flight detail view.
  ///
  /// In en, this message translates to:
  /// **'Group {group}, original flight'**
  String reFlightDetailOriginalFlight(String group);

  /// In the re-flight list: the pilot of the detail view claimed this re-flight.
  ///
  /// In en, this message translates to:
  /// **'This pilot was awarded it'**
  String get reFlightDetailPilotClaimed;

  /// A pilot's re-flight in the re-flight detail view.
  ///
  /// In en, this message translates to:
  /// **'Group {group}, re-flight'**
  String reFlightDetailReFlight(String group);

  /// Heading over the round's re-flights in the re-flight detail view.
  ///
  /// In en, this message translates to:
  /// **'Re-flights of this round'**
  String get reFlightDetailReFlightsHeading;

  /// The normalized score of one flight, which is normalized in its own group.
  ///
  /// In en, this message translates to:
  /// **'{score} in its own group'**
  String reFlightDetailScore(String score);

  /// Title of the re-flight detail view.
  ///
  /// In en, this message translates to:
  /// **'Round {round} result, {pilot}'**
  String reFlightDetailTitle(int round, String pilot);

  /// Name of a re-flight group, shown after the word Group, such as "B, Re-Flight 1".
  ///
  /// In en, this message translates to:
  /// **'{source}, Re-Flight {number}'**
  String reFlightGroupName(String source, int number);

  /// A cancelled re-flight, ignored in results.
  ///
  /// In en, this message translates to:
  /// **'cancelled'**
  String get reFlightStatusCancelled;

  /// A re-flight whose flights are all scored.
  ///
  /// In en, this message translates to:
  /// **'flown'**
  String get reFlightStatusFinalized;

  /// A re-flight that is not yet ready to fly.
  ///
  /// In en, this message translates to:
  /// **'being arranged'**
  String get reFlightStatusPending;

  /// A re-flight whose group is set and has not flown.
  ///
  /// In en, this message translates to:
  /// **'ready to fly'**
  String get reFlightStatusReady;

  /// A move-to-group re-flight and the group it flies in.
  ///
  /// In en, this message translates to:
  /// **'moved into Group {group}'**
  String reFlightTypeMoveToGroup(String group);

  /// A random draw re-flight and the group it flies as.
  ///
  /// In en, this message translates to:
  /// **'random draw, flown as Group {group}'**
  String reFlightTypeRandomDraw(String group);

  /// A whole-group re-flight and the group it flies as.
  ///
  /// In en, this message translates to:
  /// **'whole group flown again as Group {group}'**
  String reFlightTypeReflyGroup(String group);

  /// Why the switch of a pilot who was already re-flown is disabled.
  ///
  /// In en, this message translates to:
  /// **'Already re-flown from this group'**
  String get reFlyAlreadyNote;

  /// Button that returns to the scoring page.
  ///
  /// In en, this message translates to:
  /// **'Back to scoring'**
  String get reFlyBack;

  /// Re-flight block for a pilot who keeps the better of two scores.
  ///
  /// In en, this message translates to:
  /// **'{pilot} also flies in {name}. The better of the two scores is the round {round} score.'**
  String reFlyBandBetterText(String pilot, String name, int round);

  /// Title of the re-flight block for a pilot who keeps the better score.
  ///
  /// In en, this message translates to:
  /// **'Better of two flights'**
  String get reFlyBandBetterTitle;

  /// A flight that supplies the round score.
  ///
  /// In en, this message translates to:
  /// **'Counts'**
  String get reFlyBandCounts;

  /// Re-flight block on the flight a pilot was granted.
  ///
  /// In en, this message translates to:
  /// **'This flight is {pilot}’s round {round} score. The {other} flight doesn’t count.'**
  String reFlyBandFlightText(String pilot, int round, String other);

  /// Button that opens the group a claimant flies in.
  ///
  /// In en, this message translates to:
  /// **'Go to {name}'**
  String reFlyBandGo(String name);

  /// Title of the re-flight block for a pilot granted a re-flight.
  ///
  /// In en, this message translates to:
  /// **'Re-Flight granted'**
  String get reFlyBandGrantedTitle;

  /// A flight that does not supply the round score.
  ///
  /// In en, this message translates to:
  /// **'Not counted'**
  String get reFlyBandNotCounted;

  /// A flight of a re-flight without a score.
  ///
  /// In en, this message translates to:
  /// **'Not flown yet'**
  String get reFlyBandNotFlown;

  /// Re-flight block on a claimant’s original row.
  ///
  /// In en, this message translates to:
  /// **'{pilot} flies again in {where}. That flight is the round {round} score; this {here} flight doesn’t count.'**
  String reFlyBandOriginalText(
    String pilot,
    String where,
    int round,
    String here,
  );

  /// A flown flight whose comparison waits for the other.
  ///
  /// In en, this message translates to:
  /// **'Waiting'**
  String get reFlyBandWaiting;

  /// Why Create group is disabled when no pilot is granted the re-flight.
  ///
  /// In en, this message translates to:
  /// **'Turn on Re-Flight granted for at least one pilot.'**
  String get reFlyBlockedNoGrant;

  /// Why Create group is disabled when the reason is empty.
  ///
  /// In en, this message translates to:
  /// **'Enter a reason.'**
  String get reFlyBlockedNoReason;

  /// Button that cancels the re-flight.
  ///
  /// In en, this message translates to:
  /// **'Cancel re-flight'**
  String get reFlyCancelConfirm;

  /// Message after a re-flight is cancelled.
  ///
  /// In en, this message translates to:
  /// **'{name} cancelled. Original scores count.'**
  String reFlyCancelDone(String name);

  /// Title shown when cancelling a re-flight fails.
  ///
  /// In en, this message translates to:
  /// **'The re-flight wasn’t cancelled'**
  String get reFlyCancelFailedTitle;

  /// What cancelling a re-flight group does. The name is such as "Group B, Re-Flight 1".
  ///
  /// In en, this message translates to:
  /// **'{name} is cancelled and its group disappears. Each pilot’s original score counts again. The cancellation is kept in the history.'**
  String reFlyCancelGroupBody(String name);

  /// Closes the cancel dialog without cancelling.
  ///
  /// In en, this message translates to:
  /// **'Keep re-flight'**
  String get reFlyCancelKeep;

  /// Menu item that cancels a re-flight.
  ///
  /// In en, this message translates to:
  /// **'Cancel re-flight…'**
  String get reFlyCancelMenu;

  /// What cancelling a re-flight by moving a pilot does.
  ///
  /// In en, this message translates to:
  /// **'{pilot}’s move to Group {group} is cancelled and that flight disappears. The original flight counts again. The cancellation is kept in the history.'**
  String reFlyCancelMoveBody(String pilot, String group);

  /// Why Cancel re-flight is off.
  ///
  /// In en, this message translates to:
  /// **'Finalized re-flights can’t be cancelled here'**
  String get reFlyCancelNoteFinalized;

  /// Why Cancel re-flight is off.
  ///
  /// In en, this message translates to:
  /// **'A later re-flight follows. Cancel that one first'**
  String get reFlyCancelNoteFollowUp;

  /// Why Cancel re-flight is off.
  ///
  /// In en, this message translates to:
  /// **'Scores are entered in this re-flight'**
  String get reFlyCancelNoteScores;

  /// Said while a cancellation waits for its answer.
  ///
  /// In en, this message translates to:
  /// **'Still cancelling the re-flight.'**
  String get reFlyCancelPending;

  /// Reason stored with a cancelled re-flight.
  ///
  /// In en, this message translates to:
  /// **'Re-flight cancelled'**
  String get reFlyCancelReason;

  /// Title of the dialog that confirms cancelling a re-flight.
  ///
  /// In en, this message translates to:
  /// **'Cancel this re-flight?'**
  String get reFlyCancelTitle;

  /// Chip of a re-flight group whose flights are all official.
  ///
  /// In en, this message translates to:
  /// **'Finalized'**
  String get reFlyChipFinalized;

  /// Chip of a re-flight group that is not yet ready.
  ///
  /// In en, this message translates to:
  /// **'Being arranged'**
  String get reFlyChipPending;

  /// Chip of a re-flight group that waits to be flown.
  ///
  /// In en, this message translates to:
  /// **'Ready to fly'**
  String get reFlyChipReady;

  /// Label of the check beside the score that counts.
  ///
  /// In en, this message translates to:
  /// **'Counts as the round score'**
  String get reFlyCountsSemantic;

  /// Button that creates the re-flight group.
  ///
  /// In en, this message translates to:
  /// **'Create group'**
  String get reFlyCreate;

  /// Message after a re-flight group is created. The group is its full name, such as "Group B, Re-Flight 1".
  ///
  /// In en, this message translates to:
  /// **'{group} created. It’s ready to fly.'**
  String reFlyCreated(String group);

  /// Body of the question asked before re-flying a group. Wording fixed by the design brief.
  ///
  /// In en, this message translates to:
  /// **'A re-flight of this group as its participation currently stands can be performed. Original scores are kept and the final round score for the pilot will be the better of the two. Non-entered scores will be counted as a zero. Select ‘No’ if a random draw re-flight is to be performed. Select the ‘Cancel’ button and use the action menu on a pilot’s row to move single pilots to a later group.'**
  String get reFlyDialogBody;

  /// Button answering No to a re-flight question.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get reFlyDialogNo;

  /// Title of the question asked before re-flying a group.
  ///
  /// In en, this message translates to:
  /// **'Re-fly whole group?'**
  String get reFlyDialogTitle;

  /// Button that confirms re-flying the whole group.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get reFlyDialogYes;

  /// Choice: the pilot flies in the re-flight group without being granted it.
  ///
  /// In en, this message translates to:
  /// **'Accepts'**
  String get reFlyDrawAccepts;

  /// Spoken after Add Random.
  ///
  /// In en, this message translates to:
  /// **'{name} added at random. Choose Accepts or Declines.'**
  String reFlyDrawAddedRandom(String name);

  /// Spoken after a pilot is added with the search.
  ///
  /// In en, this message translates to:
  /// **'{name} added, Re-Flight granted.'**
  String reFlyDrawAddedSearch(String name);

  /// Why Create group is off.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 pilot needs a choice.} other{{count} pilots need a choice.}}'**
  String reFlyDrawBlockedChoice(int count);

  /// Why Create group is off.
  ///
  /// In en, this message translates to:
  /// **'Tick “I understand” first.'**
  String get reFlyDrawBlockedDeviation;

  /// Why Create group is off.
  ///
  /// In en, this message translates to:
  /// **'Mark at least one pilot Re-Flight granted.'**
  String get reFlyDrawBlockedGrant;

  /// Why Create group is off: a listed pilot and what is wrong with them.
  ///
  /// In en, this message translates to:
  /// **'{name}: {reason}'**
  String reFlyDrawBlockedPilot(String name, String reason);

  /// Why Create group is off.
  ///
  /// In en, this message translates to:
  /// **'Confirm the smaller group.'**
  String get reFlyDrawBlockedSmall;

  /// Why Create group is off.
  ///
  /// In en, this message translates to:
  /// **'Add at least 2 pilots.'**
  String get reFlyDrawBlockedTwo;

  /// Why a pilot cannot be granted a re-flight, when no better reason is known.
  ///
  /// In en, this message translates to:
  /// **'Can’t be granted a re-flight'**
  String get reFlyDrawCannotGrant;

  /// Spoken label of the choices of a listed pilot.
  ///
  /// In en, this message translates to:
  /// **'Choice for {name}'**
  String reFlyDrawChoiceFor(String name);

  /// How full the re-flight group is.
  ///
  /// In en, this message translates to:
  /// **'{count} of {size} places filled'**
  String reFlyDrawCount(int count, int size);

  /// How many listed pilots declined.
  ///
  /// In en, this message translates to:
  /// **'{count} declined, not counted'**
  String reFlyDrawDeclinedCount(int count);

  /// Choice: the pilot declines to fly in the re-flight group.
  ///
  /// In en, this message translates to:
  /// **'Declines'**
  String get reFlyDrawDeclines;

  /// Body of the notice that a move was possible.
  ///
  /// In en, this message translates to:
  /// **'Moving {name} into Group {group} would also give a re-flight within this round, without drawing extra pilots.'**
  String reFlyDrawDevBody(String name, String group);

  /// Checkbox acknowledging the deviation.
  ///
  /// In en, this message translates to:
  /// **'I understand, create a re-flight group instead'**
  String get reFlyDrawDevConfirm;

  /// Title of the notice that a move was possible.
  ///
  /// In en, this message translates to:
  /// **'Moving the pilot was the preferred option'**
  String get reFlyDrawDevTitle;

  /// Text shown while no pilot is listed.
  ///
  /// In en, this message translates to:
  /// **'Find each one above. Then use Add Random to fill the group with pilots drawn at random.'**
  String get reFlyDrawEmptyBody;

  /// Title shown while no pilot is listed.
  ///
  /// In en, this message translates to:
  /// **'Add the pilots granted a re-flight'**
  String get reFlyDrawEmptyTitle;

  /// Line above the title of the page that puts together a drawn re-flight group.
  ///
  /// In en, this message translates to:
  /// **'Round {round} · Drawn re-flight'**
  String reFlyDrawEyebrow(int round);

  /// Error on the draw page after the server refused to create the group.
  ///
  /// In en, this message translates to:
  /// **'{reason} Nothing was saved, and your group is kept here. Check it and try again.'**
  String reFlyDrawFailedBody(String reason);

  /// Why a search result cannot be added.
  ///
  /// In en, this message translates to:
  /// **'Group is full'**
  String get reFlyDrawFull;

  /// Under a listed pilot: drawn by Add Random.
  ///
  /// In en, this message translates to:
  /// **'Added at random'**
  String get reFlyDrawHowRandom;

  /// Under a listed pilot: selected on the scoring page.
  ///
  /// In en, this message translates to:
  /// **'From the row menu'**
  String get reFlyDrawHowRow;

  /// Under a listed pilot: found with the search.
  ///
  /// In en, this message translates to:
  /// **'Added by search'**
  String get reFlyDrawHowSearch;

  /// Introduction of the draw page.
  ///
  /// In en, this message translates to:
  /// **'Add the pilots granted a re-flight, then fill the group with pilots drawn at random. Pilots granted a re-flight get the re-flight result; the others keep the better of their two scores. The group is added at the end of round {round}.'**
  String reFlyDrawIntro(int round);

  /// Tooltip of the button that raises the group size.
  ///
  /// In en, this message translates to:
  /// **'Larger group'**
  String get reFlyDrawLarger;

  /// Heading of the list of pilots on the draw page.
  ///
  /// In en, this message translates to:
  /// **'Pilots in this re-flight'**
  String get reFlyDrawListTitle;

  /// Why a search result cannot be added.
  ///
  /// In en, this message translates to:
  /// **'Already listed'**
  String get reFlyDrawListed;

  /// Shown while no pilot is counted.
  ///
  /// In en, this message translates to:
  /// **'A re-flight group needs at least 2 pilots.'**
  String get reFlyDrawMinNone;

  /// Shown while one pilot is counted.
  ///
  /// In en, this message translates to:
  /// **'A re-flight group needs at least 2 pilots. Add one more, or use Add Random.'**
  String get reFlyDrawMinOne;

  /// Why a pilot cannot be granted this re-flight.
  ///
  /// In en, this message translates to:
  /// **'Flies in a different re-flight from the pilots already granted'**
  String get reFlyDrawMixed;

  /// Shown when the search finds nobody.
  ///
  /// In en, this message translates to:
  /// **'No pilot matches “{query}”.'**
  String reFlyDrawNoMatch(String query);

  /// Why a pilot cannot be granted a re-flight.
  ///
  /// In en, this message translates to:
  /// **'Doesn’t fly this round'**
  String get reFlyDrawNotFlying;

  /// Under a pilot just drawn.
  ///
  /// In en, this message translates to:
  /// **'Choose Accepts or Declines for this pilot.'**
  String get reFlyDrawNoteChoose;

  /// Under a listed pilot who declined.
  ///
  /// In en, this message translates to:
  /// **'Declined. Stays listed, doesn’t count toward the group size, and Add Random won’t pick this pilot again.'**
  String get reFlyDrawNoteDeclined;

  /// Body of the notice on the draw page without a connection.
  ///
  /// In en, this message translates to:
  /// **'You can still create the group. It’s saved on this device and syncs when you’re back online.'**
  String get reFlyDrawOfflineBody;

  /// Title of the notice on the draw page without a connection.
  ///
  /// In en, this message translates to:
  /// **'You’re offline'**
  String get reFlyDrawOfflineTitle;

  /// Under a listed pilot: the group they flew in. The group is its letter.
  ///
  /// In en, this message translates to:
  /// **'Original group: Group {group}'**
  String reFlyDrawOriginal(String group);

  /// Why a pilot cannot be granted a re-flight.
  ///
  /// In en, this message translates to:
  /// **'Another draw for this pilot is in progress'**
  String get reFlyDrawOtherDraw;

  /// Why a group size cannot be filled.
  ///
  /// In en, this message translates to:
  /// **'The other pilots are retired, already listed, or teammates of pilots already listed.'**
  String get reFlyDrawOverBody;

  /// Shown when the chosen group size cannot be filled.
  ///
  /// In en, this message translates to:
  /// **'Only {count} pilots can fly in this group.'**
  String reFlyDrawOverTitle(int count);

  /// Button that draws one pilot into the group.
  ///
  /// In en, this message translates to:
  /// **'Add Random'**
  String get reFlyDrawRandom;

  /// Why Add Random is off.
  ///
  /// In en, this message translates to:
  /// **'The group is full. Remove a pilot or make the group larger to add more.'**
  String get reFlyDrawRandomFull;

  /// Explains the Add Random button.
  ///
  /// In en, this message translates to:
  /// **'Adds one pilot at a time, drawn from pilots not in this group. Never picks retired pilots, teammates of pilots already listed, or anyone who declined.'**
  String get reFlyDrawRandomHelp;

  /// Why Add Random is off.
  ///
  /// In en, this message translates to:
  /// **'No pilot is left to draw.'**
  String get reFlyDrawRandomNone;

  /// Body of the notice after drawn pilots had to be removed.
  ///
  /// In en, this message translates to:
  /// **'The pilots who can be drawn have changed. Pilots added at random were removed unless you granted them or they declined. Use Add Random again.'**
  String get reFlyDrawRedrawBody;

  /// Title of the notice after drawn pilots had to be removed.
  ///
  /// In en, this message translates to:
  /// **'Pilots drawn at random were removed'**
  String get reFlyDrawRedrawTitle;

  /// Tooltip of the button that removes a listed pilot.
  ///
  /// In en, this message translates to:
  /// **'Remove {name}'**
  String reFlyDrawRemove(String name);

  /// Spoken after a pilot is removed.
  ///
  /// In en, this message translates to:
  /// **'{name} removed.'**
  String reFlyDrawRemoved(String name);

  /// Why a pilot cannot be granted a re-flight.
  ///
  /// In en, this message translates to:
  /// **'Retired'**
  String get reFlyDrawRetired;

  /// Hint of the pilot search.
  ///
  /// In en, this message translates to:
  /// **'Find a pilot by name or number'**
  String get reFlyDrawSearchHint;

  /// Label of the pilot search on the draw page.
  ///
  /// In en, this message translates to:
  /// **'Find a pilot to grant a re-flight'**
  String get reFlyDrawSearchLabel;

  /// Shown when a re-flight group has fewer pilots than the places asked for.
  ///
  /// In en, this message translates to:
  /// **'{count} of {size} places are filled.'**
  String reFlyDrawShortTitle(int count, int size);

  /// Button that scrolls to what blocks Create group.
  ///
  /// In en, this message translates to:
  /// **'Show'**
  String get reFlyDrawShow;

  /// Under the group size: the usual and the largest size.
  ///
  /// In en, this message translates to:
  /// **'Round {round} median: {median} · contest allows up to {max}'**
  String reFlyDrawSizeHelp(int round, int median, int max);

  /// Label of the group size choice.
  ///
  /// In en, this message translates to:
  /// **'Group size'**
  String get reFlyDrawSizeLabel;

  /// Shown when the chosen size differs from the usual one.
  ///
  /// In en, this message translates to:
  /// **'The discipline’s group size is {recommended}. This re-flight group will have {size} places.'**
  String reFlyDrawSizeNote(int recommended, int size);

  /// Checkbox confirming a smaller re-flight group.
  ///
  /// In en, this message translates to:
  /// **'Create a group of {count} instead of {size}'**
  String reFlyDrawSmallConfirm(int count, int size);

  /// Shown when the group has fewer pilots than the usual size.
  ///
  /// In en, this message translates to:
  /// **'This group will have {count} pilots, fewer than the group size of {recommended}.'**
  String reFlyDrawSmallTitle(int count, int recommended);

  /// Tooltip of the button that lowers the group size.
  ///
  /// In en, this message translates to:
  /// **'Smaller group'**
  String get reFlyDrawSmaller;

  /// On a search result: listed pilots of the same team. Names are comma separated.
  ///
  /// In en, this message translates to:
  /// **'Teammate of {names}'**
  String reFlyDrawTeammate(String names);

  /// Explains why the changed re-flight could not be saved.
  ///
  /// In en, this message translates to:
  /// **'An earlier try reached the server. The changes you made after it weren’t saved. Check the group on the scoring page.'**
  String get reFlyEarlierBody;

  /// Button that opens the re-flight group an earlier try stored.
  ///
  /// In en, this message translates to:
  /// **'Open the group'**
  String get reFlyEarlierOpen;

  /// Shown on a re-flight page when an earlier try had stored the group.
  ///
  /// In en, this message translates to:
  /// **'The group was already created'**
  String get reFlyEarlierTitle;

  /// Shown when an earlier try had stored the re-flight but it cannot be read now.
  ///
  /// In en, this message translates to:
  /// **'An earlier try reached the server, and the changes you made after it weren’t saved. The group couldn’t be read yet. Try again.'**
  String get reFlyEarlierUnreadBody;

  /// Body of the question asked before a pilot is given a re-flight.
  ///
  /// In en, this message translates to:
  /// **'Should this pilot be granted a re-flight in an upcoming group? Select ‘No’ if the pilot should receive a re-flight in a group filled by a random draw.'**
  String get reFlyExistingBody;

  /// Title of the question asked before a pilot is given a re-flight.
  ///
  /// In en, this message translates to:
  /// **'Re-fly in existing group?'**
  String get reFlyExistingTitle;

  /// Body of the banner shown when the server refuses to create the group. The reason is a full sentence from the server.
  ///
  /// In en, this message translates to:
  /// **'{reason} Nothing was saved. Reload the scoring page to see the latest scores, then try again.'**
  String reFlyFailedBody(String reason);

  /// Title of the banner shown when the server refuses to create the group.
  ///
  /// In en, this message translates to:
  /// **'The re-flight group wasn’t created'**
  String get reFlyFailedTitle;

  /// How many pilots of the group are granted the re-flight.
  ///
  /// In en, this message translates to:
  /// **'{granted} of {total} Re-Flight granted'**
  String reFlyGrantedCount(int granted, int total);

  /// Label of the switch that grants a pilot the re-flight.
  ///
  /// In en, this message translates to:
  /// **'Re-Flight granted'**
  String get reFlyGrantedLabel;

  /// Spoken label of the switch that grants a pilot the re-flight.
  ///
  /// In en, this message translates to:
  /// **'Re-Flight granted to {pilot}'**
  String reFlyGrantedSemantic(String pilot);

  /// Group menu item on the scoring page that starts a re-flight of the whole group.
  ///
  /// In en, this message translates to:
  /// **'Re-fly group…'**
  String get reFlyGroupMenu;

  /// Button that stays on the re-flight page.
  ///
  /// In en, this message translates to:
  /// **'Keep editing'**
  String get reFlyKeepEditing;

  /// Button that leaves the re-flight page and drops the choices.
  ///
  /// In en, this message translates to:
  /// **'Leave'**
  String get reFlyLeave;

  /// Body of the question when leaving the re-flight page with choices made.
  ///
  /// In en, this message translates to:
  /// **'Your choices on this page will be lost.'**
  String get reFlyLeaveBody;

  /// Title of the question when leaving the re-flight page with choices made.
  ///
  /// In en, this message translates to:
  /// **'Leave without creating the group?'**
  String get reFlyLeaveTitle;

  /// Title when the re-flight page cannot load.
  ///
  /// In en, this message translates to:
  /// **'The group couldn’t be loaded'**
  String get reFlyLoadFailed;

  /// Spoken while the re-flight page loads.
  ///
  /// In en, this message translates to:
  /// **'Loading the group…'**
  String get reFlyLoading;

  /// Under a pilot in a re-flight group who keeps the better of two scores.
  ///
  /// In en, this message translates to:
  /// **'Accepted · best of 2'**
  String get reFlyMarkAccepted;

  /// Under a pilot in a re-flight group who was granted the re-flight.
  ///
  /// In en, this message translates to:
  /// **'Re-Flight granted'**
  String get reFlyMarkGranted;

  /// Body of the move dialog. The name is the pilot.
  ///
  /// In en, this message translates to:
  /// **'{name} will fly again in the group you choose, within round {round}. Only groups that haven’t flown are listed.'**
  String reFlyMoveBody(String name, int round);

  /// Button that moves the pilot into the chosen group.
  ///
  /// In en, this message translates to:
  /// **'Move pilot'**
  String get reFlyMoveConfirm;

  /// Message after the move. The name is the pilot, the group its letter.
  ///
  /// In en, this message translates to:
  /// **'{name} moved to Group {group} for a re-flight.'**
  String reFlyMoveDone(String name, String group);

  /// Title of the move dialog when an earlier try had already moved the pilot.
  ///
  /// In en, this message translates to:
  /// **'The pilot was already moved'**
  String get reFlyMoveEarlierTitle;

  /// Title of the error when a move fails.
  ///
  /// In en, this message translates to:
  /// **'The pilot wasn’t moved'**
  String get reFlyMoveFailedTitle;

  /// Reason a group is not ideal: no open place.
  ///
  /// In en, this message translates to:
  /// **'Full: {count} of {max} places taken'**
  String reFlyMoveFull(int count, int max);

  /// Label of the group choice in the move dialog.
  ///
  /// In en, this message translates to:
  /// **'Group'**
  String get reFlyMoveGroupLabel;

  /// A group offered in the move dialog. The group is its letter.
  ///
  /// In en, this message translates to:
  /// **'Group {group}'**
  String reFlyMoveGroupOption(String group);

  /// Help under the group choice in the move dialog.
  ///
  /// In en, this message translates to:
  /// **'Groups marked Not ideal can still be chosen.'**
  String get reFlyMoveHelp;

  /// Label of the lane choice in the move dialog.
  ///
  /// In en, this message translates to:
  /// **'Lane'**
  String get reFlyMoveLaneLabel;

  /// Shown in the move dialog when the groups cannot be read.
  ///
  /// In en, this message translates to:
  /// **'The groups couldn’t be loaded'**
  String get reFlyMoveLoadFailed;

  /// Spoken label while the move dialog reads the groups.
  ///
  /// In en, this message translates to:
  /// **'Looking for groups'**
  String get reFlyMoveLoading;

  /// Shown in the move dialog when there is no group to choose. The name is the pilot.
  ///
  /// In en, this message translates to:
  /// **'No group in this round can take {name} for a re-flight.'**
  String reFlyMoveNone(String name);

  /// Mark of a group that can be chosen but is full or has a teammate of the pilot.
  ///
  /// In en, this message translates to:
  /// **'Not ideal'**
  String get reFlyMoveNotIdeal;

  /// Under a group that can take the pilot: how full it is.
  ///
  /// In en, this message translates to:
  /// **'{count} of {max} places taken · hasn’t flown'**
  String reFlyMovePlaces(int count, int max);

  /// Reason stored with a re-flight that moves a pilot into another group.
  ///
  /// In en, this message translates to:
  /// **'Re-flight granted'**
  String get reFlyMoveReason;

  /// Reason a group is not ideal: pilots of the same team fly in it. Names are comma separated.
  ///
  /// In en, this message translates to:
  /// **'Teammate in this group: {names}'**
  String reFlyMoveTeammate(String names);

  /// Title of the dialog that moves a pilot into another group to fly again.
  ///
  /// In en, this message translates to:
  /// **'Select the group'**
  String get reFlyMoveTitle;

  /// Why a group is not ideal.
  ///
  /// In en, this message translates to:
  /// **'Not ideal: {reason}'**
  String reFlyMoveWhy(String reason);

  /// Mark on the row of a pilot moved into a group to fly again. The group is the letter or name of the group they came from.
  ///
  /// In en, this message translates to:
  /// **'Re-Flight from Group {group}'**
  String reFlyMovedMark(String group);

  /// Note under the disabled re-fly menu item when contest administration is locked.
  ///
  /// In en, this message translates to:
  /// **'Unlock administration first'**
  String get reFlyNoteAdminLocked;

  /// Note under the disabled re-fly menu item when no pilot of the group can be granted another re-flight from it.
  ///
  /// In en, this message translates to:
  /// **'Every pilot here has already been re-flown'**
  String get reFlyNoteAllReFlown;

  /// Note under the disabled re-fly menu item when the contest is completed.
  ///
  /// In en, this message translates to:
  /// **'This contest is completed'**
  String get reFlyNoteCompleted;

  /// Note under the disabled re-fly menu item when the group or round is locked.
  ///
  /// In en, this message translates to:
  /// **'Unlock the group or round first'**
  String get reFlyNoteLocked;

  /// Note under the disabled re-fly menu item when no pilot of the group has a score.
  ///
  /// In en, this message translates to:
  /// **'This group hasn’t flown yet'**
  String get reFlyNoteNotFlown;

  /// Note under the disabled re-fly menu item when every pilot who could be granted a re-flight has a locked score.
  ///
  /// In en, this message translates to:
  /// **'Unlock the pilots’ scores first'**
  String get reFlyNoteScoresLocked;

  /// Line under a pilot name on the re-flight page, with the pilot number.
  ///
  /// In en, this message translates to:
  /// **'#{number} · Original group: Group {group}'**
  String reFlyPilotNumberSub(int number, String group);

  /// Line under a pilot name on the re-flight page when the pilot has no number.
  ///
  /// In en, this message translates to:
  /// **'Original group: Group {group}'**
  String reFlyPilotSub(String group);

  /// Heading of the pilot list on the whole-group re-flight page.
  ///
  /// In en, this message translates to:
  /// **'Group {group} pilots'**
  String reFlyPilotsHeading(String group);

  /// Help under the re-flight reason field.
  ///
  /// In en, this message translates to:
  /// **'Kept with the re-flight in the score history. You can leave it as it is.'**
  String get reFlyReasonHelp;

  /// Label of the re-flight reason field.
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get reFlyReasonLabel;

  /// Banner button that returns to the scoring page.
  ///
  /// In en, this message translates to:
  /// **'Reload scoring page'**
  String get reFlyReload;

  /// Why the switch of a retired pilot is disabled.
  ///
  /// In en, this message translates to:
  /// **'Retired, so no re-flight can be granted'**
  String get reFlyRetiredNote;

  /// On a claimant’s original row: the re-flight group they fly in.
  ///
  /// In en, this message translates to:
  /// **'Flies in {name}'**
  String reFlyRowFliesIn(String name);

  /// On a moved claimant’s original row.
  ///
  /// In en, this message translates to:
  /// **'Flies in Group {group} in this round'**
  String reFlyRowFliesInRound(String group);

  /// Item of a pilot row menu on the scoring page that starts awarding that pilot a re-flight.
  ///
  /// In en, this message translates to:
  /// **'Select for Re-flight…'**
  String get reFlyRowMenu;

  /// Tooltip on a claimant’s original row.
  ///
  /// In en, this message translates to:
  /// **'Not editable here'**
  String get reFlyRowNotEditable;

  /// Note under the disabled item when another flight already re-flies this one.
  ///
  /// In en, this message translates to:
  /// **'Re-Flight already granted'**
  String get reFlyRowNoteGranted;

  /// Note under the disabled item when this pilot’s score is locked.
  ///
  /// In en, this message translates to:
  /// **'Unlock the pilot’s score first'**
  String get reFlyRowNoteScoreLocked;

  /// Why the switch of a pilot with a locked score is disabled.
  ///
  /// In en, this message translates to:
  /// **'Score locked. Unlock it to grant a re-flight'**
  String get reFlyScoreLockedNote;

  /// Title of the page that sets up a re-flight group.
  ///
  /// In en, this message translates to:
  /// **'Re-Flight Group Selection'**
  String get reFlySelectionTitle;

  /// Message when the director tries to leave the re-flight page or close the app while Create group has not finished.
  ///
  /// In en, this message translates to:
  /// **'The group is still being created. Wait for it to finish.'**
  String get reFlyStillCreating;

  /// Message when the director tries to leave the scoring page or close the app while a move has not finished.
  ///
  /// In en, this message translates to:
  /// **'The pilot is still being moved. Wait for it to finish.'**
  String get reFlyStillMoving;

  /// Status line of a re-flight group put together by a draw.
  ///
  /// In en, this message translates to:
  /// **'Drawn re-flight for Group {group}'**
  String reFlyStripDraw(String group);

  /// Status line of a regular group that pilots were moved into for a re-flight.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Includes 1 re-flight} other{Includes {count} re-flights}}'**
  String reFlyStripIncludes(int count);

  /// The reason a re-flight was awarded.
  ///
  /// In en, this message translates to:
  /// **'Reason: {reason}'**
  String reFlyStripReason(String reason);

  /// Status line of a re-flight group that re-flies a whole group.
  ///
  /// In en, this message translates to:
  /// **'Whole-group re-fly of Group {group}'**
  String reFlyStripWhole(String group);

  /// Banner button that sends the create request again.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get reFlyTryAgain;

  /// Title shown when the re-flight page is opened for a group that cannot be re-flown.
  ///
  /// In en, this message translates to:
  /// **'This group can’t be re-flown'**
  String get reFlyUnavailableTitle;

  /// Body of the banner shown when the server could not be reached while creating the group. The reason is a full sentence.
  ///
  /// In en, this message translates to:
  /// **'{reason} Your choices are kept. Try again.'**
  String reFlyUnreachableBody(String reason);

  /// Line above the title of the whole-group re-flight page.
  ///
  /// In en, this message translates to:
  /// **'Round {round} · Whole-group re-fly of Group {group}'**
  String reFlyWholeEyebrow(int round, String group);

  /// Explanation on the whole-group re-flight page.
  ///
  /// In en, this message translates to:
  /// **'Everyone in Group {group} flies again in a new group right after it. Turn on Re-Flight granted for each pilot who was granted it: they get the re-flight result. Everyone else keeps the better of their two scores.'**
  String reFlyWholeIntro(String group);

  /// Reason filled in for a whole-group re-flight.
  ///
  /// In en, this message translates to:
  /// **'Re-fly whole group'**
  String get reFlyWholeReason;

  /// Screen reader label of the status bar refresh entry.
  ///
  /// In en, this message translates to:
  /// **'Refresh: {status}'**
  String refreshSemanticsLabel(String status);

  /// Status bar refresh entry when the service could not be asked.
  ///
  /// In en, this message translates to:
  /// **'Refresh failed'**
  String get refreshStatusFailed;

  /// Status bar entry of the web app: the label that reloads the data on screen.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get refreshStatusReady;

  /// Status bar refresh entry while it checks the service.
  ///
  /// In en, this message translates to:
  /// **'Refreshing'**
  String get refreshStatusRefreshing;

  /// Tooltip line of the status bar refresh entry: what a click does and that the page refreshes by itself.
  ///
  /// In en, this message translates to:
  /// **'Click to refresh now. The page also refreshes by itself every few minutes when something changed.'**
  String get refreshTooltipAction;

  /// Tooltip line of the status bar refresh entry: when the data was last checked.
  ///
  /// In en, this message translates to:
  /// **'Last refreshed {time}'**
  String refreshTooltipLast(String time);

  /// Notice when the browser blocked the new tab.
  ///
  /// In en, this message translates to:
  /// **'Your browser blocked the new tab. Allow pop-ups for Soar Score, or open the report here and use Back to return.'**
  String get reportCardBlocked;

  /// Fact: the report needs a matrix.
  ///
  /// In en, this message translates to:
  /// **'Needs a matrix'**
  String get reportCardNeedsMatrix;

  /// Fact: the report needs scores.
  ///
  /// In en, this message translates to:
  /// **'Needs scores'**
  String get reportCardNeedsScores;

  /// Fact: the report needs no scores.
  ///
  /// In en, this message translates to:
  /// **'No scores needed'**
  String get reportCardNoScoresNeeded;

  /// Open button of a report card.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get reportCardOpen;

  /// Action to open the report in this window.
  ///
  /// In en, this message translates to:
  /// **'Open here'**
  String get reportCardOpenHere;

  /// Note after a report opened in a new tab.
  ///
  /// In en, this message translates to:
  /// **'Opened in a new tab'**
  String get reportCardOpened;

  /// Explains the Report options card on the Settings page.
  ///
  /// In en, this message translates to:
  /// **'Report options are remembered each time you change them. You can reset them all to the default.'**
  String get reportOptionsDescription;

  /// Heading of the Settings card that resets the report viewer's remembered options.
  ///
  /// In en, this message translates to:
  /// **'Report options'**
  String get reportOptionsHeading;

  /// Button that brings every report's options back to their defaults.
  ///
  /// In en, this message translates to:
  /// **'Reset report options'**
  String get reportOptionsResetButton;

  /// Snackbar shown after the report options were reset.
  ///
  /// In en, this message translates to:
  /// **'Report options are back to their defaults.'**
  String get reportOptionsResetDone;

  /// Snackbar shown when the report options reset could not be stored on the device.
  ///
  /// In en, this message translates to:
  /// **'The reset could not be saved.'**
  String get reportOptionsResetSaveFailed;

  /// Title and semantics of the reports context strip.
  ///
  /// In en, this message translates to:
  /// **'Reports are built from'**
  String get reportsBuiltFrom;

  /// Lifecycle value of a completed contest.
  ///
  /// In en, this message translates to:
  /// **'Completed · Results are final'**
  String get reportsFactCompleted;

  /// Label of the configuration fact.
  ///
  /// In en, this message translates to:
  /// **'Configuration'**
  String get reportsFactConfiguration;

  /// Label of the lifecycle fact.
  ///
  /// In en, this message translates to:
  /// **'Lifecycle'**
  String get reportsFactLifecycle;

  /// Label of the matrix fact.
  ///
  /// In en, this message translates to:
  /// **'Matrix'**
  String get reportsFactMatrix;

  /// Matrix value when none is drawn.
  ///
  /// In en, this message translates to:
  /// **'No matrix drawn'**
  String get reportsFactNoMatrix;

  /// Configuration value when none is saved.
  ///
  /// In en, this message translates to:
  /// **'None saved'**
  String get reportsFactNoneSaved;

  /// Label of the scoring-progress fact.
  ///
  /// In en, this message translates to:
  /// **'Scoring progress'**
  String get reportsFactScoringProgress;

  /// Semantics label of the reports loading state.
  ///
  /// In en, this message translates to:
  /// **'Loading reports'**
  String get reportsLoadingLabel;

  /// Text of the reports loading state.
  ///
  /// In en, this message translates to:
  /// **'Loading reports…'**
  String get reportsLoadingText;

  /// Offline note with no pending changes.
  ///
  /// In en, this message translates to:
  /// **'Based on local data.'**
  String get reportsOfflineLocalOnly;

  /// Offline note with pending changes.
  ///
  /// In en, this message translates to:
  /// **'Based on local data, {count} {change} not yet synced.'**
  String reportsOfflinePending(int count, String change);

  /// Suffix of the offline note.
  ///
  /// In en, this message translates to:
  /// **'Reports show what this device has.'**
  String get reportsOfflineSuffix;

  /// Link to the sync page in the offline note.
  ///
  /// In en, this message translates to:
  /// **'Open Sync'**
  String get reportsOpenSync;

  /// Semantics label of the result-status chip.
  ///
  /// In en, this message translates to:
  /// **'Result status: {status}'**
  String reportsResultStatusLabel(String status);

  /// Lead of the result-status fact.
  ///
  /// In en, this message translates to:
  /// **'Standings produced now would be'**
  String get reportsResultStatusLead;

  /// Body of the reports unavailable state.
  ///
  /// In en, this message translates to:
  /// **'The reports list needs the contest’s matrix and scores, and they couldn’t be loaded from this device or the server. Nothing has changed.'**
  String get reportsUnavailableBody;

  /// Retry button of the reports unavailable state.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get reportsUnavailableRetry;

  /// Title of the reports unavailable state.
  ///
  /// In en, this message translates to:
  /// **'Can’t read this contest’s data'**
  String get reportsUnavailableTitle;

  /// Button that opens the result-status definitions.
  ///
  /// In en, this message translates to:
  /// **'What do these mean?'**
  String get resultStatusHelpButton;

  /// Footer of the result-status popover.
  ///
  /// In en, this message translates to:
  /// **'Each printed page repeats the status in its footer.'**
  String get resultStatusHelpFooter;

  /// Title of the result-status popover.
  ///
  /// In en, this message translates to:
  /// **'Result status'**
  String get resultStatusHelpTitle;

  /// Definition of the official status.
  ///
  /// In en, this message translates to:
  /// **'Every round up to the last round shown is complete: each pilot has an official score and no reviews are open. Printed pages carry no stamp.'**
  String get resultStatusOfficial;

  /// Definition of the preliminary status.
  ///
  /// In en, this message translates to:
  /// **'A round up to the last round shown has a missing score, a score not yet marked official, or an open review. Every page is stamped PRELIMINARY.'**
  String get resultStatusPreliminary;

  /// Overall results card: current value while results are hidden. The time is in the contest time zone.
  ///
  /// In en, this message translates to:
  /// **'Hidden through round {round}, ends at {time}'**
  String resultsCardHidden(int round, String time);

  /// Snackbar after hiding results.
  ///
  /// In en, this message translates to:
  /// **'Results hidden. They show again after 24 hours, or when you show them or the contest completes.'**
  String get resultsCardHiddenMessage;

  /// Button that hides overall results.
  ///
  /// In en, this message translates to:
  /// **'Hide results'**
  String get resultsCardHide;

  /// Button label while results are being hidden.
  ///
  /// In en, this message translates to:
  /// **'Hiding…'**
  String get resultsCardHideBusy;

  /// Overall results card: reason the button is disabled while offline.
  ///
  /// In en, this message translates to:
  /// **'Needs a connection.'**
  String get resultsCardNeedsConnection;

  /// Overall results card: snackbar when there is no server connection object.
  ///
  /// In en, this message translates to:
  /// **'No API client is available.'**
  String get resultsCardNoApi;

  /// Overall results card: reason the button is disabled when the contest is not running.
  ///
  /// In en, this message translates to:
  /// **'Results can be hidden only while the contest is running.'**
  String get resultsCardNotRunning;

  /// Overall results card: countdown while hidden. The time is a phrase such as 5 hours.
  ///
  /// In en, this message translates to:
  /// **'{time} left before results show again.'**
  String resultsCardRemaining(String time);

  /// Duration in whole hours for the results hiding countdown.
  ///
  /// In en, this message translates to:
  /// **'{hours, plural, =1{1 hour} other{{hours} hours}}'**
  String resultsCardRemainingHours(int hours);

  /// Duration in whole minutes for the results hiding countdown, under an hour.
  ///
  /// In en, this message translates to:
  /// **'{minutes, plural, =1{1 minute} other{{minutes} minutes}}'**
  String resultsCardRemainingMinutes(int minutes);

  /// Overall results card: what is hidden and when hiding ends, shown while results are hidden.
  ///
  /// In en, this message translates to:
  /// **'Overall scores and placing are hidden from the public site and participant views. Hiding ends by itself 24 hours after it was turned on, or when the contest completes. Showing results ends it now.'**
  String get resultsCardScopeHidden;

  /// Overall results card: what hiding does, shown while results are visible.
  ///
  /// In en, this message translates to:
  /// **'Hiding removes overall scores and placing from the public site and participant views. Round scores stay visible.'**
  String get resultsCardScopeVisible;

  /// Button that shows overall results again.
  ///
  /// In en, this message translates to:
  /// **'Show results'**
  String get resultsCardShow;

  /// Button label while results are being shown.
  ///
  /// In en, this message translates to:
  /// **'Showing…'**
  String get resultsCardShowBusy;

  /// Snackbar after showing results.
  ///
  /// In en, this message translates to:
  /// **'Results are visible again.'**
  String get resultsCardShownMessage;

  /// Overall results card: current value when results are shown.
  ///
  /// In en, this message translates to:
  /// **'Visible'**
  String get resultsCardVisible;

  /// Names the change in the stale-page banner: Your change to results hiding was not applied.
  ///
  /// In en, this message translates to:
  /// **'results hiding'**
  String get resultsCardWhat;

  /// Message when the review was decided elsewhere.
  ///
  /// In en, this message translates to:
  /// **'This request was already decided another way. The list is refreshed.'**
  String get reviewAlreadyDecided;

  /// Button that approves a review request and makes the proposed score official.
  ///
  /// In en, this message translates to:
  /// **'Approve'**
  String get reviewApprove;

  /// Tooltip of the Approve button of the review dialog.
  ///
  /// In en, this message translates to:
  /// **'Make the proposed score official.'**
  String get reviewApproveTooltip;

  /// Snackbar after the director approved a review request.
  ///
  /// In en, this message translates to:
  /// **'Review approved. The proposed score is official.'**
  String get reviewApproved;

  /// Technical line of the review dialog: the score version the request was made on and the one that stands now.
  ///
  /// In en, this message translates to:
  /// **'Based on score version {base}; the score is now at version {current}.'**
  String reviewBaseRevision(int base, int current);

  /// Tooltip of the Review chip on a score row.
  ///
  /// In en, this message translates to:
  /// **'A review request is pending. Select to decide it.'**
  String get reviewChipTooltip;

  /// Tooltip of the Review chip on a locked score row.
  ///
  /// In en, this message translates to:
  /// **'This score is locked. Select to open the review request.'**
  String get reviewChipTooltipLocked;

  /// Button that closes a review request whose score has changed since.
  ///
  /// In en, this message translates to:
  /// **'Close request'**
  String get reviewClose;

  /// Tooltip of the Close request button of the review dialog.
  ///
  /// In en, this message translates to:
  /// **'Close the request without changing the score.'**
  String get reviewCloseTooltip;

  /// Snackbar after the director closed a review request.
  ///
  /// In en, this message translates to:
  /// **'Review request closed.'**
  String get reviewClosedSnack;

  /// Label of the score that stands now in the review dialog.
  ///
  /// In en, this message translates to:
  /// **'Score now'**
  String get reviewCurrentLabel;

  /// Helper text of the director's message field in the review dialog.
  ///
  /// In en, this message translates to:
  /// **'The pilot reads it when you reject the request.'**
  String get reviewDecisionMessageHelper;

  /// Label of the director's message field in the review dialog.
  ///
  /// In en, this message translates to:
  /// **'Your message to the pilot (optional)'**
  String get reviewDecisionMessageLabel;

  /// Title of the dialog in which the director decides a review request.
  ///
  /// In en, this message translates to:
  /// **'Review request · {pilot}'**
  String reviewDialogTitle(String pilot);

  /// Line under the review dialog title: the round and group of the flight.
  ///
  /// In en, this message translates to:
  /// **'Round {round}, {group}'**
  String reviewDialogWhere(int round, String group);

  /// Message when the list of review requests could not be loaded.
  ///
  /// In en, this message translates to:
  /// **'The review requests could not be read.'**
  String get reviewLoadFailed;

  /// Note in the review dialog when the score has its own lock and the request is current: Approve is off until the score is unlocked from its row menu; Reject still works.
  ///
  /// In en, this message translates to:
  /// **'This score is locked. To approve this request, choose Unlock score in its row menu, approve, then lock it again. You can still reject the request.'**
  String get reviewLockedNote;

  /// Note in the review dialog when the score has its own lock and a group or round lock covers it, and the request is current: Approve is off until both are cleared; Reject still works.
  ///
  /// In en, this message translates to:
  /// **'This score and its group or round are locked. To approve this request, clear every lock that applies: Unlock score in its row menu, and Unlock group and Unlock round in the More group actions menu. Approve, then restore each lock. You can still reject the request.'**
  String get reviewLockedNoteBoth;

  /// Note in the review dialog when only a group or round lock covers the score and the request is current: Approve is off until that lock is cleared from the More group actions menu; Reject still works.
  ///
  /// In en, this message translates to:
  /// **'This score is in a locked group or round. To approve this request, clear every lock that applies with Unlock group and Unlock round in the More group actions menu, approve, then restore each lock. You can still reject the request.'**
  String get reviewLockedNoteGroup;

  /// Note in the review dialog when the score is locked and the request is stale: only Close request is offered, and it works while locked.
  ///
  /// In en, this message translates to:
  /// **'This score is locked. You can still close the request.'**
  String get reviewLockedNoteStale;

  /// Heading above the requester's message in the review dialog.
  ///
  /// In en, this message translates to:
  /// **'Message from the requester'**
  String get reviewMessageHeading;

  /// Message when the director's app has no hosted service to decide a review on.
  ///
  /// In en, this message translates to:
  /// **'Review requests are decided on the hosted service. Connect to it and try again.'**
  String get reviewNeedsHostedService;

  /// Shown as the current score of a review when no official score exists yet.
  ///
  /// In en, this message translates to:
  /// **'Nothing is official yet.'**
  String get reviewNoCurrentScore;

  /// Snackbar when the director opens a review that was decided or closed meanwhile.
  ///
  /// In en, this message translates to:
  /// **'That review request is no longer open. The list is refreshed.'**
  String get reviewNoLongerOpen;

  /// Message when the score moved while the director decided.
  ///
  /// In en, this message translates to:
  /// **'The score changed in the meantime. Close the request to keep the current score.'**
  String get reviewNowStale;

  /// Label of the score the pilot proposes in the review dialog.
  ///
  /// In en, this message translates to:
  /// **'Proposed score'**
  String get reviewProposedLabel;

  /// Added to the snackbar after a review decision when the update of the public results failed and stays pending on the service.
  ///
  /// In en, this message translates to:
  /// **'The public update failed and will be retried; public results may lag for a while.'**
  String get reviewPublicUpdatePending;

  /// Button that rejects a review request and keeps the current score.
  ///
  /// In en, this message translates to:
  /// **'Reject'**
  String get reviewReject;

  /// Tooltip of the Reject button of the review dialog.
  ///
  /// In en, this message translates to:
  /// **'Keep the current score and tell the pilot.'**
  String get reviewRejectTooltip;

  /// Snackbar after the director rejected a review request.
  ///
  /// In en, this message translates to:
  /// **'Review rejected. The score stands.'**
  String get reviewRejected;

  /// Who asked for the review and when, when a helper did.
  ///
  /// In en, this message translates to:
  /// **'Requested by the pilot\'s helper · {time}'**
  String reviewRequestedByHelper(String time);

  /// Who asked for the review and when, when the pilot did.
  ///
  /// In en, this message translates to:
  /// **'Requested by the pilot · {time}'**
  String reviewRequestedByPilot(String time);

  /// Note in the review dialog when the pilot has retired.
  ///
  /// In en, this message translates to:
  /// **'This pilot has retired. The decision still applies to this flight.'**
  String get reviewRetiredNote;

  /// Note in the review dialog when the score moved after the request.
  ///
  /// In en, this message translates to:
  /// **'The score changed after this request was made, so it can no longer be approved or rejected. Close the request to keep the current score.'**
  String get reviewStaleNote;

  /// Tooltip for the back button.
  ///
  /// In en, this message translates to:
  /// **'Back to roles'**
  String get rolesBackToRoles;

  /// Count of roles.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 role} other{{count} roles}}'**
  String rolesCount(int count);

  /// Confirm button in the create dialog.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get rolesCreate;

  /// Confirm button in the delete dialog.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get rolesDelete;

  /// Dialog body for deleting a role.
  ///
  /// In en, this message translates to:
  /// **'{name} will be removed from your roles. Contests are not affected.'**
  String rolesDeleteBody(String name);

  /// Dialog title for deleting a role.
  ///
  /// In en, this message translates to:
  /// **'Delete role?'**
  String get rolesDeleteTitle;

  /// Tooltip for the delete button.
  ///
  /// In en, this message translates to:
  /// **'Delete {name}'**
  String rolesDeleteTooltip(String name);

  /// Why an in-use role cannot be deleted.
  ///
  /// In en, this message translates to:
  /// **'A role that participants have cannot be deleted. Change those participants to another role first.'**
  String get rolesInUseExplanation;

  /// Tooltip when delete is off.
  ///
  /// In en, this message translates to:
  /// **'In use, cannot delete'**
  String get rolesInUseTooltip;

  /// Title when the role list fails to load.
  ///
  /// In en, this message translates to:
  /// **'Roles could not be loaded.'**
  String get rolesLoadFailed;

  /// Loading label.
  ///
  /// In en, this message translates to:
  /// **'Loading roles'**
  String get rolesLoading;

  /// Validation error for a blank name.
  ///
  /// In en, this message translates to:
  /// **'Enter a name for the role.'**
  String get rolesNameError;

  /// Field label in the name dialog.
  ///
  /// In en, this message translates to:
  /// **'Role name'**
  String get rolesNameLabel;

  /// Dialog title for creating a role.
  ///
  /// In en, this message translates to:
  /// **'New role'**
  String get rolesNew;

  /// Non-flier has no scores.
  ///
  /// In en, this message translates to:
  /// **'No scores'**
  String get rolesNoScores;

  /// Role type: non-flier.
  ///
  /// In en, this message translates to:
  /// **'Non-flier'**
  String get rolesNonFlier;

  /// Detail label for role owner.
  ///
  /// In en, this message translates to:
  /// **'Owner'**
  String get rolesOwner;

  /// Owner: system.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get rolesOwnerSystem;

  /// Owner: the director.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get rolesOwnerYou;

  /// Role type: pilot.
  ///
  /// In en, this message translates to:
  /// **'Pilot'**
  String get rolesPilot;

  /// Why the Pilot role cannot be changed.
  ///
  /// In en, this message translates to:
  /// **'The Pilot role is fixed. Every participant starts as a pilot, and only pilots fly and receive scores, so it cannot be renamed or deleted.'**
  String get rolesPilotExplanation;

  /// Pilot receives scores.
  ///
  /// In en, this message translates to:
  /// **'Receives scores'**
  String get rolesReceivesScores;

  /// Dialog title for renaming a role.
  ///
  /// In en, this message translates to:
  /// **'Rename role'**
  String get rolesRename;

  /// Button to rename a role.
  ///
  /// In en, this message translates to:
  /// **'Rename'**
  String get rolesRenameButton;

  /// Detail label for scoring.
  ///
  /// In en, this message translates to:
  /// **'Scores'**
  String get rolesScores;

  /// Why a system role cannot be changed.
  ///
  /// In en, this message translates to:
  /// **'This is a system role shared by every director, so it cannot be renamed or deleted.'**
  String get rolesSystemExplanation;

  /// Subtitle for a system role.
  ///
  /// In en, this message translates to:
  /// **'System role'**
  String get rolesSystemRole;

  /// Page title.
  ///
  /// In en, this message translates to:
  /// **'Roles'**
  String get rolesTitle;

  /// Detail label for role type.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get rolesType;

  /// Empty state in the usage card.
  ///
  /// In en, this message translates to:
  /// **'No contest uses this role yet.'**
  String get rolesUsageEmpty;

  /// One usage line.
  ///
  /// In en, this message translates to:
  /// **'{contest}: {count, plural, =1{1 participant} other{{count} participants}}'**
  String rolesUsageItem(String contest, int count);

  /// Error text when usage fails to load.
  ///
  /// In en, this message translates to:
  /// **'Usage could not be loaded. {error}'**
  String rolesUsageLoadFailed(String error);

  /// Title of the usage card.
  ///
  /// In en, this message translates to:
  /// **'Where it is used'**
  String get rolesUsageTitle;

  /// Subtitle for a director's role.
  ///
  /// In en, this message translates to:
  /// **'Your role'**
  String get rolesYourRole;

  /// Button in the window that shows the task of a round.
  ///
  /// In en, this message translates to:
  /// **'Change task'**
  String get roundTaskChangeButton;

  /// Note in the window that shows the task of a round that can still change.
  ///
  /// In en, this message translates to:
  /// **'A change is saved at once. The groups stay as they are.'**
  String get roundTaskChangeNote;

  /// Title of the banner after the director changed the task of a drawn round. {task} is such as "B: Last two flights (7:00 · 3:00 each)".
  ///
  /// In en, this message translates to:
  /// **'Round {round} now flies {task}'**
  String roundTaskChanged(int round, String task);

  /// Text of the banner after a task change. {task} is the task before the change.
  ///
  /// In en, this message translates to:
  /// **'The groups are unchanged. Score cards and sheets printed earlier still show {task} for this round.'**
  String roundTaskChangedBody(String task);

  /// Text of the banner when someone else changed the task of the round while the task picker was open, so the choice was not saved.
  ///
  /// In en, this message translates to:
  /// **'This round was changed to {task} while you were choosing. Choose again if you still want another task.'**
  String roundTaskChangedMeanwhile(String task);

  /// Text of the banner after a task was chosen for a drawn round that had none.
  ///
  /// In en, this message translates to:
  /// **'The groups are unchanged. Score cards and sheets printed earlier show no task for this round.'**
  String get roundTaskChosenBody;

  /// Button that closes the window that shows the task of a round.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get roundTaskClose;

  /// Why the task of a round can’t change.
  ///
  /// In en, this message translates to:
  /// **'The contest is completed, so its tasks can’t change.'**
  String get roundTaskCompleted;

  /// Button that closes a banner.
  ///
  /// In en, this message translates to:
  /// **'Dismiss'**
  String get roundTaskDismiss;

  /// Explains under "Fixed: this round has scores" what makes the task changeable again.
  ///
  /// In en, this message translates to:
  /// **'The task can change again when every score of round {round} is removed.'**
  String roundTaskFixedBody(int round);

  /// Why the task of a round can’t change. "Configuration" is the name of a page.
  ///
  /// In en, this message translates to:
  /// **'The contest is locked, so its tasks can’t change. Unlock it in Configuration.'**
  String get roundTaskLocked;

  /// Text of the banner above the matrix when drawn rounds have no task.
  ///
  /// In en, this message translates to:
  /// **'A round without a task can’t take scores. Choosing one leaves the groups as they are.'**
  String get roundTaskMissingBody;

  /// Title of the banner above the matrix when drawn rounds have no task. {rounds} is a list such as "5 and 6".
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Round {rounds} needs a task} other{Rounds {rounds} need a task}}'**
  String roundTaskMissingTitle(int count, String rounds);

  /// Shown in the heading of a drawn round that has no task.
  ///
  /// In en, this message translates to:
  /// **'Needs a task'**
  String get roundTaskNeeded;

  /// Title of the banner when a task change failed.
  ///
  /// In en, this message translates to:
  /// **'The task of round {round} was not changed'**
  String roundTaskNotChanged(int round);

  /// Read by screen readers on the task button in a round heading. {task} is such as "A: Last flight" and {time} such as "Working time 10:00".
  ///
  /// In en, this message translates to:
  /// **'Task of round {round}: {task}, {time}. Show details'**
  String roundTaskOpen(int round, String task, String time);

  /// Read by screen readers on the task button in the heading of a round whose task can’t be changed.
  ///
  /// In en, this message translates to:
  /// **'Task of round {round}: {task}, {time}. Can’t be changed. Show details'**
  String roundTaskOpenFixed(int round, String task, String time);

  /// Read by screen readers on the task button in the heading of a round without a task.
  ///
  /// In en, this message translates to:
  /// **'Round {round} needs a task. Choose a task'**
  String roundTaskOpenMissing(int round);

  /// Text of the banner when the server refused a task change because something changed meanwhile.
  ///
  /// In en, this message translates to:
  /// **'The contest changed since this page opened, for example because a score came in. The page now shows the latest version.'**
  String get roundTaskRefused;

  /// Status chip of a scoring row whose official score the contest accepted on its own and the director has not confirmed.
  ///
  /// In en, this message translates to:
  /// **'Official · auto'**
  String get scoreAcceptedAutomatically;

  /// Line under the status chip of a row whose Mark official is queued until the service decides it.
  ///
  /// In en, this message translates to:
  /// **'Mark official is queued'**
  String get scoreAdoptionWaiting;

  /// Under an attempt's heading: the times may be entered in any order.
  ///
  /// In en, this message translates to:
  /// **'any order'**
  String get scoreAttemptAnyOrder;

  /// Under a time over the most an attempt can score: the time that scores.
  ///
  /// In en, this message translates to:
  /// **'counts {time}'**
  String scoreAttemptCounts(String time);

  /// Name of one field of the poker task, which holds the time credited for a target that was met.
  ///
  /// In en, this message translates to:
  /// **'Credited time {number}'**
  String scoreAttemptCredited(int number);

  /// Under an attempt's heading: how a time is shown, minutes, seconds and tenths.
  ///
  /// In en, this message translates to:
  /// **'m:ss.t'**
  String get scoreAttemptFormat;

  /// Under an attempt's heading: how a time is shown, minutes and seconds.
  ///
  /// In en, this message translates to:
  /// **'m:ss'**
  String get scoreAttemptFormatWhole;

  /// Error under an empty attempt that has a filled one after it.
  ///
  /// In en, this message translates to:
  /// **'Empty before a later attempt. Move the times left.'**
  String get scoreAttemptGap;

  /// Name of one attempt field in score entry. An attempt is one launch and landing.
  ///
  /// In en, this message translates to:
  /// **'Attempt {number}'**
  String scoreAttemptLabel(int number);

  /// Task H: the target an attempt was matched to by its length.
  ///
  /// In en, this message translates to:
  /// **'Matched to {target}'**
  String scoreAttemptMatched(String target);

  /// Task H: the target an attempt was matched to, and the lower time that scores.
  ///
  /// In en, this message translates to:
  /// **'Matched to {target} · counts {counted}'**
  String scoreAttemptMatchedCounts(String target, String counted);

  /// Shown under an empty attempt after the first Enter: pressing Enter again saves the row with the attempts entered so far.
  ///
  /// In en, this message translates to:
  /// **'Not flown? Enter again saves {count, plural, one{{count} attempt} other{{count} attempts}}.'**
  String scoreAttemptNotFlownAsk(int count);

  /// Under a field while typing: how the typed digits are read as a time.
  ///
  /// In en, this message translates to:
  /// **'Reads {time}'**
  String scoreAttemptReads(String time);

  /// Under a field while typing: how the digits are read, and the lower time that scores.
  ///
  /// In en, this message translates to:
  /// **'Reads {time}, counts {counted}'**
  String scoreAttemptReadsCounts(String time, String counted);

  /// Under an attempt of 0: it was flown and scores nothing.
  ///
  /// In en, this message translates to:
  /// **'Scored zero'**
  String get scoreAttemptScoredZero;

  /// Error under a field: the typed digits read as more than 59 seconds.
  ///
  /// In en, this message translates to:
  /// **'Seconds can’t be above 59.'**
  String get scoreAttemptSecondsTooHigh;

  /// Screen reader: an empty attempt.
  ///
  /// In en, this message translates to:
  /// **'not flown'**
  String get scoreAttemptSemEmpty;

  /// Screen reader: an attempt of 0.
  ///
  /// In en, this message translates to:
  /// **'scored zero'**
  String get scoreAttemptSemZero;

  /// What a screen reader says for an attempt field: its name, the pilot and its state.
  ///
  /// In en, this message translates to:
  /// **'{attempt}, {pilot}, {state}'**
  String scoreAttemptSemantics(String attempt, String pilot, String state);

  /// Under an attempt's heading: the time the attempt is measured against.
  ///
  /// In en, this message translates to:
  /// **'target {time}'**
  String scoreAttemptTarget(String time);

  /// Error under a time that is longer than the working time.
  ///
  /// In en, this message translates to:
  /// **'Longer than the {time} working time.'**
  String scoreAttemptTooLong(String time);

  /// Error under a time of Task C that is longer than an attempt can last.
  ///
  /// In en, this message translates to:
  /// **'Longer than {time}, launch signal to the end of the landing window.'**
  String scoreAttemptTooLongWindow(String time);

  /// Error under a field whose time has more decimals than the contest records.
  ///
  /// In en, this message translates to:
  /// **'At most {count, plural, one{{count} decimal} other{{count} decimals}}.'**
  String scoreAttemptTooPrecise(int count);

  /// Error under a field whose text is not a time.
  ///
  /// In en, this message translates to:
  /// **'Type minutes and seconds, such as 158.2 for 1:58.2.'**
  String get scoreAttemptUnreadable;

  /// Error under a field whose time has a decimal the contest does not record.
  ///
  /// In en, this message translates to:
  /// **'This contest uses whole seconds.'**
  String get scoreAttemptWholeSeconds;

  /// Error under a 0 in the poker task.
  ///
  /// In en, this message translates to:
  /// **'Poker doesn’t take 0. Leave a target that wasn’t met empty.'**
  String get scoreAttemptZeroRefused;

  /// How the keyboard works in a round with several attempts.
  ///
  /// In en, this message translates to:
  /// **'Enter moves to the next attempt and saves after the last. On an empty attempt, Enter twice saves the attempts so far.'**
  String get scoreAttemptsEnterHint;

  /// How the keyboard works in a round with one attempt.
  ///
  /// In en, this message translates to:
  /// **'Enter saves and opens the next pilot.'**
  String get scoreAttemptsEnterHintOne;

  /// Under a pilot's status: fewer attempts are entered than the task allows.
  ///
  /// In en, this message translates to:
  /// **'{count} of {total} attempts'**
  String scoreAttemptsEntered(int count, int total);

  /// Heading over the attempts of a round whose task is not chosen.
  ///
  /// In en, this message translates to:
  /// **'Attempts'**
  String get scoreAttemptsHeading;

  /// Under the heading Attempts: the round's task decides which attempts there are.
  ///
  /// In en, this message translates to:
  /// **'set by the task'**
  String get scoreAttemptsHeadingNoTask;

  /// Error on a pilot's row: all times together are longer than the working time. The slip is the timekeeper's paper record.
  ///
  /// In en, this message translates to:
  /// **'The attempts add up to {total}, more than the {limit} working time. Check the slip.'**
  String scoreAttemptsTotalTooLong(String total, String limit);

  /// Question before saving a score whose attempts are all zeros.
  ///
  /// In en, this message translates to:
  /// **'Save a score of 0 for {pilot}? Every attempt is a zero. Enter confirms.'**
  String scoreAttemptsZeroAll(String pilot);

  /// Question before saving a poker score without a credited time.
  ///
  /// In en, this message translates to:
  /// **'Save a score of 0 for {pilot}? No credited time is entered. Enter confirms.'**
  String scoreAttemptsZeroCredited(String pilot);

  /// Question before saving a zero without attempts.
  ///
  /// In en, this message translates to:
  /// **'Save a score of 0 for {pilot}? No attempts are entered. Enter confirms.'**
  String scoreAttemptsZeroNone(String pilot);

  /// Note on a scoring row whose automatically accepted score is locked, so review and Confirm no longer apply.
  ///
  /// In en, this message translates to:
  /// **'Official (auto). This score is locked.'**
  String get scoreAutomaticLocked;

  /// Explanation under the Official · automatic chip of a scoring row.
  ///
  /// In en, this message translates to:
  /// **'Confirm it to close it to review.'**
  String get scoreAutomaticNote;

  /// Header of the Score check panel when the check found nothing.
  ///
  /// In en, this message translates to:
  /// **'All {count} pilots entered, nothing out of range.'**
  String scoreCheckClean(int count);

  /// Button that closes the Score check result panel.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get scoreCheckClose;

  /// Status line naming how many Score check findings a row has.
  ///
  /// In en, this message translates to:
  /// **'Check: {count}'**
  String scoreCheckCount(int count);

  /// Score check: a pilot has fewer attempts than the task allows, which may be right.
  ///
  /// In en, this message translates to:
  /// **'{count} of {total} attempts entered'**
  String scoreCheckFewerAttempts(int count, int total);

  /// Header of the Score check panel when the check found problems.
  ///
  /// In en, this message translates to:
  /// **'{findings} to look at for {pilots} of {checked} pilots.'**
  String scoreCheckFindings(int findings, int pilots, int checked);

  /// Label of a Score check finding that needs no action.
  ///
  /// In en, this message translates to:
  /// **'Information'**
  String get scoreCheckInformation;

  /// Note in the Score check result.
  ///
  /// In en, this message translates to:
  /// **'Information never blocks saving, marking official or locking.'**
  String get scoreCheckInformationNote;

  /// Score check: a pilot has no credited time in the poker task.
  ///
  /// In en, this message translates to:
  /// **'No credited time'**
  String get scoreCheckNoCredited;

  /// Heading of the Score check result when some findings only inform.
  ///
  /// In en, this message translates to:
  /// **'Score check · {resolve} to resolve, {information} for information'**
  String scoreCheckSummary(int resolve, int information);

  /// Score check: a pilot has a confirmed zero without attempts.
  ///
  /// In en, this message translates to:
  /// **'Scored zero, no attempts entered'**
  String get scoreCheckZeroNoAttempts;

  /// Button that empties all attempts of a pilot.
  ///
  /// In en, this message translates to:
  /// **'Clear attempts'**
  String get scoreClearAttempts;

  /// Button on a scoring row that confirms a score the contest accepted automatically.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get scoreConfirm;

  /// Banner after Confirm was refused because the row changed meanwhile.
  ///
  /// In en, this message translates to:
  /// **'Not confirmed: the score changed since you opened this row. Check the values shown and confirm again.'**
  String get scoreConfirmChanged;

  /// Snackbar after Confirm was queued instead of applied.
  ///
  /// In en, this message translates to:
  /// **'Confirm for {pilot} is queued and will be decided when this device syncs.'**
  String scoreConfirmQueued(String pilot);

  /// Note on a row whose Confirm is queued for the service.
  ///
  /// In en, this message translates to:
  /// **'Confirm is queued; the service decides it when this device syncs.'**
  String get scoreConfirmQueuedNote;

  /// Banner after the server refused Confirm.
  ///
  /// In en, this message translates to:
  /// **'Not confirmed: {message}'**
  String scoreConfirmRefused(String message);

  /// Banner when Confirm was refused as changed and re-reading the row failed.
  ///
  /// In en, this message translates to:
  /// **'Not confirmed: the score changed, and the newer values could not be read. Refresh to see them.'**
  String get scoreConfirmReloadFailed;

  /// Tooltip of the Confirm button of a row.
  ///
  /// In en, this message translates to:
  /// **'Confirm {pilot}\'s automatically accepted score as the director\'s decision.'**
  String scoreConfirmTooltip(String pilot);

  /// Banner after Confirm met a busy or unreachable server; Retry asks again.
  ///
  /// In en, this message translates to:
  /// **'Could not confirm. The server was busy or could not be reached, so the confirmation may or may not have been recorded. Check the row, then try again.'**
  String get scoreConfirmTryAgain;

  /// Line under the status chip of a row whose Confirm is queued until the service decides it.
  ///
  /// In en, this message translates to:
  /// **'Confirm is queued'**
  String get scoreConfirmWaiting;

  /// Action of the zero-confirmation note.
  ///
  /// In en, this message translates to:
  /// **'Confirm zero'**
  String get scoreConfirmZero;

  /// Label of the Confirm button while the request is out.
  ///
  /// In en, this message translates to:
  /// **'Confirming…'**
  String get scoreConfirming;

  /// Indicator chip on a score row that has a participant entry the director's score won over, not yet acknowledged.
  ///
  /// In en, this message translates to:
  /// **'Conflict'**
  String get scoreConflictChip;

  /// Tooltip of the Conflict chip.
  ///
  /// In en, this message translates to:
  /// **'A pilot or helper entered a different score for this flight. Yours stands. Review it in Submission conflicts.'**
  String get scoreConflictTooltip;

  /// Breadcrumb of the round being scored.
  ///
  /// In en, this message translates to:
  /// **'Round {round}'**
  String scoreCrumbRound(int round);

  /// Penalty cell value for a cumulative penalty.
  ///
  /// In en, this message translates to:
  /// **'{count} total'**
  String scoreCumulativePenalty(int count);

  /// Title of the cumulative penalty card.
  ///
  /// In en, this message translates to:
  /// **'Cumulative penalty'**
  String get scoreCumulativePenaltyTitle;

  /// The standard recorded reason for discarding a score.
  ///
  /// In en, this message translates to:
  /// **'Discarded by the contest director.'**
  String get scoreDiscardAuditReason;

  /// Confirmation after discarding a score.
  ///
  /// In en, this message translates to:
  /// **'Score discarded for {pilot}.'**
  String scoreDiscardDone(String pilot);

  /// Error shown when discarding a score fails.
  ///
  /// In en, this message translates to:
  /// **'The score could not be discarded. Refresh and try again.'**
  String get scoreDiscardFailed;

  /// Row menu action to clear an entered score.
  ///
  /// In en, this message translates to:
  /// **'Discard score'**
  String get scoreDiscardMenu;

  /// Confirmation identifying the score to clear.
  ///
  /// In en, this message translates to:
  /// **'Clear the score for {pilot} in round {round}, group {group}? The flight will show as unscored.'**
  String scoreDiscardMessage(String pilot, int round, int group);

  /// Additional confirmation when the score is official.
  ///
  /// In en, this message translates to:
  /// **'This score has been marked official.'**
  String get scoreDiscardOfficial;

  /// Notice when a discard is waiting for synchronization.
  ///
  /// In en, this message translates to:
  /// **'Discard requested for {pilot}. The score will clear when the contest service accepts it.'**
  String scoreDiscardQueued(String pilot);

  /// Title of the discard score confirmation.
  ///
  /// In en, this message translates to:
  /// **'Discard score?'**
  String get scoreDiscardTitle;

  /// Hint of the entry band about the Enter key.
  ///
  /// In en, this message translates to:
  /// **'Enter moves on. Enter on the penalty saves and opens the next pilot.'**
  String get scoreEnterHint;

  /// Line on a waiting score row when the service does not know who entered it.
  ///
  /// In en, this message translates to:
  /// **'Entered {time}'**
  String scoreEnteredAt(String time);

  /// Line on a score row that waits for the director: who entered it and when.
  ///
  /// In en, this message translates to:
  /// **'Entered by {name} · {time}'**
  String scoreEnteredBy(String name, String time);

  /// Red line under the status chip of a row the director left with a mistake that blocks saving it.
  ///
  /// In en, this message translates to:
  /// **'Fix to save'**
  String get scoreFixToSave;

  /// Status chip of a late landing.
  ///
  /// In en, this message translates to:
  /// **'Late landing'**
  String get scoreFlagLateLanding;

  /// Status chip of an F5L flight with an invalid launch limiter.
  ///
  /// In en, this message translates to:
  /// **'Limiter invalid'**
  String get scoreFlagLimiterInvalid;

  /// Status chip of a motor restart.
  ///
  /// In en, this message translates to:
  /// **'Motor restart'**
  String get scoreFlagMotorRestart;

  /// Status chip of a flight with no recorded altitude.
  ///
  /// In en, this message translates to:
  /// **'No altitude'**
  String get scoreFlagNoAltitude;

  /// Status chip of an F3L or F5L flight whose landing earns no bonus under the rules.
  ///
  /// In en, this message translates to:
  /// **'No bonus'**
  String get scoreFlagNoLandingBonus;

  /// Status chip of an out-of-bounds flight.
  ///
  /// In en, this message translates to:
  /// **'Out of bounds'**
  String get scoreFlagOutOfBounds;

  /// Status chip of an F3L or F5L flight that landed more than 30 seconds after the working time ended.
  ///
  /// In en, this message translates to:
  /// **'Over 30 s late'**
  String get scoreFlagOverThirty;

  /// Status chip of an over-flight of more than one minute.
  ///
  /// In en, this message translates to:
  /// **'Over-flight'**
  String get scoreFlagOverflight;

  /// Penalty cell value for a flight penalty.
  ///
  /// In en, this message translates to:
  /// **'{count} flight'**
  String scoreFlightPenalty(int count);

  /// Title of the flight penalty card.
  ///
  /// In en, this message translates to:
  /// **'Flight penalty'**
  String get scoreFlightPenaltyTitle;

  /// Label of the group score cell.
  ///
  /// In en, this message translates to:
  /// **'Group score'**
  String get scoreGroupLabel;

  /// Label of the launch height field.
  ///
  /// In en, this message translates to:
  /// **'Launch height (m)'**
  String get scoreHeightLabel;

  /// Note when the typed launch height is unusually high.
  ///
  /// In en, this message translates to:
  /// **'{height} m is a high launch. Is this correct? You can still save.'**
  String scoreHighLaunch(int height);

  /// Author of a score history entry: an administrator.
  ///
  /// In en, this message translates to:
  /// **'Administrator'**
  String get scoreHistoryAuthorityAdmin;

  /// Author of a score history entry: the director.
  ///
  /// In en, this message translates to:
  /// **'Director'**
  String get scoreHistoryAuthorityDirector;

  /// Author of a score history entry: a helper.
  ///
  /// In en, this message translates to:
  /// **'Helper'**
  String get scoreHistoryAuthorityHelper;

  /// Author of a score history entry: the pilot.
  ///
  /// In en, this message translates to:
  /// **'Participant'**
  String get scoreHistoryAuthorityParticipant;

  /// Author of a score history entry: the system.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get scoreHistoryAuthoritySystem;

  /// Who made a score official in the score history when the contest accepted it on its own.
  ///
  /// In en, this message translates to:
  /// **'System (automatic)'**
  String get scoreHistoryAutomatic;

  /// Note on the current version in the score history when the director confirmed an automatically accepted score.
  ///
  /// In en, this message translates to:
  /// **'Confirmed by the director'**
  String get scoreHistoryConfirmed;

  /// Outcome chip of the current score history entry.
  ///
  /// In en, this message translates to:
  /// **'Current'**
  String get scoreHistoryCurrent;

  /// Who made a stored submission official in the score history when a director did it.
  ///
  /// In en, this message translates to:
  /// **'Director'**
  String get scoreHistoryDirector;

  /// Outcome of a score cleared by the director.
  ///
  /// In en, this message translates to:
  /// **'Discarded'**
  String get scoreHistoryDiscarded;

  /// Who discarded a score and when.
  ///
  /// In en, this message translates to:
  /// **'Discarded by {actor} · {time}'**
  String scoreHistoryDiscardedBy(String actor, String time);

  /// Empty state of the score history.
  ///
  /// In en, this message translates to:
  /// **'No scores have been entered yet.'**
  String get scoreHistoryEmpty;

  /// Title of the group score history dialog.
  ///
  /// In en, this message translates to:
  /// **'Group history'**
  String get scoreHistoryGroupTitle;

  /// Line on a score history entry naming who made it official.
  ///
  /// In en, this message translates to:
  /// **'Made official by {who}'**
  String scoreHistoryMadeOfficialBy(String who);

  /// Row menu action that opens the score history.
  ///
  /// In en, this message translates to:
  /// **'Score history'**
  String get scoreHistoryMenu;

  /// Outcome chip of an entry the contest did not adopt.
  ///
  /// In en, this message translates to:
  /// **'Not adopted'**
  String get scoreHistoryNotAdopted;

  /// Outcome chip of an entry awaiting a review decision.
  ///
  /// In en, this message translates to:
  /// **'Awaiting decision'**
  String get scoreHistoryPending;

  /// Line of a score history entry naming the correction reason.
  ///
  /// In en, this message translates to:
  /// **'Reason: {reason}'**
  String scoreHistoryReason(String reason);

  /// Outcome chip of a superseded entry.
  ///
  /// In en, this message translates to:
  /// **'Replaced'**
  String get scoreHistoryReplaced;

  /// Heading of a score history entry naming its revision.
  ///
  /// In en, this message translates to:
  /// **'Revision {revision}'**
  String scoreHistoryRevision(int revision);

  /// Heading of a score history entry with no revision.
  ///
  /// In en, this message translates to:
  /// **'Submission'**
  String get scoreHistorySubmission;

  /// Line on a score history entry adopted by a director, naming who sent it.
  ///
  /// In en, this message translates to:
  /// **'Submitted by {who}'**
  String scoreHistorySubmittedBy(String who);

  /// Footer of the score history naming the zone.
  ///
  /// In en, this message translates to:
  /// **'Times are in the contest time zone ({zone}).'**
  String scoreHistoryTimesZone(String zone);

  /// Title of a pilot's score history dialog.
  ///
  /// In en, this message translates to:
  /// **'Score history · {pilot}'**
  String scoreHistoryTitle(String pilot);

  /// Short note under the Raw score of a row that is only partly entered, so no score can be shown yet.
  ///
  /// In en, this message translates to:
  /// **'Incomplete'**
  String get scoreIncomplete;

  /// Label of the indicators column.
  ///
  /// In en, this message translates to:
  /// **'Indicators'**
  String get scoreIndicatorsLabel;

  /// Error caption when the typed landing points are not in the table.
  ///
  /// In en, this message translates to:
  /// **'{value} isn’t in the landing table. Use {hint}'**
  String scoreLandingBad(String value, String hint);

  /// Caption of a landing field whose band is chosen, not focused.
  ///
  /// In en, this message translates to:
  /// **'{display} · {points}'**
  String scoreLandingBand(String display, int points);

  /// Tag on the landing choice while the Landing field has focus.
  ///
  /// In en, this message translates to:
  /// **'Follows the Landing field · type table points, ↑↓ to step'**
  String get scoreLandingFollows;

  /// Heading of the landing section in the entry band.
  ///
  /// In en, this message translates to:
  /// **'Landing'**
  String get scoreLandingHeading;

  /// Label of the landing field.
  ///
  /// In en, this message translates to:
  /// **'Landing (pts)'**
  String get scoreLandingLabel;

  /// Caption of the landing field on a late landing.
  ///
  /// In en, this message translates to:
  /// **'0 · late'**
  String get scoreLandingLate;

  /// Landing cell of a flight whose landing earns no bonus: 0 points.
  ///
  /// In en, this message translates to:
  /// **'0 · no bonus'**
  String get scoreLandingNoBonus;

  /// Why the landing cannot be entered while No landing bonus is on.
  ///
  /// In en, this message translates to:
  /// **'No landing bonus: a landing is not entered'**
  String get scoreLandingOffNoBonus;

  /// Caption of a focused landing field whose band is chosen.
  ///
  /// In en, this message translates to:
  /// **'{display} · {points} pts'**
  String scoreLandingSelected(String display, int points);

  /// Caption of an empty landing field that has focus.
  ///
  /// In en, this message translates to:
  /// **'Type table points: {hint}'**
  String scoreLandingTypeHint(String hint);

  /// Toggle label for a late landing.
  ///
  /// In en, this message translates to:
  /// **'Late landing'**
  String get scoreLateLanding;

  /// Note under the Late landing toggle.
  ///
  /// In en, this message translates to:
  /// **'Landing bonus is not given.'**
  String get scoreLateLandingNote;

  /// Toggle label of an F5L flight whose launch limiter (the logger that stops the motor) was not set as required, which scores 0.
  ///
  /// In en, this message translates to:
  /// **'Launch limiter invalid'**
  String get scoreLimiterInvalid;

  /// Note under the Launch limiter invalid toggle.
  ///
  /// In en, this message translates to:
  /// **'The logger settings differed from the required ones. Scores 0.'**
  String get scoreLimiterInvalidNote;

  /// Title of the load-failed view on the scoring page.
  ///
  /// In en, this message translates to:
  /// **'The scores could not be loaded.'**
  String get scoreLoadFailed;

  /// Loading label while the scoring page reads its data.
  ///
  /// In en, this message translates to:
  /// **'Loading the scores'**
  String get scoreLoading;

  /// Text of the lock dialog when the target already has the asked state; lock is "lock" or "unlock".
  ///
  /// In en, this message translates to:
  /// **'{lock, select, lock{It is already locked.} other{It is already unlocked.}} Nothing changes.'**
  String scoreLockAlready(String lock);

  /// Body of the dialog that locks a group, with the number of scores it covers.
  ///
  /// In en, this message translates to:
  /// **'{scores, plural, =1{Locks the 1 score in this group.} other{Locks the {scores} scores in this group.}} Until it is unlocked, nobody can enter, correct, move or review them.'**
  String scoreLockBodyGroup(int scores);

  /// Body of the dialog that locks a round, with the numbers of groups and scores it covers.
  ///
  /// In en, this message translates to:
  /// **'Locks {groups, plural, =1{1 group} other{{groups} groups}} and {scores, plural, =1{1 score} other{{scores} scores}} of this round. Until it is unlocked, nobody can enter, correct, move or review them.'**
  String scoreLockBodyRound(int groups, int scores);

  /// Body of the dialog that locks one score.
  ///
  /// In en, this message translates to:
  /// **'Until it is unlocked, nobody can enter, correct, move or review this score in round {round}, group {group}.'**
  String scoreLockBodyScore(int round, String group);

  /// Button that closes the lock dialog after an unlock whose follow-up failed.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get scoreLockClose;

  /// Confirm button of the dialog that locks.
  ///
  /// In en, this message translates to:
  /// **'Lock'**
  String get scoreLockConfirm;

  /// Error in the lock dialog when a re-flight or move changed what the group or round lock reaches since it was shown.
  ///
  /// In en, this message translates to:
  /// **'What this covers changed while the dialog was open. The counts above are updated; check them and confirm again.'**
  String get scoreLockCoverageChanged;

  /// Message after a group was locked.
  ///
  /// In en, this message translates to:
  /// **'Group locked.'**
  String get scoreLockDoneGroup;

  /// Message after a round was locked.
  ///
  /// In en, this message translates to:
  /// **'Round locked.'**
  String get scoreLockDoneRound;

  /// Message after a score was locked.
  ///
  /// In en, this message translates to:
  /// **'Score locked.'**
  String get scoreLockDoneScore;

  /// Error in the lock dialog when the server gave no reason.
  ///
  /// In en, this message translates to:
  /// **'The lock could not be changed.'**
  String get scoreLockFailed;

  /// Warning in the lock dialog when an unlock is stored but its follow-up failed.
  ///
  /// In en, this message translates to:
  /// **'Unlocked, but the results could not be brought up to date. Try again to finish.'**
  String get scoreLockFollowUpFailed;

  /// Group menu action that locks the group in view.
  ///
  /// In en, this message translates to:
  /// **'Lock group'**
  String get scoreLockMenuGroup;

  /// Group menu action that locks the round in view.
  ///
  /// In en, this message translates to:
  /// **'Lock round'**
  String get scoreLockMenuRound;

  /// Row menu action that locks one score.
  ///
  /// In en, this message translates to:
  /// **'Lock score'**
  String get scoreLockMenuScore;

  /// Reason under a disabled lock action while the contest administration lock is on.
  ///
  /// In en, this message translates to:
  /// **'Administration locked: unlock it first'**
  String get scoreLockNoteAdmin;

  /// Help text under the note field of the lock dialog.
  ///
  /// In en, this message translates to:
  /// **'Only directors can see this note.'**
  String get scoreLockNoteHelp;

  /// Label of the optional note field of the lock dialog.
  ///
  /// In en, this message translates to:
  /// **'Note (optional)'**
  String get scoreLockNoteLabel;

  /// Reason under a disabled score lock action while the row has unsaved input.
  ///
  /// In en, this message translates to:
  /// **'Save or discard this row\'s edits first'**
  String get scoreLockNoteUnsavedRow;

  /// Reason under a disabled group or round lock action while rows have unsaved input.
  ///
  /// In en, this message translates to:
  /// **'Save or discard the unsaved rows first'**
  String get scoreLockNoteUnsavedRows;

  /// Button of the lock dialog that sends the request again after a failure.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get scoreLockRetry;

  /// Error in the lock dialog when the target was changed by someone else meanwhile.
  ///
  /// In en, this message translates to:
  /// **'This changed while the dialog was open. The page now shows what is stored; try again.'**
  String get scoreLockStale;

  /// Title of the dialog that locks a group.
  ///
  /// In en, this message translates to:
  /// **'Lock group {group} of round {round}?'**
  String scoreLockTitleGroup(String group, int round);

  /// Title of the dialog that locks a round.
  ///
  /// In en, this message translates to:
  /// **'Lock round {round}?'**
  String scoreLockTitleRound(int round);

  /// Title of the dialog that locks one score.
  ///
  /// In en, this message translates to:
  /// **'Lock {pilot}\'s score?'**
  String scoreLockTitleScore(String pilot);

  /// Tooltip of the Lock button of the scoring toolbar.
  ///
  /// In en, this message translates to:
  /// **'Locks this group so nothing in it can change.'**
  String get scoreLockToolbarHint;

  /// Disabled row menu action for correcting a locked score.
  ///
  /// In en, this message translates to:
  /// **'Correct a locked score · Later release'**
  String get scoreLockedLater;

  /// Chip of the scoring context strip counting the scores locked on their own in the group.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 score locked} other{{count} scores locked}}'**
  String scoreLockedScoresChip(int count);

  /// Part of the Mark all result.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 row changed since you opened it.} other{{count} rows changed since you opened them.}}'**
  String scoreMarkAllChanged(int count);

  /// Snackbar after Mark all.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{Marked 1 row official.} other{Marked {count} rows official.}}'**
  String scoreMarkAllDone(int count);

  /// Tooltip of the disabled Mark all button when every waiting entry is held back.
  ///
  /// In en, this message translates to:
  /// **'No row is ready to mark official. Save or revert edited rows, wait for a save in progress, or open a review first.'**
  String get scoreMarkAllNoneValid;

  /// Snackbar when Mark all made no row official.
  ///
  /// In en, this message translates to:
  /// **'Nothing was marked official.'**
  String get scoreMarkAllNothing;

  /// Toolbar button that accepts every waiting pilot entry of the group as official.
  ///
  /// In en, this message translates to:
  /// **'Mark all valid rows official'**
  String get scoreMarkAllOfficial;

  /// Part of the Mark all result for rows whose adoption is queued on this device until the service decides it.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 row is waiting to sync.} other{{count} rows are waiting to sync.}}'**
  String scoreMarkAllQueued(int count);

  /// Part of the Mark all result.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 row was refused.} other{{count} rows were refused.}}'**
  String scoreMarkAllRefused(int count);

  /// Part of the Mark all result for rows to try again.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 row was not marked; try it again.} other{{count} rows were not marked; try them again.}}'**
  String scoreMarkAllRetry(int count);

  /// Part of the Mark all dialog and result.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 locked row is left out.} other{{count} locked rows are left out.}}'**
  String scoreMarkAllSkipClosed(int count);

  /// Part of the Mark all dialog and result.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 row with unsaved edits is left out.} other{{count} rows with unsaved edits are left out.}}'**
  String scoreMarkAllSkipEdited(int count);

  /// Part of the Mark all dialog and result.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 retired pilot is left out.} other{{count} retired pilots are left out.}}'**
  String scoreMarkAllSkipRetired(int count);

  /// Part of the Mark all dialog and result.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 row with an open review is left out.} other{{count} rows with an open review are left out.}}'**
  String scoreMarkAllSkipReview(int count);

  /// Part of the Mark all result for rows whose Mark official is already queued.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 row already waiting to sync is left out.} other{{count} rows already waiting to sync are left out.}}'**
  String scoreMarkAllSkipWaiting(int count);

  /// Button on a scoring row that accepts the pilot's own entry as the official score.
  ///
  /// In en, this message translates to:
  /// **'Mark official'**
  String get scoreMarkOfficial;

  /// Banner after Mark official was refused because the row changed meanwhile.
  ///
  /// In en, this message translates to:
  /// **'Not marked official: the pilot\'s entry or the score changed since you opened this row. Check the values shown and mark it official again.'**
  String get scoreMarkOfficialChanged;

  /// Why Mark official is off on a locked row.
  ///
  /// In en, this message translates to:
  /// **'Entry is closed for this row.'**
  String get scoreMarkOfficialClosed;

  /// Why Mark official is off on a row the director typed over.
  ///
  /// In en, this message translates to:
  /// **'Save or revert your edits first.'**
  String get scoreMarkOfficialEdited;

  /// Banner after Mark official failed with a server error.
  ///
  /// In en, this message translates to:
  /// **'Not marked official. {message}'**
  String scoreMarkOfficialFailed(String message);

  /// Label of the Mark official button while the request is out.
  ///
  /// In en, this message translates to:
  /// **'Marking…'**
  String get scoreMarkOfficialMarking;

  /// Snackbar after Mark official was queued instead of applied.
  ///
  /// In en, this message translates to:
  /// **'Mark official for {pilot} is queued and will be reviewed when this device syncs.'**
  String scoreMarkOfficialQueued(String pilot);

  /// Button on the Mark official banner that reads the page again.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get scoreMarkOfficialRefresh;

  /// Banner after the server refused Mark official (for example a locked score).
  ///
  /// In en, this message translates to:
  /// **'Not marked official: {message}'**
  String scoreMarkOfficialRefused(String message);

  /// Banner after the server refused Mark official without a reason.
  ///
  /// In en, this message translates to:
  /// **'Not marked official: the server refused it.'**
  String get scoreMarkOfficialRefusedNoReason;

  /// Banner when Mark official was refused as changed and re-reading the row failed.
  ///
  /// In en, this message translates to:
  /// **'Not marked official: the pilot\'s entry or the score changed, and the newer values could not be read. Refresh to see them.'**
  String get scoreMarkOfficialReloadFailed;

  /// Button on the Mark official banner that asks the server again.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get scoreMarkOfficialRetry;

  /// Tooltip of the Mark official button of a row.
  ///
  /// In en, this message translates to:
  /// **'Accept {pilot}\'s entry as the official score.'**
  String scoreMarkOfficialTooltip(String pilot);

  /// Banner after Mark official met a busy or unreachable server; Retry asks again.
  ///
  /// In en, this message translates to:
  /// **'Not marked official. The server is busy or could not be reached. Nothing was changed; try again.'**
  String get scoreMarkOfficialTryAgain;

  /// Why Mark official is off on a row whose adoption is queued for the service.
  ///
  /// In en, this message translates to:
  /// **'Queued; the service decides it when this device syncs.'**
  String get scoreMarkOfficialWaiting;

  /// Tooltip of the row three-dot menu.
  ///
  /// In en, this message translates to:
  /// **'More for {pilot}'**
  String scoreMoreTooltip(String pilot);

  /// Toggle label for a motor restart.
  ///
  /// In en, this message translates to:
  /// **'Motor restart'**
  String get scoreMotorRestart;

  /// Note under the Motor restart toggle when the zero cannot be dropped.
  ///
  /// In en, this message translates to:
  /// **'Scores 0, and the zero cannot be dropped.'**
  String get scoreMotorRestartNonDroppable;

  /// Note under the Motor restart toggle.
  ///
  /// In en, this message translates to:
  /// **'Scores 0.'**
  String get scoreMotorRestartZero;

  /// Toggle label for a flight with no recorded altitude.
  ///
  /// In en, this message translates to:
  /// **'No altitude recorded'**
  String get scoreNoAltitude;

  /// Note under the No altitude recorded toggle.
  ///
  /// In en, this message translates to:
  /// **'Scores 0.'**
  String get scoreNoAltitudeNote;

  /// Page state when there is no API client.
  ///
  /// In en, this message translates to:
  /// **'No API client is available.'**
  String get scoreNoApiClient;

  /// A score of zero the contest director confirmed without any attempt, in history and comparisons.
  ///
  /// In en, this message translates to:
  /// **'Scored zero, no attempts'**
  String get scoreNoAttempts;

  /// Toggle label of an F3L or F5L flight whose landing earns no bonus under the rules, for a reason other than distance. The flight time still counts.
  ///
  /// In en, this message translates to:
  /// **'No landing bonus'**
  String get scoreNoLandingBonus;

  /// Note under the No landing bonus toggle.
  ///
  /// In en, this message translates to:
  /// **'The rules give this landing no bonus. The flight time counts.'**
  String get scoreNoLandingBonusNote;

  /// Caption of the landing field when the contest has no landing table.
  ///
  /// In en, this message translates to:
  /// **'No landing table'**
  String get scoreNoLandingTable;

  /// Note in the entry band when the contest has no landing table.
  ///
  /// In en, this message translates to:
  /// **'The contest has no landing table. Choose one on the Configuration page.'**
  String get scoreNoLandingTableBand;

  /// Empty-state body on the scoring page before the matrix is drawn.
  ///
  /// In en, this message translates to:
  /// **'Draw the matrix first. Then scores can be entered here.'**
  String get scoreNoMatrixBody;

  /// Empty-state title on the scoring page before the matrix is drawn.
  ///
  /// In en, this message translates to:
  /// **'This contest has no matrix yet.'**
  String get scoreNoMatrixTitle;

  /// Empty-state body when the group has no pilots.
  ///
  /// In en, this message translates to:
  /// **'Every pilot assigned here is absent or retired.'**
  String get scoreNoPilotsBody;

  /// Empty-state title when the group has no pilots.
  ///
  /// In en, this message translates to:
  /// **'No pilots in this group.'**
  String get scoreNoPilotsTitle;

  /// Button to the page where the round's task is chosen.
  ///
  /// In en, this message translates to:
  /// **'Choose a task on the Matrix page'**
  String get scoreNoTaskAction;

  /// Why a round without a task can't take scores.
  ///
  /// In en, this message translates to:
  /// **'The task decides which attempts are entered and how they score, so this round can’t take scores yet. The pilots are listed below, closed for entry.'**
  String get scoreNoTaskBody;

  /// On each pilot's row of a round without a task.
  ///
  /// In en, this message translates to:
  /// **'Closed for entry until round {round} has a task'**
  String scoreNoTaskRow(int round);

  /// Title over a round that can't take scores because its task is not chosen.
  ///
  /// In en, this message translates to:
  /// **'Round {round} has no task'**
  String scoreNoTaskTitle(int round);

  /// Tooltip of the team badge when the pilot has no team.
  ///
  /// In en, this message translates to:
  /// **'No team'**
  String get scoreNoTeam;

  /// Accessibility label of a struck-through group score of a flight that is not the pilot's round score.
  ///
  /// In en, this message translates to:
  /// **'{score}, does not count for the round'**
  String scoreNotCountedSemantic(String score);

  /// Under a raw score worked out from values that are not saved yet.
  ///
  /// In en, this message translates to:
  /// **'not saved'**
  String get scoreNotSavedNote;

  /// Why the No landing bonus toggle cannot be turned on while Late landing is on.
  ///
  /// In en, this message translates to:
  /// **'Off while late landing is on'**
  String get scoreOffLateLanding;

  /// Why another toggle cannot be turned on while Launch limiter invalid is on.
  ///
  /// In en, this message translates to:
  /// **'Off while launch limiter invalid is on'**
  String get scoreOffLimiterInvalid;

  /// Why another toggle cannot be turned on while Over 30 seconds late is on.
  ///
  /// In en, this message translates to:
  /// **'Off while over 30 seconds late is on'**
  String get scoreOffOverThirty;

  /// Context strip chip when the group is not locked.
  ///
  /// In en, this message translates to:
  /// **'Open for entry'**
  String get scoreOpenForEntry;

  /// Action on the empty scoring state that opens the Matrix page.
  ///
  /// In en, this message translates to:
  /// **'Open the matrix'**
  String get scoreOpenMatrix;

  /// Toggle label for an out-of-bounds flight.
  ///
  /// In en, this message translates to:
  /// **'Out of bounds'**
  String get scoreOutOfBounds;

  /// Note under the Out of bounds toggle.
  ///
  /// In en, this message translates to:
  /// **'Landed more than 75 m from the marker. Scores 0.'**
  String get scoreOutOfBoundsNote;

  /// Note under the Out of bounds toggle in an F3L or F5L contest, where the contest director sets the landing zone.
  ///
  /// In en, this message translates to:
  /// **'Landed outside the landing zone set by the contest director. Scores 0.'**
  String get scoreOutOfBoundsZoneNote;

  /// Toggle label of an F3L or F5L flight that landed more than 30 seconds after the working time ended, which scores 0.
  ///
  /// In en, this message translates to:
  /// **'Over 30 seconds late'**
  String get scoreOverThirty;

  /// Note under the Over 30 seconds late toggle.
  ///
  /// In en, this message translates to:
  /// **'Landed more than 30 seconds after the working time ended. Scores 0.'**
  String get scoreOverThirtyNote;

  /// Toggle label for an over-flight of more than one minute past the target time, which scores 0.
  ///
  /// In en, this message translates to:
  /// **'Over-flight > 1 min'**
  String get scoreOverflight;

  /// Note under the time field when it is more than a minute past the target time and Over-flight is off.
  ///
  /// In en, this message translates to:
  /// **'The time is more than a minute past the target. If this flight was over by that much, mark it as an over-flight, which scores 0.'**
  String get scoreOverflightHint;

  /// Note under the Over-flight toggle.
  ///
  /// In en, this message translates to:
  /// **'More than a minute past the target time. Scores 0.'**
  String get scoreOverflightNote;

  /// Label of the penalties column.
  ///
  /// In en, this message translates to:
  /// **'Penalties'**
  String get scorePenaltiesLabel;

  /// State of the cumulative penalty field when a positive value is set.
  ///
  /// In en, this message translates to:
  /// **'Applied: {count} points from the contest total.'**
  String scorePenaltyCumulativeApplied(String count);

  /// Bold word in the cumulative penalty help line.
  ///
  /// In en, this message translates to:
  /// **'contest total'**
  String get scorePenaltyCumulativeContestTotal;

  /// Lead of the cumulative penalty help line; the bold word and the rest follow in their own keys.
  ///
  /// In en, this message translates to:
  /// **'Deducted from the '**
  String get scorePenaltyCumulativeHelp1;

  /// Middle of the cumulative penalty help line.
  ///
  /// In en, this message translates to:
  /// **'. '**
  String get scorePenaltyCumulativeHelp2;

  /// Tail of the cumulative penalty help line.
  ///
  /// In en, this message translates to:
  /// **', and still counts if this flight is re-flown.'**
  String get scorePenaltyCumulativeHelp3;

  /// State of the cumulative penalty field when its value is not a whole number of 0 or more.
  ///
  /// In en, this message translates to:
  /// **'A whole number of points, 0 or more.'**
  String get scorePenaltyCumulativeInvalid;

  /// Bold word in the cumulative penalty help line.
  ///
  /// In en, this message translates to:
  /// **'Never dropped'**
  String get scorePenaltyCumulativeNeverDropped;

  /// State of the cumulative penalty field while it is empty.
  ///
  /// In en, this message translates to:
  /// **'No cumulative penalty.'**
  String get scorePenaltyCumulativeNone;

  /// Help under the cumulative penalty in a discipline that has no flight penalty.
  ///
  /// In en, this message translates to:
  /// **'Deducted from the final score. Stays if this round is dropped. This discipline has no flight penalty.'**
  String get scorePenaltyCumulativeOnly;

  /// State of the cumulative penalty field when it was set to 0.
  ///
  /// In en, this message translates to:
  /// **'Removed. Removing is recorded as an official correction.'**
  String get scorePenaltyCumulativeRemoved;

  /// Bold word in the flight penalty help line.
  ///
  /// In en, this message translates to:
  /// **'Dropped'**
  String get scorePenaltyFlightDropped;

  /// Lead of the flight penalty help line; the bold word and the rest follow in their own keys.
  ///
  /// In en, this message translates to:
  /// **'Deducted from '**
  String get scorePenaltyFlightHelp1;

  /// Middle of the flight penalty help line.
  ///
  /// In en, this message translates to:
  /// **' (never below 0). '**
  String get scorePenaltyFlightHelp2;

  /// Tail of the flight penalty help line.
  ///
  /// In en, this message translates to:
  /// **' if this round is dropped.'**
  String get scorePenaltyFlightHelp3;

  /// Bold word in the flight penalty help line.
  ///
  /// In en, this message translates to:
  /// **'this flight'**
  String get scorePenaltyFlightThisFlight;

  /// Heading that opens a list of penalties in the rules. The app never applies one by itself.
  ///
  /// In en, this message translates to:
  /// **'Penalty guidance (reference only)'**
  String get scorePenaltyGuidance;

  /// An offence in the penalty guidance.
  ///
  /// In en, this message translates to:
  /// **'Landing after the window of the last launch of Task C'**
  String get scorePenaltyGuideLastLaunch;

  /// Note under the penalty guidance.
  ///
  /// In en, this message translates to:
  /// **'Only the highest safety penalty counts for one attempt. Touching the ground in a safety area is not a zero: the attempt keeps its time.'**
  String get scorePenaltyGuideNote;

  /// An offence in the penalty guidance.
  ///
  /// In en, this message translates to:
  /// **'Model touches an object or the ground inside a safety area'**
  String get scorePenaltyGuideObject;

  /// An offence in the penalty guidance.
  ///
  /// In en, this message translates to:
  /// **'Airborne model touches a person, other than its pilot, outside a safety area'**
  String get scorePenaltyGuideOutside;

  /// An offence in the penalty guidance.
  ///
  /// In en, this message translates to:
  /// **'Airborne model touches a person inside a safety area'**
  String get scorePenaltyGuidePerson;

  /// An offence in the penalty guidance.
  ///
  /// In en, this message translates to:
  /// **'Launching outside the field while retrieving a model'**
  String get scorePenaltyGuideRetrieve;

  /// An offence in the penalty guidance.
  ///
  /// In en, this message translates to:
  /// **'Flying outside the testing time, working time or landing window'**
  String get scorePenaltyGuideTime;

  /// Penalty cell when there is no penalty.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get scorePenaltyNone;

  /// Body of the penalty removal dialog.
  ///
  /// In en, this message translates to:
  /// **'Removal is an official score correction. Enter the reason to record it.'**
  String get scorePenaltyRemoveBody;

  /// Button that removes the penalties.
  ///
  /// In en, this message translates to:
  /// **'Remove penalty'**
  String get scorePenaltyRemoveButton;

  /// Label of the correction reason field.
  ///
  /// In en, this message translates to:
  /// **'Correction reason'**
  String get scorePenaltyRemoveReason;

  /// Title of the penalty removal dialog for several pilots.
  ///
  /// In en, this message translates to:
  /// **'Remove {count} penalties?'**
  String scorePenaltyRemoveTitleMany(int count);

  /// Title of the penalty removal dialog for one pilot.
  ///
  /// In en, this message translates to:
  /// **'Remove {pilot}\'s penalty?'**
  String scorePenaltyRemoveTitleOne(String pilot);

  /// Penalty cell when an applied cumulative penalty was removed.
  ///
  /// In en, this message translates to:
  /// **'Removed'**
  String get scorePenaltyRemoved;

  /// In the round picker: the round has no scores, so its task can change.
  ///
  /// In en, this message translates to:
  /// **'task can still change'**
  String get scorePickerCanChange;

  /// Tooltip of the round or group picker button.
  ///
  /// In en, this message translates to:
  /// **'Go to…'**
  String get scorePickerGoTo;

  /// In the round picker: the round has no task.
  ///
  /// In en, this message translates to:
  /// **'No task'**
  String get scorePickerNoTask;

  /// In the round picker: why a round can't be scored.
  ///
  /// In en, this message translates to:
  /// **'No task set: can’t take scores'**
  String get scorePickerNoTaskNote;

  /// Indicator chip on a score row whose values a pilot or helper entered, whether or not the director has made them official.
  ///
  /// In en, this message translates to:
  /// **'Pilot entry'**
  String get scorePilotEntryChip;

  /// Tooltip of the Pilot entry chip.
  ///
  /// In en, this message translates to:
  /// **'Entered by a pilot or helper.'**
  String get scorePilotEntryTooltip;

  /// Line under a pilot's name: their pilot number.
  ///
  /// In en, this message translates to:
  /// **'No. {number}'**
  String scorePilotNo(int number);

  /// Note under a valid launch height: its height penalty in points.
  ///
  /// In en, this message translates to:
  /// **'{points} pts'**
  String scorePointsNote(String points);

  /// Tooltip of a Raw or Group score that is a preview of typed values not yet saved.
  ///
  /// In en, this message translates to:
  /// **'Preview. Saved when you save the row.'**
  String get scorePreviewTooltip;

  /// Under a raw score that the limit on the total made lower: what the attempts add up to.
  ///
  /// In en, this message translates to:
  /// **'from {sum}'**
  String scoreRawFrom(String sum);

  /// Label of the raw score cell.
  ///
  /// In en, this message translates to:
  /// **'Raw score'**
  String get scoreRawLabel;

  /// Row menu item that opens the pilot's round with its re-flights.
  ///
  /// In en, this message translates to:
  /// **'Re-flight details'**
  String get scoreReFlightDetailsMenu;

  /// Shown in place of the score of a flight whose pilot was awarded a re-flight of it.
  ///
  /// In en, this message translates to:
  /// **'Re-Flight granted to pilot'**
  String get scoreReFlightGranted;

  /// Under a pilot's status: the times were cleared because the round's task changed.
  ///
  /// In en, this message translates to:
  /// **'Re-enter for Task {task}'**
  String scoreReenterForTask(String task);

  /// Button on the recalculation-warning banner that re-reads the page.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get scoreRefresh;

  /// Body of the reinstate dialog.
  ///
  /// In en, this message translates to:
  /// **'{pilot} will fly again from round {round} on. Their unscored flights count as missing again.'**
  String scoreReinstateBody(String pilot, int round);

  /// Button that reinstates the pilot.
  ///
  /// In en, this message translates to:
  /// **'Reinstate pilot'**
  String get scoreReinstateButton;

  /// Row menu action that takes a retirement back.
  ///
  /// In en, this message translates to:
  /// **'Reinstate pilot (retired from round {round})'**
  String scoreReinstateMenu(int round);

  /// Title of the reinstate dialog.
  ///
  /// In en, this message translates to:
  /// **'Reinstate {pilot}?'**
  String scoreReinstateTitle(String pilot);

  /// Snackbar after a pilot was reinstated.
  ///
  /// In en, this message translates to:
  /// **'{pilot} reinstated.'**
  String scoreReinstated(String pilot);

  /// Button of the retire dialog that keeps the round the director chose although entries exist from it on.
  ///
  /// In en, this message translates to:
  /// **'Retire from round {round} anyway'**
  String scoreRetireAnyway(int round);

  /// Body of the retire dialog.
  ///
  /// In en, this message translates to:
  /// **'{pilot} retires from round {round} on. Their unscored flights from then on are not missing, and score entry is closed for them.'**
  String scoreRetireBody(String pilot, int round);

  /// Button that retires the pilot.
  ///
  /// In en, this message translates to:
  /// **'Retire pilot'**
  String get scoreRetireButton;

  /// Heading of one choice in the retire dialog, followed by what that choice does to the round counts.
  ///
  /// In en, this message translates to:
  /// **'Retiring from round {round}:'**
  String scoreRetireChoiceHeading(int round);

  /// Default button of the retire dialog that retires from the round after the pilot's last entry.
  ///
  /// In en, this message translates to:
  /// **'Retire from round {round} instead'**
  String scoreRetireInstead(int round);

  /// Line of the retire dialog naming scores that stay.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 score already entered from round {round} on stays and still counts.} other{{count} scores already entered from round {round} on stay and still count.}}'**
  String scoreRetireKeptScores(int count, int round);

  /// Row menu action that retires the pilot.
  ///
  /// In en, this message translates to:
  /// **'Retire pilot from this round on'**
  String get scoreRetireMenu;

  /// Line of the retire dialog when no round count changes.
  ///
  /// In en, this message translates to:
  /// **'No round count changes.'**
  String get scoreRetireNoChanges;

  /// Warning of the retire dialog: the pilot has entries in the chosen round or later.
  ///
  /// In en, this message translates to:
  /// **'{pilot} already has entries from round {round} on, so they would be retired before them:'**
  String scoreRetireStranded(String pilot, int round);

  /// One entry the retire dialog names: its round, group and whether it is official or waiting for the director.
  ///
  /// In en, this message translates to:
  /// **'Round {round}, group {group}: {state, select, waiting{waiting for you} other{official}}'**
  String scoreRetireStrandedEntry(int round, int group, String state);

  /// Line of the retire dialog naming the round that keeps every entry in a round the pilot flew.
  ///
  /// In en, this message translates to:
  /// **'Retiring from round {round} keeps every entry in a round the pilot flew.'**
  String scoreRetireStrandedHint(int round);

  /// Title of the retire dialog.
  ///
  /// In en, this message translates to:
  /// **'Retire {pilot}?'**
  String scoreRetireTitle(String pilot);

  /// Snackbar after a pilot was retired.
  ///
  /// In en, this message translates to:
  /// **'{pilot} retired from round {round}.'**
  String scoreRetiredFromRound(String pilot, int round);

  /// Status line of a retired row, naming the first round the pilot does not fly.
  ///
  /// In en, this message translates to:
  /// **'Retired from round {round}'**
  String scoreRetiredNote(int round);

  /// Button that reverts the active row's edits.
  ///
  /// In en, this message translates to:
  /// **'Revert'**
  String get scoreRevert;

  /// Indicator chip on a score row whose review request waits for the director. Hidden until review decisions exist.
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get scoreReviewChip;

  /// Label of the Review chip on a score row that is locked.
  ///
  /// In en, this message translates to:
  /// **'Review · locked'**
  String get scoreReviewChipLocked;

  /// Context strip chip: some, not all, scores of the round are in.
  ///
  /// In en, this message translates to:
  /// **'Round in progress'**
  String get scoreRoundInProgress;

  /// Context strip chip: the round has no scores yet.
  ///
  /// In en, this message translates to:
  /// **'Round not flown'**
  String get scoreRoundNotFlown;

  /// Context strip chip: every score of the round is in.
  ///
  /// In en, this message translates to:
  /// **'Round scored'**
  String get scoreRoundScored;

  /// Accessibility description of a whole scoring row whose flight is not the pilot's round score.
  ///
  /// In en, this message translates to:
  /// **'{pilot}: this flight does not count for the round'**
  String scoreRowNotCounted(String pilot);

  /// Body of the confirm-zeros dialog; pilots is a comma separated list of names.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{This row will be saved as a zero: {pilots}.} other{These {count} rows will be saved as zeros: {pilots}.}}'**
  String scoreSaveAllZeroBody(int count, String pilots);

  /// Button that closes the confirm-zeros dialog without saving.
  ///
  /// In en, this message translates to:
  /// **'Go back'**
  String get scoreSaveAllZeroCancel;

  /// Button that confirms the zeros and saves every row.
  ///
  /// In en, this message translates to:
  /// **'Confirm and save'**
  String get scoreSaveAllZeroConfirm;

  /// Title of the dialog shown before Save rows records unconfirmed zeros.
  ///
  /// In en, this message translates to:
  /// **'Confirm zero scores'**
  String get scoreSaveAllZeroTitle;

  /// Stale-row banner action that keeps the director's typed values.
  ///
  /// In en, this message translates to:
  /// **'Keep mine'**
  String get scoreSaveKeepMine;

  /// Next to the disabled Save row button while a zero score has not been confirmed.
  ///
  /// In en, this message translates to:
  /// **'Confirm the zero above to enable Save row.'**
  String get scoreSaveNeedsZeroConfirm;

  /// Banner under a score row whose save failed; message is the reason.
  ///
  /// In en, this message translates to:
  /// **'Not saved. {message} Your values are kept.'**
  String scoreSaveNotSaved(String message);

  /// Value summary when a row or its other side has no values.
  ///
  /// In en, this message translates to:
  /// **'nothing entered'**
  String get scoreSaveNothingEntered;

  /// Save-failed or refused banner action that re-reads the row.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get scoreSaveRefresh;

  /// Banner under a score row whose save was refused; reason is the server's text or a fallback.
  ///
  /// In en, this message translates to:
  /// **'Refused: {reason}. Your values are kept.'**
  String scoreSaveRefused(String reason);

  /// Fallback reason when the server refuses a save without a message.
  ///
  /// In en, this message translates to:
  /// **'the entry was not accepted'**
  String get scoreSaveRefusedNoReason;

  /// Save-failed banner action that retries the save.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get scoreSaveRetry;

  /// Button that saves the active row.
  ///
  /// In en, this message translates to:
  /// **'Save row'**
  String get scoreSaveRow;

  /// Stale-row banner text naming the director's and the newer stored values.
  ///
  /// In en, this message translates to:
  /// **'This row changed since you opened it. Yours: {mine}. Newer: {newer}.'**
  String scoreSaveStaleText(String mine, String newer);

  /// Stale-row banner action that takes the newer stored values.
  ///
  /// In en, this message translates to:
  /// **'Take the newer'**
  String get scoreSaveTakeNewer;

  /// Snackbar after saving rows.
  ///
  /// In en, this message translates to:
  /// **'Saved {count} {count, plural, =1{row} other{rows}}.'**
  String scoreSavedRows(int count);

  /// Label of the Save row button while saving.
  ///
  /// In en, this message translates to:
  /// **'Saving…'**
  String get scoreSaving;

  /// Shown on the scoring toolbar while rows are being saved.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{Saving 1 row…} other{Saving {count} rows…}}'**
  String scoreSavingRows(int count);

  /// Accessibility status word for a row whose score was accepted automatically.
  ///
  /// In en, this message translates to:
  /// **'accepted automatically'**
  String get scoreSemAcceptedAuto;

  /// Accessibility status word for a locked row.
  ///
  /// In en, this message translates to:
  /// **'locked'**
  String get scoreSemLocked;

  /// Accessibility status word for a row with no score.
  ///
  /// In en, this message translates to:
  /// **'not entered'**
  String get scoreSemNotEntered;

  /// Accessibility status word for an official score.
  ///
  /// In en, this message translates to:
  /// **'official'**
  String get scoreSemOfficial;

  /// Accessibility status word for a retired row.
  ///
  /// In en, this message translates to:
  /// **'retired'**
  String get scoreSemRetired;

  /// Accessibility status word for a row with a waiting submission.
  ///
  /// In en, this message translates to:
  /// **'submitted by a participant'**
  String get scoreSemSubmitted;

  /// Accessibility status word for a row with unsaved changes.
  ///
  /// In en, this message translates to:
  /// **'unsaved changes'**
  String get scoreSemUnsaved;

  /// Explains the comparison of two versions of a score.
  ///
  /// In en, this message translates to:
  /// **'The times are compared from longest to shortest, because this task takes them in any order.'**
  String get scoreStaleAnyOrder;

  /// Column heading in the comparison.
  ///
  /// In en, this message translates to:
  /// **'Attempt'**
  String get scoreStaleAttempt;

  /// A value that is not the same in both versions.
  ///
  /// In en, this message translates to:
  /// **'{value} · differs'**
  String scoreStaleDiffers(String value);

  /// Button that saves the typed attempts over the other version.
  ///
  /// In en, this message translates to:
  /// **'Keep mine and save'**
  String get scoreStaleKeep;

  /// Row of the comparison.
  ///
  /// In en, this message translates to:
  /// **'Cumulative penalty'**
  String get scoreStalePenalty;

  /// Button that drops the typed attempts for the saved ones.
  ///
  /// In en, this message translates to:
  /// **'Use the saved attempts'**
  String get scoreStaleTake;

  /// Column heading: the values saved on another device.
  ///
  /// In en, this message translates to:
  /// **'Saved on the other device'**
  String get scoreStaleTheirs;

  /// Row of the comparison: the longest time, the second longest and so on.
  ///
  /// In en, this message translates to:
  /// **'Time {number}'**
  String scoreStaleTime(int number);

  /// Title over the comparison of two versions of a score.
  ///
  /// In en, this message translates to:
  /// **'This row was saved on another device while you were typing.'**
  String get scoreStaleTitle;

  /// Column heading: the values typed here.
  ///
  /// In en, this message translates to:
  /// **'Yours (not saved)'**
  String get scoreStaleYours;

  /// Status chip of a scoring row that is locked.
  ///
  /// In en, this message translates to:
  /// **'Locked'**
  String get scoreStatusLocked;

  /// Status chip of a scoring row with no score yet.
  ///
  /// In en, this message translates to:
  /// **'Not entered'**
  String get scoreStatusNotEntered;

  /// Status chip of a scoring row with an official score.
  ///
  /// In en, this message translates to:
  /// **'Official'**
  String get scoreStatusOfficial;

  /// Status chip of a scoring row whose pilot is retired from the round.
  ///
  /// In en, this message translates to:
  /// **'Retired'**
  String get scoreStatusRetired;

  /// Status chip of a scoring row with a preliminary pilot entry.
  ///
  /// In en, this message translates to:
  /// **'Submitted'**
  String get scoreStatusSubmitted;

  /// Status chip of a scoring row with typed values that are not saved yet.
  ///
  /// In en, this message translates to:
  /// **'Unsaved'**
  String get scoreStatusUnsaved;

  /// Column heading: the number of the attempt.
  ///
  /// In en, this message translates to:
  /// **'Attempt'**
  String get scoreSumAttempt;

  /// Column heading: the time that scores.
  ///
  /// In en, this message translates to:
  /// **'Counts'**
  String get scoreSumCounts;

  /// In the table of attempts: why the raw score is lower than the total.
  ///
  /// In en, this message translates to:
  /// **'Limited to the working time minus 1 s for each scoring attempt: {time} − {count} s'**
  String scoreSumLimited(String time, int count);

  /// In the table of attempts: the target a time was matched to by its length.
  ///
  /// In en, this message translates to:
  /// **'{time} (matched)'**
  String scoreSumMatched(String time);

  /// Column heading: the most an attempt can score.
  ///
  /// In en, this message translates to:
  /// **'Most'**
  String get scoreSumMost;

  /// In the table of attempts: an empty attempt.
  ///
  /// In en, this message translates to:
  /// **'Not flown'**
  String get scoreSumNotFlown;

  /// A raw score in points.
  ///
  /// In en, this message translates to:
  /// **'{points} points'**
  String scoreSumPoints(String points);

  /// In the table of attempts: the raw score in points.
  ///
  /// In en, this message translates to:
  /// **'Raw score'**
  String get scoreSumRaw;

  /// In the table of attempts: the target of this attempt.
  ///
  /// In en, this message translates to:
  /// **'{time} (target)'**
  String scoreSumTarget(String time);

  /// Heading of the table that adds up unsaved attempts.
  ///
  /// In en, this message translates to:
  /// **'How the score adds up · preview, not saved'**
  String get scoreSumTitlePreview;

  /// Heading of the table that adds up the saved attempts.
  ///
  /// In en, this message translates to:
  /// **'How the score adds up · saved'**
  String get scoreSumTitleSaved;

  /// In the table of attempts: the counted times added up.
  ///
  /// In en, this message translates to:
  /// **'Total counted'**
  String get scoreSumTotal;

  /// Column heading: the time as it was typed.
  ///
  /// In en, this message translates to:
  /// **'As typed'**
  String get scoreSumTyped;

  /// In the table of attempts: an attempt of 0.
  ///
  /// In en, this message translates to:
  /// **'0 (scored zero)'**
  String get scoreSumZero;

  /// Link to the page where the round's task is changed.
  ///
  /// In en, this message translates to:
  /// **'Change task on the Matrix page'**
  String get scoreTaskChange;

  /// Banner after the round's task changed while its scores were being entered.
  ///
  /// In en, this message translates to:
  /// **'Round {round}’s task changed on another device: now Task {now} (it was Task {was}).'**
  String scoreTaskChanged(int round, String now, String was);

  /// Over the list of times that were cleared.
  ///
  /// In en, this message translates to:
  /// **'These unsaved times were typed for the old task and were cleared. Enter them again from the slips:'**
  String get scoreTaskChangedCleared;

  /// Button that opens the first pilot whose times were cleared.
  ///
  /// In en, this message translates to:
  /// **'Enter {pilot}’s times'**
  String scoreTaskChangedEnter(String pilot);

  /// Banner after a task was chosen for a round that had none.
  ///
  /// In en, this message translates to:
  /// **'Round {round} now has a task: Task {now}.'**
  String scoreTaskChangedFromNone(int round, String now);

  /// One pilot's cleared times.
  ///
  /// In en, this message translates to:
  /// **'{pilot}: {times}'**
  String scoreTaskChangedRow(String pilot, String times);

  /// Banner after the round's task was removed while its scores were being entered.
  ///
  /// In en, this message translates to:
  /// **'Round {round}’s task was removed on another device (it was Task {was}). It can’t take scores until a task is chosen.'**
  String scoreTaskChangedToNone(int round, String was);

  /// What to enter for a task where every attempt counts.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{Enter the attempt} other{Enter all {count} attempts, in the order flown}}'**
  String scoreTaskEnterAll(int count);

  /// What to enter for a task where the last attempts count.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{Enter the last attempt} other{Enter the last {count} attempts, in the order flown}}'**
  String scoreTaskEnterLast(int count);

  /// What to enter for a task where the longest attempts count.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{Enter the longest attempt} other{Enter the {count} longest attempts, in any order}}'**
  String scoreTaskEnterLongest(int count);

  /// What to enter for a task with a single attempt.
  ///
  /// In en, this message translates to:
  /// **'Enter the one attempt'**
  String get scoreTaskEnterOnly;

  /// What to enter for the poker task.
  ///
  /// In en, this message translates to:
  /// **'Enter one credited time for each target met'**
  String get scoreTaskEnterTargets;

  /// The line over the instruction for the attempts to enter: the round and its task, such as Task G: Five longest flights.
  ///
  /// In en, this message translates to:
  /// **'Round {round} task · Task {task}'**
  String scoreTaskEyebrow(int round, String task);

  /// The round's task can't change any more, because the round has a score.
  ///
  /// In en, this message translates to:
  /// **'Fixed: this round has scores'**
  String get scoreTaskFixed;

  /// Label of the longest time an attempt of Task C can have.
  ///
  /// In en, this message translates to:
  /// **'Longest accepted'**
  String get scoreTaskLongest;

  /// Label of the most one attempt can score.
  ///
  /// In en, this message translates to:
  /// **'Most per attempt'**
  String get scoreTaskMost;

  /// The most each attempt can score in a ladder task, from the first to the last.
  ///
  /// In en, this message translates to:
  /// **'{first} rising to {last}'**
  String scoreTaskMostRising(String first, String last);

  /// The most a poker attempt can score: the target the pilot called.
  ///
  /// In en, this message translates to:
  /// **'The target'**
  String get scoreTaskMostTarget;

  /// Hint for entering the poker task.
  ///
  /// In en, this message translates to:
  /// **'Type the credited time: the target the pilot called and met, not the time flown. For a last call of “end of working time”, type the time flown to the end. A target not met stays empty; 0 isn’t accepted.'**
  String get scoreTaskPokerHint;

  /// Label of the limit on the attempts together.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get scoreTaskTotal;

  /// The limit on the attempts together: the working time less one second for each attempt with a time.
  ///
  /// In en, this message translates to:
  /// **'at most {time} − 1 s per scoring attempt'**
  String scoreTaskTotalLimit(String time);

  /// Task C has no limit on the attempts together.
  ///
  /// In en, this message translates to:
  /// **'no limit'**
  String get scoreTaskTotalNone;

  /// Label of the working time of a round.
  ///
  /// In en, this message translates to:
  /// **'Working time'**
  String get scoreTaskWorking;

  /// Task C has no working time.
  ///
  /// In en, this message translates to:
  /// **'None · each launch has its own window'**
  String get scoreTaskWorkingNone;

  /// Label of the time field.
  ///
  /// In en, this message translates to:
  /// **'Time flown (m:ss)'**
  String get scoreTimeLabel;

  /// Tooltip of the first-group navigation button.
  ///
  /// In en, this message translates to:
  /// **'First group'**
  String get scoreToolbarFirstGroup;

  /// Tooltip of the first-round navigation button.
  ///
  /// In en, this message translates to:
  /// **'First round'**
  String get scoreToolbarFirstRound;

  /// Choice in the group picker.
  ///
  /// In en, this message translates to:
  /// **'Group {letter}'**
  String scoreToolbarGroupChoice(String letter);

  /// Group menu item that opens the group history.
  ///
  /// In en, this message translates to:
  /// **'Group history'**
  String get scoreToolbarGroupHistory;

  /// Title of the group picker.
  ///
  /// In en, this message translates to:
  /// **'Group {letter} of {count}'**
  String scoreToolbarGroupTitle(String letter, int count);

  /// Sub-line of a round picker choice: its number of groups.
  ///
  /// In en, this message translates to:
  /// **'{count} groups'**
  String scoreToolbarGroups(int count);

  /// Tooltip of the last-group navigation button.
  ///
  /// In en, this message translates to:
  /// **'Last group'**
  String get scoreToolbarLastGroup;

  /// Tooltip of the last-round navigation button.
  ///
  /// In en, this message translates to:
  /// **'Last round'**
  String get scoreToolbarLastRound;

  /// Primary action when nothing is dirty (locking not built).
  ///
  /// In en, this message translates to:
  /// **'Lock…'**
  String get scoreToolbarLock;

  /// Tooltip of the disabled lock action.
  ///
  /// In en, this message translates to:
  /// **'Locking is not available in this build yet.'**
  String get scoreToolbarLockHint;

  /// Tooltip of the group three-dot menu.
  ///
  /// In en, this message translates to:
  /// **'More group actions'**
  String get scoreToolbarMoreTooltip;

  /// Tooltip of the next-group navigation button.
  ///
  /// In en, this message translates to:
  /// **'Next group'**
  String get scoreToolbarNextGroup;

  /// Tooltip of the next-round navigation button.
  ///
  /// In en, this message translates to:
  /// **'Next round'**
  String get scoreToolbarNextRound;

  /// Sub-line of a round or group picker choice: its number of pilots.
  ///
  /// In en, this message translates to:
  /// **'{count} pilots'**
  String scoreToolbarPilots(int count);

  /// Tooltip of the previous-group navigation button.
  ///
  /// In en, this message translates to:
  /// **'Previous group'**
  String get scoreToolbarPrevGroup;

  /// Tooltip of the previous-round navigation button.
  ///
  /// In en, this message translates to:
  /// **'Previous round'**
  String get scoreToolbarPrevRound;

  /// Choice in the round picker.
  ///
  /// In en, this message translates to:
  /// **'Round {ordinal}'**
  String scoreToolbarRoundChoice(int ordinal);

  /// Title of the round picker.
  ///
  /// In en, this message translates to:
  /// **'Round {current} of {total}'**
  String scoreToolbarRoundTitle(int current, int total);

  /// Primary action when entry is closed.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get scoreToolbarSave;

  /// Primary action naming how many rows save.
  ///
  /// In en, this message translates to:
  /// **'Save {count} {count, plural, =1{row} other{rows}}'**
  String scoreToolbarSaveRows(int count);

  /// Button that runs the Score check.
  ///
  /// In en, this message translates to:
  /// **'Score check'**
  String get scoreToolbarScoreCheck;

  /// Group menu item that toggles the keyboard path numbers.
  ///
  /// In en, this message translates to:
  /// **'Show keyboard order'**
  String get scoreToolbarShowFocusOrder;

  /// Action of the zero-height note.
  ///
  /// In en, this message translates to:
  /// **'Turn on No altitude recorded'**
  String get scoreTurnOnNoAltitude;

  /// Action of the over-flight suggestion note.
  ///
  /// In en, this message translates to:
  /// **'Turn on Over-flight > 1 min'**
  String get scoreTurnOnOverflight;

  /// Body of the dialog that unlocks a group, with the number of scores it covers.
  ///
  /// In en, this message translates to:
  /// **'{scores, plural, =1{Clears this group\'s own lock on its 1 score.} other{Clears this group\'s own lock on its {scores} scores.}} Scores locked on their own stay locked, and entry still depends on the round and the contest.'**
  String scoreUnlockBodyGroup(int scores);

  /// Body of the dialog that unlocks a round, with the numbers of groups and scores it covers.
  ///
  /// In en, this message translates to:
  /// **'Clears this round\'s lock on {groups, plural, =1{1 group} other{{groups} groups}} and {scores, plural, =1{1 score} other{{scores} scores}}. Groups and scores locked on their own stay locked, and entry still depends on the contest.'**
  String scoreUnlockBodyRound(int groups, int scores);

  /// Body of the dialog that unlocks one score.
  ///
  /// In en, this message translates to:
  /// **'Clears this score\'s own lock in round {round}, group {group}. Entry also depends on the group, the round and the contest: if one of them is locked or the contest is completed, entry stays closed.'**
  String scoreUnlockBodyScore(int round, String group);

  /// Confirm button of the dialog that unlocks.
  ///
  /// In en, this message translates to:
  /// **'Unlock'**
  String get scoreUnlockConfirm;

  /// Message after a group was unlocked.
  ///
  /// In en, this message translates to:
  /// **'Group unlocked.'**
  String get scoreUnlockDoneGroup;

  /// Message after a round was unlocked.
  ///
  /// In en, this message translates to:
  /// **'Round unlocked.'**
  String get scoreUnlockDoneRound;

  /// Message after a score was unlocked.
  ///
  /// In en, this message translates to:
  /// **'Score unlocked.'**
  String get scoreUnlockDoneScore;

  /// Group menu action and button that unlock the locked group in view.
  ///
  /// In en, this message translates to:
  /// **'Unlock group'**
  String get scoreUnlockMenuGroup;

  /// Group menu action and button that unlock the locked round in view.
  ///
  /// In en, this message translates to:
  /// **'Unlock round'**
  String get scoreUnlockMenuRound;

  /// Row menu action that unlocks one locked score.
  ///
  /// In en, this message translates to:
  /// **'Unlock score'**
  String get scoreUnlockMenuScore;

  /// Title of the dialog that unlocks a group.
  ///
  /// In en, this message translates to:
  /// **'Unlock group {group} of round {round}?'**
  String scoreUnlockTitleGroup(String group, int round);

  /// Title of the dialog that unlocks a round.
  ///
  /// In en, this message translates to:
  /// **'Unlock round {round}?'**
  String scoreUnlockTitleRound(int round);

  /// Title of the dialog that unlocks one score.
  ///
  /// In en, this message translates to:
  /// **'Unlock {pilot}\'s score?'**
  String scoreUnlockTitleScore(String pilot);

  /// Action word in the unsaved-edits dialog when closing the app.
  ///
  /// In en, this message translates to:
  /// **'close the app'**
  String get scoreUnsavedActionClose;

  /// Action word in the unsaved-edits dialog when leaving the group.
  ///
  /// In en, this message translates to:
  /// **'leave this group'**
  String get scoreUnsavedActionLeave;

  /// Body of the unsaved-edits dialog.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 row has scores that are not saved. Save them before you {action}?} other{{count} rows have scores that are not saved. Save them before you {action}?}}'**
  String scoreUnsavedBody(int count, String action);

  /// Title of the unsaved-edits dialog when closing the app.
  ///
  /// In en, this message translates to:
  /// **'Close RC Soar Score?'**
  String get scoreUnsavedCloseTitle;

  /// Dialog button that discards the unsaved rows.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get scoreUnsavedDiscard;

  /// Context strip chip counting rows with unsaved scores.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 unsaved row} other{{count} unsaved rows}}'**
  String scoreUnsavedRows(int count);

  /// Dialog button that stays on the group.
  ///
  /// In en, this message translates to:
  /// **'Stay'**
  String get scoreUnsavedStay;

  /// Title of the unsaved-edits dialog.
  ///
  /// In en, this message translates to:
  /// **'Unsaved scores'**
  String get scoreUnsavedTitle;

  /// Note after the zero was confirmed.
  ///
  /// In en, this message translates to:
  /// **'Zero confirmed. Save the row to record it.'**
  String get scoreZeroConfirmed;

  /// Note when the launch height is 0.
  ///
  /// In en, this message translates to:
  /// **'0 m is not a launch height. Saving it as No altitude recorded scores 0.'**
  String get scoreZeroHeight;

  /// Why time and landing cannot be entered while Launch limiter invalid is on.
  ///
  /// In en, this message translates to:
  /// **'Scores 0: launch limiter invalid'**
  String get scoreZeroLimiterInvalid;

  /// Why time and landing cannot be entered while Over 30 seconds late is on.
  ///
  /// In en, this message translates to:
  /// **'Scores 0: over 30 seconds late'**
  String get scoreZeroOverThirty;

  /// Under a pilot's status: a zero the contest director confirmed.
  ///
  /// In en, this message translates to:
  /// **'Scored 0 · confirmed'**
  String get scoreZeroStatusConfirmed;

  /// Under a pilot's status: a zero in the poker task.
  ///
  /// In en, this message translates to:
  /// **'Scored 0 · no credited time'**
  String get scoreZeroStatusCredited;

  /// Zero-confirmation note when the row scores 0.
  ///
  /// In en, this message translates to:
  /// **'Saving scores 0 for this pilot.'**
  String get scoreZeroWhy;

  /// Zero-confirmation note when the row is blank.
  ///
  /// In en, this message translates to:
  /// **'Nothing is entered. Saving records No flight, a zero.'**
  String get scoreZeroWhyBlank;

  /// Zero-confirmation note when landing points are selected and the flight time is blank.
  ///
  /// In en, this message translates to:
  /// **'Landing scores 0 without a flight time. Enter the time, or confirm the zero.'**
  String get scoreZeroWhyLandingNoTime;

  /// Zero-confirmation note when Late landing is checked and the flight time is blank.
  ///
  /// In en, this message translates to:
  /// **'Late landing scores 0 without a flight time. Enter the time, or confirm the zero.'**
  String get scoreZeroWhyLateNoTime;

  /// Why a zero must be confirmed: No landing bonus is on and no flight time was entered.
  ///
  /// In en, this message translates to:
  /// **'No landing bonus scores 0 without a flight time. Enter the time, or confirm the zero.'**
  String get scoreZeroWhyNoBonusNoTime;

  /// Option of the Scores become official setting: the contest accepts a flight group's submitted scores once every required score of the group is submitted.
  ///
  /// In en, this message translates to:
  /// **'At end of flight group'**
  String get scoresBecomeOfficialEndOfGroup;

  /// Explains the At end of flight group option.
  ///
  /// In en, this message translates to:
  /// **'When every score of a flight group has been submitted, the contest accepts them.'**
  String get scoresBecomeOfficialEndOfGroupHelp;

  /// Option of the Scores become official setting: the contest accepts a round's submitted scores once every required score of the round is submitted.
  ///
  /// In en, this message translates to:
  /// **'At end of round'**
  String get scoresBecomeOfficialEndOfRound;

  /// Explains the At end of round option.
  ///
  /// In en, this message translates to:
  /// **'When every score of a round has been submitted, the contest accepts them. This is the default for a new contest.'**
  String get scoresBecomeOfficialEndOfRoundHelp;

  /// Help text under the Scores become official setting.
  ///
  /// In en, this message translates to:
  /// **'Submitted scores are preliminary until they become official. This does not change when results are published.'**
  String get scoresBecomeOfficialHelp;

  /// Name of the contest setting that chooses when submitted scores become official: the wizard option, its summary line and the Configuration page row.
  ///
  /// In en, this message translates to:
  /// **'Scores become official'**
  String get scoresBecomeOfficialLabel;

  /// Option of the Scores become official setting: only the director makes scores official.
  ///
  /// In en, this message translates to:
  /// **'Manually'**
  String get scoresBecomeOfficialManual;

  /// Explains the Manually option.
  ///
  /// In en, this message translates to:
  /// **'Only you make scores official, one pilot or one group at a time.'**
  String get scoresBecomeOfficialManualHelp;

  /// Count in the scoring page's context strip: flights with a score entered (official or waiting for the director) out of the group's flights, then how many of them are official.
  ///
  /// In en, this message translates to:
  /// **'{entered} of {total} entered · {official} official'**
  String scoringEnteredOfficialCount(int entered, int total, int official);

  /// A search result that is already in the contest.
  ///
  /// In en, this message translates to:
  /// **'Already in this contest'**
  String get searchAlready;

  /// Tooltip for the clear-search button.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get searchClear;

  /// Shown when an explicit directory lookup failed.
  ///
  /// In en, this message translates to:
  /// **'The directory could not be searched. Try again.'**
  String get searchDirectoryFailed;

  /// A directory result's FAI number or national ID, in the subtitle, so pilots sharing an ID can be told apart.
  ///
  /// In en, this message translates to:
  /// **'ID {id}'**
  String searchDirectoryId(String id);

  /// Tooltip of the button that looks the typed text up in the pilot directory on purpose.
  ///
  /// In en, this message translates to:
  /// **'Look up in the directory by exact email, FAI number or national ID'**
  String get searchDirectoryLookup;

  /// Shown when an explicit directory lookup found nobody.
  ///
  /// In en, this message translates to:
  /// **'Nobody listed matches “{text}” exactly.'**
  String searchDirectoryNone(String text);

  /// Tooltip of the disabled directory lookup button while offline.
  ///
  /// In en, this message translates to:
  /// **'The directory can only be searched online'**
  String get searchDirectoryOffline;

  /// Shown when the server refused a directory lookup because the account asked too often.
  ///
  /// In en, this message translates to:
  /// **'Too many directory searches just now. Wait a few minutes and try again.'**
  String get searchDirectoryRateLimited;

  /// Header of the directory results of an explicit lookup.
  ///
  /// In en, this message translates to:
  /// **'Directory results for “{text}”'**
  String searchDirectoryResults(String text);

  /// Subtitle note on a directory result found by an FAI number or national ID that another listed pilot also holds (IDs are only unique within a country), so the director checks the name and place before adding.
  ///
  /// In en, this message translates to:
  /// **'Shares ID {id} with another pilot'**
  String searchDirectorySharedId(String id);

  /// A result's email status, in the subtitle.
  ///
  /// In en, this message translates to:
  /// **'Email: {status}'**
  String searchEmailPrefix(String status);

  /// Header of the search results from saved profiles.
  ///
  /// In en, this message translates to:
  /// **'Add from saved profiles'**
  String get searchHeaderProfiles;

  /// Header of the search results when remote is available.
  ///
  /// In en, this message translates to:
  /// **'Add from the directory and your profiles'**
  String get searchHeaderRemote;

  /// Hint in the participant search field.
  ///
  /// In en, this message translates to:
  /// **'Enter a name or email to search or filter'**
  String get searchHint;

  /// Shown while the director's profiles load.
  ///
  /// In en, this message translates to:
  /// **'Loading people…'**
  String get searchLoading;

  /// A search result with no club.
  ///
  /// In en, this message translates to:
  /// **'No club'**
  String get searchNoClub;

  /// Search source line when offline.
  ///
  /// In en, this message translates to:
  /// **'Offline: searching your profiles only'**
  String get searchOffline;

  /// Search source line when online with a remote directory.
  ///
  /// In en, this message translates to:
  /// **'Online: also finds listed pilots by exact email, FAI number or national ID'**
  String get searchOnline;

  /// Search source line when there is no remote directory.
  ///
  /// In en, this message translates to:
  /// **'Searching your participant profiles'**
  String get searchProfiles;

  /// A result found in the pilot directory.
  ///
  /// In en, this message translates to:
  /// **'Directory'**
  String get searchRemote;

  /// A result from the director's own profiles.
  ///
  /// In en, this message translates to:
  /// **'Your profiles'**
  String get searchYourProfiles;

  /// Help of the club column option.
  ///
  /// In en, this message translates to:
  /// **'Off by default. Hidden: its width goes to the writing cells.'**
  String get sheetClubHelp;

  /// Column readout when the columns continue onto more strips.
  ///
  /// In en, this message translates to:
  /// **'The columns need more than the {across} mm across this page: they continue on {more} more {more, plural, =1{page}other{pages}} for the same rows.'**
  String sheetColumnsContinue(int across, int more);

  /// Mark on a carried-on round or group.
  ///
  /// In en, this message translates to:
  /// **' (Continued)'**
  String get sheetContinued;

  /// Help when include retired pilots is on.
  ///
  /// In en, this message translates to:
  /// **'Retired pilots stay in every round, marked (R).'**
  String get sheetIncludeRetiredHelp;

  /// Help when pre-fill is off.
  ///
  /// In en, this message translates to:
  /// **'Prints the scores already entered, so the sheet can be checked against them.'**
  String get sheetPrefillOff;

  /// Help when pre-fill is on.
  ///
  /// In en, this message translates to:
  /// **'Prints the scores already entered. * marks values not yet official.'**
  String get sheetPrefillOn;

  /// Help when include retired pilots is off.
  ///
  /// In en, this message translates to:
  /// **'{count} retired {count, plural, =1{pilot is}other{pilots are}} left out of the rounds after they retired.'**
  String sheetRetiredLeftOut(int count);

  /// Accessible label of a blank sheet table.
  ///
  /// In en, this message translates to:
  /// **'{label}. Score cells are blank for officials to write in.'**
  String sheetTableBlank(String label);

  /// Accessible label of a sheet table with pre-filled scores.
  ///
  /// In en, this message translates to:
  /// **'{label}. Scores already entered are printed in the score cells; the other score cells are blank for officials to write in.'**
  String sheetTablePrefilled(String label);

  /// Target time of the discipline on a round row.
  ///
  /// In en, this message translates to:
  /// **'Target Time {time}'**
  String sheetTargetTime(String time);

  /// Label of the validated column option.
  ///
  /// In en, this message translates to:
  /// **'Validated'**
  String get sheetValidated;

  /// Help of the validated column option.
  ///
  /// In en, this message translates to:
  /// **'A blank spot for officials’ initials or notes.'**
  String get sheetValidatedHelp;

  /// Working time on a round row.
  ///
  /// In en, this message translates to:
  /// **'Working Time {time}'**
  String sheetWorkingTime(String time);

  /// Column readout when the columns fit one strip.
  ///
  /// In en, this message translates to:
  /// **'Writing cells {writing} mm of {across} mm across the page'**
  String sheetWritingCells(int writing, int across);

  /// Accessible name of the account picture.
  ///
  /// In en, this message translates to:
  /// **'Account menu'**
  String get shellAccountMenu;

  /// Tooltip of the account menu when working offline.
  ///
  /// In en, this message translates to:
  /// **'Settings and sign in'**
  String get shellAccountSettingsAndSignIn;

  /// Tooltip of the account menu while signed in.
  ///
  /// In en, this message translates to:
  /// **'Account: {name}'**
  String shellAccountTooltip(String name);

  /// Button on the rail while on a participant page.
  ///
  /// In en, this message translates to:
  /// **'Add participant'**
  String get shellAddParticipant;

  /// Administration is locked.
  ///
  /// In en, this message translates to:
  /// **'Locked'**
  String get shellAdminLocked;

  /// Administration is unlocked.
  ///
  /// In en, this message translates to:
  /// **'Unlocked'**
  String get shellAdminUnlocked;

  /// Tooltip of the rail button that narrows the navigation rail.
  ///
  /// In en, this message translates to:
  /// **'Collapse navigation'**
  String get shellCollapseNav;

  /// Stands in for the contest name in the header until it has loaded.
  ///
  /// In en, this message translates to:
  /// **'Contest'**
  String get shellContestFallback;

  /// Last breadcrumb and page title on the participant editor.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get shellCrumbEdit;

  /// Last breadcrumb and page title on a page that creates a participant or landing.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get shellCrumbNew;

  /// Last breadcrumb and page title of the New Contest wizard.
  ///
  /// In en, this message translates to:
  /// **'New contest'**
  String get shellCrumbNewContest;

  /// Breadcrumb of the Re-Flight Group Selection page.
  ///
  /// In en, this message translates to:
  /// **'Re-flight'**
  String get shellCrumbReFlight;

  /// Tooltip of the rail button that widens the navigation rail.
  ///
  /// In en, this message translates to:
  /// **'Expand navigation'**
  String get shellExpandNav;

  /// Breadcrumb and heading of the page that lists what the account's sync needs from the director.
  ///
  /// In en, this message translates to:
  /// **'Account sync'**
  String get shellNavAccountSync;

  /// Navigation rail destination, page title and breadcrumb: the contest's full activity list.
  ///
  /// In en, this message translates to:
  /// **'Activity'**
  String get shellNavActivity;

  /// Navigation rail destination, page title and breadcrumb: contest.
  ///
  /// In en, this message translates to:
  /// **'Configuration'**
  String get shellNavConfiguration;

  /// Navigation rail destination, page title and breadcrumb: main page.
  ///
  /// In en, this message translates to:
  /// **'Contests'**
  String get shellNavContests;

  /// Navigation rail destination, page title and breadcrumb: main page.
  ///
  /// In en, this message translates to:
  /// **'Landings'**
  String get shellNavLandings;

  /// Navigation rail destination, page title and breadcrumb: contest.
  ///
  /// In en, this message translates to:
  /// **'Matrix'**
  String get shellNavMatrix;

  /// Navigation rail destination, page title and breadcrumb: main page and contest.
  ///
  /// In en, this message translates to:
  /// **'Participants'**
  String get shellNavParticipants;

  /// Navigation rail destination, page title and breadcrumb: contest publication.
  ///
  /// In en, this message translates to:
  /// **'Publication'**
  String get shellNavPublication;

  /// Navigation rail destination, page title and breadcrumb: contest.
  ///
  /// In en, this message translates to:
  /// **'Reports'**
  String get shellNavReports;

  /// Navigation rail destination, page title and breadcrumb: main page.
  ///
  /// In en, this message translates to:
  /// **'Roles'**
  String get shellNavRoles;

  /// Navigation rail destination, page title and breadcrumb: contest.
  ///
  /// In en, this message translates to:
  /// **'Scoring'**
  String get shellNavScoring;

  /// Navigation rail destination, page title and breadcrumb: breadcrumb and title of the Settings page and the account menu item.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get shellNavSettings;

  /// Navigation rail destination, page title and breadcrumb: contest, native builds.
  ///
  /// In en, this message translates to:
  /// **'Sync'**
  String get shellNavSync;

  /// Navigation rail destination, page title and breadcrumb: contest.
  ///
  /// In en, this message translates to:
  /// **'Workspace'**
  String get shellNavWorkspace;

  /// Button on the rail while on the Landings page.
  ///
  /// In en, this message translates to:
  /// **'New landing'**
  String get shellNewLanding;

  /// Button on the rail while on the Roles page.
  ///
  /// In en, this message translates to:
  /// **'New role'**
  String get shellNewRole;

  /// Explains a page that is only a placeholder.
  ///
  /// In en, this message translates to:
  /// **'This page has not been built yet. Please check back soon.'**
  String get shellNotBuiltDetail;

  /// Round entry value when the contest is completed.
  ///
  /// In en, this message translates to:
  /// **'Finished'**
  String get shellRoundFinished;

  /// Round entry value with the group being scored, shown by its letter.
  ///
  /// In en, this message translates to:
  /// **'{round} of {total}, group {group}'**
  String shellRoundGroupValue(int round, int total, String group);

  /// Label of the round entry in the contest status panel.
  ///
  /// In en, this message translates to:
  /// **'Round'**
  String get shellRoundLabel;

  /// Round entry value when a drawn contest has no scores yet.
  ///
  /// In en, this message translates to:
  /// **'Not started'**
  String get shellRoundNotStarted;

  /// Accessible name of the round entry button.
  ///
  /// In en, this message translates to:
  /// **'{label}: {value}. Go to scoring'**
  String shellRoundSemantics(String label, String value);

  /// Round entry value: the round being scored out of the total.
  ///
  /// In en, this message translates to:
  /// **'{round} of {total}'**
  String shellRoundValue(int round, int total);

  /// Participant scoring is closed.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get shellScoringClosed;

  /// Participant scoring is open.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get shellScoringOpen;

  /// Account menu item that returns to the sign-in page.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get shellSignIn;

  /// Account menu item that ends the session.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get shellSignOut;

  /// Shown as the account name when the identity provider gives none.
  ///
  /// In en, this message translates to:
  /// **'Signed in'**
  String get shellSignedIn;

  /// Label of the administration lock state in the contest status panel.
  ///
  /// In en, this message translates to:
  /// **'Administration'**
  String get shellStatusAdministration;

  /// Label of the lifecycle state in the contest status panel.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get shellStatusLifecycle;

  /// Accessible name of the contest status panel.
  ///
  /// In en, this message translates to:
  /// **'Contest status'**
  String get shellStatusPanelLabel;

  /// Label of the participant scoring state in the contest status panel.
  ///
  /// In en, this message translates to:
  /// **'Participant scoring'**
  String get shellStatusScoring;

  /// Accessible name of a button in the contest status panel; target names the control it opens.
  ///
  /// In en, this message translates to:
  /// **'{label}: {value}. {target, select, lifecycle{Go to the status control} scoring{Go to the participant scoring control} administration{Go to the administration control} other{Go to the control}}'**
  String shellStatusSemantics(String label, String value, String target);

  /// Accessibility text added to a round cell marked with the dagger.
  ///
  /// In en, this message translates to:
  /// **'score as the claimant of a re-flight'**
  String get standingsClaimantSemantic;

  /// Pilot class column heading.
  ///
  /// In en, this message translates to:
  /// **'Class'**
  String get standingsColClass;

  /// Accessibility label of the flight detail column.
  ///
  /// In en, this message translates to:
  /// **'Line'**
  String get standingsColLineSemantic;

  /// Pilot number column heading.
  ///
  /// In en, this message translates to:
  /// **'No.'**
  String get standingsColNo;

  /// Accessibility label of the pilot number column.
  ///
  /// In en, this message translates to:
  /// **'Pilot number'**
  String get standingsColNoSemantic;

  /// Percentage column heading.
  ///
  /// In en, this message translates to:
  /// **'Pct'**
  String get standingsColPct;

  /// Accessibility label of the percentage column.
  ///
  /// In en, this message translates to:
  /// **'Percentage of winner'**
  String get standingsColPctSemantic;

  /// Penalty column heading.
  ///
  /// In en, this message translates to:
  /// **'Penalty'**
  String get standingsColPenalty;

  /// Pilot column heading.
  ///
  /// In en, this message translates to:
  /// **'Pilot'**
  String get standingsColPilot;

  /// Rank column heading.
  ///
  /// In en, this message translates to:
  /// **'Rank'**
  String get standingsColRank;

  /// Raw score column heading.
  ///
  /// In en, this message translates to:
  /// **'Raw'**
  String get standingsColRaw;

  /// Accessibility label of the raw score column.
  ///
  /// In en, this message translates to:
  /// **'Raw score'**
  String get standingsColRawSemantic;

  /// Team column heading.
  ///
  /// In en, this message translates to:
  /// **'Team'**
  String get standingsColTeam;

  /// Total column heading.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get standingsColTotal;

  /// Note that several rounds continue on a later page.
  ///
  /// In en, this message translates to:
  /// **'{text} continue on page {page}'**
  String standingsContinuePage(String text, int page);

  /// Note that one round continues on a later page.
  ///
  /// In en, this message translates to:
  /// **'{text} continues on page {page}'**
  String standingsContinuesPage(String text, int page);

  /// Heading of the standings detail group.
  ///
  /// In en, this message translates to:
  /// **'Detail'**
  String get standingsDetail;

  /// Flight-detail label for launch height.
  ///
  /// In en, this message translates to:
  /// **'Height'**
  String get standingsDetailHeight;

  /// Flight-detail label for landing points.
  ///
  /// In en, this message translates to:
  /// **'Landing'**
  String get standingsDetailLanding;

  /// Flight-detail label for time.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get standingsDetailTime;

  /// Accessibility label of a dropped round cell.
  ///
  /// In en, this message translates to:
  /// **'Dropped round, {score}'**
  String standingsDroppedLabel(String score);

  /// Heading of the standings round-range group.
  ///
  /// In en, this message translates to:
  /// **'Filter'**
  String get standingsFilter;

  /// Label of the flight details option.
  ///
  /// In en, this message translates to:
  /// **'Flight details'**
  String get standingsFlightDetails;

  /// Help for flight details in an F3J contest.
  ///
  /// In en, this message translates to:
  /// **'Adds flight time and landing points under each round score.'**
  String get standingsFlightDetailsF3J;

  /// Help for flight details in an F5J contest.
  ///
  /// In en, this message translates to:
  /// **'Adds flight time, landing points and launch height under each round score.'**
  String get standingsFlightDetailsF5J;

  /// Label of the from-round dropdown.
  ///
  /// In en, this message translates to:
  /// **'From round'**
  String get standingsFromRound;

  /// Accessibility text added to a round cell marked with the double dagger.
  ///
  /// In en, this message translates to:
  /// **'improved because the re-flight counted'**
  String get standingsImprovedSemantic;

  /// Indicator of the pilots and rounds a page holds.
  ///
  /// In en, this message translates to:
  /// **'Pilots {start} to {end} · {rounds}'**
  String standingsIndicator(int start, int end, String rounds);

  /// Suffix when the page also holds the penalty set.
  ///
  /// In en, this message translates to:
  /// **' + Penalty'**
  String get standingsIndicatorPenalty;

  /// Key line for the dagger on a round score the pilot received as the claimant of a re-flight.
  ///
  /// In en, this message translates to:
  /// **'† = score as the claimant of a re-flight'**
  String get standingsKeyClaimant;

  /// Key line for a dropped round.
  ///
  /// In en, this message translates to:
  /// **'* = dropped round (shaded)'**
  String get standingsKeyDropped;

  /// Key line for flight details without height.
  ///
  /// In en, this message translates to:
  /// **'Flight details: time m:ss, landing points; — = not recorded'**
  String get standingsKeyFlightDetails;

  /// Key line for flight details with height.
  ///
  /// In en, this message translates to:
  /// **'Flight details: time m:ss, landing points, launch height; — = not recorded'**
  String get standingsKeyFlightDetailsHeight;

  /// Heading of the key line under the standings table.
  ///
  /// In en, this message translates to:
  /// **'Key'**
  String get standingsKeyHeading;

  /// Key line for the double dagger on a round score of a pilot who did not claim the re-flight and whose round score improved because the re-flight score was higher.
  ///
  /// In en, this message translates to:
  /// **'‡ = score improved because the re-flight counted'**
  String get standingsKeyImproved;

  /// Key line for a no-score cell.
  ///
  /// In en, this message translates to:
  /// **'— = no score'**
  String get standingsKeyNoScore;

  /// Key line for a partly scored round.
  ///
  /// In en, this message translates to:
  /// **'R{round} partial: {partial}'**
  String standingsKeyPartial(int round, String partial);

  /// Key line for the percentage column.
  ///
  /// In en, this message translates to:
  /// **'Pct = total as % of the winner'**
  String get standingsKeyPct;

  /// Key line for the penalty column.
  ///
  /// In en, this message translates to:
  /// **'Penalty: deducted from the total, not dropped'**
  String get standingsKeyPenalty;

  /// Key line for the raw column.
  ///
  /// In en, this message translates to:
  /// **'Raw = total plus dropped rounds'**
  String get standingsKeyRaw;

  /// Key line for a round the pilot had retired by: it counts as 0 and no flight was expected.
  ///
  /// In en, this message translates to:
  /// **'R = retired: counts as 0, no flight expected'**
  String get standingsKeyRetired;

  /// Rounds text when the page holds no round set.
  ///
  /// In en, this message translates to:
  /// **'No rounds'**
  String get standingsKeyRoundsNone;

  /// Rounds text when the page holds only the penalty set.
  ///
  /// In en, this message translates to:
  /// **'Penalty'**
  String get standingsKeyRoundsPenalty;

  /// Rounds text for a range of rounds.
  ///
  /// In en, this message translates to:
  /// **'Rounds {from} to {to}'**
  String standingsKeyRoundsRange(int from, int to);

  /// Key line when pilots are tied.
  ///
  /// In en, this message translates to:
  /// **'Tied pilots share a rank'**
  String get standingsKeyTied;

  /// Message when no rounds can be shown.
  ///
  /// In en, this message translates to:
  /// **'No rounds can be shown yet.'**
  String get standingsNoRounds;

  /// Accessibility label of an unscored round cell.
  ///
  /// In en, this message translates to:
  /// **'no score'**
  String get standingsNoScore;

  /// Heading of the standings column group.
  ///
  /// In en, this message translates to:
  /// **'Options'**
  String get standingsOptions;

  /// Sub-line of the penalty column heading.
  ///
  /// In en, this message translates to:
  /// **'Deducted from total; not dropped'**
  String get standingsPenaltySub;

  /// Label of the percentage column option.
  ///
  /// In en, this message translates to:
  /// **'Percentage of total'**
  String get standingsPercentage;

  /// Help for the percentage column option.
  ///
  /// In en, this message translates to:
  /// **'Each total as a percentage of the winner’s'**
  String get standingsPercentageHelp;

  /// Label of the pilot class column option.
  ///
  /// In en, this message translates to:
  /// **'Pilot class'**
  String get standingsPilotClass;

  /// Label of the pilot number column option.
  ///
  /// In en, this message translates to:
  /// **'Pilot number'**
  String get standingsPilotNumber;

  /// Provisional help when some rounds are fully scored.
  ///
  /// In en, this message translates to:
  /// **'Only fully scored rounds (1 to {full}) are official.'**
  String standingsProvHelpFull(int full);

  /// Provisional help when no round is fully scored.
  ///
  /// In en, this message translates to:
  /// **'No round is fully scored yet.'**
  String get standingsProvHelpNoFull;

  /// Provisional help when no round is partly scored.
  ///
  /// In en, this message translates to:
  /// **'Shows rounds up to the last with any score.'**
  String get standingsProvHelpNone;

  /// Provisional help when a round is partly scored.
  ///
  /// In en, this message translates to:
  /// **'Round {partial} is partly scored. Shows rounds up to the last with any score.'**
  String standingsProvHelpPartial(int partial);

  /// Label of the provisional option.
  ///
  /// In en, this message translates to:
  /// **'Provisional'**
  String get standingsProvisional;

  /// Message explaining what the standings show.
  ///
  /// In en, this message translates to:
  /// **'Rank and total are the standings as of round {to}. Only rounds with scores are listed.'**
  String standingsRangeText(int to);

  /// Accessibility label of a pilot's rank cell.
  ///
  /// In en, this message translates to:
  /// **'Rank {place}'**
  String standingsRankCell(int place);

  /// Label of the raw score column option.
  ///
  /// In en, this message translates to:
  /// **'Raw score'**
  String get standingsRaw;

  /// Help for the raw score column option.
  ///
  /// In en, this message translates to:
  /// **'Total plus the dropped rounds. Not the score of each round.'**
  String get standingsRawHelp;

  /// Accessibility label added to a round score of a pilot who had retired by that round.
  ///
  /// In en, this message translates to:
  /// **'retired, counts as 0'**
  String get standingsRetiredSemantic;

  /// Screen-only chip beside a pilot with an open review.
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get standingsReviewChip;

  /// Accessibility label of the review chip.
  ///
  /// In en, this message translates to:
  /// **'Screen only. Review open.'**
  String get standingsReviewChipSemantic;

  /// Round column heading.
  ///
  /// In en, this message translates to:
  /// **'R{round}'**
  String standingsRoundColumn(int round);

  /// Round column heading for a partly scored round.
  ///
  /// In en, this message translates to:
  /// **'R{round} partial'**
  String standingsRoundColumnPartial(int round);

  /// Dropdown label of a fully scored round.
  ///
  /// In en, this message translates to:
  /// **'Round {round}'**
  String standingsRoundLabel(int round);

  /// Dropdown label of a partly scored round.
  ///
  /// In en, this message translates to:
  /// **'Round {round} (partly scored)'**
  String standingsRoundLabelPartial(int round);

  /// Accessibility label of a round column.
  ///
  /// In en, this message translates to:
  /// **'Round {round}'**
  String standingsRoundSemantic(int round);

  /// Cell label of the flight detail column.
  ///
  /// In en, this message translates to:
  /// **'Score'**
  String get standingsScoreCell;

  /// Reason naming further rounds with missing scores.
  ///
  /// In en, this message translates to:
  /// **'{count} more rounds are missing scores'**
  String standingsStatusMoreRounds(int count);

  /// Reason for scores not yet final.
  ///
  /// In en, this message translates to:
  /// **'some scores are not final yet.'**
  String get standingsStatusNotFinal;

  /// Action that opens the Scoring page.
  ///
  /// In en, this message translates to:
  /// **'Open Scoring'**
  String get standingsStatusOpenScoring;

  /// Hint to turn Provisional off.
  ///
  /// In en, this message translates to:
  /// **' Turn off Provisional to print rounds 1 to {round} as Official.'**
  String standingsStatusProvisionalHint(int round);

  /// Reason naming pilots with a score in review.
  ///
  /// In en, this message translates to:
  /// **'{count} {count, plural, =1{pilot has}other{pilots have}} a score in review'**
  String standingsStatusReview(int count);

  /// Reason naming a round with missing scores.
  ///
  /// In en, this message translates to:
  /// **'round {round} has {count} missing {count, plural, =1{score}other{scores}}'**
  String standingsStatusRoundMissing(int round, int count);

  /// Reason for stale results.
  ///
  /// In en, this message translates to:
  /// **'these results were calculated before the latest change to the scores, the configuration or the matrix.'**
  String get standingsStatusStale;

  /// Accessibility label of a standings table page.
  ///
  /// In en, this message translates to:
  /// **'Overall Results, page {page}'**
  String standingsTableSemantics(int page);

  /// Label of the team column option.
  ///
  /// In en, this message translates to:
  /// **'Team'**
  String get standingsTeam;

  /// Label of the to-round dropdown.
  ///
  /// In en, this message translates to:
  /// **'To round'**
  String get standingsToRound;

  /// Splash message on the first run, while the local database is created.
  ///
  /// In en, this message translates to:
  /// **'Initializing system...'**
  String get startupInitializing;

  /// Explains the startup screen switch on the Settings page.
  ///
  /// In en, this message translates to:
  /// **'Takes effect the next time the app starts.'**
  String get startupSplashDescription;

  /// Heading of the Settings card for the startup splash.
  ///
  /// In en, this message translates to:
  /// **'Startup screen'**
  String get startupSplashHeading;

  /// Shown under the startup screen switch when saving the choice fails.
  ///
  /// In en, this message translates to:
  /// **'The setting could not be saved. It stays as it was.'**
  String get startupSplashSaveFailed;

  /// Label of the switch that turns the startup splash on or off.
  ///
  /// In en, this message translates to:
  /// **'Show startup screen'**
  String get startupSplashSwitch;

  /// Splash message on a normal start.
  ///
  /// In en, this message translates to:
  /// **'Starting...'**
  String get startupStarting;

  /// Splash message after an app update, while the local database is upgraded.
  ///
  /// In en, this message translates to:
  /// **'Updating system...'**
  String get startupUpdating;

  /// Button that closes the storage detail dialog.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get storageDetailClose;

  /// Line of the storage detail dialog with why the last check failed.
  ///
  /// In en, this message translates to:
  /// **'Error: {error}'**
  String storageDetailError(String error);

  /// Line of the storage detail dialog with when the storage last answered.
  ///
  /// In en, this message translates to:
  /// **'Last observed: {time}'**
  String storageDetailLastObserved(String time);

  /// Explains the storage detail dialog.
  ///
  /// In en, this message translates to:
  /// **'Where this device keeps contests and scores. When it is unavailable, changes cannot be saved.'**
  String get storageDetailNote;

  /// Status line of the storage detail dialog.
  ///
  /// In en, this message translates to:
  /// **'Status: {status}'**
  String storageDetailStatus(String status);

  /// Name of the status bar indicator for the storage on this device, and title of its detail dialog.
  ///
  /// In en, this message translates to:
  /// **'Local storage'**
  String get storageIndicatorName;

  /// Tooltip and accessible text of the storage indicator.
  ///
  /// In en, this message translates to:
  /// **'{name}: {status}'**
  String storageIndicatorTooltip(String name, String status);

  /// Shown instead of a time when the storage has not answered yet.
  ///
  /// In en, this message translates to:
  /// **'Never'**
  String get storageNeverObserved;

  /// Button of the storage detail dialog that checks the storage again.
  ///
  /// In en, this message translates to:
  /// **'Retry now'**
  String get storageRetry;

  /// Local storage status: it can be read.
  ///
  /// In en, this message translates to:
  /// **'Available'**
  String get storageStatusAvailable;

  /// Local storage status: a check is running.
  ///
  /// In en, this message translates to:
  /// **'Checking'**
  String get storageStatusChecking;

  /// Local storage status: it could not be read.
  ///
  /// In en, this message translates to:
  /// **'Unavailable'**
  String get storageStatusUnavailable;

  /// Button that marks a submission conflict as reviewed.
  ///
  /// In en, this message translates to:
  /// **'Acknowledge'**
  String get submissionConflictAcknowledge;

  /// Tooltip of the Acknowledge button.
  ///
  /// In en, this message translates to:
  /// **'Mark as reviewed. The entry is kept in the record.'**
  String get submissionConflictAcknowledgeTooltip;

  /// Line of a submission conflict with the participant's kept value.
  ///
  /// In en, this message translates to:
  /// **'Entered by {name} · {time}: {values}'**
  String submissionConflictTheirs(String name, String time, String values);

  /// Line of a submission conflict when the service does not know who entered it.
  ///
  /// In en, this message translates to:
  /// **'Pilot or helper entry · {time}: {values}'**
  String submissionConflictTheirsUnknown(String time, String values);

  /// Heading of one entry of the submission conflicts card.
  ///
  /// In en, this message translates to:
  /// **'{pilot} · Round {round}, group {group}'**
  String submissionConflictWhere(String pilot, int round, String group);

  /// Line of a submission conflict with the value that stands.
  ///
  /// In en, this message translates to:
  /// **'Your score: {values}'**
  String submissionConflictYours(String values);

  /// Explanation under the title of the submission conflicts card.
  ///
  /// In en, this message translates to:
  /// **'A pilot or helper entered a different score for these flights than yours. Yours stands. Acknowledge each one once you have looked at it; it is kept in the record.'**
  String get submissionConflictsIntro;

  /// Message on the Scoring page when the submission conflicts could not be loaded.
  ///
  /// In en, this message translates to:
  /// **'The submission conflicts could not be read.'**
  String get submissionConflictsLoadFailed;

  /// Title of the Scoring page card that lists pilot entries the director's score won over.
  ///
  /// In en, this message translates to:
  /// **'Submission conflicts ({count})'**
  String submissionConflictsTitle(int count);

  /// Button to cancel editing in the conflict dialog.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get syncBack;

  /// Loading text in the sync details card.
  ///
  /// In en, this message translates to:
  /// **'Checking…'**
  String get syncChecking;

  /// Loading text in the conflicts card.
  ///
  /// In en, this message translates to:
  /// **'Loading…'**
  String get syncConflictsLoading;

  /// Empty state in the conflicts card.
  ///
  /// In en, this message translates to:
  /// **'None. Nothing is waiting for your decision.'**
  String get syncConflictsNone;

  /// Row label / card title for conflicts.
  ///
  /// In en, this message translates to:
  /// **'Conflicts to decide'**
  String get syncConflictsToDecide;

  /// Button to close the conflict dialog without deciding.
  ///
  /// In en, this message translates to:
  /// **'Decide later'**
  String get syncDecideLater;

  /// Snack bar when the post-decision sync failed.
  ///
  /// In en, this message translates to:
  /// **'Decision sent. The sync that follows failed ({problem}), so this screen updates after the next successful sync.'**
  String syncDecisionFailed(String problem);

  /// Snack bar after a successful conflict decision.
  ///
  /// In en, this message translates to:
  /// **'Decision saved.'**
  String get syncDecisionSaved;

  /// Button to edit a conflict payload.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get syncEdit;

  /// Button to keep the accepted version.
  ///
  /// In en, this message translates to:
  /// **'Keep accepted value'**
  String get syncKeepAccepted;

  /// Button to save an edited conflict payload.
  ///
  /// In en, this message translates to:
  /// **'Keep edited value'**
  String get syncKeepEdited;

  /// Row label: last synced time.
  ///
  /// In en, this message translates to:
  /// **'Last synced'**
  String get syncLastSynced;

  /// Notice for a local-only contest.
  ///
  /// In en, this message translates to:
  /// **'This contest is local only. It has no remote backup and does not sync until it is tied to an account.'**
  String get syncLocalOnlyText;

  /// Row value when never synced.
  ///
  /// In en, this message translates to:
  /// **'Not synced yet'**
  String get syncNotSyncedYet;

  /// Button label to trigger a sync.
  ///
  /// In en, this message translates to:
  /// **'Sync now'**
  String get syncNow;

  /// Row label: rejected changes.
  ///
  /// In en, this message translates to:
  /// **'Refused by the service'**
  String get syncRefusedByService;

  /// Button: dismiss one refused change so it no longer counts as needing attention.
  ///
  /// In en, this message translates to:
  /// **'Dismiss'**
  String get syncRefusedDismiss;

  /// Button: dismiss every open refused change.
  ///
  /// In en, this message translates to:
  /// **'Dismiss all'**
  String get syncRefusedDismissAll;

  /// When a refused change was dismissed.
  ///
  /// In en, this message translates to:
  /// **'Dismissed {time}'**
  String syncRefusedDismissedAt(String time);

  /// Title of the collapsed list of dismissed refused changes.
  ///
  /// In en, this message translates to:
  /// **'Dismissed ({count})'**
  String syncRefusedDismissedTitle(int count);

  /// Explains that final refusals are not counted.
  ///
  /// In en, this message translates to:
  /// **'The service will never accept these. They do not count as needing attention.'**
  String get syncRefusedFinalExplain;

  /// Heading of refused changes the service will never accept.
  ///
  /// In en, this message translates to:
  /// **'Cannot be fixed'**
  String get syncRefusedFinalHeading;

  /// Row label on the sync details card: refused changes that cannot be fixed.
  ///
  /// In en, this message translates to:
  /// **'Refused, cannot be fixed'**
  String get syncRefusedFinalRow;

  /// Loading text in the refused changes card.
  ///
  /// In en, this message translates to:
  /// **'Loading…'**
  String get syncRefusedLoading;

  /// Empty state in the refused changes card.
  ///
  /// In en, this message translates to:
  /// **'None. The service accepted every change it has answered.'**
  String get syncRefusedNone;

  /// Note on a refused change that a later accepted change made moot.
  ///
  /// In en, this message translates to:
  /// **'Replaced by a later accepted change'**
  String get syncRefusedReplaced;

  /// Name of a refused Mark official change on the sync page.
  ///
  /// In en, this message translates to:
  /// **'Mark official'**
  String get syncRefusedScorePromotion;

  /// Title of the refused changes card.
  ///
  /// In en, this message translates to:
  /// **'Changes the service refused'**
  String get syncRefusedTitle;

  /// Title of the conflict resolve dialog.
  ///
  /// In en, this message translates to:
  /// **'Resolve {entityType} conflict'**
  String syncResolveTitle(String entityType);

  /// Button to review a conflict.
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get syncReview;

  /// Screen reader label of the status bar sync entry.
  ///
  /// In en, this message translates to:
  /// **'Sync: {status}'**
  String syncSemanticsLabel(String status);

  /// Status bar sync entry before the engine has looked at the scope.
  ///
  /// In en, this message translates to:
  /// **'Checking…'**
  String get syncStatusChecking;

  /// Status bar sync entry when a conflict waits for a decision.
  ///
  /// In en, this message translates to:
  /// **'Sync conflicts'**
  String get syncStatusConflicts;

  /// Status bar sync entry when the last sync attempt failed.
  ///
  /// In en, this message translates to:
  /// **'Sync failed'**
  String get syncStatusFailed;

  /// Status bar sync entry for data with no account behind it.
  ///
  /// In en, this message translates to:
  /// **'Local only'**
  String get syncStatusLocalOnly;

  /// Status bar sync entry before the first sync.
  ///
  /// In en, this message translates to:
  /// **'Not synced yet'**
  String get syncStatusNotSynced;

  /// Status bar sync entry when changes made here wait to be sent.
  ///
  /// In en, this message translates to:
  /// **'Changes pending'**
  String get syncStatusPending;

  /// Status bar sync entry when the service refused changes.
  ///
  /// In en, this message translates to:
  /// **'Changes refused'**
  String get syncStatusRefused;

  /// Status bar sync entry when the last sync worked and nothing needs the director.
  ///
  /// In en, this message translates to:
  /// **'Sync successful'**
  String get syncStatusSuccessful;

  /// Status bar sync entry while a sync runs.
  ///
  /// In en, this message translates to:
  /// **'Syncing…'**
  String get syncStatusSyncing;

  /// Button label while syncing.
  ///
  /// In en, this message translates to:
  /// **'Syncing…'**
  String get syncSyncing;

  /// Title of the sync details card.
  ///
  /// In en, this message translates to:
  /// **'Sync'**
  String get syncTitle;

  /// Tooltip line of the status bar sync entry: what a click does.
  ///
  /// In en, this message translates to:
  /// **'Click to sync now'**
  String get syncTooltipAction;

  /// Tooltip line of the status bar sync entry: refused changes and conflicts.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 change needs your attention} other{{count} changes need your attention}}'**
  String syncTooltipAttention(int count);

  /// Tooltip line of the status bar sync entry: when the scope last synced.
  ///
  /// In en, this message translates to:
  /// **'Last synced {time}'**
  String syncTooltipLastSynced(String time);

  /// Tooltip line of the status bar sync entry for data with no account behind it.
  ///
  /// In en, this message translates to:
  /// **'This data is only on this device and is not backed up.'**
  String get syncTooltipLocalOnly;

  /// Tooltip line of the status bar sync entry: changes not yet sent.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 change waiting to be sent} other{{count} changes waiting to be sent}}'**
  String syncTooltipPending(int count);

  /// Tooltip line of the sync status: refused changes that cannot be fixed.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 refused change cannot be fixed} other{{count} refused changes cannot be fixed}}'**
  String syncTooltipRefusedFinal(int count);

  /// Always-shown warning in the sync details card.
  ///
  /// In en, this message translates to:
  /// **'Changes made after the last successful sync cannot be recovered if this installation is lost.'**
  String get syncUnrecoverableWarning;

  /// Button to keep the competing version.
  ///
  /// In en, this message translates to:
  /// **'Use competing change'**
  String get syncUseCompeting;

  /// Row on the sync page: queued changes the service cannot take until it is updated.
  ///
  /// In en, this message translates to:
  /// **'Waiting for a newer service'**
  String get syncWaitingForNewerService;

  /// Row label: pending changes.
  ///
  /// In en, this message translates to:
  /// **'Waiting to be sent'**
  String get syncWaitingToSend;

  /// Notice on the sync page when sync is unavailable.
  ///
  /// In en, this message translates to:
  /// **'Syncing is only used in the Windows app.'**
  String get syncWindowsOnly;

  /// Button on a round with a task; opens the task picker.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get taskChange;

  /// Screen reader label of the Change button.
  ///
  /// In en, this message translates to:
  /// **'Change task for round {round}'**
  String taskChangeLabel(int round);

  /// Button on a round without a task; opens the task picker.
  ///
  /// In en, this message translates to:
  /// **'Choose task'**
  String get taskChoose;

  /// Screen reader label of the Choose task button.
  ///
  /// In en, this message translates to:
  /// **'Choose task for round {round}'**
  String taskChooseLabel(int round);

  /// The most that each flight counts, after the working time: "10:00 · 4:00 each".
  ///
  /// In en, this message translates to:
  /// **'{time} each'**
  String taskEach(String time);

  /// Shown instead of the Change button when a round already has scores.
  ///
  /// In en, this message translates to:
  /// **'Fixed: this round has scores'**
  String get taskFixed;

  /// Warning on a round flown for Task M. A fly-off is the final between the best pilots.
  ///
  /// In en, this message translates to:
  /// **'The F3K rules define Task M for fly-offs. You can still use it.'**
  String get taskFlyOffWarning;

  /// Mark on Task M in the picker. A fly-off is the final between the best pilots.
  ///
  /// In en, this message translates to:
  /// **'For fly-offs'**
  String get taskForFlyOffs;

  /// Tooltip of the button that closes the description of the task of a round.
  ///
  /// In en, this message translates to:
  /// **'Hide what round {round} flies'**
  String taskHideDescription(int round);

  /// The number of launches of a task: "3 launches", or the choices: "3, 4 or 5 launches".
  ///
  /// In en, this message translates to:
  /// **'{launches} launches'**
  String taskLaunches(String launches);

  /// Joins the last two items of a list, such as round numbers: "5, 6 and 7". first may itself be a comma-separated list.
  ///
  /// In en, this message translates to:
  /// **'{first} and {last}'**
  String taskListAnd(String first, String last);

  /// Line above the list of new rounds, so that the director can avoid the same task twice in a row. {task} is a task such as "H: One, two, three, four".
  ///
  /// In en, this message translates to:
  /// **'Before these, round {round} flies {task}'**
  String taskListBefore(int round, String task);

  /// Shown under the title of the task list when it is complete.
  ///
  /// In en, this message translates to:
  /// **'Every round has a task'**
  String get taskListComplete;

  /// Hint above an empty task list. "Suggest tasks" is the button label.
  ///
  /// In en, this message translates to:
  /// **'Choose a task for each round, or let Suggest tasks fill them at random. Either way, you can change any round afterwards.'**
  String get taskListEmptyHint;

  /// Added after "Every round has a task": how many rounds have scores, so their task can no longer change.
  ///
  /// In en, this message translates to:
  /// **'{count} fixed'**
  String taskListFixedCount(int count);

  /// Joins the last two choices of a list, such as times: "10:00 or 7:00".
  ///
  /// In en, this message translates to:
  /// **'{first} or {last}'**
  String taskListOr(String first, String last);

  /// Heading of the task list when it shows only some rounds: the ones being added or redrawn. {first} and {last} are round numbers.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Task for round {first}} other{Tasks for rounds {first} to {last}}}'**
  String taskListRange(int count, int first, int last);

  /// Status line of the task list when it shows only some rounds and each of them has a task.
  ///
  /// In en, this message translates to:
  /// **'Every round here has a task'**
  String get taskListRangeComplete;

  /// How complete the task list is, under its title.
  ///
  /// In en, this message translates to:
  /// **'{done} of {rounds} rounds have a task · {missing} still needed'**
  String taskListStatus(int done, int rounds, int missing);

  /// F3K is a contest class for hand-launched gliders; each round is flown for a task. Title of the list that shows the task of each round.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Tasks · 1 round} other{Tasks · {count} rounds}}'**
  String taskListTitle(int count);

  /// Shown in a round that has no task.
  ///
  /// In en, this message translates to:
  /// **'No task yet'**
  String get taskMissing;

  /// Error on a round without a task, and link to it in the summary of errors.
  ///
  /// In en, this message translates to:
  /// **'Choose a task for round {round}'**
  String taskMissingError(int round);

  /// Under the title of the task picker.
  ///
  /// In en, this message translates to:
  /// **'Every group in round {round} flies this task. Choosing it doesn’t change who flies with whom.'**
  String taskPickerIntro(int round);

  /// Title of the dialog for choosing the task of a round.
  ///
  /// In en, this message translates to:
  /// **'Task for round {round}'**
  String taskPickerTitle(int round);

  /// What Suggest again will do. rounds is one number or a list such as "1, 2 and 4".
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Round {rounds} gets a new random task.} other{Rounds {rounds} get new random tasks.}}'**
  String taskReplaceBody(int count, String rounds);

  /// Button that closes the question without replacing tasks.
  ///
  /// In en, this message translates to:
  /// **'Keep my tasks'**
  String get taskReplaceCancel;

  /// Button that replaces the tasks with new random ones.
  ///
  /// In en, this message translates to:
  /// **'Replace tasks'**
  String get taskReplaceConfirm;

  /// Rounds that Suggest again leaves alone because they have scores.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Round {rounds} has scores and keeps its task.} other{Rounds {rounds} have scores and keep their tasks.}}'**
  String taskReplaceKeepsFixed(int count, String rounds);

  /// Rounds that Suggest again leaves alone because the director chose the fly-off task.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Round {rounds} keeps Task M.} other{Rounds {rounds} keep Task M.}}'**
  String taskReplaceKeepsFlyOff(int count, String rounds);

  /// Title of the question before Suggest again replaces tasks.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Replace 1 task?} other{Replace {count} tasks?}}'**
  String taskReplaceTitle(int count);

  /// Label of a row in the task list.
  ///
  /// In en, this message translates to:
  /// **'Round {round}'**
  String taskRound(int round);

  /// Warning on a round whose neighbouring rounds fly the same task. rounds is one number or a list such as "2 and 4".
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Same task as round {rounds}, next to this one} other{Same task as rounds {rounds}, next to this one}}'**
  String taskSameAs(int count, String rounds);

  /// Tooltip of the button that opens the description of the task of a round.
  ///
  /// In en, this message translates to:
  /// **'Show what round {round} flies'**
  String taskShowDescription(int round);

  /// Button that fills the empty rounds with random tasks.
  ///
  /// In en, this message translates to:
  /// **'Suggest tasks'**
  String get taskSuggest;

  /// Button that replaces the tasks of the rounds with new random ones, after asking.
  ///
  /// In en, this message translates to:
  /// **'Suggest again'**
  String get taskSuggestAgain;

  /// Announced to screen readers after Suggest tasks filled rounds.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 task suggested. You can change any round.} other{{count} tasks suggested. You can change any round.}}'**
  String taskSuggested(int count);

  /// Title of a warning about the task list.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Only 1 different task in {rounds} rounds} other{Only {count} different tasks in {rounds} rounds}}'**
  String taskTooFewDifferent(int count, int rounds);

  /// Body of the warning about too few different tasks. A preliminary contest is one that comes before a fly-off.
  ///
  /// In en, this message translates to:
  /// **'The F3K rules ask for at least five different tasks in a preliminary contest. You can still continue, for example for a club contest.'**
  String get taskTooFewDifferentBody;

  /// Title of a warning about the number of rounds of an F3K contest.
  ///
  /// In en, this message translates to:
  /// **'Fewer than 5 rounds'**
  String get taskTooFewRounds;

  /// Body of the warning about too few rounds. A fly-off is the final between the best pilots.
  ///
  /// In en, this message translates to:
  /// **'An F3K preliminary contest should have 5 or more rounds. A fly-off can have fewer. You can still continue.'**
  String get taskTooFewRoundsBody;

  /// The most that the flight counts, after the working time: "10:00 · up to 9:59".
  ///
  /// In en, this message translates to:
  /// **'up to {time}'**
  String taskUpTo(String time);

  /// Button that sets the chosen task for the round.
  ///
  /// In en, this message translates to:
  /// **'Use this task'**
  String get taskUse;

  /// Mark on a task in the picker that other rounds already fly.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Used in round {rounds}} other{Used in rounds {rounds}}}'**
  String taskUsedIn(int count, String rounds);

  /// Label of the choices of a task that has variants, such as a working time of 10:00 or 7:00.
  ///
  /// In en, this message translates to:
  /// **'Variant'**
  String get taskVariant;

  /// The period in which a group may fly, such as "Working time 10:00" or "Working time 10:00 or 7:00".
  ///
  /// In en, this message translates to:
  /// **'Working time {time}'**
  String taskWorkingTime(String time);

  /// Note when a typed team matches an existing one only by case.
  ///
  /// In en, this message translates to:
  /// **' · existing team, case ignored'**
  String get teamCaseIgnored;

  /// Subtitle under the no-team choice.
  ///
  /// In en, this message translates to:
  /// **'Clear the name. The pilot stays unassigned.'**
  String get teamClearSubtitle;

  /// How many people are on a team, in the team picker.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 participant} other{{count} participants}}'**
  String teamCount(int count);

  /// Picker choice for a new team.
  ///
  /// In en, this message translates to:
  /// **'Create team “{name}”'**
  String teamCreate(String name);

  /// Subtitle under the create-team choice.
  ///
  /// In en, this message translates to:
  /// **'New team'**
  String get teamNew;

  /// Hint in an empty team cell.
  ///
  /// In en, this message translates to:
  /// **'Unassigned'**
  String get teamUnassigned;

  /// Text size choice that keeps the app's own sizes.
  ///
  /// In en, this message translates to:
  /// **'Default'**
  String get textSizeDefault;

  /// Explains the Text size card on the Settings page.
  ///
  /// In en, this message translates to:
  /// **'Make text larger on this device. This is saved for your account and is not shared with other devices. Your device\'s own text size setting still applies on top.'**
  String get textSizeDescription;

  /// Text size choice for the largest text.
  ///
  /// In en, this message translates to:
  /// **'Extra large'**
  String get textSizeExtraLarge;

  /// Heading of the Settings card that picks how large text is.
  ///
  /// In en, this message translates to:
  /// **'Text size'**
  String get textSizeHeading;

  /// Text size choice for somewhat larger text.
  ///
  /// In en, this message translates to:
  /// **'Large'**
  String get textSizeLarge;

  /// A line of sample text on the Text size card, shown at the chosen size.
  ///
  /// In en, this message translates to:
  /// **'Sample: Round 3, Group B, Pilot 12'**
  String get textSizePreview;

  /// Snackbar shown when the chosen text size could not be stored on the device.
  ///
  /// In en, this message translates to:
  /// **'The text size could not be saved. It applies until you close the app.'**
  String get textSizeSaveFailed;

  /// Theme choice for the dark look.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// Theme choice for the light look.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// Snackbar shown when the chosen theme could not be stored on the device.
  ///
  /// In en, this message translates to:
  /// **'The theme could not be saved. It applies until you close the app.'**
  String get themeSaveFailed;

  /// Theme choice that follows the device's light or dark setting.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// Explains the Time zone card on the Settings page.
  ///
  /// In en, this message translates to:
  /// **'Times shown to you in the app, such as when something was last saved or synced, use this time zone. Times pilots see always use the contest\'s own time zone. This follows your account.'**
  String get timeZoneDescription;

  /// Button that clears the preferred time zone so the device decides.
  ///
  /// In en, this message translates to:
  /// **'Use this device\'s time zone'**
  String get timeZoneDeviceButton;

  /// Shown on the Time zone card when no preferred zone is set.
  ///
  /// In en, this message translates to:
  /// **'Following this device.'**
  String get timeZoneFollowsDevice;

  /// Heading of the Settings card that sets the preferred time zone.
  ///
  /// In en, this message translates to:
  /// **'Time zone'**
  String get timeZoneHeading;

  /// Snackbar shown when the preferred time zone could not be stored.
  ///
  /// In en, this message translates to:
  /// **'The time zone could not be saved. It applies until you close the app.'**
  String get timeZoneSaveFailed;

  /// Body of the unsynced-changes warning.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 change has} other{{count} changes have}} not been sent to the service. If you continue, {count, plural, =1{it} other{they}} cannot be recovered.'**
  String unsyncedWarningBody(int count);

  /// Button of the unsynced-changes warning that stops the action.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get unsyncedWarningCancel;

  /// Button of the unsynced-changes warning that goes on with the action.
  ///
  /// In en, this message translates to:
  /// **'Continue anyway'**
  String get unsyncedWarningContinue;

  /// Title of the warning shown before an action that would lose changes that have not reached the service.
  ///
  /// In en, this message translates to:
  /// **'Changes have not synced'**
  String get unsyncedWarningTitle;

  /// Not-found action when the report was opened in a new tab.
  ///
  /// In en, this message translates to:
  /// **'Back to Contests'**
  String get viewerBackToContests;

  /// Viewer app bar back button when the report was opened in place.
  ///
  /// In en, this message translates to:
  /// **'Back to Reports'**
  String get viewerBackToReports;

  /// Viewer label while a report builds its pages.
  ///
  /// In en, this message translates to:
  /// **'Building pages…'**
  String get viewerBuildingPages;

  /// Action on the empty-filters state that clears the filters.
  ///
  /// In en, this message translates to:
  /// **'Reset filters'**
  String get viewerClearFilters;

  /// Viewer app bar close button on web when the report was opened in place. Closes the tab or navigates to Reports.
  ///
  /// In en, this message translates to:
  /// **'Close report'**
  String get viewerCloseReport;

  /// Action that copies the link to this report.
  ///
  /// In en, this message translates to:
  /// **'Copy link'**
  String get viewerCopyLink;

  /// Lead of the crowded-sheet notice banner.
  ///
  /// In en, this message translates to:
  /// **'Crowded.'**
  String get viewerCrowdedLead;

  /// Lead of the data-failure banner.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t load the scores for these rounds.'**
  String get viewerDataLoadFailedLead;

  /// Text of the data-failure banner.
  ///
  /// In en, this message translates to:
  /// **'The sheet still shows the last rounds that loaded.'**
  String get viewerDataLoadFailedText;

  /// Body of the viewer data-unavailable state.
  ///
  /// In en, this message translates to:
  /// **'They couldn’t be loaded from this device or the server. Your filters are kept.'**
  String get viewerDataUnavailableBody;

  /// Title of the viewer data-unavailable state.
  ///
  /// In en, this message translates to:
  /// **'Can’t read the scores for this report'**
  String get viewerDataUnavailableTitle;

  /// Button that closes the filter bottom sheet.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get viewerDone;

  /// Heading of the filters and options panel and bottom sheet.
  ///
  /// In en, this message translates to:
  /// **'Filter and options'**
  String get viewerFilterOptions;

  /// Compact viewer toolbar button that opens the filters.
  ///
  /// In en, this message translates to:
  /// **'Filters'**
  String get viewerFiltersButton;

  /// Compact toolbar button label with the active filters.
  ///
  /// In en, this message translates to:
  /// **'Filters · {summary}'**
  String viewerFiltersSummary(String summary);

  /// Footer line of a printed page naming when it was produced.
  ///
  /// In en, this message translates to:
  /// **'Generated {time}'**
  String viewerGenerated(String time);

  /// Subtitle of the print preview switch.
  ///
  /// In en, this message translates to:
  /// **'Hide screen-only marks and page-break labels'**
  String get viewerHideScreenMarks;

  /// Default label of the viewer loading state.
  ///
  /// In en, this message translates to:
  /// **'Loading contest data…'**
  String get viewerLoadingLabel;

  /// Page indicator when there are no pages.
  ///
  /// In en, this message translates to:
  /// **'No pages'**
  String get viewerNoPages;

  /// Body of the viewer not-found state.
  ///
  /// In en, this message translates to:
  /// **'It may have been deleted, or the link points to a contest you no longer have access to. There is nothing to print.'**
  String get viewerNotFoundBody;

  /// Title of the viewer not-found state.
  ///
  /// In en, this message translates to:
  /// **'This contest can’t be found'**
  String get viewerNotFoundTitle;

  /// Legend and setup text when there is nothing to print.
  ///
  /// In en, this message translates to:
  /// **'Nothing to print'**
  String get viewerNothingToPrint;

  /// Subtitle of a data report that has nothing to show yet.
  ///
  /// In en, this message translates to:
  /// **'Nothing to show'**
  String get viewerNothingToShow;

  /// Text of the official status banner.
  ///
  /// In en, this message translates to:
  /// **'Every score is official, no reviews are open, and the standings are current. Printed pages carry no stamp.'**
  String get viewerOfficialDefault;

  /// Lead of the official status banner.
  ///
  /// In en, this message translates to:
  /// **'Official.'**
  String get viewerOfficialLead;

  /// Lead of the offline banner above the sheet.
  ///
  /// In en, this message translates to:
  /// **'Offline.'**
  String get viewerOffline;

  /// Offline banner text when no changes are pending.
  ///
  /// In en, this message translates to:
  /// **'Produced from data on this device.'**
  String get viewerOfflineLocalOnly;

  /// Offline banner text when changes are still pending.
  ///
  /// In en, this message translates to:
  /// **'Produced from data on this device. {count} {change} not yet synced.'**
  String viewerOfflinePending(int count, String change);

  /// Offline banner action that opens the sync page.
  ///
  /// In en, this message translates to:
  /// **'Open Sync'**
  String get viewerOpenSync;

  /// Label of the page orientation segments.
  ///
  /// In en, this message translates to:
  /// **'Orientation'**
  String get viewerOrientation;

  /// Help line under the orientation segments.
  ///
  /// In en, this message translates to:
  /// **'This report’s default is {orientation}.'**
  String viewerOrientationDefault(String orientation);

  /// Lead of the out-of-date sheet banner.
  ///
  /// In en, this message translates to:
  /// **'Out of date.'**
  String get viewerOutdatedLead;

  /// Text of the out-of-date sheet banner.
  ///
  /// In en, this message translates to:
  /// **'Scores, the matrix or the configuration changed after this report was produced. The sheet hasn’t changed.'**
  String get viewerOutdatedText;

  /// Tooltip of the viewer app bar overflow button.
  ///
  /// In en, this message translates to:
  /// **'Page setup and more'**
  String get viewerOverflowTooltip;

  /// Label of the on-screen page break separator.
  ///
  /// In en, this message translates to:
  /// **'Page break · Page {page}'**
  String viewerPageBreak(int page);

  /// Heading of the viewer's Page control group.
  ///
  /// In en, this message translates to:
  /// **'Page'**
  String get viewerPageGroup;

  /// Page indicator of the toolbar.
  ///
  /// In en, this message translates to:
  /// **'Page {page} of {count}'**
  String viewerPageIndicator(int page, int count);

  /// Page number in the sheet footer.
  ///
  /// In en, this message translates to:
  /// **'Page {page} of {count}'**
  String viewerPageOf(int page, int count);

  /// Viewer app bar menu entry that opens the page setup.
  ///
  /// In en, this message translates to:
  /// **'Page setup…'**
  String get viewerPageSetup;

  /// Window title of the viewer for a named contest.
  ///
  /// In en, this message translates to:
  /// **'{title} — {name}'**
  String viewerPageWindow(String title, String name);

  /// Label of the pages-to-print field.
  ///
  /// In en, this message translates to:
  /// **'Pages to print'**
  String get viewerPagesToPrint;

  /// Helper shown when every page will print.
  ///
  /// In en, this message translates to:
  /// **'All {count} {word}. Type 1 or 2-4 to print only some.'**
  String viewerPagesToPrintAll(int count, String word);

  /// Hint of the pages-to-print field when it is blank.
  ///
  /// In en, this message translates to:
  /// **'All {count}'**
  String viewerPagesToPrintHint(int count);

  /// Helper shown when a subset of pages will print.
  ///
  /// In en, this message translates to:
  /// **'{count} of {total} {word} will print.'**
  String viewerPagesToPrintSome(int count, int total, String word);

  /// Subtitle under the panel heading.
  ///
  /// In en, this message translates to:
  /// **'Changes update the sheet straight away.'**
  String get viewerPanelSubtitle;

  /// Separator between items in the collapsed panel summary.
  ///
  /// In en, this message translates to:
  /// **' · '**
  String get viewerPanelSummarySeparator;

  /// Label of the paper size segments.
  ///
  /// In en, this message translates to:
  /// **'Paper'**
  String get viewerPaper;

  /// Lead when neither printing nor saving a PDF is available.
  ///
  /// In en, this message translates to:
  /// **'This browser can’t print or save PDFs.'**
  String get viewerPdfUnavailableLead;

  /// Text when neither printing nor saving a PDF is available.
  ///
  /// In en, this message translates to:
  /// **'Copy the link and open it on a browser that can print.'**
  String get viewerPdfUnavailableText;

  /// Text of the preliminary status banner.
  ///
  /// In en, this message translates to:
  /// **'Some scores are not final.'**
  String get viewerPreliminaryDefault;

  /// Lead of the preliminary status banner.
  ///
  /// In en, this message translates to:
  /// **'Preliminary:'**
  String get viewerPreliminaryLead;

  /// Viewer app bar primary button that prints the sheet.
  ///
  /// In en, this message translates to:
  /// **'Print'**
  String get viewerPrint;

  /// Legend of a wide window.
  ///
  /// In en, this message translates to:
  /// **'The white pages print exactly as shown. Everything around them is screen only.'**
  String get viewerPrintAsShown;

  /// Legend of a compact window.
  ///
  /// In en, this message translates to:
  /// **'White pages print as shown'**
  String get viewerPrintAsShownCompact;

  /// Lead of the print-failure banner.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t print.'**
  String get viewerPrintFailedLead;

  /// Text of the print-failure banner.
  ///
  /// In en, this message translates to:
  /// **'The system reported a printer error. Your filters and options are unchanged.'**
  String get viewerPrintFailedText;

  /// Viewer app bar menu entry and panel switch that hide screen-only marks.
  ///
  /// In en, this message translates to:
  /// **'Print preview'**
  String get viewerPrintPreview;

  /// Legend when print preview is on.
  ///
  /// In en, this message translates to:
  /// **'Print preview: the white pages are exactly what prints.'**
  String get viewerPrintPreviewLegend;

  /// Print job title for a named contest.
  ///
  /// In en, this message translates to:
  /// **'{title} – {name}'**
  String viewerPrintTitle(String title, String name);

  /// Lead when printing is unavailable but saving a PDF is.
  ///
  /// In en, this message translates to:
  /// **'Printing isn’t available here.'**
  String get viewerPrintingUnavailableLead;

  /// Text when printing is unavailable but saving a PDF is.
  ///
  /// In en, this message translates to:
  /// **'Save as PDF, then print or email the file from another device.'**
  String get viewerPrintingUnavailableText;

  /// Action on the out-of-date sheet banner.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get viewerRefresh;

  /// Accessibility label of the report sheet area.
  ///
  /// In en, this message translates to:
  /// **'Report pages'**
  String get viewerReportPages;

  /// App bar title of the viewer.
  ///
  /// In en, this message translates to:
  /// **'Report'**
  String get viewerReportWord;

  /// Viewer app bar menu entry that clears filters and options.
  ///
  /// In en, this message translates to:
  /// **'Reset filters and options'**
  String get viewerResetFilters;

  /// Accessibility label of the result stamp.
  ///
  /// In en, this message translates to:
  /// **'{text} result'**
  String viewerResultStampSemantics(String text);

  /// Viewer app bar button that downloads the sheet as a PDF.
  ///
  /// In en, this message translates to:
  /// **'Save as PDF'**
  String get viewerSaveAsPdf;

  /// Setup text when printing is unavailable.
  ///
  /// In en, this message translates to:
  /// **'Printing unavailable'**
  String get viewerSetupPrintingUnavailable;

  /// Setup text showing paper, orientation and page count.
  ///
  /// In en, this message translates to:
  /// **'{setup} · {count} {word}'**
  String viewerSetupSummary(String setup, int count, String word);

  /// Accessibility label of a printed sheet page.
  ///
  /// In en, this message translates to:
  /// **'{reportName}, page {page} of {count}'**
  String viewerSheetPageLabel(String reportName, int page, int count);

  /// Keyboard shortcut shown beside the print menu entry.
  ///
  /// In en, this message translates to:
  /// **'Ctrl+P'**
  String get viewerShortcutPrint;

  /// Second line of the preliminary result stamp.
  ///
  /// In en, this message translates to:
  /// **'Not final · scores incomplete'**
  String get viewerStampNotFinal;

  /// Official stamp word in the sheet footer.
  ///
  /// In en, this message translates to:
  /// **'OFFICIAL'**
  String get viewerStatusOfficial;

  /// Preliminary stamp word on the page and in the footer.
  ///
  /// In en, this message translates to:
  /// **'PRELIMINARY'**
  String get viewerStatusPreliminary;

  /// Action label on the viewer error states.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get viewerTryAgain;

  /// Body of the viewer unavailable state.
  ///
  /// In en, this message translates to:
  /// **'The scores for this report couldn’t be loaded from this device or the server. Your filters are kept.'**
  String get viewerUnavailableBody;

  /// Title of the viewer unavailable state.
  ///
  /// In en, this message translates to:
  /// **'Can’t read the contest data'**
  String get viewerUnavailableTitle;

  /// Body when the route's report is unknown.
  ///
  /// In en, this message translates to:
  /// **'The link doesn’t match one of the contest’s reports. There is nothing to print.'**
  String get viewerUnknownReportBody;

  /// Title when the route's report is unknown.
  ///
  /// In en, this message translates to:
  /// **'This report doesn’t exist'**
  String get viewerUnknownReportTitle;

  /// Accessibility label of the viewer zoom controls.
  ///
  /// In en, this message translates to:
  /// **'Zoom'**
  String get viewerZoom;

  /// Zoom toggle label while fitting the width.
  ///
  /// In en, this message translates to:
  /// **'Fit · {percent}'**
  String viewerZoomFitPrefix(String percent);

  /// Accessibility label of the zoom toggle while fitting the width.
  ///
  /// In en, this message translates to:
  /// **'Zoom: fit width. Switch to 100 percent.'**
  String get viewerZoomFitSwitchTo;

  /// Accessibility label of the zoom toggle at a fixed zoom.
  ///
  /// In en, this message translates to:
  /// **'Zoom {percent}. Switch to fit width.'**
  String viewerZoomFixedSwitchTo(String percent);

  /// Tooltip of the zoom in button.
  ///
  /// In en, this message translates to:
  /// **'Zoom in'**
  String get viewerZoomIn;

  /// Tooltip of the zoom out button.
  ///
  /// In en, this message translates to:
  /// **'Zoom out'**
  String get viewerZoomOut;

  /// Label of the checkbox that must be ticked to continue past the welcome message.
  ///
  /// In en, this message translates to:
  /// **'I understand that there is no warranty and that the developers are not responsible for contest issues.'**
  String get welcomeNoticeAcknowledge;

  /// Button that closes the welcome message once the checkbox is ticked.
  ///
  /// In en, this message translates to:
  /// **'Get started'**
  String get welcomeNoticeContinue;

  /// Welcome message: no warranty and no responsibility for contest issues.
  ///
  /// In en, this message translates to:
  /// **'RC Soar Score is provided as is, without warranty of any kind. The developers cannot be held responsible for any issues with a contest, including lost data or incorrect scores.'**
  String get welcomeNoticeDisclaimer;

  /// Welcome message: the app is new and feedback is wanted.
  ///
  /// In en, this message translates to:
  /// **'Thank you for trying RC Soar Score. The application is still very new, and your feedback is appreciated: please let us know what works well and what does not.'**
  String get welcomeNoticeIntro;

  /// Heading of the welcome message shown when the app opens.
  ///
  /// In en, this message translates to:
  /// **'Welcome to RC Soar Score'**
  String get welcomeNoticeTitle;

  /// Window or browser tab title while a contest is selected; app is the application name.
  ///
  /// In en, this message translates to:
  /// **'{app}: {contest}'**
  String windowTitleContest(String app, String contest);

  /// Button to add a participant.
  ///
  /// In en, this message translates to:
  /// **'Add participant'**
  String get wizardAddParticipant;

  /// Title in the add-participant dialog.
  ///
  /// In en, this message translates to:
  /// **'Add participant'**
  String get wizardAddParticipantTitle;

  /// Reason when too few scoring pilots.
  ///
  /// In en, this message translates to:
  /// **'add at least 2 scoring pilots.'**
  String get wizardAddScoringPilots;

  /// Message after adding a pilot.
  ///
  /// In en, this message translates to:
  /// **'{name} is added as Pilot.'**
  String wizardAddedAsPilot(String name);

  /// Short message after adding a pilot.
  ///
  /// In en, this message translates to:
  /// **'{name} added as Pilot.'**
  String wizardAddedAsPilotShort(String name);

  /// Section title after create.
  ///
  /// In en, this message translates to:
  /// **'After you create'**
  String get wizardAfterCreate;

  /// After-create note about the create and draw button.
  ///
  /// In en, this message translates to:
  /// **'Create contest and draw matrix also draws the flight matrix, then opens the workspace.'**
  String get wizardAfterCreateDraw;

  /// After-create note about the plain create button.
  ///
  /// In en, this message translates to:
  /// **'Create contest opens the contest configuration page.'**
  String get wizardAfterCreatePage;

  /// After-create note.
  ///
  /// In en, this message translates to:
  /// **'It stays unpublished and private until you publish it.'**
  String get wizardAfterCreatePrivate;

  /// After-create note.
  ///
  /// In en, this message translates to:
  /// **'Review {discipline} discipline overrides and the remaining settings there.'**
  String wizardAfterCreateReview(String discipline);

  /// Checkbox label in the choose-pilots dialog.
  ///
  /// In en, this message translates to:
  /// **'All pilots'**
  String get wizardAllPilots;

  /// Summary value.
  ///
  /// In en, this message translates to:
  /// **'Allowed'**
  String get wizardAllowed;

  /// Message when adding a duplicate.
  ///
  /// In en, this message translates to:
  /// **'{name} is already in the contest.'**
  String wizardAlreadyInContest(String name);

  /// Suffix for extra pilots.
  ///
  /// In en, this message translates to:
  /// **' and {count} more'**
  String wizardAndMore(int count);

  /// Summary value.
  ///
  /// In en, this message translates to:
  /// **'Avoided'**
  String get wizardAvoided;

  /// Back button in the wizard footer.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get wizardBack;

  /// Setting label for back-to-back.
  ///
  /// In en, this message translates to:
  /// **'Allow back-to-back flights'**
  String get wizardBackToBack;

  /// Description for back-to-back.
  ///
  /// In en, this message translates to:
  /// **'A pilot may fly the last group of one round and the first group of the next.'**
  String get wizardBackToBackDesc;

  /// Warning title for back-to-back off.
  ///
  /// In en, this message translates to:
  /// **'Draw fairness decreases'**
  String get wizardBackToBackFairness;

  /// Warning body for back-to-back off.
  ///
  /// In en, this message translates to:
  /// **'Keeping pilots out of consecutive flights limits how the draw can mix pilots, so some match-ups repeat more often.'**
  String get wizardBackToBackFairnessBody;

  /// Error title when too few groups.
  ///
  /// In en, this message translates to:
  /// **'This contest is too small for the constraint'**
  String get wizardBackToBackTooSmall;

  /// Error body when too few groups.
  ///
  /// In en, this message translates to:
  /// **'With {groups} group{plural}, a pilot in the last group of one round would also fly in the first group of the next. Use at least 3 groups or allow back-to-back flights.'**
  String wizardBackToBackTooSmallBody(int groups, String plural);

  /// Tooltip for clearing the selection.
  ///
  /// In en, this message translates to:
  /// **'Clear selection'**
  String get wizardBulkClear;

  /// Semantics label for the bulk edit bar.
  ///
  /// In en, this message translates to:
  /// **'Bulk edit selected participants'**
  String get wizardBulkEditLabel;

  /// Button to remove selected rows.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get wizardBulkRemove;

  /// Menu label for setting class.
  ///
  /// In en, this message translates to:
  /// **'Set class'**
  String get wizardBulkSetClass;

  /// Menu title for setting class.
  ///
  /// In en, this message translates to:
  /// **'Set class for {count}'**
  String wizardBulkSetClassTitle(int count);

  /// Menu label for setting role.
  ///
  /// In en, this message translates to:
  /// **'Set role'**
  String get wizardBulkSetRole;

  /// Menu title for setting role.
  ///
  /// In en, this message translates to:
  /// **'Set role for {count}'**
  String wizardBulkSetRoleTitle(int count);

  /// Menu label for setting team.
  ///
  /// In en, this message translates to:
  /// **'Set team'**
  String get wizardBulkSetTeam;

  /// Menu title for setting team.
  ///
  /// In en, this message translates to:
  /// **'Set team for {count}'**
  String wizardBulkSetTeamTitle(int count);

  /// Generic cancel button.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get wizardCancel;

  /// Blocked-reason text.
  ///
  /// In en, this message translates to:
  /// **'Can’t create yet: {reason}'**
  String wizardCannotCreate(String reason);

  /// Body of the discipline-change dialog.
  ///
  /// In en, this message translates to:
  /// **'Some values set for {current} don’t apply to {target} and will be cleared:'**
  String wizardChangeDisciplineBody(String current, String target);

  /// Cancel label in the discipline-change dialog.
  ///
  /// In en, this message translates to:
  /// **'Keep {discipline}'**
  String wizardChangeDisciplineCancel(String discipline);

  /// Confirm label in the discipline-change dialog.
  ///
  /// In en, this message translates to:
  /// **'Change and clear'**
  String get wizardChangeDisciplineConfirm;

  /// Footnote in the discipline-change dialog.
  ///
  /// In en, this message translates to:
  /// **'Details, participants and draw options stay as they are.'**
  String get wizardChangeDisciplineFootnote;

  /// Under the list of what changing the discipline clears, when the draw mode is one of them.
  ///
  /// In en, this message translates to:
  /// **'Details, participants and the other draw options stay as they are.'**
  String get wizardChangeDisciplineFootnoteDraw;

  /// Item in the discipline-change dialog.
  ///
  /// In en, this message translates to:
  /// **'Group-score mode and precision, reset to the new defaults'**
  String get wizardChangeDisciplineGroupScore;

  /// Item in the discipline-change dialog.
  ///
  /// In en, this message translates to:
  /// **'{discipline} landing-bonus table'**
  String wizardChangeDisciplineLanding(String discipline);

  /// Item in the change-discipline dialog: the lane assignment is lost.
  ///
  /// In en, this message translates to:
  /// **'Random lanes: {discipline} is flown without launch lanes'**
  String wizardChangeDisciplineLanes(String discipline);

  /// Item in the discipline-change dialog.
  ///
  /// In en, this message translates to:
  /// **'{discipline}-specific rules ({rules})'**
  String wizardChangeDisciplineRules(String discipline, String rules);

  /// Item in the list of what changing the discipline clears.
  ///
  /// In en, this message translates to:
  /// **'Seeded draw: {discipline} always draws Man on Man'**
  String wizardChangeDisciplineSeeded(String discipline);

  /// Item in the list of what changing the discipline clears.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{The task you chose for 1 round} other{The tasks you chose for {count} rounds}}'**
  String wizardChangeDisciplineTasks(int count);

  /// Item in the list of what changing the discipline removes.
  ///
  /// In en, this message translates to:
  /// **'The Tasks step, which {discipline} doesn’t have'**
  String wizardChangeDisciplineTasksStep(String discipline);

  /// Title of the discipline-change dialog.
  ///
  /// In en, this message translates to:
  /// **'Change discipline to {discipline}?'**
  String wizardChangeDisciplineTitle(String discipline);

  /// Changed-from label.
  ///
  /// In en, this message translates to:
  /// **'Changed from {value}'**
  String wizardChangedFrom(String value);

  /// Tooltip for the end date picker.
  ///
  /// In en, this message translates to:
  /// **'Choose the end date'**
  String get wizardChooseEndDate;

  /// Button to choose pilots.
  ///
  /// In en, this message translates to:
  /// **'Choose pilots'**
  String get wizardChoosePilots;

  /// Body of the choose-pilots dialog.
  ///
  /// In en, this message translates to:
  /// **'Each pilot is copied with their class. {selected} of {total} selected.'**
  String wizardChoosePilotsBody(int selected, int total);

  /// Title of the choose-pilots dialog.
  ///
  /// In en, this message translates to:
  /// **'Choose pilots to copy'**
  String get wizardChoosePilotsTitle;

  /// Tooltip for the start date picker.
  ///
  /// In en, this message translates to:
  /// **'Choose the start date'**
  String get wizardChooseStartDate;

  /// Field label for city.
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get wizardCityLabel;

  /// Message after setting class.
  ///
  /// In en, this message translates to:
  /// **'Class set to {value} for {count} participants.'**
  String wizardClassSet(String value, int count);

  /// Summary row label.
  ///
  /// In en, this message translates to:
  /// **'Classes'**
  String get wizardClasses;

  /// Column preview label.
  ///
  /// In en, this message translates to:
  /// **'Class'**
  String get wizardColumnClass;

  /// Column preview label.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get wizardColumnEmail;

  /// Column preview label.
  ///
  /// In en, this message translates to:
  /// **'Models'**
  String get wizardColumnModels;

  /// Column preview label.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get wizardColumnName;

  /// Column requirement text.
  ///
  /// In en, this message translates to:
  /// **'optional'**
  String get wizardColumnOptional;

  /// Column preview label.
  ///
  /// In en, this message translates to:
  /// **'Pilot no.'**
  String get wizardColumnPilotNo;

  /// Column requirement text.
  ///
  /// In en, this message translates to:
  /// **'provisional'**
  String get wizardColumnProvisional;

  /// Column requirement text.
  ///
  /// In en, this message translates to:
  /// **'required'**
  String get wizardColumnRequired;

  /// Column preview label.
  ///
  /// In en, this message translates to:
  /// **'Role'**
  String get wizardColumnRole;

  /// Column preview label.
  ///
  /// In en, this message translates to:
  /// **'Team'**
  String get wizardColumnTeam;

  /// Label for the columns preview.
  ///
  /// In en, this message translates to:
  /// **'Columns in the Participants step'**
  String get wizardColumnsPreview;

  /// Card title for constraints.
  ///
  /// In en, this message translates to:
  /// **'Constraints'**
  String get wizardConstraints;

  /// Card title for contest details.
  ///
  /// In en, this message translates to:
  /// **'Contest details'**
  String get wizardContestDetails;

  /// Field label for contest name.
  ///
  /// In en, this message translates to:
  /// **'Contest name *'**
  String get wizardContestNameLabel;

  /// Semantics label for the participants list.
  ///
  /// In en, this message translates to:
  /// **'Contest participants'**
  String get wizardContestParticipantsLabel;

  /// Error when local contests fail to load.
  ///
  /// In en, this message translates to:
  /// **'Contests could not be loaded.'**
  String get wizardContestsLoadFailed;

  /// Title of the resume-draft dialog.
  ///
  /// In en, this message translates to:
  /// **'Continue your draft?'**
  String get wizardContinueDraft;

  /// Body of the resume-draft dialog.
  ///
  /// In en, this message translates to:
  /// **'You started a contest that isn’t created yet{when}. Continue it, or start fresh and delete it.'**
  String wizardContinueDraftBody(String when);

  /// Button in the resume-draft dialog.
  ///
  /// In en, this message translates to:
  /// **'Continue draft'**
  String get wizardContinueDraftButton;

  /// Value when all pilots.
  ///
  /// In en, this message translates to:
  /// **'All {count}'**
  String wizardCopyAllPilots(int count);

  /// Row label in copy summary.
  ///
  /// In en, this message translates to:
  /// **'Copies'**
  String get wizardCopyCopiesLabel;

  /// Card title for copy source.
  ///
  /// In en, this message translates to:
  /// **'Copy from an existing contest'**
  String get wizardCopyFromContest;

  /// CopyMode label for all pilots.
  ///
  /// In en, this message translates to:
  /// **'Configuration + all pilots'**
  String get wizardCopyModeAllPilots;

  /// CopyMode description for all pilots.
  ///
  /// In en, this message translates to:
  /// **'Every pilot in the source contest, with their class.'**
  String get wizardCopyModeAllPilotsDesc;

  /// CopyMode label for configuration only.
  ///
  /// In en, this message translates to:
  /// **'Configuration only'**
  String get wizardCopyModeConfiguration;

  /// CopyMode description for configuration only.
  ///
  /// In en, this message translates to:
  /// **'Discipline, options, scoring and draw settings.'**
  String get wizardCopyModeConfigurationDesc;

  /// Semantics label for the copy mode picker.
  ///
  /// In en, this message translates to:
  /// **'Copy mode'**
  String get wizardCopyModeLabel;

  /// CopyMode label for none.
  ///
  /// In en, this message translates to:
  /// **'Don’t copy'**
  String get wizardCopyModeNone;

  /// CopyMode description for none.
  ///
  /// In en, this message translates to:
  /// **'Start with a blank configuration and no pilots.'**
  String get wizardCopyModeNoneDesc;

  /// CopyMode label for selected pilots.
  ///
  /// In en, this message translates to:
  /// **'Configuration + selected pilots'**
  String get wizardCopyModeSelectedPilots;

  /// CopyMode description for selected pilots.
  ///
  /// In en, this message translates to:
  /// **'Pick some pilots, with their class, for example for a fly-off.'**
  String get wizardCopyModeSelectedPilotsDesc;

  /// Note about what copying never brings.
  ///
  /// In en, this message translates to:
  /// **'Copying never brings scores, the flight matrix, publication history, invitations or audit history.'**
  String get wizardCopyNeverBrings;

  /// Value when no pilots.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get wizardCopyNone;

  /// Row label in copy summary.
  ///
  /// In en, this message translates to:
  /// **'Not copied'**
  String get wizardCopyNotCopied;

  /// Value for not copied.
  ///
  /// In en, this message translates to:
  /// **'Teams, models, non-flying participants, scores, matrix, publication history, invitations, audit history'**
  String get wizardCopyNotCopiedValue;

  /// Row label in copy summary.
  ///
  /// In en, this message translates to:
  /// **'Per pilot'**
  String get wizardCopyPerPilot;

  /// Value for per-pilot.
  ///
  /// In en, this message translates to:
  /// **'Participation and class'**
  String get wizardCopyPerPilotValue;

  /// Row label in copy summary.
  ///
  /// In en, this message translates to:
  /// **'Pilots'**
  String get wizardCopyPilotsLabel;

  /// Row label in copy summary.
  ///
  /// In en, this message translates to:
  /// **'Source'**
  String get wizardCopySourceLabel;

  /// Summary section title.
  ///
  /// In en, this message translates to:
  /// **'Copy source'**
  String get wizardCopySourceSection;

  /// Semantics label for the copy summary.
  ///
  /// In en, this message translates to:
  /// **'Copy summary'**
  String get wizardCopySummaryLabel;

  /// Title of the copy summary.
  ///
  /// In en, this message translates to:
  /// **'COPY SUMMARY'**
  String get wizardCopySummaryTitle;

  /// Field label for country.
  ///
  /// In en, this message translates to:
  /// **'Country'**
  String get wizardCountryLabel;

  /// Primary button label on the last step.
  ///
  /// In en, this message translates to:
  /// **'Create contest'**
  String get wizardCreateContest;

  /// Primary button on the last step: saves the contest, then draws its flight matrix.
  ///
  /// In en, this message translates to:
  /// **'Create contest and draw matrix'**
  String get wizardCreateContestAndDraw;

  /// Accessibility announcement after creating.
  ///
  /// In en, this message translates to:
  /// **'Contest created.'**
  String get wizardCreatedAnnouncement;

  /// Banner title on step 5.
  ///
  /// In en, this message translates to:
  /// **'Created unpublished and private'**
  String get wizardCreatedUnpublished;

  /// Banner body on step 5.
  ///
  /// In en, this message translates to:
  /// **'Nobody outside the contest team can see it. You publish it later from the contest configuration page.'**
  String get wizardCreatedUnpublishedBody;

  /// Primary button label while creating.
  ///
  /// In en, this message translates to:
  /// **'Creating contest…'**
  String get wizardCreating;

  /// Accessibility announcement when creating.
  ///
  /// In en, this message translates to:
  /// **'Creating contest.'**
  String get wizardCreatingAnnouncement;

  /// Message when trying to leave while creating.
  ///
  /// In en, this message translates to:
  /// **'The contest is being created. Wait for it to finish.'**
  String get wizardCreatingContest;

  /// Hint for date fields.
  ///
  /// In en, this message translates to:
  /// **'MMM D, YYYY'**
  String get wizardDateHint;

  /// Summary row label.
  ///
  /// In en, this message translates to:
  /// **'Dates'**
  String get wizardDates;

  /// Summary section title.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get wizardDetails;

  /// DetailsField label for name.
  ///
  /// In en, this message translates to:
  /// **'Contest name'**
  String get wizardDetailsFieldContestName;

  /// DetailsField label for end date.
  ///
  /// In en, this message translates to:
  /// **'End date'**
  String get wizardDetailsFieldEndDate;

  /// DetailsField label for start date.
  ///
  /// In en, this message translates to:
  /// **'Start date'**
  String get wizardDetailsFieldStartDate;

  /// DetailsField label for venue.
  ///
  /// In en, this message translates to:
  /// **'Venue / host'**
  String get wizardDetailsFieldVenue;

  /// Title of the discard-draft dialog.
  ///
  /// In en, this message translates to:
  /// **'Discard your draft?'**
  String get wizardDiscardDraft;

  /// Body of the discard-draft dialog.
  ///
  /// In en, this message translates to:
  /// **'A draft saved{when} can’t be opened by this version of the app. Discard it to start a new contest.'**
  String wizardDiscardDraftBody(String when);

  /// Button in the discard-draft dialog.
  ///
  /// In en, this message translates to:
  /// **'Discard draft'**
  String get wizardDiscardDraftButton;

  /// Message after changing the discipline.
  ///
  /// In en, this message translates to:
  /// **'Discipline changed to {discipline}. Incompatible values were cleared.'**
  String wizardDisciplineChanged(String discipline);

  /// Suffix for discipline default labels.
  ///
  /// In en, this message translates to:
  /// **'default'**
  String get wizardDisciplineDefault;

  /// Note below the discipline cards.
  ///
  /// In en, this message translates to:
  /// **'These are starting defaults. You can override task times, landing bonuses and rules after the contest is created, on the contest configuration page.'**
  String get wizardDisciplineNote;

  /// Summary section title.
  ///
  /// In en, this message translates to:
  /// **'Discipline'**
  String get wizardDisciplineSection;

  /// Label for unsupported disciplines.
  ///
  /// In en, this message translates to:
  /// **'Not supported yet'**
  String get wizardDisciplineUnsupported;

  /// Tooltip explaining the draft status.
  ///
  /// In en, this message translates to:
  /// **'One draft at a time. It is kept on this device and isn’t listed with contests.'**
  String get wizardDraftExplanation;

  /// Note at the bottom of the step list.
  ///
  /// In en, this message translates to:
  /// **'Configuration in process is kept until the app is closed or the contest is created.'**
  String get wizardDraftKeptNote;

  /// Message when the draft couldn't be deleted after creating.
  ///
  /// In en, this message translates to:
  /// **'Contest created, but its saved draft couldn’t be deleted. You may be offered it again; choose Start fresh.'**
  String get wizardDraftNotDeleted;

  /// Banner title when save failed.
  ///
  /// In en, this message translates to:
  /// **'Draft not saved'**
  String get wizardDraftNotSaved;

  /// Banner body when save failed.
  ///
  /// In en, this message translates to:
  /// **'Your last changes weren’t saved. Everything you entered is still on screen.'**
  String get wizardDraftNotSavedBody;

  /// Message after a successful save retry.
  ///
  /// In en, this message translates to:
  /// **'Draft saved.'**
  String get wizardDraftSaved;

  /// Short draft status with time.
  ///
  /// In en, this message translates to:
  /// **'Draft saved {time}'**
  String wizardDraftSavedAt(String time);

  /// Draft status with time.
  ///
  /// In en, this message translates to:
  /// **'Draft saved · {time}'**
  String wizardDraftSavedDot(String time);

  /// Draw mode card title.
  ///
  /// In en, this message translates to:
  /// **'Draw mode'**
  String get wizardDrawMode;

  /// Shown instead of the choice of draw mode. Man on Man is the name of a draw mode.
  ///
  /// In en, this message translates to:
  /// **'{discipline} always draws Man on Man.'**
  String wizardDrawModeFixed(String discipline);

  /// Draw mode name for man on man.
  ///
  /// In en, this message translates to:
  /// **'Man on Man'**
  String get wizardDrawModeManOnMan;

  /// Draw mode description for man on man.
  ///
  /// In en, this message translates to:
  /// **'Random groups each round, mixed so pilots meet as many others as possible.'**
  String get wizardDrawModeManOnManDesc;

  /// Draw mode name for seeded.
  ///
  /// In en, this message translates to:
  /// **'Seeded Man on Man'**
  String get wizardDrawModeSeeded;

  /// Draw mode description for seeded.
  ///
  /// In en, this message translates to:
  /// **'After the seeded rounds, pilots with similar scores fly together.'**
  String get wizardDrawModeSeededDesc;

  /// Disabled reason for seeded mode.
  ///
  /// In en, this message translates to:
  /// **'Unavailable while team protection is on. {reason} Turn off team protection to choose it.'**
  String wizardDrawModeUnavailable(String reason);

  /// Why seeded and team protection are exclusive.
  ///
  /// In en, this message translates to:
  /// **'Seeded draws place pilots by ranking, so they can’t also keep teammates in separate groups.'**
  String get wizardDrawModeWhyExclusive;

  /// Label for the first drop field.
  ///
  /// In en, this message translates to:
  /// **'Drop after round'**
  String get wizardDropAfterRound;

  /// Description for drop after round.
  ///
  /// In en, this message translates to:
  /// **'Once this many rounds are complete, each pilot’s worst round is left out.'**
  String get wizardDropAfterRoundDesc;

  /// DropPolicy label for disabled.
  ///
  /// In en, this message translates to:
  /// **'Disabled'**
  String get wizardDropDisabled;

  /// DropPolicy label for one dropped.
  ///
  /// In en, this message translates to:
  /// **'One dropped'**
  String get wizardDropOne;

  /// DropPolicy label for two dropped.
  ///
  /// In en, this message translates to:
  /// **'Two dropped'**
  String get wizardDropTwo;

  /// Description for dropped rounds.
  ///
  /// In en, this message translates to:
  /// **'Worst rounds left out of each pilot’s total.'**
  String get wizardDroppedRoundsDesc;

  /// Setting label for dropped rounds.
  ///
  /// In en, this message translates to:
  /// **'Dropped rounds'**
  String get wizardDroppedRoundsLabel;

  /// Summary issue text.
  ///
  /// In en, this message translates to:
  /// **'Dropped rounds need fixing'**
  String get wizardDroppedRoundsNeedFixing;

  /// Edit button in summary section.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get wizardEdit;

  /// Summary section title.
  ///
  /// In en, this message translates to:
  /// **'Enabled options'**
  String get wizardEnabledOptions;

  /// Help text for the end date picker.
  ///
  /// In en, this message translates to:
  /// **'End date'**
  String get wizardEndDateHelp;

  /// Field label for end date.
  ///
  /// In en, this message translates to:
  /// **'End date *'**
  String get wizardEndDateLabel;

  /// F3K rule on its card in the Discipline step.
  ///
  /// In en, this message translates to:
  /// **'At least 5 pilots in a group'**
  String get wizardF3kRuleGroups;

  /// F3K rule on its card in the Discipline step.
  ///
  /// In en, this message translates to:
  /// **'14 tasks to choose from, A to N; one for each round'**
  String get wizardF3kRuleTasks;

  /// F3K rule on its card in the Discipline step.
  ///
  /// In en, this message translates to:
  /// **'Times are recorded to 0.1 s and never rounded up'**
  String get wizardF3kRuleTimes;

  /// What F3K is, on its card in the Discipline step.
  ///
  /// In en, this message translates to:
  /// **'Hand-launched gliders. Each round flies a different task, such as last flight or five longest flights.'**
  String get wizardF3kTask;

  /// The working time and precision of F3K, on its card and in the summary.
  ///
  /// In en, this message translates to:
  /// **'10:00 Working time in most tasks · 1 decimal place'**
  String get wizardF3kTime;

  /// Banner title for few pilots.
  ///
  /// In en, this message translates to:
  /// **'Only {count} scoring pilots'**
  String wizardFewPilotsBanner(int count);

  /// Banner body for few pilots.
  ///
  /// In en, this message translates to:
  /// **'You can continue. With fewer than 3 pilots, use 1 group per round.'**
  String get wizardFewPilotsBannerBody;

  /// Tooltip for the minus stepper.
  ///
  /// In en, this message translates to:
  /// **'Fewer'**
  String get wizardFewer;

  /// Validation banner title.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 field needs attention before you continue} other{{count} fields need attention before you continue}}'**
  String wizardFieldsNeedAttention(int count);

  /// Summary issue for details.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 field needs attention} other{{count} fields need attention}}'**
  String wizardFieldsNeedAttentionSummary(int count);

  /// Label for first drop.
  ///
  /// In en, this message translates to:
  /// **'First drop after round'**
  String get wizardFirstDropLabel;

  /// Badge text when option is from source.
  ///
  /// In en, this message translates to:
  /// **'From source'**
  String get wizardFromSource;

  /// Fix label in the blocked footer.
  ///
  /// In en, this message translates to:
  /// **'Go to {title}'**
  String wizardGoToStep(String title);

  /// Setting label for group score.
  ///
  /// In en, this message translates to:
  /// **'Group score'**
  String get wizardGroupScoreLabel;

  /// GroupScoreMode label for normalized.
  ///
  /// In en, this message translates to:
  /// **'Normalized'**
  String get wizardGroupScoreNormalized;

  /// Description for normalized group score.
  ///
  /// In en, this message translates to:
  /// **'Normalized: flight points plus landing bonus, normalized to 1000 in each group.'**
  String get wizardGroupScoreNormalizedDesc;

  /// GroupScoreMode label for raw.
  ///
  /// In en, this message translates to:
  /// **'Raw'**
  String get wizardGroupScoreRaw;

  /// Description for raw group score.
  ///
  /// In en, this message translates to:
  /// **'Raw: flight points plus landing bonus, not normalized.'**
  String get wizardGroupScoreRawDesc;

  /// GroupScoreMode label for time.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get wizardGroupScoreTime;

  /// Description for time group score.
  ///
  /// In en, this message translates to:
  /// **'Time: flight time is normalized to 1000 in each group, then the landing bonus is added.'**
  String get wizardGroupScoreTimeDesc;

  /// Warning title for non-traditional scoring.
  ///
  /// In en, this message translates to:
  /// **'No longer a traditional {discipline} contest'**
  String wizardGroupScoreTraditional(String discipline);

  /// Warning body for non-traditional scoring.
  ///
  /// In en, this message translates to:
  /// **'{discipline} uses {mode} group scoring by default.'**
  String wizardGroupScoreTraditionalBody(String discipline, String mode);

  /// Summary issue text.
  ///
  /// In en, this message translates to:
  /// **'Group settings are blocked'**
  String get wizardGroupSettingsBlocked;

  /// Card title for groups and rounds.
  ///
  /// In en, this message translates to:
  /// **'Groups and rounds'**
  String get wizardGroupsAndRounds;

  /// Label for the groups field.
  ///
  /// In en, this message translates to:
  /// **'Groups per round'**
  String get wizardGroupsPerRound;

  /// Hint below groups field.
  ///
  /// In en, this message translates to:
  /// **'Between {min} and {max} for {scoring} scoring pilots.'**
  String wizardGroupsRange(int min, int max, int scoring);

  /// Prefix when option is off.
  ///
  /// In en, this message translates to:
  /// **'If on: '**
  String get wizardIfOn;

  /// Prefix when option is on.
  ///
  /// In en, this message translates to:
  /// **'In Participants: '**
  String get wizardInParticipants;

  /// Wizard step 1 intro.
  ///
  /// In en, this message translates to:
  /// **'Name the contest and say where it’s held. You can also start from an earlier contest.'**
  String get wizardIntroDetailsCopySource;

  /// Wizard step 2 intro.
  ///
  /// In en, this message translates to:
  /// **'Choose one discipline. It sets the default task, landing bonus and scoring rules.'**
  String get wizardIntroDiscipline;

  /// Wizard step 6 intro.
  ///
  /// In en, this message translates to:
  /// **'Set how pilots are grouped. You draw the matrix after the contest is created.'**
  String get wizardIntroDrawOptions;

  /// Wizard step 3 intro.
  ///
  /// In en, this message translates to:
  /// **'Turn on only what this contest needs. Each option adds columns to the Participants step.'**
  String get wizardIntroParticipantOptions;

  /// Wizard step 4 intro.
  ///
  /// In en, this message translates to:
  /// **'Add pilots and helpers. Every scoring pilot needs the columns marked with *.'**
  String get wizardIntroParticipants;

  /// Wizard step 5 intro.
  ///
  /// In en, this message translates to:
  /// **'Review the defaults for this discipline and change anything this contest does differently.'**
  String get wizardIntroScoringPublication;

  /// Wizard step 7 intro.
  ///
  /// In en, this message translates to:
  /// **'Check each section, then create the contest.'**
  String get wizardIntroSummaryCreate;

  /// Under the title of the Tasks step.
  ///
  /// In en, this message translates to:
  /// **'Choose what each round flies. Every group in a round flies the same task. The task never changes who flies with whom.'**
  String get wizardIntroTasks;

  /// Cancel label in the leave dialog.
  ///
  /// In en, this message translates to:
  /// **'Keep editing'**
  String get wizardKeepEditing;

  /// Cancel label in the turn-off-teams dialog.
  ///
  /// In en, this message translates to:
  /// **'Keep teams'**
  String get wizardKeepTeams;

  /// Keyboard help text.
  ///
  /// In en, this message translates to:
  /// **'Tab moves between cells · Enter confirms and moves down · Space selects a row · Esc closes a menu'**
  String get wizardKeyboardHelp;

  /// Summary row label.
  ///
  /// In en, this message translates to:
  /// **'Landing'**
  String get wizardLanding;

  /// Table label in discipline card.
  ///
  /// In en, this message translates to:
  /// **'Landing'**
  String get wizardLandingLabel;

  /// Setting label for lane mode.
  ///
  /// In en, this message translates to:
  /// **'Lane mode'**
  String get wizardLaneMode;

  /// Description for lane mode.
  ///
  /// In en, this message translates to:
  /// **'Whether pilots get a launch lane within their group.'**
  String get wizardLaneModeDesc;

  /// Under Lane mode in Draw options when the discipline has no lanes, so the choice is off.
  ///
  /// In en, this message translates to:
  /// **'{discipline} is flown without launch lanes.'**
  String wizardLaneModeFixed(String discipline);

  /// LaneMode label for none.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get wizardLaneNone;

  /// LaneMode label for random.
  ///
  /// In en, this message translates to:
  /// **'Random'**
  String get wizardLaneRandom;

  /// Summary row label.
  ///
  /// In en, this message translates to:
  /// **'Lanes'**
  String get wizardLanes;

  /// Confirm label in the leave dialog.
  ///
  /// In en, this message translates to:
  /// **'Leave'**
  String get wizardLeave;

  /// Body of the leave-confirmation dialog.
  ///
  /// In en, this message translates to:
  /// **'Your draft is kept on this device. You can finish it later from Contests.'**
  String get wizardLeaveBody;

  /// Warning in the leave dialog when fields have errors.
  ///
  /// In en, this message translates to:
  /// **'Fields with errors on this step need fixing before the contest can be created.'**
  String get wizardLeaveErrors;

  /// Warning in the leave dialog when save failed.
  ///
  /// In en, this message translates to:
  /// **'Your latest changes couldn’t be saved and will be lost.'**
  String get wizardLeaveSaveFailed;

  /// Title of the leave-confirmation dialog.
  ///
  /// In en, this message translates to:
  /// **'Leave new contest?'**
  String get wizardLeaveTitle;

  /// Message shown after leaving the wizard.
  ///
  /// In en, this message translates to:
  /// **'Left the wizard. Your draft is kept.'**
  String get wizardLeftMessage;

  /// Subtitle while loading a source.
  ///
  /// In en, this message translates to:
  /// **'Loading configuration and pilot list…'**
  String get wizardLoadingSource;

  /// Summary row label.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get wizardLocation;

  /// Banner title on step 6.
  ///
  /// In en, this message translates to:
  /// **'The matrix isn’t drawn here'**
  String get wizardMatrixNotDrawn;

  /// Banner body on step 6.
  ///
  /// In en, this message translates to:
  /// **'After creating the contest, draw the matrix from contest configuration. It will use these settings.'**
  String get wizardMatrixNotDrawnBody;

  /// Banner title for too few pilots.
  ///
  /// In en, this message translates to:
  /// **'Add at least 2 scoring pilots'**
  String get wizardMinPilotsBanner;

  /// Banner body for too few pilots.
  ///
  /// In en, this message translates to:
  /// **'A contest needs 2 or more scoring pilots. Non-flying roles don’t count.'**
  String get wizardMinPilotsBannerBody;

  /// Hint below groups field.
  ///
  /// In en, this message translates to:
  /// **'Minimum {min}: team protection keeps the {team} pilots of your largest team in separate groups.'**
  String wizardMinimumGroups(int min, int team);

  /// Summary row label.
  ///
  /// In en, this message translates to:
  /// **'Models'**
  String get wizardModels;

  /// Summary value.
  ///
  /// In en, this message translates to:
  /// **'{count} entered; pilots without one are fine'**
  String wizardModelsEntered(int count);

  /// Summary value.
  ///
  /// In en, this message translates to:
  /// **'{count} entered'**
  String wizardModelsEnteredSimple(int count);

  /// Tooltip for the plus stepper.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get wizardMore;

  /// Summary row label.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get wizardName;

  /// Summary issue text.
  ///
  /// In en, this message translates to:
  /// **'Needs at least 2 scoring pilots'**
  String get wizardNeedsAtLeast2;

  /// Reason when a step is invalid.
  ///
  /// In en, this message translates to:
  /// **'{title} needs attention.'**
  String wizardNeedsAttention(String title);

  /// Filter chip label.
  ///
  /// In en, this message translates to:
  /// **'Needs fixing ({count})'**
  String wizardNeedsFixing(int count);

  /// Filter chip label.
  ///
  /// In en, this message translates to:
  /// **'Needs fixing ({count})'**
  String wizardNeedsFixingFilter(int count);

  /// Title in the step list.
  ///
  /// In en, this message translates to:
  /// **'New contest'**
  String get wizardNewContest;

  /// Primary button label when not on the last step.
  ///
  /// In en, this message translates to:
  /// **'Next: {title}'**
  String wizardNext(String title);

  /// Empty state for local contests.
  ///
  /// In en, this message translates to:
  /// **'There are no contests to copy yet.'**
  String get wizardNoContests;

  /// Summary value.
  ///
  /// In en, this message translates to:
  /// **'No lane assignment'**
  String get wizardNoLaneAssignment;

  /// Empty filter text.
  ///
  /// In en, this message translates to:
  /// **'No one in this contest matches “{query}”.'**
  String wizardNoMatch(String query);

  /// Empty state title.
  ///
  /// In en, this message translates to:
  /// **'No participants yet'**
  String get wizardNoParticipants;

  /// Empty state body.
  ///
  /// In en, this message translates to:
  /// **'Find people by name or email above, or add someone new. The contest needs at least 2 scoring pilots.'**
  String get wizardNoParticipantsBody;

  /// Empty state body.
  ///
  /// In en, this message translates to:
  /// **'Find people by name or email above, or add someone new. The contest needs at least 2 scoring pilots.'**
  String get wizardNoParticipantsHelp;

  /// Text when no pilots chosen.
  ///
  /// In en, this message translates to:
  /// **'No pilots chosen yet'**
  String get wizardNoPilotsChosen;

  /// Summary row label.
  ///
  /// In en, this message translates to:
  /// **'Non-flying'**
  String get wizardNonFlying;

  /// Chip text for non-flying.
  ///
  /// In en, this message translates to:
  /// **'{count} non-flying'**
  String wizardNonFlyingCount(int count);

  /// Summary value.
  ///
  /// In en, this message translates to:
  /// **'None assigned yet'**
  String get wizardNoneAssigned;

  /// Summary value.
  ///
  /// In en, this message translates to:
  /// **'Not copying'**
  String get wizardNotCopying;

  /// Banner title when create failed.
  ///
  /// In en, this message translates to:
  /// **'The contest wasn’t created'**
  String get wizardNotCreated;

  /// Banner body when create failed.
  ///
  /// In en, this message translates to:
  /// **'{error} Everything you entered is kept in the draft.'**
  String wizardNotCreatedBody(String error);

  /// Summary row label.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get wizardOff;

  /// Note when offline.
  ///
  /// In en, this message translates to:
  /// **'You’re offline. Public contests can be searched when you’re back online. {local} are still available.'**
  String wizardOfflineNote(String local);

  /// Summary row label.
  ///
  /// In en, this message translates to:
  /// **'On'**
  String get wizardOn;

  /// Label for local contests (native).
  ///
  /// In en, this message translates to:
  /// **'On this device'**
  String get wizardOnThisDevice;

  /// ParticipantOption description for classes.
  ///
  /// In en, this message translates to:
  /// **'Score pilots in classes such as Open or Sportsman.'**
  String get wizardOptionClassesDesc;

  /// ParticipantOption effect for classes.
  ///
  /// In en, this message translates to:
  /// **'Adds a required Class column for every scoring pilot.'**
  String get wizardOptionClassesEffect;

  /// ParticipantOption title for classes.
  ///
  /// In en, this message translates to:
  /// **'Classes'**
  String get wizardOptionClassesTitle;

  /// ParticipantOption description for models.
  ///
  /// In en, this message translates to:
  /// **'Record the models each pilot flies.'**
  String get wizardOptionModelsDesc;

  /// ParticipantOption effect for models.
  ///
  /// In en, this message translates to:
  /// **'Adds a Models column for scoring pilots.'**
  String get wizardOptionModelsEffect;

  /// ParticipantOption note for models.
  ///
  /// In en, this message translates to:
  /// **'Add models any time. A pilot without a model never holds up the contest.'**
  String get wizardOptionModelsNote;

  /// ParticipantOption title for models.
  ///
  /// In en, this message translates to:
  /// **'Pilot models'**
  String get wizardOptionModelsTitle;

  /// ParticipantOption description for pilot numbers.
  ///
  /// In en, this message translates to:
  /// **'Give each pilot a number for this contest.'**
  String get wizardOptionPilotNumbersDesc;

  /// ParticipantOption effect for pilot numbers.
  ///
  /// In en, this message translates to:
  /// **'Adds a Pilot no. column. Numbers are assigned at the first draw.'**
  String get wizardOptionPilotNumbersEffect;

  /// ParticipantOption note for pilot numbers.
  ///
  /// In en, this message translates to:
  /// **'Any number shown before the first draw is labelled provisional.'**
  String get wizardOptionPilotNumbersNote;

  /// ParticipantOption title for pilot numbers.
  ///
  /// In en, this message translates to:
  /// **'Contest pilot numbers'**
  String get wizardOptionPilotNumbersTitle;

  /// ParticipantOption description for roles.
  ///
  /// In en, this message translates to:
  /// **'Include non-flying people such as timers and the CD.'**
  String get wizardOptionRolesDesc;

  /// ParticipantOption effect for roles.
  ///
  /// In en, this message translates to:
  /// **'Adds a Role column. New people start as Pilot. Non-flying roles get no score rows.'**
  String get wizardOptionRolesEffect;

  /// ParticipantOption title for roles.
  ///
  /// In en, this message translates to:
  /// **'Contest roles'**
  String get wizardOptionRolesTitle;

  /// ParticipantOption description for teams.
  ///
  /// In en, this message translates to:
  /// **'Group pilots into teams for a team score.'**
  String get wizardOptionTeamsDesc;

  /// ParticipantOption effect for teams.
  ///
  /// In en, this message translates to:
  /// **'Adds a Team column. Type a name to create a team. Pilots with no team are unassigned. Team protection becomes available in Draw options.'**
  String get wizardOptionTeamsEffect;

  /// ParticipantOption title for teams.
  ///
  /// In en, this message translates to:
  /// **'Teams'**
  String get wizardOptionTeamsTitle;

  /// Trailing text on the copy source card.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get wizardOptional;

  /// Semantics label for the participants list.
  ///
  /// In en, this message translates to:
  /// **'Contest participants'**
  String get wizardParticipantsLabel;

  /// Reason when participants need fixing.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 participant needs fixing.} other{{count} participants need fixing.}}'**
  String wizardParticipantsNeedFixing(int count);

  /// Banner title for participants needing fixes.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 participant needs fixing before you continue} other{{count} participants need fixing before you continue}}'**
  String wizardParticipantsNeedFixingBanner(int count);

  /// Card title for participants and publication.
  ///
  /// In en, this message translates to:
  /// **'Participants and publication'**
  String get wizardParticipantsPublication;

  /// Message after removing participants.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 participant removed from this contest.} other{{count} participants removed from this contest.}}'**
  String wizardParticipantsRemoved(int count);

  /// Summary section title.
  ///
  /// In en, this message translates to:
  /// **'Participants'**
  String get wizardParticipantsSection;

  /// Semantics label for the participant options step.
  ///
  /// In en, this message translates to:
  /// **'Participant options'**
  String get wizardParticipantsStepLabel;

  /// Summary row label.
  ///
  /// In en, this message translates to:
  /// **'People'**
  String get wizardPeople;

  /// Chip text for people count.
  ///
  /// In en, this message translates to:
  /// **'{count} people'**
  String wizardPeopleCount(int count);

  /// Summary row label.
  ///
  /// In en, this message translates to:
  /// **'Pilots'**
  String get wizardPilots;

  /// Chip text for pilots (no roles).
  ///
  /// In en, this message translates to:
  /// **'{count} pilots'**
  String wizardPilotsCount(int count);

  /// Pilot count in the copy source line.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 pilot} other{{count} pilots}}'**
  String wizardPilotsCountShort(int count);

  /// Summary row label.
  ///
  /// In en, this message translates to:
  /// **'Pilots per group'**
  String get wizardPilotsPerGroup;

  /// Blocked message in group panel.
  ///
  /// In en, this message translates to:
  /// **'with {groups} groups some would have fewer than 2 scoring pilots. Use {max} or fewer.'**
  String wizardPilotsPerGroupBlocked(int groups, int max);

  /// Count line in group panel.
  ///
  /// In en, this message translates to:
  /// **'{scoring} scoring pilots in {groups} group{plural} · smallest group {min}, largest {max}'**
  String wizardPilotsPerGroupCount(
    int scoring,
    int groups,
    String plural,
    int min,
    int max,
  );

  /// Count line when no groups.
  ///
  /// In en, this message translates to:
  /// **'{scoring} scoring pilots'**
  String wizardPilotsPerGroupCountNoGroups(int scoring);

  /// Blocked message when no groups.
  ///
  /// In en, this message translates to:
  /// **'enter at least 1 group.'**
  String get wizardPilotsPerGroupEnter1;

  /// OK message in group panel.
  ///
  /// In en, this message translates to:
  /// **'every group has at least 2 scoring pilots.'**
  String get wizardPilotsPerGroupOk;

  /// Protection message in group panel.
  ///
  /// In en, this message translates to:
  /// **'team protection needs at least {min} groups. Your largest team has {team} scoring pilots.'**
  String wizardPilotsPerGroupProtection(int min, int team);

  /// Message when protection off.
  ///
  /// In en, this message translates to:
  /// **'Team protection is off, so teammates can share a group.'**
  String get wizardPilotsPerGroupProtectionOff;

  /// Title of the group calculation panel.
  ///
  /// In en, this message translates to:
  /// **'PILOTS PER GROUP · UPDATES AS YOU EDIT'**
  String get wizardPilotsPerGroupTitle;

  /// Count in the pilot subset.
  ///
  /// In en, this message translates to:
  /// **'{chosen} of {total} pilots selected'**
  String wizardPilotsSelected(int chosen, int total);

  /// Default label when no discipline.
  ///
  /// In en, this message translates to:
  /// **'Platform default'**
  String get wizardPlatformDefault;

  /// Description for precision.
  ///
  /// In en, this message translates to:
  /// **'Digits shown and stored after the decimal point.'**
  String get wizardPrecisionDesc;

  /// Hint example for precision.
  ///
  /// In en, this message translates to:
  /// **'Example: 987.4567 → {result}'**
  String wizardPrecisionExample(String result);

  /// Setting label for precision.
  ///
  /// In en, this message translates to:
  /// **'Total score decimal precision'**
  String get wizardPrecisionLabel;

  /// Error in Draw options: the largest team needs more groups than the pilots can fill, so no number of groups is valid.
  ///
  /// In en, this message translates to:
  /// **'Team protection can’t work with these teams'**
  String get wizardProtectionImpossible;

  /// Why team protection can’t work, and what to do.
  ///
  /// In en, this message translates to:
  /// **'Your largest team has {team} scoring pilots, so it needs {team} groups. {pilots} scoring pilots fill at most {max, plural, =1{1 group} other{{max} groups}} of 2 or more. Turn team protection off, change the teams or add pilots.'**
  String wizardProtectionImpossibleBody(int team, int pilots, int max);

  /// Tab label when online.
  ///
  /// In en, this message translates to:
  /// **'Public'**
  String get wizardPublic;

  /// Tab label when offline.
  ///
  /// In en, this message translates to:
  /// **'Public (needs connection)'**
  String get wizardPublicNeedsConnection;

  /// Note when public search unavailable.
  ///
  /// In en, this message translates to:
  /// **'Searching public contests isn’t available yet. Copy from {local} for now.'**
  String wizardPublicUnavailable(String local);

  /// PublicUpdateMode label for automatic.
  ///
  /// In en, this message translates to:
  /// **'Automatic'**
  String get wizardPublicUpdateAutomatic;

  /// PublicUpdateMode description for automatic.
  ///
  /// In en, this message translates to:
  /// **'Public results update as scores are entered.'**
  String get wizardPublicUpdateAutomaticDesc;

  /// Description for public update.
  ///
  /// In en, this message translates to:
  /// **'When public results refresh once the contest is published.'**
  String get wizardPublicUpdateDesc;

  /// Setting label for public update.
  ///
  /// In en, this message translates to:
  /// **'Public update policy'**
  String get wizardPublicUpdateLabel;

  /// PublicUpdateMode label for manual.
  ///
  /// In en, this message translates to:
  /// **'Manual'**
  String get wizardPublicUpdateManual;

  /// PublicUpdateMode description for manual.
  ///
  /// In en, this message translates to:
  /// **'Public results update only when you publish.'**
  String get wizardPublicUpdateManualDesc;

  /// PublicUpdateMode label for round completion.
  ///
  /// In en, this message translates to:
  /// **'On round completion'**
  String get wizardPublicUpdateRoundCompletion;

  /// PublicUpdateMode description for round completion.
  ///
  /// In en, this message translates to:
  /// **'Public results update when a round is complete.'**
  String get wizardPublicUpdateRoundCompletionDesc;

  /// Field label for region.
  ///
  /// In en, this message translates to:
  /// **'State / province'**
  String get wizardRegionLabel;

  /// Button to remove the source.
  ///
  /// In en, this message translates to:
  /// **'Remove source'**
  String get wizardRemoveSource;

  /// Trailing text on the details card.
  ///
  /// In en, this message translates to:
  /// **'* Required'**
  String get wizardRequired;

  /// Reset button in setting rows.
  ///
  /// In en, this message translates to:
  /// **'Reset to default'**
  String get wizardResetToDefault;

  /// Action label in the create-failed banner.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get wizardRetry;

  /// Action label in the save-failed banner.
  ///
  /// In en, this message translates to:
  /// **'Retry save'**
  String get wizardRetrySave;

  /// Description for review requests.
  ///
  /// In en, this message translates to:
  /// **'Let pilots ask the contest director to review a score.'**
  String get wizardReviewRequestsDesc;

  /// Setting label for review requests.
  ///
  /// In en, this message translates to:
  /// **'Score-review requests'**
  String get wizardReviewRequestsLabel;

  /// Message after setting role.
  ///
  /// In en, this message translates to:
  /// **'Role set to {value} for {count} participants.'**
  String wizardRoleSet(String value, int count);

  /// Description for rounding.
  ///
  /// In en, this message translates to:
  /// **'What happens to digits beyond the chosen precision.'**
  String get wizardRoundingDesc;

  /// Setting label for rounding.
  ///
  /// In en, this message translates to:
  /// **'Rounding'**
  String get wizardRoundingLabel;

  /// RoundingMode label for round.
  ///
  /// In en, this message translates to:
  /// **'Round'**
  String get wizardRoundingRound;

  /// RoundingMode label for truncate.
  ///
  /// In en, this message translates to:
  /// **'Truncate'**
  String get wizardRoundingTruncate;

  /// Summary row label.
  ///
  /// In en, this message translates to:
  /// **'Rounds'**
  String get wizardRounds;

  /// Note below preliminary rounds.
  ///
  /// In en, this message translates to:
  /// **'Rounds can be appended after the contest starts.'**
  String get wizardRoundsAppendNote;

  /// Summary section title.
  ///
  /// In en, this message translates to:
  /// **'Rounds and groups'**
  String get wizardRoundsGroups;

  /// Under the number of rounds, for a discipline whose rounds each have a task.
  ///
  /// In en, this message translates to:
  /// **'Each round gets a task in the next step.'**
  String get wizardRoundsTasksNote;

  /// Count of selected rows in the participants step.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 selected} other{{count} selected}}'**
  String wizardRowsSelected(int count);

  /// Card title for scoring settings.
  ///
  /// In en, this message translates to:
  /// **'Scoring'**
  String get wizardScoringCard;

  /// Summary row label.
  ///
  /// In en, this message translates to:
  /// **'Scoring pilots'**
  String get wizardScoringPilots;

  /// Chip text for scoring pilots.
  ///
  /// In en, this message translates to:
  /// **'{count} scoring pilots'**
  String wizardScoringPilotsCount(int count);

  /// Label for the second drop field.
  ///
  /// In en, this message translates to:
  /// **'Second drop after round'**
  String get wizardSecondDropAfterRound;

  /// Description for second drop.
  ///
  /// In en, this message translates to:
  /// **'Once this many rounds are complete, the second worst round is also left out. Must be later than the first.'**
  String get wizardSecondDropDesc;

  /// Note when second drop is later.
  ///
  /// In en, this message translates to:
  /// **'The second drop has to come later than the first.'**
  String get wizardSecondDropLater;

  /// Label for the seeded rounds field.
  ///
  /// In en, this message translates to:
  /// **'Seeded rounds'**
  String get wizardSeededRounds;

  /// Error title for seeded rounds.
  ///
  /// In en, this message translates to:
  /// **'At least 1 seeded round'**
  String get wizardSeededRoundsAtLeast1;

  /// Description for seeded rounds setting.
  ///
  /// In en, this message translates to:
  /// **'Man-on-man rounds flown before seeding starts. Minimum 1.'**
  String get wizardSeededRoundsDesc;

  /// Note title when seeded.
  ///
  /// In en, this message translates to:
  /// **'Unavailable with Seeded Man on Man'**
  String get wizardSeededUnavailableNote;

  /// Note title when protection on.
  ///
  /// In en, this message translates to:
  /// **'Seeded Man on Man is now unavailable'**
  String get wizardSeededUnavailableNote2;

  /// Note body when protection on.
  ///
  /// In en, this message translates to:
  /// **'The two can’t be combined. Turn this off if you want a seeded draw.'**
  String get wizardSeededUnavailableNote2Body;

  /// Note body when seeded.
  ///
  /// In en, this message translates to:
  /// **'{reason} Choose Man on Man to use team protection.'**
  String wizardSeededUnavailableNoteBody(String reason);

  /// Badge text for selected discipline.
  ///
  /// In en, this message translates to:
  /// **'Selected'**
  String get wizardSelected;

  /// Filter note text.
  ///
  /// In en, this message translates to:
  /// **'Showing {shown} of {total} matching “{query}”'**
  String wizardShowing(int shown, int total, String query);

  /// Filter note text.
  ///
  /// In en, this message translates to:
  /// **'Showing {shown} of {total} matching “{query}”'**
  String wizardShowingMatching(int shown, int total, String query);

  /// Title of a warning about the groups of a round.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 group has fewer than {size} pilots} other{{count} groups have fewer than {size} pilots}}'**
  String wizardSmallGroups(int count, int size);

  /// Warning body when there are too few pilots for one full group.
  ///
  /// In en, this message translates to:
  /// **'The {discipline} rules ask for at least {size} in a group, and this contest has {pilots} scoring pilots. You can still continue.'**
  String wizardSmallGroupsPilots(String discipline, int size, int pilots);

  /// Warning body when team protection makes the groups small.
  ///
  /// In en, this message translates to:
  /// **'Team protection is the cause: it needs at least {minimum} groups. The {discipline} rules ask for at least {size} pilots in a group. You can still continue, or turn team protection off.'**
  String wizardSmallGroupsProtection(int minimum, String discipline, int size);

  /// Warning body when fewer groups would fix it.
  ///
  /// In en, this message translates to:
  /// **'The {discipline} rules ask for at least {size} in a group. {groups, plural, =1{With 1 group} other{With {groups} groups}}, every group has enough. You can still continue.'**
  String wizardSmallGroupsTooMany(String discipline, int size, int groups);

  /// Section label for source contest.
  ///
  /// In en, this message translates to:
  /// **'Source contest'**
  String get wizardSourceContest;

  /// Error title when source fails.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t load “{name}”'**
  String wizardSourceFailed(String name);

  /// Error body when source fails.
  ///
  /// In en, this message translates to:
  /// **'The contest didn’t load. Retry, or remove the source and continue without copying.'**
  String get wizardSourceFailedBody;

  /// Message after removing the source.
  ///
  /// In en, this message translates to:
  /// **'Source removed. You can continue without copying.'**
  String get wizardSourceRemoved;

  /// Help text for the start date picker.
  ///
  /// In en, this message translates to:
  /// **'Start date'**
  String get wizardStartDateHelp;

  /// Field label for start date.
  ///
  /// In en, this message translates to:
  /// **'Start date *'**
  String get wizardStartDateLabel;

  /// Button in the resume-draft dialog.
  ///
  /// In en, this message translates to:
  /// **'Start fresh'**
  String get wizardStartFresh;

  /// Step status: complete.
  ///
  /// In en, this message translates to:
  /// **'Complete'**
  String get wizardStepComplete;

  /// Step status: current.
  ///
  /// In en, this message translates to:
  /// **'Current step'**
  String get wizardStepCurrent;

  /// Step status: current with errors.
  ///
  /// In en, this message translates to:
  /// **'Current · needs attention'**
  String get wizardStepCurrentNeedsAttention;

  /// Wizard step 1 title.
  ///
  /// In en, this message translates to:
  /// **'Details & copy source'**
  String get wizardStepDetailsCopySource;

  /// Wizard step 2 title.
  ///
  /// In en, this message translates to:
  /// **'Discipline'**
  String get wizardStepDiscipline;

  /// Wizard step 6 title.
  ///
  /// In en, this message translates to:
  /// **'Draw options'**
  String get wizardStepDrawOptions;

  /// Step number header above the title.
  ///
  /// In en, this message translates to:
  /// **'STEP {step} OF {total}'**
  String wizardStepHeader(int step, int total);

  /// Semantics label for the step list.
  ///
  /// In en, this message translates to:
  /// **'Wizard steps'**
  String get wizardStepListLabel;

  /// Step status: needs attention.
  ///
  /// In en, this message translates to:
  /// **'Needs attention'**
  String get wizardStepNeedsAttention;

  /// Step status: not started.
  ///
  /// In en, this message translates to:
  /// **'Not started'**
  String get wizardStepNotStarted;

  /// Accessibility announcement when navigating steps.
  ///
  /// In en, this message translates to:
  /// **'Step {step} of {total}, {title}.'**
  String wizardStepOf(int step, int total, String title);

  /// Wizard step 3 title.
  ///
  /// In en, this message translates to:
  /// **'Participant options'**
  String get wizardStepParticipantOptions;

  /// Wizard step 4 title.
  ///
  /// In en, this message translates to:
  /// **'Participants'**
  String get wizardStepParticipants;

  /// Wizard step 5 title.
  ///
  /// In en, this message translates to:
  /// **'Scoring & publication'**
  String get wizardStepScoringPublication;

  /// Wizard step 7 title.
  ///
  /// In en, this message translates to:
  /// **'Summary & create'**
  String get wizardStepSummaryCreate;

  /// F3K is a contest class for hand-launched gliders; each round is flown for a task. Title of the wizard step where the director chooses the task of each round, and of its section in the summary.
  ///
  /// In en, this message translates to:
  /// **'Tasks'**
  String get wizardStepTasks;

  /// Step status: visited.
  ///
  /// In en, this message translates to:
  /// **'Visited'**
  String get wizardStepVisited;

  /// Progress text in the step list.
  ///
  /// In en, this message translates to:
  /// **'{complete} of {total} steps complete'**
  String wizardStepsComplete(int complete, int total);

  /// Summary row label.
  ///
  /// In en, this message translates to:
  /// **'Task'**
  String get wizardTask;

  /// Rounds without a task: a note in the Tasks step after the number of rounds was raised, and the problem shown in the summary. rounds is one number or a list such as "7 and 8".
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Round {rounds} needs a task} other{Rounds {rounds} need a task}}'**
  String wizardTasksAdded(int count, String rounds);

  /// Under the note about rounds that need a task.
  ///
  /// In en, this message translates to:
  /// **'You raised the number of rounds in Draw options.'**
  String get wizardTasksAddedBody;

  /// Button that removes the task of every round.
  ///
  /// In en, this message translates to:
  /// **'Clear all tasks'**
  String get wizardTasksClear;

  /// Message after clearing the tasks.
  ///
  /// In en, this message translates to:
  /// **'All tasks cleared.'**
  String get wizardTasksCleared;

  /// Title of a note in the Tasks step.
  ///
  /// In en, this message translates to:
  /// **'Tasks copied from {contest}'**
  String wizardTasksCopied(String contest);

  /// Under the note about copied tasks. A fly-off is the final between the best pilots.
  ///
  /// In en, this message translates to:
  /// **'Check that they suit this contest. For a fly-off you may want different ones.'**
  String get wizardTasksCopiedBody;

  /// Shown in the Tasks step when the number of rounds is not valid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid number of rounds in Draw options first.'**
  String get wizardTasksNeedRounds;

  /// Note in the Tasks step after the number of rounds was lowered and raised again.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Your task for round {rounds} is back} other{Your tasks for rounds {rounds} are back}}'**
  String wizardTasksRestored(int count, String rounds);

  /// Note on the card of a selected discipline whose rounds each have a task.
  ///
  /// In en, this message translates to:
  /// **'Adds a Tasks step after Draw options'**
  String get wizardTasksStepAdded;

  /// Button on the message after clearing the tasks; brings them back.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get wizardTasksUndo;

  /// Team count in the summary.
  ///
  /// In en, this message translates to:
  /// **'{count} count for team score'**
  String wizardTeamCount(String count);

  /// Helper for team pilot count.
  ///
  /// In en, this message translates to:
  /// **'Best N pilots per team make the team score.'**
  String get wizardTeamPilotCountHelper;

  /// Field label for team pilot count.
  ///
  /// In en, this message translates to:
  /// **'Pilots counted for team score *'**
  String get wizardTeamPilotCountLabel;

  /// Setting label for team protection.
  ///
  /// In en, this message translates to:
  /// **'Team protection'**
  String get wizardTeamProtection;

  /// Note when teams turned on.
  ///
  /// In en, this message translates to:
  /// **'Team protection is now available in Draw options. It keeps teammates out of the same group.'**
  String get wizardTeamProtectionAvailable;

  /// Description for team protection when teams on.
  ///
  /// In en, this message translates to:
  /// **'Keeps teammates out of the same group. Needs at least as many groups as your largest team has pilots ({count}).'**
  String wizardTeamProtectionDesc(int count);

  /// Description for team protection when teams off.
  ///
  /// In en, this message translates to:
  /// **'Keeps teammates out of the same group.'**
  String get wizardTeamProtectionDescOff;

  /// Message after setting team.
  ///
  /// In en, this message translates to:
  /// **'Team set for {count} participants.'**
  String wizardTeamSet(int count);

  /// Summary row label.
  ///
  /// In en, this message translates to:
  /// **'Teams'**
  String get wizardTeams;

  /// Summary section title.
  ///
  /// In en, this message translates to:
  /// **'Teams and classes'**
  String get wizardTeamsClasses;

  /// Note title when teams off.
  ///
  /// In en, this message translates to:
  /// **'Teams are off'**
  String get wizardTeamsOffNote;

  /// Note body when teams off.
  ///
  /// In en, this message translates to:
  /// **'Turn on Teams in Participant options to use team protection.'**
  String get wizardTeamsOffNoteBody;

  /// Message after turning off teams.
  ///
  /// In en, this message translates to:
  /// **'Teams turned off. Team assignments and non-pilots were removed.'**
  String get wizardTeamsTurnedOff;

  /// Table label in discipline card.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get wizardTimeLabel;

  /// Helper for time zone when unset.
  ///
  /// In en, this message translates to:
  /// **'Defaults from the country, else this device’s time zone.'**
  String get wizardTimeZoneDefault;

  /// Label for the time zone picker.
  ///
  /// In en, this message translates to:
  /// **'Time zone'**
  String get wizardTimeZoneLabel;

  /// Confirm label in the turn-off-teams dialog.
  ///
  /// In en, this message translates to:
  /// **'Turn off and remove'**
  String get wizardTurnOffAndRemove;

  /// Title of the turn-off-teams dialog.
  ///
  /// In en, this message translates to:
  /// **'Turn off teams?'**
  String get wizardTurnOffTeams;

  /// Item in the turn-off-teams dialog.
  ///
  /// In en, this message translates to:
  /// **'Team assignments are removed from {count} participant{plural} ({teams} team{teamPlural}).'**
  String wizardTurnOffTeamsAssignments(
    int count,
    String plural,
    int teams,
    String teamPlural,
  );

  /// Item in the turn-off-teams dialog.
  ///
  /// In en, this message translates to:
  /// **'Check the group size in Draw options. Team protection no longer sets a minimum.'**
  String get wizardTurnOffTeamsGroupSize;

  /// Item in the turn-off-teams dialog.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 participant who isn’t a pilot is removed from the contest.} other{{count} participants who aren’t pilots are removed from the contest.}}'**
  String wizardTurnOffTeamsNonPilots(int count);

  /// Action text on a contest tile.
  ///
  /// In en, this message translates to:
  /// **'Use'**
  String get wizardUse;

  /// Confirm button in the choose-pilots dialog.
  ///
  /// In en, this message translates to:
  /// **'Use these pilots'**
  String get wizardUseThesePilots;

  /// Validation error when no discipline chosen.
  ///
  /// In en, this message translates to:
  /// **'Choose a discipline.'**
  String get wizardValidationChooseDiscipline;

  /// Validation error when end is before start.
  ///
  /// In en, this message translates to:
  /// **'End date can’t be before the start date ({start}).'**
  String wizardValidationEndDateBeforeStart(String start);

  /// Validation error for invalid end date.
  ///
  /// In en, this message translates to:
  /// **'Use a date like Nov 15, 2026.'**
  String get wizardValidationEndDateFormat;

  /// Validation error for empty end date.
  ///
  /// In en, this message translates to:
  /// **'Enter an end date.'**
  String get wizardValidationEnterEndDate;

  /// Validation error for empty name.
  ///
  /// In en, this message translates to:
  /// **'Enter a contest name.'**
  String get wizardValidationEnterName;

  /// Validation error for empty start date.
  ///
  /// In en, this message translates to:
  /// **'Enter a start date.'**
  String get wizardValidationEnterStartDate;

  /// Validation error for empty venue.
  ///
  /// In en, this message translates to:
  /// **'Enter the venue or host club.'**
  String get wizardValidationEnterVenue;

  /// Validation error for too many groups.
  ///
  /// In en, this message translates to:
  /// **'Use {max} or fewer so every group has at least 2 scoring pilots.'**
  String wizardValidationGroupsMax(int max);

  /// Validation error for too few groups.
  ///
  /// In en, this message translates to:
  /// **'Team protection needs at least {min} groups.'**
  String wizardValidationGroupsMin(int min);

  /// Validation error for second drop.
  ///
  /// In en, this message translates to:
  /// **'Must be after round {round}.'**
  String wizardValidationMustBeAfterRound(int round);

  /// Error under Groups per round, and in the summary at the top of the step.
  ///
  /// In en, this message translates to:
  /// **'No number of groups works with team protection. Turn it off, change the teams or add pilots.'**
  String get wizardValidationProtectionImpossible;

  /// Error when far too many rounds are entered.
  ///
  /// In en, this message translates to:
  /// **'Enter {max} rounds or fewer.'**
  String wizardValidationRoundsMax(int max);

  /// Validation error for seeded rounds.
  ///
  /// In en, this message translates to:
  /// **'Enter 1 or more.'**
  String get wizardValidationSeededRounds;

  /// Validation error for invalid start date.
  ///
  /// In en, this message translates to:
  /// **'Use a date like Nov 14, 2026.'**
  String get wizardValidationStartDateFormat;

  /// Validation error for non-positive integer.
  ///
  /// In en, this message translates to:
  /// **'Enter a whole number above 0.'**
  String get wizardValidationWholeNumber;

  /// Helper text for venue.
  ///
  /// In en, this message translates to:
  /// **'Field name or host club as it should appear on results.'**
  String get wizardVenueHelper;

  /// Summary row label.
  ///
  /// In en, this message translates to:
  /// **'Venue / host'**
  String get wizardVenueHost;

  /// Field label for venue.
  ///
  /// In en, this message translates to:
  /// **'Venue / host *'**
  String get wizardVenueLabel;

  /// Summary row label.
  ///
  /// In en, this message translates to:
  /// **'Visibility'**
  String get wizardVisibility;

  /// Label for local contests (web).
  ///
  /// In en, this message translates to:
  /// **'Your contests'**
  String get wizardYourContests;

  /// Refresh button of a rejected in-place action.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get workspaceActionRefresh;

  /// Undo button of an in-place action.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get workspaceActionUndo;

  /// What locking administration reaches.
  ///
  /// In en, this message translates to:
  /// **'Locking blocks changes to configuration, participants, the matrix and scores.'**
  String get workspaceAdminLockScope;

  /// Current value when administration is locked.
  ///
  /// In en, this message translates to:
  /// **'Locked'**
  String get workspaceAdminLocked;

  /// What unlocking administration reaches.
  ///
  /// In en, this message translates to:
  /// **'Unlocking allows changes to configuration, participants, the matrix and scores again.'**
  String get workspaceAdminUnlockScope;

  /// Current value when administration is unlocked.
  ///
  /// In en, this message translates to:
  /// **'Unlocked'**
  String get workspaceAdminUnlocked;

  /// Current value when the contest is archived.
  ///
  /// In en, this message translates to:
  /// **'Archived'**
  String get workspaceArchiveArchived;

  /// Label of the archive button.
  ///
  /// In en, this message translates to:
  /// **'Archive contest'**
  String get workspaceArchiveButton;

  /// Current value when the contest is not archived.
  ///
  /// In en, this message translates to:
  /// **'Not archived'**
  String get workspaceArchiveNotArchived;

  /// What the archive control reaches.
  ///
  /// In en, this message translates to:
  /// **'Archiving moves a contest out of the way on this installation.'**
  String get workspaceArchiveScope;

  /// Why the archive button is disabled.
  ///
  /// In en, this message translates to:
  /// **'Archiving is not available yet: the server has no archive action.'**
  String get workspaceArchiveUnavailable;

  /// Confirmation line of the needs-attention empty state when the sync status is known and everything has synced.
  ///
  /// In en, this message translates to:
  /// **'Every finished round has all its scores, no review requests are open, and everything has synced.'**
  String get workspaceAttentionEmptySynced;

  /// Confirmation line of the needs-attention empty state when the sync status is not known or not clean.
  ///
  /// In en, this message translates to:
  /// **'Every finished round has all its scores and no review requests are open.'**
  String get workspaceAttentionEmptyText;

  /// Note when a needs-attention source could not be read and there are items.
  ///
  /// In en, this message translates to:
  /// **'This list may be incomplete'**
  String get workspaceAttentionIncomplete;

  /// Loading text of the needs-attention section.
  ///
  /// In en, this message translates to:
  /// **'Checking what needs attention…'**
  String get workspaceAttentionLoading;

  /// Title of the needs-attention card.
  ///
  /// In en, this message translates to:
  /// **'Needs attention'**
  String get workspaceAttentionTitle;

  /// Note when needs-attention could not be worked out at all.
  ///
  /// In en, this message translates to:
  /// **'Needs attention could not be worked out'**
  String get workspaceAttentionUnknown;

  /// Offline banner on a native installation that keeps local data.
  ///
  /// In en, this message translates to:
  /// **'Offline. Scoring and the other controls keep working on this device and sync when you\'re back. Publishing, visibility and delisting need a connection.'**
  String get workspaceBannerOfflineLocal;

  /// Offline banner on the web build, which keeps no local data.
  ///
  /// In en, this message translates to:
  /// **'Offline. Changes can\'t be saved until you\'re back online; what is on screen may be out of date.'**
  String get workspaceBannerOfflineNoLocal;

  /// Banner after a rejected change.
  ///
  /// In en, this message translates to:
  /// **'Your change to {change} wasn\'t applied. This page is out of date.'**
  String workspaceBannerStaleChange(String change);

  /// Action of the stale-change banner.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get workspaceBannerStaleRefresh;

  /// Action of the unreachable-server banner.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get workspaceBannerTryAgain;

  /// Banner when the server is unreachable but a local copy is shown.
  ///
  /// In en, this message translates to:
  /// **'Can\'t reach the Soar Score server. Showing this device\'s copy from {copyTime}. Scoring still works here and will sync; publishing, visibility and delisting are off until the server is back.'**
  String workspaceBannerUnreachable(String copyTime);

  /// Failed text of the setup-checklist section.
  ///
  /// In en, this message translates to:
  /// **'The setup checklist could not be loaded.'**
  String get workspaceChecklistLoadFailed;

  /// Loading text of the setup-checklist section.
  ///
  /// In en, this message translates to:
  /// **'Loading the setup checklist…'**
  String get workspaceChecklistLoading;

  /// Heading of the optional checklist rows.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get workspaceChecklistOptional;

  /// Note beside the optional heading.
  ///
  /// In en, this message translates to:
  /// **'Not needed to run the contest'**
  String get workspaceChecklistOptionalNote;

  /// Title of the setup-checklist card.
  ///
  /// In en, this message translates to:
  /// **'Setup checklist'**
  String get workspaceChecklistTitle;

  /// Note in the complete dialog when nothing is open.
  ///
  /// In en, this message translates to:
  /// **'Every flight has a score and every round has been flown.'**
  String get workspaceCompleteAllClear;

  /// Body of the complete-contest dialog.
  ///
  /// In en, this message translates to:
  /// **'Completing closes participant scoring and ends results hiding. There is no way back to Running. Authorized score corrections stay possible.'**
  String get workspaceCompleteBody;

  /// Confirm button of the complete-contest dialog.
  ///
  /// In en, this message translates to:
  /// **'Complete contest'**
  String get workspaceCompleteButton;

  /// Warning in the Complete contest dialog when fewer than five F3K rounds have a score.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No round has been flown} =1{Only 1 round has been flown} other{Only {count} rounds have been flown}}'**
  String workspaceCompleteFewRounds(int count);

  /// Lifecycle line in the complete-contest dialog.
  ///
  /// In en, this message translates to:
  /// **'Lifecycle: Running → Completed'**
  String get workspaceCompleteLifecycle;

  /// Open item: flights without a score.
  ///
  /// In en, this message translates to:
  /// **'• {count} {word} no score'**
  String workspaceCompleteMissingScores(int count, String word);

  /// What completing the contest reaches.
  ///
  /// In en, this message translates to:
  /// **'Completing ends the contest: scoring closes and the results are final.'**
  String get workspaceCompleteScope;

  /// Note in the complete dialog when the scores could not be read.
  ///
  /// In en, this message translates to:
  /// **'The scores could not be loaded, so the missing scores and unflown rounds are not listed.'**
  String get workspaceCompleteScoresUnknown;

  /// Heading above the open items in the complete dialog.
  ///
  /// In en, this message translates to:
  /// **'Still open:'**
  String get workspaceCompleteStillOpen;

  /// Title of the complete-contest dialog.
  ///
  /// In en, this message translates to:
  /// **'Complete contest?'**
  String get workspaceCompleteTitle;

  /// Open item: rounds nobody flew.
  ///
  /// In en, this message translates to:
  /// **'• {word} {rounds} not flown'**
  String workspaceCompleteUnflownRounds(String word, String rounds);

  /// Title of the administration control card.
  ///
  /// In en, this message translates to:
  /// **'Administration'**
  String get workspaceControlAdministration;

  /// Title of the archive control card.
  ///
  /// In en, this message translates to:
  /// **'Archive'**
  String get workspaceControlArchive;

  /// Placeholder under a control card that has no widget yet.
  ///
  /// In en, this message translates to:
  /// **'{label} goes here'**
  String workspaceControlGoesHere(String label);

  /// Title of the lifecycle control card.
  ///
  /// In en, this message translates to:
  /// **'Lifecycle'**
  String get workspaceControlLifecycle;

  /// Prefix of the current value in a control card.
  ///
  /// In en, this message translates to:
  /// **'Now: '**
  String get workspaceControlNow;

  /// Title of the publication control card.
  ///
  /// In en, this message translates to:
  /// **'Publication'**
  String get workspaceControlPublication;

  /// Title of the overall-results control card.
  ///
  /// In en, this message translates to:
  /// **'Overall results'**
  String get workspaceControlResults;

  /// Title of the participant-scoring control card.
  ///
  /// In en, this message translates to:
  /// **'Participant scoring'**
  String get workspaceControlScoring;

  /// Label of the dates fact.
  ///
  /// In en, this message translates to:
  /// **'Dates'**
  String get workspaceFactsDates;

  /// Label of the host fact.
  ///
  /// In en, this message translates to:
  /// **'Host'**
  String get workspaceFactsHost;

  /// Label of the location fact.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get workspaceFactsLocation;

  /// Label of the time-zone fact.
  ///
  /// In en, this message translates to:
  /// **'Timezone'**
  String get workspaceFactsTimezone;

  /// Title of the contest-facts details.
  ///
  /// In en, this message translates to:
  /// **'Contest'**
  String get workspaceFactsTitle;

  /// Body of the load-failed state.
  ///
  /// In en, this message translates to:
  /// **'{message} Nothing has changed.'**
  String workspaceLoadFailedBody(String message);

  /// Action of the load-failed state.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get workspaceLoadFailedRetry;

  /// Title of the load-failed state.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load this contest'**
  String get workspaceLoadFailedTitle;

  /// Semantics label of the loading skeleton.
  ///
  /// In en, this message translates to:
  /// **'Loading contest'**
  String get workspaceLoadingLabel;

  /// Body of the lock-administration dialog.
  ///
  /// In en, this message translates to:
  /// **'The contest can still be viewed and published. Locking does not complete it or close participant scoring.'**
  String get workspaceLockBody;

  /// Confirm button of the lock dialog.
  ///
  /// In en, this message translates to:
  /// **'Lock administration'**
  String get workspaceLockButton;

  /// Rejected-change item: configuration.
  ///
  /// In en, this message translates to:
  /// **'• Contest configuration'**
  String get workspaceLockConfigItem;

  /// Lifecycle line in the lock dialog.
  ///
  /// In en, this message translates to:
  /// **'Administration: Unlocked → Locked'**
  String get workspaceLockLifecycle;

  /// Rejected-change item: the matrix.
  ///
  /// In en, this message translates to:
  /// **'• The matrix and its assignments'**
  String get workspaceLockMatrixItem;

  /// Rejected-change item: participants and roles.
  ///
  /// In en, this message translates to:
  /// **'• Participants and their roles'**
  String get workspaceLockParticipantsItem;

  /// Intro of the rejected-changes list in the lock dialog.
  ///
  /// In en, this message translates to:
  /// **'While locked, these changes are rejected:'**
  String get workspaceLockRejected;

  /// Rejected-change item: scores.
  ///
  /// In en, this message translates to:
  /// **'• Scores'**
  String get workspaceLockScoresItem;

  /// Title of the lock-administration dialog.
  ///
  /// In en, this message translates to:
  /// **'Lock administration?'**
  String get workspaceLockTitle;

  /// Failed text of the next-step section.
  ///
  /// In en, this message translates to:
  /// **'The next step could not be worked out.'**
  String get workspaceNextStepFailed;

  /// Loading text of the next-step section.
  ///
  /// In en, this message translates to:
  /// **'Working out the next step…'**
  String get workspaceNextStepLoading;

  /// Note in the next-step card when part of the facts failed.
  ///
  /// In en, this message translates to:
  /// **'Some information could not be loaded.'**
  String get workspaceNextStepUnavailable;

  /// Snackbar when a transition has no API client.
  ///
  /// In en, this message translates to:
  /// **'No API client is available.'**
  String get workspaceNoApiClient;

  /// Action of the not-found state.
  ///
  /// In en, this message translates to:
  /// **'Back to Contests'**
  String get workspaceNotFoundBack;

  /// Body of the not-found state.
  ///
  /// In en, this message translates to:
  /// **'This link doesn\'t match a contest on this device or the server. It may have been deleted, or the link is incomplete.'**
  String get workspaceNotFoundBody;

  /// Title of the not-found state.
  ///
  /// In en, this message translates to:
  /// **'Contest not found'**
  String get workspaceNotFoundTitle;

  /// Retry button in a workspace section placeholder.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get workspaceRetry;

  /// What closing scoring reaches.
  ///
  /// In en, this message translates to:
  /// **'Closing stops pilots and helpers from entering their own scores.'**
  String get workspaceScoringCloseScope;

  /// Current value when participant scoring is closed.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get workspaceScoringClosed;

  /// Current value when participant scoring is open.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get workspaceScoringOpen;

  /// What opening scoring reaches.
  ///
  /// In en, this message translates to:
  /// **'Opening lets pilots and helpers enter their own scores.'**
  String get workspaceScoringOpenScope;

  /// Label of the recent-activity section.
  ///
  /// In en, this message translates to:
  /// **'Recent activity'**
  String get workspaceSectionActivity;

  /// Label of the needs-attention section.
  ///
  /// In en, this message translates to:
  /// **'Needs attention'**
  String get workspaceSectionAttention;

  /// Label of the setup-checklist section.
  ///
  /// In en, this message translates to:
  /// **'Setup checklist'**
  String get workspaceSectionChecklist;

  /// Label of the contest-controls section.
  ///
  /// In en, this message translates to:
  /// **'Contest controls'**
  String get workspaceSectionControls;

  /// Label of the contest-facts section.
  ///
  /// In en, this message translates to:
  /// **'Contest facts'**
  String get workspaceSectionFacts;

  /// Placeholder under a section that has no widget yet.
  ///
  /// In en, this message translates to:
  /// **'{label} goes here'**
  String workspaceSectionGoesHere(String label);

  /// Label of the pilot-invitations section.
  ///
  /// In en, this message translates to:
  /// **'Pilot invitations'**
  String get workspaceSectionInvitations;

  /// Label of the next-step section.
  ///
  /// In en, this message translates to:
  /// **'Next step'**
  String get workspaceSectionNextStep;

  /// Label of the round-progress section.
  ///
  /// In en, this message translates to:
  /// **'Round progress'**
  String get workspaceSectionProgress;

  /// Title of the status summary card.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get workspaceStatusTitle;

  /// Snackbar after dismissing a completion suggestion.
  ///
  /// In en, this message translates to:
  /// **'Suggestion dismissed. It returns if another 48 hours pass without scores.'**
  String get workspaceSuggestionDismissed;

  /// Title and button of the workspace's next step when an F3K round has no task.
  ///
  /// In en, this message translates to:
  /// **'Choose tasks'**
  String get workspaceTasksChoose;

  /// Text of the Choose tasks next step while administration is locked.
  ///
  /// In en, this message translates to:
  /// **'Administration is locked, so tasks can’t change until you unlock it.'**
  String get workspaceTasksLocked;

  /// Text of the Choose tasks next step and checklist row before the draw.
  ///
  /// In en, this message translates to:
  /// **'Every round needs a task before the matrix can be drawn. Choose them on the Matrix page.'**
  String get workspaceTasksNeeded;

  /// Sentence in the Draw the matrix next step of an F3K contest.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 round, with a task.} other{{count} rounds, all with a task.}}'**
  String workspaceTasksReady(int count);

  /// Detail of the setup checklist row when every round has a task.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 round} other{{count} rounds}}'**
  String workspaceTasksRounds(int count);

  /// Note beside Unlock administration when the next step is choosing tasks.
  ///
  /// In en, this message translates to:
  /// **'Then choose tasks.'**
  String get workspaceTasksThen;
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
      <String>['de', 'en', 'es', 'fr', 'it'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'fr':
      return AppLocalizationsFr();
    case 'it':
      return AppLocalizationsIt();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
