// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get aboutHeading => 'About';

  @override
  String get aboutLicencesOnThisDevice => 'Licences on this device';

  @override
  String get aboutLicencesOnThisDeviceHint =>
      'Works without a network connection';

  @override
  String get aboutLinkFailed =>
      'Could not open the link. Check your network connection and try again.';

  @override
  String get aboutOpenSourceLicences => 'Open source licences';

  @override
  String get aboutOpenSourceLicencesHint =>
      'Opens the list on the RC Soar Score website';

  @override
  String get aboutPrivacyPolicy => 'Privacy Policy';

  @override
  String get aboutSourceCode => 'Source code (AGPL-3.0)';

  @override
  String get aboutSupport => 'Get support';

  @override
  String get aboutTermsOfService => 'Terms of Service';

  @override
  String get accountSyncIntro =>
      'Decisions your devices could not make on their own wait here.';

  @override
  String activityActorAccount(String id) {
    return 'Account $id';
  }

  @override
  String get activityActorSystem => 'System';

  @override
  String get activityActorYou => 'You';

  @override
  String activityCloseScoring(String actor) {
    String _temp0 = intl.Intl.selectLogic(actor, {
      'you': 'You closed participant scoring',
      'other': 'Participant scoring was closed',
    });
    return '$_temp0';
  }

  @override
  String activityComplete(String actor) {
    String _temp0 = intl.Intl.selectLogic(actor, {
      'you': 'You completed the contest. Participant scoring closed.',
      'other': 'The contest was completed. Participant scoring closed.',
    });
    return '$_temp0';
  }

  @override
  String activityConfigurationSaved(String actor) {
    String _temp0 = intl.Intl.selectLogic(actor, {
      'you': 'You saved the contest configuration',
      'other': 'The contest configuration was saved',
    });
    return '$_temp0';
  }

  @override
  String get activityEmpty => 'Nothing has happened yet';

  @override
  String get activityFailed => 'Recent activity could not be loaded.';

  @override
  String get activityFilterAll => 'Everything';

  @override
  String get activityFilterConfiguration => 'Configuration';

  @override
  String get activityFilterContest => 'Contest and pilots';

  @override
  String get activityFilterLabel => 'Show';

  @override
  String get activityFilterMatrix => 'Matrix';

  @override
  String get activityFilterPublication => 'Publication';

  @override
  String get activityFilterScores => 'Score corrections';

  @override
  String get activityHeading => 'Recent activity';

  @override
  String get activityLoading => 'Loading recent activity…';

  @override
  String activityLock(String actor) {
    String _temp0 = intl.Intl.selectLogic(actor, {
      'you': 'You locked administration',
      'other': 'Administration was locked',
    });
    return '$_temp0';
  }

  @override
  String activityMatrixDrawn(String actor) {
    String _temp0 = intl.Intl.selectLogic(actor, {
      'you': 'You drew the matrix',
      'other': 'The matrix was drawn',
    });
    return '$_temp0';
  }

  @override
  String activityOpenScoring(String actor) {
    String _temp0 = intl.Intl.selectLogic(actor, {
      'you': 'You opened participant scoring',
      'other': 'Participant scoring was opened',
    });
    return '$_temp0';
  }

  @override
  String get activityPageEmpty => 'Nothing has happened yet';

  @override
  String get activityPageEmptyFiltered => 'No activity of this kind';

  @override
  String get activityPageEmptyFilteredBody =>
      'Choose another kind, or show everything.';

  @override
  String get activityPageEnd => 'That is everything';

  @override
  String get activityPageFailed => 'Activity could not be loaded';

  @override
  String get activityPageIncomplete =>
      'Published results could not be loaded, so publications may be missing from this list.';

  @override
  String get activityPageIntro =>
      'Everything the contest\'s directors did, newest first. Times are in the contest\'s time zone.';

  @override
  String get activityPageLoadMore => 'Load more';

  @override
  String get activityPageLoading => 'Loading activity…';

  @override
  String get activityPageMoreFailed => 'More activity could not be loaded.';

  @override
  String get activityPageNotFound => 'This contest was not found';

  @override
  String get activityPageOffline =>
      'You are offline. Showing what was loaded; Retry works once you are back online.';

  @override
  String get activityPageShowEverything => 'Show everything';

  @override
  String activityPilotReinstated(String actor, String pilot) {
    String _temp0 = intl.Intl.selectLogic(pilot, {
      'none': 'a pilot',
      'other': 'pilot $pilot',
    });
    String _temp1 = intl.Intl.selectLogic(pilot, {
      'none': 'A pilot',
      'other': 'Pilot $pilot',
    });
    String _temp2 = intl.Intl.selectLogic(actor, {
      'you': 'You reinstated $_temp0',
      'other': '$_temp1 was reinstated',
    });
    return '$_temp2';
  }

  @override
  String activityPilotRetired(String actor, String pilot, int round) {
    String _temp0 = intl.Intl.selectLogic(pilot, {
      'none': 'a pilot',
      'other': 'pilot $pilot',
    });
    String _temp1 = intl.Intl.selectLogic(pilot, {
      'none': 'A pilot',
      'other': 'Pilot $pilot',
    });
    String _temp2 = intl.Intl.selectLogic(actor, {
      'you': 'You retired $_temp0 from round $round',
      'other': '$_temp1 was retired from round $round',
    });
    return '$_temp2';
  }

  @override
  String activityPublication(String actor) {
    String _temp0 = intl.Intl.selectLogic(actor, {
      'you': 'You updated the published results',
      'other': 'The published results were updated',
    });
    return '$_temp0';
  }

  @override
  String get activityRetry => 'Retry';

  @override
  String activityScoreCorrected(String actor, String pilot, int round) {
    String _temp0 = intl.Intl.selectLogic(pilot, {
      'none': 'a pilot',
      'other': 'pilot $pilot',
    });
    String _temp1 = intl.Intl.selectLogic(pilot, {
      'none': 'a pilot',
      'other': 'pilot $pilot',
    });
    String _temp2 = intl.Intl.selectLogic(actor, {
      'you': 'You corrected a score for $_temp0 in round $round',
      'other': 'A score was corrected for $_temp1 in round $round',
    });
    return '$_temp2';
  }

  @override
  String activityUnlock(String actor) {
    String _temp0 = intl.Intl.selectLogic(actor, {
      'you': 'You unlocked administration',
      'other': 'Administration was unlocked',
    });
    return '$_temp0';
  }

  @override
  String get activityViewAll => 'View all';

  @override
  String get appearanceDescription =>
      'Choose a light or dark look, or follow your device. This is saved on this device for your account and is not shared with other devices.';

  @override
  String get appearanceHeading => 'Appearance';

  @override
  String get cancelButton => 'Cancel';

  @override
  String get cardsAddTeam => 'Add a team';

  @override
  String get cardsAddTeamHint => 'Add a team’s pilots to the selection';

  @override
  String get cardsAutomatic => 'Automatic';

  @override
  String cardsCardSemantics(String pilot) {
    return 'Scoring card, $pilot';
  }

  @override
  String get cardsClearShown => 'Clear shown';

  @override
  String get cardsFourPerPage => 'Four per page';

  @override
  String get cardsGroup => 'Cards';

  @override
  String get cardsHalfPage => 'Half-page cards';

  @override
  String get cardsIncludeRetired => 'Include retired pilots';

  @override
  String get cardsIncludeRetiredHelp =>
      'Retired pilots are marked “Retired” on their cards.';

  @override
  String cardsMarginLabel(String label) {
    return '$label margin';
  }

  @override
  String get cardsMarginStandard => 'Standard';

  @override
  String get cardsMarginStandardHelp => '6.35 mm (¼ in) from the paper’s edge.';

  @override
  String get cardsMarginWide => 'Wide';

  @override
  String get cardsMarginWideHelp =>
      '10 mm from the paper’s edge, for a printer that cuts the cards off.';

  @override
  String get cardsNoCards => 'No cards';

  @override
  String cardsNoPilotMatches(String query) {
    return 'No pilot matches “$query”.';
  }

  @override
  String get cardsNoPilotsYet => 'No pilots in this contest yet.';

  @override
  String get cardsNoRoundsInRange => 'No rounds in range.';

  @override
  String get cardsOptions => 'Options';

  @override
  String cardsPageLabel(int page, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'cards',
      one: 'card',
    );
    return 'Page $page, $count $_temp0';
  }

  @override
  String cardsPilotCount(int count, int total) {
    return '$count of $total selected';
  }

  @override
  String get cardsPilotList => 'Pilot list';

  @override
  String get cardsPilotsHeading => 'Pilots';

  @override
  String get cardsPrefill => 'Pre-fill';

  @override
  String get cardsPrefillHelp =>
      'Prints the scores already entered, so pilots can check them.';

  @override
  String get cardsPrefillUnavailable => 'No scores have been entered yet.';

  @override
  String get cardsQrLabel => 'QR code, scan to enter scores';

  @override
  String get cardsQuarterPage => 'Quarter-page cards';

  @override
  String get cardsRetired => 'Retired';

  @override
  String cardsRetiredLeftOut(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'pilots are',
      one: 'pilot is',
    );
    return '$count retired $_temp0 left out.';
  }

  @override
  String cardsRoundsFitFour(int rounds, int max) {
    return '$rounds rounds fit four to a page (up to $max at 8 mm rows).';
  }

  @override
  String cardsRoundsHalfPage(int rounds, int max) {
    return '$rounds rounds on half-page cards. Up to $max fit.';
  }

  @override
  String cardsRoundsNotFour(int rounds, int max) {
    return '$rounds rounds don’t fit four to a page; using two. Four holds up to $max.';
  }

  @override
  String get cardsRowsUnderEight => 'Rows would be under 8 mm';

  @override
  String get cardsScanToEnter => 'Scan to enter scores';

  @override
  String cardsScoresNotPrintedLead(int count, String rounds) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Scores not printed for rounds $rounds.',
      one: 'Scores not printed for round $rounds.',
    );
    return '$_temp0';
  }

  @override
  String get cardsScoresNotPrintedText =>
      'A re-flight counts there and which flight counts could not be confirmed (the results are being recalculated or could not be read). Open the report again in a moment; blank cards are not affected.';

  @override
  String get cardsSearchPilots => 'Search pilots';

  @override
  String get cardsSelectAll => 'Select all';

  @override
  String get cardsSelectNone => 'Select none';

  @override
  String cardsSelectShown(int count) {
    return 'Select $count shown';
  }

  @override
  String cardsSummary(int cards, int pages) {
    String _temp0 = intl.Intl.pluralLogic(
      cards,
      locale: localeName,
      other: 'cards',
      one: 'card',
    );
    String _temp1 = intl.Intl.pluralLogic(
      pages,
      locale: localeName,
      other: 'pages',
      one: 'page',
    );
    return '$cards $_temp0 · $pages $_temp1';
  }

  @override
  String get cardsTooManyRounds => 'Too many rounds';

  @override
  String cardsTooManyRoundsMessage(int max) {
    return 'This contest has too many rounds for a scoring card. A half-page card holds up to $max rounds at the minimum 8 mm row height.';
  }

  @override
  String get cardsTwoPerPage => 'Two per page';

  @override
  String get cardsUsingFourPerPage => 'Using four per page';

  @override
  String get cardsUsingTwoPerPage => 'Using two per page';

  @override
  String get commonClose => 'Close';

  @override
  String get commonKeepOpen => 'Keep open';

  @override
  String get commonOk => 'OK';

  @override
  String get commonSave => 'Save';

  @override
  String get commonUndo => 'Undo';

  @override
  String get competitionImportCancelReading => 'Cancel';

  @override
  String competitionImportChosenCount(int count) {
    return '$count chosen';
  }

  @override
  String get competitionImportCompleted => 'Mark the contest Completed';

  @override
  String get competitionImportConfirm => 'Import';

  @override
  String get competitionImportContinue => 'Continue';

  @override
  String get competitionImportFailConfigInvalid =>
      'Its settings are not valid for the scoring rules.';

  @override
  String competitionImportFailDrawParticipant(String pilots) {
    return 'Pilots who flew or were drawn were not chosen in the pilot step (GliderScore pilot numbers $pilots). Import again and add them.';
  }

  @override
  String get competitionImportFailNoAccount =>
      'There is no account to own the contest.';

  @override
  String get competitionImportFailNotImportable =>
      'This competition cannot be imported.';

  @override
  String get competitionImportFailOther =>
      'Something went wrong and nothing of this competition was kept.';

  @override
  String get competitionImportFailProfileMissing =>
      'A participant you chose is no longer in your list.';

  @override
  String get competitionImportFailProfileUnavailable =>
      'No scoring rules are available for this class.';

  @override
  String get competitionImportNothingImportable =>
      'This file has no competition that can be imported.';

  @override
  String competitionImportReading(String file) {
    return 'Reading $file…';
  }

  @override
  String get competitionImportReasonClassNotSupportedYet =>
      'This class is not imported yet.';

  @override
  String get competitionImportReasonClassOutOfScope =>
      'Soar Score does not support this class.';

  @override
  String get competitionImportReasonClassUnknown => 'This class is not known.';

  @override
  String get competitionImportReasonConfigInvalid =>
      'The settings of this competition are not valid.';

  @override
  String get competitionImportReasonConfigMissing =>
      'The settings of this competition are missing from the file.';

  @override
  String get competitionImportReasonDateMissing =>
      'This competition has no date.';

  @override
  String competitionImportReasonFlights(String detail) {
    return 'Some scores cannot be turned into Soar Score scores: $detail';
  }

  @override
  String get competitionImportReasonMoved =>
      'A flight was moved to another round in GliderScore. Moved flights cannot be imported.';

  @override
  String get competitionImportReasonNoParticipants =>
      'Nobody in this competition can be imported.';

  @override
  String get competitionImportReasonNoScores =>
      'The scores of this competition are not in the file.';

  @override
  String get competitionImportReasonOther =>
      'This competition cannot be imported.';

  @override
  String get competitionImportReasonReflights =>
      'This competition has a re-flight that does not cover a whole group. Those cannot be imported.';

  @override
  String get competitionImportReasonRounds =>
      'The rounds or flights of this competition are not in a form that can be imported.';

  @override
  String get competitionImportRefuseConfirm =>
      'The contest was changed in Soar Score. Confirm the replace and try again.';

  @override
  String get competitionImportRefuseNotRestorable =>
      'The contest to replace is not one made by an import.';

  @override
  String competitionImportRowFlights(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count scored flights',
      one: '1 scored flight',
      zero: 'no scored flights',
    );
    return '$_temp0';
  }

  @override
  String get competitionImportSelectNone => 'Select none';

  @override
  String get competitionImportSummaryCheck =>
      'Soar Score recalculates every flight and compares it with GliderScore\'s score. If one differs, nothing of that competition is kept.';

  @override
  String get competitionImportWarningDrops =>
      'The dropped rounds of this competition differ from the FAI rule for the class. The contest keeps GliderScore\'s setting.';

  @override
  String competitionImportWarningLanding(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count landing values are not in the landing table and are left out.',
      one: '1 landing value is not in the landing table and is left out.',
    );
    return '$_temp0';
  }

  @override
  String competitionImportWarningReflights(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count re-flights are imported as extra groups after the regular groups of their rounds.',
      one: '1 re-flight is imported as an extra group after the regular groups of its round.',
    );
    return '$_temp0';
  }

  @override
  String competitionImportWarningRestart(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count flights have a motor restart that GliderScore did not count. Their scores are kept.',
      one: '1 flight has a motor restart that GliderScore did not count. Its score is kept.',
    );
    return '$_temp0';
  }

  @override
  String competitionImportWarningRetirement(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count pilots are marked retired. The round they retired from is taken from their last score.',
      one: '1 pilot is marked retired. The round they retired from is taken from their last score.',
    );
    return '$_temp0';
  }

  @override
  String get competitionImportWarningTeamNames =>
      'Teams are named Team 1, Team 2 and so on, because GliderScore has no team names. You can rename them afterwards.';

  @override
  String competitionImportWarningUnflown(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rounds have flights without a score.',
      one: '1 round has flights without a score.',
    );
    return '$_temp0';
  }

  @override
  String get competitionImportWarningWorkingTime =>
      'GliderScore records no working time for this class. The contest uses the FAI working time of 9:00.';

  @override
  String competitionImportWarningZero(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count flights have no time, landing or penalty and are imported as zeros.',
      one:
          '1 flight has no time, landing or penalty and is imported as a zero.',
    );
    return '$_temp0';
  }

  @override
  String get configActionClosing => 'Closing the app';

  @override
  String get configActionLeaving => 'Leaving';

  @override
  String get configAdminLockedBody =>
      'The configuration is read-only while administration is locked. Unlock it from the Workspace.';

  @override
  String get configAdminLockedTitle => 'Administration is locked';

  @override
  String configBarErrorItem(String label, String value) {
    return '$label: $value';
  }

  @override
  String configBarFixErrors(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count errors',
      one: '1 error',
    );
    return 'Fix $_temp0 to save';
  }

  @override
  String get configBarMatrixChip => 'Makes the drawn matrix out of date';

  @override
  String get configBarNoEffectChip => 'No effect on the matrix or results';

  @override
  String get configBarRecalcChip => 'Recalculates all results';

  @override
  String get configBarRetry => 'Retry';

  @override
  String get configBarSaveFailed => 'Couldn’t save the configuration';

  @override
  String configBarSaveFailedSub(String error) {
    return '$error Every value you entered is kept.';
  }

  @override
  String get configBarSaveShort => 'Saving…';

  @override
  String get configBarSaving => 'Saving configuration…';

  @override
  String get configBarSavingLocked =>
      'The page is locked until the save finishes.';

  @override
  String get configBarSavingProgress => 'Saving configuration';

  @override
  String configBarSettingsNeedFixing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count settings need',
      one: '1 setting needs',
    );
    return '$_temp0 fixing before you can save';
  }

  @override
  String configBarUnsaved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count unsaved changes',
      one: '1 unsaved change',
    );
    return '$_temp0';
  }

  @override
  String get configBarUnsavedLabel => 'Unsaved changes';

  @override
  String get configBlockedTeamProtection =>
      'Not available while team protection is on. Seeded groups are formed by score, so teammates may have to fly together.';

  @override
  String get configChangeInWorkspace => 'Change in Workspace';

  @override
  String get configChangesDiscarded => 'Changes discarded.';

  @override
  String get configChipError => 'Error';

  @override
  String get configChipHouseRule => 'House rule';

  @override
  String get configChipUnsaved => 'Unsaved';

  @override
  String get configCloseAndDiscard => 'Close and discard';

  @override
  String get configCompletedBody =>
      'The configuration is read-only. Only score corrections remain, and those are made on the Scoring page.';

  @override
  String get configCompletedTitle => 'Contest completed';

  @override
  String configDefaultMatches(String label) {
    return 'Every option matches the $label';
  }

  @override
  String get configDetailsSaved => 'Contest details saved.';

  @override
  String get configDiscardAndLeave => 'Discard and leave';

  @override
  String get configDrawPurposeTasks =>
      'How the Matrix page puts pilots into groups, and the task of each round.';

  @override
  String get configFixTurnOffTeamProtection => 'Turn off team protection';

  @override
  String get configFixedChip => 'Fixed';

  @override
  String configFixedChipSemantics(String reason) {
    return 'Fixed: $reason';
  }

  @override
  String get configGoToMatrix => 'Go to matrix';

  @override
  String get configGoToWorkspace => 'Go to Workspace';

  @override
  String configHouseRules(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count house rules',
      one: '1 house rule',
    );
    return '$_temp0';
  }

  @override
  String get configKeepEditing => 'Keep editing';

  @override
  String get configLandingChange => 'Change table';

  @override
  String get configLandingChoose => 'Choose table';

  @override
  String get configLandingEntries => 'Entries';

  @override
  String configLandingEntriesCount(int count) {
    return '$count entries';
  }

  @override
  String configLandingEntriesLabel(String name) {
    return '$name entries';
  }

  @override
  String get configLandingHideEntries => 'Hide entries';

  @override
  String get configLandingKeyHeaderFeet => 'Distance (ft)';

  @override
  String get configLandingKeyHeaderMeters => 'Distance (m)';

  @override
  String get configLandingKeyHeaderPoints => 'Landing key';

  @override
  String get configLandingNoEntries => 'No entries';

  @override
  String get configLandingNoTable =>
      'No landing table chosen. Scorers can’t record landing bonuses until one is set.';

  @override
  String get configLandingNone => 'None';

  @override
  String configLandingNotDefault(
    String defaultLabel,
    String name,
    String unit,
  ) {
    return 'Not the $defaultLabel ($name). That’s fine; any table works for any discipline. The unit is $unit.';
  }

  @override
  String get configLandingOutdatesMatrix =>
      'Saving makes the drawn matrix out of date.';

  @override
  String get configLandingPointsRange => 'Points range';

  @override
  String configLandingPointsRangeValue(int low, int high) {
    return '$low–$high points';
  }

  @override
  String configLandingSaved(String name) {
    return 'Saved: $name';
  }

  @override
  String get configLandingShowEntries => 'Show entries';

  @override
  String get configLandingUnit => 'Unit';

  @override
  String configLeaveBody(
    int count,
    String changes,
    String sections,
    String action,
  ) {
    return 'You have $count unsaved $changes in $sections. $action discards them.';
  }

  @override
  String get configLeaveTitle => 'Leave without saving?';

  @override
  String get configLoadFailed => 'The configuration could not be loaded.';

  @override
  String get configLoading => 'Loading the configuration';

  @override
  String get configMatrixReadiness => 'Matrix readiness';

  @override
  String get configNotSavedBody =>
      'This contest has no saved configuration, and its discipline can’t be chosen on this page. Create the contest again with the New contest wizard to set one.';

  @override
  String get configNotSavedTitle => 'Configuration not saved yet';

  @override
  String configNoteCleared(String label, String saved) {
    return '$label ($saved) is hidden and will be cleared when you save.';
  }

  @override
  String configNoteDropOne(String round1) {
    return 'Drop the worst round after round $round1.';
  }

  @override
  String configNoteDropTwo(String round1, String round2) {
    return 'Drop the worst round after round $round1, and a second after round $round2.';
  }

  @override
  String get configNoteDropsChecked =>
      'Checked against the rounds drawn on the Matrix page.';

  @override
  String configNoteDuration(String display, int seconds) {
    return 'Entered as minutes:seconds. $display = $seconds s.';
  }

  @override
  String configNoteExample(String result, String mode) {
    return 'Example: 987.654 → $result $mode';
  }

  @override
  String configNoteHouseRule(String label, String official, String seconds) {
    return '$label: $official$seconds.';
  }

  @override
  String get configNoteMotorRestart =>
      'A round with a motor restart can’t be dropped (Motor restart mode: Allowed, not dropped).';

  @override
  String get configNoteNoDrops => 'No rounds are dropped.';

  @override
  String get configNoteNumbersFixed =>
      'Numbers assigned at the draw don’t change.';

  @override
  String get configNoteRecalculates => 'Saving recalculates all results.';

  @override
  String configNoteResetTo(String label) {
    return 'Reset to $label';
  }

  @override
  String get configNoteRounded => '(rounded)';

  @override
  String configNoteSaved(String value) {
    return 'Saved: $value';
  }

  @override
  String get configNoteTeamProtectionSeeded =>
      'Not available with Seeded Man on Man. Seeded groups are formed by score, so teammates may have to fly together.';

  @override
  String get configNoteTeamProtectionSize =>
      'Groups per round, set on the Matrix page, must be at least the size of the largest team.';

  @override
  String get configNoteTruncated => '(truncated)';

  @override
  String get configNoteUseManOnMan => 'Use Man on Man instead';

  @override
  String get configOpenLandings => 'Open Landings';

  @override
  String get configOpenParticipants => 'Open Participants';

  @override
  String get configParticipantsEditedThere => 'Participants are edited there.';

  @override
  String configParticipantsMinPilotsNote(int count) {
    return 'A matrix needs at least 2 scoring pilots. This contest has $count.';
  }

  @override
  String get configParticipantsOther => 'Other participants';

  @override
  String get configParticipantsScoringPilots => 'Scoring pilots';

  @override
  String get configParticipantsTeams => 'Teams';

  @override
  String get configSaveConfirm => 'Save configuration';

  @override
  String get configSaveMatrixHead => 'The drawn matrix becomes out of date';

  @override
  String configSaveMatrixRevision(int revision) {
    return ' (revision $revision)';
  }

  @override
  String configSaveMatrixText(String names, String revision) {
    return '$names changed. The drawn matrix$revision no longer matches; redraw unscored rounds on the Matrix page.';
  }

  @override
  String configSaveOtherText(String names) {
    return 'Also saving, with no effect on the matrix or results: $names.';
  }

  @override
  String get configSaveTitle => 'Save configuration?';

  @override
  String configSavedRevision(int revision, String warning) {
    return 'Configuration saved as revision $revision.$warning';
  }

  @override
  String get configScoringStartedBody =>
      'Structural settings, discipline options and the landing table are fixed. Scoring settings can still change; saving them recalculates all results.';

  @override
  String get configScoringStartedTitle => 'Scoring has started';

  @override
  String get configStateAdminLockedDetail =>
      'The configuration, participants and matrix are read-only.';

  @override
  String get configStateAdminUnlockedDetail =>
      'The contest can be administered.';

  @override
  String get configStateScoringClosedDetail =>
      'Participants can’t submit scores.';

  @override
  String get configStateScoringOpenDetail => 'Participants can submit scores.';

  @override
  String get configSummaryOnly => 'Summary only';

  @override
  String get configTasksChange => 'Change on the Matrix page';

  @override
  String get configTasksHelp =>
      'Each round is flown for one task. Tasks are chosen on the Matrix page.';

  @override
  String get configTasksNone => 'No tasks chosen yet';

  @override
  String get configTasksTitle => 'Round tasks';

  @override
  String configUpdatedRevision(int revision) {
    return 'Revision $revision was saved from another device. This page now shows the latest version. Your unsaved changes are kept; check them before saving again.';
  }

  @override
  String get configUpdatedText =>
      'This contest was changed from another device. This page now shows the latest version. Your unsaved changes are kept.';

  @override
  String get configUpdatedTitle => 'Configuration updated';

  @override
  String contestDateRange(String start, String end) {
    return '$start to $end';
  }

  @override
  String contestListCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count contests',
      one: '1 contest',
    );
    return '$_temp0';
  }

  @override
  String get contestListHeading => 'Contests';

  @override
  String get contestParticipantsAddAfterDrawTitle => 'Add after the draw?';

  @override
  String contestParticipantsAddBody(String name, String asRole) {
    return '$name will be added to the contest$asRole.';
  }

  @override
  String contestParticipantsAddBodyLate(String name) {
    return 'The draw has already been made. $name will be added to the contest. Place them in a group from the Matrix page. A redraw is also possible.';
  }

  @override
  String get contestParticipantsAddConfirm => 'Add participant';

  @override
  String contestParticipantsAddFailedRetry(String failure) {
    return '$failure Nothing was added. Trying again won’t add them twice.';
  }

  @override
  String contestParticipantsAddFailedRoom(String failure) {
    return '$failure Nothing was added. Add them again once the groups are changed.';
  }

  @override
  String contestParticipantsAddFailedTitle(String name) {
    return 'Couldn’t add $name';
  }

  @override
  String get contestParticipantsAddRoleLabel => 'Role';

  @override
  String contestParticipantsAddTitle(String name) {
    return 'Add $name?';
  }

  @override
  String get contestParticipantsChangeInConfiguration =>
      'Change in Configuration.';

  @override
  String contestParticipantsChangeRoleBody(
    String roleName,
    String name,
    String verb,
    String classCleared,
  ) {
    return '$roleName is a non-flying role, so $name $verb no score rows$classCleared.';
  }

  @override
  String get contestParticipantsChangeRoleConfirm => 'Change role';

  @override
  String get contestParticipantsChangeRoleDrawNote =>
      'Their places in the draw are removed when you save, and the draw will need redoing.';

  @override
  String contestParticipantsChangeRoleTitle(String name, String roleName) {
    return 'Change $name to $roleName?';
  }

  @override
  String get contestParticipantsChangeRoleUndoNote =>
      'You can still undo this before you save.';

  @override
  String contestParticipantsCountNonFlying(int count) {
    return ', $count non-flying';
  }

  @override
  String get contestParticipantsCountNone => 'No participants';

  @override
  String contestParticipantsCountPilots(int count, String nonFlying) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pilots',
      one: '1 pilot',
    );
    return '$_temp0$nonFlying';
  }

  @override
  String get contestParticipantsDismiss => 'Dismiss';

  @override
  String get contestParticipantsEachSaves =>
      'Each participant saves on its own.';

  @override
  String get contestParticipantsFewPilots =>
      'With fewer than 3 pilots, use 1 group per round.';

  @override
  String contestParticipantsFixRows(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rows',
      one: '1 row',
    );
    return 'Fix $_temp0 before saving.';
  }

  @override
  String get contestParticipantsLockedText =>
      'Role, class and team feed the matrix, so they’re off while locked. Adding and removing people are off too.';

  @override
  String get contestParticipantsLockedTitle =>
      'Administration is locked. Unlock to change.';

  @override
  String get contestParticipantsMinPilots =>
      'Add at least 2 scoring pilots before the draw.';

  @override
  String contestParticipantsMissingClass(String name) {
    return '$name: enter a class';
  }

  @override
  String get contestParticipantsMissingClassText =>
      'Results are grouped by class. This does not stop you saving, drawing or scoring.';

  @override
  String contestParticipantsMissingClassTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count participants have',
      one: '1 participant has',
    );
    return '$_temp0 no class';
  }

  @override
  String get contestParticipantsNoChanges => 'No changes to save.';

  @override
  String contestParticipantsNotPlacedEverywhere(String name) {
    return '$name is not in every round';
  }

  @override
  String get contestParticipantsNotRemoved => 'Not removed';

  @override
  String get contestParticipantsOpenMatrix => 'Open Matrix';

  @override
  String get contestParticipantsOpenScoring => 'Open Scoring';

  @override
  String get contestParticipantsOptionClasses => 'classes';

  @override
  String get contestParticipantsOptionPilotModels => 'pilot models';

  @override
  String get contestParticipantsOptionPilotNumbers => 'pilot numbers';

  @override
  String get contestParticipantsOptionRoles => 'roles';

  @override
  String get contestParticipantsOptionTeams => 'teams';

  @override
  String get contestParticipantsOptionsNone => 'No participant options are on.';

  @override
  String contestParticipantsOptionsOn(String options, String verb) {
    return '$options $verb on.';
  }

  @override
  String contestParticipantsPartialRemoved(int removed, int total) {
    return '$removed of $total removed';
  }

  @override
  String get contestParticipantsPlaceAllRounds => 'Place in all rounds';

  @override
  String get contestParticipantsPlaceFromMatrix =>
      'Place them in those rounds from the Matrix page.';

  @override
  String contestParticipantsPlacedEverywhere(String name) {
    return '$name is in every round';
  }

  @override
  String contestParticipantsPlacedInRounds(
    String name,
    int count,
    String roundWord,
  ) {
    return '$name was added to the last group that could take them in $count $roundWord.';
  }

  @override
  String get contestParticipantsReadOnlyText =>
      'This contest is completed. Participants can’t be changed.';

  @override
  String contestParticipantsRecalculatedText(String names) {
    return '$names changed. All results will be recalculated.';
  }

  @override
  String get contestParticipantsRecalculatedTitle => 'Results are recalculated';

  @override
  String get contestParticipantsRedoDraw => 'Redo the draw';

  @override
  String contestParticipantsRedoDrawText(
    String names,
    String wasWere,
    String hasHave,
  ) {
    return '$names $wasWere in the draw and $hasHave no scores, so their places were removed from it. The groups are not balanced for the pilots who are left until the matrix is drawn again.';
  }

  @override
  String get contestParticipantsRedoDrawTitle => 'The draw needs redoing';

  @override
  String contestParticipantsRedrawBody(String name) {
    return 'No scores have been entered, so the matrix can be drawn again to include $name fairly. Or keep the matrix as it is: $name is then added to the last group of every round, within the contest’s group sizes and team protection.';
  }

  @override
  String get contestParticipantsRedrawDo => 'Redraw';

  @override
  String get contestParticipantsRedrawKeep => 'Keep the matrix';

  @override
  String contestParticipantsRedrawTitle(String name) {
    return 'Redraw the matrix with $name?';
  }

  @override
  String get contestParticipantsRefresh => 'Refresh';

  @override
  String contestParticipantsRefused(String name, String reason) {
    return '$name wasn’t: $reason';
  }

  @override
  String contestParticipantsRemoveBody(String contestName) {
    return 'This removes them from $contestName only. Their saved profiles stay, and you can add them again later.';
  }

  @override
  String contestParticipantsRemoveButton(int count) {
    return 'Remove $count';
  }

  @override
  String contestParticipantsRemoveInDraw(String names, String verb) {
    return '$names $verb in the draw. Their places in it are removed too, and the draw will need redoing.';
  }

  @override
  String contestParticipantsRemoveTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count people',
      one: '1 person',
    );
    return 'Remove $_temp0 from this contest?';
  }

  @override
  String contestParticipantsRemovedFrom(String names, String verb) {
    return '$names $verb removed from this contest.';
  }

  @override
  String get contestParticipantsRetireNote =>
      'To take a pilot with scores out of the results, retire them in Scoring.';

  @override
  String contestParticipantsRound(String number) {
    return 'Round $number';
  }

  @override
  String contestParticipantsRoundReason(int round, String reason) {
    return 'Round $round: $reason.';
  }

  @override
  String contestParticipantsRounds(String numbers) {
    return 'Rounds $numbers';
  }

  @override
  String get contestParticipantsRowsLocked =>
      'Rows are locked until it finishes.';

  @override
  String get contestParticipantsSaveChanges => 'Save changes';

  @override
  String get contestParticipantsSaveDiscard => 'Discard changes';

  @override
  String contestParticipantsSavedSummary(int saved, int failed) {
    return '$saved saved. $failed not saved. Their typed values are kept.';
  }

  @override
  String get contestParticipantsSavingProgress => 'Saving participants';

  @override
  String contestParticipantsSavingRows(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count participants',
      one: '1 participant',
    );
    return 'Saving $_temp0…';
  }

  @override
  String get contestParticipantsSavingShort => 'Saving…';

  @override
  String get contestParticipantsShowRow => 'Show row';

  @override
  String get contestParticipantsStaleTitle =>
      'Someone changed this participant. Refresh to continue.';

  @override
  String get contestParticipantsTryAgain => 'Try again';

  @override
  String get contestParticipantsUnlock => 'Unlock';

  @override
  String get contestParticipantsUnplacedText =>
      'Put them in the last group of every round, or place them from the Matrix page. A redraw is also possible.';

  @override
  String contestParticipantsUnplacedTitle(String names, String isnt) {
    return '$names $isnt placed yet';
  }

  @override
  String contestParticipantsUnsavedChanges(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count participants',
      one: '1 participant',
    );
    return 'Unsaved changes to $_temp0';
  }

  @override
  String contestParticipantsZeroedRounds(
    String rounds,
    String wasWere,
    String where,
  ) {
    return '$rounds $wasWere already scored, so they got a zero $where. Correct the scores in Scoring if needed.';
  }

  @override
  String get contestsEmpty => 'No contests yet.';

  @override
  String get contestsLoadFailed => 'Contests could not be loaded.';

  @override
  String get contestsLoading => 'Loading contests';

  @override
  String get continueConfigurationLabel => 'Continue configuration';

  @override
  String get createContestLabel => 'Create contest';

  @override
  String get delistDialogBody =>
      'Delisting removes the publication from public view. A system administrator approves or denies the request, and you can withdraw it while it is pending. Nothing in the contest becomes read-only while a request is pending.';

  @override
  String get delistDialogConfirm => 'Request delisting';

  @override
  String get delistDialogReasonLabel => 'Reason (optional)';

  @override
  String get delistDialogTitle => 'Request delisting?';

  @override
  String directoryCopyFailed(String name) {
    return 'Could not add $name from the directory. Try again.';
  }

  @override
  String get directoryKeepMyDetails => 'Keep my details';

  @override
  String directoryListedNotice(String name) {
    return '$name is listed in the pilot directory';
  }

  @override
  String get directoryUpdateBannerTitle =>
      'Newer details in the pilot directory';

  @override
  String directoryUpdateNotice(String name) {
    return '$name has newer details in the pilot directory';
  }

  @override
  String get directoryUsePilotDetails => 'Use pilot\'s details';

  @override
  String directoryUsePilotDetailsOf(String name) {
    return 'Use $name\'s details';
  }

  @override
  String get discardRecoveryConfirm => 'Cancel entry and discard';

  @override
  String get discardRecoveryFailed =>
      'The discard could not be requested. Refresh and try again.';

  @override
  String get discardRecoveryMessage =>
      'An unfinished score entry is preventing this score from being discarded. Cancel that entry and discard the score? If the rest of the entry arrives later, it will be recorded as a conflict.';

  @override
  String get discardRecoveryQueued => 'Discard request queued.';

  @override
  String get discardRecoveryTitle => 'Unfinished score entry';

  @override
  String get discardedScoreWriteExplanation =>
      'This entry arrived after the score was discarded. Keep the accepted state to preserve the discard. If a score is needed, enter it on the scoring page.';

  @override
  String get drawCancelButton => 'Cancel draw';

  @override
  String get drawCancelFailed =>
      'Cancel could not reach the server. The draw is still running. Try Cancel again.';

  @override
  String get drawCancelled => 'Draw cancelled. Nothing was changed.';

  @override
  String get drawCancelling => 'Cancelling…';

  @override
  String drawProgress(int percent, int seed, int seedCount) {
    return 'Drawing the matrix: $percent% (seed $seed of $seedCount)';
  }

  @override
  String get drawProgressStarting => 'Starting the draw…';

  @override
  String get drawRunningNote =>
      'You can cancel the draw. Nothing changes until it finishes.';

  @override
  String get editorDirectoryRetry => 'Try again';

  @override
  String get editorDirectoryUnavailable =>
      'Remote matching is unavailable right now';

  @override
  String get editorDirectoryUnavailableBody =>
      'Only your local profiles were checked. Saving is not affected.';

  @override
  String get exportContestButton => 'Export…';

  @override
  String get exportDialogDescription =>
      'Saves the whole contest to a .rcsoar file, for support or as a backup. Nothing is sent anywhere.';

  @override
  String exportDialogTitle(String name) {
    return 'Export $name';
  }

  @override
  String get exportFailed => 'The contest could not be exported.';

  @override
  String exportFailedWithReason(String reason) {
    return 'The contest could not be exported. $reason';
  }

  @override
  String exportFileSaveFailed(String reason) {
    return 'The contest could not be saved to a file. $reason';
  }

  @override
  String get exportForSupportSubtitle =>
      'For finding a problem. The file keeps email addresses and all other contest data and includes the app log and details of this installation.';

  @override
  String get exportForSupportTitle => 'Export for support';

  @override
  String get exportNotice =>
      'The file is not encrypted. Anyone who has it can read the contest. Send it only to people you trust.';

  @override
  String get exportRedactionSubtitle =>
      'Turn this off for a full backup. Names, clubs and scores are kept either way.';

  @override
  String get exportRedactionTitle => 'Remove email addresses';

  @override
  String get exportSaveButton => 'Save file…';

  @override
  String exportSaved(String name) {
    return 'Saved $name';
  }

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
  String get fileOperationRetryHint => 'Choose another place and try again.';

  @override
  String get importButton => 'Import contest…';

  @override
  String get importConfirmButton => 'Import';

  @override
  String importDialogTitle(String name) {
    return 'Import $name';
  }

  @override
  String get importDoneEditable => 'Imported as an editable copy.';

  @override
  String get importDoneInspection =>
      'Imported as a local copy. It is not synced.';

  @override
  String importFailed(String reason) {
    return 'The contest was not imported. $reason';
  }

  @override
  String importFileRefused(String name, String reason) {
    return '$name cannot be imported. $reason';
  }

  @override
  String get importModeEditableNotice =>
      'Owned by the account in use, like a contest made here. The original installation may still run the contest until it is moved here, and sync can be refused until then.';

  @override
  String get importModeEditableTitle => 'Import as an editable copy';

  @override
  String get importModeInspectionNotice =>
      'Kept on this computer only. Nothing you do with it is sent to the service, whoever is signed in.';

  @override
  String get importModeInspectionTitle => 'Open as a local copy for inspection';

  @override
  String importOpenFailed(String reason) {
    return 'The file could not be opened. $reason';
  }

  @override
  String importPreviewIncluded(
    String exportedAt,
    num participants,
    num rounds,
    num scores,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      participants,
      locale: localeName,
      other: '$participants participants',
      one: '1 participant',
    );
    String _temp1 = intl.Intl.pluralLogic(
      rounds,
      locale: localeName,
      other: '$rounds rounds',
      one: '1 round',
    );
    String _temp2 = intl.Intl.pluralLogic(
      scores,
      locale: localeName,
      other: '$scores scores',
      one: '1 score',
    );
    return 'Exported $exportedAt. $_temp0, $_temp1, $_temp2. Email addresses are included.';
  }

  @override
  String importPreviewIncludedFromSource(
    String exportedAt,
    String source,
    num participants,
    num rounds,
    num scores,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      participants,
      locale: localeName,
      other: '$participants participants',
      one: '1 participant',
    );
    String _temp1 = intl.Intl.pluralLogic(
      rounds,
      locale: localeName,
      other: '$rounds rounds',
      one: '1 round',
    );
    String _temp2 = intl.Intl.pluralLogic(
      scores,
      locale: localeName,
      other: '$scores scores',
      one: '1 score',
    );
    return 'Exported $exportedAt from $source. $_temp0, $_temp1, $_temp2. Email addresses are included.';
  }

  @override
  String importPreviewRedacted(
    String exportedAt,
    num participants,
    num rounds,
    num scores,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      participants,
      locale: localeName,
      other: '$participants participants',
      one: '1 participant',
    );
    String _temp1 = intl.Intl.pluralLogic(
      rounds,
      locale: localeName,
      other: '$rounds rounds',
      one: '1 round',
    );
    String _temp2 = intl.Intl.pluralLogic(
      scores,
      locale: localeName,
      other: '$scores scores',
      one: '1 score',
    );
    return 'Exported $exportedAt. $_temp0, $_temp1, $_temp2. Email addresses were removed.';
  }

  @override
  String importPreviewRedactedFromSource(
    String exportedAt,
    String source,
    num participants,
    num rounds,
    num scores,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      participants,
      locale: localeName,
      other: '$participants participants',
      one: '1 participant',
    );
    String _temp1 = intl.Intl.pluralLogic(
      rounds,
      locale: localeName,
      other: '$rounds rounds',
      one: '1 round',
    );
    String _temp2 = intl.Intl.pluralLogic(
      scores,
      locale: localeName,
      other: '$scores scores',
      one: '1 score',
    );
    return 'Exported $exportedAt from $source. $_temp0, $_temp1, $_temp2. Email addresses were removed.';
  }

  @override
  String get importWizardAdjustClasses =>
      'Pilot classes are not imported, because classes are turned off in the competition.';

  @override
  String get importWizardAdjustDropInvalid =>
      'A dropped-round setting is not a usable round number and is ignored.';

  @override
  String get importWizardAdjustDrops =>
      'Only the first two dropped-round settings are kept.';

  @override
  String get importWizardAdjustLanes =>
      'Lanes are assigned at random, because Soar Score has no lane count.';

  @override
  String get importWizardAdjustLock =>
      'GliderScore’s score lock is not imported.';

  @override
  String get importWizardAdjustModels =>
      'Model names are not imported, because models are turned off in the competition.';

  @override
  String get importWizardAdjustMotorRestart =>
      'The motor restart rule is not set in the file, so the default is used.';

  @override
  String get importWizardAdjustName =>
      'The competition has no name, so a placeholder is used.';

  @override
  String get importWizardAdjustOmitTeam =>
      'Leaving single pilots out of the team score is not supported and is not imported.';

  @override
  String importWizardAdjustOther(String setting) {
    return 'Another setting was adjusted ($setting).';
  }

  @override
  String importWizardAdjustOutOfRange(String setting) {
    return 'A setting is outside what Soar Score allows, so the default is used ($setting).';
  }

  @override
  String get importWizardAdjustPrelim =>
      'Its link to a preliminary competition is not imported.';

  @override
  String get importWizardAdjustRoleComposite =>
      'Participants with a combined role are imported as pilots.';

  @override
  String get importWizardAdjustRoleConflict =>
      'A role and the pilot setting disagreed, so the pilot setting is used.';

  @override
  String get importWizardAdjustRoleUnknown =>
      'A role that isn’t known was replaced.';

  @override
  String get importWizardAdjustRolesOff =>
      'Roles are set although the competition has them turned off.';

  @override
  String importWizardAdjustRounded(String setting) {
    return 'A setting was rounded to a whole number ($setting).';
  }

  @override
  String get importWizardAdjustStartNumber =>
      'A start number was used twice, so the later participant has a new one.';

  @override
  String get importWizardAdjustTeamCount =>
      'The number of pilots counted for a team was not set, so 1 is used.';

  @override
  String get importWizardAdjustTeamIgnored =>
      'Team numbers are ignored, because teams are turned off in the competition.';

  @override
  String get importWizardAdjustments => 'Adjustments that applied';

  @override
  String get importWizardAllDropped =>
      'Every competition you chose needs a skipped pilot.';

  @override
  String get importWizardAllScored =>
      'Every flown round is scored in GliderScore.';

  @override
  String get importWizardBusy => 'Importing. You can leave when it’s done.';

  @override
  String get importWizardChangeDraw => 'draw changed';

  @override
  String get importWizardChangeParticipants => 'participants changed';

  @override
  String importWizardChangeScores(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count scores entered',
      one: '1 score entered',
    );
    return '$_temp0';
  }

  @override
  String get importWizardChangeSettings => 'settings changed';

  @override
  String get importWizardChangedBody =>
      'Review the pilots again so the import uses your current list. Nothing has been written.';

  @override
  String get importWizardChangedReason => 'Review the pilots again first.';

  @override
  String importWizardChangedSince(String changes) {
    return 'Changed in Soar Score since: $changes. Importing replaces them.';
  }

  @override
  String get importWizardChangedTitle =>
      'Your participant list changed while you were reviewing';

  @override
  String importWizardChoiceLabel(String name) {
    return 'What to do with $name';
  }

  @override
  String get importWizardChoiceOther => 'Someone else…';

  @override
  String importWizardChooseCompetition(String name) {
    return 'Import $name';
  }

  @override
  String get importWizardChooseDifferent => 'Choose a different file…';

  @override
  String get importWizardChooseOne => 'Choose at least one competition.';

  @override
  String get importWizardClose => 'Close';

  @override
  String get importWizardColumnCompetition => 'Competition';

  @override
  String get importWizardColumnFlights => 'Scored flights';

  @override
  String get importWizardColumnPilots => 'Pilots';

  @override
  String get importWizardColumnResult => 'Result';

  @override
  String importWizardCompared(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Checked against GliderScore: all $count scored flights match.',
      one: 'Checked against GliderScore: its 1 scored flight matches.',
      zero: 'Nothing to compare: it has no scored flights.',
    );
    return '$_temp0';
  }

  @override
  String importWizardComparedDiffer(int count, int total) {
    return 'Compared with GliderScore: $count of $total scored flights differ.';
  }

  @override
  String importWizardCompetitionTotal(int count, String file) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count competitions in $file',
      one: '1 competition in $file',
    );
    return '$_temp0';
  }

  @override
  String get importWizardCompletedOff =>
      'Left unticked, it stays Running so you can keep scoring.';

  @override
  String get importWizardCompletedOn =>
      'Completed locks the rounds and cancels any that weren’t flown.';

  @override
  String get importWizardConfirmReason => 'Tick the confirmation to import.';

  @override
  String importWizardConfirmText(String contests, String changes) {
    return 'I understand this replaces $contests and discards what changed since: $changes.';
  }

  @override
  String get importWizardConfirmTitle =>
      'Changes made in Soar Score will be lost';

  @override
  String get importWizardCountryBlank =>
      'The country isn’t recognised, so it’s left blank. You can set it later.';

  @override
  String importWizardDiscards(String changes) {
    return 'Discards what changed in Soar Score since the last import: $changes.';
  }

  @override
  String get importWizardDoneAll =>
      'Everything you chose was imported and saved on this computer. It syncs to your account when you’re signed in.';

  @override
  String importWizardDoneFailed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Import finished with $count failures',
      one: 'Import finished with 1 failure',
    );
    return '$_temp0';
  }

  @override
  String importWizardDoneFailedBody(int count, String names) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'These weren’t imported, and nothing of them was kept: $names.',
      one: '$names wasn’t imported, and nothing of it was kept.',
    );
    return '$_temp0';
  }

  @override
  String importWizardDoneOthers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'The other $count competitions were imported and stay imported.',
      one: 'The other competition was imported and stays imported.',
    );
    return '$_temp0';
  }

  @override
  String get importWizardDonePilots => 'Pilots imported';

  @override
  String importWizardDonePilotsBody(int added, int updated) {
    return '$added added and $updated updated in your participant list. The list syncs to your account when you’re signed in.';
  }

  @override
  String get importWizardDoneSome =>
      'What was imported is saved on this computer, and syncs to your account when you’re signed in. The rest is explained below.';

  @override
  String get importWizardDoneTitle => 'Import finished';

  @override
  String importWizardDotCaption(
    int step,
    int total,
    String title,
    String status,
  ) {
    return 'Step $step of $total · $title · $status';
  }

  @override
  String importWizardDrawnIn(String competitions) {
    return 'Drawn in $competitions';
  }

  @override
  String importWizardDroppedLine(String competition, String pilots) {
    return '$competition: $pilots skipped.';
  }

  @override
  String importWizardDroppedTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count competitions won’t be imported',
      one: '1 competition won’t be imported',
    );
    return '$_temp0';
  }

  @override
  String get importWizardEach => 'Competition by competition';

  @override
  String get importWizardEmptyBody =>
      'Create a contest, or bring finished competitions over from GliderScore to check Soar Score against results you already know.';

  @override
  String get importWizardEmptyHint =>
      'Reads a GliderScore .mdb file on this computer. The file is never changed.';

  @override
  String importWizardErrorDetail(String error) {
    return 'Details: $error';
  }

  @override
  String get importWizardFactAdded => 'Pilots added';

  @override
  String get importWizardFactClass => 'Class';

  @override
  String get importWizardFactContest => 'Contest';

  @override
  String get importWizardFactDate => 'Date';

  @override
  String get importWizardFactInFile => 'In the file';

  @override
  String get importWizardFactLocalBody =>
      'The file is read on this computer and is never sent anywhere. What you import syncs to your account when you’re signed in.';

  @override
  String get importWizardFactLocalTitle => 'The file stays here';

  @override
  String get importWizardFactParticipants => 'Participants';

  @override
  String get importWizardFactPilotsBody =>
      'You check every pilot before your list changes. Names are never changed.';

  @override
  String get importWizardFactPilotsTitle => 'You decide';

  @override
  String get importWizardFactReadBody =>
      'Soar Score never changes your GliderScore file.';

  @override
  String get importWizardFactReadTitle => 'Only read';

  @override
  String get importWizardFactStatus => 'Status';

  @override
  String get importWizardFactUpdated => 'Pilots updated';

  @override
  String get importWizardFactWholeBody =>
      'Each competition is imported completely, or not at all.';

  @override
  String get importWizardFactWholeTitle => 'Whole or nothing';

  @override
  String get importWizardFactsTitle => 'What happens to your file';

  @override
  String importWizardFileCompetitions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count competitions',
      one: '1 competition',
    );
    return '$_temp0';
  }

  @override
  String get importWizardFileErrorBody =>
      'It may not be a GliderScore database, or it may be damaged or open in GliderScore. GliderScore keeps competitions in a file ending in .mdb. Close GliderScore and try again. Nothing has been written.';

  @override
  String importWizardFileErrorCard(String file) {
    return '$file couldn’t be read';
  }

  @override
  String get importWizardFileErrorNoName => 'Couldn’t open a file';

  @override
  String importWizardFileErrorTitle(String file) {
    return 'Couldn’t read “$file”';
  }

  @override
  String importWizardFilePilots(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pilots',
      one: '1 pilot',
    );
    return '$_temp0';
  }

  @override
  String importWizardFileReadAt(String time) {
    return 'read at $time';
  }

  @override
  String importWizardFileSizeKb(String size) {
    return '$size KB';
  }

  @override
  String importWizardFileSizeMb(String size) {
    return '$size MB';
  }

  @override
  String importWizardFilterAll(int count) {
    return 'All ($count)';
  }

  @override
  String importWizardFilterBefore(int count) {
    return 'Imported before ($count)';
  }

  @override
  String importWizardFilterCant(int count) {
    return 'Can’t import ($count)';
  }

  @override
  String get importWizardFilterLabel => 'Show competitions';

  @override
  String importWizardFilterReady(int count) {
    return 'Ready ($count)';
  }

  @override
  String get importWizardFinish => 'Finish';

  @override
  String get importWizardFinished =>
      'Import finished. Your contests are listed here.';

  @override
  String get importWizardFinishedPilots =>
      'Import finished. Your participants are listed here.';

  @override
  String importWizardFlewIn(String competitions) {
    return 'Flew in $competitions';
  }

  @override
  String importWizardFooterNew(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count new contests',
      one: '1 new contest',
    );
    return '$_temp0';
  }

  @override
  String importWizardFooterReplace(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count replace contests',
      one: '1 replaces a contest',
    );
    return '$_temp0';
  }

  @override
  String importWizardFooterUnchanged(int count) {
    return '$count unchanged';
  }

  @override
  String importWizardGlossary(String competition, String contest) {
    return '$competition means what is in GliderScore. $contest means what Soar Score creates from it. Each competition you choose becomes one contest.';
  }

  @override
  String get importWizardGroupBefore => 'Imported before';

  @override
  String get importWizardGroupBeforeHint =>
      'Importing again replaces that contest in place. It keeps its place in your list.';

  @override
  String get importWizardGroupCant => 'Can’t import';

  @override
  String get importWizardGroupCantHint =>
      'These stay in GliderScore. The reason is given for each.';

  @override
  String get importWizardGroupReady => 'Ready to import';

  @override
  String get importWizardGroupReadyHint =>
      'Each one you choose becomes a new contest in your list.';

  @override
  String get importWizardIntroCompetitions =>
      'Choose which competitions to bring in. Each one you choose becomes a contest in Soar Score. Nothing is chosen until you choose it.';

  @override
  String get importWizardIntroFile =>
      'Pick the GliderScore database that holds your competitions. Soar Score reads it and shows you everything before anything is written.';

  @override
  String get importWizardIntroFilePilots =>
      'Pick the GliderScore database that holds your pilots. Soar Score reads it and shows you everything before anything is written.';

  @override
  String get importWizardIntroPilots =>
      'These are the pilots the chosen competitions use. Check who is new, who is already in your list, and answer for anyone who might be the same person.';

  @override
  String get importWizardIntroPilotsOnly =>
      'These are the pilots in the file. Check who is new, who is already in your list, and answer for anyone who might be the same person.';

  @override
  String get importWizardIntroReview =>
      'This is everything the import will do. Nothing has been written yet.';

  @override
  String get importWizardIntroSummary =>
      'What the import did, competition by competition.';

  @override
  String get importWizardIntroSummaryPilots =>
      'What the import changed in your participant list.';

  @override
  String get importWizardKeepReviewing => 'Keep reviewing';

  @override
  String get importWizardKnownHint =>
      'Updated with new details from the file. Names never change.';

  @override
  String get importWizardKnownTitle => 'Already in your list';

  @override
  String importWizardLeadComparison(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Scores didn’t match GliderScore for $count flights, so nothing of this competition was kept. Check these flights in GliderScore, then import the competition again.',
      one: 'Scores didn’t match GliderScore for 1 flight, so nothing of this competition was kept. Check it in GliderScore, then import the competition again.',
    );
    return '$_temp0';
  }

  @override
  String importWizardLeadDiscarded(String changes) {
    return 'Discarded what changed since the last import: $changes.';
  }

  @override
  String importWizardLeadImported(String name) {
    return 'Imported as a new contest, “$name”.';
  }

  @override
  String importWizardLeadReplaced(String name) {
    return 'Replaced “$name” in place. It keeps its place in your list.';
  }

  @override
  String importWizardLeadUnchanged(String name) {
    return 'Already up to date as “$name”. Nothing was written.';
  }

  @override
  String get importWizardLeaveAnswers => 'Your pilot answers will be lost.';

  @override
  String get importWizardLeaveBody =>
      'Nothing has been written, and your GliderScore file isn’t changed.';

  @override
  String importWizardLeaveCompetitions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Your choice of $count competitions will be lost.',
      one: 'Your choice of 1 competition will be lost.',
    );
    return '$_temp0';
  }

  @override
  String get importWizardLeaveTitle => 'Leave the import?';

  @override
  String get importWizardLinked => 'Linked to';

  @override
  String get importWizardLinksOnly =>
      'No participant details change. The import saves which participant each GliderScore pilot is, so the next import recognises them.';

  @override
  String get importWizardLinksReason =>
      'Choose how to import without the remembered links first.';

  @override
  String get importWizardLinksTitle =>
      'Another computer manages the remembered links';

  @override
  String importWizardMarkCompleted(String name) {
    return 'Mark $name Completed';
  }

  @override
  String get importWizardMatchesDifferent => 'Matches different people';

  @override
  String get importWizardMaybeHint =>
      'These look like people already in your list. For each one, skip them, add them as someone new, or update the person you already have. Updating adds missing details; names and registration numbers are never overwritten.';

  @override
  String get importWizardMaybeSame => 'Maybe the same person as';

  @override
  String get importWizardMaybeTitle => 'Maybe the same person';

  @override
  String get importWizardMismatchGroup => 'Group';

  @override
  String get importWizardMismatchNone => 'No score';

  @override
  String get importWizardMismatchPilot => 'Pilot (GliderScore no.)';

  @override
  String importWizardMismatchReflight(String group, int reflight) {
    return '$group (re-flight $reflight)';
  }

  @override
  String get importWizardMismatchRound => 'Round';

  @override
  String get importWizardMismatchTitle =>
      'Flights that didn’t match GliderScore';

  @override
  String importWizardNamesMore(String names, int count) {
    return '$names and $count more';
  }

  @override
  String get importWizardNeedPilotsBody =>
      'If you skip one, the competition they flew in can’t be imported. Each row says which competition it affects.';

  @override
  String get importWizardNeedPilotsTitle =>
      'Pilots who flew or were drawn must be added or matched';

  @override
  String get importWizardNewHint =>
      'Added to your participant list. Untick anyone you want to leave out.';

  @override
  String get importWizardNewTitle => 'New';

  @override
  String get importWizardNoDate => 'No date';

  @override
  String get importWizardNoFile => 'No file chosen yet';

  @override
  String get importWizardNoFileCard => 'No file chosen';

  @override
  String get importWizardNoFileHint =>
      'GliderScore keeps all your competitions in one database file ending in .mdb.';

  @override
  String get importWizardNoNewDetails => 'No new details';

  @override
  String get importWizardNoPilotChosen => 'Choose at least one pilot.';

  @override
  String get importWizardNone => 'None';

  @override
  String get importWizardNoneChosen => 'None chosen';

  @override
  String get importWizardNotAllScored =>
      'Some flown rounds have flights without a score in GliderScore.';

  @override
  String get importWizardNotComparedNothing =>
      'Not compared: nothing was written.';

  @override
  String get importWizardNotComparedStopped =>
      'Not compared: the competition stopped before its scores were checked.';

  @override
  String get importWizardNotImportedTitle => 'What wasn’t imported';

  @override
  String get importWizardNotWritten => 'Not imported';

  @override
  String get importWizardNoteDrops => 'Dropped rounds differ from the rules';

  @override
  String get importWizardNoteLanding => 'Landing values not in the table';

  @override
  String get importWizardNoteOther => 'Other settings adjusted';

  @override
  String importWizardNoteOtherBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count settings were adjusted to fit Soar Score. The summary lists each change.',
      one: '1 setting was adjusted to fit Soar Score. The summary names it.',
    );
    return '$_temp0';
  }

  @override
  String get importWizardNotePartly => 'Partly flown rounds';

  @override
  String get importWizardNoteReflights => 'Re-flights become extra groups';

  @override
  String get importWizardNoteRestarts => 'Motor restarts kept';

  @override
  String get importWizardNoteRetired => 'Retired pilots';

  @override
  String get importWizardNoteTeams => 'Team names generated';

  @override
  String get importWizardNoteWorkingTime => 'Working time assumed';

  @override
  String get importWizardNoteZeros => 'Flights imported as zeros';

  @override
  String importWizardNotes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count notes about this import',
      one: '1 note about this import',
    );
    return '$_temp0';
  }

  @override
  String importWizardNotesHide(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Hide $count notes about this import',
      one: 'Hide 1 note about this import',
    );
    return '$_temp0';
  }

  @override
  String importWizardNothingBody(int count, String file) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'All $count competitions in $file are skipped or refused. The reason for each is listed below. Nothing has been written.',
      one:
          'The only competition in $file is skipped or refused. The reason is given below. Nothing has been written.',
      zero: 'There are no competitions in $file. Nothing has been written.',
    );
    return '$_temp0';
  }

  @override
  String get importWizardNothingKept => 'Nothing of this competition was kept.';

  @override
  String get importWizardNothingNewBody =>
      'Your participant list already has everyone, with the same details.';

  @override
  String get importWizardNothingSince =>
      'Nothing has been changed in it since the last import.';

  @override
  String get importWizardNothingTitle => 'Nothing in this file can be imported';

  @override
  String get importWizardNothingToDoBody =>
      'Every competition you chose is unchanged since you last imported it, and no pilot details are new, so nothing would be written. Go back to choose other competitions, or close the import.';

  @override
  String get importWizardNothingToDoPilots =>
      'No pilot is new and no details have changed, so nothing would be written. Go back to change your choices, or close the import.';

  @override
  String get importWizardNothingToDoTitle => 'Nothing to import';

  @override
  String importWizardNumberMatch(int number, String name, String date) {
    return 'A contest imported from competition number $number already exists: “$name”, $date. Is it the same competition?';
  }

  @override
  String importWizardOthers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count other competitions in the file. They stay in GliderScore.',
      one: '1 other competition in the file. It stays in GliderScore.',
    );
    return '$_temp0';
  }

  @override
  String get importWizardOthersFine =>
      'The other competitions aren’t affected.';

  @override
  String get importWizardOthersTitle => 'Not chosen or can’t be imported';

  @override
  String get importWizardOutcome => 'Outcome';

  @override
  String get importWizardOutcomeImported => 'Imported';

  @override
  String importWizardParticipants(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count participants',
      one: '1 participant',
    );
    return '$_temp0';
  }

  @override
  String get importWizardPickerNone => 'Nobody in your list matches.';

  @override
  String get importWizardPickerSearch => 'Search your participants';

  @override
  String importWizardPickerTitle(String name) {
    return 'Who is $name?';
  }

  @override
  String get importWizardPilotAdded => 'Added';

  @override
  String get importWizardPilotNotes => 'Notes from the pilot list';

  @override
  String importWizardPilotNumber(int number) {
    return 'GliderScore pilot $number';
  }

  @override
  String get importWizardPilotResult => 'Result';

  @override
  String importWizardPilotRow(int row) {
    return 'Row $row';
  }

  @override
  String get importWizardPilotSame => 'No change';

  @override
  String get importWizardPilotTotals => 'Pilot totals';

  @override
  String get importWizardPilotUpdated => 'Updated';

  @override
  String importWizardPilotUpdates(String name) {
    return 'Updates $name';
  }

  @override
  String get importWizardPilotsFailedBody =>
      'Your participant list couldn’t be read. Try Continue again. Nothing has been written.';

  @override
  String get importWizardPilotsFailedTitle => 'Couldn’t check the pilots';

  @override
  String get importWizardPilotsTitle => 'Import pilots';

  @override
  String importWizardProgress(int index, int total) {
    return 'Importing $index of $total';
  }

  @override
  String get importWizardProgressNote =>
      'This can’t be cancelled once it has started. Each competition is written whole or not at all, so if one fails the others stay imported.';

  @override
  String get importWizardProgressNotePilots =>
      'This can’t be cancelled once it has started. The pilots are saved together or not at all.';

  @override
  String get importWizardRailNote =>
      'Nothing is written until you choose Import. Your GliderScore file is only read.';

  @override
  String get importWizardRailNoteDone =>
      'This import is finished. To import again, start a new import from Contests.';

  @override
  String get importWizardRailNoteDonePilots =>
      'This import is finished. To import again, start a new import from Participants.';

  @override
  String get importWizardReadChecking => 'Checking what you imported before…';

  @override
  String get importWizardReadMapping => 'Working out the competitions…';

  @override
  String get importWizardReadNote =>
      'Large files can take a minute. Nothing is written while reading. Cancel drops what has been read so far.';

  @override
  String get importWizardReadOpening => 'Opening the database…';

  @override
  String get importWizardReadPilots => 'Reading the pilots…';

  @override
  String get importWizardReadStopped => 'Reading stopped. Nothing was written.';

  @override
  String get importWizardReadWait => 'Reading the file…';

  @override
  String get importWizardReaderMissingBody =>
      'Soar Score reads GliderScore databases with a helper program that isn’t available here. Reinstall Soar Score for Windows to add it, then try again. Nothing has been read or changed.';

  @override
  String get importWizardReaderMissingCard =>
      'No GliderScore reader on this computer';

  @override
  String get importWizardReaderMissingHint =>
      'Choosing a file is turned off until the reader is available.';

  @override
  String get importWizardReaderMissingReason =>
      'GliderScore files can’t be read here.';

  @override
  String get importWizardReaderMissingTitle =>
      'GliderScore files can’t be read on this computer';

  @override
  String importWizardRefusedPublished(String name) {
    return 'Can’t replace “$name”: its results are published. Unpublish them on the contest’s Publication page, then choose this file again.';
  }

  @override
  String importWizardRefusedSynced(String name) {
    return 'Can’t replace “$name”: it has already been synced to the server, and a synced contest can’t be replaced yet. A future release will let you delete the contest, so it can be imported again.';
  }

  @override
  String get importWizardRepeat => 'Listed more than once';

  @override
  String importWizardReplacesLine(String name, String state) {
    return 'Replaces “$name” in place, keeping its place in your list · $state';
  }

  @override
  String get importWizardRequired => '(required)';

  @override
  String get importWizardRestoreNote =>
      'An import is a point-in-time restore. Each competition is brought in exactly as the file holds it now, whole or not at all. When you’re signed in, the contests then sync to your account, and a synced contest can’t be replaced by importing it again.';

  @override
  String get importWizardResultNew => 'New contest';

  @override
  String get importWizardResultRefused => 'Refused';

  @override
  String get importWizardResultReplaces => 'Replaces a contest';

  @override
  String get importWizardResultSkipped => 'Skipped';

  @override
  String get importWizardResultUnchanged => 'Unchanged';

  @override
  String importWizardRowDrops(String name, String competitions, int number) {
    return 'While $name is skipped, this can’t be imported: $competitions. GliderScore pilot $number flew or was drawn there. Add or update this pilot to keep it.';
  }

  @override
  String importWizardSame(String name) {
    return 'It is the same competition: replace “$name”';
  }

  @override
  String importWizardSameAs(String name) {
    return 'Same as “$name”. Nothing is written.';
  }

  @override
  String get importWizardSameOff =>
      'Off: imported as a new contest next to it.';

  @override
  String get importWizardSameOn =>
      'It is replaced in place and keeps its place in your list.';

  @override
  String get importWizardSaveFailedAfter =>
      'Your participants were saved, but no competition was imported. You can try again.';

  @override
  String get importWizardSaveFailedBody =>
      'Your participants couldn’t be saved, so nothing has been written. You can try again.';

  @override
  String get importWizardSaveFailedTitle => 'The import didn’t go through';

  @override
  String importWizardSelectAll(int count) {
    return 'Select all ($count)';
  }

  @override
  String get importWizardShow => 'Show';

  @override
  String importWizardShowName(String name) {
    return 'Show $name';
  }

  @override
  String get importWizardStatusApplied => 'Applied';

  @override
  String get importWizardStatusFinished => 'Finished';

  @override
  String get importWizardStatusImporting => 'Importing…';

  @override
  String get importWizardStatusReading => 'Reading…';

  @override
  String importWizardStaysColumns(String columns) {
    return 'Pilot details Soar Score has no place for: $columns';
  }

  @override
  String get importWizardStaysHint =>
      'Soar Score doesn’t keep these, so they aren’t imported:';

  @override
  String get importWizardStaysSeeds => 'Draw seeds';

  @override
  String get importWizardStaysTeams =>
      'Team names (teams are named Team 1, Team 2 and so on)';

  @override
  String get importWizardStaysTest => 'Test pilots (last name starting ZZ)';

  @override
  String get importWizardStaysTitle => 'Stays in GliderScore';

  @override
  String get importWizardStepCompetitions => 'Competitions';

  @override
  String get importWizardStepFile => 'Choose file';

  @override
  String get importWizardStepPilots => 'Pilots';

  @override
  String get importWizardStepReview => 'Review and import';

  @override
  String get importWizardStepSummary => 'Import summary';

  @override
  String importWizardSummaryDropped(String competition, String pilots) {
    return '$competition, because of pilots skipped in the review: $pilots';
  }

  @override
  String importWizardSummarySkipped(int count, String names) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count competitions that can’t be imported: $names',
      one: '1 competition that can’t be imported: $names',
    );
    return '$_temp0';
  }

  @override
  String get importWizardTileAdded => 'Participants added';

  @override
  String get importWizardTileAddedSub => 'New to your list';

  @override
  String get importWizardTileCompleted => 'Marked Completed';

  @override
  String get importWizardTileCompletedSub => 'Rounds locked';

  @override
  String get importWizardTileCreated => 'Contests created';

  @override
  String get importWizardTileCreatedShort => 'Created';

  @override
  String get importWizardTileCreatedSub => 'New in your list';

  @override
  String get importWizardTileFailed => 'Failed';

  @override
  String get importWizardTileFlightsLong => 'Scored flights restored';

  @override
  String get importWizardTileFlightsSub => 'Restored from GliderScore';

  @override
  String get importWizardTileLeftOut => 'Left out';

  @override
  String get importWizardTileLeftOutLong => 'Participants left out';

  @override
  String get importWizardTileLeftOutSub =>
      'Skipped, test pilots and unusable rows';

  @override
  String get importWizardTileReplaced => 'Contests replaced';

  @override
  String get importWizardTileReplacedShort => 'Replaced';

  @override
  String get importWizardTileReplacedSub => 'Kept in place';

  @override
  String get importWizardTileUnchangedSub => 'Nothing written';

  @override
  String get importWizardTileUpdated => 'Participants updated';

  @override
  String get importWizardTileUpdatedSub => 'Names never change';

  @override
  String get importWizardTilesContests => 'Contests';

  @override
  String get importWizardTilesPeople => 'Participants and scores';

  @override
  String get importWizardTilesPilots => 'Participants';

  @override
  String get importWizardTitle => 'Import from GliderScore';

  @override
  String importWizardTotalLeftOut(int count) {
    return '$count left out';
  }

  @override
  String importWizardTotalNew(int count) {
    return '$count new';
  }

  @override
  String importWizardTotalSame(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count with no changes',
      one: '1 with no changes',
    );
    return '$_temp0';
  }

  @override
  String importWizardTotalSkipped(int count) {
    return '$count skipped';
  }

  @override
  String importWizardTotalUpdated(int count) {
    return '$count updated';
  }

  @override
  String get importWizardTruncatedTitle =>
      'Only part of the pilot table could be read';

  @override
  String get importWizardTrust => 'File is read-only · nothing written yet';

  @override
  String importWizardTrustDone(String time) {
    return 'Import finished · $time';
  }

  @override
  String get importWizardTrustShort => 'Nothing written yet';

  @override
  String get importWizardTrustWriting => 'Writing to this computer…';

  @override
  String importWizardUnchangedReason(String name) {
    return 'Unchanged since you imported it as “$name”. Nothing will be written.';
  }

  @override
  String importWizardUnusable(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count test pilots or unusable rows',
      one: '1 test pilot or unusable row',
    );
    return '$_temp0';
  }

  @override
  String get importWizardWaiting => 'Waiting';

  @override
  String get importWizardWillCreate => 'Will be created';

  @override
  String importWizardWillReplace(String name) {
    return 'Will replace “$name”, keeping its place in your list.';
  }

  @override
  String get importWizardWillReplaceTitle => 'Will replace';

  @override
  String get importWizardWithoutLinksTitle =>
      'Importing without remembered links';

  @override
  String get importWizardWontImport => 'Won’t be imported';

  @override
  String importWizardWontPilot(String pilots) {
    return 'Not imported, because of pilots skipped on the Pilots step: $pilots.';
  }

  @override
  String get importWizardWordCompetition => 'Competition';

  @override
  String get importWizardWordContest => 'Contest';

  @override
  String importWizardWriting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Writing $count flights…',
      one: 'Writing 1 flight…',
      zero: 'Writing…',
    );
    return '$_temp0';
  }

  @override
  String get importWizardWritten => 'Written';

  @override
  String get importedChipLabel => 'Imported from GliderScore';

  @override
  String importedChipTooltip(String date) {
    return 'Imported from GliderScore on $date';
  }

  @override
  String get importedContestNoteBody =>
      'The draw, scores, re-flights and retirements are as GliderScore held them when the file was made. Importing the competition again replaces them.';

  @override
  String get importedContestNoteNoLanes =>
      'GliderScore used no lanes, so none are set.';

  @override
  String importedContestNoteTitle(String date) {
    return 'Imported from GliderScore on $date';
  }

  @override
  String get inspectionChipLabel => 'Imported copy, not synced';

  @override
  String get inspectionNotice =>
      'This contest was imported for inspection. It stays on this computer: nothing in it is sent to the service, whoever is signed in.';

  @override
  String get invitationsCopyFailed => 'The link could not be copied.';

  @override
  String invitationsCoverage(int have, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total pilots have',
      one: '1 pilot has',
    );
    return '$have of $_temp0 a QR code. Sending creates the rest and emails the pilots who have an address.';
  }

  @override
  String invitationsCoverageAll(int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: 'All $total pilots have',
      one: 'The pilot has',
    );
    return '$_temp0 a QR code. Print the pilot cards to hand them out, or send again to email the link again.';
  }

  @override
  String get invitationsHelperNeedsTeam =>
      'Add this helper to a team to send an invitation.';

  @override
  String get invitationsHelperTeamsOff => 'Turn on teams to invite helpers.';

  @override
  String get invitationsLinkCopied => 'Link copied.';

  @override
  String get invitationsLinkStale =>
      'This pilot’s link was changed by someone else. Reload the page to see the current one.';

  @override
  String get invitationsLinkUnavailable =>
      'This pilot’s link can’t be shown now. Regenerate it to get a new one.';

  @override
  String get invitationsLinkUncertain =>
      'This pilot’s link may have just been replaced. Regenerate again to get the current one.';

  @override
  String get invitationsLoadFailed =>
      'The invitations could not be loaded. Check the connection and retry.';

  @override
  String get invitationsLoading => 'Loading invitations…';

  @override
  String get invitationsMenu => 'Invitations';

  @override
  String get invitationsMenuSend => 'Send invitations';

  @override
  String invitationsMenuSendCount(int count) {
    return 'Send invitations ($count)';
  }

  @override
  String get invitationsNoLinkYet =>
      'This pilot has no invitation yet. Send one first.';

  @override
  String get invitationsNoPilots =>
      'Add pilots to the contest to send invitations.';

  @override
  String get invitationsNotReady => 'Invitations are still loading.';

  @override
  String get invitationsOffline =>
      'You’re offline, so invitations can’t be sent now.';

  @override
  String get invitationsOnlyPilots =>
      'Only pilots and helpers get invitations.';

  @override
  String get invitationsOpenCards => 'Open pilot cards';

  @override
  String get invitationsRegenerateBody =>
      'The old link stops working at once: so do any QR code or email that carries it, and anyone using it is signed out of self-scoring. A new link is created, but it is not emailed. Use Send invitations to send it, and reprint the pilot card if you printed it.';

  @override
  String get invitationsRegenerateConfirm => 'Regenerate';

  @override
  String invitationsRegenerateConflictNotLoadedSnack(String name) {
    return '$name’s link was just changed by someone else, so nothing was replaced here. The list could not be reloaded; reload the page to see the current link.';
  }

  @override
  String invitationsRegenerateConflictSnack(String name) {
    return '$name’s link was just changed by someone else, so nothing was replaced here. The list now shows the current link.';
  }

  @override
  String get invitationsRegenerateFailedSnack =>
      'The link could not be regenerated. The old link still works. Try again.';

  @override
  String invitationsRegenerateTitle(String name) {
    return 'Regenerate the link for $name?';
  }

  @override
  String invitationsRegenerateUncertainSnack(String name) {
    return 'No answer came back for $name. The link may already have been replaced, so the old one may not work. Choose Regenerate again to get the current link.';
  }

  @override
  String invitationsRegeneratedNotLoadedSnack(String name) {
    return 'New link created for $name, but the list could not be reloaded. Reload the page to see it. The old link no longer works.';
  }

  @override
  String invitationsRegeneratedSnack(String name) {
    return 'New link created for $name. The old link no longer works. Use Send invitations to send the new one.';
  }

  @override
  String get invitationsResultClose => 'Close';

  @override
  String get invitationsResultLead =>
      'The links and QR codes are ready. Copy these pilots\' links or print their cards to hand them over.';

  @override
  String get invitationsResultLimit =>
      'Hourly limit of emails reached. Send again later';

  @override
  String get invitationsResultNoAddress => 'No email address on file';

  @override
  String get invitationsResultNotSent => 'Email not sent';

  @override
  String get invitationsResultServiceDown =>
      'Email could not be sent right now, so nobody was emailed. The links and QR codes are ready: copy them or print the cards, or send again later.';

  @override
  String get invitationsResultTitle => 'Some pilots were not emailed';

  @override
  String get invitationsResultUnknown => 'May or may not have been sent';

  @override
  String invitationsResultUnnamed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pilots whose names could not be loaded',
      one: '1 pilot whose name could not be loaded',
    );
    return '$_temp0';
  }

  @override
  String get invitationsSectionTitle => 'Pilot invitations';

  @override
  String get invitationsSelectOne => 'Select one pilot to copy a link.';

  @override
  String get invitationsSelectPilots => 'Select pilots to send invitations.';

  @override
  String invitationsSendAgainNote(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count of these pilots were emailed before and will be emailed again.',
      one: '1 of these pilots was emailed before and will be emailed again.',
    );
    return '$_temp0';
  }

  @override
  String get invitationsSendEmailNote =>
      'Pilots with an email address on file are emailed their link from the notifications address. Replies to that address are not read. The link and QR code work whatever happens to the email.';

  @override
  String get invitationsSendFailedSnack =>
      'The invitations could not be created. Nothing was sent. Try again.';

  @override
  String invitationsSendMissing(int count) {
    return 'Send invitations ($count)';
  }

  @override
  String get invitationsSendNamesTitle => 'Sending to';

  @override
  String invitationsSentNoAddressNote(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pilots have no email address on file.',
      one: '1 pilot has no email address on file.',
    );
    return ' $_temp0';
  }

  @override
  String get invitationsSentNotLoadedSnack =>
      'The invitations were created, but could not be loaded back. Reload the page to see them.';

  @override
  String invitationsSentSnack(int count, int emailed) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count invitations sent',
      one: '1 invitation sent',
    );
    String _temp1 = intl.Intl.pluralLogic(
      emailed,
      locale: localeName,
      other: '$emailed pilots emailed.',
      one: '1 pilot emailed.',
      zero: 'Nobody was emailed.',
    );
    return '$_temp0. $_temp1';
  }

  @override
  String invitationsSentUnconfirmedSnack(int count, int emailed, int unknown) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count invitations sent',
      one: '1 invitation sent',
    );
    return '$_temp0. $emailed confirmed emailed, $unknown not confirmed: they may or may not have been emailed, so check before sending again.';
  }

  @override
  String get invitationsServerUnreachable =>
      'The server can’t be reached, so invitations can’t be sent now.';

  @override
  String get landingCheckingSignIn => 'Checking sign-in…';

  @override
  String get landingContinue => 'Continue';

  @override
  String get landingContinueOffline => 'Continue offline';

  @override
  String get landingCreateAccount => 'Create account';

  @override
  String get landingEditorAddEntry => 'Add entry';

  @override
  String get landingEditorCancel => 'Cancel';

  @override
  String get landingEditorEntries => 'Entries';

  @override
  String get landingEditorEntryLabel => 'Label';

  @override
  String get landingEditorEntryPoints => 'Points';

  @override
  String get landingEditorName => 'Name';

  @override
  String landingEditorRemoveEntry(int n) {
    return 'Remove entry $n';
  }

  @override
  String get landingEditorSave => 'Save';

  @override
  String get landingEditorUnitLabel => 'What the keys mean';

  @override
  String get landingHelp => 'Help';

  @override
  String get landingOfflineNote =>
      'Offline contests stay on this device unless you publish them or sign in to enable synchronization.';

  @override
  String get landingOpenExternalCancel => 'Cancel';

  @override
  String landingOpenExternalContent(String label) {
    return 'You are about to leave Soar Score and open \"$label\" in a new browser tab. Any unsaved local work is not affected.';
  }

  @override
  String landingOpenExternalFailed(String label) {
    return 'Could not open \"$label\".';
  }

  @override
  String get landingOpenExternalOpen => 'Open';

  @override
  String get landingOpenExternalTitle => 'Opening external site';

  @override
  String get landingPickerCreateTable => 'Create a table in Landings';

  @override
  String get landingPickerCurrent => 'Current';

  @override
  String get landingPickerNote =>
      'Any table works for any discipline. Check the unit matches how your scorers measure.';

  @override
  String get landingPickerPreview => 'Preview';

  @override
  String get landingPickerProfileDefault => 'Profile default';

  @override
  String get landingPickerTitle => 'Choose a landing table';

  @override
  String get landingPickerUse => 'Use this table';

  @override
  String get landingPublicSite => 'Public contest site';

  @override
  String get landingRetry => 'Retry';

  @override
  String get landingSignIn => 'Sign in';

  @override
  String get landingSignInUnavailable => 'Sign-in unavailable';

  @override
  String landingSignInUnavailableDetail(String error) {
    return 'The identity provider is currently unreachable: $error.';
  }

  @override
  String get landingSignOut => 'Sign out';

  @override
  String landingSignedInAs(String name) {
    return 'Signed in as $name';
  }

  @override
  String get landingTagline =>
      'Manage and score RC sailplane soaring contests.';

  @override
  String get landingsBackToLandings => 'Back to landings';

  @override
  String landingsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tables',
      one: '1 table',
    );
    return '$_temp0';
  }

  @override
  String get landingsCreateCopy => 'Create copy';

  @override
  String get landingsDeleteCancel => 'Cancel';

  @override
  String get landingsDeleteConfirm => 'Delete';

  @override
  String landingsDeleteConfirmContent(String name) {
    return '$name will be removed.';
  }

  @override
  String get landingsDeleteConfirmTitle => 'Delete landing table?';

  @override
  String landingsDeleteTooltip(String name) {
    return 'Delete $name';
  }

  @override
  String get landingsEmpty => 'No landing tables yet.';

  @override
  String landingsEntries(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count entries',
      one: '1 entry',
    );
    return '$_temp0';
  }

  @override
  String get landingsLabelHeading => 'Label';

  @override
  String get landingsLoadFailed => 'Landing tables could not be loaded.';

  @override
  String get landingsLoading => 'Loading landing tables';

  @override
  String get landingsLockedInUse =>
      'Locked: a contest uses this table, so it cannot be removed.';

  @override
  String landingsLockedNote(String reason) {
    return '$reason A table never changes; create a copy to make a different one.';
  }

  @override
  String get landingsLockedSystem =>
      'System tables are read-only and cannot be removed.';

  @override
  String get landingsPointsHeading => 'Points';

  @override
  String get landingsSystem => 'System';

  @override
  String get landingsTitle => 'Landings';

  @override
  String get landingsUnitFeet => 'Feet';

  @override
  String get landingsUnitMeters => 'Meters';

  @override
  String get landingsUnitPoints => 'Points';

  @override
  String get landingsYours => 'Yours';

  @override
  String get lifecycleCompleted => 'Completed';

  @override
  String get lifecycleConfiguring => 'Configuring';

  @override
  String get lifecycleCreated => 'Created';

  @override
  String get lifecycleReady => 'Ready';

  @override
  String get lifecycleRunning => 'Running';

  @override
  String get localeDe => 'German';

  @override
  String get localeDescription =>
      'Sets the language and how dates and numbers are written for you. This follows your account.';

  @override
  String get localeDevice => 'Use this device\'s language';

  @override
  String get localeEnUs => 'English (United States)';

  @override
  String get localeEs => 'Spanish';

  @override
  String get localeFr => 'French';

  @override
  String get localeHeading => 'Language and formats';

  @override
  String get localeIt => 'Italian';

  @override
  String get localeLabel => 'Language and format';

  @override
  String get localeSaveFailed =>
      'The language could not be saved. It applies until you close the app.';

  @override
  String get matrixActionLocked =>
      'Administration is locked. Unlock the contest to add or redraw rounds.';

  @override
  String get matrixActionNotEditable =>
      'Rounds can be added or redrawn from the first draw until the contest is complete.';

  @override
  String get matrixActionReload => 'Reload the contest before drawing.';

  @override
  String get matrixAddAction => 'Add rounds';

  @override
  String get matrixAddActionBusy => 'Adding rounds…';

  @override
  String get matrixAddConfirmTitle => 'Add rounds?';

  @override
  String matrixAddIntro(int last) {
    return 'The new rounds continue after round $last. Pilots who already met are kept apart as in the first draw, and the fairness summary counts every round. Retired pilots are not drawn.';
  }

  @override
  String get matrixAddRoundsButton => 'Add rounds';

  @override
  String matrixAddRoundsNote(String span) {
    return 'Draws $span.';
  }

  @override
  String get matrixAddTitle => 'Add rounds';

  @override
  String get matrixAdditionalChosenHelp =>
      'Adds a column for each item you tick';

  @override
  String get matrixAdditionalDefaultHelp =>
      'Club, FAI ID and National ID columns';

  @override
  String get matrixAdditionalInfo => 'Additional pilot info';

  @override
  String get matrixAdditionalKept =>
      'Kept as set. They apply again when Compact mode is off.';

  @override
  String get matrixAdditionalUnavailable => 'Not available in compact mode';

  @override
  String get matrixAdvancedSaveFailed =>
      'The section choice could not be saved. It applies until you close the app.';

  @override
  String get matrixAdvancedSubtitle =>
      'Random seed, attempts per round, seed count';

  @override
  String get matrixAdvancedTitle => 'Advanced';

  @override
  String get matrixAllTeams => 'All teams';

  @override
  String get matrixAttemptsHelp =>
      'Groupings the server tries for each round. More attempts can improve fairness.';

  @override
  String get matrixAttemptsLabel => 'Attempts per round';

  @override
  String get matrixBackToBackLabel => 'Back-to-back flights';

  @override
  String get matrixBackToBackOffNote =>
      'No pilot flies the last group of one round and the first group of the next.';

  @override
  String get matrixBackToMatrix => 'Back to matrix';

  @override
  String get matrixChange => 'Change';

  @override
  String matrixChangeInConfig(String label) {
    return 'Change $label in Configuration';
  }

  @override
  String get matrixClearHighlight => 'Clear highlight (Esc)';

  @override
  String get matrixClearSearch => 'Clear search';

  @override
  String get matrixClearTeamFilter => 'Clear team filter';

  @override
  String get matrixClub => 'Club';

  @override
  String get matrixColumns => 'Columns';

  @override
  String get matrixCompactHelp => 'Two columns per page, 9 pt text';

  @override
  String get matrixCompactMode => 'Compact mode';

  @override
  String get matrixConfigChangedBanner =>
      'Configuration changed since this draw';

  @override
  String get matrixConfigFromTitle => 'From contest configuration';

  @override
  String get matrixConfigReadOnlyNote =>
      'Read-only here. Change these in Configuration.';

  @override
  String get matrixConfigRevisionLabel => 'Configuration revision';

  @override
  String get matrixConfirmAddNote =>
      'Rounds can be added again later. The new rounds can be redrawn until they have scores.';

  @override
  String matrixConfirmAdds(String span) {
    return 'Adds $span';
  }

  @override
  String get matrixConfirmCancel => 'Cancel';

  @override
  String matrixConfirmConfiguration(String revision) {
    return 'Configuration revision $revision';
  }

  @override
  String matrixConfirmGroups(int groups, String sizes) {
    return '$groups groups per round ($sizes pilots)';
  }

  @override
  String matrixConfirmPilots(int count) {
    return '$count scoring pilots';
  }

  @override
  String get matrixConfirmRedrawNote =>
      'The replaced rounds can’t be restored. Rounds with scores are not touched.';

  @override
  String matrixConfirmReplaces(String span) {
    return 'Redraws $span';
  }

  @override
  String matrixConfirmRevision(int revision) {
    return 'Current matrix revision $revision';
  }

  @override
  String get matrixConflictFirstBody =>
      'A matrix has already been drawn for this contest, or the contest can no longer be drawn. Reload to see the current state. Your values stay until you reload.';

  @override
  String get matrixConflictTitle => 'This contest changed on the server';

  @override
  String get matrixContestSavedBody =>
      'The matrix isn’t drawn yet. Check the values below and draw it here.';

  @override
  String get matrixContestSavedTitle => 'Your contest is saved';

  @override
  String get matrixContinued => ' (continued)';

  @override
  String get matrixCopySeedTooltip => 'Copy random seed';

  @override
  String get matrixDetailAlgorithm => 'Algorithm';

  @override
  String get matrixDetailConfigurationRevision => 'Configuration revision';

  @override
  String get matrixDetailDrawn => 'Drawn';

  @override
  String get matrixDetailMatrixRevision => 'Matrix revision';

  @override
  String get matrixDetailRandomSeed => 'Random seed';

  @override
  String matrixDistinctOf(int distinct, int total) {
    return '$distinct of $total';
  }

  @override
  String get matrixDrawAction => 'Draw matrix';

  @override
  String get matrixDrawActionBusy => 'Drawing matrix…';

  @override
  String get matrixDrawConfirmAction => 'Draw matrix';

  @override
  String matrixDrawConfirmGroups(int groups, String sizes) {
    return '$groups groups per round ($sizes pilots)';
  }

  @override
  String get matrixDrawConfirmNumbers =>
      'Contest pilot numbers are assigned by this draw.';

  @override
  String matrixDrawConfirmRounds(int count, String rounds) {
    return '$count $rounds';
  }

  @override
  String get matrixDrawConfirmRoundsWord => 'rounds';

  @override
  String get matrixDrawConfirmSeededRounds => 'preliminary seeded rounds';

  @override
  String get matrixDrawConfirmTitle => 'Draw the matrix?';

  @override
  String get matrixDrawConfirmWarning =>
      'The matrix can’t be undone. Unscored rounds can be redrawn afterwards.';

  @override
  String get matrixDrawDetails => 'Draw details';

  @override
  String get matrixDrawFirstTitle => 'Draw the first matrix';

  @override
  String get matrixDrawn => 'Matrix drawn.';

  @override
  String matrixDriftBanner(String differences) {
    return '$differences The matrix is unchanged. Redraw the unscored rounds to apply these changes; rounds with scores keep their draw.';
  }

  @override
  String matrixDriftBannerBlocked(String differences, String reason) {
    return '$differences The matrix is unchanged. $reason';
  }

  @override
  String matrixDropSemantics(int dropNumber) {
    return 'Drop $dropNumber starts after this round';
  }

  @override
  String matrixDropTooltip(int dropNumber) {
    return 'Drop $dropNumber: the lowest round score is dropped once this round is complete';
  }

  @override
  String get matrixEdited => 'Edited';

  @override
  String get matrixErrorsKept => 'Your values are kept. Nothing was drawn.';

  @override
  String get matrixExactlyOnce =>
      'Every scoring pilot appears exactly once in this round';

  @override
  String get matrixFaiId => 'FAI ID';

  @override
  String matrixFairnessCompact(String score) {
    return 'Fairness $score';
  }

  @override
  String matrixFairnessCompactStats(
    String unmet,
    String maxRepeats,
    String mad,
  ) {
    return '$unmet unmet pairs · max $maxRepeats× · MAD $mad';
  }

  @override
  String get matrixFairnessPairsTitle => 'Pilot pairs by number of meetings';

  @override
  String get matrixFairnessScale =>
      '0% is the average of random draws, 100% is the best possible.';

  @override
  String get matrixFairnessScore => 'FAIRNESS SCORE';

  @override
  String get matrixFindName => 'Find pilot by name';

  @override
  String get matrixFindNameOrNumber => 'Find pilot by name or number';

  @override
  String matrixFixFields(int count, String plural) {
    return 'Fix $count field$plural before drawing';
  }

  @override
  String matrixGridCellSemantics(int round, String group, int count) {
    return 'Round $round, group $group, $count pilots';
  }

  @override
  String get matrixGridGroups => 'Groups';

  @override
  String get matrixGridLabel => 'Matrix grid, scrolls in both directions';

  @override
  String matrixGridPilots(int count) {
    return '$count pilots';
  }

  @override
  String matrixGridUpToPilots(int count) {
    return 'up to $count pilots';
  }

  @override
  String matrixGroupLabel(String letter) {
    return 'Group $letter';
  }

  @override
  String matrixGroupMinimum(int min, String team) {
    return 'Minimum $min groups. Team protection keeps teammates apart, and the largest team$team has $min scoring pilots.';
  }

  @override
  String matrixGroupPilots(int count, String plural) {
    return '$count pilot$plural';
  }

  @override
  String matrixGroupRow(String label) {
    return 'Group $label';
  }

  @override
  String matrixGroupSeeded(int rounds) {
    return 'Seeded Man on Man: only the $rounds preliminary rounds are drawn now. Seeded rounds are drawn later from the preliminary results.';
  }

  @override
  String matrixGroupSize(int size, String word) {
    return '$size $word';
  }

  @override
  String get matrixGroupSizesEnter =>
      'Enter groups per round to see the group sizes.';

  @override
  String get matrixGroupSizesMore => 'More groups than scoring pilots';

  @override
  String matrixGroupSizesTitle(
    int groups,
    String groupsPlural,
    String sizes,
    String pilotsPlural,
  ) {
    return '$groups group$groupsPlural: $sizes pilot$pilotsPlural';
  }

  @override
  String matrixGroupsErrorLabel(String error) {
    return 'Groups per round: $error';
  }

  @override
  String matrixGroupsFromRound(int round) {
    return 'From round $round of the current matrix.';
  }

  @override
  String get matrixGroupsLabel => 'Groups per round';

  @override
  String matrixGroupsText(int count) {
    return '$count groups per round';
  }

  @override
  String get matrixHideSummary => 'Hide summary';

  @override
  String get matrixJumpFirst => 'Jump to first';

  @override
  String get matrixLaneModeLabel => 'Lane mode';

  @override
  String get matrixLaneNone => 'None';

  @override
  String get matrixLaneNoneNote => 'Pilots are not given lanes.';

  @override
  String get matrixLaneRandom => 'Random';

  @override
  String get matrixLaneRandomNote => 'Each pilot gets a lane in every group.';

  @override
  String get matrixLaneUniformityLabel => 'Lane uniformity';

  @override
  String get matrixLaneUniformitySub =>
      'spread of lane use, lower is more even; lanes are random within each group';

  @override
  String matrixLiveMatches(int count) {
    return '$count pilots match.';
  }

  @override
  String get matrixLiveNoMatches => 'No pilot matches.';

  @override
  String matrixLiveSelected(String name, int rounds) {
    return '$name highlighted in $rounds rounds. Opponent panel open.';
  }

  @override
  String matrixLiveTeamFilter(String name, int count) {
    return 'Showing $name only: $count pilots in each round.';
  }

  @override
  String get matrixLoadFailed => 'The matrix could not be loaded.';

  @override
  String get matrixLoading => 'Loading matrix…';

  @override
  String get matrixLoadingLabel => 'Loading matrix';

  @override
  String get matrixMaxRepeatsLabel => 'Max repeats';

  @override
  String get matrixMaxRepeatsSub => 'most meetings of one pair';

  @override
  String matrixMeanAbsDeviation(String value) {
    return 'Mean absolute deviation $value';
  }

  @override
  String get matrixMeetsAll => 'Meets every other pilot at least once.';

  @override
  String matrixMoveBlockAlready(int round) {
    return 'The pilot already flies in this group in round $round.';
  }

  @override
  String get matrixMoveBlockCurrent => 'The pilot flies in this group now.';

  @override
  String get matrixMoveBlockGroupLocked =>
      'This group is locked. Unlock the group first.';

  @override
  String get matrixMoveBlockRoundLocked =>
      'This round is locked. Unlock the round first.';

  @override
  String get matrixMoveBlockTeam =>
      'Team protection is on and a teammate flies in this group.';

  @override
  String get matrixMoveCancel => 'Cancel';

  @override
  String get matrixMoveChanged =>
      'The matrix or the contest changed since this page loaded. Nothing was moved. Reload to see the current matrix.';

  @override
  String get matrixMoveChecking => 'Checking scores…';

  @override
  String get matrixMoveConfirm => 'Move pilot';

  @override
  String get matrixMoveConfirmDiscard => 'Discard score and move';

  @override
  String matrixMoveFrom(int round, String group) {
    return 'Now flying round $round, group $group.';
  }

  @override
  String matrixMoveFromLane(int round, String group, int lane) {
    return 'Now flying round $round, group $group, lane $lane.';
  }

  @override
  String get matrixMoveGroupHeading => 'Move to group';

  @override
  String matrixMoveGroupLabel(String group) {
    return 'Group $group';
  }

  @override
  String get matrixMoveGroupRequired => 'Choose a group to move the pilot to.';

  @override
  String get matrixMoveLane => 'Lane';

  @override
  String matrixMoveLaneFree(int lane) {
    return 'Lane $lane';
  }

  @override
  String get matrixMoveLaneRequired => 'Choose a lane.';

  @override
  String matrixMoveLaneTaken(int lane, String name) {
    return 'Lane $lane, taken by $name';
  }

  @override
  String get matrixMoveLocked =>
      'Administration is locked. Unlock the contest to move a pilot.';

  @override
  String get matrixMoveMenu => 'Move';

  @override
  String get matrixMoveNetwork =>
      'Soar Score can\'t reach the server. Nothing was moved. Try again.';

  @override
  String get matrixMoveNotEditable =>
      'Pilots can be moved once the matrix is drawn and until the contest is complete.';

  @override
  String get matrixMoveNotIdeal => 'Not ideal';

  @override
  String get matrixMoveReasonHasScores =>
      'Pilots in this group already have scores.';

  @override
  String get matrixMoveReasonHelp =>
      'Required. Kept with the move in the history.';

  @override
  String get matrixMoveReasonLabel => 'Reason';

  @override
  String get matrixMoveReasonRequired => 'Enter a reason.';

  @override
  String get matrixMoveReasonRoundCompleted =>
      'This round appears to be completed.';

  @override
  String get matrixMoveReasonTeammate => 'A teammate flies in this group.';

  @override
  String get matrixMoveRecommended => 'Recommended';

  @override
  String get matrixMoveReload => 'Reload';

  @override
  String get matrixMoveRound => 'Round';

  @override
  String matrixMoveRoundOption(int round) {
    return 'Round $round';
  }

  @override
  String get matrixMoveScoredWarning =>
      'This flight has a score. Moving the pilot discards it: the score stays in the history as a reset and no longer counts. This is not the standard way to correct a flight, so check that you want this before you continue.';

  @override
  String matrixMoveScoresFailed(String error) {
    return 'The scores could not be checked, so the pilot was not moved. $error';
  }

  @override
  String get matrixMoveSourceGroupLocked =>
      'The pilot\'s group is locked. Unlock the group before moving the pilot.';

  @override
  String get matrixMoveSourceRetired =>
      'This pilot has retired and cannot be moved.';

  @override
  String get matrixMoveSourceScoreLocked =>
      'The pilot\'s score is locked. Unlock the score before moving the pilot.';

  @override
  String matrixMoveTitle(String name) {
    return 'Move $name';
  }

  @override
  String get matrixMoveWorking => 'Moving…';

  @override
  String get matrixMovedHeading => 'Moves';

  @override
  String get matrixMovedLabel => 'Moved';

  @override
  String matrixMovedLine(int round, String reason) {
    return 'Round $round: $reason';
  }

  @override
  String get matrixNationalId => 'National ID';

  @override
  String get matrixNeedsAttention => 'Needs attention';

  @override
  String get matrixNetworkFirstBody =>
      'The matrix wasn’t drawn and the page hasn’t changed. Your values are kept.';

  @override
  String get matrixNetworkTitle => 'Couldn’t reach the server';

  @override
  String matrixNeverMeets(int count) {
    return 'Never meets ($count)';
  }

  @override
  String matrixNoGroupWith(String name) {
    return 'Pilots in no group with $name.';
  }

  @override
  String get matrixNoMatrixIntro =>
      'No flight matrix has been drawn for this contest. Draw the first matrix here; afterwards you can add rounds and redraw the rounds without scores.';

  @override
  String get matrixNoMatrixTitle => 'No matrix drawn yet';

  @override
  String matrixNoPilotMatches(String query) {
    return 'No pilot matches “$query”';
  }

  @override
  String get matrixNoTeam => 'No team';

  @override
  String matrixNonFlyingExcluded(int count, String plural) {
    return '$count non-flying participant$plural excluded.';
  }

  @override
  String matrixNoteEdited(int configured) {
    return 'Differs from the suggested value ($configured). Changing it here doesn’t change the contest configuration.';
  }

  @override
  String matrixNoteFrom(String source, String text) {
    return 'From $source: $text';
  }

  @override
  String get matrixNoteNoValue =>
      'Contest configuration has no value. Enter one here, or set it in Configuration.';

  @override
  String get matrixOpen => 'Open';

  @override
  String get matrixOpenConfiguration => 'Open Configuration';

  @override
  String get matrixOpponentOnce => 'once';

  @override
  String matrixOpponentTimes(int count) {
    return '$count times';
  }

  @override
  String matrixOpponentsCount(int met, int total) {
    return 'Opponents ($met of $total)';
  }

  @override
  String matrixOpponentsOf(String name) {
    return 'Opponents of $name';
  }

  @override
  String get matrixOpponentsSub => 'Most meetings first. Repeats are marked.';

  @override
  String get matrixPilotActions => 'Pilot actions';

  @override
  String matrixPilotMoved(String name) {
    return '$name moved.';
  }

  @override
  String matrixPilotNo(String number) {
    return 'No. $number';
  }

  @override
  String get matrixPilotsInDrawLabel => 'Pilots in the draw';

  @override
  String matrixPilotsInDrawValue(int count, String plural) {
    return '$count scoring pilot$plural';
  }

  @override
  String matrixPilotsMatch(int count, String plural, String es) {
    return '$count pilot$plural match$es';
  }

  @override
  String matrixPilotsOnce(int count) {
    return '$count pilots, each once';
  }

  @override
  String matrixPlace(int round, String group) {
    return 'R$round · $group';
  }

  @override
  String matrixPlaceLane(String place, int lane) {
    return '$place · L$lane';
  }

  @override
  String matrixReFlightGroupLabel(String letter, int number) {
    return 'Group $letter, re-flight $number';
  }

  @override
  String matrixReFlightGroupName(String letter, int number) {
    return '$letter, re-flight $number';
  }

  @override
  String get matrixReasonHint => 'Kept in the matrix history';

  @override
  String get matrixReasonLabel => 'Reason (optional)';

  @override
  String get matrixRedrawAction => 'Redraw rounds';

  @override
  String get matrixRedrawActionBusy => 'Redrawing rounds…';

  @override
  String get matrixRedrawAllScored =>
      'Every round has scores, so there is nothing to redraw.';

  @override
  String get matrixRedrawButton => 'Redraw unscored rounds';

  @override
  String get matrixRedrawConfirmTitle => 'Redraw unscored rounds?';

  @override
  String matrixRedrawGroupLocked(int round) {
    return 'A group of round $round is locked. Unlock it before redrawing.';
  }

  @override
  String matrixRedrawIntro(String span) {
    return 'Replaces the unscored $span. Earlier rounds stay as they are and count toward who has met whom. Retired pilots are not drawn. Each redraw uses a new random seed unless you set one under Advanced.';
  }

  @override
  String matrixRedrawRoundLocked(int round) {
    return 'Round $round is locked. Unlock it before redrawing.';
  }

  @override
  String matrixRedrawRoundsNote(String span) {
    return 'Draws $span in place of the unscored rounds.';
  }

  @override
  String matrixRedrawRoundsRemoved(String span, String removed) {
    return 'Draws $span. $removed will be removed.';
  }

  @override
  String get matrixRedrawTitle => 'Redraw unscored rounds';

  @override
  String get matrixReload => 'Reload';

  @override
  String get matrixReset => 'Reset';

  @override
  String matrixResetTo(String value) {
    return 'Reset to $value';
  }

  @override
  String matrixRoundLabel(int round) {
    return 'Round $round';
  }

  @override
  String matrixRoundLabelNotDrawn(int round) {
    return 'Round $round · not drawn';
  }

  @override
  String get matrixRoundLocked => 'Round locked';

  @override
  String matrixRoundRow(int ordinal) {
    return 'Round $ordinal';
  }

  @override
  String matrixRoundSpan(int count, int first, int last) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'rounds $first to $last',
      one: 'round $first',
    );
    return '$_temp0';
  }

  @override
  String matrixRoundTitle(int round) {
    return 'Round $round';
  }

  @override
  String get matrixRoundsAdded => 'Rounds added.';

  @override
  String get matrixRoundsConflict =>
      'The matrix changed on the server. Reload to see the current state. Your values stay until you reload.';

  @override
  String get matrixRoundsLabel => 'Number of rounds';

  @override
  String get matrixRoundsNetworkFailure =>
      'The matrix wasn’t changed and the page hasn’t changed. Your values are kept.';

  @override
  String get matrixRoundsRedrawn => 'Rounds redrawn.';

  @override
  String get matrixRoundsRejected => 'The server did not change the matrix';

  @override
  String matrixRoundsText(int count) {
    return '$count rounds';
  }

  @override
  String get matrixRoundsToAdd => 'Rounds to add';

  @override
  String get matrixRoundsToDraw => 'Rounds to draw';

  @override
  String get matrixRowHighlighted => ', highlighted';

  @override
  String matrixRowLane(int lane) {
    return ', lane $lane';
  }

  @override
  String matrixRowLaneShort(int lane) {
    return 'L$lane';
  }

  @override
  String get matrixRowMatched => ', search match';

  @override
  String get matrixRowNoTeam => 'no team';

  @override
  String matrixRowPilot(String number, String name) {
    return 'Pilot $number, $name';
  }

  @override
  String matrixRowRoundGroup(int round, String group) {
    return ', round $round, group $group';
  }

  @override
  String get matrixSeedCopied => 'Random seed copied.';

  @override
  String get matrixSeedCountHelp =>
      'Independent starts the server runs. The fairest result is kept.';

  @override
  String get matrixSeedCountLabel => 'Seed count';

  @override
  String get matrixSeedHelp =>
      'Same seed and settings give the same matrix. Leave blank and the server picks one.';

  @override
  String get matrixSeedHint => 'Pick one for me';

  @override
  String get matrixSeedLabel => 'Random seed';

  @override
  String get matrixSeededOneRound => 'Seeded rounds are drawn one at a time.';

  @override
  String matrixSeededPrelimNote(int count) {
    return 'Only the $count preliminary rounds are drawn now.';
  }

  @override
  String get matrixSeededRoundsLabel => 'Preliminary seeded rounds';

  @override
  String matrixSeededRoundsText(int count) {
    return '$count preliminary seeded rounds';
  }

  @override
  String matrixSeededStatusDone(int rounds) {
    return 'Seeded Man on Man: $rounds preliminary rounds, all scored. A seeded round also needs official scores and current standings; the server checks this when you draw.';
  }

  @override
  String matrixSeededStatusWaiting(int rounds, int missing) {
    return 'Seeded Man on Man: $rounds preliminary rounds, $missing flights still need a score. A seeded round can be drawn once they are official.';
  }

  @override
  String get matrixSelectAgain =>
      'Select the pilot again or press Esc to clear.';

  @override
  String get matrixServerPrefix => 'Server: ';

  @override
  String get matrixServerRejected => 'The server rejected the draw';

  @override
  String get matrixShowAllDrawn => 'Show all drawn rounds';

  @override
  String get matrixShowAllRounds => 'Show all rounds';

  @override
  String get matrixShowSummary => 'Show summary';

  @override
  String get matrixSourceConfiguration => 'contest configuration';

  @override
  String get matrixSourceWizard => 'the New Contest wizard';

  @override
  String get matrixSummarySaveFailed =>
      'The summary choice could not be saved. It applies until you close the app.';

  @override
  String matrixTableLabel(int page) {
    return 'Page $page';
  }

  @override
  String matrixTableLabelColumn(int page, int column) {
    return 'Page $page, column $column';
  }

  @override
  String get matrixTasksConfirmList => 'Tasks, saved before the draw';

  @override
  String get matrixTasksConfirmStay => 'These tasks stay';

  @override
  String get matrixTasksContestSaved => 'Your contest and its tasks are saved';

  @override
  String matrixTasksGoToRound(int round) {
    return 'Go to round $round';
  }

  @override
  String get matrixTasksIntroAdd =>
      'The suggestions and warnings also take the rounds already in the matrix into account.';

  @override
  String get matrixTasksIntroDraw =>
      'The draw decides who flies with whom. The tasks decide what each round flies. When you draw, your tasks are saved first.';

  @override
  String get matrixTasksIntroRedraw =>
      'The groups are drawn again. The tasks stay, and you can still change them here.';

  @override
  String get matrixTasksKeptAdd =>
      'Your tasks are saved. The rounds were not added.';

  @override
  String get matrixTasksKeptCancelled =>
      'You cancelled the draw. Everything below is as you left it.';

  @override
  String get matrixTasksKeptDraw =>
      'Your tasks are saved. The matrix was not drawn.';

  @override
  String get matrixTasksKeptFailed =>
      'Everything below is as you left it, so you can try again.';

  @override
  String get matrixTasksKeptNoAnswer =>
      'The server did not answer. Everything below is as you left it, so you can try again.';

  @override
  String get matrixTasksKeptRedraw =>
      'Your tasks are saved. The rounds were not redrawn.';

  @override
  String get matrixTasksLeaveBody =>
      'The tasks you changed are not saved and will be lost.';

  @override
  String get matrixTasksLeaveDiscard => 'Leave without saving';

  @override
  String get matrixTasksLeaveKeep => 'Keep editing';

  @override
  String get matrixTasksLeaveTitle => 'Leave without saving the tasks?';

  @override
  String get matrixTasksNeedRounds =>
      'Enter a valid number of rounds to choose their tasks.';

  @override
  String matrixTasksNeeded(int count, String rounds) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Rounds $rounds need a task.',
      one: 'Round $rounds needs a task.',
    );
    return '$_temp0';
  }

  @override
  String get matrixTasksNotSaved => 'Your tasks were not saved';

  @override
  String matrixTasksNotSavedBody(String reason) {
    return '$reason The tasks you chose are kept here.';
  }

  @override
  String get matrixTasksNotSavedChanged =>
      'The contest changed on the server. Reload to get the latest version. The tasks you chose are kept here.';

  @override
  String get matrixTasksNotSavedDraw =>
      'Your tasks were not saved, so nothing was drawn';

  @override
  String get matrixTasksRemovalFailed =>
      'The rounds were redrawn, but the tasks of the removed rounds could not be removed. They will be suggested when you add rounds.';

  @override
  String matrixTasksRemovedDraw(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Saving or drawing removes these tasks:',
      one: 'Saving or drawing removes this task:',
    );
    return '$_temp0';
  }

  @override
  String get matrixTasksRemovedHint =>
      'Raise the number of rounds again to undo this.';

  @override
  String matrixTasksRemovedRedraw(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'The redraw removes these rounds and their tasks:',
      one: 'The redraw removes this round and its task:',
    );
    return '$_temp0';
  }

  @override
  String matrixTasksRoundsEdited(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'The saved tasks are for $count rounds.',
      one: 'The saved tasks are for 1 round.',
    );
    return '$_temp0';
  }

  @override
  String get matrixTasksRoundsEmpty => 'Each round gets a task below.';

  @override
  String matrixTasksRoundsFromTasks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rounds',
      one: '1 round',
    );
    return 'From the saved tasks: $_temp0';
  }

  @override
  String matrixTasksRoundsFull(int max) {
    return 'This contest already has $max rounds, the most it can have.';
  }

  @override
  String get matrixTasksSave => 'Save tasks';

  @override
  String get matrixTasksSavedOnly =>
      'Tasks saved. The matrix is not drawn yet.';

  @override
  String get matrixTasksSaving => 'Saving tasks…';

  @override
  String get matrixTasksStored => 'The tasks are saved';

  @override
  String get matrixTasksUnsaved =>
      'Your changes to the tasks are not saved yet';

  @override
  String matrixTeamFilterLabel(String name) {
    return 'Team: $name';
  }

  @override
  String get matrixTeamProtectionNote =>
      'Teammates never fly in the same group.';

  @override
  String get matrixTeamProtectionSeededOffNote =>
      'Off because Seeded order is on.';

  @override
  String get matrixTeamsOutlinedNote =>
      'Teams 13 and up use outlined markers. Their letters stay unique.';

  @override
  String get matrixTryAgain => 'Try again';

  @override
  String get matrixUnavailableBody =>
      'Soar Score can’t reach the server, so the matrix can’t be shown. Nothing on this contest has changed.';

  @override
  String get matrixUnavailableTitle => 'Matrix unavailable';

  @override
  String get matrixUnmetLabel => 'Unmet opponents';

  @override
  String get matrixUnmetSub => 'pairs who never meet';

  @override
  String get matrixValueOff => 'Off';

  @override
  String get matrixValueOn => 'On';

  @override
  String get modelsAddButton => 'Add a model';

  @override
  String modelsCellCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count models',
      one: '1 model',
    );
    return '$_temp0';
  }

  @override
  String get modelsCellNone => 'No models entered';

  @override
  String get modelsCellNoneTooltip =>
      'A pilot without a model is fine. Add models any time.';

  @override
  String modelsDetailContestId(String value) {
    return 'Contest $value';
  }

  @override
  String modelsDetailModelId(String value) {
    return 'ID $value';
  }

  @override
  String get modelsDialogEmpty =>
      'No models yet. The contest can go ahead without them.';

  @override
  String modelsDialogTitle(String name) {
    return 'Models for $name';
  }

  @override
  String get modelsDone => 'Done';

  @override
  String get modelsDuplicate =>
      'This pilot already has a model with the same name, manufacturer and ID.';

  @override
  String modelsEditEntry(String model) {
    return 'Edit $model';
  }

  @override
  String modelsEditTooltip(String name) {
    return 'Edit models for $name';
  }

  @override
  String get modelsFieldContestId => 'Contest identifier';

  @override
  String get modelsFieldContestIdHelper =>
      'Applied by you for this contest, such as a serial number';

  @override
  String get modelsFieldManufacturer => 'Manufacturer';

  @override
  String get modelsFieldModelId => 'Model ID';

  @override
  String get modelsFieldModelIdHelper =>
      'The marking the pilot put on the model';

  @override
  String get modelsFieldName => 'Model name *';

  @override
  String get modelsFormCancel => 'Cancel';

  @override
  String get modelsNameRequired => 'Enter a model name.';

  @override
  String get modelsPickHint => 'Or type a new one below';

  @override
  String get modelsPickLabel => 'Pick one of their models';

  @override
  String get modelsProfileRetry => 'Retry';

  @override
  String get modelsProfileUnavailable =>
      'Their saved models could not be loaded. You can still type a model.';

  @override
  String modelsRemoveEntry(String model) {
    return 'Remove $model';
  }

  @override
  String get modelsSaveAdd => 'Add model';

  @override
  String get modelsSaveEdit => 'Save model';

  @override
  String modelsSaveFailed(String error) {
    return 'The model could not be saved. $error';
  }

  @override
  String get modelsStale =>
      'This pilot\'s models were changed elsewhere. Close this window to refresh them, then try again.';

  @override
  String get panelsDescription =>
      'Panels you hide or minimize, such as the matrix summary, stay that way on this device for your account, in every contest.';

  @override
  String get panelsHeading => 'Panels';

  @override
  String get panelsResetButton => 'Reset panels to defaults';

  @override
  String get panelsResetDone => 'Panels are back to their defaults.';

  @override
  String get panelsResetSaveFailed =>
      'The reset could not be saved. It applies until you close the app.';

  @override
  String get participantActionCopy => 'Copy invitation URL';

  @override
  String get participantActionRegenerate => 'Regenerate invitation URL';

  @override
  String get participantActionRemove => 'Remove';

  @override
  String get participantActionSend => 'Send invitation';

  @override
  String get participantActions => 'Participant actions';

  @override
  String get participantBulkNothing => 'Nothing entered yet';

  @override
  String get participantBulkSelectionHasFlights =>
      'The selection contains a pilot with flights.';

  @override
  String get participantClassNone => 'No class';

  @override
  String get participantClassNotScored => 'Not scored';

  @override
  String get participantClassRequired => 'Required';

  @override
  String participantClassSemantics(String name) {
    return 'Class for $name';
  }

  @override
  String get participantColumnClass => 'Class *';

  @override
  String get participantColumnEmail => 'Email';

  @override
  String get participantColumnModels => 'Models';

  @override
  String get participantColumnName => 'Name';

  @override
  String get participantColumnPilotNo => 'Pilot no.';

  @override
  String get participantColumnRole => 'Role';

  @override
  String get participantColumnStatus => 'Status';

  @override
  String get participantColumnTeam => 'Team';

  @override
  String get participantDiscardAndLeave => 'Discard and leave';

  @override
  String get participantEditorAddTitle => 'Add participant';

  @override
  String get participantEditorAddToContest => 'Add to contest';

  @override
  String participantEditorAddedSnack(String name) {
    return '$name added';
  }

  @override
  String get participantEditorBackToWizard => 'Back to contest setup';

  @override
  String get participantEditorCancel => 'Cancel';

  @override
  String get participantEditorChangeEmail => 'Change the email';

  @override
  String get participantEditorChooseOption =>
      'Choose an option above to continue.';

  @override
  String get participantEditorClearKept => 'Clear them';

  @override
  String get participantEditorCountry => 'Country';

  @override
  String get participantEditorDiscard => 'Discard';

  @override
  String get participantEditorDiscardAndClose => 'Close and discard';

  @override
  String get participantEditorDiscardBody =>
      'Your unsaved changes will be lost.';

  @override
  String get participantEditorDiscardClosing =>
      'Closing the app will lose your unsaved changes to this participant.';

  @override
  String get participantEditorDiscardTitle => 'Discard changes?';

  @override
  String participantEditorDuplicateAdds(String name) {
    return 'Adds $name to this contest. Nothing new is created and what you typed here isn’t saved.';
  }

  @override
  String get participantEditorDuplicateCompare =>
      'Compare the two and choose. Matching ignores upper and lower case.';

  @override
  String get participantEditorDuplicateEntered => 'What you entered';

  @override
  String get participantEditorDuplicateExisting => 'Existing participant';

  @override
  String get participantEditorDuplicateLead =>
      'Decision needed. Nothing has been saved.';

  @override
  String participantEditorDuplicateNote(String name) {
    return 'Two participants cannot share an email. Go back and enter a different one for $name.';
  }

  @override
  String participantEditorDuplicateOpens(String name) {
    return 'Opens $name. Nothing new is created and what you typed here isn’t saved.';
  }

  @override
  String get participantEditorDuplicateTitle =>
      'Someone with this email already exists';

  @override
  String participantEditorEmailPrefix(String letter) {
    return 'Email hidden, starts with $letter';
  }

  @override
  String get participantEditorKeepClubLocation =>
      'Keep club and location for the next participant';

  @override
  String get participantEditorKeepClubLocationSub =>
      'Used by Save and add another, so a row of pilots from one club needs them once.';

  @override
  String get participantEditorKeepEditing => 'Keep editing';

  @override
  String participantEditorKeptTitle(String name) {
    return 'Club and location kept from $name.';
  }

  @override
  String get participantEditorLoadFailedTitle =>
      'Couldn’t load this participant';

  @override
  String get participantEditorLoading => 'Loading participant';

  @override
  String get participantEditorLoadingText => 'Loading participant…';

  @override
  String get participantEditorNoClub => 'No club';

  @override
  String get participantEditorNoLocation => 'No location';

  @override
  String get participantEditorNoName => 'No name';

  @override
  String get participantEditorReloadLatest => 'Reload their version';

  @override
  String get participantEditorResolveConflict =>
      'Resolve the conflict above to save.';

  @override
  String get participantEditorReuseDetails =>
      'Details are reused in every contest you add them to.';

  @override
  String get participantEditorReviewApply => 'Save with these choices';

  @override
  String get participantEditorReviewBlank => '(blank)';

  @override
  String get participantEditorReviewBody =>
      'Choose the value to keep for each field that differs. Fields you changed start on your version; fields only they changed start on theirs.';

  @override
  String get participantEditorReviewReload => 'Reload their version';

  @override
  String get participantEditorReviewStart => 'Review differences';

  @override
  String get participantEditorReviewTheirVersion => 'Their version';

  @override
  String get participantEditorReviewTitle => 'Review differences';

  @override
  String get participantEditorReviewYourVersion => 'Your version';

  @override
  String get participantEditorSaveAnother => 'Save and add another';

  @override
  String get participantEditorSaveChanges => 'Save changes';

  @override
  String get participantEditorSaveFailedKept =>
      'Nothing was saved and your entries are kept, so it’s safe to try again.';

  @override
  String get participantEditorSaveFailedTitle => 'Couldn’t save';

  @override
  String get participantEditorSaveFailedTry => 'Try again';

  @override
  String get participantEditorSaving => 'Saving…';

  @override
  String participantEditorStaleBody(String fields, String verb) {
    return '$fields $verb changed elsewhere. Nothing was saved, and your edits are kept.';
  }

  @override
  String get participantEditorStaleTitle =>
      'This participant was changed elsewhere since you opened it.';

  @override
  String participantEditorStorage(String storage) {
    return 'Storage: $storage';
  }

  @override
  String get participantEditorThisPerson => 'this person';

  @override
  String get participantEditorUnsaved => 'Unsaved changes';

  @override
  String get participantEditorUseExisting => 'Use existing participant';

  @override
  String get participantEditorWas => 'was';

  @override
  String get participantEditorWere => 'were';

  @override
  String get participantEmailHas => 'Has email';

  @override
  String get participantEmailHasExplanation => 'Email on the profile';

  @override
  String get participantEmailNone => 'None';

  @override
  String get participantEmailNoneExplanation => 'No email on the profile';

  @override
  String get participantEmailPrivate => 'Private';

  @override
  String get participantEmailPrivateExplanation =>
      'This person hasn’t allowed their email to be shown.';

  @override
  String participantLeaveBody(int count, String plural, String action) {
    return 'You have unsaved changes to $count participant$plural. $action discards them.';
  }

  @override
  String get participantLeaveClosing => 'Closing the app';

  @override
  String get participantLeaveLeaving => 'Leaving';

  @override
  String get participantLeaveTitle => 'Leave with unsaved changes?';

  @override
  String get participantLoadFailed => 'The participants could not be loaded.';

  @override
  String get participantLoading => 'Loading the participants';

  @override
  String get participantNameFlights => 'Has flights';

  @override
  String participantNeeds(String issues) {
    return 'Needs $issues';
  }

  @override
  String get participantNoApi => 'No API client is available.';

  @override
  String get participantReady => 'Ready';

  @override
  String get participantRemoveHasFlights =>
      'Pilots with flights can’t be removed.';

  @override
  String get participantRemoveUnavailable =>
      'Participants can’t be removed from this contest now.';

  @override
  String participantRoleNotAvailable(String role) {
    return '$role (not available: has flights)';
  }

  @override
  String participantRoleSemantics(String name) {
    return 'Role for $name';
  }

  @override
  String participantSelect(String name) {
    return 'Select $name';
  }

  @override
  String get participantSelectAll => 'Select all';

  @override
  String get participantStatusNonFlying => 'Non-flying';

  @override
  String get participantStay => 'Stay';

  @override
  String get participantTeamNone => 'No team';

  @override
  String participantTeamSemantics(String name) {
    return 'Team for $name';
  }

  @override
  String get participantThisContest => 'this contest';

  @override
  String get participantsBackToParticipants => 'Back to participants';

  @override
  String get participantsCity => 'City';

  @override
  String get participantsClub => 'Club';

  @override
  String participantsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count participants',
      one: '1 participant',
    );
    return '$_temp0';
  }

  @override
  String participantsCountOf(int shown, int total) {
    return '$shown of $total';
  }

  @override
  String get participantsCountry => 'Country';

  @override
  String get participantsDeleteCancel => 'Cancel';

  @override
  String get participantsDeleteConfirm => 'Delete';

  @override
  String participantsDeleteContent(String name) {
    return '$name will be removed from your participant list.';
  }

  @override
  String get participantsDeleteTitle => 'Delete participant?';

  @override
  String participantsDeleteTooltip(String name) {
    return 'Delete $name';
  }

  @override
  String get participantsEdit => 'Edit';

  @override
  String get participantsEmailPrivate =>
      'Email (private, used for matching only)';

  @override
  String get participantsEmpty => 'No participants yet.';

  @override
  String get participantsEmptyImportHint =>
      'Have a list of pilots? Import them from a CSV file.';

  @override
  String get participantsEmptyText =>
      'Add people you’ve saved before, or create a new one.';

  @override
  String get participantsEmptyTitle => 'No participants yet';

  @override
  String get participantsFaiNumber => 'FAI number';

  @override
  String get participantsLabelLocal => 'Local';

  @override
  String get participantsLabelRemote => 'Remote';

  @override
  String get participantsLoadFailed => 'Participants could not be loaded.';

  @override
  String get participantsLoading => 'Loading participants';

  @override
  String get participantsNationalOrgId => 'National organization ID';

  @override
  String get participantsNoMatch => 'No participants match.';

  @override
  String get participantsRefreshDetails => 'Refresh';

  @override
  String participantsRefreshDetailsTooltip(String name) {
    return 'Check $name\'s details in the pilot directory';
  }

  @override
  String get participantsSearchHint =>
      'Search by name, email, FAI number or national ID';

  @override
  String get participantsSectionContact => 'Contact';

  @override
  String get participantsSectionIdentification => 'Identification';

  @override
  String get participantsSectionLocation => 'Location';

  @override
  String get participantsState => 'State/province';

  @override
  String get participantsTableLabel => 'Contest participants';

  @override
  String get participantsTitle => 'Participants';

  @override
  String get pilotAccountsCheckRest => 'Check the rest';

  @override
  String get pilotAccountsFindButton => 'Find pilot accounts';

  @override
  String pilotAccountsFoundHeading(int count) {
    return 'Pilot accounts found: $count';
  }

  @override
  String get pilotAccountsFoundHint =>
      'Linking connects the pilot’s account to your pilot entry. Your pilot’s details are not changed.';

  @override
  String pilotAccountsLinkButton(int count) {
    return 'Link $count selected';
  }

  @override
  String pilotAccountsLinkFailed(int count) {
    return 'Could not link: $count. They may no longer be listed. You can try again.';
  }

  @override
  String pilotAccountsLinked(int count) {
    return 'Linked: $count.';
  }

  @override
  String get pilotAccountsLinking => 'Linking pilot accounts…';

  @override
  String get pilotAccountsNoneFound => 'No listed pilot account matched.';

  @override
  String pilotAccountsNotChecked(int count) {
    return 'Not checked yet: $count.';
  }

  @override
  String get pilotAccountsOffer =>
      'Some of these pilots may already have an RC Soar Score account. You can look for them in the pilot directory and link them. Only pilots who chose to be listed are found.';

  @override
  String pilotAccountsRateLimited(int count) {
    return 'Too many requests for now. Not done yet: $count. Try again in a few minutes.';
  }

  @override
  String get pilotAccountsSearching => 'Looking in the pilot directory…';

  @override
  String pilotAccountsSkipped(int count) {
    return 'Not looked up: $count (no email, FAI number or national ID, or already linked).';
  }

  @override
  String get pilotAccountsUnavailable =>
      'The pilot directory could not be reached. Try again later.';

  @override
  String get pilotCardsCancel => 'Cancel';

  @override
  String get pilotCardsDismiss => 'Dismiss';

  @override
  String get pilotCardsFailedLead => 'QR codes could not be created.';

  @override
  String get pilotCardsFailedText =>
      'No QR codes were added. Check the connection and try again, or print without QR codes.';

  @override
  String get pilotCardsLoadCodes => 'Load QR codes';

  @override
  String get pilotCardsLoadFailedLead => 'QR codes could not be loaded.';

  @override
  String get pilotCardsLoadFailedText =>
      'The cards print without QR codes until they load. Check the connection and retry.';

  @override
  String get pilotCardsMissingAll =>
      'Some cards have no QR code. Send invitations to add them.';

  @override
  String pilotCardsMissingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cards have',
      one: '1 card has',
    );
    return '$_temp0 no QR code. Send invitations to add them.';
  }

  @override
  String get pilotCardsMissingLead => 'No QR code.';

  @override
  String pilotCardsMissingReason(String reason) {
    return '$reason You can still print without QR codes.';
  }

  @override
  String get pilotCardsNotLoadedLead => 'QR codes were created.';

  @override
  String get pilotCardsNotLoadedText =>
      'The QR codes could not be loaded, so the cards do not show them yet. No need to create them again: they already exist.';

  @override
  String get pilotCardsOfflineLead => 'Offline.';

  @override
  String get pilotCardsOfflineText =>
      'Connect to send invitations. QR codes already issued still print.';

  @override
  String pilotCardsQrCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count QR codes',
      one: '1 QR code',
    );
    return '$_temp0';
  }

  @override
  String pilotCardsReminderNone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'None of these $count cards have a QR code yet.',
      one: 'This card doesn’t have a QR code yet.',
    );
    return '$_temp0 Pilots without one can’t scan to enter scores.';
  }

  @override
  String get pilotCardsReminderOffline =>
      'You’re offline, so invitations can’t be sent now. QR codes already issued still print.';

  @override
  String get pilotCardsReminderSend => 'Send invitations and print';

  @override
  String pilotCardsReminderSome(int missing, int selected) {
    String _temp0 = intl.Intl.pluralLogic(
      selected,
      locale: localeName,
      other: '$selected cards',
      one: '1 card',
    );
    String _temp1 = intl.Intl.pluralLogic(
      missing,
      locale: localeName,
      other: 'don’t',
      one: 'doesn’t',
    );
    return '$missing of $_temp0 $_temp1 have a QR code yet. Pilots without one can’t scan to enter scores.';
  }

  @override
  String get pilotCardsReminderTitle =>
      'Some cards will print without QR codes.';

  @override
  String get pilotCardsReminderUnsynced =>
      'This contest hasn’t synchronized, so QR codes can’t be made yet.';

  @override
  String get pilotCardsReminderWithout => 'Print without QR codes';

  @override
  String get pilotCardsResendLead => 'Every card has a QR code.';

  @override
  String get pilotCardsResendText =>
      'To email these pilots their link again, send invitations. Nothing new is created.';

  @override
  String get pilotCardsRetry => 'Retry';

  @override
  String get pilotCardsSendAction => 'Send invitations';

  @override
  String get pilotCardsSendBody =>
      'A link and QR code will be created for each of these pilots who has none, so the cards can carry them. Pilots with an email address on file are also emailed their link.';

  @override
  String get pilotCardsSendConfirm => 'Send invitations';

  @override
  String get pilotCardsSendCountNote =>
      ' — one per pilot, the same on every reprint.';

  @override
  String get pilotCardsSendTitle => 'Send invitations?';

  @override
  String get pilotCardsSendingLead => 'Creating QR codes.';

  @override
  String pilotCardsSendingText(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count QR codes',
      one: '1 QR code',
    );
    return 'Creating $_temp0. Print is paused until the codes are ready; you can keep changing options.';
  }

  @override
  String get pilotCardsSentLead => 'QR codes created.';

  @override
  String get pilotCardsSentText => 'The cards now carry them.';

  @override
  String get pilotCardsUnavailableLinks =>
      'Some invitations can’t be shown as QR codes because the server’s invitation secret changed after they were issued.';

  @override
  String get pilotCardsUnavailableServer =>
      'This server doesn’t issue invitations, so QR codes can’t be made.';

  @override
  String get pilotCardsUnavailableSignIn => 'Sign in to send invitations.';

  @override
  String get pilotCardsUnavailableVersion =>
      'Sending invitations isn’t available in this version of the app yet.';

  @override
  String get pilotCardsUnsyncedLead => 'No QR codes yet.';

  @override
  String get pilotCardsUnsyncedText =>
      'This contest was organized offline and hasn’t synchronized. Sync it first to create QR codes. Cards print without them.';

  @override
  String get pilotImportButton => 'Import pilots from GliderScore…';

  @override
  String get pilotImportChangedDuringReview =>
      'Your participants changed while you were reviewing. Review again before importing.';

  @override
  String get pilotImportChoiceAdd => 'Add as new';

  @override
  String get pilotImportChoiceSkip => 'Skip';

  @override
  String pilotImportChoiceUpdate(String name) {
    return 'Update $name';
  }

  @override
  String get pilotImportChooseAgain => 'Choose a file again';

  @override
  String get pilotImportChooseButton => 'Choose file…';

  @override
  String get pilotImportConfirm => 'Import';

  @override
  String get pilotImportConflict =>
      'Their email and registration numbers match different people in your list.';

  @override
  String pilotImportCountryNote(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pilots have no recognised country.',
      one: '1 pilot has no recognised country.',
    );
    return '$_temp0';
  }

  @override
  String pilotImportCsvBadEmails(int count, String rows) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'The email addresses in rows $rows are not valid and were left blank.',
      one: 'The email address in row $rows is not valid and was left blank.',
    );
    return '$_temp0';
  }

  @override
  String get pilotImportCsvButton => 'Import pilots from CSV…';

  @override
  String pilotImportCsvDuplicateOfRow(int row) {
    return 'Looks like the pilot in row $row.';
  }

  @override
  String get pilotImportCsvEmpty =>
      'The file is empty. Add a header row and one pilot per row.';

  @override
  String get pilotImportCsvIntro =>
      'Choose a CSV file with one pilot per row. The file is read here and you review the pilots before anything is saved.';

  @override
  String get pilotImportCsvLinkFailed => 'The link could not be opened.';

  @override
  String pilotImportCsvMissingColumn(String columns) {
    return 'The header row is missing: $columns.';
  }

  @override
  String get pilotImportCsvSchemaLink => 'How to format the file';

  @override
  String pilotImportCsvSkippedRows(int count, String rows) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Rows $rows have no first or last name and were left out.',
      one: 'Row $rows has no first or last name and was left out.',
    );
    return '$_temp0';
  }

  @override
  String get pilotImportCsvTemplateLink => 'Download the template';

  @override
  String get pilotImportCsvTitle => 'Import pilots from CSV';

  @override
  String pilotImportCsvTooLarge(int kb) {
    return 'The file is larger than $kb KB. Split the file and import the parts.';
  }

  @override
  String pilotImportCsvTooManyRows(int count, int max) {
    return 'The file has $count pilots, but one import takes at most $max. Split the file and import the parts.';
  }

  @override
  String get pilotImportCsvUnreadable =>
      'The file could not be read as UTF-8 text. Save it as CSV (UTF-8) and try again.';

  @override
  String pilotImportCsvUnusedColumns(String columns) {
    return 'Columns not used: $columns.';
  }

  @override
  String pilotImportDone(int added, int updated, int unchanged, int skipped) {
    return 'Added $added, updated $updated, unchanged $unchanged, left out $skipped.';
  }

  @override
  String get pilotImportDoneButton => 'Done';

  @override
  String pilotImportDroppedDetails(String columns) {
    return 'Not imported, because participants have no place for them: $columns.';
  }

  @override
  String get pilotImportDuplicateInFile =>
      'Looks like another pilot earlier in this file.';

  @override
  String pilotImportFailed(String reason) {
    return 'The import did not work. $reason';
  }

  @override
  String get pilotImportFieldCity => 'city';

  @override
  String get pilotImportFieldClub => 'club';

  @override
  String get pilotImportFieldCountry => 'country';

  @override
  String get pilotImportFieldEmail => 'email';

  @override
  String get pilotImportFieldFai => 'FAI number';

  @override
  String get pilotImportFieldFirstName => 'first name';

  @override
  String get pilotImportFieldLastName => 'last name';

  @override
  String get pilotImportFieldNationalId => 'national ID';

  @override
  String get pilotImportFieldState => 'state';

  @override
  String get pilotImportLinkReview =>
      'Waiting for your decision in Account sync: two devices linked this pilot to different participants.';

  @override
  String get pilotImportLinkReviewPending =>
      'A pilot in this import was linked to different participants on two devices. Decide the link in Account sync, then review again.';

  @override
  String get pilotImportManagedElsewhere =>
      'Another computer manages the remembered GliderScore pilot links for this account, so this import cannot reuse or change them. You can import without remembered links: you confirm each match yourself and the saved links stay as they are.';

  @override
  String get pilotImportManagedElsewhereNow =>
      'Another computer now manages the remembered pilot links, so nothing was saved. Review again, then import without remembered links.';

  @override
  String get pilotImportNoPilots => 'No pilots were found in this file.';

  @override
  String pilotImportReading(String file) {
    return 'Reading $file…';
  }

  @override
  String get pilotImportReviewAgain => 'Review again';

  @override
  String get pilotImportSaving => 'Saving pilots…';

  @override
  String pilotImportSkippedRows(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rows could not be used (no name or pilot number).',
      one: '1 row could not be used (no name or pilot number).',
    );
    return '$_temp0';
  }

  @override
  String get pilotImportSourceChanged =>
      'GliderScore details changed. Select to approve this import.';

  @override
  String pilotImportSourceFieldChange(
    String field,
    String before,
    String after,
  ) {
    return '$field: $before → $after';
  }

  @override
  String pilotImportTestPilots(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count GliderScore test pilots (last name starting ZZ) were left out.',
      one: '1 GliderScore test pilot (last name starting ZZ) was left out.',
    );
    return '$_temp0';
  }

  @override
  String get pilotImportTitle => 'Import pilots from GliderScore';

  @override
  String get pilotImportTruncated =>
      'The file has more pilots than could be read. Some are missing.';

  @override
  String get pilotImportUnavailable =>
      'Importing from GliderScore is not available on this computer.';

  @override
  String pilotImportWillUpdate(String fields) {
    return 'Will update: $fields';
  }

  @override
  String get pilotImportWithoutLinks => 'Import without remembered links';

  @override
  String get pilotImportWithoutLinksActive =>
      'Importing without remembered links: confirm each match below. The saved links stay as they are.';

  @override
  String get pilotLinkReviewChanged =>
      'This pilot\'s link changed while you were reviewing. The comparison is refreshed; decide again.';

  @override
  String get pilotLinkReviewIntro =>
      'Two devices linked this pilot to different participants. Choose the participant this pilot is linked to on every device.';

  @override
  String pilotLinkReviewKeep(String name) {
    return 'Keep $name';
  }

  @override
  String pilotLinkReviewKept(String name) {
    return 'Link the account has now: $name';
  }

  @override
  String get pilotLinkReviewNoParticipant =>
      'a participant who is not in your list';

  @override
  String pilotLinkReviewOther(String name) {
    return 'Link from the other device: $name';
  }

  @override
  String get pilotLinkReviewPick => 'Or choose another participant';

  @override
  String get pilotLinkReviewPickRefused =>
      'That participant is no longer available. Pick another participant.';

  @override
  String pilotLinkReviewTitle(int number) {
    return 'GliderScore pilot $number';
  }

  @override
  String pilotLinkReviewUse(String name) {
    return 'Use $name';
  }

  @override
  String get pilotLinkReviewUsePicked => 'Use this participant';

  @override
  String get preferencesNeedSignIn =>
      'Sign in to keep this on your account. It applies until you close the app.';

  @override
  String get publicDialogBody =>
      'The results will be listed on the public site, where anyone can find them.';

  @override
  String get publicDialogConfirm => 'Make public';

  @override
  String get publicDialogTitle => 'Make results public?';

  @override
  String get publicationActionMakePublic => 'Make public';

  @override
  String get publicationActionMakeUnlisted => 'Make unlisted';

  @override
  String get publicationActionOpenPage => 'Open Publication page';

  @override
  String get publicationActionPublish => 'Publish results';

  @override
  String get publicationActionRequestDelisting => 'Request delisting';

  @override
  String get publicationActionRetry => 'Retry';

  @override
  String get publicationActionUpdate => 'Publish update';

  @override
  String get publicationActionWithdrawDelisting => 'Withdraw delisting request';

  @override
  String get publicationCardTitle => 'Publication';

  @override
  String get publicationChangePolicy => 'Change in Configuration';

  @override
  String get publicationDelistRequestedDone => 'Delisting requested.';

  @override
  String get publicationDelistWithdrawnDone => 'Delisting request withdrawn.';

  @override
  String get publicationDialogCancel => 'Cancel';

  @override
  String get publicationFailDelisted =>
      'This publication was delisted and can no longer change.';

  @override
  String get publicationFailNetwork =>
      'The server could not be reached. Check your connection and try again.';

  @override
  String get publicationFailNotDirector =>
      'Only the contest\'s director can publish it.';

  @override
  String get publicationFailNotPublic =>
      'Delisting can only be requested for a Public publication.';

  @override
  String get publicationFailNotReady =>
      'The contest is not ready to publish yet.';

  @override
  String get publicationFailNotSynced =>
      'The server does not have this contest yet. Wait for it to sync, then publish again.';

  @override
  String get publicationFailNothingPending =>
      'There is no pending delisting request any more.';

  @override
  String get publicationFailOther => 'Publishing failed. Try again.';

  @override
  String get publicationFailSignIn => 'Sign in to publish this contest.';

  @override
  String get publicationFailSignInExpired =>
      'Your sign-in expired. Sign in again to publish this contest.';

  @override
  String get publicationFailStaleContest =>
      'The contest changed since you opened this page. Review it and publish again.';

  @override
  String get publicationFailStaleResults =>
      'The results are out of date. Recalculate them and publish again.';

  @override
  String get publicationFailUnavailable =>
      'This server does not publish contests.';

  @override
  String get publicationNeedsConnection => 'Needs a connection.';

  @override
  String get publicationNotCompletedHint =>
      'You can publish at any time. Most directors publish once the contest is completed.';

  @override
  String publicationPageCopyNumber(String number) {
    return 'Copy $number';
  }

  @override
  String publicationPageDelistPending(String time) {
    return 'Delisting requested $time. A system administrator will decide.';
  }

  @override
  String publicationPageFromRevision(String revision) {
    return 'Made from contest revision $revision';
  }

  @override
  String get publicationPageHistoryAutomatic => 'Updated automatically';

  @override
  String get publicationPageHistoryByDirector => 'Published by a director';

  @override
  String get publicationPageHistoryByYou => 'Published by you';

  @override
  String publicationPageHistoryEntry(
    String number,
    String revision,
    String time,
  ) {
    return 'Copy $number, from contest revision $revision, $time';
  }

  @override
  String get publicationPageHistoryFailed =>
      'The publication history could not be read.';

  @override
  String get publicationPageHistoryTitle => 'Publication history';

  @override
  String get publicationPageLatestCopy => 'Latest published copy';

  @override
  String get publicationPageLoadFailed => 'The contest could not be loaded.';

  @override
  String get publicationPageNoCopy => 'Nothing has been published yet.';

  @override
  String publicationPagePublishedAt(String time) {
    return 'Published $time';
  }

  @override
  String get publicationPolicyAutomatic =>
      'Public updates: automatic after each score.';

  @override
  String get publicationPolicyManual =>
      'Public updates: only when you publish.';

  @override
  String get publicationPolicyRoundCompletion =>
      'Public updates: after each completed round.';

  @override
  String get publicationPolicyUnknown => 'Public updates: not set yet.';

  @override
  String get publicationPolicyUnreadable =>
      'Public updates: the policy could not be read.';

  @override
  String get publicationPublishedDone => 'Results published.';

  @override
  String get publicationPublishedListingUnconfirmed =>
      'Results published, but the app couldn\'t confirm the public listing. Check the visibility, and use Make public if it is still Unlisted.';

  @override
  String get publicationPublishedPublicDone =>
      'Results published and listed publicly.';

  @override
  String publicationScopePublished(String time) {
    return 'Last published $time.';
  }

  @override
  String get publicationScopeUnpublished =>
      'Publishing puts a copy of the results on the public site. You choose whether to list it publicly or share it only by link.';

  @override
  String get publicationSignInReason =>
      'Sign in to publish. Publishing goes through the hosted server.';

  @override
  String publicationStatePublished(String visibility) {
    return 'Published, $visibility';
  }

  @override
  String publicationStatePublishedDelistPending(String visibility) {
    return 'Published, $visibility. Delisting requested.';
  }

  @override
  String get publicationStateSignIn => 'Sign in required';

  @override
  String get publicationStateUnavailable => 'Not available';

  @override
  String get publicationStateUnknown => 'Unknown';

  @override
  String get publicationStateUnpublished => 'Unpublished';

  @override
  String get publicationUnavailableReason =>
      'This server does not publish contests.';

  @override
  String get publicationUnknownReason =>
      'The publication could not be read, so its state is not shown.';

  @override
  String get publicationVisibilityDelisted => 'Delisted';

  @override
  String publicationVisibilityDone(String visibility) {
    return 'Visibility is now $visibility.';
  }

  @override
  String get publicationVisibilityPublic => 'Public';

  @override
  String get publicationVisibilityUnlisted => 'Unlisted';

  @override
  String get publishDialogBody =>
      'This copies the contest as it is now to the public site.';

  @override
  String get publishDialogConfirm => 'Publish';

  @override
  String get publishDialogListPublicly => 'List publicly on the public site';

  @override
  String get publishDialogListPubliclyHint => 'Anyone can find the results.';

  @override
  String publishDialogRevision(String revision) {
    return 'Contest revision: $revision';
  }

  @override
  String get publishDialogTitle => 'Publish results?';

  @override
  String publishDialogVisibility(String visibility) {
    return 'Visibility: $visibility';
  }

  @override
  String get reFlightDetailClaimed => 'Claimed the re-flight';

  @override
  String get reFlightDetailCounts => 'Counts for the round';

  @override
  String get reFlightDetailFlightsHeading => 'Flights this round';

  @override
  String reFlightDetailLine(String source, int number) {
    return 'Group $source, Re-Flight $number';
  }

  @override
  String get reFlightDetailNoFlights =>
      'No flight of this pilot has a result yet.';

  @override
  String get reFlightDetailNotClaimed => 'Did not claim the re-flight';

  @override
  String get reFlightDetailNotCounted => 'Does not count';

  @override
  String reFlightDetailOriginalFlight(String group) {
    return 'Group $group, original flight';
  }

  @override
  String get reFlightDetailPilotClaimed => 'This pilot was awarded it';

  @override
  String reFlightDetailReFlight(String group) {
    return 'Group $group, re-flight';
  }

  @override
  String get reFlightDetailReFlightsHeading => 'Re-flights of this round';

  @override
  String reFlightDetailScore(String score) {
    return '$score in its own group';
  }

  @override
  String reFlightDetailTitle(int round, String pilot) {
    return 'Round $round result, $pilot';
  }

  @override
  String reFlightGroupName(String source, int number) {
    return '$source, Re-Flight $number';
  }

  @override
  String get reFlightStatusCancelled => 'cancelled';

  @override
  String get reFlightStatusFinalized => 'flown';

  @override
  String get reFlightStatusPending => 'being arranged';

  @override
  String get reFlightStatusReady => 'ready to fly';

  @override
  String reFlightTypeMoveToGroup(String group) {
    return 'moved into Group $group';
  }

  @override
  String reFlightTypeRandomDraw(String group) {
    return 'random draw, flown as Group $group';
  }

  @override
  String reFlightTypeReflyGroup(String group) {
    return 'whole group flown again as Group $group';
  }

  @override
  String get reFlyAlreadyNote => 'Already re-flown from this group';

  @override
  String get reFlyBack => 'Back to scoring';

  @override
  String reFlyBandBetterText(String pilot, String name, int round) {
    return '$pilot also flies in $name. The better of the two scores is the round $round score.';
  }

  @override
  String get reFlyBandBetterTitle => 'Better of two flights';

  @override
  String get reFlyBandCounts => 'Counts';

  @override
  String reFlyBandFlightText(String pilot, int round, String other) {
    return 'This flight is $pilot’s round $round score. The $other flight doesn’t count.';
  }

  @override
  String reFlyBandGo(String name) {
    return 'Go to $name';
  }

  @override
  String get reFlyBandGrantedTitle => 'Re-Flight granted';

  @override
  String get reFlyBandNotCounted => 'Not counted';

  @override
  String get reFlyBandNotFlown => 'Not flown yet';

  @override
  String reFlyBandOriginalText(
    String pilot,
    String where,
    int round,
    String here,
  ) {
    return '$pilot flies again in $where. That flight is the round $round score; this $here flight doesn’t count.';
  }

  @override
  String get reFlyBandWaiting => 'Waiting';

  @override
  String get reFlyBlockedNoGrant =>
      'Turn on Re-Flight granted for at least one pilot.';

  @override
  String get reFlyBlockedNoReason => 'Enter a reason.';

  @override
  String get reFlyCancelConfirm => 'Cancel re-flight';

  @override
  String reFlyCancelDone(String name) {
    return '$name cancelled. Original scores count.';
  }

  @override
  String get reFlyCancelFailedTitle => 'The re-flight wasn’t cancelled';

  @override
  String reFlyCancelGroupBody(String name) {
    return '$name is cancelled and its group disappears. Each pilot’s original score counts again. The cancellation is kept in the history.';
  }

  @override
  String get reFlyCancelKeep => 'Keep re-flight';

  @override
  String get reFlyCancelMenu => 'Cancel re-flight…';

  @override
  String reFlyCancelMoveBody(String pilot, String group) {
    return '$pilot’s move to Group $group is cancelled and that flight disappears. The original flight counts again. The cancellation is kept in the history.';
  }

  @override
  String get reFlyCancelNoteFinalized =>
      'Finalized re-flights can’t be cancelled here';

  @override
  String get reFlyCancelNoteFollowUp =>
      'A later re-flight follows. Cancel that one first';

  @override
  String get reFlyCancelNoteScores => 'Scores are entered in this re-flight';

  @override
  String get reFlyCancelPending => 'Still cancelling the re-flight.';

  @override
  String get reFlyCancelReason => 'Re-flight cancelled';

  @override
  String get reFlyCancelTitle => 'Cancel this re-flight?';

  @override
  String get reFlyChipFinalized => 'Finalized';

  @override
  String get reFlyChipPending => 'Being arranged';

  @override
  String get reFlyChipReady => 'Ready to fly';

  @override
  String get reFlyCountsSemantic => 'Counts as the round score';

  @override
  String get reFlyCreate => 'Create group';

  @override
  String reFlyCreated(String group) {
    return '$group created. It’s ready to fly.';
  }

  @override
  String get reFlyDialogBody =>
      'A re-flight of this group as its participation currently stands can be performed. Original scores are kept and the final round score for the pilot will be the better of the two. Non-entered scores will be counted as a zero. Select ‘No’ if a random draw re-flight is to be performed. Select the ‘Cancel’ button and use the action menu on a pilot’s row to move single pilots to a later group.';

  @override
  String get reFlyDialogNo => 'No';

  @override
  String get reFlyDialogTitle => 'Re-fly whole group?';

  @override
  String get reFlyDialogYes => 'Yes';

  @override
  String get reFlyDrawAccepts => 'Accepts';

  @override
  String reFlyDrawAddedRandom(String name) {
    return '$name added at random. Choose Accepts or Declines.';
  }

  @override
  String reFlyDrawAddedSearch(String name) {
    return '$name added, Re-Flight granted.';
  }

  @override
  String reFlyDrawBlockedChoice(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pilots need a choice.',
      one: '1 pilot needs a choice.',
    );
    return '$_temp0';
  }

  @override
  String get reFlyDrawBlockedDeviation => 'Tick “I understand” first.';

  @override
  String get reFlyDrawBlockedGrant =>
      'Mark at least one pilot Re-Flight granted.';

  @override
  String reFlyDrawBlockedPilot(String name, String reason) {
    return '$name: $reason';
  }

  @override
  String get reFlyDrawBlockedSmall => 'Confirm the smaller group.';

  @override
  String get reFlyDrawBlockedTwo => 'Add at least 2 pilots.';

  @override
  String get reFlyDrawCannotGrant => 'Can’t be granted a re-flight';

  @override
  String reFlyDrawChoiceFor(String name) {
    return 'Choice for $name';
  }

  @override
  String reFlyDrawCount(int count, int size) {
    return '$count of $size places filled';
  }

  @override
  String reFlyDrawDeclinedCount(int count) {
    return '$count declined, not counted';
  }

  @override
  String get reFlyDrawDeclines => 'Declines';

  @override
  String reFlyDrawDevBody(String name, String group) {
    return 'Moving $name into Group $group would also give a re-flight within this round, without drawing extra pilots.';
  }

  @override
  String get reFlyDrawDevConfirm =>
      'I understand, create a re-flight group instead';

  @override
  String get reFlyDrawDevTitle => 'Moving the pilot was the preferred option';

  @override
  String get reFlyDrawEmptyBody =>
      'Find each one above. Then use Add Random to fill the group with pilots drawn at random.';

  @override
  String get reFlyDrawEmptyTitle => 'Add the pilots granted a re-flight';

  @override
  String reFlyDrawEyebrow(int round) {
    return 'Round $round · Drawn re-flight';
  }

  @override
  String reFlyDrawFailedBody(String reason) {
    return '$reason Nothing was saved, and your group is kept here. Check it and try again.';
  }

  @override
  String get reFlyDrawFull => 'Group is full';

  @override
  String get reFlyDrawHowRandom => 'Added at random';

  @override
  String get reFlyDrawHowRow => 'From the row menu';

  @override
  String get reFlyDrawHowSearch => 'Added by search';

  @override
  String reFlyDrawIntro(int round) {
    return 'Add the pilots granted a re-flight, then fill the group with pilots drawn at random. Pilots granted a re-flight get the re-flight result; the others keep the better of their two scores. The group is added at the end of round $round.';
  }

  @override
  String get reFlyDrawLarger => 'Larger group';

  @override
  String get reFlyDrawListTitle => 'Pilots in this re-flight';

  @override
  String get reFlyDrawListed => 'Already listed';

  @override
  String get reFlyDrawMinNone => 'A re-flight group needs at least 2 pilots.';

  @override
  String get reFlyDrawMinOne =>
      'A re-flight group needs at least 2 pilots. Add one more, or use Add Random.';

  @override
  String get reFlyDrawMixed =>
      'Flies in a different re-flight from the pilots already granted';

  @override
  String reFlyDrawNoMatch(String query) {
    return 'No pilot matches “$query”.';
  }

  @override
  String get reFlyDrawNotFlying => 'Doesn’t fly this round';

  @override
  String get reFlyDrawNoteChoose =>
      'Choose Accepts or Declines for this pilot.';

  @override
  String get reFlyDrawNoteDeclined =>
      'Declined. Stays listed, doesn’t count toward the group size, and Add Random won’t pick this pilot again.';

  @override
  String get reFlyDrawOfflineBody =>
      'You can still create the group. It’s saved on this device and syncs when you’re back online.';

  @override
  String get reFlyDrawOfflineTitle => 'You’re offline';

  @override
  String reFlyDrawOriginal(String group) {
    return 'Original group: Group $group';
  }

  @override
  String get reFlyDrawOtherDraw => 'Another draw for this pilot is in progress';

  @override
  String get reFlyDrawOverBody =>
      'The other pilots are retired, already listed, or teammates of pilots already listed.';

  @override
  String reFlyDrawOverTitle(int count) {
    return 'Only $count pilots can fly in this group.';
  }

  @override
  String get reFlyDrawRandom => 'Add Random';

  @override
  String get reFlyDrawRandomFull =>
      'The group is full. Remove a pilot or make the group larger to add more.';

  @override
  String get reFlyDrawRandomHelp =>
      'Adds one pilot at a time, drawn from pilots not in this group. Never picks retired pilots, teammates of pilots already listed, or anyone who declined.';

  @override
  String get reFlyDrawRandomNone => 'No pilot is left to draw.';

  @override
  String get reFlyDrawRedrawBody =>
      'The pilots who can be drawn have changed. Pilots added at random were removed unless you granted them or they declined. Use Add Random again.';

  @override
  String get reFlyDrawRedrawTitle => 'Pilots drawn at random were removed';

  @override
  String reFlyDrawRemove(String name) {
    return 'Remove $name';
  }

  @override
  String reFlyDrawRemoved(String name) {
    return '$name removed.';
  }

  @override
  String get reFlyDrawRetired => 'Retired';

  @override
  String get reFlyDrawSearchHint => 'Find a pilot by name or number';

  @override
  String get reFlyDrawSearchLabel => 'Find a pilot to grant a re-flight';

  @override
  String reFlyDrawShortTitle(int count, int size) {
    return '$count of $size places are filled.';
  }

  @override
  String get reFlyDrawShow => 'Show';

  @override
  String reFlyDrawSizeHelp(int round, int median, int max) {
    return 'Round $round median: $median · contest allows up to $max';
  }

  @override
  String get reFlyDrawSizeLabel => 'Group size';

  @override
  String reFlyDrawSizeNote(int recommended, int size) {
    return 'The discipline’s group size is $recommended. This re-flight group will have $size places.';
  }

  @override
  String reFlyDrawSmallConfirm(int count, int size) {
    return 'Create a group of $count instead of $size';
  }

  @override
  String reFlyDrawSmallTitle(int count, int recommended) {
    return 'This group will have $count pilots, fewer than the group size of $recommended.';
  }

  @override
  String get reFlyDrawSmaller => 'Smaller group';

  @override
  String reFlyDrawTeammate(String names) {
    return 'Teammate of $names';
  }

  @override
  String get reFlyEarlierBody =>
      'An earlier try reached the server. The changes you made after it weren’t saved. Check the group on the scoring page.';

  @override
  String get reFlyEarlierOpen => 'Open the group';

  @override
  String get reFlyEarlierTitle => 'The group was already created';

  @override
  String get reFlyEarlierUnreadBody =>
      'An earlier try reached the server, and the changes you made after it weren’t saved. The group couldn’t be read yet. Try again.';

  @override
  String get reFlyExistingBody =>
      'Should this pilot be granted a re-flight in an upcoming group? Select ‘No’ if the pilot should receive a re-flight in a group filled by a random draw.';

  @override
  String get reFlyExistingTitle => 'Re-fly in existing group?';

  @override
  String reFlyFailedBody(String reason) {
    return '$reason Nothing was saved. Reload the scoring page to see the latest scores, then try again.';
  }

  @override
  String get reFlyFailedTitle => 'The re-flight group wasn’t created';

  @override
  String reFlyGrantedCount(int granted, int total) {
    return '$granted of $total Re-Flight granted';
  }

  @override
  String get reFlyGrantedLabel => 'Re-Flight granted';

  @override
  String reFlyGrantedSemantic(String pilot) {
    return 'Re-Flight granted to $pilot';
  }

  @override
  String get reFlyGroupMenu => 'Re-fly group…';

  @override
  String get reFlyKeepEditing => 'Keep editing';

  @override
  String get reFlyLeave => 'Leave';

  @override
  String get reFlyLeaveBody => 'Your choices on this page will be lost.';

  @override
  String get reFlyLeaveTitle => 'Leave without creating the group?';

  @override
  String get reFlyLoadFailed => 'The group couldn’t be loaded';

  @override
  String get reFlyLoading => 'Loading the group…';

  @override
  String get reFlyMarkAccepted => 'Accepted · best of 2';

  @override
  String get reFlyMarkGranted => 'Re-Flight granted';

  @override
  String reFlyMoveBody(String name, int round) {
    return '$name will fly again in the group you choose, within round $round. Only groups that haven’t flown are listed.';
  }

  @override
  String get reFlyMoveConfirm => 'Move pilot';

  @override
  String reFlyMoveDone(String name, String group) {
    return '$name moved to Group $group for a re-flight.';
  }

  @override
  String get reFlyMoveEarlierTitle => 'The pilot was already moved';

  @override
  String get reFlyMoveFailedTitle => 'The pilot wasn’t moved';

  @override
  String reFlyMoveFull(int count, int max) {
    return 'Full: $count of $max places taken';
  }

  @override
  String get reFlyMoveGroupLabel => 'Group';

  @override
  String reFlyMoveGroupOption(String group) {
    return 'Group $group';
  }

  @override
  String get reFlyMoveHelp => 'Groups marked Not ideal can still be chosen.';

  @override
  String get reFlyMoveLaneLabel => 'Lane';

  @override
  String get reFlyMoveLoadFailed => 'The groups couldn’t be loaded';

  @override
  String get reFlyMoveLoading => 'Looking for groups';

  @override
  String reFlyMoveNone(String name) {
    return 'No group in this round can take $name for a re-flight.';
  }

  @override
  String get reFlyMoveNotIdeal => 'Not ideal';

  @override
  String reFlyMovePlaces(int count, int max) {
    return '$count of $max places taken · hasn’t flown';
  }

  @override
  String get reFlyMoveReason => 'Re-flight granted';

  @override
  String reFlyMoveTeammate(String names) {
    return 'Teammate in this group: $names';
  }

  @override
  String get reFlyMoveTitle => 'Select the group';

  @override
  String reFlyMoveWhy(String reason) {
    return 'Not ideal: $reason';
  }

  @override
  String reFlyMovedMark(String group) {
    return 'Re-Flight from Group $group';
  }

  @override
  String get reFlyNoteAdminLocked => 'Unlock administration first';

  @override
  String get reFlyNoteAllReFlown =>
      'Every pilot here has already been re-flown';

  @override
  String get reFlyNoteCompleted => 'This contest is completed';

  @override
  String get reFlyNoteLocked => 'Unlock the group or round first';

  @override
  String get reFlyNoteNotFlown => 'This group hasn’t flown yet';

  @override
  String get reFlyNoteScoresLocked => 'Unlock the pilots’ scores first';

  @override
  String reFlyPilotNumberSub(int number, String group) {
    return '#$number · Original group: Group $group';
  }

  @override
  String reFlyPilotSub(String group) {
    return 'Original group: Group $group';
  }

  @override
  String reFlyPilotsHeading(String group) {
    return 'Group $group pilots';
  }

  @override
  String get reFlyReasonHelp =>
      'Kept with the re-flight in the score history. You can leave it as it is.';

  @override
  String get reFlyReasonLabel => 'Reason';

  @override
  String get reFlyReload => 'Reload scoring page';

  @override
  String get reFlyRetiredNote => 'Retired, so no re-flight can be granted';

  @override
  String reFlyRowFliesIn(String name) {
    return 'Flies in $name';
  }

  @override
  String reFlyRowFliesInRound(String group) {
    return 'Flies in Group $group in this round';
  }

  @override
  String get reFlyRowMenu => 'Select for Re-flight…';

  @override
  String get reFlyRowNotEditable => 'Not editable here';

  @override
  String get reFlyRowNoteGranted => 'Re-Flight already granted';

  @override
  String get reFlyRowNoteScoreLocked => 'Unlock the pilot’s score first';

  @override
  String get reFlyScoreLockedNote =>
      'Score locked. Unlock it to grant a re-flight';

  @override
  String get reFlySelectionTitle => 'Re-Flight Group Selection';

  @override
  String get reFlyStillCreating =>
      'The group is still being created. Wait for it to finish.';

  @override
  String get reFlyStillMoving =>
      'The pilot is still being moved. Wait for it to finish.';

  @override
  String reFlyStripDraw(String group) {
    return 'Drawn re-flight for Group $group';
  }

  @override
  String reFlyStripIncludes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Includes $count re-flights',
      one: 'Includes 1 re-flight',
    );
    return '$_temp0';
  }

  @override
  String reFlyStripReason(String reason) {
    return 'Reason: $reason';
  }

  @override
  String reFlyStripWhole(String group) {
    return 'Whole-group re-fly of Group $group';
  }

  @override
  String get reFlyTryAgain => 'Try again';

  @override
  String get reFlyUnavailableTitle => 'This group can’t be re-flown';

  @override
  String reFlyUnreachableBody(String reason) {
    return '$reason Your choices are kept. Try again.';
  }

  @override
  String reFlyWholeEyebrow(int round, String group) {
    return 'Round $round · Whole-group re-fly of Group $group';
  }

  @override
  String reFlyWholeIntro(String group) {
    return 'Everyone in Group $group flies again in a new group right after it. Turn on Re-Flight granted for each pilot who was granted it: they get the re-flight result. Everyone else keeps the better of their two scores.';
  }

  @override
  String get reFlyWholeReason => 'Re-fly whole group';

  @override
  String refreshSemanticsLabel(String status) {
    return 'Refresh: $status';
  }

  @override
  String get refreshStatusFailed => 'Refresh failed';

  @override
  String get refreshStatusReady => 'Refresh';

  @override
  String get refreshStatusRefreshing => 'Refreshing';

  @override
  String get refreshTooltipAction =>
      'Click to refresh now. The page also refreshes by itself every few minutes when something changed.';

  @override
  String refreshTooltipLast(String time) {
    return 'Last refreshed $time';
  }

  @override
  String get reportCardBlocked =>
      'Your browser blocked the new tab. Allow pop-ups for Soar Score, or open the report here and use Back to return.';

  @override
  String get reportCardNeedsMatrix => 'Needs a matrix';

  @override
  String get reportCardNeedsScores => 'Needs scores';

  @override
  String get reportCardNoScoresNeeded => 'No scores needed';

  @override
  String get reportCardOpen => 'Open';

  @override
  String get reportCardOpenHere => 'Open here';

  @override
  String get reportCardOpened => 'Opened in a new tab';

  @override
  String get reportOptionsDescription =>
      'Report options are remembered each time you change them. You can reset them all to the default.';

  @override
  String get reportOptionsHeading => 'Report options';

  @override
  String get reportOptionsResetButton => 'Reset report options';

  @override
  String get reportOptionsResetDone =>
      'Report options are back to their defaults.';

  @override
  String get reportOptionsResetSaveFailed => 'The reset could not be saved.';

  @override
  String get reportsBuiltFrom => 'Reports are built from';

  @override
  String get reportsFactCompleted => 'Completed · Results are final';

  @override
  String get reportsFactConfiguration => 'Configuration';

  @override
  String get reportsFactLifecycle => 'Lifecycle';

  @override
  String get reportsFactMatrix => 'Matrix';

  @override
  String get reportsFactNoMatrix => 'No matrix drawn';

  @override
  String get reportsFactNoneSaved => 'None saved';

  @override
  String get reportsFactScoringProgress => 'Scoring progress';

  @override
  String get reportsLoadingLabel => 'Loading reports';

  @override
  String get reportsLoadingText => 'Loading reports…';

  @override
  String get reportsOfflineLocalOnly => 'Based on local data.';

  @override
  String reportsOfflinePending(int count, String change) {
    return 'Based on local data, $count $change not yet synced.';
  }

  @override
  String get reportsOfflineSuffix => 'Reports show what this device has.';

  @override
  String get reportsOpenSync => 'Open Sync';

  @override
  String reportsResultStatusLabel(String status) {
    return 'Result status: $status';
  }

  @override
  String get reportsResultStatusLead => 'Standings produced now would be';

  @override
  String get reportsUnavailableBody =>
      'The reports list needs the contest’s matrix and scores, and they couldn’t be loaded from this device or the server. Nothing has changed.';

  @override
  String get reportsUnavailableRetry => 'Try again';

  @override
  String get reportsUnavailableTitle => 'Can’t read this contest’s data';

  @override
  String get resultStatusHelpButton => 'What do these mean?';

  @override
  String get resultStatusHelpFooter =>
      'Each printed page repeats the status in its footer.';

  @override
  String get resultStatusHelpTitle => 'Result status';

  @override
  String get resultStatusOfficial =>
      'Every round up to the last round shown is complete: each pilot has an official score and no reviews are open. Printed pages carry no stamp.';

  @override
  String get resultStatusPreliminary =>
      'A round up to the last round shown has a missing score, a score not yet marked official, or an open review. Every page is stamped PRELIMINARY.';

  @override
  String resultsCardHidden(int round, String time) {
    return 'Hidden through round $round, ends at $time';
  }

  @override
  String get resultsCardHiddenMessage =>
      'Results hidden. They show again after 24 hours, or when you show them or the contest completes.';

  @override
  String get resultsCardHide => 'Hide results';

  @override
  String get resultsCardHideBusy => 'Hiding…';

  @override
  String get resultsCardNeedsConnection => 'Needs a connection.';

  @override
  String get resultsCardNoApi => 'No API client is available.';

  @override
  String get resultsCardNotRunning =>
      'Results can be hidden only while the contest is running.';

  @override
  String resultsCardRemaining(String time) {
    return '$time left before results show again.';
  }

  @override
  String resultsCardRemainingHours(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: '$hours hours',
      one: '1 hour',
    );
    return '$_temp0';
  }

  @override
  String resultsCardRemainingMinutes(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes minutes',
      one: '1 minute',
    );
    return '$_temp0';
  }

  @override
  String get resultsCardScopeHidden =>
      'Overall scores and placing are hidden from the public site and participant views. Hiding ends by itself 24 hours after it was turned on, or when the contest completes. Showing results ends it now.';

  @override
  String get resultsCardScopeVisible =>
      'Hiding removes overall scores and placing from the public site and participant views. Round scores stay visible.';

  @override
  String get resultsCardShow => 'Show results';

  @override
  String get resultsCardShowBusy => 'Showing…';

  @override
  String get resultsCardShownMessage => 'Results are visible again.';

  @override
  String get resultsCardVisible => 'Visible';

  @override
  String get resultsCardWhat => 'results hiding';

  @override
  String get reviewAlreadyDecided =>
      'This request was already decided another way. The list is refreshed.';

  @override
  String get reviewApprove => 'Approve';

  @override
  String get reviewApproveTooltip => 'Make the proposed score official.';

  @override
  String get reviewApproved =>
      'Review approved. The proposed score is official.';

  @override
  String reviewBaseRevision(int base, int current) {
    return 'Based on score version $base; the score is now at version $current.';
  }

  @override
  String get reviewChipTooltip =>
      'A review request is pending. Select to decide it.';

  @override
  String get reviewChipTooltipLocked =>
      'This score is locked. Select to open the review request.';

  @override
  String get reviewClose => 'Close request';

  @override
  String get reviewCloseTooltip =>
      'Close the request without changing the score.';

  @override
  String get reviewClosedSnack => 'Review request closed.';

  @override
  String get reviewCurrentLabel => 'Score now';

  @override
  String get reviewDecisionMessageHelper =>
      'The pilot reads it when you reject the request.';

  @override
  String get reviewDecisionMessageLabel =>
      'Your message to the pilot (optional)';

  @override
  String reviewDialogTitle(String pilot) {
    return 'Review request · $pilot';
  }

  @override
  String reviewDialogWhere(int round, String group) {
    return 'Round $round, $group';
  }

  @override
  String get reviewLoadFailed => 'The review requests could not be read.';

  @override
  String get reviewLockedNote =>
      'This score is locked. To approve this request, choose Unlock score in its row menu, approve, then lock it again. You can still reject the request.';

  @override
  String get reviewLockedNoteBoth =>
      'This score and its group or round are locked. To approve this request, clear every lock that applies: Unlock score in its row menu, and Unlock group and Unlock round in the More group actions menu. Approve, then restore each lock. You can still reject the request.';

  @override
  String get reviewLockedNoteGroup =>
      'This score is in a locked group or round. To approve this request, clear every lock that applies with Unlock group and Unlock round in the More group actions menu, approve, then restore each lock. You can still reject the request.';

  @override
  String get reviewLockedNoteStale =>
      'This score is locked. You can still close the request.';

  @override
  String get reviewMessageHeading => 'Message from the requester';

  @override
  String get reviewNeedsHostedService =>
      'Review requests are decided on the hosted service. Connect to it and try again.';

  @override
  String get reviewNoCurrentScore => 'Nothing is official yet.';

  @override
  String get reviewNoLongerOpen =>
      'That review request is no longer open. The list is refreshed.';

  @override
  String get reviewNowStale =>
      'The score changed in the meantime. Close the request to keep the current score.';

  @override
  String get reviewProposedLabel => 'Proposed score';

  @override
  String get reviewPublicUpdatePending =>
      'The public update failed and will be retried; public results may lag for a while.';

  @override
  String get reviewReject => 'Reject';

  @override
  String get reviewRejectTooltip =>
      'Keep the current score and tell the pilot.';

  @override
  String get reviewRejected => 'Review rejected. The score stands.';

  @override
  String reviewRequestedByHelper(String time) {
    return 'Requested by the pilot\'s helper · $time';
  }

  @override
  String reviewRequestedByPilot(String time) {
    return 'Requested by the pilot · $time';
  }

  @override
  String get reviewRetiredNote =>
      'This pilot has retired. The decision still applies to this flight.';

  @override
  String get reviewStaleNote =>
      'The score changed after this request was made, so it can no longer be approved or rejected. Close the request to keep the current score.';

  @override
  String get rolesBackToRoles => 'Back to roles';

  @override
  String rolesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count roles',
      one: '1 role',
    );
    return '$_temp0';
  }

  @override
  String get rolesCreate => 'Create';

  @override
  String get rolesDelete => 'Delete';

  @override
  String rolesDeleteBody(String name) {
    return '$name will be removed from your roles. Contests are not affected.';
  }

  @override
  String get rolesDeleteTitle => 'Delete role?';

  @override
  String rolesDeleteTooltip(String name) {
    return 'Delete $name';
  }

  @override
  String get rolesInUseExplanation =>
      'A role that participants have cannot be deleted. Change those participants to another role first.';

  @override
  String get rolesInUseTooltip => 'In use, cannot delete';

  @override
  String get rolesLoadFailed => 'Roles could not be loaded.';

  @override
  String get rolesLoading => 'Loading roles';

  @override
  String get rolesNameError => 'Enter a name for the role.';

  @override
  String get rolesNameLabel => 'Role name';

  @override
  String get rolesNew => 'New role';

  @override
  String get rolesNoScores => 'No scores';

  @override
  String get rolesNonFlier => 'Non-flier';

  @override
  String get rolesOwner => 'Owner';

  @override
  String get rolesOwnerSystem => 'System';

  @override
  String get rolesOwnerYou => 'You';

  @override
  String get rolesPilot => 'Pilot';

  @override
  String get rolesPilotExplanation =>
      'The Pilot role is fixed. Every participant starts as a pilot, and only pilots fly and receive scores, so it cannot be renamed or deleted.';

  @override
  String get rolesReceivesScores => 'Receives scores';

  @override
  String get rolesRename => 'Rename role';

  @override
  String get rolesRenameButton => 'Rename';

  @override
  String get rolesScores => 'Scores';

  @override
  String get rolesSystemExplanation =>
      'This is a system role shared by every director, so it cannot be renamed or deleted.';

  @override
  String get rolesSystemRole => 'System role';

  @override
  String get rolesTitle => 'Roles';

  @override
  String get rolesType => 'Type';

  @override
  String get rolesUsageEmpty => 'No contest uses this role yet.';

  @override
  String rolesUsageItem(String contest, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count participants',
      one: '1 participant',
    );
    return '$contest: $_temp0';
  }

  @override
  String rolesUsageLoadFailed(String error) {
    return 'Usage could not be loaded. $error';
  }

  @override
  String get rolesUsageTitle => 'Where it is used';

  @override
  String get rolesYourRole => 'Your role';

  @override
  String get roundTaskChangeButton => 'Change task';

  @override
  String get roundTaskChangeNote =>
      'A change is saved at once. The groups stay as they are.';

  @override
  String roundTaskChanged(int round, String task) {
    return 'Round $round now flies $task';
  }

  @override
  String roundTaskChangedBody(String task) {
    return 'The groups are unchanged. Score cards and sheets printed earlier still show $task for this round.';
  }

  @override
  String roundTaskChangedMeanwhile(String task) {
    return 'This round was changed to $task while you were choosing. Choose again if you still want another task.';
  }

  @override
  String get roundTaskChosenBody =>
      'The groups are unchanged. Score cards and sheets printed earlier show no task for this round.';

  @override
  String get roundTaskClose => 'Close';

  @override
  String get roundTaskCompleted =>
      'The contest is completed, so its tasks can’t change.';

  @override
  String get roundTaskDismiss => 'Dismiss';

  @override
  String roundTaskFixedBody(int round) {
    return 'The task can change again when every score of round $round is removed.';
  }

  @override
  String get roundTaskLocked =>
      'The contest is locked, so its tasks can’t change. Unlock it in Configuration.';

  @override
  String get roundTaskMissingBody =>
      'A round without a task can’t take scores. Choosing one leaves the groups as they are.';

  @override
  String roundTaskMissingTitle(int count, String rounds) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Rounds $rounds need a task',
      one: 'Round $rounds needs a task',
    );
    return '$_temp0';
  }

  @override
  String get roundTaskNeeded => 'Needs a task';

  @override
  String roundTaskNotChanged(int round) {
    return 'The task of round $round was not changed';
  }

  @override
  String roundTaskOpen(int round, String task, String time) {
    return 'Task of round $round: $task, $time. Show details';
  }

  @override
  String roundTaskOpenFixed(int round, String task, String time) {
    return 'Task of round $round: $task, $time. Can’t be changed. Show details';
  }

  @override
  String roundTaskOpenMissing(int round) {
    return 'Round $round needs a task. Choose a task';
  }

  @override
  String get roundTaskRefused =>
      'The contest changed since this page opened, for example because a score came in. The page now shows the latest version.';

  @override
  String get scoreAcceptedAutomatically => 'Official · auto';

  @override
  String get scoreAdoptionWaiting => 'Mark official is queued';

  @override
  String get scoreAttemptAnyOrder => 'any order';

  @override
  String scoreAttemptCounts(String time) {
    return 'counts $time';
  }

  @override
  String scoreAttemptCredited(int number) {
    return 'Credited time $number';
  }

  @override
  String get scoreAttemptFormat => 'm:ss.t';

  @override
  String get scoreAttemptFormatWhole => 'm:ss';

  @override
  String get scoreAttemptGap =>
      'Empty before a later attempt. Move the times left.';

  @override
  String scoreAttemptLabel(int number) {
    return 'Attempt $number';
  }

  @override
  String scoreAttemptMatched(String target) {
    return 'Matched to $target';
  }

  @override
  String scoreAttemptMatchedCounts(String target, String counted) {
    return 'Matched to $target · counts $counted';
  }

  @override
  String scoreAttemptNotFlownAsk(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count attempts',
      one: '$count attempt',
    );
    return 'Not flown? Enter again saves $_temp0.';
  }

  @override
  String scoreAttemptReads(String time) {
    return 'Reads $time';
  }

  @override
  String scoreAttemptReadsCounts(String time, String counted) {
    return 'Reads $time, counts $counted';
  }

  @override
  String get scoreAttemptScoredZero => 'Scored zero';

  @override
  String get scoreAttemptSecondsTooHigh => 'Seconds can’t be above 59.';

  @override
  String get scoreAttemptSemEmpty => 'not flown';

  @override
  String get scoreAttemptSemZero => 'scored zero';

  @override
  String scoreAttemptSemantics(String attempt, String pilot, String state) {
    return '$attempt, $pilot, $state';
  }

  @override
  String scoreAttemptTarget(String time) {
    return 'target $time';
  }

  @override
  String scoreAttemptTooLong(String time) {
    return 'Longer than the $time working time.';
  }

  @override
  String scoreAttemptTooLongWindow(String time) {
    return 'Longer than $time, launch signal to the end of the landing window.';
  }

  @override
  String scoreAttemptTooPrecise(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count decimals',
      one: '$count decimal',
    );
    return 'At most $_temp0.';
  }

  @override
  String get scoreAttemptUnreadable =>
      'Type minutes and seconds, such as 158.2 for 1:58.2.';

  @override
  String get scoreAttemptWholeSeconds => 'This contest uses whole seconds.';

  @override
  String get scoreAttemptZeroRefused =>
      'Poker doesn’t take 0. Leave a target that wasn’t met empty.';

  @override
  String get scoreAttemptsEnterHint =>
      'Enter moves to the next attempt and saves after the last. On an empty attempt, Enter twice saves the attempts so far.';

  @override
  String get scoreAttemptsEnterHintOne =>
      'Enter saves and opens the next pilot.';

  @override
  String scoreAttemptsEntered(int count, int total) {
    return '$count of $total attempts';
  }

  @override
  String get scoreAttemptsHeading => 'Attempts';

  @override
  String get scoreAttemptsHeadingNoTask => 'set by the task';

  @override
  String scoreAttemptsTotalTooLong(String total, String limit) {
    return 'The attempts add up to $total, more than the $limit working time. Check the slip.';
  }

  @override
  String scoreAttemptsZeroAll(String pilot) {
    return 'Save a score of 0 for $pilot? Every attempt is a zero. Enter confirms.';
  }

  @override
  String scoreAttemptsZeroCredited(String pilot) {
    return 'Save a score of 0 for $pilot? No credited time is entered. Enter confirms.';
  }

  @override
  String scoreAttemptsZeroNone(String pilot) {
    return 'Save a score of 0 for $pilot? No attempts are entered. Enter confirms.';
  }

  @override
  String get scoreAutomaticLocked => 'Official (auto). This score is locked.';

  @override
  String get scoreAutomaticNote => 'Confirm it to close it to review.';

  @override
  String scoreCheckClean(int count) {
    return 'All $count pilots entered, nothing out of range.';
  }

  @override
  String get scoreCheckClose => 'Close';

  @override
  String scoreCheckCount(int count) {
    return 'Check: $count';
  }

  @override
  String scoreCheckFewerAttempts(int count, int total) {
    return '$count of $total attempts entered';
  }

  @override
  String scoreCheckFindings(int findings, int pilots, int checked) {
    return '$findings to look at for $pilots of $checked pilots.';
  }

  @override
  String get scoreCheckInformation => 'Information';

  @override
  String get scoreCheckInformationNote =>
      'Information never blocks saving, marking official or locking.';

  @override
  String get scoreCheckNoCredited => 'No credited time';

  @override
  String scoreCheckSummary(int resolve, int information) {
    return 'Score check · $resolve to resolve, $information for information';
  }

  @override
  String get scoreCheckZeroNoAttempts => 'Scored zero, no attempts entered';

  @override
  String get scoreClearAttempts => 'Clear attempts';

  @override
  String get scoreConfirm => 'Confirm';

  @override
  String get scoreConfirmChanged =>
      'Not confirmed: the score changed since you opened this row. Check the values shown and confirm again.';

  @override
  String scoreConfirmQueued(String pilot) {
    return 'Confirm for $pilot is queued and will be decided when this device syncs.';
  }

  @override
  String get scoreConfirmQueuedNote =>
      'Confirm is queued; the service decides it when this device syncs.';

  @override
  String scoreConfirmRefused(String message) {
    return 'Not confirmed: $message';
  }

  @override
  String get scoreConfirmReloadFailed =>
      'Not confirmed: the score changed, and the newer values could not be read. Refresh to see them.';

  @override
  String scoreConfirmTooltip(String pilot) {
    return 'Confirm $pilot\'s automatically accepted score as the director\'s decision.';
  }

  @override
  String get scoreConfirmTryAgain =>
      'Could not confirm. The server was busy or could not be reached, so the confirmation may or may not have been recorded. Check the row, then try again.';

  @override
  String get scoreConfirmWaiting => 'Confirm is queued';

  @override
  String get scoreConfirmZero => 'Confirm zero';

  @override
  String get scoreConfirming => 'Confirming…';

  @override
  String get scoreConflictChip => 'Conflict';

  @override
  String get scoreConflictTooltip =>
      'A pilot or helper entered a different score for this flight. Yours stands. Review it in Submission conflicts.';

  @override
  String scoreCrumbRound(int round) {
    return 'Round $round';
  }

  @override
  String scoreCumulativePenalty(int count) {
    return '$count total';
  }

  @override
  String get scoreCumulativePenaltyTitle => 'Cumulative penalty';

  @override
  String get scoreDiscardAuditReason => 'Discarded by the contest director.';

  @override
  String scoreDiscardDone(String pilot) {
    return 'Score discarded for $pilot.';
  }

  @override
  String get scoreDiscardFailed =>
      'The score could not be discarded. Refresh and try again.';

  @override
  String get scoreDiscardMenu => 'Discard score';

  @override
  String scoreDiscardMessage(String pilot, int round, int group) {
    return 'Clear the score for $pilot in round $round, group $group? The flight will show as unscored.';
  }

  @override
  String get scoreDiscardOfficial => 'This score has been marked official.';

  @override
  String scoreDiscardQueued(String pilot) {
    return 'Discard requested for $pilot. The score will clear when the contest service accepts it.';
  }

  @override
  String get scoreDiscardTitle => 'Discard score?';

  @override
  String get scoreEnterHint =>
      'Enter moves on. Enter on the penalty saves and opens the next pilot.';

  @override
  String scoreEnteredAt(String time) {
    return 'Entered $time';
  }

  @override
  String scoreEnteredBy(String name, String time) {
    return 'Entered by $name · $time';
  }

  @override
  String get scoreFixToSave => 'Fix to save';

  @override
  String get scoreFlagLateLanding => 'Late landing';

  @override
  String get scoreFlagLimiterInvalid => 'Limiter invalid';

  @override
  String get scoreFlagMotorRestart => 'Motor restart';

  @override
  String get scoreFlagNoAltitude => 'No altitude';

  @override
  String get scoreFlagNoLandingBonus => 'No bonus';

  @override
  String get scoreFlagOutOfBounds => 'Out of bounds';

  @override
  String get scoreFlagOverThirty => 'Over 30 s late';

  @override
  String get scoreFlagOverflight => 'Over-flight';

  @override
  String scoreFlightPenalty(int count) {
    return '$count flight';
  }

  @override
  String get scoreFlightPenaltyTitle => 'Flight penalty';

  @override
  String get scoreGroupLabel => 'Group score';

  @override
  String get scoreHeightLabel => 'Launch height (m)';

  @override
  String scoreHighLaunch(int height) {
    return '$height m is a high launch. Is this correct? You can still save.';
  }

  @override
  String get scoreHistoryAuthorityAdmin => 'Administrator';

  @override
  String get scoreHistoryAuthorityDirector => 'Director';

  @override
  String get scoreHistoryAuthorityHelper => 'Helper';

  @override
  String get scoreHistoryAuthorityParticipant => 'Participant';

  @override
  String get scoreHistoryAuthoritySystem => 'System';

  @override
  String get scoreHistoryAutomatic => 'System (automatic)';

  @override
  String get scoreHistoryConfirmed => 'Confirmed by the director';

  @override
  String get scoreHistoryCurrent => 'Current';

  @override
  String get scoreHistoryDirector => 'Director';

  @override
  String get scoreHistoryDiscarded => 'Discarded';

  @override
  String scoreHistoryDiscardedBy(String actor, String time) {
    return 'Discarded by $actor · $time';
  }

  @override
  String get scoreHistoryEmpty => 'No scores have been entered yet.';

  @override
  String get scoreHistoryGroupTitle => 'Group history';

  @override
  String scoreHistoryMadeOfficialBy(String who) {
    return 'Made official by $who';
  }

  @override
  String get scoreHistoryMenu => 'Score history';

  @override
  String get scoreHistoryNotAdopted => 'Not adopted';

  @override
  String get scoreHistoryPending => 'Awaiting decision';

  @override
  String scoreHistoryReason(String reason) {
    return 'Reason: $reason';
  }

  @override
  String get scoreHistoryReplaced => 'Replaced';

  @override
  String scoreHistoryRevision(int revision) {
    return 'Revision $revision';
  }

  @override
  String get scoreHistorySubmission => 'Submission';

  @override
  String scoreHistorySubmittedBy(String who) {
    return 'Submitted by $who';
  }

  @override
  String scoreHistoryTimesZone(String zone) {
    return 'Times are in the contest time zone ($zone).';
  }

  @override
  String scoreHistoryTitle(String pilot) {
    return 'Score history · $pilot';
  }

  @override
  String get scoreIncomplete => 'Incomplete';

  @override
  String get scoreIndicatorsLabel => 'Indicators';

  @override
  String scoreLandingBad(String value, String hint) {
    return '$value isn’t in the landing table. Use $hint';
  }

  @override
  String scoreLandingBand(String display, int points) {
    return '$display · $points';
  }

  @override
  String get scoreLandingFollows =>
      'Follows the Landing field · type table points, ↑↓ to step';

  @override
  String get scoreLandingHeading => 'Landing';

  @override
  String get scoreLandingLabel => 'Landing (pts)';

  @override
  String get scoreLandingLate => '0 · late';

  @override
  String get scoreLandingNoBonus => '0 · no bonus';

  @override
  String get scoreLandingOffNoBonus =>
      'No landing bonus: a landing is not entered';

  @override
  String scoreLandingSelected(String display, int points) {
    return '$display · $points pts';
  }

  @override
  String scoreLandingTypeHint(String hint) {
    return 'Type table points: $hint';
  }

  @override
  String get scoreLateLanding => 'Late landing';

  @override
  String get scoreLateLandingNote => 'Landing bonus is not given.';

  @override
  String get scoreLimiterInvalid => 'Launch limiter invalid';

  @override
  String get scoreLimiterInvalidNote =>
      'The logger settings differed from the required ones. Scores 0.';

  @override
  String get scoreLoadFailed => 'The scores could not be loaded.';

  @override
  String get scoreLoading => 'Loading the scores';

  @override
  String scoreLockAlready(String lock) {
    String _temp0 = intl.Intl.selectLogic(lock, {
      'lock': 'It is already locked.',
      'other': 'It is already unlocked.',
    });
    return '$_temp0 Nothing changes.';
  }

  @override
  String scoreLockBodyGroup(int scores) {
    String _temp0 = intl.Intl.pluralLogic(
      scores,
      locale: localeName,
      other: 'Locks the $scores scores in this group.',
      one: 'Locks the 1 score in this group.',
    );
    return '$_temp0 Until it is unlocked, nobody can enter, correct, move or review them.';
  }

  @override
  String scoreLockBodyRound(int groups, int scores) {
    String _temp0 = intl.Intl.pluralLogic(
      groups,
      locale: localeName,
      other: '$groups groups',
      one: '1 group',
    );
    String _temp1 = intl.Intl.pluralLogic(
      scores,
      locale: localeName,
      other: '$scores scores',
      one: '1 score',
    );
    return 'Locks $_temp0 and $_temp1 of this round. Until it is unlocked, nobody can enter, correct, move or review them.';
  }

  @override
  String scoreLockBodyScore(int round, String group) {
    return 'Until it is unlocked, nobody can enter, correct, move or review this score in round $round, group $group.';
  }

  @override
  String get scoreLockClose => 'Close';

  @override
  String get scoreLockConfirm => 'Lock';

  @override
  String get scoreLockCoverageChanged =>
      'What this covers changed while the dialog was open. The counts above are updated; check them and confirm again.';

  @override
  String get scoreLockDoneGroup => 'Group locked.';

  @override
  String get scoreLockDoneRound => 'Round locked.';

  @override
  String get scoreLockDoneScore => 'Score locked.';

  @override
  String get scoreLockFailed => 'The lock could not be changed.';

  @override
  String get scoreLockFollowUpFailed =>
      'Unlocked, but the results could not be brought up to date. Try again to finish.';

  @override
  String get scoreLockMenuGroup => 'Lock group';

  @override
  String get scoreLockMenuRound => 'Lock round';

  @override
  String get scoreLockMenuScore => 'Lock score';

  @override
  String get scoreLockNoteAdmin => 'Administration locked: unlock it first';

  @override
  String get scoreLockNoteHelp => 'Only directors can see this note.';

  @override
  String get scoreLockNoteLabel => 'Note (optional)';

  @override
  String get scoreLockNoteUnsavedRow =>
      'Save or discard this row\'s edits first';

  @override
  String get scoreLockNoteUnsavedRows =>
      'Save or discard the unsaved rows first';

  @override
  String get scoreLockRetry => 'Try again';

  @override
  String get scoreLockStale =>
      'This changed while the dialog was open. The page now shows what is stored; try again.';

  @override
  String scoreLockTitleGroup(String group, int round) {
    return 'Lock group $group of round $round?';
  }

  @override
  String scoreLockTitleRound(int round) {
    return 'Lock round $round?';
  }

  @override
  String scoreLockTitleScore(String pilot) {
    return 'Lock $pilot\'s score?';
  }

  @override
  String get scoreLockToolbarHint =>
      'Locks this group so nothing in it can change.';

  @override
  String get scoreLockedLater => 'Correct a locked score · Later release';

  @override
  String scoreLockedScoresChip(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count scores locked',
      one: '1 score locked',
    );
    return '$_temp0';
  }

  @override
  String scoreMarkAllChanged(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rows changed since you opened them.',
      one: '1 row changed since you opened it.',
    );
    return '$_temp0';
  }

  @override
  String scoreMarkAllDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Marked $count rows official.',
      one: 'Marked 1 row official.',
    );
    return '$_temp0';
  }

  @override
  String get scoreMarkAllNoneValid =>
      'No row is ready to mark official. Save or revert edited rows, wait for a save in progress, or open a review first.';

  @override
  String get scoreMarkAllNothing => 'Nothing was marked official.';

  @override
  String get scoreMarkAllOfficial => 'Mark all valid rows official';

  @override
  String scoreMarkAllQueued(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rows are waiting to sync.',
      one: '1 row is waiting to sync.',
    );
    return '$_temp0';
  }

  @override
  String scoreMarkAllRefused(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rows were refused.',
      one: '1 row was refused.',
    );
    return '$_temp0';
  }

  @override
  String scoreMarkAllRetry(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rows were not marked; try them again.',
      one: '1 row was not marked; try it again.',
    );
    return '$_temp0';
  }

  @override
  String scoreMarkAllSkipClosed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count locked rows are left out.',
      one: '1 locked row is left out.',
    );
    return '$_temp0';
  }

  @override
  String scoreMarkAllSkipEdited(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rows with unsaved edits are left out.',
      one: '1 row with unsaved edits is left out.',
    );
    return '$_temp0';
  }

  @override
  String scoreMarkAllSkipRetired(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count retired pilots are left out.',
      one: '1 retired pilot is left out.',
    );
    return '$_temp0';
  }

  @override
  String scoreMarkAllSkipReview(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rows with an open review are left out.',
      one: '1 row with an open review is left out.',
    );
    return '$_temp0';
  }

  @override
  String scoreMarkAllSkipWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rows already waiting to sync are left out.',
      one: '1 row already waiting to sync is left out.',
    );
    return '$_temp0';
  }

  @override
  String get scoreMarkOfficial => 'Mark official';

  @override
  String get scoreMarkOfficialChanged =>
      'Not marked official: the pilot\'s entry or the score changed since you opened this row. Check the values shown and mark it official again.';

  @override
  String get scoreMarkOfficialClosed => 'Entry is closed for this row.';

  @override
  String get scoreMarkOfficialEdited => 'Save or revert your edits first.';

  @override
  String scoreMarkOfficialFailed(String message) {
    return 'Not marked official. $message';
  }

  @override
  String get scoreMarkOfficialMarking => 'Marking…';

  @override
  String scoreMarkOfficialQueued(String pilot) {
    return 'Mark official for $pilot is queued and will be reviewed when this device syncs.';
  }

  @override
  String get scoreMarkOfficialRefresh => 'Refresh';

  @override
  String scoreMarkOfficialRefused(String message) {
    return 'Not marked official: $message';
  }

  @override
  String get scoreMarkOfficialRefusedNoReason =>
      'Not marked official: the server refused it.';

  @override
  String get scoreMarkOfficialReloadFailed =>
      'Not marked official: the pilot\'s entry or the score changed, and the newer values could not be read. Refresh to see them.';

  @override
  String get scoreMarkOfficialRetry => 'Retry';

  @override
  String scoreMarkOfficialTooltip(String pilot) {
    return 'Accept $pilot\'s entry as the official score.';
  }

  @override
  String get scoreMarkOfficialTryAgain =>
      'Not marked official. The server is busy or could not be reached. Nothing was changed; try again.';

  @override
  String get scoreMarkOfficialWaiting =>
      'Queued; the service decides it when this device syncs.';

  @override
  String scoreMoreTooltip(String pilot) {
    return 'More for $pilot';
  }

  @override
  String get scoreMotorRestart => 'Motor restart';

  @override
  String get scoreMotorRestartNonDroppable =>
      'Scores 0, and the zero cannot be dropped.';

  @override
  String get scoreMotorRestartZero => 'Scores 0.';

  @override
  String get scoreNoAltitude => 'No altitude recorded';

  @override
  String get scoreNoAltitudeNote => 'Scores 0.';

  @override
  String get scoreNoApiClient => 'No API client is available.';

  @override
  String get scoreNoAttempts => 'Scored zero, no attempts';

  @override
  String get scoreNoLandingBonus => 'No landing bonus';

  @override
  String get scoreNoLandingBonusNote =>
      'The rules give this landing no bonus. The flight time counts.';

  @override
  String get scoreNoLandingTable => 'No landing table';

  @override
  String get scoreNoLandingTableBand =>
      'The contest has no landing table. Choose one on the Configuration page.';

  @override
  String get scoreNoMatrixBody =>
      'Draw the matrix first. Then scores can be entered here.';

  @override
  String get scoreNoMatrixTitle => 'This contest has no matrix yet.';

  @override
  String get scoreNoPilotsBody =>
      'Every pilot assigned here is absent or retired.';

  @override
  String get scoreNoPilotsTitle => 'No pilots in this group.';

  @override
  String get scoreNoTaskAction => 'Choose a task on the Matrix page';

  @override
  String get scoreNoTaskBody =>
      'The task decides which attempts are entered and how they score, so this round can’t take scores yet. The pilots are listed below, closed for entry.';

  @override
  String scoreNoTaskRow(int round) {
    return 'Closed for entry until round $round has a task';
  }

  @override
  String scoreNoTaskTitle(int round) {
    return 'Round $round has no task';
  }

  @override
  String get scoreNoTeam => 'No team';

  @override
  String scoreNotCountedSemantic(String score) {
    return '$score, does not count for the round';
  }

  @override
  String get scoreNotSavedNote => 'not saved';

  @override
  String get scoreOffLateLanding => 'Off while late landing is on';

  @override
  String get scoreOffLimiterInvalid => 'Off while launch limiter invalid is on';

  @override
  String get scoreOffOverThirty => 'Off while over 30 seconds late is on';

  @override
  String get scoreOpenForEntry => 'Open for entry';

  @override
  String get scoreOpenMatrix => 'Open the matrix';

  @override
  String get scoreOutOfBounds => 'Out of bounds';

  @override
  String get scoreOutOfBoundsNote =>
      'Landed more than 75 m from the marker. Scores 0.';

  @override
  String get scoreOutOfBoundsZoneNote =>
      'Landed outside the landing zone set by the contest director. Scores 0.';

  @override
  String get scoreOverThirty => 'Over 30 seconds late';

  @override
  String get scoreOverThirtyNote =>
      'Landed more than 30 seconds after the working time ended. Scores 0.';

  @override
  String get scoreOverflight => 'Over-flight > 1 min';

  @override
  String get scoreOverflightHint =>
      'The time is more than a minute past the target. If this flight was over by that much, mark it as an over-flight, which scores 0.';

  @override
  String get scoreOverflightNote =>
      'More than a minute past the target time. Scores 0.';

  @override
  String get scorePenaltiesLabel => 'Penalties';

  @override
  String scorePenaltyCumulativeApplied(String count) {
    return 'Applied: $count points from the contest total.';
  }

  @override
  String get scorePenaltyCumulativeContestTotal => 'contest total';

  @override
  String get scorePenaltyCumulativeHelp1 => 'Deducted from the ';

  @override
  String get scorePenaltyCumulativeHelp2 => '. ';

  @override
  String get scorePenaltyCumulativeHelp3 =>
      ', and still counts if this flight is re-flown.';

  @override
  String get scorePenaltyCumulativeInvalid =>
      'A whole number of points, 0 or more.';

  @override
  String get scorePenaltyCumulativeNeverDropped => 'Never dropped';

  @override
  String get scorePenaltyCumulativeNone => 'No cumulative penalty.';

  @override
  String get scorePenaltyCumulativeOnly =>
      'Deducted from the final score. Stays if this round is dropped. This discipline has no flight penalty.';

  @override
  String get scorePenaltyCumulativeRemoved =>
      'Removed. Removing is recorded as an official correction.';

  @override
  String get scorePenaltyFlightDropped => 'Dropped';

  @override
  String get scorePenaltyFlightHelp1 => 'Deducted from ';

  @override
  String get scorePenaltyFlightHelp2 => ' (never below 0). ';

  @override
  String get scorePenaltyFlightHelp3 => ' if this round is dropped.';

  @override
  String get scorePenaltyFlightThisFlight => 'this flight';

  @override
  String get scorePenaltyGuidance => 'Penalty guidance (reference only)';

  @override
  String get scorePenaltyGuideLastLaunch =>
      'Landing after the window of the last launch of Task C';

  @override
  String get scorePenaltyGuideNote =>
      'Only the highest safety penalty counts for one attempt. Touching the ground in a safety area is not a zero: the attempt keeps its time.';

  @override
  String get scorePenaltyGuideObject =>
      'Model touches an object or the ground inside a safety area';

  @override
  String get scorePenaltyGuideOutside =>
      'Airborne model touches a person, other than its pilot, outside a safety area';

  @override
  String get scorePenaltyGuidePerson =>
      'Airborne model touches a person inside a safety area';

  @override
  String get scorePenaltyGuideRetrieve =>
      'Launching outside the field while retrieving a model';

  @override
  String get scorePenaltyGuideTime =>
      'Flying outside the testing time, working time or landing window';

  @override
  String get scorePenaltyNone => 'None';

  @override
  String get scorePenaltyRemoveBody =>
      'Removal is an official score correction. Enter the reason to record it.';

  @override
  String get scorePenaltyRemoveButton => 'Remove penalty';

  @override
  String get scorePenaltyRemoveReason => 'Correction reason';

  @override
  String scorePenaltyRemoveTitleMany(int count) {
    return 'Remove $count penalties?';
  }

  @override
  String scorePenaltyRemoveTitleOne(String pilot) {
    return 'Remove $pilot\'s penalty?';
  }

  @override
  String get scorePenaltyRemoved => 'Removed';

  @override
  String get scorePickerCanChange => 'task can still change';

  @override
  String get scorePickerGoTo => 'Go to…';

  @override
  String get scorePickerNoTask => 'No task';

  @override
  String get scorePickerNoTaskNote => 'No task set: can’t take scores';

  @override
  String get scorePilotEntryChip => 'Pilot entry';

  @override
  String get scorePilotEntryTooltip => 'Entered by a pilot or helper.';

  @override
  String scorePilotNo(int number) {
    return 'No. $number';
  }

  @override
  String scorePointsNote(String points) {
    return '$points pts';
  }

  @override
  String get scorePreviewTooltip => 'Preview. Saved when you save the row.';

  @override
  String scoreRawFrom(String sum) {
    return 'from $sum';
  }

  @override
  String get scoreRawLabel => 'Raw score';

  @override
  String get scoreReFlightDetailsMenu => 'Re-flight details';

  @override
  String get scoreReFlightGranted => 'Re-Flight granted to pilot';

  @override
  String scoreReenterForTask(String task) {
    return 'Re-enter for Task $task';
  }

  @override
  String get scoreRefresh => 'Refresh';

  @override
  String scoreReinstateBody(String pilot, int round) {
    return '$pilot will fly again from round $round on. Their unscored flights count as missing again.';
  }

  @override
  String get scoreReinstateButton => 'Reinstate pilot';

  @override
  String scoreReinstateMenu(int round) {
    return 'Reinstate pilot (retired from round $round)';
  }

  @override
  String scoreReinstateTitle(String pilot) {
    return 'Reinstate $pilot?';
  }

  @override
  String scoreReinstated(String pilot) {
    return '$pilot reinstated.';
  }

  @override
  String scoreRetireAnyway(int round) {
    return 'Retire from round $round anyway';
  }

  @override
  String scoreRetireBody(String pilot, int round) {
    return '$pilot retires from round $round on. Their unscored flights from then on are not missing, and score entry is closed for them.';
  }

  @override
  String get scoreRetireButton => 'Retire pilot';

  @override
  String scoreRetireChoiceHeading(int round) {
    return 'Retiring from round $round:';
  }

  @override
  String scoreRetireInstead(int round) {
    return 'Retire from round $round instead';
  }

  @override
  String scoreRetireKeptScores(int count, int round) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count scores already entered from round $round on stay and still count.',
      one:
          '1 score already entered from round $round on stays and still counts.',
    );
    return '$_temp0';
  }

  @override
  String get scoreRetireMenu => 'Retire pilot from this round on';

  @override
  String get scoreRetireNoChanges => 'No round count changes.';

  @override
  String scoreRetireStranded(String pilot, int round) {
    return '$pilot already has entries from round $round on, so they would be retired before them:';
  }

  @override
  String scoreRetireStrandedEntry(int round, int group, String state) {
    String _temp0 = intl.Intl.selectLogic(state, {
      'waiting': 'waiting for you',
      'other': 'official',
    });
    return 'Round $round, group $group: $_temp0';
  }

  @override
  String scoreRetireStrandedHint(int round) {
    return 'Retiring from round $round keeps every entry in a round the pilot flew.';
  }

  @override
  String scoreRetireTitle(String pilot) {
    return 'Retire $pilot?';
  }

  @override
  String scoreRetiredFromRound(String pilot, int round) {
    return '$pilot retired from round $round.';
  }

  @override
  String scoreRetiredNote(int round) {
    return 'Retired from round $round';
  }

  @override
  String get scoreRevert => 'Revert';

  @override
  String get scoreReviewChip => 'Review';

  @override
  String get scoreReviewChipLocked => 'Review · locked';

  @override
  String get scoreRoundInProgress => 'Round in progress';

  @override
  String get scoreRoundNotFlown => 'Round not flown';

  @override
  String get scoreRoundScored => 'Round scored';

  @override
  String scoreRowNotCounted(String pilot) {
    return '$pilot: this flight does not count for the round';
  }

  @override
  String scoreSaveAllZeroBody(int count, String pilots) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'These $count rows will be saved as zeros: $pilots.',
      one: 'This row will be saved as a zero: $pilots.',
    );
    return '$_temp0';
  }

  @override
  String get scoreSaveAllZeroCancel => 'Go back';

  @override
  String get scoreSaveAllZeroConfirm => 'Confirm and save';

  @override
  String get scoreSaveAllZeroTitle => 'Confirm zero scores';

  @override
  String get scoreSaveKeepMine => 'Keep mine';

  @override
  String get scoreSaveNeedsZeroConfirm =>
      'Confirm the zero above to enable Save row.';

  @override
  String scoreSaveNotSaved(String message) {
    return 'Not saved. $message Your values are kept.';
  }

  @override
  String get scoreSaveNothingEntered => 'nothing entered';

  @override
  String get scoreSaveRefresh => 'Refresh';

  @override
  String scoreSaveRefused(String reason) {
    return 'Refused: $reason. Your values are kept.';
  }

  @override
  String get scoreSaveRefusedNoReason => 'the entry was not accepted';

  @override
  String get scoreSaveRetry => 'Retry';

  @override
  String get scoreSaveRow => 'Save row';

  @override
  String scoreSaveStaleText(String mine, String newer) {
    return 'This row changed since you opened it. Yours: $mine. Newer: $newer.';
  }

  @override
  String get scoreSaveTakeNewer => 'Take the newer';

  @override
  String scoreSavedRows(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'rows',
      one: 'row',
    );
    return 'Saved $count $_temp0.';
  }

  @override
  String get scoreSaving => 'Saving…';

  @override
  String scoreSavingRows(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Saving $count rows…',
      one: 'Saving 1 row…',
    );
    return '$_temp0';
  }

  @override
  String get scoreSemAcceptedAuto => 'accepted automatically';

  @override
  String get scoreSemLocked => 'locked';

  @override
  String get scoreSemNotEntered => 'not entered';

  @override
  String get scoreSemOfficial => 'official';

  @override
  String get scoreSemRetired => 'retired';

  @override
  String get scoreSemSubmitted => 'submitted by a participant';

  @override
  String get scoreSemUnsaved => 'unsaved changes';

  @override
  String get scoreStaleAnyOrder =>
      'The times are compared from longest to shortest, because this task takes them in any order.';

  @override
  String get scoreStaleAttempt => 'Attempt';

  @override
  String scoreStaleDiffers(String value) {
    return '$value · differs';
  }

  @override
  String get scoreStaleKeep => 'Keep mine and save';

  @override
  String get scoreStalePenalty => 'Cumulative penalty';

  @override
  String get scoreStaleTake => 'Use the saved attempts';

  @override
  String get scoreStaleTheirs => 'Saved on the other device';

  @override
  String scoreStaleTime(int number) {
    return 'Time $number';
  }

  @override
  String get scoreStaleTitle =>
      'This row was saved on another device while you were typing.';

  @override
  String get scoreStaleYours => 'Yours (not saved)';

  @override
  String get scoreStatusLocked => 'Locked';

  @override
  String get scoreStatusNotEntered => 'Not entered';

  @override
  String get scoreStatusOfficial => 'Official';

  @override
  String get scoreStatusRetired => 'Retired';

  @override
  String get scoreStatusSubmitted => 'Submitted';

  @override
  String get scoreStatusUnsaved => 'Unsaved';

  @override
  String get scoreSumAttempt => 'Attempt';

  @override
  String get scoreSumCounts => 'Counts';

  @override
  String scoreSumLimited(String time, int count) {
    return 'Limited to the working time minus 1 s for each scoring attempt: $time − $count s';
  }

  @override
  String scoreSumMatched(String time) {
    return '$time (matched)';
  }

  @override
  String get scoreSumMost => 'Most';

  @override
  String get scoreSumNotFlown => 'Not flown';

  @override
  String scoreSumPoints(String points) {
    return '$points points';
  }

  @override
  String get scoreSumRaw => 'Raw score';

  @override
  String scoreSumTarget(String time) {
    return '$time (target)';
  }

  @override
  String get scoreSumTitlePreview =>
      'How the score adds up · preview, not saved';

  @override
  String get scoreSumTitleSaved => 'How the score adds up · saved';

  @override
  String get scoreSumTotal => 'Total counted';

  @override
  String get scoreSumTyped => 'As typed';

  @override
  String get scoreSumZero => '0 (scored zero)';

  @override
  String get scoreTaskChange => 'Change task on the Matrix page';

  @override
  String scoreTaskChanged(int round, String now, String was) {
    return 'Round $round’s task changed on another device: now Task $now (it was Task $was).';
  }

  @override
  String get scoreTaskChangedCleared =>
      'These unsaved times were typed for the old task and were cleared. Enter them again from the slips:';

  @override
  String scoreTaskChangedEnter(String pilot) {
    return 'Enter $pilot’s times';
  }

  @override
  String scoreTaskChangedFromNone(int round, String now) {
    return 'Round $round now has a task: Task $now.';
  }

  @override
  String scoreTaskChangedRow(String pilot, String times) {
    return '$pilot: $times';
  }

  @override
  String scoreTaskChangedToNone(int round, String was) {
    return 'Round $round’s task was removed on another device (it was Task $was). It can’t take scores until a task is chosen.';
  }

  @override
  String scoreTaskEnterAll(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Enter all $count attempts, in the order flown',
      one: 'Enter the attempt',
    );
    return '$_temp0';
  }

  @override
  String scoreTaskEnterLast(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Enter the last $count attempts, in the order flown',
      one: 'Enter the last attempt',
    );
    return '$_temp0';
  }

  @override
  String scoreTaskEnterLongest(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Enter the $count longest attempts, in any order',
      one: 'Enter the longest attempt',
    );
    return '$_temp0';
  }

  @override
  String get scoreTaskEnterOnly => 'Enter the one attempt';

  @override
  String get scoreTaskEnterTargets =>
      'Enter one credited time for each target met';

  @override
  String scoreTaskEyebrow(int round, String task) {
    return 'Round $round task · Task $task';
  }

  @override
  String get scoreTaskFixed => 'Fixed: this round has scores';

  @override
  String get scoreTaskLongest => 'Longest accepted';

  @override
  String get scoreTaskMost => 'Most per attempt';

  @override
  String scoreTaskMostRising(String first, String last) {
    return '$first rising to $last';
  }

  @override
  String get scoreTaskMostTarget => 'The target';

  @override
  String get scoreTaskPokerHint =>
      'Type the credited time: the target the pilot called and met, not the time flown. For a last call of “end of working time”, type the time flown to the end. A target not met stays empty; 0 isn’t accepted.';

  @override
  String get scoreTaskTotal => 'Total';

  @override
  String scoreTaskTotalLimit(String time) {
    return 'at most $time − 1 s per scoring attempt';
  }

  @override
  String get scoreTaskTotalNone => 'no limit';

  @override
  String get scoreTaskWorking => 'Working time';

  @override
  String get scoreTaskWorkingNone => 'None · each launch has its own window';

  @override
  String get scoreTimeLabel => 'Time flown (m:ss)';

  @override
  String get scoreToolbarFirstGroup => 'First group';

  @override
  String get scoreToolbarFirstRound => 'First round';

  @override
  String scoreToolbarGroupChoice(String letter) {
    return 'Group $letter';
  }

  @override
  String get scoreToolbarGroupHistory => 'Group history';

  @override
  String scoreToolbarGroupTitle(String letter, int count) {
    return 'Group $letter of $count';
  }

  @override
  String scoreToolbarGroups(int count) {
    return '$count groups';
  }

  @override
  String get scoreToolbarLastGroup => 'Last group';

  @override
  String get scoreToolbarLastRound => 'Last round';

  @override
  String get scoreToolbarLock => 'Lock…';

  @override
  String get scoreToolbarLockHint =>
      'Locking is not available in this build yet.';

  @override
  String get scoreToolbarMoreTooltip => 'More group actions';

  @override
  String get scoreToolbarNextGroup => 'Next group';

  @override
  String get scoreToolbarNextRound => 'Next round';

  @override
  String scoreToolbarPilots(int count) {
    return '$count pilots';
  }

  @override
  String get scoreToolbarPrevGroup => 'Previous group';

  @override
  String get scoreToolbarPrevRound => 'Previous round';

  @override
  String scoreToolbarRoundChoice(int ordinal) {
    return 'Round $ordinal';
  }

  @override
  String scoreToolbarRoundTitle(int current, int total) {
    return 'Round $current of $total';
  }

  @override
  String get scoreToolbarSave => 'Save';

  @override
  String scoreToolbarSaveRows(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'rows',
      one: 'row',
    );
    return 'Save $count $_temp0';
  }

  @override
  String get scoreToolbarScoreCheck => 'Score check';

  @override
  String get scoreToolbarShowFocusOrder => 'Show keyboard order';

  @override
  String get scoreTurnOnNoAltitude => 'Turn on No altitude recorded';

  @override
  String get scoreTurnOnOverflight => 'Turn on Over-flight > 1 min';

  @override
  String scoreUnlockBodyGroup(int scores) {
    String _temp0 = intl.Intl.pluralLogic(
      scores,
      locale: localeName,
      other: 'Clears this group\'s own lock on its $scores scores.',
      one: 'Clears this group\'s own lock on its 1 score.',
    );
    return '$_temp0 Scores locked on their own stay locked, and entry still depends on the round and the contest.';
  }

  @override
  String scoreUnlockBodyRound(int groups, int scores) {
    String _temp0 = intl.Intl.pluralLogic(
      groups,
      locale: localeName,
      other: '$groups groups',
      one: '1 group',
    );
    String _temp1 = intl.Intl.pluralLogic(
      scores,
      locale: localeName,
      other: '$scores scores',
      one: '1 score',
    );
    return 'Clears this round\'s lock on $_temp0 and $_temp1. Groups and scores locked on their own stay locked, and entry still depends on the contest.';
  }

  @override
  String scoreUnlockBodyScore(int round, String group) {
    return 'Clears this score\'s own lock in round $round, group $group. Entry also depends on the group, the round and the contest: if one of them is locked or the contest is completed, entry stays closed.';
  }

  @override
  String get scoreUnlockConfirm => 'Unlock';

  @override
  String get scoreUnlockDoneGroup => 'Group unlocked.';

  @override
  String get scoreUnlockDoneRound => 'Round unlocked.';

  @override
  String get scoreUnlockDoneScore => 'Score unlocked.';

  @override
  String get scoreUnlockMenuGroup => 'Unlock group';

  @override
  String get scoreUnlockMenuRound => 'Unlock round';

  @override
  String get scoreUnlockMenuScore => 'Unlock score';

  @override
  String scoreUnlockTitleGroup(String group, int round) {
    return 'Unlock group $group of round $round?';
  }

  @override
  String scoreUnlockTitleRound(int round) {
    return 'Unlock round $round?';
  }

  @override
  String scoreUnlockTitleScore(String pilot) {
    return 'Unlock $pilot\'s score?';
  }

  @override
  String get scoreUnsavedActionClose => 'close the app';

  @override
  String get scoreUnsavedActionLeave => 'leave this group';

  @override
  String scoreUnsavedBody(int count, String action) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count rows have scores that are not saved. Save them before you $action?',
      one: '1 row has scores that are not saved. Save them before you $action?',
    );
    return '$_temp0';
  }

  @override
  String get scoreUnsavedCloseTitle => 'Close RC Soar Score?';

  @override
  String get scoreUnsavedDiscard => 'Discard';

  @override
  String scoreUnsavedRows(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count unsaved rows',
      one: '1 unsaved row',
    );
    return '$_temp0';
  }

  @override
  String get scoreUnsavedStay => 'Stay';

  @override
  String get scoreUnsavedTitle => 'Unsaved scores';

  @override
  String get scoreZeroConfirmed => 'Zero confirmed. Save the row to record it.';

  @override
  String get scoreZeroHeight =>
      '0 m is not a launch height. Saving it as No altitude recorded scores 0.';

  @override
  String get scoreZeroLimiterInvalid => 'Scores 0: launch limiter invalid';

  @override
  String get scoreZeroOverThirty => 'Scores 0: over 30 seconds late';

  @override
  String get scoreZeroStatusConfirmed => 'Scored 0 · confirmed';

  @override
  String get scoreZeroStatusCredited => 'Scored 0 · no credited time';

  @override
  String get scoreZeroWhy => 'Saving scores 0 for this pilot.';

  @override
  String get scoreZeroWhyBlank =>
      'Nothing is entered. Saving records No flight, a zero.';

  @override
  String get scoreZeroWhyLandingNoTime =>
      'Landing scores 0 without a flight time. Enter the time, or confirm the zero.';

  @override
  String get scoreZeroWhyLateNoTime =>
      'Late landing scores 0 without a flight time. Enter the time, or confirm the zero.';

  @override
  String get scoreZeroWhyNoBonusNoTime =>
      'No landing bonus scores 0 without a flight time. Enter the time, or confirm the zero.';

  @override
  String get scoresBecomeOfficialEndOfGroup => 'At end of flight group';

  @override
  String get scoresBecomeOfficialEndOfGroupHelp =>
      'When every score of a flight group has been submitted, the contest accepts them.';

  @override
  String get scoresBecomeOfficialEndOfRound => 'At end of round';

  @override
  String get scoresBecomeOfficialEndOfRoundHelp =>
      'When every score of a round has been submitted, the contest accepts them. This is the default for a new contest.';

  @override
  String get scoresBecomeOfficialHelp =>
      'Submitted scores are preliminary until they become official. This does not change when results are published.';

  @override
  String get scoresBecomeOfficialLabel => 'Scores become official';

  @override
  String get scoresBecomeOfficialManual => 'Manually';

  @override
  String get scoresBecomeOfficialManualHelp =>
      'Only you make scores official, one pilot or one group at a time.';

  @override
  String scoringEnteredOfficialCount(int entered, int total, int official) {
    return '$entered of $total entered · $official official';
  }

  @override
  String get searchAlready => 'Already in this contest';

  @override
  String get searchClear => 'Clear search';

  @override
  String get searchDirectoryFailed =>
      'The directory could not be searched. Try again.';

  @override
  String searchDirectoryId(String id) {
    return 'ID $id';
  }

  @override
  String get searchDirectoryLookup =>
      'Look up in the directory by exact email, FAI number or national ID';

  @override
  String searchDirectoryNone(String text) {
    return 'Nobody listed matches “$text” exactly.';
  }

  @override
  String get searchDirectoryOffline =>
      'The directory can only be searched online';

  @override
  String get searchDirectoryRateLimited =>
      'Too many directory searches just now. Wait a few minutes and try again.';

  @override
  String searchDirectoryResults(String text) {
    return 'Directory results for “$text”';
  }

  @override
  String searchDirectorySharedId(String id) {
    return 'Shares ID $id with another pilot';
  }

  @override
  String searchEmailPrefix(String status) {
    return 'Email: $status';
  }

  @override
  String get searchHeaderProfiles => 'Add from saved profiles';

  @override
  String get searchHeaderRemote => 'Add from the directory and your profiles';

  @override
  String get searchHint => 'Enter a name or email to search or filter';

  @override
  String get searchLoading => 'Loading people…';

  @override
  String get searchNoClub => 'No club';

  @override
  String get searchOffline => 'Offline: searching your profiles only';

  @override
  String get searchOnline =>
      'Online: also finds listed pilots by exact email, FAI number or national ID';

  @override
  String get searchProfiles => 'Searching your participant profiles';

  @override
  String get searchRemote => 'Directory';

  @override
  String get searchYourProfiles => 'Your profiles';

  @override
  String get sheetClubHelp =>
      'Off by default. Hidden: its width goes to the writing cells.';

  @override
  String sheetColumnsContinue(int across, int more) {
    String _temp0 = intl.Intl.pluralLogic(
      more,
      locale: localeName,
      other: 'pages',
      one: 'page',
    );
    return 'The columns need more than the $across mm across this page: they continue on $more more $_temp0 for the same rows.';
  }

  @override
  String get sheetContinued => ' (Continued)';

  @override
  String get sheetIncludeRetiredHelp =>
      'Retired pilots stay in every round, marked (R).';

  @override
  String get sheetPrefillOff =>
      'Prints the scores already entered, so the sheet can be checked against them.';

  @override
  String get sheetPrefillOn =>
      'Prints the scores already entered. * marks values not yet official.';

  @override
  String sheetRetiredLeftOut(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'pilots are',
      one: 'pilot is',
    );
    return '$count retired $_temp0 left out of the rounds after they retired.';
  }

  @override
  String sheetTableBlank(String label) {
    return '$label. Score cells are blank for officials to write in.';
  }

  @override
  String sheetTablePrefilled(String label) {
    return '$label. Scores already entered are printed in the score cells; the other score cells are blank for officials to write in.';
  }

  @override
  String sheetTargetTime(String time) {
    return 'Target Time $time';
  }

  @override
  String get sheetValidated => 'Validated';

  @override
  String get sheetValidatedHelp =>
      'A blank spot for officials’ initials or notes.';

  @override
  String sheetWorkingTime(String time) {
    return 'Working Time $time';
  }

  @override
  String sheetWritingCells(int writing, int across) {
    return 'Writing cells $writing mm of $across mm across the page';
  }

  @override
  String get shellAccountMenu => 'Account menu';

  @override
  String get shellAccountSettingsAndSignIn => 'Settings and sign in';

  @override
  String shellAccountTooltip(String name) {
    return 'Account: $name';
  }

  @override
  String get shellAddParticipant => 'Add participant';

  @override
  String get shellAdminLocked => 'Locked';

  @override
  String get shellAdminUnlocked => 'Unlocked';

  @override
  String get shellCollapseNav => 'Collapse navigation';

  @override
  String get shellContestFallback => 'Contest';

  @override
  String get shellCrumbEdit => 'Edit';

  @override
  String get shellCrumbNew => 'New';

  @override
  String get shellCrumbNewContest => 'New contest';

  @override
  String get shellCrumbReFlight => 'Re-flight';

  @override
  String get shellExpandNav => 'Expand navigation';

  @override
  String get shellNavAccountSync => 'Account sync';

  @override
  String get shellNavActivity => 'Activity';

  @override
  String get shellNavConfiguration => 'Configuration';

  @override
  String get shellNavContests => 'Contests';

  @override
  String get shellNavLandings => 'Landings';

  @override
  String get shellNavMatrix => 'Matrix';

  @override
  String get shellNavParticipants => 'Participants';

  @override
  String get shellNavPublication => 'Publication';

  @override
  String get shellNavReports => 'Reports';

  @override
  String get shellNavRoles => 'Roles';

  @override
  String get shellNavScoring => 'Scoring';

  @override
  String get shellNavSettings => 'Settings';

  @override
  String get shellNavSync => 'Sync';

  @override
  String get shellNavWorkspace => 'Workspace';

  @override
  String get shellNewLanding => 'New landing';

  @override
  String get shellNewRole => 'New role';

  @override
  String get shellNotBuiltDetail =>
      'This page has not been built yet. Please check back soon.';

  @override
  String get shellRoundFinished => 'Finished';

  @override
  String shellRoundGroupValue(int round, int total, String group) {
    return '$round of $total, group $group';
  }

  @override
  String get shellRoundLabel => 'Round';

  @override
  String get shellRoundNotStarted => 'Not started';

  @override
  String shellRoundSemantics(String label, String value) {
    return '$label: $value. Go to scoring';
  }

  @override
  String shellRoundValue(int round, int total) {
    return '$round of $total';
  }

  @override
  String get shellScoringClosed => 'Closed';

  @override
  String get shellScoringOpen => 'Open';

  @override
  String get shellSignIn => 'Sign in';

  @override
  String get shellSignOut => 'Sign out';

  @override
  String get shellSignedIn => 'Signed in';

  @override
  String get shellStatusAdministration => 'Administration';

  @override
  String get shellStatusLifecycle => 'Status';

  @override
  String get shellStatusPanelLabel => 'Contest status';

  @override
  String get shellStatusScoring => 'Participant scoring';

  @override
  String shellStatusSemantics(String label, String value, String target) {
    String _temp0 = intl.Intl.selectLogic(target, {
      'lifecycle': 'Go to the status control',
      'scoring': 'Go to the participant scoring control',
      'administration': 'Go to the administration control',
      'other': 'Go to the control',
    });
    return '$label: $value. $_temp0';
  }

  @override
  String get standingsClaimantSemantic =>
      'score as the claimant of a re-flight';

  @override
  String get standingsColClass => 'Class';

  @override
  String get standingsColLineSemantic => 'Line';

  @override
  String get standingsColNo => 'No.';

  @override
  String get standingsColNoSemantic => 'Pilot number';

  @override
  String get standingsColPct => 'Pct';

  @override
  String get standingsColPctSemantic => 'Percentage of winner';

  @override
  String get standingsColPenalty => 'Penalty';

  @override
  String get standingsColPilot => 'Pilot';

  @override
  String get standingsColRank => 'Rank';

  @override
  String get standingsColRaw => 'Raw';

  @override
  String get standingsColRawSemantic => 'Raw score';

  @override
  String get standingsColTeam => 'Team';

  @override
  String get standingsColTotal => 'Total';

  @override
  String standingsContinuePage(String text, int page) {
    return '$text continue on page $page';
  }

  @override
  String standingsContinuesPage(String text, int page) {
    return '$text continues on page $page';
  }

  @override
  String get standingsDetail => 'Detail';

  @override
  String get standingsDetailHeight => 'Height';

  @override
  String get standingsDetailLanding => 'Landing';

  @override
  String get standingsDetailTime => 'Time';

  @override
  String standingsDroppedLabel(String score) {
    return 'Dropped round, $score';
  }

  @override
  String get standingsFilter => 'Filter';

  @override
  String get standingsFlightDetails => 'Flight details';

  @override
  String get standingsFlightDetailsF3J =>
      'Adds flight time and landing points under each round score.';

  @override
  String get standingsFlightDetailsF5J =>
      'Adds flight time, landing points and launch height under each round score.';

  @override
  String get standingsFromRound => 'From round';

  @override
  String get standingsImprovedSemantic =>
      'improved because the re-flight counted';

  @override
  String standingsIndicator(int start, int end, String rounds) {
    return 'Pilots $start to $end · $rounds';
  }

  @override
  String get standingsIndicatorPenalty => ' + Penalty';

  @override
  String get standingsKeyClaimant => '† = score as the claimant of a re-flight';

  @override
  String get standingsKeyDropped => '* = dropped round (shaded)';

  @override
  String get standingsKeyFlightDetails =>
      'Flight details: time m:ss, landing points; — = not recorded';

  @override
  String get standingsKeyFlightDetailsHeight =>
      'Flight details: time m:ss, landing points, launch height; — = not recorded';

  @override
  String get standingsKeyHeading => 'Key';

  @override
  String get standingsKeyImproved =>
      '‡ = score improved because the re-flight counted';

  @override
  String get standingsKeyNoScore => '— = no score';

  @override
  String standingsKeyPartial(int round, String partial) {
    return 'R$round partial: $partial';
  }

  @override
  String get standingsKeyPct => 'Pct = total as % of the winner';

  @override
  String get standingsKeyPenalty =>
      'Penalty: deducted from the total, not dropped';

  @override
  String get standingsKeyRaw => 'Raw = total plus dropped rounds';

  @override
  String get standingsKeyRetired =>
      'R = retired: counts as 0, no flight expected';

  @override
  String get standingsKeyRoundsNone => 'No rounds';

  @override
  String get standingsKeyRoundsPenalty => 'Penalty';

  @override
  String standingsKeyRoundsRange(int from, int to) {
    return 'Rounds $from to $to';
  }

  @override
  String get standingsKeyTied => 'Tied pilots share a rank';

  @override
  String get standingsNoRounds => 'No rounds can be shown yet.';

  @override
  String get standingsNoScore => 'no score';

  @override
  String get standingsOptions => 'Options';

  @override
  String get standingsPenaltySub => 'Deducted from total; not dropped';

  @override
  String get standingsPercentage => 'Percentage of total';

  @override
  String get standingsPercentageHelp =>
      'Each total as a percentage of the winner’s';

  @override
  String get standingsPilotClass => 'Pilot class';

  @override
  String get standingsPilotNumber => 'Pilot number';

  @override
  String standingsProvHelpFull(int full) {
    return 'Only fully scored rounds (1 to $full) are official.';
  }

  @override
  String get standingsProvHelpNoFull => 'No round is fully scored yet.';

  @override
  String get standingsProvHelpNone =>
      'Shows rounds up to the last with any score.';

  @override
  String standingsProvHelpPartial(int partial) {
    return 'Round $partial is partly scored. Shows rounds up to the last with any score.';
  }

  @override
  String get standingsProvisional => 'Provisional';

  @override
  String standingsRangeText(int to) {
    return 'Rank and total are the standings as of round $to. Only rounds with scores are listed.';
  }

  @override
  String standingsRankCell(int place) {
    return 'Rank $place';
  }

  @override
  String get standingsRaw => 'Raw score';

  @override
  String get standingsRawHelp =>
      'Total plus the dropped rounds. Not the score of each round.';

  @override
  String get standingsRetiredSemantic => 'retired, counts as 0';

  @override
  String get standingsReviewChip => 'Review';

  @override
  String get standingsReviewChipSemantic => 'Screen only. Review open.';

  @override
  String standingsRoundColumn(int round) {
    return 'R$round';
  }

  @override
  String standingsRoundColumnPartial(int round) {
    return 'R$round partial';
  }

  @override
  String standingsRoundLabel(int round) {
    return 'Round $round';
  }

  @override
  String standingsRoundLabelPartial(int round) {
    return 'Round $round (partly scored)';
  }

  @override
  String standingsRoundSemantic(int round) {
    return 'Round $round';
  }

  @override
  String get standingsScoreCell => 'Score';

  @override
  String standingsStatusMoreRounds(int count) {
    return '$count more rounds are missing scores';
  }

  @override
  String get standingsStatusNotFinal => 'some scores are not final yet.';

  @override
  String get standingsStatusOpenScoring => 'Open Scoring';

  @override
  String standingsStatusProvisionalHint(int round) {
    return ' Turn off Provisional to print rounds 1 to $round as Official.';
  }

  @override
  String standingsStatusReview(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'pilots have',
      one: 'pilot has',
    );
    return '$count $_temp0 a score in review';
  }

  @override
  String standingsStatusRoundMissing(int round, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'scores',
      one: 'score',
    );
    return 'round $round has $count missing $_temp0';
  }

  @override
  String get standingsStatusStale =>
      'these results were calculated before the latest change to the scores, the configuration or the matrix.';

  @override
  String standingsTableSemantics(int page) {
    return 'Overall Results, page $page';
  }

  @override
  String get standingsTeam => 'Team';

  @override
  String get standingsToRound => 'To round';

  @override
  String get startupInitializing => 'Initializing system...';

  @override
  String get startupSplashDescription =>
      'Takes effect the next time the app starts.';

  @override
  String get startupSplashHeading => 'Startup screen';

  @override
  String get startupSplashSaveFailed =>
      'The setting could not be saved. It stays as it was.';

  @override
  String get startupSplashSwitch => 'Show startup screen';

  @override
  String get startupStarting => 'Starting...';

  @override
  String get startupUpdating => 'Updating system...';

  @override
  String get storageDetailClose => 'OK';

  @override
  String storageDetailError(String error) {
    return 'Error: $error';
  }

  @override
  String storageDetailLastObserved(String time) {
    return 'Last observed: $time';
  }

  @override
  String get storageDetailNote =>
      'Where this device keeps contests and scores. When it is unavailable, changes cannot be saved.';

  @override
  String storageDetailStatus(String status) {
    return 'Status: $status';
  }

  @override
  String get storageIndicatorName => 'Local storage';

  @override
  String storageIndicatorTooltip(String name, String status) {
    return '$name: $status';
  }

  @override
  String get storageNeverObserved => 'Never';

  @override
  String get storageRetry => 'Retry now';

  @override
  String get storageStatusAvailable => 'Available';

  @override
  String get storageStatusChecking => 'Checking';

  @override
  String get storageStatusUnavailable => 'Unavailable';

  @override
  String get submissionConflictAcknowledge => 'Acknowledge';

  @override
  String get submissionConflictAcknowledgeTooltip =>
      'Mark as reviewed. The entry is kept in the record.';

  @override
  String submissionConflictTheirs(String name, String time, String values) {
    return 'Entered by $name · $time: $values';
  }

  @override
  String submissionConflictTheirsUnknown(String time, String values) {
    return 'Pilot or helper entry · $time: $values';
  }

  @override
  String submissionConflictWhere(String pilot, int round, String group) {
    return '$pilot · Round $round, group $group';
  }

  @override
  String submissionConflictYours(String values) {
    return 'Your score: $values';
  }

  @override
  String get submissionConflictsIntro =>
      'A pilot or helper entered a different score for these flights than yours. Yours stands. Acknowledge each one once you have looked at it; it is kept in the record.';

  @override
  String get submissionConflictsLoadFailed =>
      'The submission conflicts could not be read.';

  @override
  String submissionConflictsTitle(int count) {
    return 'Submission conflicts ($count)';
  }

  @override
  String get syncBack => 'Back';

  @override
  String get syncChecking => 'Checking…';

  @override
  String get syncConflictsLoading => 'Loading…';

  @override
  String get syncConflictsNone => 'None. Nothing is waiting for your decision.';

  @override
  String get syncConflictsToDecide => 'Conflicts to decide';

  @override
  String get syncDecideLater => 'Decide later';

  @override
  String syncDecisionFailed(String problem) {
    return 'Decision sent. The sync that follows failed ($problem), so this screen updates after the next successful sync.';
  }

  @override
  String get syncDecisionSaved => 'Decision saved.';

  @override
  String get syncEdit => 'Edit';

  @override
  String get syncKeepAccepted => 'Keep accepted value';

  @override
  String get syncKeepEdited => 'Keep edited value';

  @override
  String get syncLastSynced => 'Last synced';

  @override
  String get syncLocalOnlyText =>
      'This contest is local only. It has no remote backup and does not sync until it is tied to an account.';

  @override
  String get syncNotSyncedYet => 'Not synced yet';

  @override
  String get syncNow => 'Sync now';

  @override
  String get syncRefusedByService => 'Refused by the service';

  @override
  String get syncRefusedDismiss => 'Dismiss';

  @override
  String get syncRefusedDismissAll => 'Dismiss all';

  @override
  String syncRefusedDismissedAt(String time) {
    return 'Dismissed $time';
  }

  @override
  String syncRefusedDismissedTitle(int count) {
    return 'Dismissed ($count)';
  }

  @override
  String get syncRefusedFinalExplain =>
      'The service will never accept these. They do not count as needing attention.';

  @override
  String get syncRefusedFinalHeading => 'Cannot be fixed';

  @override
  String get syncRefusedFinalRow => 'Refused, cannot be fixed';

  @override
  String get syncRefusedLoading => 'Loading…';

  @override
  String get syncRefusedNone =>
      'None. The service accepted every change it has answered.';

  @override
  String get syncRefusedReplaced => 'Replaced by a later accepted change';

  @override
  String get syncRefusedScorePromotion => 'Mark official';

  @override
  String get syncRefusedTitle => 'Changes the service refused';

  @override
  String syncResolveTitle(String entityType) {
    return 'Resolve $entityType conflict';
  }

  @override
  String get syncReview => 'Review';

  @override
  String syncSemanticsLabel(String status) {
    return 'Sync: $status';
  }

  @override
  String get syncStatusChecking => 'Checking…';

  @override
  String get syncStatusConflicts => 'Sync conflicts';

  @override
  String get syncStatusFailed => 'Sync failed';

  @override
  String get syncStatusLocalOnly => 'Local only';

  @override
  String get syncStatusNotSynced => 'Not synced yet';

  @override
  String get syncStatusPending => 'Changes pending';

  @override
  String get syncStatusRefused => 'Changes refused';

  @override
  String get syncStatusSuccessful => 'Sync successful';

  @override
  String get syncStatusSyncing => 'Syncing…';

  @override
  String get syncSyncing => 'Syncing…';

  @override
  String get syncTitle => 'Sync';

  @override
  String get syncTooltipAction => 'Click to sync now';

  @override
  String syncTooltipAttention(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count changes need your attention',
      one: '1 change needs your attention',
    );
    return '$_temp0';
  }

  @override
  String syncTooltipLastSynced(String time) {
    return 'Last synced $time';
  }

  @override
  String get syncTooltipLocalOnly =>
      'This data is only on this device and is not backed up.';

  @override
  String syncTooltipPending(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count changes waiting to be sent',
      one: '1 change waiting to be sent',
    );
    return '$_temp0';
  }

  @override
  String syncTooltipRefusedFinal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count refused changes cannot be fixed',
      one: '1 refused change cannot be fixed',
    );
    return '$_temp0';
  }

  @override
  String get syncUnrecoverableWarning =>
      'Changes made after the last successful sync cannot be recovered if this installation is lost.';

  @override
  String get syncUseCompeting => 'Use competing change';

  @override
  String get syncWaitingForNewerService => 'Waiting for a newer service';

  @override
  String get syncWaitingToSend => 'Waiting to be sent';

  @override
  String get syncWindowsOnly => 'Syncing is only used in the Windows app.';

  @override
  String get taskChange => 'Change';

  @override
  String taskChangeLabel(int round) {
    return 'Change task for round $round';
  }

  @override
  String get taskChoose => 'Choose task';

  @override
  String taskChooseLabel(int round) {
    return 'Choose task for round $round';
  }

  @override
  String taskEach(String time) {
    return '$time each';
  }

  @override
  String get taskFixed => 'Fixed: this round has scores';

  @override
  String get taskFlyOffWarning =>
      'The F3K rules define Task M for fly-offs. You can still use it.';

  @override
  String get taskForFlyOffs => 'For fly-offs';

  @override
  String taskHideDescription(int round) {
    return 'Hide what round $round flies';
  }

  @override
  String taskLaunches(String launches) {
    return '$launches launches';
  }

  @override
  String taskListAnd(String first, String last) {
    return '$first and $last';
  }

  @override
  String taskListBefore(int round, String task) {
    return 'Before these, round $round flies $task';
  }

  @override
  String get taskListComplete => 'Every round has a task';

  @override
  String get taskListEmptyHint =>
      'Choose a task for each round, or let Suggest tasks fill them at random. Either way, you can change any round afterwards.';

  @override
  String taskListFixedCount(int count) {
    return '$count fixed';
  }

  @override
  String taskListOr(String first, String last) {
    return '$first or $last';
  }

  @override
  String taskListRange(int count, int first, int last) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Tasks for rounds $first to $last',
      one: 'Task for round $first',
    );
    return '$_temp0';
  }

  @override
  String get taskListRangeComplete => 'Every round here has a task';

  @override
  String taskListStatus(int done, int rounds, int missing) {
    return '$done of $rounds rounds have a task · $missing still needed';
  }

  @override
  String taskListTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Tasks · $count rounds',
      one: 'Tasks · 1 round',
    );
    return '$_temp0';
  }

  @override
  String get taskMissing => 'No task yet';

  @override
  String taskMissingError(int round) {
    return 'Choose a task for round $round';
  }

  @override
  String taskPickerIntro(int round) {
    return 'Every group in round $round flies this task. Choosing it doesn’t change who flies with whom.';
  }

  @override
  String taskPickerTitle(int round) {
    return 'Task for round $round';
  }

  @override
  String taskReplaceBody(int count, String rounds) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Rounds $rounds get new random tasks.',
      one: 'Round $rounds gets a new random task.',
    );
    return '$_temp0';
  }

  @override
  String get taskReplaceCancel => 'Keep my tasks';

  @override
  String get taskReplaceConfirm => 'Replace tasks';

  @override
  String taskReplaceKeepsFixed(int count, String rounds) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Rounds $rounds have scores and keep their tasks.',
      one: 'Round $rounds has scores and keeps its task.',
    );
    return '$_temp0';
  }

  @override
  String taskReplaceKeepsFlyOff(int count, String rounds) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Rounds $rounds keep Task M.',
      one: 'Round $rounds keeps Task M.',
    );
    return '$_temp0';
  }

  @override
  String taskReplaceTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Replace $count tasks?',
      one: 'Replace 1 task?',
    );
    return '$_temp0';
  }

  @override
  String taskRound(int round) {
    return 'Round $round';
  }

  @override
  String taskSameAs(int count, String rounds) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Same task as rounds $rounds, next to this one',
      one: 'Same task as round $rounds, next to this one',
    );
    return '$_temp0';
  }

  @override
  String taskShowDescription(int round) {
    return 'Show what round $round flies';
  }

  @override
  String get taskSuggest => 'Suggest tasks';

  @override
  String get taskSuggestAgain => 'Suggest again';

  @override
  String taskSuggested(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tasks suggested. You can change any round.',
      one: '1 task suggested. You can change any round.',
    );
    return '$_temp0';
  }

  @override
  String taskTooFewDifferent(int count, int rounds) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Only $count different tasks in $rounds rounds',
      one: 'Only 1 different task in $rounds rounds',
    );
    return '$_temp0';
  }

  @override
  String get taskTooFewDifferentBody =>
      'The F3K rules ask for at least five different tasks in a preliminary contest. You can still continue, for example for a club contest.';

  @override
  String get taskTooFewRounds => 'Fewer than 5 rounds';

  @override
  String get taskTooFewRoundsBody =>
      'An F3K preliminary contest should have 5 or more rounds. A fly-off can have fewer. You can still continue.';

  @override
  String taskUpTo(String time) {
    return 'up to $time';
  }

  @override
  String get taskUse => 'Use this task';

  @override
  String taskUsedIn(int count, String rounds) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Used in rounds $rounds',
      one: 'Used in round $rounds',
    );
    return '$_temp0';
  }

  @override
  String get taskVariant => 'Variant';

  @override
  String taskWorkingTime(String time) {
    return 'Working time $time';
  }

  @override
  String get teamCaseIgnored => ' · existing team, case ignored';

  @override
  String get teamClearSubtitle => 'Clear the name. The pilot stays unassigned.';

  @override
  String teamCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count participants',
      one: '1 participant',
    );
    return '$_temp0';
  }

  @override
  String teamCreate(String name) {
    return 'Create team “$name”';
  }

  @override
  String get teamNew => 'New team';

  @override
  String get teamUnassigned => 'Unassigned';

  @override
  String get textSizeDefault => 'Default';

  @override
  String get textSizeDescription =>
      'Make text larger on this device. This is saved for your account and is not shared with other devices. Your device\'s own text size setting still applies on top.';

  @override
  String get textSizeExtraLarge => 'Extra large';

  @override
  String get textSizeHeading => 'Text size';

  @override
  String get textSizeLarge => 'Large';

  @override
  String get textSizePreview => 'Sample: Round 3, Group B, Pilot 12';

  @override
  String get textSizeSaveFailed =>
      'The text size could not be saved. It applies until you close the app.';

  @override
  String get themeDark => 'Dark';

  @override
  String get themeLight => 'Light';

  @override
  String get themeSaveFailed =>
      'The theme could not be saved. It applies until you close the app.';

  @override
  String get themeSystem => 'System';

  @override
  String get timeZoneDescription =>
      'Times shown to you in the app, such as when something was last saved or synced, use this time zone. Times pilots see always use the contest\'s own time zone. This follows your account.';

  @override
  String get timeZoneDeviceButton => 'Use this device\'s time zone';

  @override
  String get timeZoneFollowsDevice => 'Following this device.';

  @override
  String get timeZoneHeading => 'Time zone';

  @override
  String get timeZoneSaveFailed =>
      'The time zone could not be saved. It applies until you close the app.';

  @override
  String unsyncedWarningBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count changes have',
      one: '1 change has',
    );
    String _temp1 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'they',
      one: 'it',
    );
    return '$_temp0 not been sent to the service. If you continue, $_temp1 cannot be recovered.';
  }

  @override
  String get unsyncedWarningCancel => 'Cancel';

  @override
  String get unsyncedWarningContinue => 'Continue anyway';

  @override
  String get unsyncedWarningTitle => 'Changes have not synced';

  @override
  String get viewerBackToContests => 'Back to Contests';

  @override
  String get viewerBackToReports => 'Back to Reports';

  @override
  String get viewerBuildingPages => 'Building pages…';

  @override
  String get viewerClearFilters => 'Reset filters';

  @override
  String get viewerCloseReport => 'Close report';

  @override
  String get viewerCopyLink => 'Copy link';

  @override
  String get viewerCrowdedLead => 'Crowded.';

  @override
  String get viewerDataLoadFailedLead =>
      'Couldn’t load the scores for these rounds.';

  @override
  String get viewerDataLoadFailedText =>
      'The sheet still shows the last rounds that loaded.';

  @override
  String get viewerDataUnavailableBody =>
      'They couldn’t be loaded from this device or the server. Your filters are kept.';

  @override
  String get viewerDataUnavailableTitle =>
      'Can’t read the scores for this report';

  @override
  String get viewerDone => 'Done';

  @override
  String get viewerFilterOptions => 'Filter and options';

  @override
  String get viewerFiltersButton => 'Filters';

  @override
  String viewerFiltersSummary(String summary) {
    return 'Filters · $summary';
  }

  @override
  String viewerGenerated(String time) {
    return 'Generated $time';
  }

  @override
  String get viewerHideScreenMarks =>
      'Hide screen-only marks and page-break labels';

  @override
  String get viewerLoadingLabel => 'Loading contest data…';

  @override
  String get viewerNoPages => 'No pages';

  @override
  String get viewerNotFoundBody =>
      'It may have been deleted, or the link points to a contest you no longer have access to. There is nothing to print.';

  @override
  String get viewerNotFoundTitle => 'This contest can’t be found';

  @override
  String get viewerNothingToPrint => 'Nothing to print';

  @override
  String get viewerNothingToShow => 'Nothing to show';

  @override
  String get viewerOfficialDefault =>
      'Every score is official, no reviews are open, and the standings are current. Printed pages carry no stamp.';

  @override
  String get viewerOfficialLead => 'Official.';

  @override
  String get viewerOffline => 'Offline.';

  @override
  String get viewerOfflineLocalOnly => 'Produced from data on this device.';

  @override
  String viewerOfflinePending(int count, String change) {
    return 'Produced from data on this device. $count $change not yet synced.';
  }

  @override
  String get viewerOpenSync => 'Open Sync';

  @override
  String get viewerOrientation => 'Orientation';

  @override
  String viewerOrientationDefault(String orientation) {
    return 'This report’s default is $orientation.';
  }

  @override
  String get viewerOutdatedLead => 'Out of date.';

  @override
  String get viewerOutdatedText =>
      'Scores, the matrix or the configuration changed after this report was produced. The sheet hasn’t changed.';

  @override
  String get viewerOverflowTooltip => 'Page setup and more';

  @override
  String viewerPageBreak(int page) {
    return 'Page break · Page $page';
  }

  @override
  String get viewerPageGroup => 'Page';

  @override
  String viewerPageIndicator(int page, int count) {
    return 'Page $page of $count';
  }

  @override
  String viewerPageOf(int page, int count) {
    return 'Page $page of $count';
  }

  @override
  String get viewerPageSetup => 'Page setup…';

  @override
  String viewerPageWindow(String title, String name) {
    return '$title — $name';
  }

  @override
  String get viewerPagesToPrint => 'Pages to print';

  @override
  String viewerPagesToPrintAll(int count, String word) {
    return 'All $count $word. Type 1 or 2-4 to print only some.';
  }

  @override
  String viewerPagesToPrintHint(int count) {
    return 'All $count';
  }

  @override
  String viewerPagesToPrintSome(int count, int total, String word) {
    return '$count of $total $word will print.';
  }

  @override
  String get viewerPanelSubtitle => 'Changes update the sheet straight away.';

  @override
  String get viewerPanelSummarySeparator => ' · ';

  @override
  String get viewerPaper => 'Paper';

  @override
  String get viewerPdfUnavailableLead =>
      'This browser can’t print or save PDFs.';

  @override
  String get viewerPdfUnavailableText =>
      'Copy the link and open it on a browser that can print.';

  @override
  String get viewerPreliminaryDefault => 'Some scores are not final.';

  @override
  String get viewerPreliminaryLead => 'Preliminary:';

  @override
  String get viewerPrint => 'Print';

  @override
  String get viewerPrintAsShown =>
      'The white pages print exactly as shown. Everything around them is screen only.';

  @override
  String get viewerPrintAsShownCompact => 'White pages print as shown';

  @override
  String get viewerPrintFailedLead => 'Couldn’t print.';

  @override
  String get viewerPrintFailedText =>
      'The system reported a printer error. Your filters and options are unchanged.';

  @override
  String get viewerPrintPreview => 'Print preview';

  @override
  String get viewerPrintPreviewLegend =>
      'Print preview: the white pages are exactly what prints.';

  @override
  String viewerPrintTitle(String title, String name) {
    return '$title – $name';
  }

  @override
  String get viewerPrintingUnavailableLead => 'Printing isn’t available here.';

  @override
  String get viewerPrintingUnavailableText =>
      'Save as PDF, then print or email the file from another device.';

  @override
  String get viewerRefresh => 'Refresh';

  @override
  String get viewerReportPages => 'Report pages';

  @override
  String get viewerReportWord => 'Report';

  @override
  String get viewerResetFilters => 'Reset filters and options';

  @override
  String viewerResultStampSemantics(String text) {
    return '$text result';
  }

  @override
  String get viewerSaveAsPdf => 'Save as PDF';

  @override
  String get viewerSetupPrintingUnavailable => 'Printing unavailable';

  @override
  String viewerSetupSummary(String setup, int count, String word) {
    return '$setup · $count $word';
  }

  @override
  String viewerSheetPageLabel(String reportName, int page, int count) {
    return '$reportName, page $page of $count';
  }

  @override
  String get viewerShortcutPrint => 'Ctrl+P';

  @override
  String get viewerStampNotFinal => 'Not final · scores incomplete';

  @override
  String get viewerStatusOfficial => 'OFFICIAL';

  @override
  String get viewerStatusPreliminary => 'PRELIMINARY';

  @override
  String get viewerTryAgain => 'Try again';

  @override
  String get viewerUnavailableBody =>
      'The scores for this report couldn’t be loaded from this device or the server. Your filters are kept.';

  @override
  String get viewerUnavailableTitle => 'Can’t read the contest data';

  @override
  String get viewerUnknownReportBody =>
      'The link doesn’t match one of the contest’s reports. There is nothing to print.';

  @override
  String get viewerUnknownReportTitle => 'This report doesn’t exist';

  @override
  String get viewerZoom => 'Zoom';

  @override
  String viewerZoomFitPrefix(String percent) {
    return 'Fit · $percent';
  }

  @override
  String get viewerZoomFitSwitchTo => 'Zoom: fit width. Switch to 100 percent.';

  @override
  String viewerZoomFixedSwitchTo(String percent) {
    return 'Zoom $percent. Switch to fit width.';
  }

  @override
  String get viewerZoomIn => 'Zoom in';

  @override
  String get viewerZoomOut => 'Zoom out';

  @override
  String get welcomeNoticeAcknowledge =>
      'I understand that there is no warranty and that the developers are not responsible for contest issues.';

  @override
  String get welcomeNoticeContinue => 'Get started';

  @override
  String get welcomeNoticeDisclaimer =>
      'RC Soar Score is provided as is, without warranty of any kind. The developers cannot be held responsible for any issues with a contest, including lost data or incorrect scores.';

  @override
  String get welcomeNoticeIntro =>
      'Thank you for trying RC Soar Score. The application is still very new, and your feedback is appreciated: please let us know what works well and what does not.';

  @override
  String get welcomeNoticeTitle => 'Welcome to RC Soar Score';

  @override
  String windowTitleContest(String app, String contest) {
    return '$app: $contest';
  }

  @override
  String get wizardAddParticipant => 'Add participant';

  @override
  String get wizardAddParticipantTitle => 'Add participant';

  @override
  String get wizardAddScoringPilots => 'add at least 2 scoring pilots.';

  @override
  String wizardAddedAsPilot(String name) {
    return '$name is added as Pilot.';
  }

  @override
  String wizardAddedAsPilotShort(String name) {
    return '$name added as Pilot.';
  }

  @override
  String get wizardAfterCreate => 'After you create';

  @override
  String get wizardAfterCreateDraw =>
      'Create contest and draw matrix also draws the flight matrix, then opens the workspace.';

  @override
  String get wizardAfterCreatePage =>
      'Create contest opens the contest configuration page.';

  @override
  String get wizardAfterCreatePrivate =>
      'It stays unpublished and private until you publish it.';

  @override
  String wizardAfterCreateReview(String discipline) {
    return 'Review $discipline discipline overrides and the remaining settings there.';
  }

  @override
  String get wizardAllPilots => 'All pilots';

  @override
  String get wizardAllowed => 'Allowed';

  @override
  String wizardAlreadyInContest(String name) {
    return '$name is already in the contest.';
  }

  @override
  String wizardAndMore(int count) {
    return ' and $count more';
  }

  @override
  String get wizardAvoided => 'Avoided';

  @override
  String get wizardBack => 'Back';

  @override
  String get wizardBackToBack => 'Allow back-to-back flights';

  @override
  String get wizardBackToBackDesc =>
      'A pilot may fly the last group of one round and the first group of the next.';

  @override
  String get wizardBackToBackFairness => 'Draw fairness decreases';

  @override
  String get wizardBackToBackFairnessBody =>
      'Keeping pilots out of consecutive flights limits how the draw can mix pilots, so some match-ups repeat more often.';

  @override
  String get wizardBackToBackTooSmall =>
      'This contest is too small for the constraint';

  @override
  String wizardBackToBackTooSmallBody(int groups, String plural) {
    return 'With $groups group$plural, a pilot in the last group of one round would also fly in the first group of the next. Use at least 3 groups or allow back-to-back flights.';
  }

  @override
  String get wizardBulkClear => 'Clear selection';

  @override
  String get wizardBulkEditLabel => 'Bulk edit selected participants';

  @override
  String get wizardBulkRemove => 'Remove';

  @override
  String get wizardBulkSetClass => 'Set class';

  @override
  String wizardBulkSetClassTitle(int count) {
    return 'Set class for $count';
  }

  @override
  String get wizardBulkSetRole => 'Set role';

  @override
  String wizardBulkSetRoleTitle(int count) {
    return 'Set role for $count';
  }

  @override
  String get wizardBulkSetTeam => 'Set team';

  @override
  String wizardBulkSetTeamTitle(int count) {
    return 'Set team for $count';
  }

  @override
  String get wizardCancel => 'Cancel';

  @override
  String wizardCannotCreate(String reason) {
    return 'Can’t create yet: $reason';
  }

  @override
  String wizardChangeDisciplineBody(String current, String target) {
    return 'Some values set for $current don’t apply to $target and will be cleared:';
  }

  @override
  String wizardChangeDisciplineCancel(String discipline) {
    return 'Keep $discipline';
  }

  @override
  String get wizardChangeDisciplineConfirm => 'Change and clear';

  @override
  String get wizardChangeDisciplineFootnote =>
      'Details, participants and draw options stay as they are.';

  @override
  String get wizardChangeDisciplineFootnoteDraw =>
      'Details, participants and the other draw options stay as they are.';

  @override
  String get wizardChangeDisciplineGroupScore =>
      'Group-score mode and precision, reset to the new defaults';

  @override
  String wizardChangeDisciplineLanding(String discipline) {
    return '$discipline landing-bonus table';
  }

  @override
  String wizardChangeDisciplineLanes(String discipline) {
    return 'Random lanes: $discipline is flown without launch lanes';
  }

  @override
  String wizardChangeDisciplineRules(String discipline, String rules) {
    return '$discipline-specific rules ($rules)';
  }

  @override
  String wizardChangeDisciplineSeeded(String discipline) {
    return 'Seeded draw: $discipline always draws Man on Man';
  }

  @override
  String wizardChangeDisciplineTasks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'The tasks you chose for $count rounds',
      one: 'The task you chose for 1 round',
    );
    return '$_temp0';
  }

  @override
  String wizardChangeDisciplineTasksStep(String discipline) {
    return 'The Tasks step, which $discipline doesn’t have';
  }

  @override
  String wizardChangeDisciplineTitle(String discipline) {
    return 'Change discipline to $discipline?';
  }

  @override
  String wizardChangedFrom(String value) {
    return 'Changed from $value';
  }

  @override
  String get wizardChooseEndDate => 'Choose the end date';

  @override
  String get wizardChoosePilots => 'Choose pilots';

  @override
  String wizardChoosePilotsBody(int selected, int total) {
    return 'Each pilot is copied with their class. $selected of $total selected.';
  }

  @override
  String get wizardChoosePilotsTitle => 'Choose pilots to copy';

  @override
  String get wizardChooseStartDate => 'Choose the start date';

  @override
  String get wizardCityLabel => 'City';

  @override
  String wizardClassSet(String value, int count) {
    return 'Class set to $value for $count participants.';
  }

  @override
  String get wizardClasses => 'Classes';

  @override
  String get wizardColumnClass => 'Class';

  @override
  String get wizardColumnEmail => 'Email';

  @override
  String get wizardColumnModels => 'Models';

  @override
  String get wizardColumnName => 'Name';

  @override
  String get wizardColumnOptional => 'optional';

  @override
  String get wizardColumnPilotNo => 'Pilot no.';

  @override
  String get wizardColumnProvisional => 'provisional';

  @override
  String get wizardColumnRequired => 'required';

  @override
  String get wizardColumnRole => 'Role';

  @override
  String get wizardColumnTeam => 'Team';

  @override
  String get wizardColumnsPreview => 'Columns in the Participants step';

  @override
  String get wizardConstraints => 'Constraints';

  @override
  String get wizardContestDetails => 'Contest details';

  @override
  String get wizardContestNameLabel => 'Contest name *';

  @override
  String get wizardContestParticipantsLabel => 'Contest participants';

  @override
  String get wizardContestsLoadFailed => 'Contests could not be loaded.';

  @override
  String get wizardContinueDraft => 'Continue your draft?';

  @override
  String wizardContinueDraftBody(String when) {
    return 'You started a contest that isn’t created yet$when. Continue it, or start fresh and delete it.';
  }

  @override
  String get wizardContinueDraftButton => 'Continue draft';

  @override
  String wizardCopyAllPilots(int count) {
    return 'All $count';
  }

  @override
  String get wizardCopyCopiesLabel => 'Copies';

  @override
  String get wizardCopyFromContest => 'Copy from an existing contest';

  @override
  String get wizardCopyModeAllPilots => 'Configuration + all pilots';

  @override
  String get wizardCopyModeAllPilotsDesc =>
      'Every pilot in the source contest, with their class.';

  @override
  String get wizardCopyModeConfiguration => 'Configuration only';

  @override
  String get wizardCopyModeConfigurationDesc =>
      'Discipline, options, scoring and draw settings.';

  @override
  String get wizardCopyModeLabel => 'Copy mode';

  @override
  String get wizardCopyModeNone => 'Don’t copy';

  @override
  String get wizardCopyModeNoneDesc =>
      'Start with a blank configuration and no pilots.';

  @override
  String get wizardCopyModeSelectedPilots => 'Configuration + selected pilots';

  @override
  String get wizardCopyModeSelectedPilotsDesc =>
      'Pick some pilots, with their class, for example for a fly-off.';

  @override
  String get wizardCopyNeverBrings =>
      'Copying never brings scores, the flight matrix, publication history, invitations or audit history.';

  @override
  String get wizardCopyNone => 'None';

  @override
  String get wizardCopyNotCopied => 'Not copied';

  @override
  String get wizardCopyNotCopiedValue =>
      'Teams, models, non-flying participants, scores, matrix, publication history, invitations, audit history';

  @override
  String get wizardCopyPerPilot => 'Per pilot';

  @override
  String get wizardCopyPerPilotValue => 'Participation and class';

  @override
  String get wizardCopyPilotsLabel => 'Pilots';

  @override
  String get wizardCopySourceLabel => 'Source';

  @override
  String get wizardCopySourceSection => 'Copy source';

  @override
  String get wizardCopySummaryLabel => 'Copy summary';

  @override
  String get wizardCopySummaryTitle => 'COPY SUMMARY';

  @override
  String get wizardCountryLabel => 'Country';

  @override
  String get wizardCreateContest => 'Create contest';

  @override
  String get wizardCreateContestAndDraw => 'Create contest and draw matrix';

  @override
  String get wizardCreatedAnnouncement => 'Contest created.';

  @override
  String get wizardCreatedUnpublished => 'Created unpublished and private';

  @override
  String get wizardCreatedUnpublishedBody =>
      'Nobody outside the contest team can see it. You publish it later from the contest configuration page.';

  @override
  String get wizardCreating => 'Creating contest…';

  @override
  String get wizardCreatingAnnouncement => 'Creating contest.';

  @override
  String get wizardCreatingContest =>
      'The contest is being created. Wait for it to finish.';

  @override
  String get wizardDateHint => 'MMM D, YYYY';

  @override
  String get wizardDates => 'Dates';

  @override
  String get wizardDetails => 'Details';

  @override
  String get wizardDetailsFieldContestName => 'Contest name';

  @override
  String get wizardDetailsFieldEndDate => 'End date';

  @override
  String get wizardDetailsFieldStartDate => 'Start date';

  @override
  String get wizardDetailsFieldVenue => 'Venue / host';

  @override
  String get wizardDiscardDraft => 'Discard your draft?';

  @override
  String wizardDiscardDraftBody(String when) {
    return 'A draft saved$when can’t be opened by this version of the app. Discard it to start a new contest.';
  }

  @override
  String get wizardDiscardDraftButton => 'Discard draft';

  @override
  String wizardDisciplineChanged(String discipline) {
    return 'Discipline changed to $discipline. Incompatible values were cleared.';
  }

  @override
  String get wizardDisciplineDefault => 'default';

  @override
  String get wizardDisciplineNote =>
      'These are starting defaults. You can override task times, landing bonuses and rules after the contest is created, on the contest configuration page.';

  @override
  String get wizardDisciplineSection => 'Discipline';

  @override
  String get wizardDisciplineUnsupported => 'Not supported yet';

  @override
  String get wizardDraftExplanation =>
      'One draft at a time. It is kept on this device and isn’t listed with contests.';

  @override
  String get wizardDraftKeptNote =>
      'Configuration in process is kept until the app is closed or the contest is created.';

  @override
  String get wizardDraftNotDeleted =>
      'Contest created, but its saved draft couldn’t be deleted. You may be offered it again; choose Start fresh.';

  @override
  String get wizardDraftNotSaved => 'Draft not saved';

  @override
  String get wizardDraftNotSavedBody =>
      'Your last changes weren’t saved. Everything you entered is still on screen.';

  @override
  String get wizardDraftSaved => 'Draft saved.';

  @override
  String wizardDraftSavedAt(String time) {
    return 'Draft saved $time';
  }

  @override
  String wizardDraftSavedDot(String time) {
    return 'Draft saved · $time';
  }

  @override
  String get wizardDrawMode => 'Draw mode';

  @override
  String wizardDrawModeFixed(String discipline) {
    return '$discipline always draws Man on Man.';
  }

  @override
  String get wizardDrawModeManOnMan => 'Man on Man';

  @override
  String get wizardDrawModeManOnManDesc =>
      'Random groups each round, mixed so pilots meet as many others as possible.';

  @override
  String get wizardDrawModeSeeded => 'Seeded Man on Man';

  @override
  String get wizardDrawModeSeededDesc =>
      'After the seeded rounds, pilots with similar scores fly together.';

  @override
  String wizardDrawModeUnavailable(String reason) {
    return 'Unavailable while team protection is on. $reason Turn off team protection to choose it.';
  }

  @override
  String get wizardDrawModeWhyExclusive =>
      'Seeded draws place pilots by ranking, so they can’t also keep teammates in separate groups.';

  @override
  String get wizardDropAfterRound => 'Drop after round';

  @override
  String get wizardDropAfterRoundDesc =>
      'Once this many rounds are complete, each pilot’s worst round is left out.';

  @override
  String get wizardDropDisabled => 'Disabled';

  @override
  String get wizardDropOne => 'One dropped';

  @override
  String get wizardDropTwo => 'Two dropped';

  @override
  String get wizardDroppedRoundsDesc =>
      'Worst rounds left out of each pilot’s total.';

  @override
  String get wizardDroppedRoundsLabel => 'Dropped rounds';

  @override
  String get wizardDroppedRoundsNeedFixing => 'Dropped rounds need fixing';

  @override
  String get wizardEdit => 'Edit';

  @override
  String get wizardEnabledOptions => 'Enabled options';

  @override
  String get wizardEndDateHelp => 'End date';

  @override
  String get wizardEndDateLabel => 'End date *';

  @override
  String get wizardF3kRuleGroups => 'At least 5 pilots in a group';

  @override
  String get wizardF3kRuleTasks =>
      '14 tasks to choose from, A to N; one for each round';

  @override
  String get wizardF3kRuleTimes =>
      'Times are recorded to 0.1 s and never rounded up';

  @override
  String get wizardF3kTask =>
      'Hand-launched gliders. Each round flies a different task, such as last flight or five longest flights.';

  @override
  String get wizardF3kTime =>
      '10:00 Working time in most tasks · 1 decimal place';

  @override
  String wizardFewPilotsBanner(int count) {
    return 'Only $count scoring pilots';
  }

  @override
  String get wizardFewPilotsBannerBody =>
      'You can continue. With fewer than 3 pilots, use 1 group per round.';

  @override
  String get wizardFewer => 'Fewer';

  @override
  String wizardFieldsNeedAttention(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fields need attention before you continue',
      one: '1 field needs attention before you continue',
    );
    return '$_temp0';
  }

  @override
  String wizardFieldsNeedAttentionSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fields need attention',
      one: '1 field needs attention',
    );
    return '$_temp0';
  }

  @override
  String get wizardFirstDropLabel => 'First drop after round';

  @override
  String get wizardFromSource => 'From source';

  @override
  String wizardGoToStep(String title) {
    return 'Go to $title';
  }

  @override
  String get wizardGroupScoreLabel => 'Group score';

  @override
  String get wizardGroupScoreNormalized => 'Normalized';

  @override
  String get wizardGroupScoreNormalizedDesc =>
      'Normalized: flight points plus landing bonus, normalized to 1000 in each group.';

  @override
  String get wizardGroupScoreRaw => 'Raw';

  @override
  String get wizardGroupScoreRawDesc =>
      'Raw: flight points plus landing bonus, not normalized.';

  @override
  String get wizardGroupScoreTime => 'Time';

  @override
  String get wizardGroupScoreTimeDesc =>
      'Time: flight time is normalized to 1000 in each group, then the landing bonus is added.';

  @override
  String wizardGroupScoreTraditional(String discipline) {
    return 'No longer a traditional $discipline contest';
  }

  @override
  String wizardGroupScoreTraditionalBody(String discipline, String mode) {
    return '$discipline uses $mode group scoring by default.';
  }

  @override
  String get wizardGroupSettingsBlocked => 'Group settings are blocked';

  @override
  String get wizardGroupsAndRounds => 'Groups and rounds';

  @override
  String get wizardGroupsPerRound => 'Groups per round';

  @override
  String wizardGroupsRange(int min, int max, int scoring) {
    return 'Between $min and $max for $scoring scoring pilots.';
  }

  @override
  String get wizardIfOn => 'If on: ';

  @override
  String get wizardInParticipants => 'In Participants: ';

  @override
  String get wizardIntroDetailsCopySource =>
      'Name the contest and say where it’s held. You can also start from an earlier contest.';

  @override
  String get wizardIntroDiscipline =>
      'Choose one discipline. It sets the default task, landing bonus and scoring rules.';

  @override
  String get wizardIntroDrawOptions =>
      'Set how pilots are grouped. You draw the matrix after the contest is created.';

  @override
  String get wizardIntroParticipantOptions =>
      'Turn on only what this contest needs. Each option adds columns to the Participants step.';

  @override
  String get wizardIntroParticipants =>
      'Add pilots and helpers. Every scoring pilot needs the columns marked with *.';

  @override
  String get wizardIntroScoringPublication =>
      'Review the defaults for this discipline and change anything this contest does differently.';

  @override
  String get wizardIntroSummaryCreate =>
      'Check each section, then create the contest.';

  @override
  String get wizardIntroTasks =>
      'Choose what each round flies. Every group in a round flies the same task. The task never changes who flies with whom.';

  @override
  String get wizardKeepEditing => 'Keep editing';

  @override
  String get wizardKeepTeams => 'Keep teams';

  @override
  String get wizardKeyboardHelp =>
      'Tab moves between cells · Enter confirms and moves down · Space selects a row · Esc closes a menu';

  @override
  String get wizardLanding => 'Landing';

  @override
  String get wizardLandingLabel => 'Landing';

  @override
  String get wizardLaneMode => 'Lane mode';

  @override
  String get wizardLaneModeDesc =>
      'Whether pilots get a launch lane within their group.';

  @override
  String wizardLaneModeFixed(String discipline) {
    return '$discipline is flown without launch lanes.';
  }

  @override
  String get wizardLaneNone => 'None';

  @override
  String get wizardLaneRandom => 'Random';

  @override
  String get wizardLanes => 'Lanes';

  @override
  String get wizardLeave => 'Leave';

  @override
  String get wizardLeaveBody =>
      'Your draft is kept on this device. You can finish it later from Contests.';

  @override
  String get wizardLeaveErrors =>
      'Fields with errors on this step need fixing before the contest can be created.';

  @override
  String get wizardLeaveSaveFailed =>
      'Your latest changes couldn’t be saved and will be lost.';

  @override
  String get wizardLeaveTitle => 'Leave new contest?';

  @override
  String get wizardLeftMessage => 'Left the wizard. Your draft is kept.';

  @override
  String get wizardLoadingSource => 'Loading configuration and pilot list…';

  @override
  String get wizardLocation => 'Location';

  @override
  String get wizardMatrixNotDrawn => 'The matrix isn’t drawn here';

  @override
  String get wizardMatrixNotDrawnBody =>
      'After creating the contest, draw the matrix from contest configuration. It will use these settings.';

  @override
  String get wizardMinPilotsBanner => 'Add at least 2 scoring pilots';

  @override
  String get wizardMinPilotsBannerBody =>
      'A contest needs 2 or more scoring pilots. Non-flying roles don’t count.';

  @override
  String wizardMinimumGroups(int min, int team) {
    return 'Minimum $min: team protection keeps the $team pilots of your largest team in separate groups.';
  }

  @override
  String get wizardModels => 'Models';

  @override
  String wizardModelsEntered(int count) {
    return '$count entered; pilots without one are fine';
  }

  @override
  String wizardModelsEnteredSimple(int count) {
    return '$count entered';
  }

  @override
  String get wizardMore => 'More';

  @override
  String get wizardName => 'Name';

  @override
  String get wizardNeedsAtLeast2 => 'Needs at least 2 scoring pilots';

  @override
  String wizardNeedsAttention(String title) {
    return '$title needs attention.';
  }

  @override
  String wizardNeedsFixing(int count) {
    return 'Needs fixing ($count)';
  }

  @override
  String wizardNeedsFixingFilter(int count) {
    return 'Needs fixing ($count)';
  }

  @override
  String get wizardNewContest => 'New contest';

  @override
  String wizardNext(String title) {
    return 'Next: $title';
  }

  @override
  String get wizardNoContests => 'There are no contests to copy yet.';

  @override
  String get wizardNoLaneAssignment => 'No lane assignment';

  @override
  String wizardNoMatch(String query) {
    return 'No one in this contest matches “$query”.';
  }

  @override
  String get wizardNoParticipants => 'No participants yet';

  @override
  String get wizardNoParticipantsBody =>
      'Find people by name or email above, or add someone new. The contest needs at least 2 scoring pilots.';

  @override
  String get wizardNoParticipantsHelp =>
      'Find people by name or email above, or add someone new. The contest needs at least 2 scoring pilots.';

  @override
  String get wizardNoPilotsChosen => 'No pilots chosen yet';

  @override
  String get wizardNonFlying => 'Non-flying';

  @override
  String wizardNonFlyingCount(int count) {
    return '$count non-flying';
  }

  @override
  String get wizardNoneAssigned => 'None assigned yet';

  @override
  String get wizardNotCopying => 'Not copying';

  @override
  String get wizardNotCreated => 'The contest wasn’t created';

  @override
  String wizardNotCreatedBody(String error) {
    return '$error Everything you entered is kept in the draft.';
  }

  @override
  String get wizardOff => 'Off';

  @override
  String wizardOfflineNote(String local) {
    return 'You’re offline. Public contests can be searched when you’re back online. $local are still available.';
  }

  @override
  String get wizardOn => 'On';

  @override
  String get wizardOnThisDevice => 'On this device';

  @override
  String get wizardOptionClassesDesc =>
      'Score pilots in classes such as Open or Sportsman.';

  @override
  String get wizardOptionClassesEffect =>
      'Adds a required Class column for every scoring pilot.';

  @override
  String get wizardOptionClassesTitle => 'Classes';

  @override
  String get wizardOptionModelsDesc => 'Record the models each pilot flies.';

  @override
  String get wizardOptionModelsEffect =>
      'Adds a Models column for scoring pilots.';

  @override
  String get wizardOptionModelsNote =>
      'Add models any time. A pilot without a model never holds up the contest.';

  @override
  String get wizardOptionModelsTitle => 'Pilot models';

  @override
  String get wizardOptionPilotNumbersDesc =>
      'Give each pilot a number for this contest.';

  @override
  String get wizardOptionPilotNumbersEffect =>
      'Adds a Pilot no. column. Numbers are assigned at the first draw.';

  @override
  String get wizardOptionPilotNumbersNote =>
      'Any number shown before the first draw is labelled provisional.';

  @override
  String get wizardOptionPilotNumbersTitle => 'Contest pilot numbers';

  @override
  String get wizardOptionRolesDesc =>
      'Include non-flying people such as timers and the CD.';

  @override
  String get wizardOptionRolesEffect =>
      'Adds a Role column. New people start as Pilot. Non-flying roles get no score rows.';

  @override
  String get wizardOptionRolesTitle => 'Contest roles';

  @override
  String get wizardOptionTeamsDesc =>
      'Group pilots into teams for a team score.';

  @override
  String get wizardOptionTeamsEffect =>
      'Adds a Team column. Type a name to create a team. Pilots with no team are unassigned. Team protection becomes available in Draw options.';

  @override
  String get wizardOptionTeamsTitle => 'Teams';

  @override
  String get wizardOptional => 'Optional';

  @override
  String get wizardParticipantsLabel => 'Contest participants';

  @override
  String wizardParticipantsNeedFixing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count participants need fixing.',
      one: '1 participant needs fixing.',
    );
    return '$_temp0';
  }

  @override
  String wizardParticipantsNeedFixingBanner(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count participants need fixing before you continue',
      one: '1 participant needs fixing before you continue',
    );
    return '$_temp0';
  }

  @override
  String get wizardParticipantsPublication => 'Participants and publication';

  @override
  String wizardParticipantsRemoved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count participants removed from this contest.',
      one: '1 participant removed from this contest.',
    );
    return '$_temp0';
  }

  @override
  String get wizardParticipantsSection => 'Participants';

  @override
  String get wizardParticipantsStepLabel => 'Participant options';

  @override
  String get wizardPeople => 'People';

  @override
  String wizardPeopleCount(int count) {
    return '$count people';
  }

  @override
  String get wizardPilots => 'Pilots';

  @override
  String wizardPilotsCount(int count) {
    return '$count pilots';
  }

  @override
  String wizardPilotsCountShort(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pilots',
      one: '1 pilot',
    );
    return '$_temp0';
  }

  @override
  String get wizardPilotsPerGroup => 'Pilots per group';

  @override
  String wizardPilotsPerGroupBlocked(int groups, int max) {
    return 'with $groups groups some would have fewer than 2 scoring pilots. Use $max or fewer.';
  }

  @override
  String wizardPilotsPerGroupCount(
    int scoring,
    int groups,
    String plural,
    int min,
    int max,
  ) {
    return '$scoring scoring pilots in $groups group$plural · smallest group $min, largest $max';
  }

  @override
  String wizardPilotsPerGroupCountNoGroups(int scoring) {
    return '$scoring scoring pilots';
  }

  @override
  String get wizardPilotsPerGroupEnter1 => 'enter at least 1 group.';

  @override
  String get wizardPilotsPerGroupOk =>
      'every group has at least 2 scoring pilots.';

  @override
  String wizardPilotsPerGroupProtection(int min, int team) {
    return 'team protection needs at least $min groups. Your largest team has $team scoring pilots.';
  }

  @override
  String get wizardPilotsPerGroupProtectionOff =>
      'Team protection is off, so teammates can share a group.';

  @override
  String get wizardPilotsPerGroupTitle =>
      'PILOTS PER GROUP · UPDATES AS YOU EDIT';

  @override
  String wizardPilotsSelected(int chosen, int total) {
    return '$chosen of $total pilots selected';
  }

  @override
  String get wizardPlatformDefault => 'Platform default';

  @override
  String get wizardPrecisionDesc =>
      'Digits shown and stored after the decimal point.';

  @override
  String wizardPrecisionExample(String result) {
    return 'Example: 987.4567 → $result';
  }

  @override
  String get wizardPrecisionLabel => 'Total score decimal precision';

  @override
  String get wizardProtectionImpossible =>
      'Team protection can’t work with these teams';

  @override
  String wizardProtectionImpossibleBody(int team, int pilots, int max) {
    String _temp0 = intl.Intl.pluralLogic(
      max,
      locale: localeName,
      other: '$max groups',
      one: '1 group',
    );
    return 'Your largest team has $team scoring pilots, so it needs $team groups. $pilots scoring pilots fill at most $_temp0 of 2 or more. Turn team protection off, change the teams or add pilots.';
  }

  @override
  String get wizardPublic => 'Public';

  @override
  String get wizardPublicNeedsConnection => 'Public (needs connection)';

  @override
  String wizardPublicUnavailable(String local) {
    return 'Searching public contests isn’t available yet. Copy from $local for now.';
  }

  @override
  String get wizardPublicUpdateAutomatic => 'Automatic';

  @override
  String get wizardPublicUpdateAutomaticDesc =>
      'Public results update as scores are entered.';

  @override
  String get wizardPublicUpdateDesc =>
      'When public results refresh once the contest is published.';

  @override
  String get wizardPublicUpdateLabel => 'Public update policy';

  @override
  String get wizardPublicUpdateManual => 'Manual';

  @override
  String get wizardPublicUpdateManualDesc =>
      'Public results update only when you publish.';

  @override
  String get wizardPublicUpdateRoundCompletion => 'On round completion';

  @override
  String get wizardPublicUpdateRoundCompletionDesc =>
      'Public results update when a round is complete.';

  @override
  String get wizardRegionLabel => 'State / province';

  @override
  String get wizardRemoveSource => 'Remove source';

  @override
  String get wizardRequired => '* Required';

  @override
  String get wizardResetToDefault => 'Reset to default';

  @override
  String get wizardRetry => 'Retry';

  @override
  String get wizardRetrySave => 'Retry save';

  @override
  String get wizardReviewRequestsDesc =>
      'Let pilots ask the contest director to review a score.';

  @override
  String get wizardReviewRequestsLabel => 'Score-review requests';

  @override
  String wizardRoleSet(String value, int count) {
    return 'Role set to $value for $count participants.';
  }

  @override
  String get wizardRoundingDesc =>
      'What happens to digits beyond the chosen precision.';

  @override
  String get wizardRoundingLabel => 'Rounding';

  @override
  String get wizardRoundingRound => 'Round';

  @override
  String get wizardRoundingTruncate => 'Truncate';

  @override
  String get wizardRounds => 'Rounds';

  @override
  String get wizardRoundsAppendNote =>
      'Rounds can be appended after the contest starts.';

  @override
  String get wizardRoundsGroups => 'Rounds and groups';

  @override
  String get wizardRoundsTasksNote =>
      'Each round gets a task in the next step.';

  @override
  String wizardRowsSelected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count selected',
      one: '1 selected',
    );
    return '$_temp0';
  }

  @override
  String get wizardScoringCard => 'Scoring';

  @override
  String get wizardScoringPilots => 'Scoring pilots';

  @override
  String wizardScoringPilotsCount(int count) {
    return '$count scoring pilots';
  }

  @override
  String get wizardSecondDropAfterRound => 'Second drop after round';

  @override
  String get wizardSecondDropDesc =>
      'Once this many rounds are complete, the second worst round is also left out. Must be later than the first.';

  @override
  String get wizardSecondDropLater =>
      'The second drop has to come later than the first.';

  @override
  String get wizardSeededRounds => 'Seeded rounds';

  @override
  String get wizardSeededRoundsAtLeast1 => 'At least 1 seeded round';

  @override
  String get wizardSeededRoundsDesc =>
      'Man-on-man rounds flown before seeding starts. Minimum 1.';

  @override
  String get wizardSeededUnavailableNote =>
      'Unavailable with Seeded Man on Man';

  @override
  String get wizardSeededUnavailableNote2 =>
      'Seeded Man on Man is now unavailable';

  @override
  String get wizardSeededUnavailableNote2Body =>
      'The two can’t be combined. Turn this off if you want a seeded draw.';

  @override
  String wizardSeededUnavailableNoteBody(String reason) {
    return '$reason Choose Man on Man to use team protection.';
  }

  @override
  String get wizardSelected => 'Selected';

  @override
  String wizardShowing(int shown, int total, String query) {
    return 'Showing $shown of $total matching “$query”';
  }

  @override
  String wizardShowingMatching(int shown, int total, String query) {
    return 'Showing $shown of $total matching “$query”';
  }

  @override
  String wizardSmallGroups(int count, int size) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count groups have fewer than $size pilots',
      one: '1 group has fewer than $size pilots',
    );
    return '$_temp0';
  }

  @override
  String wizardSmallGroupsPilots(String discipline, int size, int pilots) {
    return 'The $discipline rules ask for at least $size in a group, and this contest has $pilots scoring pilots. You can still continue.';
  }

  @override
  String wizardSmallGroupsProtection(int minimum, String discipline, int size) {
    return 'Team protection is the cause: it needs at least $minimum groups. The $discipline rules ask for at least $size pilots in a group. You can still continue, or turn team protection off.';
  }

  @override
  String wizardSmallGroupsTooMany(String discipline, int size, int groups) {
    String _temp0 = intl.Intl.pluralLogic(
      groups,
      locale: localeName,
      other: 'With $groups groups',
      one: 'With 1 group',
    );
    return 'The $discipline rules ask for at least $size in a group. $_temp0, every group has enough. You can still continue.';
  }

  @override
  String get wizardSourceContest => 'Source contest';

  @override
  String wizardSourceFailed(String name) {
    return 'Couldn’t load “$name”';
  }

  @override
  String get wizardSourceFailedBody =>
      'The contest didn’t load. Retry, or remove the source and continue without copying.';

  @override
  String get wizardSourceRemoved =>
      'Source removed. You can continue without copying.';

  @override
  String get wizardStartDateHelp => 'Start date';

  @override
  String get wizardStartDateLabel => 'Start date *';

  @override
  String get wizardStartFresh => 'Start fresh';

  @override
  String get wizardStepComplete => 'Complete';

  @override
  String get wizardStepCurrent => 'Current step';

  @override
  String get wizardStepCurrentNeedsAttention => 'Current · needs attention';

  @override
  String get wizardStepDetailsCopySource => 'Details & copy source';

  @override
  String get wizardStepDiscipline => 'Discipline';

  @override
  String get wizardStepDrawOptions => 'Draw options';

  @override
  String wizardStepHeader(int step, int total) {
    return 'STEP $step OF $total';
  }

  @override
  String get wizardStepListLabel => 'Wizard steps';

  @override
  String get wizardStepNeedsAttention => 'Needs attention';

  @override
  String get wizardStepNotStarted => 'Not started';

  @override
  String wizardStepOf(int step, int total, String title) {
    return 'Step $step of $total, $title.';
  }

  @override
  String get wizardStepParticipantOptions => 'Participant options';

  @override
  String get wizardStepParticipants => 'Participants';

  @override
  String get wizardStepScoringPublication => 'Scoring & publication';

  @override
  String get wizardStepSummaryCreate => 'Summary & create';

  @override
  String get wizardStepTasks => 'Tasks';

  @override
  String get wizardStepVisited => 'Visited';

  @override
  String wizardStepsComplete(int complete, int total) {
    return '$complete of $total steps complete';
  }

  @override
  String get wizardTask => 'Task';

  @override
  String wizardTasksAdded(int count, String rounds) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Rounds $rounds need a task',
      one: 'Round $rounds needs a task',
    );
    return '$_temp0';
  }

  @override
  String get wizardTasksAddedBody =>
      'You raised the number of rounds in Draw options.';

  @override
  String get wizardTasksClear => 'Clear all tasks';

  @override
  String get wizardTasksCleared => 'All tasks cleared.';

  @override
  String wizardTasksCopied(String contest) {
    return 'Tasks copied from $contest';
  }

  @override
  String get wizardTasksCopiedBody =>
      'Check that they suit this contest. For a fly-off you may want different ones.';

  @override
  String get wizardTasksNeedRounds =>
      'Enter a valid number of rounds in Draw options first.';

  @override
  String wizardTasksRestored(int count, String rounds) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Your tasks for rounds $rounds are back',
      one: 'Your task for round $rounds is back',
    );
    return '$_temp0';
  }

  @override
  String get wizardTasksStepAdded => 'Adds a Tasks step after Draw options';

  @override
  String get wizardTasksUndo => 'Undo';

  @override
  String wizardTeamCount(String count) {
    return '$count count for team score';
  }

  @override
  String get wizardTeamPilotCountHelper =>
      'Best N pilots per team make the team score.';

  @override
  String get wizardTeamPilotCountLabel => 'Pilots counted for team score *';

  @override
  String get wizardTeamProtection => 'Team protection';

  @override
  String get wizardTeamProtectionAvailable =>
      'Team protection is now available in Draw options. It keeps teammates out of the same group.';

  @override
  String wizardTeamProtectionDesc(int count) {
    return 'Keeps teammates out of the same group. Needs at least as many groups as your largest team has pilots ($count).';
  }

  @override
  String get wizardTeamProtectionDescOff =>
      'Keeps teammates out of the same group.';

  @override
  String wizardTeamSet(int count) {
    return 'Team set for $count participants.';
  }

  @override
  String get wizardTeams => 'Teams';

  @override
  String get wizardTeamsClasses => 'Teams and classes';

  @override
  String get wizardTeamsOffNote => 'Teams are off';

  @override
  String get wizardTeamsOffNoteBody =>
      'Turn on Teams in Participant options to use team protection.';

  @override
  String get wizardTeamsTurnedOff =>
      'Teams turned off. Team assignments and non-pilots were removed.';

  @override
  String get wizardTimeLabel => 'Time';

  @override
  String get wizardTimeZoneDefault =>
      'Defaults from the country, else this device’s time zone.';

  @override
  String get wizardTimeZoneLabel => 'Time zone';

  @override
  String get wizardTurnOffAndRemove => 'Turn off and remove';

  @override
  String get wizardTurnOffTeams => 'Turn off teams?';

  @override
  String wizardTurnOffTeamsAssignments(
    int count,
    String plural,
    int teams,
    String teamPlural,
  ) {
    return 'Team assignments are removed from $count participant$plural ($teams team$teamPlural).';
  }

  @override
  String get wizardTurnOffTeamsGroupSize =>
      'Check the group size in Draw options. Team protection no longer sets a minimum.';

  @override
  String wizardTurnOffTeamsNonPilots(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count participants who aren’t pilots are removed from the contest.',
      one: '1 participant who isn’t a pilot is removed from the contest.',
    );
    return '$_temp0';
  }

  @override
  String get wizardUse => 'Use';

  @override
  String get wizardUseThesePilots => 'Use these pilots';

  @override
  String get wizardValidationChooseDiscipline => 'Choose a discipline.';

  @override
  String wizardValidationEndDateBeforeStart(String start) {
    return 'End date can’t be before the start date ($start).';
  }

  @override
  String get wizardValidationEndDateFormat => 'Use a date like Nov 15, 2026.';

  @override
  String get wizardValidationEnterEndDate => 'Enter an end date.';

  @override
  String get wizardValidationEnterName => 'Enter a contest name.';

  @override
  String get wizardValidationEnterStartDate => 'Enter a start date.';

  @override
  String get wizardValidationEnterVenue => 'Enter the venue or host club.';

  @override
  String wizardValidationGroupsMax(int max) {
    return 'Use $max or fewer so every group has at least 2 scoring pilots.';
  }

  @override
  String wizardValidationGroupsMin(int min) {
    return 'Team protection needs at least $min groups.';
  }

  @override
  String wizardValidationMustBeAfterRound(int round) {
    return 'Must be after round $round.';
  }

  @override
  String get wizardValidationProtectionImpossible =>
      'No number of groups works with team protection. Turn it off, change the teams or add pilots.';

  @override
  String wizardValidationRoundsMax(int max) {
    return 'Enter $max rounds or fewer.';
  }

  @override
  String get wizardValidationSeededRounds => 'Enter 1 or more.';

  @override
  String get wizardValidationStartDateFormat => 'Use a date like Nov 14, 2026.';

  @override
  String get wizardValidationWholeNumber => 'Enter a whole number above 0.';

  @override
  String get wizardVenueHelper =>
      'Field name or host club as it should appear on results.';

  @override
  String get wizardVenueHost => 'Venue / host';

  @override
  String get wizardVenueLabel => 'Venue / host *';

  @override
  String get wizardVisibility => 'Visibility';

  @override
  String get wizardYourContests => 'Your contests';

  @override
  String get workspaceActionRefresh => 'Refresh';

  @override
  String get workspaceActionUndo => 'Undo';

  @override
  String get workspaceAdminLockScope =>
      'Locking blocks changes to configuration, participants, the matrix and scores.';

  @override
  String get workspaceAdminLocked => 'Locked';

  @override
  String get workspaceAdminUnlockScope =>
      'Unlocking allows changes to configuration, participants, the matrix and scores again.';

  @override
  String get workspaceAdminUnlocked => 'Unlocked';

  @override
  String get workspaceArchiveArchived => 'Archived';

  @override
  String get workspaceArchiveButton => 'Archive contest';

  @override
  String get workspaceArchiveNotArchived => 'Not archived';

  @override
  String get workspaceArchiveScope =>
      'Archiving moves a contest out of the way on this installation.';

  @override
  String get workspaceArchiveUnavailable =>
      'Archiving is not available yet: the server has no archive action.';

  @override
  String get workspaceAttentionEmptySynced =>
      'Every finished round has all its scores, no review requests are open, and everything has synced.';

  @override
  String get workspaceAttentionEmptyText =>
      'Every finished round has all its scores and no review requests are open.';

  @override
  String get workspaceAttentionIncomplete => 'This list may be incomplete';

  @override
  String get workspaceAttentionLoading => 'Checking what needs attention…';

  @override
  String get workspaceAttentionTitle => 'Needs attention';

  @override
  String get workspaceAttentionUnknown =>
      'Needs attention could not be worked out';

  @override
  String get workspaceBannerOfflineLocal =>
      'Offline. Scoring and the other controls keep working on this device and sync when you\'re back. Publishing, visibility and delisting need a connection.';

  @override
  String get workspaceBannerOfflineNoLocal =>
      'Offline. Changes can\'t be saved until you\'re back online; what is on screen may be out of date.';

  @override
  String workspaceBannerStaleChange(String change) {
    return 'Your change to $change wasn\'t applied. This page is out of date.';
  }

  @override
  String get workspaceBannerStaleRefresh => 'Refresh';

  @override
  String get workspaceBannerTryAgain => 'Try again';

  @override
  String workspaceBannerUnreachable(String copyTime) {
    return 'Can\'t reach the Soar Score server. Showing this device\'s copy from $copyTime. Scoring still works here and will sync; publishing, visibility and delisting are off until the server is back.';
  }

  @override
  String get workspaceChecklistLoadFailed =>
      'The setup checklist could not be loaded.';

  @override
  String get workspaceChecklistLoading => 'Loading the setup checklist…';

  @override
  String get workspaceChecklistOptional => 'Optional';

  @override
  String get workspaceChecklistOptionalNote => 'Not needed to run the contest';

  @override
  String get workspaceChecklistTitle => 'Setup checklist';

  @override
  String get workspaceCompleteAllClear =>
      'Every flight has a score and every round has been flown.';

  @override
  String get workspaceCompleteBody =>
      'Completing closes participant scoring and ends results hiding. There is no way back to Running. Authorized score corrections stay possible.';

  @override
  String get workspaceCompleteButton => 'Complete contest';

  @override
  String workspaceCompleteFewRounds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Only $count rounds have been flown',
      one: 'Only 1 round has been flown',
      zero: 'No round has been flown',
    );
    return '$_temp0';
  }

  @override
  String get workspaceCompleteLifecycle => 'Lifecycle: Running → Completed';

  @override
  String workspaceCompleteMissingScores(int count, String word) {
    return '• $count $word no score';
  }

  @override
  String get workspaceCompleteScope =>
      'Completing ends the contest: scoring closes and the results are final.';

  @override
  String get workspaceCompleteScoresUnknown =>
      'The scores could not be loaded, so the missing scores and unflown rounds are not listed.';

  @override
  String get workspaceCompleteStillOpen => 'Still open:';

  @override
  String get workspaceCompleteTitle => 'Complete contest?';

  @override
  String workspaceCompleteUnflownRounds(String word, String rounds) {
    return '• $word $rounds not flown';
  }

  @override
  String get workspaceControlAdministration => 'Administration';

  @override
  String get workspaceControlArchive => 'Archive';

  @override
  String workspaceControlGoesHere(String label) {
    return '$label goes here';
  }

  @override
  String get workspaceControlLifecycle => 'Lifecycle';

  @override
  String get workspaceControlNow => 'Now: ';

  @override
  String get workspaceControlPublication => 'Publication';

  @override
  String get workspaceControlResults => 'Overall results';

  @override
  String get workspaceControlScoring => 'Participant scoring';

  @override
  String get workspaceFactsDates => 'Dates';

  @override
  String get workspaceFactsHost => 'Host';

  @override
  String get workspaceFactsLocation => 'Location';

  @override
  String get workspaceFactsTimezone => 'Timezone';

  @override
  String get workspaceFactsTitle => 'Contest';

  @override
  String workspaceLoadFailedBody(String message) {
    return '$message Nothing has changed.';
  }

  @override
  String get workspaceLoadFailedRetry => 'Try again';

  @override
  String get workspaceLoadFailedTitle => 'Couldn\'t load this contest';

  @override
  String get workspaceLoadingLabel => 'Loading contest';

  @override
  String get workspaceLockBody =>
      'The contest can still be viewed and published. Locking does not complete it or close participant scoring.';

  @override
  String get workspaceLockButton => 'Lock administration';

  @override
  String get workspaceLockConfigItem => '• Contest configuration';

  @override
  String get workspaceLockLifecycle => 'Administration: Unlocked → Locked';

  @override
  String get workspaceLockMatrixItem => '• The matrix and its assignments';

  @override
  String get workspaceLockParticipantsItem => '• Participants and their roles';

  @override
  String get workspaceLockRejected =>
      'While locked, these changes are rejected:';

  @override
  String get workspaceLockScoresItem => '• Scores';

  @override
  String get workspaceLockTitle => 'Lock administration?';

  @override
  String get workspaceNextStepFailed =>
      'The next step could not be worked out.';

  @override
  String get workspaceNextStepLoading => 'Working out the next step…';

  @override
  String get workspaceNextStepUnavailable =>
      'Some information could not be loaded.';

  @override
  String get workspaceNoApiClient => 'No API client is available.';

  @override
  String get workspaceNotFoundBack => 'Back to Contests';

  @override
  String get workspaceNotFoundBody =>
      'This link doesn\'t match a contest on this device or the server. It may have been deleted, or the link is incomplete.';

  @override
  String get workspaceNotFoundTitle => 'Contest not found';

  @override
  String get workspaceRetry => 'Retry';

  @override
  String get workspaceScoringCloseScope =>
      'Closing stops pilots and helpers from entering their own scores.';

  @override
  String get workspaceScoringClosed => 'Closed';

  @override
  String get workspaceScoringOpen => 'Open';

  @override
  String get workspaceScoringOpenScope =>
      'Opening lets pilots and helpers enter their own scores.';

  @override
  String get workspaceSectionActivity => 'Recent activity';

  @override
  String get workspaceSectionAttention => 'Needs attention';

  @override
  String get workspaceSectionChecklist => 'Setup checklist';

  @override
  String get workspaceSectionControls => 'Contest controls';

  @override
  String get workspaceSectionFacts => 'Contest facts';

  @override
  String workspaceSectionGoesHere(String label) {
    return '$label goes here';
  }

  @override
  String get workspaceSectionInvitations => 'Pilot invitations';

  @override
  String get workspaceSectionNextStep => 'Next step';

  @override
  String get workspaceSectionProgress => 'Round progress';

  @override
  String get workspaceStatusTitle => 'Status';

  @override
  String get workspaceSuggestionDismissed =>
      'Suggestion dismissed. It returns if another 48 hours pass without scores.';

  @override
  String get workspaceTasksChoose => 'Choose tasks';

  @override
  String get workspaceTasksLocked =>
      'Administration is locked, so tasks can’t change until you unlock it.';

  @override
  String get workspaceTasksNeeded =>
      'Every round needs a task before the matrix can be drawn. Choose them on the Matrix page.';

  @override
  String workspaceTasksReady(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rounds, all with a task.',
      one: '1 round, with a task.',
    );
    return '$_temp0';
  }

  @override
  String workspaceTasksRounds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rounds',
      one: '1 round',
    );
    return '$_temp0';
  }

  @override
  String get workspaceTasksThen => 'Then choose tasks.';
}
